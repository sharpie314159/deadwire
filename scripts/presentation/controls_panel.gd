class_name ControlsPanel
extends ProgressPanel
## Rebinding: pick an action, then press the key or button it should be on.

const ACTIONS: Dictionary[StringName, String] = {
	&"move_forward": "Forward", &"move_back": "Back", &"move_left": "Left",
	&"move_right": "Right", &"jump": "Jump", &"sprint": "Sprint", &"crouch": "Crouch / slide",
	&"fire": "Fire", &"aim": "Aim", &"reload": "Reload", &"interact": "Interact",
	&"melee": "Knife", &"grenade": "Grenade", &"swap_weapon": "Swap weapon",
	&"ability_1": "Ability 1", &"ability_2": "Ability 2", &"ability_3": "Ability 3",
	&"camera_toggle": "First / third person", &"shoulder_swap": "Swap shoulder",
}

var _waiting: StringName


func build() -> void:
	button(tabs, "Restore defaults", func() -> void:
		Settings.clear_bindings()
		redraw())


func refresh() -> void:
	header.text = "CONTROLS"
	clear(list)
	for action: StringName in ACTIONS:
		var text: String = "%s:   %s   |   %s" % [ACTIONS[action],
				InputGlyphs.label(action, false), InputGlyphs.label(action, true)]
		if action == _waiting:
			text = "%s:   press a key or button (Esc cancels)" % ACTIONS[action]
		button(list, text, _wait_for.bind(action))
	detail.text = "A keyboard or mouse press replaces the first column, a gamepad the second."


func close() -> void:
	Settings.save_settings()
	hide()
	closed.emit()


func _wait_for(action: StringName) -> void:
	_waiting = action
	redraw()


func _input(event: InputEvent) -> void:
	if _waiting.is_empty() or not is_visible_in_tree():
		return
	var motion: InputEventJoypadMotion = event as InputEventJoypadMotion
	var pressed: bool = event.is_pressed() and not event.is_echo()
	if motion != null:
		pressed = absf(motion.axis_value) > 0.6
	if not pressed:
		return
	get_viewport().set_input_as_handled()
	if not (event is InputEventKey and (event as InputEventKey).keycode == KEY_ESCAPE):
		Settings.rebind(_waiting, event)
	_waiting = &""
	redraw()
