class_name MapHologramView
extends Control
## The chosen mission drawn as a hologram: its rooms (MapData.footprint) as raised
## wireframe blocks in an isometric view, inside a dashed scanner ring.

const WALL: float = 0.55

var _rooms: Array[Rect2] = []
var _open: bool = true


var _time: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_time += delta
		queue_redraw()


## Shows a map's rooms; locked maps draw grey.
func show_map(map: MapData, open: bool) -> void:
	_rooms.clear()
	if map != null:
		_rooms.assign(map.footprint)
	_open = open
	queue_redraw()


func _draw() -> void:
	var centre: Vector2 = size * 0.5
	var ring: float = minf(size.x, size.y * 1.8) * 0.45
	var tint: Color = NeonTheme.CYAN if _open else NeonTheme.LOCKED
	_dashed_ellipse(centre, Vector2(ring, ring * 0.5), Color(tint, 0.35))
	_dashed_ellipse(centre, Vector2(ring * 0.8, ring * 0.4), Color(tint, 0.15))
	_draw_sweep(centre, ring, tint)
	if _rooms.is_empty():
		var font: Font = get_theme_default_font()
		draw_string(font, centre + Vector2(-200.0, 8.0), "NO SURVEY DATA",
				HORIZONTAL_ALIGNMENT_CENTER, 400.0, 22, Color(tint, 0.6))
		return
	var bounds: Rect2 = _rooms[0]
	for room: Rect2 in _rooms:
		bounds = bounds.merge(room)
	# Fit the projected bounds inside the ring.
	var span: float = maxf(bounds.size.x + bounds.size.y, 1.0)
	var scale: float = ring * 2.3 / span
	var lift: float = WALL * scale * 10.0
	var order: Array[Rect2] = _rooms.duplicate()
	order.sort_custom(func(a: Rect2, b: Rect2) -> bool:
		return a.get_center().x + a.get_center().y < b.get_center().x + b.get_center().y)
	for room: Rect2 in order:
		var corners: PackedVector2Array = []
		for point: Vector2 in [room.position, Vector2(room.end.x, room.position.y), room.end,
				Vector2(room.position.x, room.end.y)]:
			corners.append(_project(point - bounds.get_center(), scale) + centre
					+ Vector2(0.0, lift * 0.5))
		var tops: PackedVector2Array = []
		for corner: Vector2 in corners:
			tops.append(corner - Vector2(0.0, lift))
		draw_colored_polygon(corners, Color(tint, 0.06))
		draw_colored_polygon(tops, Color(NeonTheme.MAGENTA if _open else tint, 0.12))
		for i: int in 4:
			draw_line(corners[i], tops[i], Color(tint, 0.6), 1.5, true)
		var outline: PackedVector2Array = tops.duplicate()
		outline.append(tops[0])
		draw_polyline(outline, tint, 2.0, true)
		var base: PackedVector2Array = corners.duplicate()
		base.append(corners[0])
		draw_polyline(base, Color(tint, 0.4), 1.0, true)


func _project(point: Vector2, scale: float) -> Vector2:
	return Vector2(point.x - point.y, (point.x + point.y) * 0.5) * scale * 0.7


func _dashed_ellipse(centre: Vector2, radius: Vector2, color: Color) -> void:
	var steps: int = 72
	for i: int in steps:
		if i % 2 == 1:
			continue
		var a: float = TAU * i / steps
		var b: float = TAU * (i + 1) / steps
		draw_line(centre + Vector2(cos(a), sin(a)) * radius,
				centre + Vector2(cos(b), sin(b)) * radius, color, 2.0, true)


## A radar arm turning around the ring, a pulse spreading out from the centre and the
## projector beam under the model.
func _draw_sweep(centre: Vector2, ring: float, tint: Color) -> void:
	var radius: Vector2 = Vector2(ring, ring * 0.5)
	var angle: float = _time * 0.8
	var fan: PackedVector2Array = [centre]
	var colors: PackedColorArray = [Color(tint, 0.0)]
	for i: int in 13:
		var a: float = angle - 0.6 + 0.05 * i
		fan.append(centre + Vector2(cos(a), sin(a)) * radius)
		colors.append(Color(tint, 0.02 + 0.012 * i))
	draw_polygon(fan, colors)
	draw_line(centre, centre + Vector2(cos(angle), sin(angle)) * radius, Color(tint, 0.6), 2.0,
			true)
	var pulse: float = fmod(_time * 0.5, 1.0)
	_dashed_ellipse(centre, radius * pulse, Color(tint, 0.4 * (1.0 - pulse)))
	draw_polygon(PackedVector2Array([centre + Vector2(-ring * 0.12, ring * 0.62),
			centre + Vector2(ring * 0.12, ring * 0.62), centre + Vector2(ring * 0.75, 0.0),
			centre + Vector2(-ring * 0.75, 0.0)]), PackedColorArray([Color(tint, 0.1),
			Color(tint, 0.1), Color(tint, 0.0), Color(tint, 0.0)]))
