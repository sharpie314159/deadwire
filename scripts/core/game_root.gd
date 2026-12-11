class_name GameRoot
extends Node
## One match. Builds it from a MatchConfig and a map, and steps the simulation.

## What the match earned, for whoever keeps the profile.
signal run_finished(summary: RunSummary)
signal quit_requested
signal restart_requested
signal hub_requested
signal launch_requested(mode_id: StringName, map_id: StringName)

const PLAYER: PackedScene = preload("res://scenes/actors/player/player.tscn")
## What a salvage run may start with, and what waits at its end.
const RUN_STARTERS: PackedStringArray = [
	"tally9", "breaker", "hornet", "longhaul", "meridian", "grinder"]
const FINALE: BossData = preload("res://data/bosses/boss_choir.tres")
const ASSIST_RANGE: float = 30.0
const ASSIST_ANGLE: float = 0.14
const MODE_PATH: String = "res://data/modes/mode_%s.tres"
## Enemies built up front: the live cap plus room for ones still falling.
const ENEMY_POOL_SIZE: int = 32
const SWARM_POOL_SIZE: int = 32

@export var simulation: Node
@export var game_state: GameState
@export var players: PlayerRegistry
@export var economy: Economy
@export var enemies: EnemyRegistry
@export var pool: PoolManager
@export var grenades: GrenadeSystem
@export var power_ups: PowerUpSystem
@export var arc_clouds: ArcCloudSystem
@export var quests: QuestDirector
@export var elements: ElementSystem
@export var abilities: AbilitySystem
@export var waves: WaveDirector
@export var mission_select: MissionSelect
@export var actors: Node3D
@export var map_holder: Node3D
@export var camera_rig: CameraRig
@export var input_provider: LocalInputProvider
@export var hud: Hud
@export var view_model: ViewModel
@export var impacts: ImpactPool
@export var sounds: SoundPlayer
@export var game_over_screen: GameOverScreen
@export var pause_menu: PauseMenu

var mode_controller: GameModeController
var stats: MatchStats = MatchStats.new()
var challenges: ChallengeTracker = ChallengeTracker.new()
var _reported: bool = false
var _screens: HubScreens
var _course: ParkourCourse
var _quests_on: bool = true
var _armoury: ArmouryPanel
var _salvage_panel: SalvagePanel
## Only in a salvage run.
var salvage: SalvageSystem
var layout: PackedStringArray = []
## Match length in simulation ticks, and times the local player was hurt.
var ticks: int = 0
var hits_taken: int = 0
var _captions: CaptionView
var _debug: DebugOverlay
var _body: PlayerView
## Only in a co-op match.
var net: NetReplicator
var revives: ReviveSystem
var _map: GameMap
var _bodies: Dictionary[int, PlayerView] = {}
var _watched: PlayerSim
var driver: Callable
var _watcher: AchievementWatcher
## Records the commands of a ranked match, so its score can be checked.
var recorder: ReplayRecorder
var lobs: LobSystem
var _hazards: Array[Hazard] = []
var _flood: Flood
## Built with each match.
var bosses: BossSystem

var _local_player: PlayerSim
var _player_list: Array[PlayerSim] = []
var _stations: Array[Interactable] = []


func _ready() -> void:
	input_provider.pause_pressed.connect(_toggle_pause)
	pause_menu.resume_requested.connect(_toggle_pause)
	pause_menu.quit_requested.connect(quit_requested.emit)
	pause_menu.hub_requested.connect(hub_requested.emit)
	game_over_screen.quit_requested.connect(quit_requested.emit)
	game_over_screen.restart_requested.connect(restart_requested.emit)
	game_over_screen.hub_requested.connect(hub_requested.emit)
	mission_select.launch_requested.connect(launch_requested.emit)
	mission_select.closed.connect(_close_mission_select)
	Events.mission_select_requested.connect(_on_mission_select_requested)
	Events.service_requested.connect(_on_service_requested)
	Events.damage_dealt.connect(func(attacker: int, _victim: int, zone: StringName,
			killed: bool) -> void:
		if not killed or players.get_player(attacker) == null:
			return
		if attacker == local_player_id():
			stats.count(zone)
		_record_kill(attacker, zone))


func _exit_tree() -> void:
	get_tree().paused = false
	input_provider.capture_mouse(false)
	report_run()


func _process(_delta: float) -> void:
	if _local_player == null:
		return
	var state: WeaponState = _local_player.inventory.current()
	var aim: float = _local_player.weapons.aim_amount
	var full: float = 1.0 if state == null \
			else state.weapon.stat(StatIds.WEAPON_AIM_ZOOM, _local_player.modifiers)
	camera_rig.zoom = lerpf(1.0, full, smoothstep(0.0, 1.0, aim))
	input_provider.look_scale = camera_rig.zoom
	hud.set_aiming(aim > 0.5 and (state == null or not state.weapon.scoped))
	input_provider.on_target = _on_target() if input_provider.gamepad else 0.0
	_apply_camera_mode()
	_spectate()


