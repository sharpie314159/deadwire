class_name ArcadePanel
extends Control
## SIGNAL DODGE, the cabinet in the food court: stay out of the falling static.

signal closed

const FIELD: Vector2 = Vector2(480.0, 600.0)
const PLAYER_SIZE: Vector2 = Vector2(36.0, 20.0)
const BLOCK: float = 32.0
const SPEED: float = 420.0

var score: float = 0.0

var _x: float = FIELD.x * 0.5
var _blocks: Array[Vector2] = []
var _wait: float = 0.0
var _over: bool = false
var _left: bool = false
var _right: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			restart())


func restart() -> void:
	score = 0.0
	_blocks.clear()
	_x = FIELD.x * 0.5
	_over = false
	_left = false
	_right = false


func close() -> void:
	hide()
	closed.emit()


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if not _over:
		advance(float(_right) - float(_left), delta)
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event.is_action(&"ui_left"):
		_left = event.is_pressed()
	elif event.is_action(&"ui_right"):
		_right = event.is_pressed()
	elif event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
	elif _over and event.is_action_pressed(&"ui_accept"):
		restart()


func advance(steer: float, delta: float) -> void:
	score += delta * 10.0
	_x = clampf(_x + steer * SPEED * delta, PLAYER_SIZE.x * 0.5, FIELD.x - PLAYER_SIZE.x * 0.5)
	_wait -= delta
	if _wait <= 0.0:
		_wait = maxf(0.55 - score * 0.002, 0.16)
		_blocks.append(Vector2(randf_range(0.0, FIELD.x - BLOCK), -BLOCK))
	var ship: Rect2 = Rect2(Vector2(_x - PLAYER_SIZE.x * 0.5, FIELD.y - 40.0), PLAYER_SIZE)
	for i: int in range(_blocks.size() - 1, -1, -1):
		_blocks[i].y += (220.0 + score) * delta
		if Rect2(_blocks[i], Vector2(BLOCK, BLOCK)).intersects(ship):
			_end()
		if _blocks[i].y > FIELD.y:
			_blocks.remove_at(i)


func _end() -> void:
	_over = true
	if int(score) > MetaProgress.number(ProgressionService.profile, "arcade_best"):
		ProgressionService.profile["arcade_best"] = int(score)
		ProgressionService.save_profile()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.02, 0.05, 0.96))
	var origin: Vector2 = (size - FIELD) * 0.5
	draw_rect(Rect2(origin, FIELD), Color(0.06, 0.07, 0.12))
	for block: Vector2 in _blocks:
		draw_rect(Rect2(origin + block, Vector2(BLOCK, BLOCK)), Color(1.0, 0.17, 0.84))
	draw_rect(Rect2(origin + Vector2(_x - PLAYER_SIZE.x * 0.5, FIELD.y - 40.0), PLAYER_SIZE),
			Color(0.2, 0.95, 1.0))
	var font: Font = ThemeDB.fallback_font
	draw_string(font, origin + Vector2(0.0, -16.0), "SIGNAL DODGE   %d   BEST %d" % [
			int(score), MetaProgress.number(ProgressionService.profile, "arcade_best")],
			HORIZONTAL_ALIGNMENT_LEFT, -1.0, 24)
	if _over:
		draw_string(font, origin + Vector2(70.0, FIELD.y * 0.5), "Static got you. Accept to retry.",
				HORIZONTAL_ALIGNMENT_LEFT, -1.0, 24)
