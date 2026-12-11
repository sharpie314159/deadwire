class_name EnemyBrain
extends Node
## Enemy decisions: reach the window, tear it open, climb in, chase and attack.

signal attack_started
signal blinked

enum State { SPAWN, PATH_TO_BARRIER, BREACH, CLIMB, CHASE, ATTACK, DEAD }

const SPAWN_SECONDS: float = 0.4
const DEATH_SECONDS: float = 1.3
const GRAVITY: float = 20.0
const FALL_SPEED: float = 5.0
## Attackers back off to this, so they do not fill the player's view.
const STANDOFF_METRES: float = 1.1
const STANDOFF_SPEED: float = 3.0
const NEAR_METRES: float = 15.0
## Height difference an attack can still reach across. Below a ledge's 1.4 m.
const REACH_UP: float = 1.1
const STUCK_SECONDS: float = 12.0
const STUCK_METRES: float = 0.5
const HASTE: float = 1.7

@export var enemy: EnemySim

var state: State = State.SPAWN
var finished: bool = false
## Set when no progress is made; the director replaces the enemy.
var stuck: bool = false

var _barricade: Barricade
var _ticks: int = 0
var _repath_ticks: int = 0
var _cooldown_ticks: int = 0
var _climb_from: Vector3
var _climb_to: Vector3
var _climb_seconds: float = 1.0
var _floor_height: float = 0.0
var _progress_from: Vector3
var _progress_ticks: int = 0
var _bleed_ticks: int = 0
var _blink_ticks: int = 0
var _behaviour: EnemyBehaviour


func _ready() -> void:
	enemy.agent.link_reached.connect(_on_link_reached)


func reset(barricade: Barricade) -> void:
	_barricade = barricade
	finished = false
	stuck = false
	_ticks = 0
	_repath_ticks = 0
	_cooldown_ticks = 0
	_progress_ticks = 0
	_bleed_ticks = 0
	_blink_ticks = 0
	_behaviour = EnemyBehaviour.create(enemy.data.behaviour)
	_progress_from = enemy.global_position
	_floor_height = enemy.global_position.y
	state = State.SPAWN


func die() -> void:
	_floor_height = _climb_to.y if state == State.CLIMB else enemy.global_position.y
	if _barricade != null:
		_barricade.release(enemy.net_id)
	state = State.DEAD
	_ticks = 0


## Somewhere a player can reach, for anything this enemy leaves behind.
func pickup_point() -> Vector3:
	if _barricade != null and state in [State.SPAWN, State.PATH_TO_BARRIER, State.BREACH]:
		return _barricade.inside_point.global_position
	return Vector3(enemy.global_position.x, floor_height(), enemy.global_position.z)


## The floor under this enemy, even while it is climbing.
func floor_height() -> float:
	if state == State.CLIMB:
		return _climb_to.y
	return _floor_height if state == State.DEAD else enemy.global_position.y


