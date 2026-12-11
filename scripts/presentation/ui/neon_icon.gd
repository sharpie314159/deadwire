class_name NeonIcon
extends Control
## Small line icons drawn in code, so no image files are needed: lock, plus, check,
## chevrons and a dot.

enum Kind { LOCK, PLUS, CHECK, LEFT, RIGHT, DOT }

var kind: Kind = Kind.LOCK
var color: Color = NeonTheme.MUTED


static func make(icon: Kind, tint: Color, side: float = 22.0) -> NeonIcon:
	var made: NeonIcon = NeonIcon.new()
	made.kind = icon
	made.color = tint
	made.custom_minimum_size = Vector2(side, side)
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return made


func _draw() -> void:
	var s: float = minf(size.x, size.y)
	var o: Vector2 = (size - Vector2(s, s)) * 0.5
	var w: float = maxf(2.0, s * 0.09)
	match kind:
		Kind.LOCK:
			draw_rect(Rect2(o + Vector2(s * 0.2, s * 0.45), Vector2(s * 0.6, s * 0.45)), color,
					false, w)
			draw_arc(o + Vector2(s * 0.5, s * 0.45), s * 0.2, PI, TAU, 10, color, w)
			draw_line(o + Vector2(s * 0.3, s * 0.45), o + Vector2(s * 0.3, s * 0.4), color, w)
			draw_line(o + Vector2(s * 0.7, s * 0.45), o + Vector2(s * 0.7, s * 0.4), color, w)
			draw_circle(o + Vector2(s * 0.5, s * 0.66), s * 0.06, color)
		Kind.PLUS:
			draw_line(o + Vector2(s * 0.5, s * 0.2), o + Vector2(s * 0.5, s * 0.8), color, w)
			draw_line(o + Vector2(s * 0.2, s * 0.5), o + Vector2(s * 0.8, s * 0.5), color, w)
		Kind.CHECK:
			draw_polyline(PackedVector2Array([o + Vector2(s * 0.18, s * 0.52),
					o + Vector2(s * 0.42, s * 0.75), o + Vector2(s * 0.85, s * 0.25)]), color, w)
		Kind.LEFT:
			draw_polyline(PackedVector2Array([o + Vector2(s * 0.62, s * 0.2),
					o + Vector2(s * 0.32, s * 0.5), o + Vector2(s * 0.62, s * 0.8)]), color, w)
		Kind.RIGHT:
			draw_polyline(PackedVector2Array([o + Vector2(s * 0.38, s * 0.2),
					o + Vector2(s * 0.68, s * 0.5), o + Vector2(s * 0.38, s * 0.8)]), color, w)
		Kind.DOT:
			draw_circle(o + Vector2(s, s) * 0.5, s * 0.22, color)
