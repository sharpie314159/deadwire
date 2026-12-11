class_name ReplayVerifier
extends RefCounted
## Plays a score card's replay again and compares what comes out.

const GAME_ROOT: String = "res://scenes/main/game_root.tscn"
const DELTA: float = 1.0 / 60.0


## Await this. {ok: bool, reason: String}.
static func verify(tree: SceneTree, record: Dictionary) -> Dictionary:
	var data: Dictionary = ReplayRecorder.unpack(str(record.get("replay", "")))
	if data.is_empty():
		return {"ok": false, "reason": "No replay on this card"}
	if str(record.get("version", "")) != LeaderboardStore.version():
		return {"ok": false, "reason": "Recorded by another version"}
	var setup: Dictionary = data["setup"]
	var config: MatchConfig = ReplayRecorder.config_of(setup)
	var path: String = "" if config == null \
			else "res://scenes/maps/%s/%s.tscn" % [config.map_id, config.map_id]
	if config == null or not ResourceLoader.exists(path):
		return {"ok": false, "reason": "Unknown mode or map"}
	var scene: PackedScene = load(GAME_ROOT)
	var game: GameRoot = scene.instantiate()
	tree.root.add_child(game)
	var map_scene: PackedScene = load(path)
	var map: GameMap = map_scene.instantiate()
	var start_round: Variant = setup.get("start_round")
	if start_round is int:
		map.start_round = start_round
	game.start(config, map)
	game.set_physics_process(false)
	# The replay is checked, not recorded or ranked again.
	game.recorder = null
	game.mute_results()
	var frames: PackedByteArray = data["frames"]
	var choices: Array = data["choices"]
	var next_choice: int = 0
	var count: int = floori(float(frames.size()) / ReplayRecorder.BYTES_PER_TICK)
	for index: int in count:
		await tree.physics_frame
		while next_choice < choices.size():
			var choice: Array = choices[next_choice]
			var when: int = choice[0]
			if when > index:
				break
			game.replay_choice(StringName(str(choice[1])), str(choice[2]))
			next_choice += 1
		game.tick(ReplayRecorder.command_at(frames, index), DELTA)
	var round_reached: int = game.game_state.round_number
	var hits: int = game.hits_taken
	var cleared: bool = game.was_cleared()
	game.queue_free()
	await tree.process_frame
	if round_reached != LeaderboardStore.number(record, "round") \
			or count != LeaderboardStore.number(record, "ticks") \
			or hits != LeaderboardStore.number(record, "hits") \
			or cleared != (record.get("cleared") == true):
		return {"ok": false, "reason": "The replay ends differently: round %d, %d hits" % [
				round_reached, hits]}
	return {"ok": true, "reason": "Verified"}
