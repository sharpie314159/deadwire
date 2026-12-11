class_name NeonBackdrop
extends Control
## The dark screen behind every menu: a navy fill, a faint perspective-free grid, corner
## brackets and slash marks. Drawn once; it never redraws unless resized.

## Alpha of the navy fill; lower lets the 3D world show through (the AV console).
@export var fill_alpha: float = 1.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)


func _draw() -> void:
	var area: Rect2 = Rect2(Vector2.ZERO, size)
	draw_rect(area, Color(NeonTheme.DEEP, fill_alpha))
	var step: float = 48.0
	var line: Color = Color(NeonTheme.CYAN, 0.035)
	var x: float = 0.0
	while x < size.x:
		draw_line(Vector2(x, 0.0), Vector2(x, size.y), line)
		x += step
	var y: float = 0.0
	while y < size.y:
		draw_line(Vector2(0.0, y), Vector2(size.x, y), line)
		y += step
	# A soft cyan haze from the top, like light from a neon strip.
	var haze: PackedColorArray = [Color(NeonTheme.CYAN, 0.07), Color(NeonTheme.CYAN, 0.07),
			Color(NeonTheme.CYAN, 0.0), Color(NeonTheme.CYAN, 0.0)]
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0.0),
			Vector2(size.x, size.y * 0.35), Vector2(0.0, size.y * 0.35)]), haze)
	draw_slashes(self, Vector2(24.0, size.y - 34.0), 4, NeonTheme.CYAN)
	_bracket(Vector2(12.0, 12.0), Vector2(1, 1))
	_bracket(Vector2(size.x - 12.0, size.y - 12.0), Vector2(-1, -1))


## The "////" accent used on strips and corners.
static func draw_slashes(item: CanvasItem, at: Vector2, count: int, color: Color,
		height: float = 14.0) -> void:
	for i: int in count:
		var left: float = at.x + i * 11.0
		item.draw_colored_polygon(PackedVector2Array([
				Vector2(left + 6.0, at.y), Vector2(left + 12.0, at.y),
				Vector2(left + 6.0, at.y + height), Vector2(left, at.y + height)]),
				Color(color, 0.85 - i * 0.15))


func _bracket(corner: Vector2, direction: Vector2) -> void:
	var color: Color = Color(NeonTheme.CYAN, 0.5)
	draw_line(corner, corner + Vector2(60.0 * direction.x, 0.0), color, 2.0)
	draw_line(corner, corner + Vector2(0.0, 60.0 * direction.y), color, 2.0)
