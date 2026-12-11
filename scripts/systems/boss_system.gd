class_name BossSystem
extends Node
## Authoritative boss fights: spawning, summons, live floor, twins, and the Gauntlet's order.

signal telegraphed(attack: BossAttackData, at: Vector3, seconds: float)
signal patch_laid(at: Vector3, radius: float, seconds: float)
signal boss_spawned(enemy: EnemySim)
## Between Gauntlet fights.
signal armoury_break(next_title: String)
signal gauntlet_won

const HEALTH_BY_DIFFICULTY: PackedFloat32Array = [1.0, 1.4, 1.8]
const SHIELD_RANGE: float = 7.0
const SHIELD_TAKEN: float = 0.15
const FIRST_WAIT: float = 4.0
const BUFF_SECONDS: float = 6.0
const PATCH_POOL: int = 48
const PATCH_PULSE: float = 0.4
const EVENT_ROUND: int = 25
const EVENT_GAP: int = 5
## Survival's drop-ins are weaker than the Gauntlet's.
const EVENT_HEALTH: float = 0.6

var enemies: EnemyRegistry
var pool: PoolManager
var waves: WaveDirector
var players: PlayerRegistry
var map: GameMap
var rng: RandomNumberGenerator
var difficulty: int = 0
## Gauntlet order; empty outside it.
var sequence: Array[BossData] = []
var secret: BossData
var event_bosses: Array[BossData] = []
var killed: int = 0
## The hidden boss's condition has been met.
var secret_open: bool = false
var in_break: bool = false
var won: bool = false

var _index: int = 0
var _wait: float = FIRST_WAIT
var _live: Array[EnemySim] = []
var _patches: Array[Dictionary] = []
var _patch_wait: float = PATCH_PULSE
var _sacs: Dictionary[EnemySim, float] = {}
var _buffs: Dictionary[PlayerSim, float] = {}
var _sharing: bool = false


func running_gauntlet() -> bool:
	return not sequence.is_empty()


## Bosses alive now, for the health bar.
func live() -> Array[EnemySim]:
	return _live


func fight_number() -> int:
	return _index + 1


func prewarm() -> void:
	var wanted: Array[BossData] = sequence.duplicate()
	wanted.append_array(event_bosses)
	if secret != null:
		wanted.append(secret)
	for data: BossData in wanted:
		prewarm_boss(data)


func prewarm_boss(data: BossData) -> void:
	if pool.free_count(data.id) == 0:
		pool.prewarm(data, 1)
	if data.twin != null:
		prewarm_boss(data.twin)
	for attack: BossAttackData in data.attacks:
		var minion: EnemyData = attack.summon
		while minion != null:
			if pool.free_count(minion.id) == 0:
				pool.prewarm(minion, minion.max_alive)
			minion = minion.hatch_into


func spawn(data: BossData, at: Vector3, health_scale: float = 1.0) -> EnemySim:
	var enemy: EnemySim = _place(data, at, data.health * health_scale
			* HEALTH_BY_DIFFICULTY[difficulty])
	if enemy == null:
		return null
	_adopt(enemy)
	if data.twin != null:
		var other: EnemySim = _place(data.twin, at + Vector3(8.0, 0.0, 0.0),
				enemy.health.maximum())
		if other != null:
			_adopt(other)
			_link(enemy, other)
			_link(other, enemy)
	Events.announced.emit("%s — %s" % [data.title, data.weak_hint])
	return enemy


func _place(data: EnemyData, at: Vector3, health: float) -> EnemySim:
	var enemy: EnemySim = pool.acquire(data.id)
	if enemy == null:
		return null
	enemy.time_scale = 1.0
	enemy.reset_for_spawn(waves.take_id(), data, health,
			data.tier_speeds[1] * data.speed_multiplier, at, null)
	enemies.add(enemy)
	return enemy


func _adopt(enemy: EnemySim) -> void:
	_live.append(enemy)
	var brain: BossBrain = enemy.brain as BossBrain
	brain.arm(difficulty, rng)
	if not brain.has_meta(&"wired"):
		brain.set_meta(&"wired", true)
		brain.telegraphed.connect(telegraphed.emit)
		brain.summoned.connect(_summon)
		brain.patch_laid.connect(_lay_patch)
		brain.dodged_well.connect(_reward_dodge)
		brain.phase_changed.connect(func(phase: int) -> void:
			Events.announced.emit("%s: phase %d" % [brain.boss().title, phase + 1]))
		enemy.died.connect(_on_boss_died.bind(enemy))
	boss_spawned.emit(enemy)


func _link(from: EnemySim, to: EnemySim) -> void:
	for link: Dictionary in from.health.damaged.get_connections():
		var existing: Callable = link["callable"]
		if existing.get_method() == &"_share":
			from.health.damaged.disconnect(existing)
	from.health.damaged.connect(_share.bind(to))


## Twins spend one health pool.
func _share(amount: float, source_id: int, zone: StringName, other: EnemySim) -> void:
	if _sharing or other.is_dead() or not other in _live:
		return
	_sharing = true
	var shielded: float = other.health.damage_taken
	other.health.damage_taken = 1.0
	other.health.apply_damage(amount, source_id, zone)
	other.health.damage_taken = shielded
	_sharing = false


func step(delta: float) -> void:
	if not NetSession.is_authority() or players == null:
		return
	_step_patches(delta)
	_step_sacs(delta)
	_step_buffs(delta)
	_step_shields()
	if running_gauntlet() and not won and not in_break and _live.is_empty():
		_wait -= delta
		if _wait <= 0.0:
			_next_fight()


