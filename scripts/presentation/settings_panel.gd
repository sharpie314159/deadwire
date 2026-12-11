class_name SettingsPanel
extends VBoxContainer
## The settings screen, shared by the title screen, the pause menu and the hub. Options
## are grouped into tabs. Gamepad navigable: the tab bar takes focus first, so left and
## right switch pages and down enters one. Saves when closed.

signal closed

const ROW_HEIGHT: float = 52.0

var _tabs: TabContainer
var _page: VBoxContainer
var _back: Button


func _ready() -> void:
	add_theme_constant_override(&"separation", 14)
	custom_minimum_size = Vector2(880.0, 0.0)
	var heading: HBoxContainer = UiKit.hbox(self, 16)
	UiKit.label("SETTINGS", &"ScreenTitle", heading)
	var hint: Label = UiKit.label("Saved when you leave", &"MutedLabel", heading)
	hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_tabs = TabContainer.new()
	_tabs.custom_minimum_size = Vector2(880.0, 560.0)
	_tabs.get_tab_bar().focus_mode = Control.FOCUS_ALL
	add_child(_tabs)

	_add_page("Gameplay")
	_slider("Field of view", &"field_of_view", 70.0, 110.0, 1.0, "%d°")
	_slider("Mouse sensitivity", &"mouse_sensitivity", 0.1, 4.0, 0.05, "%.2f")
	_check("Head bob", &"head_bob")
	_check("Third-person camera", &"third_person")
	_choice("Gore", &"gore", ["Full", "Reduced", "Off"])

	_add_page("Video")
	_choice("Graphics", &"quality", ["Low", "Medium", "High"])
	_check("Fullscreen", &"fullscreen")
	_check("Screen shake", &"screen_shake")

	_add_page("Audio")
	_slider("Volume", &"master_volume", 0.0, 1.0, 0.05, "", true)
	_slider("Music", &"music_volume", 0.0, 1.0, 0.05, "", true)
	_slider("Effects", &"sfx_volume", 0.0, 1.0, 0.05, "", true)

	_add_page("Controls")
	_check("Crouch is a toggle", &"crouch_toggle")
	_check("Aim is a toggle", &"aim_toggle")
	_check("Sprint is a toggle", &"sprint_toggle")
	_slider("Gamepad aim assist", &"aim_assist", 0.0, 1.0, 0.05, "", true)
	_slider("Aim assist curve", &"aim_assist_curve", 0.5, 4.0, 0.25, "%.2f")
	var controls: Button = Button.new()
	controls.text = "REBIND CONTROLS"
	controls.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	controls.custom_minimum_size.x = 320.0
	controls.pressed.connect(_open_controls.bind(controls))
	_page.add_child(controls)

	_add_page("Accessibility")
	_check("Captions", &"captions")
	_check("Colour-safe warnings", &"colour_safe")

	var footer: HBoxContainer = UiKit.hbox(self, 16)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(spacer)
	_back = Button.new()
	_back.name = "SettingsBackButton"
	_back.text = "BACK"
	_back.theme_type_variation = &"AccentButton"
	_back.custom_minimum_size.x = 220.0
	_back.pressed.connect(close)
	footer.add_child(_back)


func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func open() -> void:
	show()
	_tabs.get_tab_bar().grab_focus()


func close() -> void:
	Settings.save_settings()
	hide()
	closed.emit()


func _open_controls(from: Button) -> void:
	var panel: ControlsPanel = ControlsPanel.new()
	panel.top_level = true
	add_child(panel)
	panel.closed.connect(func() -> void:
		panel.queue_free()
		from.grab_focus())


func _add_page(title: String) -> void:
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.name = title.to_upper()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	_tabs.add_child(scroll)
	_page = UiKit.vbox(scroll, 6)
	_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL


## One option: its name on the left, the control and any readout on the right.
func _row(text: String, control: Control, readout: Label = null) -> void:
	var row: PanelContainer = UiKit.panel(&"InsetPanel", _page)
	row.custom_minimum_size.y = ROW_HEIGHT
	var line: HBoxContainer = UiKit.hbox(row, 16)
	var label: Label = UiKit.label(text, &"", line)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if readout != null:
		readout.custom_minimum_size.x = 64.0
		readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		readout.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		line.add_child(readout)
	if not control is CheckButton:
		control.custom_minimum_size.x = 320.0
	control.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	line.add_child(control)


func _slider(text: String, key: StringName, low: float, high: float, step: float,
		format: String, percent: bool = false) -> Control:
	var slider: HSlider = HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = step
	var value: float = Settings.get(key)
	slider.value = value
	var readout: Label = UiKit.label("", &"ValueLabel")
	var show_value: Callable = func(next: float) -> void:
		readout.text = "%d%%" % roundi(next * 100.0) if percent else format % next
	show_value.call(value)
	slider.value_changed.connect(func(next: float) -> void:
		Settings.update(key, next)
		show_value.call(next))
	_row(text, slider, readout)
	return slider


func _choice(text: String, key: StringName, options: Array[String]) -> void:
	var button: OptionButton = OptionButton.new()
	for option: String in options:
		button.add_item(option)
	var current: int = Settings.get(key)
	button.selected = current
	button.item_selected.connect(func(index: int) -> void: Settings.update(key, index))
	_row(text, button)


func _check(text: String, key: StringName) -> void:
	var box: CheckButton = CheckButton.new()
	var current: bool = Settings.get(key)
	box.button_pressed = current
	box.size_flags_horizontal = Control.SIZE_SHRINK_END
	box.toggled.connect(func(on: bool) -> void: Settings.update(key, on))
	_row(text, box)
