extends GutTest
## The Gauntlet: spawning, attacks, phases, twins, breaks and winning.

const DELTA: float = 1.0 / 60.0
const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const MAP: PackedScene = preload("res://scenes/maps/gauntlet/gauntlet.tscn")

var _game: GameRoot
var _player: PlayerSim
var _saved: Dictionary


func before_each() -> void:
	_saved = ProgressionService.profile.duplicate(true)
	_game = GAME_ROOT.instantiate()
	add_child_autofree(_game)
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = &"boss_rush"
	config.map_id = &"gauntlet"
	config.weapons = ["hornet", "longhaul"]
	var map: GameMap = MAP.instantiate()
	_game.start(config, map)
	_game.set_physics_process(false)
	_player = _game.players.get_player(1)
	_player.health.protect(100000)


func after_each() -> void:
	ProgressionService.profile = _saved


func test_the_chosen_weapons_are_carried() -> void:
	assert_eq(_player.inventory.weapons.size(), 2)
	assert_eq(_player.inventory.weapons[0].weapon.id, &"hornet")


func test_the_first_boss_arrives_and_telegraphs() -> void:
	watch_signals(_game.bosses)
	await _run(1200)
	assert_signal_emitted(_game.bosses, "telegraphed")
	assert_eq(_game.bosses.live().size(), 1)
	assert_eq(_game.bosses.live()[0].data.id, &"boss_klaxon")
	assert_eq(_game.game_state.round_number, 1)


func test_every_boss_can_be_spawned_and_killed_to_win() -> void:
	var fought: Dictionary = {}
	for fight: int in 8:
		await _run(400)
		var live: Array[EnemySim] = _game.bosses.live()
		if live.is_empty():
			break
		fought[live[0].data.id] = true
		live[0].health.damage_taken = 1.0
		live[0].health.apply_damage(1000000.0, 1, &"torso")
		if _game.bosses.in_break:
			_game.bosses.end_break()
	await _run(300)
	assert_eq(fought.size(), 6, str(fought.keys()))
	assert_true(_game.bosses.won)
	assert_true(_game.game_over_screen.visible)


func test_the_omens_add_a_seventh() -> void:
	assert_false(_game.bosses.secret_open)
	for node: Node in _game.map_holder.find_children("Omen_*", "Node3D", true, false):
		(node as ShootTarget).hit()
	assert_true(_game.bosses.secret_open)


func test_twins_share_health_and_shield_each_other() -> void:
	var sentinel: BossData = load("res://data/bosses/boss_sentinel_a.tres")
	var first: EnemySim = _game.bosses.spawn(sentinel, Vector3(0.0, 0.1, -8.0))
	var second: EnemySim = _game.bosses.live()[1]
	first.health.apply_damage(500.0, 1, &"torso")
	assert_almost_eq(second.health.current, first.health.current, 0.5)
	second.global_position = first.global_position + Vector3(2.0, 0.0, 0.0)
	_game.bosses.step(DELTA)
	assert_lt(first.health.damage_taken, 1.0)
	second.global_position = first.global_position + Vector3(15.0, 0.0, 0.0)
	_game.bosses.step(DELTA)
	assert_eq(first.health.damage_taken, 1.0)


func test_a_phase_changes_the_choirs_weakness() -> void:
	var choir: BossData = load("res://data/bosses/boss_choir.tres")
	var boss: EnemySim = _game.bosses.spawn(choir, Vector3(0.0, 0.1, -8.0))
	var first: StringName = boss.affinity_id
	await _run(40)
	boss.health.apply_damage(boss.health.maximum() * 0.5, 1, &"torso")
	await _run(5)
	assert_ne(boss.affinity_id, first)


func test_a_weak_point_takes_head_damage() -> void:
	var klaxon: BossData = load("res://data/bosses/boss_klaxon.tres")
	var boss: EnemySim = _game.bosses.spawn(klaxon, Vector3(0.0, 0.1, -8.0))
	var parts: Dictionary = {}
	for child: Node in boss.hitboxes.get_children():
		var hitbox: HitboxComponent = child as HitboxComponent
		parts[hitbox.location] = hitbox.part
	var torso: StringName = parts[&"torso"]
	var head: StringName = parts[&"head"]
	assert_eq(torso, HitboxComponent.HEAD)
	assert_eq(head, HitboxComponent.TORSO)


func test_egg_sacs_hatch() -> void:
	var brood: BossData = load("res://data/bosses/boss_brood.tres")
	var boss: EnemySim = _game.bosses.spawn(brood, Vector3(0.0, 0.1, -8.0))
	var sac: EnemyData = load("res://data/enemies/enemy_egg_sac.tres")
	(boss.brain as BossBrain).summoned.emit(sac, 1, Vector3(6.0, 0.1, 0.0))
	assert_eq(_game.enemies.alive_count(), 2)
	await _run(540)
	assert_gt(_game.enemies.alive_count(), 2)


func _run(ticks: int) -> void:
	for i: int in ticks:
		await get_tree().physics_frame
		_game.tick(PlayerCommand.new(), DELTA)