## Someone who bled out watches a teammate until the next round.
func _spectate() -> void:
	if revives == null:
		return
	var watched: PlayerSim = _local_player
	if _local_player.health.is_dead() and not _local_player.down:
		for id: int in players.peer_ids():
			if not players.get_player(id).health.is_dead():
				watched = players.get_player(id)
				break
	if watched != _watched:
		_watched = watched
		camera_rig.follow(watched, watched.view_pivot)


func _physics_process(delta: float) -> void:
	if _local_player == null:
		return
	var command: PlayerCommand = input_provider.build_command(delta)
	# A bot may play instead, as the soak test does.
	if driver.is_valid():
		command = driver.call()
	# A menu over the game takes the controls.
	tick(PlayerCommand.new() if _menu_open() else command, delta)


## First or third person, from the setting. Nothing in the simulation changes.
func _apply_camera_mode() -> void:
	var outside: bool = Settings.third_person or _local_player.down
	camera_rig.third_person = outside
	_body.visible = outside
	view_model.visible = not outside and mode_controller.mode.combat_enabled
	if not outside:
		hud.aim_at(Vector2.INF)
		return
	# Optics have no sights to look down from out here.
	hud.set_aiming(false)
	var from: Vector3 = _local_player.view_pivot.global_position
	var to: Vector3 = from - _local_player.aim_basis().z * ASSIST_RANGE
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to,
			CombatResolver.WORLD_LAYER | CombatResolver.HITBOX_LAYER)
	query.collide_with_areas = true
	var hit: Dictionary = camera_rig.get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		to = hit["position"]
	hud.aim_at(Vector2.INF if camera_rig.camera.is_position_behind(to)
			else camera_rig.camera.unproject_position(to))


## How squarely the view is on the nearest enemy, from 0 to 1, for gamepad aim assist.
func _on_target() -> float:
	var camera: Camera3D = camera_rig.camera
	var forward: Vector3 = -camera.global_basis.z
	var best: float = 0.0
	for enemy: EnemySim in enemies.enemies:
		if enemy.is_dead():
			continue
		var offset: Vector3 = enemy.global_position + Vector3.UP * 1.2 - camera.global_position
		if offset.length() > ASSIST_RANGE:
			continue
		var angle: float = forward.angle_to(offset.normalized())
		best = maxf(best, 1.0 - angle / ASSIST_ANGLE)
	return clampf(best, 0.0, 1.0)


## One simulation step. Tests and bots call this with their own commands.
func tick(command: PlayerCommand, delta: float) -> void:
	if recorder != null and not game_over_screen.visible:
		recorder.record(command)
	ticks += 1
	if net != null and not NetSession.is_authority():
		net.client_tick(command, delta)
		return
	if net != null:
		net.host_tick(command, delta)
	else:
		_local_player.simulate(command, delta)
	grenades.step(delta)
	power_ups.step(delta)
	arc_clouds.step(delta)
	lobs.step(delta)
	for hazard: Hazard in _hazards:
		hazard.shove(_player_list, delta)
	if _flood != null:
		_flood.step(_player_list)
	quests.step(delta)
	if bosses != null:
		bosses.step(delta)
	if salvage != null:
		salvage.step(delta)
	_check_victory()
	elements.step(delta)
	abilities.step(delta)
	for station: Interactable in _stations:
		station.step(delta)
	waves.step(delta, _player_list)
	if _course != null and not _player_list.is_empty():
		_course.step(_player_list[0], delta)


## Bleeding out and helping up, on the host.
func revive_step(buttons: Dictionary, delta: float) -> void:
	if revives != null:
		revives.step(buttons, delta)


func stations() -> Array[Interactable]:
	return _stations


## The data for an enemy type this match can spawn.
func enemy_data(id: StringName) -> EnemyData:
	return pool.data_for(id)


## Someone left a co-op match.
func drop_player(peer_id: int) -> void:
	var player: PlayerSim = players.get_player(peer_id)
	if player == null or player == _local_player:
		return
	players.remove_player(peer_id)
	_player_list.erase(player)
	if _bodies.has(peer_id):
		_bodies[peer_id].queue_free()
		_bodies.erase(peer_id)
	player.queue_free()


## A pick a client made from a between-rounds menu.
func apply_choice(player: PlayerSim, kind: StringName, value: String) -> void:
	if kind == &"armoury_buff" and ArmouryPanel.BUFFS.has(value):
		ArmouryPanel.apply_buff(player, value, ticks)


func finish_from_host(round_reached: int, headline: String) -> void:
	game_state.round_number = round_reached
	var result: MatchResult = MatchResult.new()
	result.round_reached = round_reached
	_finish(result, local_player_id(), headline)


