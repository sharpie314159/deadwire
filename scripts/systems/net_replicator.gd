class_name NetReplicator
extends Node
## Carries a co-op match between peers. The host runs the rules and sends snapshots and
## events; a client sends commands, predicts its own player and shows everything else.

const SNAPSHOT_EVERY: int = 3
## Ticks of silence before a missing player's last command is dropped.
const STARVE_TICKS: int = 15
const SNAP_METRES: float = 0.15
## How quickly shown positions close on the host's, per second.
const SMOOTHING: float = 18.0
## A client's own gun is left alone this long after it acts.
const OWN_GUN_TICKS: int = 36
const QUIET_EVENTS: Array[StringName] = [&"weapon_fired", &"melee_swung", &"damage_dealt"]

var game: GameRoot
## Client: times prediction had to be put right, and the largest such gap in metres.
var corrections: int = 0
var worst_gap: float = 0.0

var _tick: int = 0
## Host: peer id to queued commands, last tick used and ticks without one.
var _queues: Dictionary[int, Array] = {}
var _used: Dictionary[int, int] = {}
var _starved: Dictionary[int, int] = {}
var _held: Dictionary[int, int] = {}
## Client: sent commands not yet confirmed.
var _history: Array[Dictionary] = []
var _gun_busy: int = 0
var _latest: Dictionary = {}
var _latest_tick: int = -1
var _targets: Dictionary[int, Dictionary] = {}
var _puppets: Dictionary[int, EnemySim] = {}


func _ready() -> void:
	NetSession.command_received.connect(_on_command)
	NetSession.snapshot_received.connect(_on_snapshot)
	NetSession.event_received.connect(_on_event)
	NetSession.choice_received.connect(_on_choice)
	NetSession.peer_left.connect(_on_peer_left)
	if NetSession.is_authority():
		_forward_events()


# ---- host ----

## One simulation tick on the host: everyone's commands, then the rules.
func host_tick(own: PlayerCommand, delta: float) -> void:
	_tick += 1
	var own_id: int = game.local_player_id()
	_held[own_id] = own.buttons
	game.players.get_player(own_id).simulate(own, delta)
	for id: int in game.players.peer_ids():
		if id == own_id:
			continue
		var queue: Array = _queues.get(id, [])
		# Two at once when a burst has arrived, so the queue does not grow.
		var take: int = mini(queue.size(), 2 if queue.size() > 3 else 1)
		for i: int in take:
			var entry: Dictionary = queue.pop_front()
			var command: PlayerCommand = entry["command"]
			var player: PlayerSim = game.players.get_player(id)
			# The client's view is its own business: aim from where it says it looked.
			var seen_yaw: float = entry["yaw"]
			var seen_pitch: float = entry["pitch"]
			player.yaw = wrapf(seen_yaw - command.look_delta.x, -PI, PI)
			player.pitch = seen_pitch - command.look_delta.y
			player.simulate(command, delta)
			_used[id] = command.tick
			_held[id] = command.buttons
		_starved[id] = 0 if take > 0 else _starved.get(id, 0) + 1
		if _starved[id] > STARVE_TICKS:
			var idle: PlayerCommand = PlayerCommand.new()
			_held[id] = 0
			game.players.get_player(id).simulate(idle, delta)
	game.revive_step(_held, delta)
	if _tick % SNAPSHOT_EVERY == 0:
		NetSession.send_snapshot(NetCodec.pack(snapshot()))


