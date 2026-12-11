class_name NeonFocus
extends Control
## A lock-on frame that glides to whichever control inside its parent has focus: four
## corner brackets that snap in from a little wider and pulse gently. Purely visual; the
## theme's focus box still marks focus when this is absent.

const SPEED: float = 16.0
const SNAP: float = 14.0
const ARM: float = 12.0

var _rect: Rect2 = Rect2()
var _target: Control
var _spread: float = 0.0
var _time: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_time += delta
	var owner_control: Control = get_viewport().gui_get_focus_owner()
	var parent: Node = get_parent()
	if owner_control == null or parent == null or not parent.is_ancestor_of(owner_control) \
			or not owner_control.is_visible_in_tree():
		if _target != null:
			_target = null
			queue_redraw()
		return
	var goal: Rect2 = Rect2(owner_control.global_position - global_position,
			owner_control.size * owner_control.get_global_transform().get_scale())
	if owner_control != _target:
		if _target == null:
			_rect = goal
		_target = owner_control
		_spread = SNAP
	var weight: float = clampf(delta * SPEED, 0.0, 1.0)
	_rect.position = _rect.position.lerp(goal.position, weight)
	_rect.size = _rect.size.lerp(goal.size, weight)
	_spread = lerpf(_spread, 0.0, weight)
	queue_redraw()


func _draw() -> void:
	if _target == null:
		return
	var box: Rect2 = _rect.grow(5.0 + _spread)
	var pulse: float = 0.65 + 0.35 * sin(_time * 4.5)
	var color: Color = Color(NeonTheme.MAGENTA, pulse)
	var glow: Color = Color(NeonTheme.MAGENTA, 0.18 * pulse)
	var corners: Array[Vector2] = [box.position, Vector2(box.end.x, box.position.y), box.end,
			Vector2(box.position.x, box.end.y)]
	var directions: Array[Vector2] = [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1),
			Vector2(1, -1)]
	for i: int in 4:
		var at: Vector2 = corners[i]
		var turn: Vector2 = directions[i]
		var points: PackedVector2Array = [at + Vector2(0.0, ARM * turn.y), at,
				at + Vector2(ARM * turn.x, 0.0)]
		draw_polyline(points, glow, 7.0)
		draw_polyline(points, color, 2.0)
