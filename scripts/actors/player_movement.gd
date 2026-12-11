class_name PlayerMovement
extends Node
## Movement state machine. Depends only on the command, the previous state, the config
## and the modifiers, so a server or replay gets the same result. MANTLE and VAULT are
## entered by TraversalComponent, which can see the world.

signal movement_state_changed(state: State)

enum State { GROUND, SPRINT, CROUCH, AIR, SLIDE, MANTLE, VAULT }

@export var config: MovementConfig
@export var modifiers: ModifierStack

var state: State = State.GROUND
var crouching: bool = false
## Sprint ticks left. Negative until the first step fills it.
var stamina_ticks: int = -1

var _regen_wait_ticks: int = 0
var _regen_fraction: float = 0.0
var _exhausted: bool = false
var _previous_buttons: int = 0
var _slide_ticks: int = 0
var _slide_cooldown: int = 0
var _slide_speed: float = 0.0
var _slide_direction: Vector3 = Vector3.ZERO
var _since_sprint: int = 1000
var _crouch_buffer: int = 0
var _jump_buffer: int = 0
var _coyote: int = 0


## Returns the new velocity. `can_stand` is false while something is overhead.
func step(command: PlayerCommand, velocity: Vector3, yaw: float, on_floor: bool,
		can_stand: bool, delta: float, floor_normal: Vector3 = Vector3.UP) -> Vector3:
	var pressed: int = command.buttons & ~_previous_buttons
	_previous_buttons = command.buttons
	var horizontal: Vector3 = Vector3(velocity.x, 0.0, velocity.z)
	var wish: Vector3 = Vector3(command.move.x, 0.0, command.move.y).rotated(
			Vector3.UP, yaw).limit_length(1.0)
	_tick_timers(pressed, on_floor, delta)

	if state == State.SLIDE:
		var ended: bool = _slide_ticks <= 0 or not on_floor \
				or not command.is_pressed(PlayerCommand.Flag.CROUCH) \
				or (_slide_ticks < _ticks(config.slide_seconds, delta) - 2
						and horizontal.length() < config.crouch_speed)
		if ended:
			_end_slide(delta)
	elif _can_slide(command, horizontal, on_floor, delta):
		_start_slide(horizontal, delta)

	var sliding: bool = state == State.SLIDE
	crouching = sliding or command.is_pressed(PlayerCommand.Flag.CROUCH) \
			or (crouching and not can_stand)
	var sprinting: bool = _update_sprint(command, on_floor, delta)
	if sprinting:
		_since_sprint = 0

	var vertical: float = velocity.y - config.gravity * delta
	var jumped: bool = _jump_buffer > 0 and _coyote > 0 \
			and (not crouching or (sliding and can_stand))
	if jumped:
		var height: float = _stat(StatIds.MOVE_JUMP_HEIGHT, config.jump_height)
		vertical = sqrt(2.0 * config.gravity * height)
		_jump_buffer = 0
		_coyote = 0
		if sliding:
			# A slide-jump leaves with the slide's speed.
			_end_slide(delta)
			sliding = false
			crouching = false

	if sliding:
		horizontal = _slide_velocity(floor_normal, delta)
	elif on_floor and not jumped:
		horizontal = _ground_velocity(horizontal, wish, sprinting, delta)
	else:
		horizontal = _air_velocity(horizontal, wish, delta)
	horizontal = horizontal.limit_length(config.speed_cap)

	if jumped or not on_floor:
		_set_state(State.AIR)
	elif sliding:
		_set_state(State.SLIDE)
	elif crouching:
		_set_state(State.CROUCH)
	elif sprinting:
		_set_state(State.SPRINT)
	else:
		_set_state(State.GROUND)
	return Vector3(horizontal.x, vertical, horizontal.z)


## Hands control to a mantle or vault.
func begin_traversal(next: State) -> void:
	_slide_ticks = 0
	_jump_buffer = 0
	_coyote = 0
	crouching = false
	_set_state(next)


## Keeps button edges right while something else is moving the player.
func observe(command: PlayerCommand) -> void:
	_previous_buttons = command.buttons


func end_traversal() -> void:
	_set_state(State.GROUND)


func _tick_timers(pressed: int, on_floor: bool, delta: float) -> void:
	_slide_cooldown = maxi(_slide_cooldown - 1, 0)
	_slide_ticks = maxi(_slide_ticks - 1, 0)
	_since_sprint += 1
	_crouch_buffer = maxi(_crouch_buffer - 1, 0)
	_jump_buffer = maxi(_jump_buffer - 1, 0)
	_coyote = _ticks(config.coyote_seconds, delta) if on_floor else maxi(_coyote - 1, 0)
	if pressed & PlayerCommand.Flag.CROUCH:
		_crouch_buffer = _ticks(config.slide_buffer_seconds, delta)
	if pressed & PlayerCommand.Flag.JUMP:
		_jump_buffer = _ticks(config.jump_buffer_seconds, delta)


func _can_slide(command: PlayerCommand, horizontal: Vector3, on_floor: bool,
		delta: float) -> bool:
	if not on_floor or _slide_cooldown > 0 or _crouch_buffer <= 0 \
			or not command.is_pressed(PlayerCommand.Flag.CROUCH):
		return false
	var speed: float = horizontal.length()
	var sprinted: bool = _since_sprint <= _ticks(config.slide_buffer_seconds, delta)
	# Landing fast enough counts too, so slide-jumps chain.
	return speed > config.walk_speed and (sprinted or speed >= config.sprint_speed * 0.95)


