extends GutTest
## The first full map: it loads, enemies reach the player, and doors open the way on.

const DELTA: float = 1.0 / 60.0

var _game: GameRoot
var _player: PlayerSim
var _map: GameMap


func before_each() -> void:
	_game = (load("res://scenes/main/game_root.tscn") as PackedScene).instantiate()
	add_child_autofree(_game)
	_map = (load("res://scenes/maps/lantern_row/lantern_row.tscn") as PackedScene).instantiate()
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = &"survival"
	config.seed_value = 11
	_game.start(config, _map)
	_game.set_physics_process(false)
	_player = _game.players.get_player(1)
	_player.health.max_health = 1.0e9
	_player.health.reset()


func test_only_the_plaza_spawns_until_a_door_opens() -> void:
	await _run(60 * 25, func() -> bool: return _game.enemies.alive_count() >= 4)
	assert_gt(_game.enemies.alive_count(), 0)
	for enemy: EnemySim in _game.enemies.enemies:
		assert_gt(enemy.global_position.z, 7.0, "Behind the plaza's south windows")


func test_enemies_from_a_far_zone_find_the_player() -> void:
	for zone: StringName in [&"atrium", &"skybridge", &"spire"]:
		_map.open_zone(zone)
	for node: Node in _map.find_children("Door*", "Node3D", true, false):
		(node as Door).blocker.collision_layer = 0
	_player.spawn_at(Vector3(0.0, 0.0, -66.0), 0.0)
	var reached: Array[bool] = [false]
	await _run(60 * 120, func() -> bool:
		for enemy: EnemySim in _game.enemies.enemies:
			if enemy.brain.state == EnemyBrain.State.ATTACK:
				reached[0] = true
		return reached[0])
	assert_true(reached[0])
	assert_eq(_game.waves.stuck_replaced, 0)


func test_the_map_has_its_stations() -> void:
	var found: Dictionary[String, int] = {}
	for node: Interactable in _map.interactables():
		var script: Script = node.get_script()
		var kind: String = script.get_global_name()
		found[kind] = found.get(kind, 0) + 1
	assert_eq(found["Door"], 5)
	assert_eq(found["WallBuy"], 5)
	assert_eq(found["Clinic"], 6)
	assert_eq(found["SupplyCache"], 1)
	assert_eq(found["PowerSwitch"], 1)
	assert_eq(found["Barricade"], 15)


func _run(ticks: int, done: Callable) -> void:
	for i: int in ticks:
		_game.tick(PlayerCommand.new(), DELTA)
		if done.call():
			return
		await get_tree().physics_frame
