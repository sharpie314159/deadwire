extends GutTest
## Shoots the practice targets in a real match.

const DELTA: float = 1.0 / 60.0
const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const MAP: PackedScene = preload("res://scenes/maps/test_map/test_map.tscn")

var _game: GameRoot
var _player: PlayerSim
var _dummy: TargetDummy


func before_each() -> void:
	_game = add_child_autofree(GAME_ROOT.instantiate())
	var map: GameMap = MAP.instantiate()
	_game.start(MatchConfig.new(), map)
	_game.set_physics_process(false)
	_player = _game.players.get_player(1)
	_dummy = map.get_node("Dummy2")
	# No spread, so shots land where aimed.
	_player.inventory.current().weapon.stats.set_value(StatIds.WEAPON_SPREAD, 0.0)
	_player.spawn_at(Vector3(0.0, 0.0, -2.0), 0.0)
	await _drive(10, 0)


func test_headshot_does_more_than_a_body_shot() -> void:
	await _shoot_at(1.13)
	assert_eq(_dummy.health.current, 110.0)
	await _shoot_at(1.64)
	assert_eq(_dummy.health.current, 10.0)


func test_a_kill_drops_the_dummy() -> void:
	await _shoot_at(1.64)
	await _shoot_at(1.64)
	assert_true(_dummy.health.is_dead())
	assert_false(_dummy.visible)


func test_knife_kills_in_reach_only() -> void:
	await _aim_and_press(1.13, PlayerCommand.Flag.MELEE)
	assert_eq(_dummy.health.current, 150.0, "Four metres is out of reach")
	_player.spawn_at(Vector3(0.0, 0.0, -4.6), 0.0)
	await _drive(40, 0)
	await _aim_and_press(1.13, PlayerCommand.Flag.MELEE)
	assert_true(_dummy.health.is_dead())


func test_death_opens_the_game_over_screen() -> void:
	_player.health.apply_damage(1000.0, 0, &"hazard")
	assert_true(_game.game_over_screen.visible)
	assert_eq(_game.game_state.phase, GameState.Phase.GAME_OVER)


func test_damage_pad_hurts() -> void:
	_player.spawn_at(Vector3(-8.0, 0.0, 7.0), 0.0)
	await _drive(60, 0)
	assert_lt(_player.health.current, 80.0)


func _shoot_at(height: float) -> void:
	await _aim_and_press(height, PlayerCommand.Flag.FIRE)


func _aim_and_press(height: float, button: int) -> void:
	var to_target: Vector3 = Vector3(0.0, height, -6.0) - _player.view_pivot.global_position
	var command: PlayerCommand = PlayerCommand.new()
	command.look_delta.y = atan2(to_target.y, -to_target.z) - _player.pitch
	command.buttons = button
	await get_tree().physics_frame
	_player.simulate(command, DELTA)
	await _drive(15, 0)


func _drive(ticks: int, buttons: int) -> void:
	for i: int in ticks:
		await get_tree().physics_frame
		var command: PlayerCommand = PlayerCommand.new()
		command.buttons = buttons
		_player.simulate(command, DELTA)