func _start_slide(horizontal: Vector3, delta: float) -> void:
	_slide_ticks = _ticks(_stat(StatIds.MOVE_SLIDE_SECONDS, config.slide_seconds), delta)
	_slide_direction = horizontal.normalized()
	_slide_speed = maxf(horizontal.length(), config.slide_speed)
	_crouch_buffer = 0
	_set_state(State.SLIDE)


func _end_slide(delta: float) -> void:
	_slide_ticks = 0
	_slide_cooldown = _ticks(config.slide_cooldown_seconds, delta)
	_set_state(State.GROUND)


func _slide_velocity(floor_normal: Vector3, delta: float) -> Vector3:
	_slide_speed -= (config.slide_speed - config.slide_end_speed) / config.slide_seconds * delta
	# Downhill adds the part of gravity that points along the slide.
	var downhill: Vector3 = Vector3(floor_normal.x, 0.0, floor_normal.z)
	_slide_speed += config.gravity * downhill.dot(_slide_direction) * delta
	_slide_speed = clampf(_slide_speed, 0.0, config.speed_cap)
	return _slide_direction * _slide_speed


func _ground_velocity(horizontal: Vector3, wish: Vector3, sprinting: bool,
		delta: float) -> Vector3:
	var speed: float = _stat(StatIds.MOVE_WALK_SPEED, config.walk_speed)
	if crouching:
		speed = _stat(StatIds.MOVE_CROUCH_SPEED, config.crouch_speed)
	elif sprinting:
		speed = _stat(StatIds.MOVE_SPRINT_SPEED, config.sprint_speed)
	var current: float = horizontal.length()
	var sprint: float = _stat(StatIds.MOVE_SPRINT_SPEED, config.sprint_speed)
	# Momentum wears off slowly as long as you keep moving.
	if current > sprint + 0.05 and not crouching and not wish.is_zero_approx():
		var steered: Vector3 = (horizontal + wish * config.ground_acceleration * delta).normalized()
		return steered * move_toward(current, sprint, config.momentum_decay * delta)
	return horizontal.move_toward(wish * speed, config.ground_acceleration * delta)


## Strafing curves a jump but never adds speed beyond a walk.
func _air_velocity(horizontal: Vector3, wish: Vector3, delta: float) -> Vector3:
	if wish.is_zero_approx():
		return horizontal
	var limit: float = maxf(horizontal.length(),
			_stat(StatIds.MOVE_WALK_SPEED, config.walk_speed) * wish.length())
	return (horizontal + wish * config.air_acceleration * delta).limit_length(limit)


func _update_sprint(command: PlayerCommand, on_floor: bool, delta: float) -> bool:
	var capacity: int = roundi(
			_stat(StatIds.MOVE_SPRINT_STAMINA, config.sprint_stamina_seconds) / delta)
	if stamina_ticks < 0:
		stamina_ticks = capacity
	var held: bool = command.is_pressed(PlayerCommand.Flag.SPRINT)
	if not held:
		_exhausted = false
	# Sprinting needs forward movement.
	var sprinting: bool = held and on_floor and not crouching and not _exhausted \
			and command.move.y < -0.1 and stamina_ticks > 0 \
			and not command.is_pressed(PlayerCommand.Flag.AIM)

	if sprinting:
		stamina_ticks -= 1
		_exhausted = stamina_ticks == 0
		_regen_wait_ticks = roundi(config.stamina_regen_delay_seconds / delta)
	elif _regen_wait_ticks > 0:
		_regen_wait_ticks -= 1
	else:
		_regen_fraction += config.stamina_regen_per_second
		var whole: int = floori(_regen_fraction)
		_regen_fraction -= whole
		stamina_ticks = mini(stamina_ticks + whole, capacity)
	return sprinting


func _ticks(seconds: float, delta: float) -> int:
	return maxi(roundi(seconds / delta), 1)


func _stat(stat_id: StringName, base: float) -> float:
	return modifiers.get_stat(stat_id, base) if modifiers != null else base


func _set_state(next: State) -> void:
	if next == state:
		return
	state = next
	movement_state_changed.emit(state)


## Everything the next step depends on, for putting a predicted player back.
func capture() -> Array:
	return [state, crouching, stamina_ticks, _regen_wait_ticks, _regen_fraction, _exhausted,
			_previous_buttons, _slide_ticks, _slide_cooldown, _slide_speed, _slide_direction,
			_since_sprint, _crouch_buffer, _jump_buffer, _coyote]


func restore(saved: Array) -> void:
	if saved.size() != 15:
		return
	state = saved[0]
	crouching = saved[1]
	stamina_ticks = saved[2]
	_regen_wait_ticks = saved[3]
	_regen_fraction = saved[4]
	_exhausted = saved[5]
	_previous_buttons = saved[6]
	_slide_ticks = saved[7]
	_slide_cooldown = saved[8]
	_slide_speed = saved[9]
	_slide_direction = saved[10]
	_since_sprint = saved[11]
	_crouch_buffer = saved[12]
	_jump_buffer = saved[13]
	_coyote = saved[14]
