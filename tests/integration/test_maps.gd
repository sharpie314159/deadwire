extends GutTest
## Every mission map is complete, walkable and plays.

const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const MAPS: Array[String] = ["lantern_row", "cold_aisle", "helipad_9", "undertow", "glasshouse"]
const DELTA: float = 1.0 / 60.0


func test_every_map_is_complete() -> void:
	for id: String in MAPS:
		var problems: PackedStringArray = await MapChecker.check(get_tree(), id)
		assert_eq(", ".join(problems), "", id)


## Both modes start, a few seconds pass and the map's boss can arrive.
func test_every_map_plays() -> void:
	for id: String in MAPS:
		for mode: StringName in [&"survival", &"static_run"]:
			var game: GameRoot = GAME_ROOT.instantiate()
			var room: SubViewport = SubViewport.new()
			room.own_world_3d = true
			room.render_target_update_mode = SubViewport.UPDATE_DISABLED
			add_child(room)
			room.add_child(game)
			var config: MatchConfig = MatchConfig.new()
			config.mode_id = mode
			config.map_id = StringName(id)
			config.seed_value = 5
			var map: GameMap = (load("res://scenes/maps/%s/%s.tscn" % [id, id])
					as PackedScene).instantiate()
			game.start(config, map)
			game.set_physics_process(false)
			for i: int in 600:
				await get_tree().physics_frame
				game.tick(PlayerCommand.new(), DELTA)
			assert_gt(game.enemies.enemies.size(), 0, "%s %s has Wired" % [id, mode])
			if map.boss != null:
				var spawned: EnemySim = game.bosses.spawn(map.boss,
						map.player_spawn.global_position + Vector3(0.0, 0.0, -3.0))
				assert_not_null(spawned, id)
				for i: int in 600:
					await get_tree().physics_frame
					game.tick(PlayerCommand.new(), DELTA)
			room.queue_free()
			await get_tree().process_frame
