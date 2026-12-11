extends GutTest


func test_physics_runs_at_60_ticks() -> void:
	assert_eq(Engine.physics_ticks_per_second, 60)


func test_every_action_has_keyboard_mouse_and_gamepad() -> void:
	var actions: int = 0
	for action: StringName in InputMap.get_actions():
		if action.begins_with("ui_"):
			continue
		actions += 1
		var pad: bool = false
		var desk: bool = false
		for event: InputEvent in InputMap.action_get_events(action):
			if event is InputEventJoypadButton or event is InputEventJoypadMotion:
				pad = true
			else:
				desk = true
		assert_true(pad, "%s has a gamepad binding" % action)
		# Mouse look is read as motion, not as an action.
		if not action.begins_with("look_"):
			assert_true(desk, "%s has a keyboard or mouse binding" % action)
	assert_gt(actions, 20)