## Call once, after adding this node to the tree.
func start(config: MatchConfig, map: GameMap) -> void:
	var mode: GameModeData = load(MODE_PATH % config.mode_id) as GameModeData
	_map = map
	if NetSession.is_networked():
		net = NetReplicator.new()
		net.name = "Net"
		net.game = self
		add_child(net)
	game_state.reset(config.seed_value)
	mode_controller = mode.controller.new()
	mode_controller.name = "GameModeController"
	simulation.add_child(mode_controller)
	mode_controller.setup_match(config, mode, game_state, players)
	map_holder.add_child(map)

	for i: int in config.peer_ids.size():
		var player: PlayerSim = PLAYER.instantiate() as PlayerSim
		actors.add_child(player)
		players.add_player(config.peer_ids[i], player)
		var own: Dictionary = config.loadouts.get(config.peer_ids[i], {})
		player.builds = own.get("builds", config.builds)
		player.saved_builds = config.saved_builds
		player.weapon_levels = own.get("weapon_levels", config.weapon_levels)
		_equip(player, mode, config)
		_player_list.append(player)
		var spawn: Transform3D = map.player_spawn.global_transform
		player.spawn_at(spawn.origin + spawn.basis.x * i, spawn.basis.get_euler().y)

	_setup_systems(mode, map)
	for id: int in players.peer_ids():
		_outfit(players.get_player(id), config)
	if mode.salvage_run:
		_setup_run(config, map)
	_local_player = players.get_player(multiplayer.get_unique_id())
	camera_rig.max_pitch = deg_to_rad(_local_player.movement.config.max_pitch_degrees)
	camera_rig.follow(_local_player, _local_player.view_pivot)
	camera_rig.pending_look = _pending_look
	pause_menu.offer_hub(config.mode_id != &"hub")
	hud.bind(_local_player, economy, mode.combat_enabled)
	view_model.visible = mode.combat_enabled
	_body = PlayerView.new()
	add_child(_body)
	_body.bind(_local_player)
	var trail: CosmeticData = Wardrobe.worn(ProgressionService.profile, &"trail")
	if trail != null:
		var streak: TrailView = TrailView.new()
		add_child(streak)
		streak.bind(_local_player, trail.colour)
	if net != null:
		_setup_co_op()
	input_provider.camera_toggled.connect(func() -> void:
		Settings.update(&"third_person", not Settings.third_person))
	input_provider.shoulder_swapped.connect(func() -> void: camera_rig.shoulder_side *= -1.0)
	_captions = CaptionView.new()
	hud.add_child(_captions)
	_debug = DebugOverlay.new()
	_debug.game = self
	hud.add_child(_debug)
	input_provider.debug_pressed.connect(func() -> void: _debug.visible = not _debug.visible)
	input_provider.device_changed.connect(func(pad: bool) -> void: hud.gamepad = pad)
	var seen: Array[float] = [_local_player.health.current]
	_local_player.health.changed.connect(func(current: float, _maximum: float) -> void:
		if current < seen[0]:
			hits_taken += 1
		seen[0] = current)
	view_model.bind(_local_player)
	impacts.bind(_local_player, view_model)
	sounds.bind(_local_player, camera_rig)
	input_provider.capture_mouse(true)
	_watch_achievements(config)
	# Co-op runs depend on the network, so they are not ranked.
	if net == null and LeaderboardStore.RANKED.has(config.mode_id):
		recorder = ReplayRecorder.new()
		recorder.setup = ReplayRecorder.setup_of(config, map.start_round)
	if config.mode_id == &"hub":
		_welcome()


## Toasts as they come; the profile is saved at the end of the run.
func _watch_achievements(config: MatchConfig) -> void:
	var toast: AchievementToast = AchievementToast.new()
	hud.get_parent().add_child(toast)
	_watcher = AchievementWatcher.new()
	_watcher.game = self
	_watcher.tracker = AchievementTracker.new(ProgressionService.profile)
	_watcher.tracker.unlocked.connect(toast.push)
	add_child(_watcher)
	_watcher.watch(_local_player)
	if config.mode_id == &"hub":
		var board: Node = map_holder.find_child("Trophies", true, false)
		if board != null:
			var wall: TrophyWall = TrophyWall.new()
			board.add_child(wall)


## Teammates are always seen from outside; downs replace sudden death.
func _setup_co_op() -> void:
	revives = ReviveSystem.new()
	revives.players = players
	add_child(revives)
	for id: int in players.peer_ids():
		var player: PlayerSim = players.get_player(id)
		if player == _local_player:
			continue
		var body: PlayerView = PlayerView.new()
		add_child(body)
		body.bind(player)
		_bodies[id] = body
	if NetSession.is_authority():
		Events.round_started.connect(func(_number: int) -> void:
			revives.new_round(_map.player_spawn.global_transform))
	net.forward_match(bosses, power_ups, grenades)
	net.forward_lobs(lobs)


## First visit: a gift and a word. After a mission: what it earned.
func _welcome() -> void:
	var profile: Dictionary = ProgressionService.profile
	if not profile.get("seen_hub", false):
		profile["seen_hub"] = true
		var all: Dictionary = profile["loadouts"]
		if all.is_empty():
			all["0"] = ["scope_lens"]
		Events.announced.emit("Welcome to the Aerie. Doc Kessel left you a Scope Lens. "
				+ "Walk north to the AV to fly out.")
	elif profile.get("run_unseen", false):
		var earned: Dictionary = profile.get("last_run", {})
		Events.announced.emit("Run complete: +%d XP, +%d Chips, %d level(s)" % [
				earned.get("xp", 0), earned.get("chips", 0), earned.get("levels", 0)])
	profile["run_unseen"] = false


