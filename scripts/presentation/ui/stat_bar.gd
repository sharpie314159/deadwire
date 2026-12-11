class_name StatBar
extends Control
## One Gunsmith stat: name and value above a thin bar. The part of the bar a build adds is
## green, the part it takes away red, so the change shows before reading numbers.

var title: String = ""
var shown_value: String = ""
## Fractions of the bar, 0 to 1.
var base_fill: float = 0.0
var fill: float = 0.0
## Colour of the change: better or worse for the player.
var better: bool = true


func _init() -> void:
	custom_minimum_size = Vector2(240.0, 42.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Updates the bar; `good` says whether the change helps the player.
func show_stat(stat_title: String, value_text: String, base: float, now: float,
		good: bool) -> void:
	title = stat_title
	shown_value = value_text
	base_fill = clampf(base, 0.0, 1.0)
	fill = clampf(now, 0.0, 1.0)
	better = good
	queue_redraw()


func _draw() -> void:
	var font: Font = get_theme_default_font()
	var font_size: int = 18
	draw_string(font, Vector2(0.0, 18.0), title, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size,
			NeonTheme.TEXT)
	var changed: bool = not is_equal_approx(base_fill, fill)
	draw_string(font, Vector2(0.0, 18.0), shown_value, HORIZONTAL_ALIGNMENT_RIGHT, size.x,
			font_size, (NeonTheme.GOOD if better else NeonTheme.BAD) if changed else NeonTheme.TEXT)
	var track: Rect2 = Rect2(0.0, 28.0, size.x, 6.0)
	draw_rect(track, Color(NeonTheme.CYAN_DIM, 0.35))
	var low: float = minf(base_fill, fill)
	draw_rect(Rect2(track.position, Vector2(track.size.x * low, track.size.y)), NeonTheme.CYAN)
	if changed:
		var delta: Color = NeonTheme.GOOD if better else NeonTheme.BAD
		draw_rect(Rect2(track.position.x + track.size.x * low, track.position.y,
				track.size.x * absf(fill - base_fill), track.size.y), delta)