## Advances one tick. `push` keeps neighbours apart.
func step(tick: float, players: Array[PlayerSim], push: Vector3) -> void:
	var delta: float = tick * enemy.time_scale
	_cooldown_ticks = maxi(_cooldown_ticks - 1, 0)
	if state == State.DEAD:
		_ticks += 1
		finished = _ticks >= roundi(DEATH_SECONDS / delta)
		# Killed in mid-climb: drop to the floor rather than hang in the air.
		if enemy.global_position.y > _floor_height:
			enemy.global_position.y = move_toward(
					enemy.global_position.y, _floor_height, FALL_SPEED * delta)
		return
	# Frozen or stunned: it can do nothing but stand there.
	if enemy.status.is_stunned() and state != State.CLIMB:
		_move(Vector3.ZERO, delta, push)
		return
	var target: PlayerSim = _nearest(players)
	enemy.haste_left = maxf(enemy.haste_left - delta, 0.0)
	if state == State.CHASE and _behaviour != null \
			and _behaviour.step(self, target, players, delta, push):
		_progress_ticks = 0
		return
	match state:
		State.SPAWN:
			_ticks += 1
			if _ticks >= roundi(SPAWN_SECONDS / delta):
				state = State.CHASE if _barricade == null else State.PATH_TO_BARRIER
		State.PATH_TO_BARRIER:
			var window: Vector3 = _barricade.outside_point.global_position
			if _flat_distance(window) < 0.7:
				state = State.BREACH
			else:
				_move_to(window, delta, push)
				_watch_progress(delta)
		State.BREACH:
			_move(Vector3.ZERO, delta, push * 0.3)
			_face(_barricade.global_position)
			if _barricade.planks > 0 and enemy.dismember.arms_lost() >= 2:
				_bleed_out(delta)
			elif _barricade.planks > 0:
				_barricade.tear(enemy.net_id,
						enemy.data.tear_interval * enemy.dismember.tear_time_multiplier(), delta)
			else:
				_barricade.release(enemy.net_id)
				_start_climb(_barricade.inside_point.global_position, enemy.data.climb_seconds)
		State.CLIMB:
			_climb(delta)
		State.CHASE:
			if target == null:
				_move(Vector3.ZERO, delta, push)
			elif _in_reach(target, 1.0):
				state = State.ATTACK
				_ticks = 0
				_progress_ticks = 0
				attack_started.emit()
			else:
				_move_to(target.global_position, delta, push)
				_watch_progress(delta)
				_step_blink(delta)
		State.ATTACK:
			_attack(target, delta, push)


## Jumps a short way along the path it is already following.
func _step_blink(delta: float) -> void:
	if enemy.data.blink_interval <= 0.0 or enemy.status.blocks_blink():
		return
	_blink_ticks += 1
	if _blink_ticks < roundi(enemy.data.blink_interval / delta):
		return
	_blink_ticks = 0
	var path: PackedVector3Array = enemy.agent.get_current_navigation_path()
	var at: Vector3 = enemy.global_position
	var left: float = enemy.data.blink_distance
	for i: int in range(enemy.agent.get_current_navigation_path_index(), path.size()):
		var step_length: float = at.distance_to(path[i])
		# Stops at height changes, which are climbed rather than skipped.
		if absf(path[i].y - enemy.global_position.y) > 0.6:
			break
		at = at.move_toward(path[i], left)
		left -= step_length
		if left <= 0.0:
			break
	enemy.global_position = at
	enemy.reset_physics_interpolation()
	blinked.emit()


func _attack(target: PlayerSim, delta: float, push: Vector3) -> void:
	if target == null:
		_move(Vector3.ZERO, delta, push)
		state = State.CHASE
		return
	var away: Vector3 = enemy.global_position - target.global_position
	away.y = 0.0
	var retreat: Vector3 = Vector3.ZERO
	var reach: float = enemy.data.attack_range * enemy.dismember.reach_multiplier()
	if away.length() < minf(STANDOFF_METRES, reach * 0.8):
		retreat = away.normalized() * STANDOFF_SPEED
	_move(retreat, delta, push)
	_face(target.global_position)
	if _cooldown_ticks > 0:
		return
	_ticks += 1
	if _ticks < roundi(enemy.data.attack_windup / delta):
		return
	# Stepping out of the swing in time avoids it.
	if _in_reach(target, 1.15):
		var damage: float = enemy.data.attack_damage * enemy.dismember.damage_multiplier()
		target.health.apply_damage(damage, enemy.net_id, &"torso")
	_cooldown_ticks = roundi(enemy.data.attack_cooldown / delta)
	state = State.CHASE


func _bleed_out(delta: float) -> void:
	_bleed_ticks += 1
	if _bleed_ticks >= roundi(enemy.data.dismember.no_arm_bleed_seconds / delta):
		enemy.health.apply_damage(enemy.health.current, 0, &"torso")


func _start_climb(to: Vector3, seconds: float) -> void:
	_climb_from = enemy.global_position
	_climb_to = to
	_climb_seconds = seconds
	_ticks = 0
	state = State.CLIMB


func _on_link_reached(details: Dictionary) -> void:
	if state != State.CHASE:
		return
	var exit: Vector3 = details["link_exit_position"]
	_start_climb(exit, enemy.data.mantle_seconds)