## No look-ahead while something else holds the controls.
func _pending_look() -> Vector2:
	if _menu_open() or _local_player.health.is_dead():
		return Vector2.ZERO
	return input_provider.pending_look()


func _setup_systems(mode: GameModeData, map: GameMap) -> void:
	economy.setup(mode.economy, players.peer_ids())
	economy.players = players
	var targets: Array[Interactable] = map.interactables()
	_stations = targets
	power_ups.enemies = enemies
	power_ups.players = players
	power_ups.economy = economy
	power_ups.rng = game_state.rng
	for target: Interactable in targets:
		target.economy = economy if economy.enabled else null
		target.world = map
		target.rng = game_state.rng
		if target is Barricade:
			power_ups.barricades.append(target as Barricade)
	grenades.enemies = enemies
	grenades.players = players
	grenades.rng = game_state.rng
	for player: PlayerSim in _player_list:
		player.interactor.targets = targets
		if mode.combat_enabled:
			player.grenade_system = grenades
			player.inventory.set_grenades(InventoryComponent.MAX_GRENADES)
	waves.curve = mode.round_curve
	waves.enemy_data = mode.enemy
	waves.state = game_state
	waves.swarm_data = mode.swarm_enemy
	waves.map = map
	_setup_bosses(mode, map)
	_flood = map.get_node_or_null("Flood") as Flood
	_quests_on = mode.quests_enabled
	if _flood != null:
		var flood: Flood = _flood
		for node: Node in map.find_children("*", "Node3D", true, false):
			if node is Hazard:
				(node as Hazard).triggered.connect(flood.conduct.bind(_player_list))
	_setup_quests(map)
	elements.enemies = enemies
	elements.rng = game_state.rng
	_course = map.find_child("ParkourCourse", true, false) as ParkourCourse
	abilities.enemies = enemies
	abilities.elements = elements
	abilities.grenades = grenades
	abilities.stations = _stations
	for id: int in players.peer_ids():
		abilities.register(players.get_player(id))
	for node: Node in map.find_children("*", "Node3D", true, false):
		if node is Hazard:
			var hazard: Hazard = node as Hazard
			elements.add_hazard(hazard)
			_hazards.append(hazard)
	# A map may bring its own kinds to the modes with rounds.
	var extras: Array[EnemyData] = mode.extra_enemies.duplicate()
	if mode.round_curve != null:
		extras.append_array(map.extra_enemies)
	waves.extra_enemies = extras
	arc_clouds.players = players
	waves.swarm_ended.connect(func(at: Vector3) -> void:
		power_ups.drop(at, PowerUpSystem.Kind.FULL_LOAD))
	power_ups.collected.connect(func(kind: PowerUpSystem.Kind, _id: int) -> void:
		Events.announced.emit(PowerUpSystem.NAMES[kind]))
	map.power_restored.connect(func() -> void: Events.announced.emit("Power restored"))
	lobs = LobSystem.new()
	lobs.name = "Lobs"
	lobs.players = players
	simulation.add_child(lobs)
	var lob_view: LobView = LobView.new()
	add_child(lob_view)
	lob_view.bind(lobs)
	waves.lobs = lobs
	waves.registry = enemies
	waves.pool = pool
	waves.mode = mode_controller
	waves.spawn_points = map.spawn_points()
	waves.start_round = map.start_round
	if mode.round_curve != null:
		Events.round_started.connect(_on_round_started.bind(mode.round_curve))
	if waves.is_running():
		pool.prewarm(mode.enemy, ENEMY_POOL_SIZE)
		for extra: EnemyData in extras:
			pool.prewarm(extra, extra.max_alive)
		if mode.swarm_enemy != null:
			pool.prewarm(mode.swarm_enemy, SWARM_POOL_SIZE)


## The skill nodes and implants the player brought. Pure leaves both at home.
func _outfit(player: PlayerSim, config: MatchConfig) -> void:
	player.cyberware.rng = game_state.rng
	if config.pure_ruleset:
		return
	var own: Dictionary = config.loadouts.get(player.net_id, {})
	var skills: Array = own.get("skills", config.skills)
	var implants: Dictionary = own.get("implants", config.implants)
	for id: String in skills:
		var node: SkillNodeData = Armoury.skill(StringName(id))
		if node == null:
			continue
		for modifier: StatModifier in node.modifiers:
			player.modifiers.add(StatModifier.create(modifier.stat_id, modifier.op,
					modifier.value, node.id, StatModifier.Source.SKILL_TREE))
		if not node.perk.is_empty():
			player.perks[node.perk] = true
	for id: String in implants:
		var implant: CyberwareData = Armoury.implant(StringName(id))
		if implant == null:
			continue
		var tier: int = implants[id]
		player.cyberware.equip(implant, tier)
		if not implant.perk.is_empty():
			player.perks[implant.perk] = true
	var meal_id: String = own.get("meal", config.meal)
	var meal: StatModifier = Meals.modifier(meal_id)
	if meal != null:
		player.modifiers.add(meal)
	player.health.last_breath = player.has_perk(&"last_breath")
	player.inventory.set_grenades(roundi(player.modifiers.get_stat(
			StatIds.INVENTORY_GRENADES, player.inventory.grenades)))
	if player.has_perk(&"extra_plank"):
		for station: Interactable in _stations:
			if station is Barricade:
				(station as Barricade).max_planks += 1
				(station as Barricade).restore()
	player.health.reset()


