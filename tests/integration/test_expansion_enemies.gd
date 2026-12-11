extends GutTest
## Each new type's one trick.

const DELTA: float = 1.0 / 60.0
const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const MAP: PackedScene = preload("res://scenes/maps/test_room/test_room.tscn")

var _game: GameRoot
var _player: PlayerSim


func before_each() -> void:
	_game = GAME_ROOT.instantiate()
	add_child_autofree(_game)
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = &"survival"
	var map: GameMap = MAP.instantiate()
	var kinds: Array[EnemyData] = []
	for id: String in ["spitter", "leaper", "screamer", "shieldbearer", "frostbound",
			"hauler", "mender", "jammer", "gnats"]:
		kinds.append(load("res://data/enemies/enemy_%s.tres" % id) as EnemyData)
	map.extra_enemies = kinds
	_game.start(config, map)
	_game.set_physics_process(false)
	_player = _game.players.get_player(1)


## One of `id` standing `metres` in front of the player, already hunting.
func _spawn(id: StringName, metres: float) -> EnemySim:
	var enemy: EnemySim = _game.pool.acquire(id)
	var data: EnemyData = _game.enemy_data(id)
	var at: Vector3 = _player.global_position - Basis(Vector3.UP, _player.yaw).z * metres
	enemy.lobs = _game.lobs
	enemy.allies = _game.enemies
	enemy.reset_for_spawn(_game.waves.take_id(), data, 500.0, 1.4, at, null)
	enemy.rotation.y = _player.yaw + PI
	enemy.brain.state = EnemyBrain.State.CHASE
	_game.enemies.add(enemy)
	return enemy


func _run(seconds: float) -> void:
	for i: int in roundi(seconds * 60.0):
		await get_tree().physics_frame
		_game.tick(PlayerCommand.new(), DELTA)


func test_a_spitter_lobs_and_leaves_a_puddle() -> void:
	await _run(0.2)
	_spawn(&"spitter", 7.0)
	var before: float = _player.health.current
	await _run(2.2)
	assert_gt(_game.lobs.puddle_count(), 0)
	assert_lt(_player.health.current, before)


func test_a_leaper_closes_the_gap_in_a_bound() -> void:
	await _run(0.2)
	var leaper: EnemySim = _spawn(&"leaper", 6.0)
	await _run(1.1)
	var gap: float = leaper.global_position.distance_to(_player.global_position)
	assert_lt(gap, 2.5)


func test_a_screamer_staggers_and_hastens() -> void:
	await _run(0.2)
	var husk: EnemySim = _spawn(&"frostbound", 8.0)
	_spawn(&"screamer", 7.0)
	await _run(1.3)
	assert_gt(husk.haste_left, 0.0)


func test_a_shield_stops_the_front_until_the_arm_goes() -> void:
	var guard: EnemySim = _spawn(&"shieldbearer", 4.0)
	var towards: Vector3 = guard.global_position - _player.global_position
	towards.y = 0.0
	towards = towards.normalized()
	assert_true(EnemyBehaviour.blocks(guard, &"torso", towards, null))
	assert_false(EnemyBehaviour.blocks(guard, &"torso", -towards, null))
	assert_false(EnemyBehaviour.blocks(guard, &"forearm_l", towards, null))
	guard.dismember.apply_hit(&"forearm_l", 10000.0, 100.0, false, Vector3.ZERO, towards)
	assert_true(guard.dismember.is_severed(&"plate_shield"))
	assert_false(EnemyBehaviour.blocks(guard, &"torso", towards, null))


func test_fire_thaws_the_frostbound() -> void:
	var husk: EnemySim = _spawn(&"frostbound", 8.0)
	var slow: float = husk.speed
	var fire: ElementSubtypeData = Armoury.element(&"incendiary")
	_game.elements.apply(husk, fire, 1.0, 1, 100.0)
	await _run(0.1)
	assert_gt(husk.speed, slow)


func test_a_hauler_slams_the_floor_around_it() -> void:
	await _run(0.2)
	_spawn(&"hauler", 2.5)
	var before: float = _player.health.current
	await _run(1.4)
	assert_lt(_player.health.current, before)


func test_a_mender_patches_up_the_others() -> void:
	var husk: EnemySim = _spawn(&"frostbound", 12.0)
	husk.health.apply_damage(250.0, 0, &"torso")
	var hurt: float = husk.health.current
	_spawn(&"mender", 10.0)
	await _run(0.3)
	assert_gt(husk.health.current, hurt)


func test_a_jammer_blocks_abilities_while_near() -> void:
	var jammer: EnemySim = _spawn(&"jammer", 5.0)
	await _run(0.2)
	assert_true(_player.is_jammed())
	jammer.health.apply_damage(10000.0, 0, &"torso")
	await _run(0.2)
	assert_false(_player.is_jammed())


func test_gnats_die_to_a_few_shots() -> void:
	var swarm: EnemySim = _spawn(&"gnats", 6.0)
	assert_not_null(swarm)
	swarm.health.apply_damage(10000.0, 0, &"torso")
	assert_true(swarm.is_dead())


func test_flood_water_rises_and_slows() -> void:
	var flood: Flood = Flood.new()
	flood.areas = [Rect2(-50, -50, 100, 100)]
	add_child_autofree(flood)
	flood.set_round(1)
	assert_false(flood.is_wading(_player))
	flood.set_round(12)
	assert_almost_eq(flood.depth, flood.deepest, 0.001)
	await _run(0.2)
	assert_true(flood.is_wading(_player))


func test_either_ending_finishes_the_purge() -> void:
	var quest: QuestData = load("res://data/quests/purge.tres") as QuestData
	var director: QuestDirector = QuestDirector.new()
	add_child_autofree(director)
	director.setup([quest])
	for id: StringName in [&"sample_1", &"sample_2", &"sample_3", &"origin_console",
			&"origin_console"]:
		director.fire(id)
	director.step(120.0)
	var boss: BossData = quest.steps[3].boss as BossData
	Events.enemy_died.emit(boss, Vector3.ZERO, 1)
	director.fire(&"ending_keep")
	assert_eq(director.finished, 1)
	assert_has(director.earned, &"card_ending_keeper")
	assert_has(director.earned, &"camo_origin")
