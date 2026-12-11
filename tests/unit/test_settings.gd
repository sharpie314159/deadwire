extends GutTest

const PATH: String = "user://test_settings.cfg"
const SettingsScript: GDScript = preload("res://scripts/core/settings.gd")


func after_each() -> void:
	DirAccess.remove_absolute(PATH)


func test_values_survive_save_and_load() -> void:
	var saved: Node = SettingsScript.new()
	autofree(saved)
	saved.set("field_of_view", 95.0)
	var result: Error = saved.call("save_settings", PATH)
	assert_eq(result, OK)
	var loaded: Node = SettingsScript.new()
	autofree(loaded)
	loaded.call("load_settings", PATH)
	var field_of_view: float = loaded.get("field_of_view")
	assert_eq(field_of_view, 95.0)


func test_out_of_range_values_are_clamped() -> void:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("video", "field_of_view", 500.0)
	config.set_value("audio", "master_volume", -3.0)
	config.save(PATH)
	var loaded: Node = SettingsScript.new()
	autofree(loaded)
	loaded.call("load_settings", PATH)
	var field_of_view: float = loaded.get("field_of_view")
	var volume: float = loaded.get("master_volume")
	assert_eq(field_of_view, 110.0)
	assert_eq(volume, 0.0)


func test_crouch_toggle_holds_after_release() -> void:
	var provider: LocalInputProvider = LocalInputProvider.new()
	add_child_autofree(provider)
	Settings.crouch_toggle = true
	await get_tree().physics_frame
	Input.action_press(&"crouch")
	# A scripted press counts as "just pressed" on the next physics frame.
	await get_tree().physics_frame
	provider.build_command(1.0 / 60.0)
	Input.action_release(&"crouch")
	await get_tree().physics_frame
	await get_tree().physics_frame
	var held: PlayerCommand = provider.build_command(1.0 / 60.0)
	Settings.crouch_toggle = false
	assert_true(held.is_pressed(PlayerCommand.Flag.CROUCH))
