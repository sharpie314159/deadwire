class_name BodyFigure
extends Control
## A wireframe body for the cyberware screen, drawn from a few points, with a glowing
## joint at each implant slot. Slots with an implant fitted light up magenta.

## Where each slot sits on the body, in a 1 x 2 box (x across, y down).
const ANCHORS: Dictionary[StringName, Vector2] = {
	&"neural": Vector2(0.46, 0.04), &"optics": Vector2(0.56, 0.1),
	&"cortex": Vector2(0.42, 0.12), &"core": Vector2(0.56, 0.44),
	&"frame": Vector2(0.56, 0.76), &"arms": Vector2(0.24, 0.5),
	&"hands": Vector2(0.14, 0.98), &"skin": Vector2(0.72, 0.6),
	&"legs": Vector2(0.6, 1.45),
}
## Outline segments of the figure, as point pairs in the same 1 x 2 box.
const LINES: Array[Array] = [
	# Head and neck.
	[Vector2(0.44, 0.03), Vector2(0.56, 0.03), Vector2(0.6, 0.1), Vector2(0.57, 0.18),
		Vector2(0.5, 0.21), Vector2(0.43, 0.18), Vector2(0.4, 0.1), Vector2(0.44, 0.03)],
	[Vector2(0.46, 0.2), Vector2(0.46, 0.25), Vector2(0.54, 0.25), Vector2(0.54, 0.2)],
	# Torso.
	[Vector2(0.46, 0.25), Vector2(0.3, 0.29), Vector2(0.33, 0.55), Vector2(0.38, 0.72),
		Vector2(0.37, 0.82), Vector2(0.63, 0.82), Vector2(0.62, 0.72), Vector2(0.67, 0.55),
		Vector2(0.7, 0.29), Vector2(0.54, 0.25)],
	[Vector2(0.33, 0.55), Vector2(0.5, 0.6), Vector2(0.67, 0.55)],
	[Vector2(0.3, 0.29), Vector2(0.5, 0.42), Vector2(0.7, 0.29)],
	[Vector2(0.5, 0.25), Vector2(0.5, 0.82)],
	# Arms.
	[Vector2(0.3, 0.29), Vector2(0.23, 0.42), Vector2(0.2, 0.62), Vector2(0.16, 0.8),
		Vector2(0.13, 0.95)],
	[Vector2(0.33, 0.36), Vector2(0.28, 0.5), Vector2(0.25, 0.64), Vector2(0.2, 0.82),
		Vector2(0.17, 0.95)],
	[Vector2(0.7, 0.29), Vector2(0.77, 0.42), Vector2(0.8, 0.62), Vector2(0.84, 0.8),
		Vector2(0.87, 0.95)],
	[Vector2(0.67, 0.36), Vector2(0.72, 0.5), Vector2(0.75, 0.64), Vector2(0.8, 0.82),
		Vector2(0.83, 0.95)],
	# Hands.
	[Vector2(0.12, 0.95), Vector2(0.11, 1.03), Vector2(0.16, 1.06), Vector2(0.19, 0.96)],
	[Vector2(0.88, 0.95), Vector2(0.89, 1.03), Vector2(0.84, 1.06), Vector2(0.81, 0.96)],
	# Legs.
	[Vector2(0.37, 0.82), Vector2(0.36, 1.1), Vector2(0.38, 1.42), Vector2(0.37, 1.75),
		Vector2(0.33, 1.95), Vector2(0.45, 1.95), Vector2(0.45, 1.75), Vector2(0.47, 1.42),
		Vector2(0.49, 1.1), Vector2(0.5, 0.86)],
	[Vector2(0.63, 0.82), Vector2(0.64, 1.1), Vector2(0.62, 1.42), Vector2(0.63, 1.75),
		Vector2(0.67, 1.95), Vector2(0.55, 1.95), Vector2(0.55, 1.75), Vector2(0.53, 1.42),
		Vector2(0.51, 1.1), Vector2(0.5, 0.86)],
	[Vector2(0.38, 1.42), Vector2(0.47, 1.42)],
	[Vector2(0.62, 1.42), Vector2(0.53, 1.42)],
]

## Slots with something fitted.
var filled: Dictionary[StringName, bool] = {}
## The slot being browsed, drawn brightest.
var chosen: StringName


var _time: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(300.0, 600.0)


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_time += delta
		queue_redraw()


## Where a slot's joint is, in this control's coordinates.
func anchor(slot: StringName) -> Vector2:
	return _to_local(ANCHORS.get(slot, Vector2(0.5, 0.5)))


func _to_local(point: Vector2) -> Vector2:
	var height: float = minf(size.y, size.x * 2.0)
	var width: float = height * 0.5
	var origin: Vector2 = Vector2((size.x - width) * 0.5, (size.y - height) * 0.5)
	return origin + point * width


func _draw() -> void:
	var glow: Color = Color(NeonTheme.CYAN, 0.12)
	var edge: Color = Color(NeonTheme.CYAN, 0.85)
	for line: Array in LINES:
		var points: PackedVector2Array = []
		for point: Vector2 in line:
			points.append(_to_local(point))
		draw_polyline(points, glow, 9.0, true)
		draw_polyline(points, edge, 2.0, true)
	_draw_scan()
	for slot: StringName in ANCHORS:
		var at: Vector2 = anchor(slot)
		var lit: bool = filled.get(slot, false)
		var color: Color = NeonTheme.MAGENTA if lit else NeonTheme.CYAN
		var radius: float = 11.0 if slot == chosen else 8.0
		if slot == chosen:
			# A ping ring that keeps leaving the chosen joint.
			var ping: float = fmod(_time * 0.9, 1.0)
			draw_arc(at, radius + 4.0 + ping * 22.0, 0.0, TAU, 28,
					Color(color, 0.6 * (1.0 - ping)), 2.0, true)
		draw_circle(at, radius + 5.0, Color(color, 0.18))
		draw_arc(at, radius, 0.0, TAU, 20, color, 2.0, true)
		draw_circle(at, radius * 0.4, color)


## A bright line that sweeps down the figure, with a fading trail and a readout.
func _draw_scan() -> void:
	var top: Vector2 = _to_local(Vector2(0.0, 0.0))
	var bottom: Vector2 = _to_local(Vector2(1.0, 2.0))
	var cycle: float = fmod(_time * 0.22, 1.25)
	if cycle > 1.0:
		return
	var y: float = lerpf(top.y, bottom.y, cycle)
	var left: float = top.x - 30.0
	var right: float = bottom.x + 30.0
	var trail: float = 70.0
	draw_polygon(PackedVector2Array([Vector2(left, y - trail), Vector2(right, y - trail),
			Vector2(right, y), Vector2(left, y)]), PackedColorArray([
			Color(NeonTheme.CYAN, 0.0), Color(NeonTheme.CYAN, 0.0),
			Color(NeonTheme.CYAN, 0.12), Color(NeonTheme.CYAN, 0.12)]))
	draw_line(Vector2(left, y), Vector2(right, y), Color(NeonTheme.CYAN, 0.8), 2.0)
	var font: Font = get_theme_default_font()
	draw_string(font, Vector2(right + 6.0, y + 4.0), "SCAN %02d%%" % int(cycle * 100.0),
			HORIZONTAL_ALIGNMENT_LEFT, -1.0, 12, Color(NeonTheme.CYAN, 0.8))
