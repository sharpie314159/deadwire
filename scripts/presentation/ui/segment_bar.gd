class_name SegmentBar
extends Control
## A meter in blocks, like the Load and Static meters of the concepts.

@export var segments: int = 12
@export var color: Color = NeonTheme.AMBER

var value: float = 0.0:
	set(next):
		value = next
		queue_redraw()
var max_value: float = 1.0:
	set(next):
		max_value = next
		queue_redraw()
## Past this, blocks turn the warning colour (Load over capacity).
var over: bool = false:
	set(next):
		over = next
		queue_redraw()


func _init() -> void:
	custom_minimum_size = Vector2(160.0, 22.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Sets value and maximum in one go.
func set_values(current: float, maximum: float) -> void:
	max_value = maxf(maximum, 0.001)
	value = current


func _draw() -> void:
	var gap: float = 4.0
	var width: float = (size.x - gap * (segments - 1)) / segments
	var lit: int = roundi(clampf(value / max_value, 0.0, 1.0) * segments)
	var shown: Color = NeonTheme.BAD if over else color
	for i: int in segments:
		var block: Rect2 = Rect2(i * (width + gap), 0.0, width, size.y)
		if i < lit:
			draw_rect(block, shown)
		else:
			draw_rect(block, Color(shown, 0.12))
			draw_rect(block, Color(shown, 0.35), false, 1.0)