func _record_kill(attacker: int, zone: StringName) -> void:
	var player: PlayerSim = players.get_player(attacker)
	var sliding: bool = player.movement.state == PlayerMovement.State.SLIDE
	player.cyberware.on_kill(zone == HitboxComponent.HEAD,
			sliding or player.movement.state == PlayerMovement.State.MANTLE)
	var state: WeaponState = player.inventory.current()
	if attacker != local_player_id():
		if state != null and zone == HitboxComponent.HEAD and player.has_perk(&"dead_centre") \
				and state.ammo < roundi(state.weapon.stat(StatIds.WEAPON_MAG_SIZE, player.modifiers)):
			player.weapons.refill(state, state.ammo + 1, state.reserve)
		return
	if state != null and zone == HitboxComponent.HEAD and player.has_perk(&"dead_centre") \
			and state.ammo < roundi(state.weapon.stat(StatIds.WEAPON_MAG_SIZE, player.modifiers)):
		player.weapons.refill(state, state.ammo + 1, state.reserve)
	if state != null:
		challenges.record(state.weapon.id, zone == HitboxComponent.HEAD,
				player.movement.state == PlayerMovement.State.SLIDE, state.weapon.overclocked)


## Whether this match was won.
func was_cleared() -> bool:
	var run: StaticRunMode = mode_controller as StaticRunMode
	return (run != null and run.won) or (bosses != null and bosses.won)


## For a replay: nothing it does is saved.
func mute_results() -> void:
	_reported = true
	if _watcher != null:
		_watcher.queue_free()
		_watcher = null


func local_player_id() -> int:
	return 0 if _local_player == null else _local_player.net_id


## Saves what the match earned, once.
func report_run() -> void:
	if _reported or game_state.round_number < 1:
		return
	_reported = true
	var summary: RunSummary = RunSummary.new()
	summary.round_reached = game_state.round_number
	summary.mode_id = mode_controller.config.mode_id
	summary.map_id = mode_controller.config.map_id
	summary.weapons = challenges.weapons
	summary.cosmetics = quests.earned
	summary.melee_kills = stats.melee_kills
	summary.quests = quests.finished
	summary.quest_ids = quests.finished_ids
	summary.seconds = float(ticks) / Engine.physics_ticks_per_second
	summary.hits_taken = hits_taken
	summary.difficulty = mode_controller.config.difficulty
	summary.pure = mode_controller.config.pure_ruleset
	summary.seed_value = mode_controller.config.seed_value
	summary.bosses = quests.bosses_killed + (0 if bosses == null else bosses.killed)
	if recorder != null:
		summary.replay = recorder.pack()
		summary.ticks = ticks
		for held: WeaponState in _local_player.inventory.weapons:
			summary.loadout.append(held.weapon.display_name)
		for implant: CyberwareData in _local_player.cyberware.installed:
			summary.loadout.append(implant.display_name)
	summary.heat = mode_controller.config.heat
	summary.cleared = was_cleared()
	if bosses != null and bosses.won and bosses.secret_open:
		summary.cosmetics.append(&"card_dead_operator")
	run_finished.emit(summary)


func _setup_bosses(mode: GameModeData, map: GameMap) -> void:
	bosses = BossSystem.new()
	bosses.name = "Bosses"
	simulation.add_child(bosses)
	bosses.enemies = enemies
	bosses.pool = pool
	bosses.waves = waves
	bosses.players = players
	bosses.map = map
	bosses.rng = game_state.rng
	bosses.difficulty = clampi(mode_controller.config.difficulty, 0, 2)
	bosses.sequence = mode.bosses
	bosses.secret = mode.secret_boss
	var event_bosses: Array[BossData] = mode.event_bosses.duplicate()
	if map.boss != null and (not event_bosses.is_empty() or mode.salvage_run):
		event_bosses.append(map.boss)
	bosses.event_bosses = event_bosses
	waves.registry = enemies
	waves.pool = pool
	waves.state = game_state
	if mode.salvage_run:
		bosses.prewarm_boss(_finale(map))
	bosses.prewarm()
	var view: BossView = BossView.new()
	add_child(view)
	view.bind(bosses)
	bosses.armoury_break.connect(_open_armoury)
	bosses.armoury_break.connect(_restock_team)
	if NetSession.is_networked():
		if NetSession.is_authority():
			bosses.armoury_break.connect(func(title: String) -> void:
				NetSession.send_event(&"armoury", [title]))
	if mode_controller is BossRushMode:
		(mode_controller as BossRushMode).bosses = bosses
	var omens: Dictionary = {}
	var found: int = map.find_children("Omen_*", "Node3D", true, false).size()
	for node: Node in map.find_children("Omen_*", "Node3D", true, false):
		var omen: ShootTarget = node as ShootTarget
		omen.shot.connect(func(id: StringName) -> void:
			omens[id] = true
			omen.hide()
			if omens.size() >= found:
				bosses.secret_open = true
				Events.announced.emit("Something else has noticed you"))
	if not mode.event_bosses.is_empty() and not mode.salvage_run:
		Events.round_started.connect(func(round_number: int) -> void:
			var points: Array[SpawnPoint] = map.spawn_points()
			bosses.on_round_started(round_number,
					points[game_state.rng.randi_range(0, points.size() - 1)].global_position))


