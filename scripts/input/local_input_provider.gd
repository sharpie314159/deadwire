class_name LocalInputProvider
extends Node
## The only place devices are read. Turns them into one PlayerCommand per tick.

signal pause_pressed
signal debug_pressed
signal camera_toggled
signal shoulder_swapped
signal device_changed(gamepad: bool)

const MOUSE_RADIANS_PER_PIXEL: float = 0.0022
const STICK_RADIANS_PER_SECOND: float = 3.0
const BUTTONS: Dictionary[StringName, PlayerCommand.Flag] = {
	&"fire": PlayerCommand.Flag.FIRE, &"aim": PlayerCommand.Flag.AIM,
	&"reload": PlayerCommand.Flag.RELOAD, &"interact": PlayerCommand.Flag.INTERACT,
	&"sprint": PlayerCommand.Flag.SPRINT, &"crouch": PlayerCommand.Flag.CROUCH,
	&"jump": PlayerCommand.Flag.JUMP, &"melee": PlayerCommand.Flag.MELEE,
	&"grenade": PlayerCommand.Flag.GRENADE, &"swap_weapon": PlayerCommand.Flag.SWAP,
	&"ability_1": PlayerCommand.Flag.ABILITY_1, &"ability_2": PlayerCommand.Flag.ABILITY_2,
	&"ability_3": PlayerCommand.Flag.ABILITY_3,
}

## Slows the look while zoomed in. Set by the presentation.
var look_scale: float = 1.0

## True while the last thing touched was a gamepad.
var gamepad: bool = false
## Gamepad aim assist: 0 away from any target, 1 dead on it. Set by the presentation.
var on_target: float = 0.0

var _sprinting: bool = false
var _mouse_motion: Vector2 = Vector2.ZERO
var _tick: int = 0
var _crouched: bool = false
var _aiming: bool = false


func _input(event: InputEvent) -> void:
	var motion: InputEventJoypadMotion = event as InputEventJoypadMotion
	if event is InputEventJoypadButton or (motion != null and absf(motion.axis_value) > 0.5):
		_set_device(true)
	elif event is InputEventKey or event is InputEventMouseButton:
		_set_device(false)


func _set_device(pad: bool) -> void:
	if pad != gamepad:
		gamepad = pad
		device_changed.emit(pad)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"camera_toggle"):
		camera_toggled.emit()
	elif event.is_action_pressed(&"shoulder_swap"):
		shoulder_swapped.emit()
	if event is InputEventKey and event.is_pressed() and (event as InputEventKey).keycode == KEY_F3:
		debug_pressed.emit()
	var motion: InputEventMouseMotion = event as InputEventMouseMotion
	if event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		pause_pressed.emit()
	elif motion != null and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		# Screen pixels, so look speed does not depend on window scaling.
		_mouse_motion += motion.screen_relative


func capture_mouse(captured: bool) -> void:
	_mouse_motion = Vector2.ZERO
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if captured else Input.MOUSE_MODE_VISIBLE


## Look turned since the last command, as (yaw, pitch). The camera adds it so that
## turning is as smooth as the frame rate, not the tick rate.
func pending_look() -> Vector2:
	var tick: float = 1.0 / Engine.physics_ticks_per_second
	return _look(Engine.get_physics_interpolation_fraction() * tick)


func build_command(delta: float) -> PlayerCommand:
	var command: PlayerCommand = PlayerCommand.new()
	_tick += 1
	command.tick = _tick
	command.move = Input.get_vector(&"move_left", &"move_right", &"move_forward", &"move_back")
	command.look_delta = _look(delta)
	_mouse_motion = Vector2.ZERO
	for action: StringName in BUTTONS:
		if Input.is_action_pressed(action):
			command.buttons |= BUTTONS[action]
	_apply_toggles(command)
	return command


func _look(stick_seconds: float) -> Vector2:
	var stick: Vector2 = Input.get_vector(&"look_left", &"look_right", &"look_up", &"look_down")
	var assist: float = 1.0
	if gamepad:
		assist = 1.0 - Settings.aim_assist * pow(on_target, Settings.aim_assist_curve)
	return -(_mouse_motion * MOUSE_RADIANS_PER_PIXEL
			+ stick * STICK_RADIANS_PER_SECOND * stick_seconds * assist) \
			* Settings.mouse_sensitivity * look_scale


## Turns presses into held buttons, so the simulation only ever sees "held".
func _apply_toggles(command: PlayerCommand) -> void:
	if Settings.crouch_toggle:
		if Input.is_action_just_pressed(&"crouch"):
			_crouched = not _crouched
		# Jumping or sprinting stands up.
		elif Input.is_action_just_pressed(&"jump") or Input.is_action_just_pressed(&"sprint"):
			_crouched = false
		command.buttons &= ~PlayerCommand.Flag.CROUCH
		if _crouched:
			command.buttons |= PlayerCommand.Flag.CROUCH
	if Settings.sprint_toggle:
		if Input.is_action_just_pressed(&"sprint"):
			_sprinting = not _sprinting
		elif Input.is_action_just_pressed(&"crouch") or command.move.y > -0.1:
			_sprinting = false
		command.buttons &= ~PlayerCommand.Flag.SPRINT
		if _sprinting:
			command.buttons |= PlayerCommand.Flag.SPRINT
	if Settings.aim_toggle:
		if Input.is_action_just_pressed(&"aim"):
			_aiming = not _aiming
		elif Input.is_action_just_pressed(&"sprint"):
			_aiming = false
		command.buttons &= ~PlayerCommand.Flag.AIM
		if _aiming:
			command.buttons |= PlayerCommand.Flag.AIM
