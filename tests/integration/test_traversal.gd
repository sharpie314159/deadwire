extends GutTest
## Slides, climbs and vaults on the training course.

const DELTA: float = 1.0 / 60.0
const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const MAP: PackedScene = preload("res://scenes/maps/training/training.tscn")
const ROOM: PackedScene = preload("res://scenes/maps/test_room/test_room.tscn")
const FORWARD: Vector2 = Vector2(0.0, -1.0)

var _game: GameRoot
var _player: PlayerSim
var _map: GameMap


func _start(scene: PackedScene, mode: StringName) -> void:
	var game: GameRoot = GAME_ROOT.instantiate()
	add_child_autofree(game)
	_game = game
	var map: GameMap = scene.instantiate()
	_map = map
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = mode
	_game.start(config, _map)
	_game.set_physics_process(false)
	_game.waves.curve = null
	_player = _game.players.get_player(1)
	await _hold(20, 0)


func test_a_jump_mantles_the_platform() -> void:
	await _start(MAP, &"training")
	_player.spawn_at(Vector3(0.0, 0.0, 3.0), 0.0)
	await _hold(10, 0)
	for i: int in 90:
		await _hold(1, PlayerCommand.Flag.JUMP if i % 30 == 0 else 0, FORWARD)
		if _player.is_on_floor() and _player.position.y > 1.0:
			break
	await _hold(20, 0)
	assert_almost_eq(_player.position.y, 1.9, 0.05)


func test_sprinting_vaults_without_losing_speed() -> void:
	await _start(MAP, &"training")
	_player.spawn_at(Vector3(0.0, 0.0, 21.0), 0.0)
	await _hold(10, 0)
	var vaulted: bool = false
	for i: int in 70:
		await _hold(1, PlayerCommand.Flag.SPRINT, FORWARD)
		vaulted = vaulted or _player.movement.state == PlayerMovement.State.VAULT
	assert_true(vaulted)
	assert_lt(_player.position.z, 14.0)
	assert_gt(-_player.velocity.z, 7.0)


func test_sliding_passes_under_the_bar() -> void:
	await _start(MAP, &"training")
	_player.spawn_at(Vector3(0.0, 0.0, 14.5), 0.0)
	await _hold(10, 0)
	await _hold(18, PlayerCommand.Flag.SPRINT, FORWARD)
	var fastest: float = 0.0
	for i: int in 60:
		await _hold(1, PlayerCommand.Flag.SPRINT | PlayerCommand.Flag.CROUCH, FORWARD)
		fastest = maxf(fastest, -_player.velocity.z)
	assert_gt(fastest, 9.0)
	await _hold(90, PlayerCommand.Flag.CROUCH, FORWARD)
	assert_lt(_player.position.z, 6.0, "Through the other side")


func test_the_course_can_be_finished_and_is_timed() -> void:
	await _start(MAP, &"training")
	var timer: CourseTimer = _map.get_node("CourseTimer")
	var best: int = 60 * 40
	for i: int in best:
		var z: float = _player.position.z
		var buttons: int = PlayerCommand.Flag.SPRINT
		if z < 12.0 and z > 6.0:
			buttons = PlayerCommand.Flag.CROUCH | (PlayerCommand.Flag.SPRINT if z > 11.0 else 0)
		elif z < 4.0 and z > 2.0 and i % 20 == 0:
			buttons |= PlayerCommand.Flag.JUMP
		elif z < -7.8 and z > -8.9:
			buttons |= PlayerCommand.Flag.JUMP
		elif z < -20.0 and z > -22.0 and i % 20 == 0:
			buttons |= PlayerCommand.Flag.JUMP
		await _hold(1, buttons, FORWARD)
		if timer.best > 0.0:
			break
	gut.p("course time %.2f, ended at %s" % [timer.best, _player.position])
	assert_gt(timer.best, 0.0)


func test_a_window_cannot_be_climbed() -> void:
	await _start(ROOM, &"survival")
	for planks: int in [5, 0]:
		(_map.get_node("WindowNorth") as Barricade).planks = planks
		_player.spawn_at(Vector3(-3.0, 0.0, -5.0), 0.0)
		for i: int in 150:
			await _hold(1, PlayerCommand.Flag.SPRINT | (PlayerCommand.Flag.JUMP if i % 25 == 0 else 0),
					FORWARD)
		assert_gt(_player.position.z, -6.8)
		assert_lt(_player.position.y, 1.5)


func test_walls_cannot_be_climbed() -> void:
	await _start(ROOM, &"survival")
	for spot: Vector3 in [Vector3(-7.0, 0.0, 6.0), Vector3(7.0, 0.0, -6.0), Vector3(0.0, 0.0, 6.0)]:
		_player.spawn_at(spot, PI if spot.z > 0.0 else 0.0)
		for i: int in 120:
			await _hold(1, PlayerCommand.Flag.JUMP if i % 25 == 0 else 0, FORWARD)
		assert_lt(_player.position.y, 1.5, "At %s" % spot)


func _hold(ticks: int, buttons: int, move: Vector2 = Vector2.ZERO) -> void:
	for i: int in ticks:
		await get_tree().physics_frame
		var command: PlayerCommand = PlayerCommand.new()
		command.buttons = buttons
		command.move = move
		_game.tick(command, DELTA)