## A salvage run: its own generators from the seed, a shuffled map, a random start.
func _setup_run(config: MatchConfig, map: GameMap) -> void:
	var run: StaticRunMode = mode_controller as StaticRunMode
	var layout_rng: RandomNumberGenerator = _seeded(config.seed_value, 1)
	layout = LayoutShuffler.shuffle(map, layout_rng)
	run.plan(_seeded(config.seed_value, 2))
	var start_rng: RandomNumberGenerator = _seeded(config.seed_value, 3)
	salvage = SalvageSystem.new()
	salvage.name = "Salvage"
	simulation.add_child(salvage)
	var player: PlayerSim = players.get_player(players.peer_ids()[0])
	salvage.player = player
	salvage.enemies = enemies
	salvage.elements = elements
	salvage.economy = economy
	salvage.power_ups = power_ups
	salvage.barricades = power_ups.barricades
	salvage.rng = _seeded(config.seed_value, 4)
	salvage.luck = player.has_perk(&"salvage_luck")
	salvage.rerolls = 1 + int(player.has_perk(&"salvage_reroll")) \
			+ int(player.has_perk(&"salvage_reroll2"))
	var starter: String = RUN_STARTERS[start_rng.randi_range(0, RUN_STARTERS.size() - 1)]
	player.inventory.weapons.clear()
	player.weapons.give(WeaponState.create(Armoury.for_player(
			load("res://data/weapons/weapon_%s.tres" % starter) as WeaponData, player), player.modifiers))
	var owned: Array[CyberwareData] = []
	for implant: CyberwareData in Armoury.implants():
		var unlocked: bool = implant.unlock_chips == 0 \
				or config.unlocked_implants.has(String(implant.id))
		if unlocked and not config.pure_ruleset:
			owned.append(implant)
	if not owned.is_empty():
		var gift: CyberwareData = owned[start_rng.randi_range(0, owned.size() - 1)]
		if player.cyberware.can_install(gift):
			player.cyberware.install(gift)
	if player.has_perk(&"rare_card_start"):
		salvage.take(salvage.offer(SalvageCardData.Rarity.RARE)[0])
	_apply_heat(player, config.heat)
	waves.forced_type = null
	Events.round_started.connect(_on_run_round_started.bind(map))
	Events.round_cleared.connect(_on_run_round_cleared)


static func _seeded(seed_value: int, stream: int) -> RandomNumberGenerator:
	var made: RandomNumberGenerator = RandomNumberGenerator.new()
	made.seed = hash([seed_value, stream])
	return made


## Each level of Heat: tougher and faster Wired, then fewer drops and no regeneration.
func _apply_heat(player: PlayerSim, heat: int) -> void:
	waves.health_scale = 1.0 + 0.08 * heat
	waves.speed_scale = 1.0 + 0.03 * heat
	if heat >= 2:
		player.modifiers.add(StatModifier.create(StatIds.PLAYER_DAMAGE_TAKEN,
				StatModifier.Op.MULTIPLY, 0.05 * heat, &"heat", StatModifier.Source.OTHER))
	if heat >= 3:
		power_ups.chance = PowerUpSystem.CHANCE * 0.5
	if heat >= 5:
		player.health.regen_enabled = false


func _on_run_round_started(round_number: int, map: GameMap) -> void:
	var run: StaticRunMode = mode_controller as StaticRunMode
	var player: PlayerSim = salvage.player
	var anomaly: String = run.anomalies.get(round_number, "")
	var heat: int = mode_controller.config.heat
	waves.speed_scale = (1.0 + 0.03 * heat) * (1.25 if anomaly == "surge" else 1.0)
	waves.forced_type = null
	if anomaly == "glitch":
		for extra: EnemyData in waves.extra_enemies:
			if extra.id == &"glitcher":
				waves.forced_type = extra
	elif anomaly == "jackpot":
		power_ups.drop(player.global_position + Vector3(0.0, 0.0, -2.0))
	var dressing: Node = map.get_node_or_null("Dressing")
	if dressing != null and dressing.has_method(&"set_blackout"):
		dressing.call(&"set_blackout", anomaly == "blackout")
	if not anomaly.is_empty():
		Events.announced.emit(StaticRunMode.ANOMALY_NAMES[anomaly])
	if StaticRunMode.is_elite(round_number):
		_spawn_elite(round_number, map)


func _finale(map: GameMap) -> BossData:
	return map.boss if map.boss != null else FINALE