func _climb(delta: float) -> void:
	_ticks += 1
	var duration: int = maxi(roundi(_climb_seconds / delta), 1)
	var progress: float = minf(float(_ticks) / duration, 1.0)
	var at: Vector3 = _climb_from.lerp(_climb_to, progress)
	# Up and over: the height leads, so the body clears the lip.
	at.y = lerpf(_climb_from.y, _climb_to.y, minf(progress * 1.6, 1.0)) + sin(progress * PI) * 0.8
	enemy.global_position = at
	if progress >= 1.0:
		enemy.velocity = Vector3.ZERO
		_progress_from = at
		_progress_ticks = 0
		state = State.CHASE


## For behaviours: stay put this tick.
func stand(delta: float, push: Vector3) -> void:
	_move(Vector3.ZERO, delta, push)


func face(point: Vector3) -> void:
	_face(point)


func flat_distance(point: Vector3) -> float:
	return _flat_distance(point)


## Nothing solid between `height` up this body and the same height on the player.
func can_see(target: PlayerSim, height: float = 1.5) -> bool:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			enemy.global_position + Vector3.UP * height,
			target.global_position + Vector3.UP * height, 1)
	return enemy.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _move_to(goal: Vector3, delta: float, push: Vector3) -> void:
	_repath_ticks -= 1
	var moved_goal: bool = enemy.agent.target_position.distance_to(goal) > 2.0
	if _repath_ticks <= 0 or moved_goal:
		var near: bool = _flat_distance(goal) < NEAR_METRES
		_repath_ticks = roundi((0.5 if near else 2.0) / delta)
		enemy.agent.target_position = goal
	var next: Vector3 = enemy.agent.get_next_path_position()
	var offset: Vector3 = next - enemy.global_position
	offset.y = 0.0
	# At the end of the path (or before it exists) head straight for the goal.
	if offset.length() < 0.15:
		offset = goal - enemy.global_position
		offset.y = 0.0
	_face(enemy.global_position + offset)
	var speed: float = enemy.speed * enemy.dismember.speed_multiplier() \
			* enemy.status.speed_multiplier() * (HASTE if enemy.haste_left > 0.0 else 1.0)
	_move(offset.normalized() * speed, delta, push)


func _move(horizontal: Vector3, delta: float, push: Vector3) -> void:
	var fall: float = 0.0 if enemy.is_on_floor() else enemy.velocity.y - GRAVITY * delta
	var slowed: Vector3 = horizontal * enemy.time_scale
	enemy.velocity = Vector3(slowed.x + push.x, fall, slowed.z + push.z)
	enemy.move_and_slide()


func _watch_progress(delta: float) -> void:
	_progress_ticks += 1
	if _progress_ticks < roundi(STUCK_SECONDS / delta):
		return
	stuck = _flat_distance(_progress_from) < STUCK_METRES or enemy.global_position.y < -5.0
	_progress_from = enemy.global_position
	_progress_ticks = 0


func _face(point: Vector3) -> void:
	var offset: Vector3 = point - enemy.global_position
	if absf(offset.x) + absf(offset.z) > 0.01:
		enemy.rotation.y = atan2(-offset.x, -offset.z)


func _in_reach(target: PlayerSim, slack: float) -> bool:
	var reach: float = enemy.data.attack_range * enemy.dismember.reach_multiplier()
	return _flat_distance(target.global_position) <= reach * slack \
			and absf(target.global_position.y - enemy.global_position.y) <= REACH_UP


func _flat_distance(point: Vector3) -> float:
	var offset: Vector3 = point - enemy.global_position
	return Vector2(offset.x, offset.z).length()


func _nearest(players: Array[PlayerSim]) -> PlayerSim:
	var best: PlayerSim = null
	var best_distance: float = INF
	for player: PlayerSim in players:
		var distance: float = _flat_distance(player.global_position)
		if not player.health.is_dead() and distance < best_distance:
			best = player
			best_distance = distance
	return best
