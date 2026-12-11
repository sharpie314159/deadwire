class_name IconPainter
extends Node2D
## Draws one icon layer at 1024 px for tools/icons/build_icons.gd. Glyphs are written in a
## 0..100 unit box (y down) through the helpers below; every stroke gets a hot core so it
## reads as neon once the bloom pass is added on top.

const SIZE: float = 1024.0

## Called with this painter to draw; set by the builder.
var job: Callable
## Main and second colour of the icon being drawn.
var color: Color = Color.WHITE
var accent: Color = Color.WHITE
## Stroke width in units.
var width: float = 2.8
## Where unit (0, 0) lands and how many pixels a unit is.
var origin: Vector2 = Vector2(190.0, 190.0)
var unit: float = 6.44


func _draw() -> void:
	if job.is_valid():
		job.call(self)


func at(point: Vector2) -> Vector2:
	return origin + point * unit


func _pixels(points: PackedVector2Array) -> PackedVector2Array:
	var out: PackedVector2Array = []
	for point: Vector2 in points:
		out.append(at(point))
	return out


## A glowing stroke through points (units). A zero tint means the main colour.
func path(points: PackedVector2Array, closed: bool = false, tint: Color = Color(0, 0, 0, 0),
		stroke: float = -1.0) -> void:
	if points.size() < 2:
		return
	var shade: Color = color if tint.a == 0.0 else tint
	var w: float = (width if stroke < 0.0 else stroke) * unit
	var drawn: PackedVector2Array = _pixels(points)
	if closed:
		drawn.append(drawn[0])
	draw_polyline(drawn, shade, w, true)
	for point: Vector2 in drawn:
		draw_circle(point, w * 0.5, shade, true, -1.0, true)
	var hot: Color = shade.lerp(Color.WHITE, 0.6)
	draw_polyline(drawn, hot, w * 0.36, true)


func line(a: Vector2, b: Vector2, tint: Color = Color(0, 0, 0, 0), stroke: float = -1.0) -> void:
	path(PackedVector2Array([a, b]), false, tint, stroke)


## A translucent fill, brighter at the top, for volume.
func fill(points: PackedVector2Array, alpha: float = 0.3, tint: Color = Color(0, 0, 0, 0)
		) -> void:
	var shade: Color = color if tint.a == 0.0 else tint
	var top: float = INF
	var bottom: float = -INF
	for point: Vector2 in points:
		top = minf(top, point.y)
		bottom = maxf(bottom, point.y)
	var colors: PackedColorArray = []
	for point: Vector2 in points:
		var t: float = (point.y - top) / maxf(bottom - top, 0.001)
		colors.append(Color(shade, lerpf(alpha, alpha * 0.25, t)))
	var drawn: PackedVector2Array = _pixels(points)
	if Geometry2D.triangulate_polygon(drawn).is_empty():
		return
	draw_polygon(drawn, colors)


## Fill and outline in one go.
func shape(points: PackedVector2Array, alpha: float = 0.3, tint: Color = Color(0, 0, 0, 0),
		stroke: float = -1.0) -> void:
	fill(points, alpha, tint)
	path(points, true, tint, stroke)


func circle(centre: Vector2, radius: float, tint: Color = Color(0, 0, 0, 0),
		stroke: float = -1.0, alpha: float = 0.0) -> void:
	var points: PackedVector2Array = ellipse(centre, radius, radius)
	if alpha > 0.0:
		fill(points, alpha, tint)
	path(points, true, tint, stroke)


func arc(centre: Vector2, radius: float, from_degrees: float, to_degrees: float,
		tint: Color = Color(0, 0, 0, 0), stroke: float = -1.0) -> void:
	path(ellipse(centre, radius, radius, from_degrees, to_degrees, false), false, tint, stroke)


func disc(centre: Vector2, radius: float, tint: Color = Color(0, 0, 0, 0)) -> void:
	var shade: Color = color if tint.a == 0.0 else tint
	draw_circle(at(centre), radius * unit, shade, true, -1.0, true)
	draw_circle(at(centre), radius * unit * 0.45, shade.lerp(Color.WHITE, 0.6), true, -1.0, true)


## Points around an ellipse, whole or a part (degrees, 0 = right, clockwise on screen).
static func ellipse(centre: Vector2, rx: float, ry: float, from_degrees: float = 0.0,
		to_degrees: float = 360.0, closed_loop: bool = true) -> PackedVector2Array:
	var out: PackedVector2Array = []
	var steps: int = maxi(8, int(absf(to_degrees - from_degrees) / 6.0))
	var last: int = steps - 1 if closed_loop and absf(to_degrees - from_degrees) >= 360.0 \
			else steps
	for i: int in last + 1:
		var a: float = deg_to_rad(lerpf(from_degrees, to_degrees, float(i) / steps))
		out.append(centre + Vector2(cos(a) * rx, sin(a) * ry))
	return out


static func regular(centre: Vector2, radius: float, sides: int, turn_degrees: float = 0.0
		) -> PackedVector2Array:
	var out: PackedVector2Array = []
	for i: int in sides:
		var a: float = deg_to_rad(turn_degrees + 360.0 * i / sides)
		out.append(centre + Vector2(cos(a), sin(a)) * radius)
	return out


## A cubic curve as points.
static func curve(a: Vector2, c1: Vector2, c2: Vector2, b: Vector2, steps: int = 20
		) -> PackedVector2Array:
	var out: PackedVector2Array = []
	for i: int in steps + 1:
		var t: float = float(i) / steps
		var u: float = 1.0 - t
		out.append(a * u * u * u + c1 * 3.0 * u * u * t + c2 * 3.0 * u * t * t + b * t * t * t)
	return out


## Moves and turns a set of points about a pivot.
static func moved(points: PackedVector2Array, offset: Vector2, turn_degrees: float = 0.0,
		pivot: Vector2 = Vector2(50, 50), scale: float = 1.0) -> PackedVector2Array:
	var out: PackedVector2Array = []
	var a: float = deg_to_rad(turn_degrees)
	for point: Vector2 in points:
		out.append(pivot + ((point - pivot) * scale).rotated(a) + offset)
	return out


static func rect(x: float, y: float, w: float, h: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x, y), Vector2(x + w, y), Vector2(x + w, y + h),
			Vector2(x, y + h)])


## A rectangle with cut corners.
static func chamfer(x: float, y: float, w: float, h: float, cut: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x + cut, y), Vector2(x + w - cut, y),
			Vector2(x + w, y + cut), Vector2(x + w, y + h - cut), Vector2(x + w - cut, y + h),
			Vector2(x + cut, y + h), Vector2(x, y + h - cut), Vector2(x, y + cut)])
