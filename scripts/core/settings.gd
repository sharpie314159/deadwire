extends Node
## User settings, persisted to user://. Input rebinding arrives in M9.

signal changed

enum Quality { LOW, MEDIUM, HIGH }
enum Gore { FULL, REDUCED, OFF }

const PATH: String = "user://settings.cfg"
## Setting name and the config section it is stored under.
const STORED: Dictionary[StringName, String] = {
	&"field_of_view": "video", &"quality": "video", &"fullscreen": "video",
	&"head_bob": "video", &"gore": "video", &"mouse_sensitivity": "input", &"crouch_toggle": "input",
	&"aim_toggle": "input", &"master_volume": "audio",
	&"sprint_toggle": "input", &"aim_assist": "input", &"aim_assist_curve": "input",
	&"music_volume": "audio", &"sfx_volume": "audio", &"screen_shake": "video",
	&"player_name": "access", &"captions": "access", &"colour_safe": "access", &"third_person": "video",
}

var field_of_view: float = 80.0
var quality: Quality = Quality.HIGH
var fullscreen: bool = false
var head_bob: bool = true
var gore: Gore = Gore.FULL
var mouse_sensitivity: float = 1.0
var crouch_toggle: bool = false
var aim_toggle: bool = false
var master_volume: float = 1.0
var music_volume: float = 0.6
var sfx_volume: float = 1.0
var sprint_toggle: bool = false
var screen_shake: bool = true
var captions: bool = false
## Warnings and markers drawn in colours that do not rely on red against green.
var colour_safe: bool = false
var third_person: bool = false
## Shown on score cards and in co-op.
var player_name: String = "Courier"
## Gamepad only: how much the look slows near a target, and how sharply.
var aim_assist: float = 0.4
var aim_assist_curve: float = 2.0
## Action name to the one key or button chosen over the default, as {type, code, value}.
var bindings: Dictionary = {}

## The defaults, so a binding can be undone.
var _defaults: Dictionary[StringName, Array] = {}


func _ready() -> void:
	for bus: StringName in [&"Music", &"SFX"]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	# Added here so the project file need not carry them.
	_add_action(&"camera_toggle", KEY_P, JOY_BUTTON_DPAD_DOWN)
	_add_action(&"shoulder_swap", KEY_H, JOY_BUTTON_MISC1)
	for action: StringName in InputMap.get_actions():
		_defaults[action] = InputMap.action_get_events(action)
	load_settings()
	apply()
	apply_bindings()


## Keeps the current values for anything the file does not contain.
func load_settings(path: String = PATH) -> void:
	var config: ConfigFile = ConfigFile.new()
	if config.load(path) != OK:
		return
	for key: StringName in STORED:
		set(key, config.get_value(STORED[key], key, get(key)))
	bindings = config.get_value("input", "bindings", {})
	_clamp()


func save_settings(path: String = PATH) -> Error:
	var config: ConfigFile = ConfigFile.new()
	for key: StringName in STORED:
		config.set_value(STORED[key], key, get(key))
	config.set_value("input", "bindings", bindings)
	return config.save(path)


## Changes one value, applies it and tells listeners.
func update(key: StringName, value: Variant) -> void:
	set(key, value)
	_clamp()
	apply()
	changed.emit()


## Pushes the values the engine itself holds.
func apply() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(master_volume, 0.0001)))
	AudioServer.set_bus_mute(0, master_volume <= 0.0)
	for entry: Array in [[&"Music", music_volume], [&"SFX", sfx_volume]]:
		var bus: StringName = entry[0]
		var index: int = AudioServer.get_bus_index(bus)
		var volume: float = entry[1]
		AudioServer.set_bus_volume_db(index, linear_to_db(maxf(volume, 0.0001)))
		AudioServer.set_bus_mute(index, volume <= 0.0)
	if not is_inside_tree() or DisplayServer.get_name() == "headless":
		return
	var viewport: Viewport = get_viewport()
	var scales: Array[float] = [0.67, 0.85, 1.0]
	var shadow_sizes: Array[int] = [1024, 2048, 4096]
	viewport.scaling_3d_scale = scales[quality]
	viewport.msaa_3d = Viewport.MSAA_2X if quality == Quality.HIGH else Viewport.MSAA_DISABLED
	RenderingServer.directional_shadow_atlas_set_size(shadow_sizes[quality], true)
	var mode: DisplayServer.WindowMode = DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen \
			else DisplayServer.WINDOW_MODE_WINDOWED
	if DisplayServer.window_get_mode() != mode:
		DisplayServer.window_set_mode(mode)


