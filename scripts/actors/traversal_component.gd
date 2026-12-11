class_name TraversalComponent
extends Node
## Finds ledges in front of the player and carries them over: mantle (climb on top) and
## vault (hop across without losing speed). Tick-based; queries only the physics world.

const WORLD: int = 1
const BARRICADE: int = 1 << 7
## How far past the capsule a ledge can be.
const REACH: float = 0.3
const VAULT_DISTANCE: float = 1.9

var _ticks: int = 0
var _total: int = 0
var _from: Vector3
var _to: Vector3
var _vaulting: bool = false
var _exit_velocity: Vector3
var _ground_height: float = 0.0
var _push_ticks: int = 0


func is_active() -> bool:
	return _total > 0


## Starts a mantle or vault if the command asks for one and there is somewhere to go.
func try_start(command: PlayerCommand, player: PlayerSim, delta: float) -> bool:
	var config: MovementConfig = player.movement.config
	if player.is_on_floor():
		_ground_height = player.global_position.y
	else:
		_ground_height = minf(_ground_height, player.global_position.y)
	var forward: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, player.yaw)
	var pushing: bool = command.move.y < -0.5
	_push_ticks = _push_ticks + 1 if pushing and player.is_on_wall() else 0

	var speed: float = Vector2(player.velocity.x, player.velocity.z).length()
	var sprinting: bool = pushing and speed >= config.sprint_speed * 0.9 \
			and player.movement.state in [PlayerMovement.State.SPRINT, PlayerMovement.State.AIR]
	var jumping: bool = command.is_pressed(PlayerCommand.Flag.JUMP)
	var held_into: bool = _push_ticks >= roundi(config.mantle_hold_seconds / delta)
	if not (jumping or held_into or sprinting):
		return false

	var top: float = _ledge_height(player, forward)
	if is_nan(top):
		return false
	var rise: float = top - _ground_height
	if rise < config.mantle_min_height or rise > config.mantle_max_height \
			or top - player.global_position.y < 0.2:
		return false

	if sprinting and rise <= config.vault_max_height:
		var landing: Vector3 = player.global_position + forward * VAULT_DISTANCE
		landing.y = _ground_height
		var middle: Vector3 = player.global_position + forward * VAULT_DISTANCE * 0.5
		middle.y = top + 0.05
		if _fits(player, landing) and _fits(player, middle) and _has_floor(player, landing):
			_begin(player, landing, config.vault_seconds, true, forward * speed, delta)
			return true
	if not (jumping or held_into):
		return false
	var onto: Vector3 = player.global_position + forward * (config.radius + REACH + 0.1)
	onto.y = top + 0.02
	var above: Vector3 = player.global_position
	above.y = top + 0.02
	if not (_fits(player, onto) and _fits(player, above)):
		return false
	_begin(player, onto, config.mantle_seconds, false, forward * 1.5, delta)
	return true


func step(player: PlayerSim) -> void:
	_ticks += 1
	var progress: float = minf(float(_ticks) / _total, 1.0)
	var at: Vector3 = _from.lerp(_to, progress)
	if _vaulting:
		at.y += sin(progress * PI) * (player.movement.config.vault_max_height + 0.1)
	else:
		# Up first, then over, so the capsule clears the edge.
		at.y = lerpf(_from.y, _to.y, smoothstep(0.0, 0.65, progress))
		var across: float = smoothstep(0.35, 1.0, progress)
		at.x = lerpf(_from.x, _to.x, across)
		at.z = lerpf(_from.z, _to.z, across)
	player.global_position = at
	player.velocity = Vector3.ZERO
	if progress >= 1.0:
		player.velocity = _exit_velocity
		_ground_height = _to.y
		_total = 0
		player.movement.end_traversal()


func cancel() -> void:
	_total = 0
	_push_ticks = 0


func _begin(player: PlayerSim, to: Vector3, seconds: float, vaulting: bool,
		exit_velocity: Vector3, delta: float) -> void:
	_from = player.global_position
	_to = to
	_vaulting = vaulting
	_exit_velocity = exit_velocity
	_ticks = 0
	_total = maxi(roundi(seconds / delta), 1)
	_push_ticks = 0
	player.movement.begin_traversal(
			PlayerMovement.State.VAULT if vaulting else PlayerMovement.State.MANTLE)


## Height of a flat top just ahead, or NAN.
func _ledge_height(player: PlayerSim, forward: Vector3) -> float:
	var config: MovementConfig = player.movement.config
	var probe: Vector3 = player.global_position + forward * (config.radius + REACH)
	var highest: float = _ground_height + config.mantle_max_height + 0.05
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			Vector3(probe.x, highest, probe.z),
			Vector3(probe.x, _ground_height + config.mantle_min_height - 0.05, probe.z), WORLD)
	var hit: Dictionary = player.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return NAN
	var normal: Vector3 = hit["normal"]
	var point: Vector3 = hit["position"]
	return point.y if normal.y > 0.7 else NAN


## Whether a standing capsule has room with its feet at `at`. Windows count as solid.
func _fits(player: PlayerSim, at: Vector3) -> bool:
	var config: MovementConfig = player.movement.config
	var shape: CapsuleShape3D = CapsuleShape3D.new()
	shape.radius = config.radius - 0.02
	shape.height = config.stand_height - 0.04
	var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform = Transform3D(Basis.IDENTITY, at + Vector3.UP * (config.stand_height / 2.0))
	query.collision_mask = WORLD | BARRICADE
	return player.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func _has_floor(player: PlayerSim, at: Vector3) -> bool:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			at + Vector3.UP * 0.3, at + Vector3.DOWN * 0.4, WORLD)
	return not player.get_world_3d().direct_space_state.intersect_ray(query).is_empty()
