class_name IconPlate
extends Node2D
## The dark plate behind a glyph: a gradient body, faint circuit traces and scale rings.
## Its glowing rim is drawn by IconPlate.rim() on the glyph layer, so it blooms.

enum Shape { CUT, OCTAGON }

const SIZE: float = 1024.0

var shape: Shape = Shape.CUT
var color: Color = Color.WHITE
var seed_text: String = ""


static func outline(kind: Shape, inset: float = 0.0) -> PackedVector2Array:
	var lo: float = 40.0 + inset
	var hi: float = SIZE - 40.0 - inset
	if kind == Shape.OCTAGON:
		var cut: float = (hi - lo) * 0.29
		return PackedVector2Array([Vector2(lo + cut, lo), Vector2(hi - cut, lo),
				Vector2(hi, lo + cut), Vector2(hi, hi - cut), Vector2(hi - cut, hi),
				Vector2(lo + cut, hi), Vector2(lo, hi - cut), Vector2(lo, lo + cut)])
	var big: float = 150.0 - inset * 0.4
	var small: float = 46.0 - inset * 0.2
	return PackedVector2Array([Vector2(lo + big, lo), Vector2(hi - small, lo),
			Vector2(hi, lo + small), Vector2(hi, hi - big), Vector2(hi - big, hi),
			Vector2(lo + small, hi), Vector2(lo, hi - small), Vector2(lo, lo + big)])


func _draw() -> void:
	var body: PackedVector2Array = outline(shape)
	var colors: PackedColorArray = []
	for point: Vector2 in body:
		var t: float = point.y / SIZE
		colors.append(Color("12203a").lerp(Color("060a13"), t).lerp(color, 0.06 * (1.0 - t)))
	draw_polygon(body, colors)
	# Radial haze behind the glyph.
	for i: int in 12:
		draw_circle(Vector2(512, 512), 380.0 - i * 26.0, Color(color, 0.012), true, -1.0, true)
	var dice: RandomNumberGenerator = RandomNumberGenerator.new()
	dice.seed = hash(seed_text)
	var inner: PackedVector2Array = outline(shape, 70.0)
	# Circuit traces: short right-angle runs ending in a pad.
	for i: int in 22:
		var start: Vector2 = Vector2(dice.randf_range(110, 914), dice.randf_range(110, 914))
		if not Geometry2D.is_point_in_polygon(start, inner):
			continue
		var points: PackedVector2Array = [start]
		var heading: Vector2 = [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN][
				dice.randi() % 4]
		for step: int in 3:
			var next: Vector2 = points[points.size() - 1] + heading * dice.randf_range(40, 140)
			if not Geometry2D.is_point_in_polygon(next, inner):
				break
			points.append(next)
			heading = heading.rotated(PI * 0.25 * (1 if dice.randf() < 0.5 else -1))
		if points.size() < 2:
			continue
		draw_polyline(points, Color(color, 0.1), 4.0, true)
		draw_circle(points[points.size() - 1], 9.0, Color(color, 0.14), false, 3.0, true)
		draw_circle(start, 5.0, Color(color, 0.14), true, -1.0, true)
	# Scale ring with ticks.
	draw_arc(Vector2(512, 512), 400.0, 0.0, TAU, 128, Color(color, 0.1), 3.0, true)
	for i: int in 72:
		var dir: Vector2 = Vector2.RIGHT.rotated(TAU * i / 72.0)
		var inner_r: float = 386.0 if i % 6 == 0 else 394.0
		draw_line(Vector2(512, 512) + dir * inner_r, Vector2(512, 512) + dir * 400.0,
				Color(color, 0.16), 3.0, true)


## The glowing rim and its detailing, drawn on the glyph layer.
static func rim(canvas: CanvasItem, kind: Shape, tint: Color) -> void:
	var edge: PackedVector2Array = outline(kind)
	edge.append(edge[0])
	canvas.draw_polyline(edge, tint, 12.0, true)
	canvas.draw_polyline(edge, tint.lerp(Color.WHITE, 0.55), 4.0, true)
	var inner: PackedVector2Array = outline(kind, 26.0)
	inner.append(inner[0])
	canvas.draw_polyline(inner, Color(tint, 0.45), 3.0, true)
	# Notches at the middle of each side and slashes in the top right.
	for mid: Vector2 in [Vector2(512, 40), Vector2(512, 984), Vector2(40, 512), Vector2(984, 512)]:
		var along: Vector2 = Vector2(1, 0) if mid.y != 512.0 else Vector2(0, 1)
		canvas.draw_line(mid - along * 70.0, mid + along * 70.0, tint.lerp(Color.WHITE, 0.3),
				22.0, true)
	var corner: Vector2 = Vector2(700, 84) if kind == Shape.CUT else Vector2(444, 900)
	for i: int in 4:
		var x: float = corner.x + i * 34.0
		var y: float = corner.y
		canvas.draw_colored_polygon(PackedVector2Array([Vector2(x + 16, y), Vector2(x + 34, y),
				Vector2(x + 18, y + 40), Vector2(x, y + 40)]), Color(tint, 0.85 - i * 0.18))
