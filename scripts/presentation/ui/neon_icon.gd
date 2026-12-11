class_name NeonIcon
extends Control
## Small line icons drawn in code, so no image files are needed: lock, plus, check,
## chevrons, a dot and one glyph per skill branch.

enum Kind { LOCK, PLUS, CHECK, LEFT, RIGHT, DOT, RUNNER, MARKSMAN, SURVIVOR, TINKERER, SEEKER }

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
		Kind.RUNNER:
			for shift: float in [0.0, 0.28]:
				draw_polyline(PackedVector2Array([o + Vector2(s * (0.22 + shift), s * 0.2),
						o + Vector2(s * (0.48 + shift), s * 0.5),
						o + Vector2(s * (0.22 + shift), s * 0.8)]), color, w)
		Kind.MARKSMAN:
			var middle: Vector2 = o + Vector2(s, s) * 0.5
			draw_arc(middle, s * 0.3, 0.0, TAU, 24, color, w, true)
			for turn: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
				draw_line(middle + turn * s * 0.16, middle + turn * s * 0.46, color, w)
			draw_circle(middle, s * 0.05, color)
		Kind.SURVIVOR:
			var shield: PackedVector2Array = [o + Vector2(s * 0.5, s * 0.12),
					o + Vector2(s * 0.82, s * 0.24), o + Vector2(s * 0.76, s * 0.62),
					o + Vector2(s * 0.5, s * 0.88), o + Vector2(s * 0.24, s * 0.62),
					o + Vector2(s * 0.18, s * 0.24), o + Vector2(s * 0.5, s * 0.12)]
			draw_polyline(shield, color, w, true)
			draw_line(o + Vector2(s * 0.5, s * 0.34), o + Vector2(s * 0.5, s * 0.64), color, w)
			draw_line(o + Vector2(s * 0.35, s * 0.48), o + Vector2(s * 0.65, s * 0.48), color, w)
		Kind.TINKERER:
			var middle: Vector2 = o + Vector2(s, s) * 0.5
			var nut: PackedVector2Array = []
			for i: int in 7:
				var a: float = TAU * i / 6.0
				nut.append(middle + Vector2(cos(a), sin(a)) * s * 0.36)
			draw_polyline(nut, color, w, true)
			draw_arc(middle, s * 0.13, 0.0, TAU, 16, color, w, true)
		Kind.SEEKER:
			var middle: Vector2 = o + Vector2(s, s) * 0.5
			var eye: PackedVector2Array = []
			for i: int in 25:
				var a: float = TAU * i / 24.0
				eye.append(middle + Vector2(cos(a) * s * 0.4, sin(a) * s * 0.2))
			draw_polyline(eye, color, w, true)
			draw_circle(middle, s * 0.11, color)
