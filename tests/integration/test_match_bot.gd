extends GutTest
## Boots a real match on the test map and drives the player with scripted commands.

const DELTA: float = 1.0 / 60.0
const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const MAP: PackedScene = preload("res://scenes/maps/test_map/test_map.tscn")

var _game: GameRoot
var _player: PlayerSim


func before_each() -> void:
	_game = add_child_autofree(GAME_ROOT.instantiate())
	_game.start(MatchConfig.new(), MAP.instantiate() as GameMap)
	# The bot replaces the local input.
	_game.set_physics_process(false)
	_player = _game.players.get_player(1)
	await _drive(20, Vector2.ZERO, 0)


func test_spawns_on_the_floor() -> void:
	assert_eq(_game.players.count(), 1)
	assert_true(_player.is_on_floor())
	assert_almost_eq(_player.position, Vector3(0.0, 0.0, 8.0), Vector3.ONE * 0.05)


func test_walks_forward() -> void:
	await _drive(60, Vector2(0.0, -1.0), 0)
	assert_almost_eq(_player.position.z, 3.0, 0.4)
	assert_almost_eq(_player.position.x, 0.0, 0.05)


func test_holding_forward_into_the_cube_climbs_it() -> void:
	var highest: float = 0.0
	for i: int in 150:
		await _drive(1, Vector2(0.0, -1.0), 0)
		highest = maxf(highest, _player.position.y)
	assert_almost_eq(highest, 1.0, 0.1)


func test_jump_reaches_about_one_metre() -> void:
	var highest: float = 0.0
	for i: int in 60:
		await _drive(1, Vector2.ZERO, PlayerCommand.Flag.JUMP)
		highest = maxf(highest, _player.position.y)
	assert_almost_eq(highest, 1.0, 0.1)


func test_stays_crouched_under_the_bar() -> void:
	_player.spawn_at(Vector3(6.0, 0.0, 5.0), 0.0)
	await _drive(80, Vector2(0.0, -1.0), PlayerCommand.Flag.CROUCH)
	assert_almost_eq(_player.position.z, 1.8, 0.6)
	await _drive(5, Vector2.ZERO, 0)
	assert_true(_player.movement.crouching, "No room to stand")


func test_walls_stop_the_player() -> void:
	await _drive(200, Vector2(1.0, 0.0), 0)
	assert_lt(_player.position.x, 12.0)


func test_pitch_is_clamped() -> void:
	var command: PlayerCommand = PlayerCommand.new()
	command.look_delta = Vector2(0.0, 10.0)
	await get_tree().physics_frame
	_player.simulate(command, DELTA)
	assert_almost_eq(_player.pitch, deg_to_rad(89.0), 0.001)


func _drive(ticks: int, move: Vector2, buttons: int) -> void:
	for i: int in ticks:
		await get_tree().physics_frame
		var command: PlayerCommand = PlayerCommand.new()
		command.move = move
		command.buttons = buttons
		_player.simulate(command, DELTA)


func test_held_keys_become_a_command() -> void:
	Input.action_press(&"move_forward")
	Input.action_press(&"jump")
	var command: PlayerCommand = _game.input_provider.build_command(DELTA)
	Input.action_release(&"move_forward")
	Input.action_release(&"jump")
	assert_eq(command.move, Vector2(0.0, -1.0))
	assert_true(command.is_pressed(PlayerCommand.Flag.JUMP))
