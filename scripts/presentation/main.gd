extends Node
## Boot scene: shows the title screen and swaps in maps.
## After `--`: `--mode=<id> --map=<id>` skips the menu, `--smoke` quits once booted.

const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const HUB_MODE: StringName = &"hub"
const HUB_MAP: StringName = &"aerie"
const SMOKE_FRAMES: int = 30

var _game: GameRoot = null
var _config: MatchConfig = null
var _smoke: bool = false
var _options: Dictionary = {}
var _flight: FlightOverlay
var _music: MusicPlayer

@onready var _title_screen: TitleScreen = %TitleScreen


func _enter_tree() -> void:
	NeonTheme.install()


func _ready() -> void:
	_music = MusicPlayer.new()
	add_child(_music)
	_music.play(&"hub")
	_title_screen.play_requested.connect(_launch.bind(HUB_MODE, HUB_MAP))
	_title_screen.quit_requested.connect(get_tree().quit)
	NetSession.match_requested.connect(_launch_co_op)
	NetSession.left.connect(_on_left_session)
	SceneLoader.scene_loaded.connect(_on_scene_loaded)
	SceneLoader.load_failed.connect(_on_load_failed)
	_show_title()
	_handle_arguments(OS.get_cmdline_user_args())


static func map_path(map_id: String) -> String:
	return "res://scenes/maps/%s/%s.tscn" % [map_id, map_id]


## Turns `--key=value` arguments into a Dictionary; bare flags map to "".
static func parse_arguments(arguments: PackedStringArray) -> Dictionary:
	var parsed: Dictionary = {}
	for argument: String in arguments:
		var parts: PackedStringArray = argument.trim_prefix("--").split("=", true, 1)
		parsed[parts[0]] = parts[1] if parts.size() > 1 else ""
	return parsed


func _handle_arguments(arguments: PackedStringArray) -> void:
	var parsed: Dictionary = parse_arguments(arguments)
	_smoke = parsed.has("smoke")
	if parsed.has("mode") or parsed.has("map"):
		var mode: String = parsed.get("mode", "")
		var map_id: String = parsed.get("map", "")
		if not ResourceLoader.exists(GameRoot.MODE_PATH % mode) \
				or not ResourceLoader.exists(map_path(map_id)):
			_fail("Unknown mode or map: mode='%s' map='%s'" % [mode, map_id])
			return
		_title_screen.hide()
		_launch(StringName(mode), StringName(map_id))
	elif _smoke:
		_finish_smoke("title screen reached")


func _launch(mode_id: StringName, map_id: StringName) -> void:
	if _game != null or SceneLoader.is_loading():
		return
	_config = MatchConfig.new()
	_config.mode_id = mode_id
	_config.map_id = map_id
	_config.seed_value = randi()
	var typed_seed: String = _options.get("seed", "")
	if not typed_seed.is_empty():
		_config.seed_value = int(typed_seed) if typed_seed.is_valid_int() else hash(typed_seed)
	_config.difficulty = _options.get("difficulty", 0)
	_config.heat = _options.get("heat", 0)
	_config.pure_ruleset = _options.get("pure", false)
	_config.weapons = _options.get("weapons", PackedStringArray())
	ProgressionService.fill_config(_config)
	SceneLoader.request(map_path(map_id))


func _launch_co_op(setup: Dictionary) -> void:
	if _game != null:
		_show_title()
	_config = MatchConfig.from_setup(setup)
	_options = {}
	SceneLoader.request(map_path(String(_config.map_id)))


## Losing the others ends a co-op match.
func _on_left_session(_reason: String) -> void:
	if _game != null and _game.net != null:
		_show_title()
		_title_screen.open_lobby()


func _restart() -> void:
	_change_match(_config.mode_id, _config.map_id)


func _change_match(mode_id: StringName, map_id: StringName) -> void:
	# Leaving the mission leaves the others too.
	NetSession.leave()
	_options = {} if _game == null or mode_id == HUB_MODE \
			else _game.mission_select.options.duplicate()
	if _flight == null:
		_flight = FlightOverlay.new()
		$UI.add_child(_flight)
	_flight.begin(mode_id == HUB_MODE)
	_show_title()
	_launch(mode_id, map_id)


func _show_title() -> void:
	if _game != null:
		remove_child(_game)
		_game.queue_free()
		_game = null
	_title_screen.show()
	_music.play(&"hub")


func _process(_delta: float) -> void:
	if _game == null or _config == null or _config.mode_id == HUB_MODE:
		return
	var fighting: bool = _game.bosses != null and not _game.bosses.live().is_empty()
	_music.play(&"boss" if fighting else &"combat")


func _on_scene_loaded(scene: PackedScene) -> void:
	var map: GameMap = scene.instantiate() as GameMap
	_game = GAME_ROOT.instantiate() as GameRoot
	add_child(_game)
	_game.quit_requested.connect(func() -> void:
		_show_title()
		NetSession.leave())
	_game.run_finished.connect(ProgressionService.apply_run)
	_game.restart_requested.connect(_restart)
	_game.hub_requested.connect(_change_match.bind(HUB_MODE, HUB_MAP))
	_game.launch_requested.connect(_change_match)
	_game.start(_config, map)
	_title_screen.hide()
	if _flight != null:
		_flight.land()
	if _smoke:
		_finish_smoke("map loaded: %s" % map.name)


func _on_load_failed(path: String) -> void:
	_fail("Could not load scene: %s" % path)


func _fail(message: String) -> void:
	push_error(message)
	if _smoke:
		get_tree().quit(1)


func _finish_smoke(reached: String) -> void:
	for i: int in SMOKE_FRAMES:
		await get_tree().process_frame
	print("SMOKE OK: %s" % reached)
	get_tree().quit()
