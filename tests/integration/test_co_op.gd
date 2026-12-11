extends GutTest
## Co-op rules that need no network: what crosses the wire, downs and revives, and a
## client applying the host's snapshot.

const DELTA: float = 1.0 / 60.0
const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const MAP: PackedScene = preload("res://scenes/maps/test_room/test_room.tscn")

var _game: GameRoot


func before_each() -> void:
	_game = GAME_ROOT.instantiate()
	add_child_autofree(_game)
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = &"survival"
	config.peer_ids = [1, 2]
	var map: GameMap = MAP.instantiate()
	_game.start(config, map)
	_game.set_physics_process(false)


func test_commands_survive_the_wire() -> void:
	var command: PlayerCommand = PlayerCommand.new()
	command.tick = 12
	command.move = Vector2(0.5, -0.5)
	command.buttons = PlayerCommand.Flag.FIRE
	var sent: Array[Dictionary] = [{"command": command, "yaw": 1.0, "pitch": 0.25}]
	var got: Array[Dictionary] = NetCodec.unpack_commands(NetCodec.pack_commands(sent))
	assert_eq(got.size(), 1)
	var read: PlayerCommand = got[0]["command"]
	assert_eq(read.tick, 12)
	assert_eq(read.buttons, int(PlayerCommand.Flag.FIRE))


func test_bad_commands_are_dropped_or_clamped() -> void:
	var junk: PackedByteArray = var_to_bytes([["x", 1, 2, 3, 4, 5]])
	assert_eq(NetCodec.unpack_commands(junk).size(), 0)
	var fast: PackedByteArray = var_to_bytes(
			[[1, Vector2(50.0, 0.0), Vector2.ZERO, 0, 0.0, 0.0]])
	var got: Array[Dictionary] = NetCodec.unpack_commands(fast)
	var read: PlayerCommand = got[0]["command"]
	assert_almost_eq(read.move.length(), 1.0, 0.001)


func test_a_greedy_loadout_is_cut_to_the_rules() -> void:
	var implants: Dictionary = {}
	for data: CyberwareData in Armoury.implants():
		implants[String(data.id)] = 99
	var skills: Array = []
	for node: SkillNodeData in Armoury.skills():
		skills.append(String(node.id))
	var clean: Dictionary = NetCodec.clean_loadout(
			{"implants": implants, "skills": skills, "weapon_levels": {"hornet": 9999}})
	var kept: Array = clean["skills"]
	assert_true(SkillTree.cost_of(kept) <= SkillTree.EQUIP_CAP)
	var worn: Dictionary = clean["implants"]
	assert_lt(worn.size(), implants.size())
	for id: String in worn:
		var tier: int = worn[id]
		assert_eq(tier, CyberwareData.MAX_TIER)


func test_a_snapshot_round_trips() -> void:
	var net: NetReplicator = autofree(NetReplicator.new())
	net.game = _game
	var state: Dictionary = NetCodec.unpack(NetCodec.pack(net.snapshot()))
	var people: Dictionary = state["p"]
	assert_eq(people.size(), 2)


func test_a_teammate_can_help_up_the_fallen() -> void:
	var revives: ReviveSystem = autofree(ReviveSystem.new())
	revives.players = _game.players
	var first: PlayerSim = _game.players.get_player(1)
	var second: PlayerSim = _game.players.get_player(2)
	second.global_position = first.global_position + Vector3(1.0, 0.0, 0.0)
	second.health.apply_damage(1000.0, 0, &"torso")
	revives.down(2)
	assert_false(revives.everyone_down())
	for i: int in 200:
		revives.step({1: PlayerCommand.Flag.INTERACT}, DELTA)
	assert_false(second.health.is_dead())
	assert_false(second.down)


func test_bleeding_out_waits_for_the_next_round() -> void:
	var revives: ReviveSystem = autofree(ReviveSystem.new())
	revives.players = _game.players
	var second: PlayerSim = _game.players.get_player(2)
	second.health.apply_damage(1000.0, 0, &"torso")
	revives.down(2)
	for i: int in 31 * 60:
		revives.step({}, DELTA)
	assert_false(second.down)
	assert_true(second.health.is_dead())
	revives.new_round(_game.players.get_player(1).global_transform)
	assert_false(second.health.is_dead())


func test_movement_replays_to_the_same_place() -> void:
	var player: PlayerSim = _game.players.get_player(1)
	var command: PlayerCommand = PlayerCommand.new()
	command.move = Vector2(0.0, -1.0)
	command.buttons = PlayerCommand.Flag.SPRINT
	await get_tree().physics_frame
	for i: int in 10:
		player.predict_movement(command, DELTA)
	var saved: Array = player.movement.capture()
	var at: Vector3 = player.global_position
	var velocity: Vector3 = player.velocity
	player.predict_movement(command, DELTA)
	var first: Vector3 = player.global_position
	player.global_position = at
	player.velocity = velocity
	player.movement.restore(saved)
	player.predict_movement(command, DELTA)
	assert_almost_eq(player.global_position, first, Vector3.ONE * 0.01)
