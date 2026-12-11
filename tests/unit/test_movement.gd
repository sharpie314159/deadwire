extends GutTest

const DELTA: float = 1.0 / 60.0

var _movement: PlayerMovement


func before_each() -> void:
	_movement = autofree(PlayerMovement.new())
	_movement.config = MovementConfig.new()


func test_walk_sprint_and_crouch_speeds() -> void:
	assert_almost_eq(_speed_after(30, 0), 5.0, 0.01)
	assert_almost_eq(_speed_after(30, PlayerCommand.Flag.SPRINT), 7.5, 0.01)
	assert_almost_eq(_speed_after(30, PlayerCommand.Flag.CROUCH), 2.5, 0.01)


func test_forward_follows_yaw() -> void:
	var velocity: Vector3 = _movement.step(_command(0), Vector3.ZERO, PI / 2.0, true, true, DELTA)
	assert_lt(velocity.x, 0.0)
	assert_almost_eq(velocity.z, 0.0, 0.001)


func test_sprint_runs_out_after_four_seconds_then_recovers() -> void:
	var held: int = PlayerCommand.Flag.SPRINT
	assert_almost_eq(_speed_after(240, held), 7.5, 0.01)
	assert_almost_eq(_speed_after(60, held), 5.0, 0.01)
	# Still holding the button does not restart it.
	assert_almost_eq(_speed_after(120, held), 5.0, 0.01)
	_speed_after(120, 0)
	assert_almost_eq(_speed_after(30, held), 7.5, 0.01)


func test_cannot_stand_without_headroom() -> void:
	_movement.step(_command(PlayerCommand.Flag.CROUCH), Vector3.ZERO, 0.0, true, true, DELTA)
	_movement.step(_command(0), Vector3.ZERO, 0.0, true, false, DELTA)
	assert_true(_movement.crouching)
	assert_eq(_movement.state, PlayerMovement.State.CROUCH)


func test_holding_jump_jumps_once() -> void:
	var command: PlayerCommand = _command(PlayerCommand.Flag.JUMP)
	var first: Vector3 = _movement.step(command, Vector3.ZERO, 0.0, true, true, DELTA)
	var second: Vector3 = _movement.step(command, Vector3.ZERO, 0.0, true, true, DELTA)
	assert_gt(first.y, 6.0)
	assert_lt(second.y, 0.0)


func test_modifiers_change_speed() -> void:
	var stack: ModifierStack = autofree(ModifierStack.new())
	stack.add(StatModifier.create(
			StatIds.MOVE_WALK_SPEED, StatModifier.Op.MULTIPLY, 0.2, &"test"))
	_movement.modifiers = stack
	assert_almost_eq(_speed_after(30, 0), 6.0, 0.01)


func test_crouch_while_sprinting_slides_and_slows() -> void:
	var velocity: Vector3 = Vector3(0.0, 0.0, -_speed_after(30, PlayerCommand.Flag.SPRINT))
	var buttons: int = PlayerCommand.Flag.SPRINT | PlayerCommand.Flag.CROUCH
	velocity = _movement.step(_command(buttons), velocity, 0.0, true, true, DELTA)
	assert_eq(_movement.state, PlayerMovement.State.SLIDE)
	assert_almost_eq(-velocity.z, 10.0, 0.2)
	var distance: float = 0.0
	while _movement.state == PlayerMovement.State.SLIDE:
		distance += -velocity.z * DELTA
		velocity = _movement.step(_command(buttons), velocity, 0.0, true, true, DELTA)
	assert_between(distance, 5.0, 7.0)


func test_a_slide_jump_keeps_the_speed() -> void:
	var velocity: Vector3 = Vector3(0.0, 0.0, -_speed_after(30, PlayerCommand.Flag.SPRINT))
	velocity = _movement.step(_command(PlayerCommand.Flag.SPRINT | PlayerCommand.Flag.CROUCH),
			velocity, 0.0, true, true, DELTA)
	var jump: int = PlayerCommand.Flag.CROUCH | PlayerCommand.Flag.JUMP
	velocity = _movement.step(_command(jump), velocity, 0.0, true, true, DELTA)
	assert_eq(_movement.state, PlayerMovement.State.AIR)
	for i: int in 20:
		velocity = _movement.step(_command(0), velocity, 0.0, false, true, DELTA)
	assert_gt(-velocity.z, 9.0)


func test_speed_is_capped() -> void:
	var velocity: Vector3 = _movement.step(
			_command(0), Vector3(0.0, 0.0, -30.0), 0.0, false, true, DELTA)
	assert_almost_eq(-velocity.z, 13.0, 0.001)


func test_coyote_time_allows_a_late_jump() -> void:
	_movement.step(_command(0), Vector3.ZERO, 0.0, true, true, DELTA)
	for i: int in 4:
		_movement.step(_command(0), Vector3.ZERO, 0.0, false, true, DELTA)
	var late: Vector3 = _movement.step(
			_command(PlayerCommand.Flag.JUMP), Vector3.ZERO, 0.0, false, true, DELTA)
	assert_gt(late.y, 6.0)


func test_an_early_jump_press_is_remembered() -> void:
	var held: PlayerCommand = _command(PlayerCommand.Flag.JUMP)
	_movement.step(held, Vector3.ZERO, 0.0, false, true, DELTA)
	for i: int in 4:
		_movement.step(held, Vector3.ZERO, 0.0, false, true, DELTA)
	var landing: Vector3 = _movement.step(held, Vector3.ZERO, 0.0, true, true, DELTA)
	assert_gt(landing.y, 6.0)


func _command(buttons: int) -> PlayerCommand:
	var command: PlayerCommand = PlayerCommand.new()
	command.move = Vector2(0.0, -1.0)
	command.buttons = buttons
	return command


func _speed_after(ticks: int, buttons: int) -> float:
	var velocity: Vector3 = Vector3.ZERO
	for i: int in ticks:
		velocity = _movement.step(_command(buttons), velocity, 0.0, true, true, DELTA)
	return Vector2(velocity.x, velocity.z).length()
