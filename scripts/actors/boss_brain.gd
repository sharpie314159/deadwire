class_name BossBrain
extends EnemyBrain
## A boss chases and swipes like any enemy, and between times uses its attacks.

signal telegraphed(attack: BossAttackData, at: Vector3, seconds: float)
signal landed(attack: BossAttackData, at: Vector3)
signal summoned(data: EnemyData, count: int, around: Vector3)
signal patch_laid(at: Vector3, radius: float, damage: float, seconds: float)
signal phase_changed(phase: int)
signal dodged_well(player: PlayerSim)

const CHARGE_SPEED: float = 11.0
const CHARGE_SECONDS: float = 1.1
const PATCH_SECONDS: float = 0.35
const BEAT_GAP: float = 0.8
const MAX_STUN: float = 0.6
const PULL: float = 4.0
## Damage multiplier by difficulty.
const DAMAGE_BY_DIFFICULTY: PackedFloat32Array = [1.0, 1.25, 1.5]

var phase: int = 0
var difficulty: int = 0
var rng: RandomNumberGenerator

var _attack_now: BossAttackData
var _windup: float = 0.0
var _marks: PackedVector3Array = []
var _beats_left: int = 0
var _charge_left: float = 0.0
var _charge_direction: Vector3
var _charge_hit: bool = false
var _trail_left: float = 0.0
var _patch_wait: float = 0.0
var _trail: BossAttackData
var _wait: Dictionary[BossAttackData, float] = {}


func boss() -> BossData:
	return enemy.data as BossData


func arm(level: int, source: RandomNumberGenerator) -> void:
	difficulty = level
	rng = source
	phase = 0
	_attack_now = null
	_charge_left = 0.0
	_trail_left = 0.0
	_wait.clear()
	var data: BossData = boss()
	# A short grace before the first attack of each kind.
	for attack: BossAttackData in data.attacks:
		_wait[attack] = minf(attack.cooldown, 3.0)
	_set_affinity()
	for child: Node in enemy.hitboxes.get_children():
		var hitbox: HitboxComponent = child as HitboxComponent
		if hitbox.location == data.weak_location:
			hitbox.part = HitboxComponent.HEAD
		elif hitbox.location == &"head":
			hitbox.part = HitboxComponent.TORSO


func step(tick: float, players: Array[PlayerSim], push: Vector3) -> void:
	if state == State.DEAD or state == State.SPAWN or boss() == null:
		super.step(tick, players, push)
		return
	var delta: float = tick * enemy.time_scale
	# Bosses shrug off most of a stun.
	enemy.status.stun_left = minf(enemy.status.stun_left, MAX_STUN)
	_check_phase()
	for attack: BossAttackData in _wait:
		_wait[attack] -= delta
	if _trail_left > 0.0:
		_lay_trail(delta)
	if enemy.status.is_stunned():
		_move(Vector3.ZERO, delta, push)
		return
	var target: PlayerSim = _nearest(players)
	if _charge_left > 0.0:
		_run_charge(delta, players)
	elif _attack_now != null:
		_wind_up(delta, players, push)
	elif target != null and state != State.CLIMB and _choose(target):
		pass
	else:
		super.step(tick, players, push)


## Bosses are never stuck; there is no replacing one.
func _watch_progress(_delta: float) -> void:
	pass


func _check_phase() -> void:
	var data: BossData = boss()
	var left: float = enemy.health.current / maxf(enemy.health.maximum(), 1.0)
	if phase < data.phase_thresholds.size() and left <= data.phase_thresholds[phase]:
		phase += 1
		_set_affinity()
		phase_changed.emit(phase)


func _set_affinity() -> void:
	var data: BossData = boss()
	if data.phase_affinities.is_empty():
		return
	enemy.affinity_id = StringName(data.phase_affinities[phase % data.phase_affinities.size()])


func _choose(target: PlayerSim) -> bool:
	var distance: float = _flat_distance(target.global_position)
	var ready: Array[BossAttackData] = []
	for attack: BossAttackData in boss().attacks:
		if _wait.get(attack, 0.0) <= 0.0 and phase >= attack.min_phase \
				and difficulty >= attack.min_difficulty and distance >= attack.reach_min \
				and distance <= attack.reach_max:
			ready.append(attack)
	if ready.is_empty():
		return false
	_begin(ready[rng.randi_range(0, ready.size() - 1)], target)
	return true


