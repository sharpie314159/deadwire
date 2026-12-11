extends GutTest
## Static Run: cards, determinism, elites, heat and finishing.

const DELTA: float = 1.0 / 60.0
const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const MAP: PackedScene = preload("res://scenes/maps/lantern_row/lantern_row.tscn")

var _game: GameRoot
var _player: PlayerSim
var _saved: Dictionary


func before_each() -> void:
	_saved = ProgressionService.profile.duplicate(true)
	_game = _start(1234, 0)
	_player = _game.players.get_player(1)


func after_each() -> void:
	ProgressionService.profile = _saved


func test_there_are_enough_cards() -> void:
	var cards: Array[SalvageCardData] = SalvageSystem.all_cards()
	assert_gte(cards.size(), 40)
	var ids: Dictionary = {}
	for card: SalvageCardData in cards:
		ids[card.id] = true
		assert_false(card.modifiers.is_empty() and card.effect.is_empty(), String(card.id))
	assert_eq(ids.size(), cards.size())


func test_the_same_seed_gives_the_same_run() -> void:
	var other: GameRoot = _start(1234, 0)
	assert_eq(other.layout, _game.layout)
	assert_eq(_offer_ids(other), _offer_ids(_game))
	assert_eq(_weapon(other), _weapon(_game))
	var run: StaticRunMode = _game.mode_controller as StaticRunMode
	assert_eq((other.mode_controller as StaticRunMode).anomalies.keys(), run.anomalies.keys())


func test_another_seed_changes_it() -> void:
	var other: GameRoot = _start(99, 0)
	assert_ne(str(other.layout), str(_game.layout))


func test_taking_a_card_changes_stats() -> void:
	var card: SalvageCardData = load("res://data/salvage/plating.tres")
	var before: float = _player.health.maximum()
	_game.salvage.take(card)
	assert_eq(_player.health.maximum(), before + 20.0)


func test_rerolls_run_out() -> void:
	_game.salvage.offer()
	var first: int = _game.salvage.rerolls
	for i: int in first:
		assert_true(_game.salvage.reroll())
	assert_false(_game.salvage.reroll())


func test_a_cleared_round_holds_for_a_pick() -> void:
	Events.round_cleared.emit(1)
	assert_true(_game.waves.held)
	assert_eq(_game.salvage.current.size(), 3)


func test_round_five_brings_a_mini_boss() -> void:
	_game.waves.start_round = 5
	await _run(_game, 800)
	assert_eq(_game.bosses.live().size(), 1)


func test_heat_makes_the_wired_tougher() -> void:
	var hot: GameRoot = _start(1234, 5)
	assert_gt(hot.waves.health_scale, 1.3)
	assert_false(hot.players.get_player(1).health.regen_enabled)


func test_clearing_round_twenty_wins() -> void:
	var run: StaticRunMode = _game.mode_controller as StaticRunMode
	run.on_round_started(StaticRunMode.ROUNDS)
	run.on_round_cleared(StaticRunMode.ROUNDS)
	var summaries: Array[RunSummary] = []
	_game.run_finished.connect(func(summary: RunSummary) -> void: summaries.append(summary))
	await _run(_game, 2)
	assert_true(_game.game_over_screen.visible)
	assert_eq(summaries.size(), 1)
	assert_true(summaries[0].cleared)


func _start(seed_value: int, heat: int) -> GameRoot:
	var game: GameRoot = GAME_ROOT.instantiate()
	add_child_autofree(game)
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = &"static_run"
	config.map_id = &"lantern_row"
	config.seed_value = seed_value
	config.heat = heat
	var map: GameMap = MAP.instantiate()
	game.start(config, map)
	game.set_physics_process(false)
	return game


func _offer_ids(game: GameRoot) -> Array[StringName]:
	var ids: Array[StringName] = []
	for card: SalvageCardData in game.salvage.offer():
		ids.append(card.id)
	return ids


func _weapon(game: GameRoot) -> StringName:
	return game.players.get_player(1).inventory.current().weapon.id


func _run(game: GameRoot, ticks: int) -> void:
	for i: int in ticks:
		await get_tree().physics_frame
		game.tick(PlayerCommand.new(), DELTA)
