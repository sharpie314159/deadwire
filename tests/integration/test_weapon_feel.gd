extends GutTest
## Aiming, recoil and spread.

const DELTA: float = 1.0 / 60.0
const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const MAP: PackedScene = preload("res://scenes/maps/test_map/test_map.tscn")

var _game: GameRoot
var _player: PlayerSim


func before_each() -> void:
	var game: GameRoot = GAME_ROOT.instantiate()
	add_child_autofree(game)
	_game = game
	var map: GameMap = MAP.instantiate()
	_game.start(MatchConfig.new(), map)
	_game.set_physics_process(false)
	_player = _game.players.get_player(1)
	await _hold(20, 0)


func test_aiming_takes_a_moment_and_tightens_the_spread() -> void:
	var weapon: ResolvedWeapon = _player.inventory.current().weapon
	var hip: float = _player.spread_degrees(weapon)
	await _hold(3, PlayerCommand.Flag.AIM)
	assert_between(_player.weapons.aim_amount, 0.1, 0.9)
	await _hold(20, PlayerCommand.Flag.AIM)
	assert_eq(_player.weapons.aim_amount, 1.0)
	assert_almost_eq(_player.spread_degrees(weapon), hip * 0.2, 0.001)
	await _hold(20, 0)
	assert_eq(_player.weapons.aim_amount, 0.0)


func test_recoil_lifts_the_aim_then_settles() -> void:
	await _hold(1, PlayerCommand.Flag.FIRE)
	assert_gt(_player.recoil.y, 0.01)
	assert_eq(_player.pitch, 0.0, "Where the player looks is unchanged")
	await _hold(60, 0)
	assert_almost_eq(_player.recoil.y, 0.0, 0.001)


func test_aiming_stops_a_sprint() -> void:
	var buttons: int = PlayerCommand.Flag.SPRINT | PlayerCommand.Flag.AIM
	await _hold(10, buttons, Vector2(0.0, -1.0))
	assert_ne(_player.movement.state, PlayerMovement.State.SPRINT)


func test_sprinting_widens_the_spread() -> void:
	var weapon: ResolvedWeapon = _player.inventory.current().weapon
	var still: float = _player.spread_degrees(weapon)
	await _hold(10, PlayerCommand.Flag.SPRINT, Vector2(0.0, -1.0))
	assert_gt(_player.spread_degrees(weapon), still)


func _hold(ticks: int, buttons: int, move: Vector2 = Vector2.ZERO) -> void:
	for i: int in ticks:
		await get_tree().physics_frame
		var command: PlayerCommand = PlayerCommand.new()
		command.buttons = buttons
		command.move = move
		_game.tick(command, DELTA)
