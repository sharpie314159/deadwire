class_name InputGlyphs
extends RefCounted
## The name of the button an action is on, for whichever device was last used.

const PAD_BUTTONS: PackedStringArray = [
	"A", "B", "X", "Y", "View", "Guide", "Menu", "L3", "R3", "LB", "RB",
	"D-Up", "D-Down", "D-Left", "D-Right"]
const PAD_AXES: PackedStringArray = [
	"Left stick", "Left stick", "Right stick", "Right stick", "LT", "RT"]
const MOUSE: Dictionary[int, String] = {1: "LMB", 2: "RMB", 3: "MMB", 4: "Wheel up",
		5: "Wheel down", 8: "Mouse 4", 9: "Mouse 5"}


static func label(action: StringName, gamepad: bool) -> String:
	for event: InputEvent in InputMap.action_get_events(action):
		var name: String = of_event(event)
		var pad: bool = event is InputEventJoypadButton or event is InputEventJoypadMotion
		if pad == gamepad and not name.is_empty():
			return name
	return "—"


static func of_event(event: InputEvent) -> String:
	if event is InputEventKey:
		var key: InputEventKey = event as InputEventKey
		var code: Key = key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode
		return OS.get_keycode_string(code)
	if event is InputEventMouseButton:
		var index: int = (event as InputEventMouseButton).button_index
		return MOUSE.get(index, "Mouse %d" % index)
	if event is InputEventJoypadButton:
		var button: int = (event as InputEventJoypadButton).button_index
		return PAD_BUTTONS[button] if button < PAD_BUTTONS.size() else "Button %d" % button
	if event is InputEventJoypadMotion:
		var axis: int = (event as InputEventJoypadMotion).axis
		return PAD_AXES[axis] if axis < PAD_AXES.size() else "Axis %d" % axis
	return ""
