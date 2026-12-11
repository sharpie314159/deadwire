extends SceneTree
## Measures the stress map: 24 enemies at round 40 with constant fire, vsync off.
## Run: godot --path . --resolution 1920x1080 -s tools/godot/perf_stress.gd

const WARMUP_SECONDS: float = 60.0
const MEASURE_SECONDS: float = 30.0


func _init() -> void:
	_run.call_deferred()


func _run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	var game: Node = (load("res://scenes/main/game_root.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var config: RefCounted = (load("res://scripts/core/match_config.gd") as GDScript).new()
	config.set("mode_id", &"survival")
	# Pass `-- lantern_row` to measure the atrium of the first map instead.
	var full_map: bool = "lantern_row" in OS.get_cmdline_user_args()
	var path: String = "res://scenes/maps/lantern_row/lantern_row.tscn" if full_map \
			else "res://scenes/maps/stress/stress.tscn"
	var map: Node = (load(path) as PackedScene).instantiate()
	if full_map:
		map.set("start_round", 20)
	game.call("start", config, map)
	var player: Node3D = game.get_node("Actors").get_child(0)
	if full_map:
		map.call("open_zone", &"atrium")
		for door: Node in map.find_children("Door*", "Node3D", true, false):
			(door.get("blocker") as CollisionObject3D).collision_layer = 0
		player.call("spawn_at", Vector3(0.0, 0.0, -14.0), 0.0)
	var health: Node = player.get_node("Health")
	health.set("max_health", 1.0e12)
	health.call("reset")
	var weapons: Node = player.get_node("Inventory")

	var frames: PackedFloat64Array = []
	var physics_ms: float = 0.0
	var most_alive: int = 0
	var start: int = Time.get_ticks_usec()
	var previous: int = start
	var tick: int = 0
	while true:
		await process_frame
		var now: int = Time.get_ticks_usec()
		var elapsed: float = (now - start) / 1.0e6
		tick += 1
		# Turn slowly, firing every few frames with endless ammunition.
		player.set("yaw", wrapf(elapsed, -PI, PI))
		var state: RefCounted = weapons.call("current")
		state.set("ammo", 12)
		if Engine.get_physics_frames() % 12 < 6:
			Input.action_press(&"fire")
		else:
			Input.action_release(&"fire")
		if elapsed > WARMUP_SECONDS:
			frames.append((now - previous) / 1000.0)
			physics_ms = maxf(physics_ms,
					Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0)
			most_alive = maxi(most_alive, game.get_node("Simulation/EnemyRegistry").call("alive_count"))
		previous = now
		if elapsed > WARMUP_SECONDS + MEASURE_SECONDS:
			break
	frames.sort()
	var total: float = 0.0
	for ms: float in frames:
		total += ms
	print("enemies alive: %d" % most_alive)
	print("average fps: %.0f" % (frames.size() * 1000.0 / total))
	print("99th percentile frame: %.2f ms, worst: %.2f ms" % [
			frames[int(frames.size() * 0.99)], frames[-1]])
	print("worst physics step: %.2f ms" % physics_ms)
	print("draw calls: %d, primitives: %d" % [
			Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
			Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)])
	root.get_texture().get_image().save_png("user://perf_stress.png")
	print(ProjectSettings.globalize_path("user://perf_stress.png"))
	quit()