func snapshot() -> Dictionary:
	var people: Dictionary = {}
	for id: int in game.players.peer_ids():
		var player: PlayerSim = game.players.get_player(id)
		var guns: Array = []
		for state: WeaponState in player.inventory.weapons:
			guns.append([String(state.weapon.id), state.weapon.overclocked, state.ammo, state.reserve])
		people[id] = [player.global_position, player.velocity, player.yaw, player.pitch,
				player.movement.capture(), player.health.current, player.down,
				guns, player.inventory.index, player.inventory.grenades,
				game.economy.get_points(id), player.traversal.is_active()]
	var foes: Array = []
	for enemy: EnemySim in game.enemies.enemies:
		foes.append([enemy.net_id, String(enemy.data.id), enemy.global_position,
				enemy.rotation.y, enemy.velocity, enemy.brain.state,
				enemy.dismember.severed_mask, enemy.health.current, enemy.health.max_health,
				enemy.health.damage_taken])
	var world: PackedInt64Array = []
	for station: Interactable in game.stations():
		world.append(station.net_state())
	return {"t": _tick, "r": game.game_state.round_number, "ph": game.game_state.phase,
			"p": people, "e": foes, "w": world, "g": game.grenades.live_positions(),
			"ack": _used}


func _forward_events() -> void:
	Events.round_started.connect(func(n: int) -> void: NetSession.send_event(&"round_started", [n]))
	Events.enemy_died.connect(func(data: EnemyData, _at: Vector3, _killer: int) -> void:
		if data is BossData:
			NetSession.send_event(&"boss_died", [data.id]))
	Events.round_cleared.connect(func(n: int) -> void: NetSession.send_event(&"round_cleared", [n]))
	Events.announced.connect(func(text: String) -> void: NetSession.send_event(&"announced", [text]))
	Events.player_died.connect(func(id: int) -> void: NetSession.send_event(&"player_died", [id]))
	Events.part_severed.connect(func(id: int, part: StringName, at: Vector3, direction: Vector3,
			height: float) -> void:
		NetSession.send_event(&"part_severed", [id, part, at, direction, height]))
	Events.weapon_fired.connect(func(id: int, weapon: StringName, end: Vector3, normal: Vector3,
			flesh: bool) -> void:
		NetSession.send_event(&"weapon_fired", [id, weapon, end, normal, flesh], false))
	Events.melee_swung.connect(func(id: int) -> void:
		NetSession.send_event(&"melee_swung", [id], false))
	Events.damage_dealt.connect(func(attacker: int, victim: int, zone: StringName,
			killed: bool) -> void:
		NetSession.send_event(&"damage_dealt", [attacker, victim, zone, killed], killed))


## Signals that belong to this match rather than the global bus.
func forward_match(bosses: BossSystem, drops: PowerUpSystem, blasts: GrenadeSystem) -> void:
	if not NetSession.is_authority():
		return
	bosses.telegraphed.connect(func(attack: BossAttackData, at: Vector3, seconds: float) -> void:
		NetSession.send_event(&"telegraph", [attack.kind, attack.radius, at, seconds]))
	bosses.patch_laid.connect(func(at: Vector3, radius: float, seconds: float) -> void:
		NetSession.send_event(&"patch", [at, radius, seconds], false))
	drops.dropped.connect(func(slot: int, kind: PowerUpSystem.Kind, at: Vector3) -> void:
		NetSession.send_event(&"dropped", [slot, kind, at]))
	drops.removed.connect(func(slot: int) -> void: NetSession.send_event(&"removed", [slot]))
	blasts.exploded.connect(func(slot: int, at: Vector3) -> void:
		NetSession.send_event(&"exploded", [slot, at]))


func forward_lobs(lobs: LobSystem) -> void:
	if not NetSession.is_authority():
		return
	lobs.thrown.connect(func(slot: int, from: Vector3, velocity: Vector3) -> void:
		NetSession.send_event(&"lob", [slot, from, velocity], false))
	lobs.landed.connect(func(slot: int, at: Vector3, radius: float, seconds: float) -> void:
		NetSession.send_event(&"puddle", [slot, at, radius, seconds]))


