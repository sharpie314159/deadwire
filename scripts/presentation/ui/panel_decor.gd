class_name PanelDecor
extends RefCounted
## Detailing drawn on a titled panel, over its frame and under its content: a soft inner
## haze, "////" after the title strip, a small system code, edge ticks and a dot run.
## Hooked to the panel's draw signal, so it costs nothing until the panel redraws.


## Decorates `frame`; `strip` is the title strip inside it.
static func attach(frame: PanelContainer, strip: Control, code: String) -> void:
	frame.draw.connect(_draw.bind(frame, strip, code))
	# The strip moves when either it or its box is laid out again.
	strip.item_rect_changed.connect(frame.queue_redraw)
	(strip.get_parent() as Control).item_rect_changed.connect(frame.queue_redraw)


static func _draw(frame: PanelContainer, strip: Control, code: String) -> void:
	var size: Vector2 = frame.size
	var edge: Color = NeonTheme.MAGENTA if frame.theme_type_variation == &"MagentaPanel" \
			else NeonTheme.CYAN
	# Inner haze falling from the top edge.
	var depth: float = minf(160.0, size.y * 0.4)
	frame.draw_polygon(PackedVector2Array([Vector2(3.0, 3.0), Vector2(size.x - 3.0, 3.0),
			Vector2(size.x - 3.0, depth), Vector2(3.0, depth)]),
			PackedColorArray([Color(edge, 0.07), Color(edge, 0.07), Color(edge, 0.0),
			Color(edge, 0.0)]))
	# Slashes after the strip and a code at the right of the same row.
	var at: Vector2 = strip.position + (strip.get_parent() as Control).position
	NeonBackdrop.draw_slashes(frame, Vector2(at.x + strip.size.x + 12.0,
			at.y + strip.size.y * 0.5 - 7.0), 4, edge)
	var font: Font = frame.get_theme_default_font()
	var right: float = size.x - 22.0
	if right - (at.x + strip.size.x + 70.0) > 70.0:
		frame.draw_string(font, Vector2(right - 120.0, at.y + strip.size.y * 0.5 + 5.0), code,
				HORIZONTAL_ALIGNMENT_RIGHT, 120.0, 13, Color(NeonTheme.MUTED, 0.7))
	# Ticks on the outside of the left edge, a dot run under the bottom right corner.
	var mid: float = size.y * 0.42
	for i: int in 5:
		var y: float = mid + i * 9.0
		frame.draw_line(Vector2(-9.0, y), Vector2(-4.0 if i % 2 == 0 else -6.0, y),
				Color(edge, 0.55), 2.0)
	for i: int in 6:
		frame.draw_rect(Rect2(Vector2(size.x - 30.0 - i * 9.0, size.y + 6.0), Vector2(4.0, 4.0)),
				Color(edge, 0.7 - i * 0.1))
