extends GutTest

const MAIN: PackedScene = preload("res://scenes/main/main.tscn")
const MainScript: GDScript = preload("res://scripts/presentation/main.gd")


func test_title_shows_project_name() -> void:
	var main: Node = add_child_autofree(MAIN.instantiate())
	var title: Label = main.get_node("UI/TitleScreen").find_child("Title") as Label
	assert_eq(title.text, "DEADWIRE")


func test_play_loads_the_hub_and_a_mission_returns_to_it() -> void:
	var main: Node = add_child_autofree(MAIN.instantiate())
	var button: Button = main.get_node("UI/TitleScreen").find_child("PlayButton") as Button
	button.pressed.emit()
	await wait_for_signal(SceneLoader.scene_loaded, 5.0)
	var hub: GameRoot = main.get_node("GameRoot")
	assert_not_null(hub.map_holder.get_node_or_null("Aerie"))
	hub.mission_select.launch_requested.emit(&"survival", &"test_room")
	await wait_for_signal(SceneLoader.scene_loaded, 5.0)
	var game: GameRoot = main.get_node("GameRoot")
	assert_not_null(game.map_holder.get_node_or_null("TestRoom"))
	game.players.get_player(1).health.apply_damage(1000.0, 0, &"hazard")
	assert_true(game.game_over_screen.visible)
	game.game_over_screen.hub_requested.emit()
	await wait_for_signal(SceneLoader.scene_loaded, 5.0)
	var back: GameRoot = main.get_node("GameRoot")
	assert_not_null(back.map_holder.get_node_or_null("Aerie"))


func test_parses_command_line() -> void:
	var parsed: Dictionary = MainScript.call(
		"parse_arguments", PackedStringArray(["--smoke", "--map=test_map"]))
	assert_eq(parsed, {"smoke": "", "map": "test_map"})