func _begin(attack: BossAttackData, target: PlayerSim) -> void:
	_attack_now = attack
	_windup = attack.telegraph
	_beats_left = attack.count
	_marks = PackedVector3Array()
	_face(target.global_position)
	var at: Vector3 = target.global_position
	match attack.kind:
		BossAttackData.Kind.SLAM, BossAttackData.Kind.CHARGE:
			_marks.append(at)
		BossAttackData.Kind.VOLLEY:
			_marks.append(at)
			for i: int in attack.count - 1:
				var turn: float = rng.randf() * TAU
				var spread: float = rng.randf_range(2.0, 6.0)
				_marks.append(at + Vector3(cos(turn), 0.0, sin(turn)) * spread)
		_:
			_marks.append(enemy.global_position)
	for mark: Vector3 in _marks:
		telegraphed.emit(attack, mark, attack.telegraph)
	attack_started.emit()


func _wind_up(delta: float, players: Array[PlayerSim], push: Vector3) -> void:
	_move(Vector3.ZERO, delta, push * 0.3)
	_windup -= delta
	if _windup > 0.0:
		return
	var attack: BossAttackData = _attack_now
	match attack.kind:
		BossAttackData.Kind.SHOCKWAVE:
			_land(attack, enemy.global_position)
			for player: PlayerSim in players:
				# The wave runs along the floor.
				if _within(player, enemy.global_position, attack.radius) and player.is_on_floor() \
						and player.movement.state != PlayerMovement.State.SLIDE:
					_hurt(player, attack.damage)
		BossAttackData.Kind.PULL:
			_land(attack, enemy.global_position)
			for player: PlayerSim in players:
				# A slide or a dodge slips out of it.
				if not _within(player, enemy.global_position, attack.radius) \
						or player.moves.dodging() \
						or player.movement.state == PlayerMovement.State.SLIDE:
					continue
				var towards: Vector3 = enemy.global_position - player.global_position
				towards.y = 0.0
				player.move_and_collide(towards.normalized() * minf(towards.length() - 1.5, PULL))
				_hurt(player, attack.damage)
		BossAttackData.Kind.SLAM, BossAttackData.Kind.VOLLEY:
			for mark: Vector3 in _marks:
				_land(attack, mark)
				for player: PlayerSim in players:
					if _within(player, mark, attack.radius):
						_hurt(player, attack.damage)
		BossAttackData.Kind.CHARGE:
			var offset: Vector3 = _marks[0] - enemy.global_position
			offset.y = 0.0
			_charge_direction = offset.normalized()
			_charge_left = CHARGE_SECONDS
			_charge_hit = false
		BossAttackData.Kind.SUMMON:
			_land(attack, enemy.global_position)
			summoned.emit(attack.summon, attack.count, enemy.global_position)
		BossAttackData.Kind.TRAIL:
			_trail = attack
			_trail_left = attack.seconds
			_patch_wait = 0.0
		BossAttackData.Kind.BEAT:
			_land(attack, enemy.global_position)
			for player: PlayerSim in players:
				if not _within(player, enemy.global_position, attack.radius):
					continue
				if player.moves.dodging() or player.movement.state == PlayerMovement.State.SLIDE:
					dodged_well.emit(player)
				else:
					_hurt(player, attack.damage)
			_beats_left -= 1
			if _beats_left > 0:
				_windup = BEAT_GAP
				telegraphed.emit(attack, enemy.global_position, BEAT_GAP)
				return
	_wait[attack] = attack.cooldown
	_attack_now = null


func _run_charge(delta: float, players: Array[PlayerSim]) -> void:
	_charge_left -= delta
	_face(enemy.global_position + _charge_direction)
	_move(_charge_direction * CHARGE_SPEED, delta, Vector3.ZERO)
	for player: PlayerSim in players:
		if not _charge_hit and _within(player, enemy.global_position, 1.4 * enemy.data.body_scale):
			_charge_hit = true
			_hurt(player, boss_charge_damage())
	if enemy.is_on_wall():
		_charge_left = 0.0


func boss_charge_damage() -> float:
	for attack: BossAttackData in boss().attacks:
		if attack.kind == BossAttackData.Kind.CHARGE:
			return attack.damage
	return 0.0


func _lay_trail(delta: float) -> void:
	_trail_left -= delta
	_patch_wait -= delta
	if _patch_wait <= 0.0:
		_patch_wait = PATCH_SECONDS
		patch_laid.emit(enemy.global_position, _trail.radius, _trail.damage, _trail.seconds)


func _land(attack: BossAttackData, at: Vector3) -> void:
	landed.emit(attack, at)


func _within(player: PlayerSim, at: Vector3, radius: float) -> bool:
	var offset: Vector3 = player.global_position - at
	return not player.health.is_dead() and Vector2(offset.x, offset.z).length() <= radius \
			and absf(offset.y) < 2.0


func _hurt(player: PlayerSim, damage: float) -> void:
	player.health.apply_damage(
			damage * DAMAGE_BY_DIFFICULTY[difficulty], enemy.net_id, &"torso")
