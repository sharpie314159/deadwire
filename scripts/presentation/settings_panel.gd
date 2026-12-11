class_name SettingsPanel
extends VBoxContainer
## The settings screen, shared by the title screen and the pause menu. Gamepad
## navigable. Saves when closed.

signal closed

const FONT_SIZE: int = 22

var _first: Control
var _back: Button


func _ready() -> void:
	add_theme_constant_override(&"separation", 4)
	_first = _slider("Field of view", &"field_of_view", 70.0, 110.0, 1.0)
	_slider("Mouse sensitivity", &"mouse_sensitivity", 0.1, 4.0, 0.05)
	_slider("Volume", &"master_volume", 0.0, 1.0, 0.05)
	_slider("Music", &"music_volume", 0.0, 1.0, 0.05)
	_slider("Effects", &"sfx_volume", 0.0, 1.0, 0.05)
	_slider("Gamepad aim assist", &"aim_assist", 0.0, 1.0, 0.05)
	_slider("Aim assist curve", &"aim_assist_curve", 0.5, 4.0, 0.25)
	_choice("Graphics", &"quality", ["Low", "Medium", "High"])
	_choice("Gore", &"gore", ["Full", "Reduced", "Off"])
	_check("Fullscreen", &"fullscreen")
	_check("Head bob", &"head_bob")
	_check("Third-person camera", &"third_person")
	_check("Crouch is a toggle", &"crouch_toggle")
	_check("Aim is a toggle", &"aim_toggle")
	_check("Sprint is a toggle", &"sprint_toggle")
	_check("Screen shake", &"screen_shake")
	_check("Captions", &"captions")
	_check("Colour-safe warnings", &"colour_safe")
	var controls: Button = Button.new()
	controls.text = "Rebind controls"
	controls.add_theme_font_size_override(&"font_size", FONT_SIZE)
	controls.pressed.connect(_open_controls.bind(controls))
	add_child(controls)
	_back = Button.new()
	_back.name = "SettingsBackButton"
	_back.text = "Back"
	_back.add_theme_font_size_override(&"font_size", FONT_SIZE)
	_back.pressed.connect(close)
	add_child(_back)


func _open_controls(from: Button) -> void:
	var panel: ControlsPanel = ControlsPanel.new()
	panel.top_level = true
	add_child(panel)
	panel.closed.connect(func() -> void:
		panel.queue_free()
		from.grab_focus())


func open() -> void:
	show()
	_first.grab_focus()


func close() -> void:
	Settings.save_settings()
	hide()
	closed.emit()


func _row(text: String, control: Control) -> void:
	var row: HBoxContainer = HBoxContainer.new()
	var label: Label = Label.new()
	label.text = text
	label.custom_minimum_size.x = 360.0
	label.add_theme_font_size_override(&"font_size", FONT_SIZE)
	control.custom_minimum_size.x = 320.0
	control.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(label)
	row.add_child(control)
	add_child(row)


func _slider(text: String, key: StringName, low: float, high: float, step: float) -> Control:
	var slider: HSlider = HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = step
	var value: float = Settings.get(key)
	slider.value = value
	slider.value_changed.connect(func(next: float) -> void: Settings.update(key, next))
	_row(text, slider)
	return slider


func _choice(text: String, key: StringName, options: Array[String]) -> void:
	var button: OptionButton = OptionButton.new()
	for option: String in options:
		button.add_item(option)
	var current: int = Settings.get(key)
	button.selected = current
	button.add_theme_font_size_override(&"font_size", FONT_SIZE)
	button.item_selected.connect(func(index: int) -> void: Settings.update(key, index))
	_row(text, button)


func _check(text: String, key: StringName) -> void:
	var box: CheckButton = CheckButton.new()
	var current: bool = Settings.get(key)
	box.button_pressed = current
	box.toggled.connect(func(on: bool) -> void: Settings.update(key, on))
	_row(text, box)
