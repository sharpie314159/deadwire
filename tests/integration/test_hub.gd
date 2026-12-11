extends GutTest

const DELTA: float = 1.0 / 60.0
const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const MAP: PackedScene = preload("res://scenes/maps/aerie/aerie.tscn")

var _game: GameRoot
var _player: PlayerSim


func before_each() -> void:
	var game: GameRoot = GAME_ROOT.instantiate()
	add_child_autofree(game)
	_game = game
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = &"hub"
	var map: GameMap = MAP.instantiate()
	_game.start(config, map)
	_game.set_physics_process(false)
	_player = _game.players.get_player(1)


func test_firing_is_rejected() -> void:
	watch_signals(Events)
	await _hold(10, PlayerCommand.Flag.FIRE)
	await _hold(10, PlayerCommand.Flag.MELEE)
	assert_signal_not_emitted(Events, "weapon_fired")
	assert_signal_not_emitted(Events, "melee_swung")


func test_nothing_spawns() -> void:
	await _hold(300, 0)
	assert_eq(_game.pool.size(), 0)
	assert_eq(_game.game_state.round_number, 0)


func test_console_opens_mission_select() -> void:
	_player.spawn_at(Vector3(0.0, 0.2, -3.0), 0.0)
	await _hold(5, 0)
	assert_string_contains(_player.interactor.prompt, "choose a mission")
	await _hold(40, PlayerCommand.Flag.INTERACT)
	assert_true(_game.mission_select.visible)


func _hold(ticks: int, buttons: int) -> void:
	for i: int in ticks:
		await get_tree().physics_frame
		var command: PlayerCommand = PlayerCommand.new()
		command.buttons = buttons
		_game.tick(command, DELTA)