func _clamp() -> void:
	field_of_view = clampf(field_of_view, 70.0, 110.0)
	mouse_sensitivity = clampf(mouse_sensitivity, 0.1, 4.0)
	master_volume = clampf(master_volume, 0.0, 1.0)
	music_volume = clampf(music_volume, 0.0, 1.0)
	sfx_volume = clampf(sfx_volume, 0.0, 1.0)
	aim_assist = clampf(aim_assist, 0.0, 1.0)
	aim_assist_curve = clampf(aim_assist_curve, 0.5, 4.0)
	quality = clampi(quality, Quality.LOW, Quality.HIGH) as Quality
	gore = clampi(gore, Gore.FULL, Gore.OFF) as Gore


func _add_action(action: StringName, key: Key, pad: JoyButton) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	var pressed: InputEventKey = InputEventKey.new()
	pressed.physical_keycode = key
	InputMap.action_add_event(action, pressed)
	var button: InputEventJoypadButton = InputEventJoypadButton.new()
	button.button_index = pad
	InputMap.action_add_event(action, button)


## Replaces the keyboard-or-mouse binding, or the gamepad one, whichever `event` is.
func rebind(action: StringName, event: InputEvent) -> void:
	var stored: Dictionary = bindings.get_or_add(String(action), {})
	var pad: bool = event is InputEventJoypadButton or event is InputEventJoypadMotion
	var entry: Dictionary = {}
	if event is InputEventKey:
		entry = {"type": "key", "code": (event as InputEventKey).physical_keycode}
	elif event is InputEventMouseButton:
		entry = {"type": "mouse", "code": (event as InputEventMouseButton).button_index}
	elif event is InputEventJoypadButton:
		entry = {"type": "button", "code": (event as InputEventJoypadButton).button_index}
	elif event is InputEventJoypadMotion:
		var motion: InputEventJoypadMotion = event as InputEventJoypadMotion
		entry = {"type": "axis", "code": motion.axis, "value": signf(motion.axis_value)}
	else:
		return
	stored["pad" if pad else "keys"] = entry
	apply_bindings()


func clear_bindings() -> void:
	bindings.clear()
	apply_bindings()


func apply_bindings() -> void:
	for action: StringName in _defaults:
		InputMap.action_erase_events(action)
		var chosen: Dictionary = bindings.get(String(action), {})
		for event: InputEvent in _defaults[action]:
			var pad: bool = event is InputEventJoypadButton or event is InputEventJoypadMotion
			if not chosen.has("pad" if pad else "keys"):
				InputMap.action_add_event(action, event)
		for slot: String in chosen:
			var entry: Dictionary = chosen[slot]
			InputMap.action_add_event(action, _event(entry))


func _event(entry: Dictionary) -> InputEvent:
	var code: int = entry["code"]
	match entry["type"]:
		"key":
			var key: InputEventKey = InputEventKey.new()
			key.physical_keycode = code as Key
			return key
		"mouse":
			var mouse: InputEventMouseButton = InputEventMouseButton.new()
			mouse.button_index = code as MouseButton
			return mouse
		"button":
			var button: InputEventJoypadButton = InputEventJoypadButton.new()
			button.button_index = code as JoyButton
			return button
	var motion: InputEventJoypadMotion = InputEventJoypadMotion.new()
	motion.axis = code as JoyAxis
	var value: float = entry.get("value", 1.0)
	motion.axis_value = value
	return motion