func _on_command(peer_id: int, data: PackedByteArray) -> void:
	if game.players.get_player(peer_id) == null:
		return
	if not _queues.has(peer_id):
		_queues[peer_id] = []
	var queue: Array = _queues[peer_id]
	var newest: int = _used.get(peer_id, -1)
	if not queue.is_empty():
		var tail: Dictionary = queue[-1]
		var last: PlayerCommand = tail["command"]
		newest = maxi(newest, last.tick)
	for entry: Dictionary in NetCodec.unpack_commands(data):
		var command: PlayerCommand = entry["command"]
		if command.tick > newest:
			queue.append(entry)
			newest = command.tick
	while queue.size() > 12:
		queue.pop_front()


func _on_choice(peer_id: int, kind: StringName, value: String) -> void:
	var player: PlayerSim = game.players.get_player(peer_id)
	if player != null:
		game.apply_choice(player, kind, value)


func _on_peer_left(peer_id: int) -> void:
	_queues.erase(peer_id)
	game.drop_player(peer_id)


# ---- client ----

## One tick on a client: send what was asked for, predict, and show the host's world.
func client_tick(command: PlayerCommand, delta: float) -> void:
	_tick += 1
	command.tick = _tick
	_gun_busy = maxi(_gun_busy - 1, 0)
	_apply(delta)
	var player: PlayerSim = game.players.get_player(game.local_player_id())
	if player == null:
		return
	var action: WeaponController.Action = player.predict(command, delta)
	if action != WeaponController.Action.NONE \
			or command.buttons & (PlayerCommand.Flag.SWAP | PlayerCommand.Flag.RELOAD):
		_gun_busy = OWN_GUN_TICKS
	_show_own(player, action)
	_history.append({"command": command, "yaw": player.yaw, "pitch": player.pitch,
			"at": player.global_position})
	while _history.size() > 120:
		_history.pop_front()
	var recent: Array[Dictionary] = []
	recent.assign(_history.slice(-NetCodec.REDUNDANCY))
	NetSession.send_command(NetCodec.pack_commands(recent))


## The muzzle flash, tracer and swing the player expects at once.
func _show_own(player: PlayerSim, action: WeaponController.Action) -> void:
	if action == WeaponController.Action.MELEE:
		Events.melee_swung.emit(player.net_id)
	if action != WeaponController.Action.FIRE:
		return
	var state: WeaponState = player.inventory.current()
	var from: Vector3 = player.view_pivot.global_position
	var to: Vector3 = from - player.aim_basis().z * 80.0
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to,
			CombatResolver.WORLD_LAYER | CombatResolver.HITBOX_LAYER)
	query.collide_with_areas = true
	var hit: Dictionary = player.get_world_3d().direct_space_state.intersect_ray(query)
	var normal: Vector3 = Vector3.ZERO
	var flesh: bool = false
	if not hit.is_empty():
		to = hit["position"]
		normal = hit["normal"]
		flesh = hit["collider"] is HitboxComponent
	Events.weapon_fired.emit(player.net_id, state.weapon.id, to, normal, flesh)


func _on_snapshot(data: PackedByteArray) -> void:
	var state: Dictionary = NetCodec.unpack(data)
	var sent: int = state.get("t", -1)
	if sent <= _latest_tick:
		return
	_latest = state
	_latest_tick = state["t"]


