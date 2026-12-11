extends GutTest
## Plays the test room.

const DELTA: float = 1.0 / 60.0
const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const MAP: PackedScene = preload("res://scenes/maps/test_room/test_room.tscn")

var _game: GameRoot
var _player: PlayerSim
var _map: GameMap


func before_each() -> void:
	var game: GameRoot = GAME_ROOT.instantiate()
	add_child_autofree(game)
	_game = game
	var map: GameMap = MAP.instantiate()
	_map = map
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = &"survival"
	config.seed_value = 7
	_game.start(config, _map)
	_game.set_physics_process(false)
	_player = _game.players.get_player(1)


func test_an_enemy_breaks_in_and_kills_an_idle_player() -> void:
	var window: Barricade = _map.get_node("WindowNorth")
	await _run(60 * 90, func() -> bool: return _player.health.is_dead())
	assert_true(_player.health.is_dead(), "Enemies reach and kill the player")
	assert_lt(window.planks + (_map.get_node("WindowEast") as Barricade).planks, 10)
	assert_true(_game.game_over_screen.visible)
	assert_eq(_game.waves.stuck_replaced, 0)


func test_rounds_advance_and_never_exceed_the_cap() -> void:
	_player.health.max_health = 1.0e9
	_player.health.reset()
	var most: Array[int] = [0]
	await _run(60 * 150, func() -> bool:
		most[0] = maxi(most[0], _game.enemies.alive_count())
		for enemy: EnemySim in _game.enemies.enemies:
			if enemy.brain.state == EnemyBrain.State.CHASE:
				enemy.health.apply_damage(10000.0, 1, &"torso")
		return _game.game_state.round_number >= 4)
	assert_eq(_game.game_state.round_number, 4)
	assert_lte(most[0], 24)
	assert_eq(_game.waves.stuck_replaced, 0)
	assert_eq(_game.pool.size(), 80, "Nothing was built after the start")


func test_enemies_climb_onto_a_ledge_after_the_player() -> void:
	_player.health.max_health = 1.0e9
	_player.health.reset()
	_player.spawn_at(Vector3(5.75, 1.4, 5.25), 0.0)
	var climbed: Array[bool] = [false]
	await _run(60 * 90, func() -> bool:
		for enemy: EnemySim in _game.enemies.enemies:
			if not enemy.is_dead() and enemy.brain.state != EnemyBrain.State.CLIMB \
					and enemy.global_position.y > 1.2:
				climbed[0] = true
		return climbed[0])
	assert_true(climbed[0])


func test_a_swarm_round_sends_scuttlers_and_pays_out() -> void:
	_player.health.max_health = 1.0e9
	_player.health.reset()
	_game.waves.next_swarm = 1
	var seen: Array[bool] = [false]
	await _run(60 * 120, func() -> bool:
		for enemy: EnemySim in _game.enemies.enemies:
			seen[0] = seen[0] or enemy.data.id == &"scuttler"
			if enemy.brain.state == EnemyBrain.State.CHASE:
				enemy.health.apply_damage(10000.0, 1, &"torso")
		return _game.game_state.round_number >= 1 and not _game.waves.swarm \
				and _game.game_state.phase == GameState.Phase.BREATHER)
	assert_true(seen[0])
	assert_eq(_game.waves.stuck_replaced, 0)
	assert_gt(_game.waves.next_swarm, 5)


func test_buying_the_shotgun_and_its_ammo() -> void:
	var buy: WallBuy = _map.get_node("WallBuyBreaker")
	_player.spawn_at(Vector3(-6.5, 0.0, 0.0), PI / 2.0)
	await _hold(40, PlayerCommand.Flag.INTERACT)
	assert_eq(_player.inventory.weapons.size(), 1, "500 points is not enough")
	Events.damage_dealt.emit(1, 0, &"head", true)
	Events.damage_dealt.emit(1, 0, &"head", true)
	Events.damage_dealt.emit(1, 0, &"head", true)
	await _hold(2, 0)
	await _hold(40, PlayerCommand.Flag.INTERACT)
	assert_eq(_player.inventory.current().weapon.id, &"breaker")
	assert_eq(_game.economy.get_points(1), 50)
	assert_eq(buy.get_prompt(_player), "", "Nothing to sell when full")
	_player.inventory.current().reserve = 0
	assert_eq(buy.get_prompt(_player), "Hold {interact} to buy ammo — 375")


