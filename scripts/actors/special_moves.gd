class_name SpecialMoves
extends Node
## Moves that skills and implants unlock: dodge step, tactical sprint, ground pound and
## the slide-jump shockwave.

signal dodged
## A shockwave around the player; the ability system applies it.
signal shockwave(radius: float, damage: float)

const TAP_SECONDS: float = 0.25
const DODGE_SPEED: float = 20.0
const DODGE_SECONDS: float = 0.15
const DODGE_CHARGES: int = 2
const DODGE_RECHARGE: float = 3.0
const TACTICAL_SPEED: float = 9.0
const TACTICAL_SECONDS: float = 2.0
const TACTICAL_COOLDOWN: float = 4.0
const POUND_SPEED: float = 18.0
const POUND_RADIUS: float = 3.5
const POUND_DAMAGE: float = 60.0
const WAKE_RADIUS: float = 2.5

@export var player: PlayerSim

var charges: int = DODGE_CHARGES
var pounding: bool = false

var _recharge: float = 0.0
var _dodge_left: float = 0.0
var _dodge_direction: Vector3
var _tactical_left: float = 0.0
var _tactical_wait: float = 0.0
var _direction_tap: float = 10.0
var _sprint_tap: float = 10.0
var _last_direction: Vector2 = Vector2.ZERO
var _previous: int = 0
var _was_sliding: bool = false


func dodging() -> bool:
	return _dodge_left > 0.0


func step(command: PlayerCommand, delta: float) -> void:
	var pressed: int = command.buttons & ~_previous
	_previous = command.buttons
	_direction_tap += delta
	_sprint_tap += delta
	_tactical_left = maxf(_tactical_left - delta, 0.0)
	_tactical_wait = maxf(_tactical_wait - delta, 0.0)
	if charges < DODGE_CHARGES:
		_recharge += delta
		if _recharge >= DODGE_RECHARGE:
			_recharge = 0.0
			charges += 1
	_check_dodge(command)
	if _dodge_left > 0.0:
		_dodge_left -= delta
		player.velocity.x = _dodge_direction.x * DODGE_SPEED
		player.velocity.z = _dodge_direction.z * DODGE_SPEED
	_check_tactical(command, pressed)
	_check_pound(pressed)
	var sliding: bool = player.movement.state == PlayerMovement.State.SLIDE
	if _was_sliding and player.movement.state == PlayerMovement.State.AIR \
			and player.has_perk(&"wake_turbulence"):
		shockwave.emit(WAKE_RADIUS, 0.0)
	_was_sliding = sliding


## Two quick taps of the same direction.
func _check_dodge(command: PlayerCommand) -> void:
	var direction: Vector2 = Vector2.ZERO
	if command.move.length() > 0.5:
		direction = command.move.normalized().snapped(Vector2.ONE)
	if direction == _last_direction:
		return
	var came_from_rest: bool = _last_direction == Vector2.ZERO
	_last_direction = direction
	if direction == Vector2.ZERO or not came_from_rest:
		return
	if player.has_perk(&"dodge_step") and charges > 0 and _direction_tap < TAP_SECONDS \
			and player.is_on_floor():
		charges -= 1
		_dodge_left = DODGE_SECONDS
		_dodge_direction = Vector3(command.move.x, 0.0, command.move.y).rotated(
				Vector3.UP, player.yaw).normalized()
		dodged.emit()
	_direction_tap = 0.0


func _check_tactical(command: PlayerCommand, pressed: int) -> void:
	if pressed & PlayerCommand.Flag.SPRINT:
		if player.has_perk(&"tactical_sprint") and _sprint_tap < TAP_SECONDS \
				and _tactical_wait <= 0.0:
			_tactical_left = TACTICAL_SECONDS
			_tactical_wait = TACTICAL_COOLDOWN
		_sprint_tap = 0.0
	if _tactical_left <= 0.0 or not command.is_pressed(PlayerCommand.Flag.SPRINT) \
			or player.movement.state != PlayerMovement.State.SPRINT:
		return
	var horizontal: Vector2 = Vector2(player.velocity.x, player.velocity.z)
	horizontal = horizontal.normalized() * maxf(horizontal.length(), TACTICAL_SPEED)
	player.velocity.x = horizontal.x
	player.velocity.z = horizontal.y


## Crouch in the air to slam down.
func _check_pound(pressed: int) -> void:
	if pounding and player.is_on_floor():
		pounding = false
		shockwave.emit(POUND_RADIUS, POUND_DAMAGE)
	if pressed & PlayerCommand.Flag.CROUCH and player.has_perk(&"ground_pound") \
			and not player.is_on_floor():
		pounding = true
	if pounding:
		player.velocity.y = -POUND_SPEED