func _apply(delta: float) -> void:
	_glide(delta)
	if _latest.is_empty():
		return
	var state: Dictionary = _latest
	_latest = {}
	game.game_state.round_number = state["r"]
	game.game_state.phase = state["ph"]
	var people: Dictionary = state["p"]
	for id: int in game.players.peer_ids():
		if not people.has(id):
			game.drop_player(id)
			continue
		var row: Array = people[id]
		var player: PlayerSim = game.players.get_player(id)
		var own: bool = id == game.local_player_id()
		player.down = row[6]
		var health: float = row[5]
		player.health.replicate(health)
		var points: int = row[10]
		game.economy.replicate(id, points)
		var guns: Array = row[7]
		var index: int = row[8]
		_apply_guns(player, guns, index, own)
		var grenades: int = row[9]
		if player.inventory.grenades != grenades:
			player.inventory.set_grenades(grenades)
		if own:
			var acks: Dictionary = state["ack"]
			var ack: int = acks.get(id, -1)
			_reconcile(player, row, ack)
		else:
			_targets[id] = {"at": row[0], "yaw": row[2]}
			player.velocity = row[1]
			player.pitch = row[3]
			var saved: Array = row[4]
			player.movement.restore(saved)
			player.set_stance(player.movement.crouching)
	var foes: Array = state["e"]
	_apply_enemies(foes)
	var world: PackedInt64Array = state["w"]
	var stations: Array[Interactable] = game.stations()
	for i: int in mini(world.size(), stations.size()):
		stations[i].apply_net_state(world[i])
	var blasts: PackedVector3Array = state["g"]
	game.grenades.replicate(blasts)


## Weapons and ammunition follow the host, except while the player is working the gun.
func _apply_guns(player: PlayerSim, guns: Array, index: int, own: bool) -> void:
	var inventory: InventoryComponent = player.inventory
	var same: bool = inventory.weapons.size() == guns.size()
	for i: int in guns.size() if same else 0:
		var gun: Array = guns[i]
		var held: WeaponState = inventory.weapons[i]
		var overclocked: bool = gun[1]
		same = same and String(held.weapon.id) == str(gun[0]) \
				and held.weapon.overclocked == overclocked
	if not same:
		inventory.weapons.clear()
		for gun: Array in guns:
			var data: WeaponData = load("res://data/weapons/weapon_%s.tres" % gun[0]) as WeaponData
			var resolved: ResolvedWeapon = Armoury.for_player(data, player)
			if gun[1]:
				resolved = resolved.overclock()
			inventory.weapons.append(WeaponState.create(resolved, player.modifiers))
		inventory.index = clampi(index, 0, maxi(inventory.weapons.size() - 1, 0))
		inventory.weapon_changed.emit(inventory.current())
	elif inventory.index != index and not (own and _gun_busy > 0):
		inventory.index = index
		inventory.weapon_changed.emit(inventory.current())
	if own and _gun_busy > 0:
		return
	for i: int in guns.size():
		var gun: Array = guns[i]
		var held: WeaponState = inventory.weapons[i]
		var ammo: int = gun[2]
		var reserve: int = gun[3]
		if held.ammo != ammo or held.reserve != reserve:
			held.ammo = ammo
			held.reserve = reserve
			if held == inventory.current():
				player.weapons.ammo_changed.emit(held.ammo, held.reserve)


## Checks the host's position against what was predicted for the same command, and if they
## differ starts again from the host's and replays what has happened since.
func _reconcile(player: PlayerSim, row: Array, ack: int) -> void:
	var confirmed: Dictionary = {}
	while not _history.is_empty():
		var oldest: PlayerCommand = _history[0]["command"]
		if oldest.tick > ack:
			break
		confirmed = _history.pop_front()
	var truth: Vector3 = row[0]
	var climbing: bool = row[11]
	if confirmed.is_empty() or climbing or player.traversal.is_active():
		if player.global_position.distance_to(truth) > 3.0:
			player.global_position = truth
		return
	var predicted: Vector3 = confirmed["at"]
	if predicted.distance_to(truth) <= SNAP_METRES:
		return
	corrections += 1
	worst_gap = maxf(worst_gap, predicted.distance_to(truth))
	var yaw: float = player.yaw
	var pitch: float = player.pitch
	player.global_position = truth
	player.velocity = row[1]
	var saved: Array = row[4]
	player.movement.restore(saved)
	player.set_stance(player.movement.crouching)
	for entry: Dictionary in _history:
		var command: PlayerCommand = entry["command"]
		player.yaw = entry["yaw"]
		player.predict_movement(command, get_physics_process_delta_time())
		entry["at"] = player.global_position
	player.yaw = yaw
	player.pitch = pitch
	player.apply_aim()


