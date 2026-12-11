extends GutTest
## Ranking, cards, and the promise they rest on: the same commands play the same match.

const DELTA: float = 1.0 / 60.0
const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const MAP: PackedScene = preload("res://scenes/maps/test_room/test_room.tscn")
const FOLDER: String = "user://test_leaderboards"

var _real_folder: String


func before_all() -> void:
	_real_folder = LeaderboardStore.folder
	LeaderboardStore.folder = FOLDER


func after_all() -> void:
	LeaderboardStore.folder = _real_folder
	for file: String in DirAccess.get_files_at(FOLDER):
		DirAccess.remove_absolute(FOLDER.path_join(file))


func _record(round_reached: int, ticks: int) -> Dictionary:
	var summary: RunSummary = RunSummary.new()
	summary.mode_id = &"survival"
	summary.map_id = &"test_room"
	summary.round_reached = round_reached
	summary.ticks = ticks
	return ScoreCard.record_of(summary, "Tester")


func test_survival_ranks_by_round_then_time() -> void:
	LeaderboardStore.submit(_record(5, 900))
	assert_eq(LeaderboardStore.submit(_record(9, 2000)), 1)
	assert_eq(LeaderboardStore.submit(_record(9, 1500)), 1)
	assert_eq(LeaderboardStore.submit(_record(2, 100)), 4)
	var key: String = LeaderboardStore.key_of(_record(1, 1))
	assert_eq(LeaderboardStore.entries(LeaderboardStore.LOCAL, key).size(), 4)


func test_cards_survive_as_files_and_codes() -> void:
	var record: Dictionary = _record(7, 600)
	var from_file: Dictionary = ScoreCard.parse(ScoreCard.to_text(record))
	var from_code: Dictionary = ScoreCard.parse(ScoreCard.to_code(record))
	assert_eq(LeaderboardStore.number(from_file, "round"), 7)
	assert_eq(str(from_code.get("id")), str(record["id"]))
	assert_eq(ScoreCard.parse("not a card").size(), 0)
	assert_eq(ScoreCard.parse("DW1:AAAA").size(), 0)


func test_a_recorded_run_verifies_and_a_doctored_one_does_not() -> void:
	var game: GameRoot = GAME_ROOT.instantiate()
	get_tree().root.add_child(game)
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = &"survival"
	config.map_id = &"test_room"
	config.seed_value = 99
	var map: GameMap = MAP.instantiate()
	map.start_round = 3
	game.start(config, map)
	game.set_physics_process(false)
	for i: int in 600:
		await get_tree().physics_frame
		var command: PlayerCommand = PlayerCommand.new()
		command.move = Vector2(sin(i * 0.02), -0.4)
		command.look_delta = Vector2(0.015, 0.0)
		command.buttons = PlayerCommand.Flag.FIRE if i % 30 < 15 else 0
		game.tick(command, DELTA)
	var summary: RunSummary = RunSummary.new()
	summary.mode_id = config.mode_id
	summary.map_id = config.map_id
	summary.round_reached = game.game_state.round_number
	summary.ticks = game.ticks
	summary.hits_taken = game.hits_taken
	summary.replay = game.recorder.pack()
	game.mute_results()
	game.queue_free()
	await get_tree().process_frame

	var record: Dictionary = ScoreCard.record_of(summary, "Tester")
	var result: Dictionary = await ReplayVerifier.verify(get_tree(), record)
	var passed: bool = result["ok"]
	assert_true(passed, str(result["reason"]))
	record["round"] = 40
	var doctored: Dictionary = await ReplayVerifier.verify(get_tree(), record)
	var accepted: bool = doctored["ok"]
	assert_false(accepted)


func test_every_ranked_mode_plays_the_same_twice() -> void:
	for entry: Array in [[&"survival", &"test_room"], [&"static_run", &"lantern_row"],
			[&"boss_rush", &"gauntlet"]]:
		var mode: StringName = entry[0]
		var map_id: StringName = entry[1]
		var first: String = await _fingerprint(mode, map_id)
		var second: String = await _fingerprint(mode, map_id)
		assert_eq(first, second, String(mode))


## Where everything ended up after fifteen seconds of the same commands.
func _fingerprint(mode: StringName, map_id: StringName) -> String:
	var game: GameRoot = GAME_ROOT.instantiate()
	get_tree().root.add_child(game)
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = mode
	config.map_id = map_id
	config.seed_value = 4321
	var scene: PackedScene = load("res://scenes/maps/%s/%s.tscn" % [map_id, map_id])
	game.start(config, scene.instantiate() as GameMap)
	game.set_physics_process(false)
	for i: int in 900:
		await get_tree().physics_frame
		var command: PlayerCommand = PlayerCommand.new()
		command.move = Vector2(sin(i * 0.02), -0.4)
		command.look_delta = Vector2(0.015, 0.0)
		command.buttons = PlayerCommand.Flag.FIRE if i % 30 < 15 else 0
		game.tick(command, DELTA)
	var player: PlayerSim = game.players.get_player(1)
	var parts: PackedStringArray = [str(player.global_position), str(player.health.current),
			str(game.game_state.rng.state), str(game.economy.get_points(1))]
	for enemy: EnemySim in game.enemies.enemies:
		parts.append("%d %s %.2f" % [enemy.net_id, enemy.global_position, enemy.health.current])
	game.mute_results()
	game.queue_free()
	await get_tree().process_frame
	return " | ".join(parts)