func _spawn_elite(round_number: int, map: GameMap) -> void:
	var finale: bool = round_number >= StaticRunMode.ROUNDS
	var choices: Array[BossData] = bosses.event_bosses
	var data: BossData = _finale(map) if finale else choices[salvage.rng.randi_range(0, choices.size() - 1)]
	var points: Array[SpawnPoint] = []
	for point: SpawnPoint in map.spawn_points():
		if map.is_open(point.zone) and point.barricade == null:
			points.append(point)
	var at: Vector3 = map.player_spawn.global_position + Vector3(0.0, 0.0, -5.0)
	if not points.is_empty():
		at = points[salvage.rng.randi_range(0, points.size() - 1)].global_position
	bosses.spawn(data, at, 0.7 if finale else 0.25 + 0.15 * floorf(round_number / 5.0))


func _on_run_round_cleared(round_number: int) -> void:
	salvage.end_round()
	if round_number >= StaticRunMode.ROUNDS:
		return
	salvage.offer(SalvageCardData.Rarity.RARE if StaticRunMode.is_elite(round_number) else 0)
	waves.held = true
	if _salvage_panel == null:
		_salvage_panel = SalvagePanel.new()
		_salvage_panel.system = salvage
		hud.get_parent().add_child(_salvage_panel)
		salvage.taken.connect(func(card: SalvageCardData) -> void:
			_note(&"salvage_take", String(card.id)))
		salvage.rerolled.connect(_note.bind(&"salvage_reroll", ""))
		_salvage_panel.closed.connect(func() -> void:
			_note(&"salvage_close", "")
			waves.held = false
			input_provider.capture_mouse(true))
	else:
		_salvage_panel.show()
	input_provider.capture_mouse(false)


## A menu choice, kept with the tick it happened on.
func _note(kind: StringName, value: String) -> void:
	if recorder != null:
		recorder.choose(ticks, kind, value)


## Does again what a menu did, for a replay.
func replay_choice(kind: StringName, value: String) -> void:
	match kind:
		&"salvage_take":
			for card: SalvageCardData in salvage.current.duplicate():
				if String(card.id) == value:
					salvage.take(card)
					return
		&"salvage_reroll":
			salvage.reroll()
		&"salvage_close":
			waves.held = false
		&"armoury_buff":
			if ArmouryPanel.BUFFS.has(value):
				ArmouryPanel.apply_buff(_local_player, value, ticks)
		&"armoury_swap":
			var implant: CyberwareData = Armoury.implant(StringName(value))
			if implant != null and _local_player.cyberware.can_install(implant):
				_local_player.cyberware.install(implant)
				if not implant.perk.is_empty():
					_local_player.perks[implant.perk] = true
		&"armoury_close":
			bosses.end_break()


## A break restores everyone, not only whoever is looking at the menu.
func _restock_team(_next_title: String) -> void:
	for player: PlayerSim in _player_list:
		if player == _local_player or player.health.is_dead():
			continue
		player.health.reset()
		for state: WeaponState in player.inventory.weapons:
			var fresh: WeaponState = WeaponState.create(state.weapon, player.modifiers)
			player.weapons.refill(state, fresh.ammo, fresh.reserve)
		player.inventory.set_grenades(InventoryComponent.MAX_GRENADES)


func open_armoury(next_title: String) -> void:
	_open_armoury(next_title)


func _open_armoury(next_title: String) -> void:
	if _armoury == null:
		_armoury = ArmouryPanel.new()
		hud.get_parent().add_child(_armoury)
		_armoury.hide()
		_armoury.chosen.connect(_note)
		_armoury.closed.connect(func() -> void:
			_note(&"armoury_close", "")
			bosses.end_break()
			input_provider.capture_mouse(true))
	_armoury.offer(_local_player, next_title, game_state.rng)
	_armoury.show()
	input_provider.capture_mouse(false)


func _check_victory() -> void:
	var run: StaticRunMode = mode_controller as StaticRunMode
	var cleared: bool = (bosses != null and bosses.won) or (run != null and run.won)
	if not cleared or game_over_screen.visible:
		return
	var result: MatchResult = mode_controller.check_end_condition()
	if result != null:
		_finish(result, local_player_id(), "Run complete" if run != null else "Gauntlet cleared")


func _finish(result: MatchResult, player_id: int, headline: String) -> void:
	if game_over_screen.visible:
		return
	if net != null and NetSession.is_authority():
		NetSession.send_event(&"finish", [result.round_reached, headline])
	if mode_controller is StaticRunMode:
		# The seed is shown so a run can be shared.
		headline = "%s   Seed %d" % [
				headline if not headline.is_empty() else "Run over at round %d" % result.round_reached,
				mode_controller.config.seed_value]
	hud.hide()
	view_model.hide()
	report_run()
	game_over_screen.open(result.round_reached, economy.get_points(player_id), stats, headline)
	input_provider.capture_mouse(false)


