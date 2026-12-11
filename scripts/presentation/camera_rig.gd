class_name CameraRig
extends Node3D
## First-person view of whatever aim pivot it is given. Only reads the simulation.

## How quickly the eye height catches up after crouching or standing.
const STANCE_SMOOTHING: float = 18.0
const SLIDE_ROLL: float = 0.07
const SLIDE_FOV: float = 1.09
const BOB_HEIGHT: float = 0.035
## Metres of travel per footfall.
const STRIDE: float = 1.9
const MAX_DIP: float = 0.22
## Third person: right of the shoulder, up and back.
const SHOULDER: Vector3 = Vector3(0.95, 0.15, 2.4)
const AIM_SHOULDER: Vector3 = Vector3(0.75, 0.08, 1.4)
## How far short of a wall the camera stops.
const WALL_MARGIN: float = 0.25

## A foot landed while walking or running.
signal stepped
signal landed(fall_speed: float)

@export var camera: Camera3D

var _body: Node3D
var _pivot: Node3D
var _eye_height: float = 0.0
var _player: PlayerSim
var _roll: float = 0.0
var _slide_fov: float = 1.0
var _distance: float = 0.0
var _bob: float = 0.0
var _dip: float = 0.0
var _fall_speed: float = 0.0
## Returns (yaw, pitch) not yet applied by the simulation. Unset for bots and tests.
var pending_look: Callable
var max_pitch: float = PI / 2.0
## Field of view multiplier, below 1 when aiming.
var zoom: float = 1.0
var third_person: bool = false
## 1 for the right shoulder, -1 for the left.
var shoulder_side: float = 1.0
var _side: float = 1.0


func _ready() -> void:
	camera.fov = Settings.field_of_view


func follow(body: Node3D, pivot: Node3D) -> void:
	_body = body
	_pivot = pivot
	_eye_height = pivot.position.y
	_player = body as PlayerSim
	camera.make_current()
	_process(0.0)


func _process(delta: float) -> void:
	if _pivot == null:
		return
	_move_effects(delta)
	camera.fov = Settings.field_of_view * zoom * _slide_fov
	_eye_height = lerpf(_eye_height, _pivot.position.y, 1.0 - exp(-STANCE_SMOOTHING * delta))
	var feet: Vector3 = _body.get_global_transform_interpolated().origin
	var look: Vector3 = _pivot.rotation
	if pending_look.is_valid():
		var ahead: Vector2 = pending_look.call()
		look.y += ahead.x
		look.x = clampf(look.x + ahead.y, -max_pitch, max_pitch)
	var height: float = _eye_height + _bob - _dip
	var basis_now: Basis = Basis.from_euler(Vector3(look.x, look.y, look.z + _roll))
	var eye: Vector3 = feet + Vector3.UP * height
	if third_person and _player != null:
		eye = _behind(eye, basis_now, delta)
	global_transform = Transform3D(basis_now, eye)


## The spring arm: out over the shoulder, drawn in by anything in the way.
func _behind(eye: Vector3, basis_now: Basis, delta: float) -> Vector3:
	_side = lerpf(_side, shoulder_side, 1.0 - exp(-12.0 * delta))
	var offset: Vector3 = SHOULDER.lerp(AIM_SHOULDER, _player.weapons.aim_amount)
	offset.x *= _side
	var wanted: Vector3 = eye + basis_now * offset
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			eye, wanted + (wanted - eye).normalized() * WALL_MARGIN, 1)
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return wanted
	var where: Vector3 = hit["position"]
	return eye + (where - eye) * maxf(1.0 - WALL_MARGIN / maxf(eye.distance_to(where), 0.01), 0.0)


## Slide lean and widening, head bob, footsteps and the dip on landing.
func _move_effects(delta: float) -> void:
	if _player == null:
		return
	var state: PlayerMovement.State = _player.movement.state
	var sliding: bool = state == PlayerMovement.State.SLIDE
	var blend: float = 1.0 - exp(-10.0 * delta)
	_roll = lerpf(_roll, SLIDE_ROLL if sliding else 0.0, blend)
	_slide_fov = lerpf(_slide_fov, SLIDE_FOV if sliding else 1.0, blend)

	var speed: float = Vector2(_player.velocity.x, _player.velocity.z).length()
	var airborne: bool = state == PlayerMovement.State.AIR
	var walking: bool = speed > 1.0 and not airborne and not sliding \
			and state != PlayerMovement.State.MANTLE and state != PlayerMovement.State.VAULT
	if walking:
		var before: int = floori(_distance / STRIDE)
		_distance += speed * delta
		if floori(_distance / STRIDE) != before:
			stepped.emit()
	var target: float = absf(sin(_distance / STRIDE * PI)) * BOB_HEIGHT if walking and Settings.head_bob else 0.0
	# Aiming holds the view still.
	_bob = lerpf(_bob, target * (1.0 - _player.weapons.aim_amount), blend)

	if airborne:
		_fall_speed = maxf(-_player.velocity.y, 0.0)
	elif _fall_speed > 0.0:
		if _fall_speed > 3.0:
			_dip = minf(_fall_speed * 0.02, MAX_DIP) if Settings.screen_shake else 0.0
			landed.emit(_fall_speed)
		_fall_speed = 0.0
	_dip *= exp(-9.0 * delta)