func _apply_enemies(rows: Array) -> void:
	var seen: Dictionary[int, bool] = {}
	for row: Array in rows:
		var id: int = row[0]
		seen[id] = true
		var enemy: EnemySim = _puppets.get(id)
		if enemy == null:
			enemy = game.pool.acquire(StringName(str(row[1])))
			if enemy == null:
				continue
			var data: EnemyData = game.enemy_data(StringName(str(row[1])))
			var maximum: float = row[8]
			var spawn_at: Vector3 = row[2]
			enemy.reset_for_spawn(id, data, maximum, 0.0, spawn_at, null)
			enemy.rotation.y = row[3]
			game.enemies.add(enemy)
			_puppets[id] = enemy
		_targets[id] = {"at": row[2], "yaw": row[3]}
		enemy.velocity = row[4]
		var brain_state: EnemyBrain.State = row[5]
		if brain_state != enemy.brain.state:
			enemy.brain.state = brain_state
			if brain_state == EnemyBrain.State.ATTACK:
				enemy.brain.attack_started.emit()
		var mask: int = row[6]
		enemy.dismember.apply_mask(mask)
		enemy.health.damage_taken = row[9]
		var left: float = row[7]
		enemy.health.replicate(left)
	for id: int in _puppets.keys():
		if not seen.has(id):
			var enemy: EnemySim = _puppets[id]
			game.enemies.remove(enemy)
			game.pool.release(enemy)
			_puppets.erase(id)
			_targets.erase(id)


## Eases everything shown towards where the host last put it.
func _glide(delta: float) -> void:
	var share: float = 1.0 - exp(-SMOOTHING * delta)
	for id: int in _targets:
		var target: Dictionary = _targets[id]
		var at: Vector3 = target["at"]
		var yaw: float = target["yaw"]
		var enemy: EnemySim = _puppets.get(id)
		if enemy != null:
			enemy.global_position = enemy.global_position.lerp(at, share)
			enemy.rotation.y = lerp_angle(enemy.rotation.y, yaw, share)
			continue
		var player: PlayerSim = game.players.get_player(id)
		if player != null and id != game.local_player_id():
			player.global_position = player.global_position.lerp(at, share)
			player.yaw = lerp_angle(player.yaw, yaw, share)
			player.apply_aim()


func _on_event(event: StringName, args: Array) -> void:
	var own: int = game.local_player_id()
	# Already shown the moment it happened.
	if event in [&"weapon_fired", &"melee_swung"]:
		var who: int = args[0]
		if who == own:
			return
	match event:
		&"telegraph":
			var attack: BossAttackData = BossAttackData.new()
			attack.kind = args[0]
			attack.radius = args[1]
			game.bosses.telegraphed.emit(attack, args[2], args[3])
		&"patch":
			game.bosses.patch_laid.emit(args[0], args[1], args[2])
		&"dropped":
			game.power_ups.dropped.emit(args[0], args[1], args[2])
		&"removed":
			game.power_ups.removed.emit(args[0])
		&"exploded":
			game.grenades.exploded.emit(args[0], args[1])
		&"boss_died":
			var kind: StringName = args[0]
			var data: EnemyData = game.enemy_data(kind)
			if data != null:
				Events.enemy_died.emit(data, Vector3.ZERO, 0)
		&"lob":
			game.lobs.thrown.emit(args[0], args[1], args[2])
		&"puddle":
			game.lobs.landed.emit(args[0], args[1], args[2], args[3])
		&"armoury":
			var title: String = args[0]
			game.open_armoury(title)
		&"finish":
			var reached: int = args[0]
			var headline: String = args[1]
			game.finish_from_host(reached, headline)
		_:
			if Events.has_signal(event):
				Events.callv(&"emit_signal", [event] + args)