func end_break() -> void:
	in_break = false
	_wait = 2.0


## Survival: now and then, late on, a boss drops in with the round.
func on_round_started(round_number: int, at: Vector3) -> void:
	if event_bosses.is_empty() or round_number < EVENT_ROUND \
			or (round_number - EVENT_ROUND) % EVENT_GAP != 0 or not _live.is_empty():
		return
	spawn(event_bosses[rng.randi_range(0, event_bosses.size() - 1)], at, EVENT_HEALTH)


func _current() -> BossData:
	if _index < sequence.size():
		return sequence[_index]
	return secret if secret_open and _index == sequence.size() else null


func _next_fight() -> void:
	var data: BossData = _current()
	if data == null:
		won = true
		gauntlet_won.emit()
		return
	waves.state.round_number = fight_number()
	var marker_name: String = "BossSpawn"
	if _index >= sequence.size() - 1 and map.find_child("FinalSpawn", true, false) != null:
		marker_name = "FinalSpawn"
		var arrival: Node3D = map.find_child("FinalPlayer", true, false) as Node3D
		for id: int in players.peer_ids():
			players.get_player(id).spawn_at(arrival.global_position, 0.0)
	var marker: Node3D = map.find_child(marker_name, true, false) as Node3D
	spawn(data, marker.global_position)


func _on_boss_died(_killer_id: int, enemy: EnemySim) -> void:
	if not enemy in _live:
		return
	_live.erase(enemy)
	# A twin cannot outlive the pool it shares.
	for other: EnemySim in _live.duplicate():
		var data: BossData = other.data as BossData
		if data != null and (data == (enemy.data as BossData).twin or data.twin == enemy.data):
			other.health.damage_taken = 1.0
			other.health.apply_damage(other.health.current, 0, &"torso")
	if not _live.is_empty():
		return
	killed += 1
	_patches.clear()
	if not running_gauntlet():
		return
	_index += 1
	if _current() != null:
		in_break = true
		armoury_break.emit(_current().title)
	else:
		_wait = 2.0


func _summon(data: EnemyData, count: int, around: Vector3) -> void:
	for i: int in count:
		var turn: float = TAU * i / count
		var at: Vector3 = around + Vector3(cos(turn), 0.0, sin(turn)) * 2.5
		var health: float = data.health if data.health > 0.0 else 120.0
		var enemy: EnemySim = _place(data, at, health)
		if enemy != null and data.hatch_into != null:
			_sacs[enemy] = data.hatch_seconds


func _step_sacs(delta: float) -> void:
	for sac: EnemySim in _sacs.keys():
		if sac.is_dead() or not sac.active:
			_sacs.erase(sac)
			continue
		_sacs[sac] -= delta
		if _sacs[sac] <= 0.0:
			_sacs.erase(sac)
			_summon(sac.data.hatch_into, sac.data.hatch_count, sac.global_position)
			sac.health.apply_damage(sac.health.current, 0, &"torso")


func _lay_patch(at: Vector3, radius: float, damage: float, seconds: float) -> void:
	if _patches.size() >= PATCH_POOL:
		_patches.pop_front()
	_patches.append({"at": at, "radius": radius, "damage": damage, "left": seconds})
	patch_laid.emit(at, radius, seconds)


func _step_patches(delta: float) -> void:
	_patch_wait -= delta
	var pulse: bool = _patch_wait <= 0.0
	if pulse:
		_patch_wait += PATCH_PULSE
	var hurt: Dictionary[PlayerSim, float] = {}
	for i: int in range(_patches.size() - 1, -1, -1):
		var patch: Dictionary = _patches[i]
		var left: float = patch["left"]
		patch["left"] = left - delta
		if left - delta <= 0.0:
			_patches.remove_at(i)
			continue
		if not pulse:
			continue
		var at: Vector3 = patch["at"]
		var radius: float = patch["radius"]
		var damage: float = patch["damage"]
		for id: int in players.peer_ids():
			var player: PlayerSim = players.get_player(id)
			var offset: Vector3 = player.global_position - at
			# Off the floor is out of reach.
			if Vector2(offset.x, offset.z).length() <= radius and absf(offset.y) < 0.4:
				hurt[player] = damage
	# Overlapping patches count once.
	for player: PlayerSim in hurt:
		player.health.apply_damage(hurt[player] * PATCH_PULSE, 0, &"torso")


func _reward_dodge(player: PlayerSim) -> void:
	player.modifiers.remove_source(&"perfect_dodge")
	player.modifiers.add(StatModifier.create(StatIds.WEAPON_DAMAGE, StatModifier.Op.MULTIPLY,
			0.25, &"perfect_dodge", StatModifier.Source.OTHER))
	_buffs[player] = BUFF_SECONDS
	Events.announced.emit("Perfect timing")


func _step_buffs(delta: float) -> void:
	for player: PlayerSim in _buffs.keys():
		_buffs[player] -= delta
		if _buffs[player] <= 0.0:
			_buffs.erase(player)
			player.modifiers.remove_source(&"perfect_dodge")


func _step_shields() -> void:
	for boss: EnemySim in _live:
		var data: BossData = boss.data as BossData
		if data == null or data.twin == null:
			continue
		for other: EnemySim in _live:
			if other.data == data.twin:
				var close: bool = boss.global_position.distance_to(other.global_position) \
						< SHIELD_RANGE
				var taken: float = SHIELD_TAKEN if close else 1.0
				boss.health.damage_taken = taken
				other.health.damage_taken = taken
