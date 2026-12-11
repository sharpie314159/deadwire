extends GutTest
## The hub's services, mission select, meals and secrets.

const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const MAP: PackedScene = preload("res://scenes/maps/aerie/aerie.tscn")

var _game: GameRoot
var _saved: Dictionary


func before_each() -> void:
	_saved = ProgressionService.profile.duplicate(true)
	_game = GAME_ROOT.instantiate()
	add_child_autofree(_game)
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = &"hub"
	var map: GameMap = MAP.instantiate()
	_game.start(config, map)
	_game.set_physics_process(false)


func after_each() -> void:
	ProgressionService.profile = _saved


func test_every_service_is_reachable() -> void:
	var found: Dictionary = {}
	for station: Node in _game.map_holder.find_children("*", "Node3D", true, false):
		if station is ServicePortal:
			found[(station as ServicePortal).service] = true
	for service: StringName in [&"gunsmith", &"cyberware", &"hacks", &"skills", &"contracts",
			&"stash", &"meal", &"arcade", &"settings", &"range", &"av"]:
		assert_true(found.has(service), String(service))


func test_a_service_opens_its_screen_and_pause_closes_it() -> void:
	var player_id: int = _game.local_player_id()
	for service: StringName in [&"skills", &"cyberware", &"hacks", &"contracts", &"stash",
			&"meal", &"gunsmith", &"arcade"]:
		Events.service_requested.emit(player_id, service)
		var screens: HubScreens = _game.find_children("*", "HubScreens", true, false)[0]
		assert_not_null(screens.current, String(service))
		assert_true(screens.visible)
		screens.current.hide()
		screens.current.emit_signal(&"closed")
		assert_false(screens.visible)


func test_the_console_lists_every_map_with_its_modes() -> void:
	var maps: Array[MapData] = MissionSelect.all_maps()
	assert_gte(maps.size(), 3)
	for map: MapData in maps:
		assert_true(ResourceLoader.exists(
				"res://scenes/maps/%s/%s.tscn" % [map.id, map.id]), String(map.id))
	watch_signals(_game.mission_select)
	_game.mission_select.open()
	_game.mission_select.launch()
	assert_signal_emitted_with_parameters(
			_game.mission_select, "launch_requested", [&"survival", &"lantern_row"])


func test_a_meal_is_a_small_modifier() -> void:
	assert_eq(Meals.modifier("noodles").source_type, StatModifier.Source.MEAL)
	assert_null(Meals.modifier(""))


func test_the_arcade_scores_and_ends() -> void:
	var arcade: ArcadePanel = ArcadePanel.new()
	add_child_autofree(arcade)
	for i: int in 30:
		arcade.advance(0.0, 1.0 / 60.0)
	assert_gt(arcade.score, 4.0)


func test_the_hub_has_a_parkour_loop_and_cats() -> void:
	assert_not_null(_game.map_holder.find_child("ParkourCourse", true, false))
	var cats: int = 0
	for node: Node in _game.map_holder.find_children("Cat_*", "Node3D", true, false):
		if node is HiddenFigurine:
			cats += 1
	assert_eq(cats, HiddenFigurine.TOTAL)
