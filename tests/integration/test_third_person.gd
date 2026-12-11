extends GutTest
## The third-person camera and the body it shows. Presentation only.

const DELTA: float = 1.0 / 60.0
const GAME_ROOT: PackedScene = preload("res://scenes/main/game_root.tscn")
const MAP: PackedScene = preload("res://scenes/maps/test_room/test_room.tscn")

var _game: GameRoot
var _player: PlayerSim
var _body: PlayerView


func before_each() -> void:
	_game = GAME_ROOT.instantiate()
	add_child_autofree(_game)
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = &"survival"
	var map: GameMap = MAP.instantiate()
	_game.start(config, map)
	_game.set_physics_process(false)
	_player = _game.players.get_player(1)
	_body = _game.find_children("*", "PlayerView", true, false)[0]


func after_each() -> void:
	Settings.third_person = false


func test_the_setting_moves_the_camera_behind() -> void:
	await _run(5)
	var first: Vector3 = _game.camera_rig.global_position
	assert_false(_body.visible)
	Settings.third_person = true
	await _run(10)
	assert_true(_body.visible)
	assert_false(_game.view_model.visible)
	assert_gt(_game.camera_rig.global_position.distance_to(first), 0.5)


func test_the_body_has_every_animation_it_asks_for() -> void:
	var animator: AnimationPlayer = _body.find_child("AnimationPlayer", true, false)
	for animation: StringName in [&"idle", &"walk", &"run", &"sprint", &"crouch_idle",
			&"crouch_walk", &"slide", &"jump", &"mantle", &"reload", &"death"]:
		assert_true(animator.has_animation(animation), String(animation))


func test_shots_are_the_same_from_either_view() -> void:
	await _run(30)
	var before: Vector3 = _player.view_pivot.global_position
	Settings.third_person = true
	await _run(5)
	assert_almost_eq(_player.view_pivot.global_position, before, Vector3.ONE * 0.05)


func _run(ticks: int) -> void:
	for i: int in ticks:
		await get_tree().physics_frame
		await get_tree().process_frame
		_game.tick(PlayerCommand.new(), DELTA)