func _setup_quests(map: GameMap) -> void:
	quests.map = map
	quests.economy = economy
	quests.players = players
	var story: Array[QuestData] = []
	if _quests_on:
		story = map.quests
	quests.setup(story)
	for node: Node in map.find_children("*", "Node3D", true, false):
		if node is QuestTrigger:
			(node as QuestTrigger).director = quests
		elif node is ShootTarget:
			var target: ShootTarget = node as ShootTarget
			target.shot.connect(func(id: StringName) -> void:
				quests.fire(id)
				target.hide())
		elif node is Jukebox:
			var music: AudioStreamPlayer3D = node.get_node("Music")
			(node as Jukebox).played.connect(music.play)
	quests.boss_wanted.connect(_spawn_boss.bind(map))
	for quest: QuestData in story:
		for step: QuestStepData in quest.steps:
			if step.boss is BossData:
				bosses.prewarm_boss(step.boss as BossData)
			elif step.boss != null:
				pool.prewarm(step.boss, step.boss.max_alive)


func _spawn_boss(data: EnemyData, trigger_id: StringName, map: GameMap) -> void:
	var where: Node3D = map.find_child("Trigger_%s" % trigger_id, true, false) as Node3D
	if data is BossData:
		bosses.spawn(data as BossData, where.global_position + Vector3(0.0, 0.0, 2.0))
		return
	var enemy: EnemySim = pool.acquire(data.id)
	if enemy == null:
		return
	enemy.reset_for_spawn(waves.take_id(), data, data.health, data.tier_speeds[1],
			where.global_position + Vector3(0.0, 0.0, 2.0), null)
	enemies.add(enemy)
	Events.announced.emit("An echo of the Choir")


func _on_round_started(round_number: int, curve: RoundCurve) -> void:
	if waves.swarm:
		Events.announced.emit("Swarm")
	for player: PlayerSim in _player_list:
		player.melee_damage = curve.melee_damage(round_number)
		if round_number > 1:
			player.inventory.set_grenades(player.inventory.grenades + 1)


func _on_mission_select_requested(player_id: int) -> void:
	if _local_player != null and player_id == _local_player.net_id:
		mission_select.open()
		input_provider.capture_mouse(false)


func _close_mission_select() -> void:
	mission_select.hide()
	input_provider.capture_mouse(true)


func _menu_open() -> bool:
	return pause_menu.visible or mission_select.visible or (_screens != null and _screens.visible) \
			or (_armoury != null and _armoury.visible) \
			or (_salvage_panel != null and _salvage_panel.visible)


func _on_service_requested(player_id: int, service: StringName) -> void:
	if _local_player == null or player_id != _local_player.net_id:
		return
	if service == &"range":
		launch_requested.emit(&"training", &"training")
		return
	if service == &"av":
		var pad: Node3D = map_holder.find_child("MissionConsole", true, false) as Node3D
		_local_player.spawn_at(pad.global_position + Vector3(0.0, 0.1, 2.0), 0.0)
		return
	if _screens == null:
		_screens = HubScreens.new()
		hud.get_parent().add_child(_screens)
		_screens.closed.connect(func() -> void: input_provider.capture_mouse(true))
	if _screens.has_service(service):
		_screens.open(service)
		input_provider.capture_mouse(false)


func _equip(player: PlayerSim, mode: GameModeData, config: MatchConfig) -> void:
	player.rng = game_state.rng
	player.modifiers.pure_ruleset = config.pure_ruleset
	player.health.regen_enabled = mode.regen_enabled
	player.health.reset()
	player.weapons.enabled = mode.combat_enabled
	player.health.died.connect(_on_player_died.bind(player.net_id))
	var carried: Array[WeaponData] = mode.starting_weapons
	if mode.pick_weapons and not config.weapons.is_empty():
		carried = []
		for id: String in config.weapons:
			carried.append(load("res://data/weapons/weapon_%s.tres" % id) as WeaponData)
	for data: WeaponData in carried:
		player.inventory.give(
				WeaponState.create(Armoury.for_player(data, player), player.modifiers))


func _on_player_died(_killer_id: int, player_id: int) -> void:
	# A client only hears of deaths from the host.
	if not NetSession.is_authority():
		return
	Events.player_died.emit(player_id)
	if revives != null:
		revives.down(player_id)
		if not revives.everyone_down():
			Events.announced.emit("A teammate is down")
			return
		for id: int in players.peer_ids():
			mode_controller.on_player_died(id)
	else:
		mode_controller.on_player_died(player_id)
	var result: MatchResult = mode_controller.check_end_condition()
	if result == null:
		return
	var headline: String = ""
	if bosses != null and bosses.running_gauntlet():
		headline = "Fallen at boss %d" % bosses.fight_number()
	_finish(result, player_id, headline)


func _toggle_pause() -> void:
	if game_over_screen.visible:
		return
	if mission_select.visible:
		_close_mission_select()
		return
	if _screens != null and _screens.visible:
		_screens.close()
		return
	if _armoury != null and _armoury.visible:
		_armoury.close()
		return
	var paused: bool = not pause_menu.visible
	pause_menu.visible = paused
	hud.visible = not paused
	# A match with others in it cannot stop.
	get_tree().paused = paused and net == null
	input_provider.capture_mouse(not paused)