func test_shotgun_scores_one_hit_per_shot() -> void:
	_player.weapons.give(WeaponState.create(ResolvedWeapon.from_data(
			load("res://data/weapons/weapon_breaker.tres") as WeaponData), _player.modifiers))
	_player.spawn_at(Vector3(0.0, 0.0, 4.0), 0.0)
	_game.waves.curve = null
	var husk: EnemySim = _game.pool.acquire(&"husk")
	husk.reset_for_spawn(1, load("res://data/enemies/enemy_husk.tres") as EnemyData, 10000.0,
			0.0, Vector3(0.0, 0.0, 2.0), null)
	await _hold(5, 0)
	await _hold(1, PlayerCommand.Flag.FIRE)
	assert_lt(husk.health.current, 9900.0, "Several pellets land")
	assert_eq(_game.economy.get_points(1), 510)


func test_repairing_a_window() -> void:
	_game.waves.curve = null
	var window: Barricade = _map.get_node("WindowNorth")
	window.planks = 2
	_player.spawn_at(Vector3(-3.0, 0.0, -5.5), 0.0)
	await _hold(60 * 3, PlayerCommand.Flag.INTERACT)
	assert_eq(window.planks, 5)
	assert_eq(_game.economy.get_points(1), 530)


func test_barricade_stops_the_player() -> void:
	_game.waves.curve = null
	_player.spawn_at(Vector3(-3.0, 0.0, -5.0), 0.0)
	for i: int in 180:
		await get_tree().physics_frame
		var command: PlayerCommand = PlayerCommand.new()
		command.move = Vector2(0.0, -1.0)
		command.buttons = PlayerCommand.Flag.JUMP if i % 40 == 0 else 0
		_game.tick(command, DELTA)
	assert_gt(_player.global_position.z, -7.0)


func test_a_chasing_enemy_reaches_a_corner() -> void:
	_game.waves.curve = null
	_player.spawn_at(Vector3(-7.4, 0.0, 6.4), 0.0)
	var husk: EnemySim = _spawn_husk(Vector3(5.0, 0.0, -4.0), 2.8)
	await _run(60 * 12, func() -> bool:
		_game.waves.step(DELTA, [_player])
		husk.brain.step(DELTA, [_player], Vector3.ZERO)
		return _player.health.current < 100.0)
	assert_lt(_player.health.current, 100.0)


func test_an_enemy_killed_mid_climb_drops_to_the_floor() -> void:
	_game.waves.curve = null
	var window: Barricade = _map.get_node("WindowNorth")
	window.planks = 0
	var husk: EnemySim = _spawn_husk(window.outside_point.global_position, 1.4)
	husk.brain.reset(window)
	while husk.brain.state != EnemyBrain.State.CLIMB or husk.global_position.y < 0.7:
		await get_tree().physics_frame
		husk.brain.step(DELTA, [_player], Vector3.ZERO)
	husk.health.apply_damage(1.0e6, 1, &"torso")
	for i: int in 30:
		husk.brain.step(DELTA, [_player], Vector3.ZERO)
	assert_almost_eq(husk.global_position.y, 0.0, 0.01)


func test_buying_pistol_ammo() -> void:
	var pistol: WeaponState = _player.inventory.current()
	pistol.ammo = 0
	pistol.reserve = 0
	_player.spawn_at(Vector3(-6.5, 0.0, 3.5), PI / 2.0)
	await _hold(40, PlayerCommand.Flag.INTERACT)
	assert_eq(pistol.ammo, 12)
	assert_eq(pistol.reserve, 24)
	assert_eq(_game.economy.get_points(1), 250)


func test_knife_stops_killing_in_one_hit_after_round_three() -> void:
	Events.round_started.emit(3)
	assert_eq(_player.melee_damage, 150.0)
	Events.round_started.emit(4)
	assert_eq(_player.melee_damage, 100.0)


func _spawn_husk(at: Vector3, speed: float) -> EnemySim:
	var husk: EnemySim = _game.pool.acquire(&"husk")
	var data: EnemyData = load("res://data/enemies/enemy_husk.tres")
	husk.reset_for_spawn(1, data, 150.0, speed, at, null)
	return husk


func _hold(ticks: int, buttons: int) -> void:
	for i: int in ticks:
		await get_tree().physics_frame
		var command: PlayerCommand = PlayerCommand.new()
		command.buttons = buttons
		_game.tick(command, DELTA)


## Runs faster than real time until `done` or the tick limit.
func _run(limit: int, done: Callable) -> void:
	Engine.time_scale = 10.0
	Engine.physics_ticks_per_second = 600
	Engine.max_physics_steps_per_frame = 100
	for i: int in limit:
		await get_tree().physics_frame
		_game.tick(PlayerCommand.new(), DELTA)
		var finished: bool = done.call()
		if finished:
			break
	Engine.time_scale = 1.0
	Engine.physics_ticks_per_second = 60
	Engine.max_physics_steps_per_frame = 8
