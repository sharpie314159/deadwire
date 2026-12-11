extends Node
## Frame times on every mission map with a late round running, and a picture of each.
##   godot --path . res://tools/perf_maps.tscn -- <folder for screenshots>

const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const MAPS: Array[String] = ["lantern_row", "cold_aisle", "helipad_9", "undertow", "glasshouse"]
const SECONDS: float = 12.0
const WARM_UP: float = 4.0


func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	Engine.max_fps = 0
	var folder: String = OS.get_cmdline_user_args()[0]
	for id: String in MAPS:
		await _measure(id, folder)
	get_tree().quit()


func _measure(id: String, folder: String) -> void:
	var game: GameRoot = GAME_ROOT.instantiate()
	add_child(game)
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = &"survival"
	config.map_id = StringName(id)
	config.seed_value = 5
	var map: GameMap = (load("res://scenes/maps/%s/%s.tscn" % [id, id]) as PackedScene).instantiate()
	map.start_round = 20
	game.start(config, map)
	var player: PlayerSim = game.players.get_player(1)
	player.health.damage_taken = 0.0
	var times: PackedFloat32Array = []
	var elapsed: float = 0.0
	var last: int = Time.get_ticks_usec()
	while elapsed < SECONDS:
		await get_tree().process_frame
		var now: int = Time.get_ticks_usec()
		var frame: float = (now - last) / 1000000.0
		last = now
		elapsed += frame
		if elapsed > WARM_UP:
			times.append(frame)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(folder.path_join("map_%s.png" % id))
	times.sort()
	var total: float = 0.0
	for frame: float in times:
		total += frame
	print("PERF %s: %.0f fps, 99th %.2f ms, %d draws, %d Wired" % [id, times.size() / total,
			times[int(times.size() * 0.99)] * 1000.0,
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			game.enemies.enemies.size()])
	game.queue_free()
	await get_tree().process_frame
