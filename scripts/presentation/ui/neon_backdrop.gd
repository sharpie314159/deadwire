class_name NeonBackdrop
extends Control
## The dark screen behind every menu: the city backdrop art sunk deep in navy, a faint
## grid, a neon haze, corner brackets and slow drifting data motes.

const ART: Texture2D = preload("res://assets/ui/brand/menu_backdrop.png")
const MOTES: int = 46

## Alpha of the navy fill; lower lets the 3D world show through (the AV console).
@export var fill_alpha: float = 1.0
## Shows the city art under the fill (only when the fill is opaque).
@export var show_art: bool = true

var _time: float = 0.0
var _seeds: PackedVector3Array = []


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	var dice: RandomNumberGenerator = RandomNumberGenerator.new()
	dice.seed = 2088
	for i: int in MOTES:
		_seeds.append(Vector3(dice.randf(), dice.randf(), dice.randf_range(0.4, 1.0)))


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_time += delta
		queue_redraw()


func _draw() -> void:
	var area: Rect2 = Rect2(Vector2.ZERO, size)
	if show_art and fill_alpha >= 1.0:
		draw_rect(area, NeonTheme.DEEP)
		# Cover the screen, anchored to the bottom where the skyline is.
		var art: Vector2 = ART.get_size()
		var cover: float = maxf(size.x / art.x, size.y / art.y)
		var drawn: Vector2 = art * cover
		draw_texture_rect(ART, Rect2(Vector2((size.x - drawn.x) * 0.5, size.y - drawn.y),
				drawn), false, Color(0.55, 0.7, 0.9, 0.55))
		draw_rect(area, Color(NeonTheme.DEEP, 0.74))
	else:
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
	# Low magenta glow from the street below.
	var floor_glow: PackedColorArray = [Color(NeonTheme.MAGENTA, 0.0),
			Color(NeonTheme.MAGENTA, 0.0), Color(NeonTheme.MAGENTA, 0.08),
			Color(NeonTheme.MAGENTA, 0.08)]
	draw_polygon(PackedVector2Array([Vector2(0.0, size.y * 0.7), Vector2(size.x, size.y * 0.7),
			size, Vector2(0.0, size.y)]), floor_glow)
	for mote: Vector3 in _seeds:
		var rise: float = fposmod(mote.y - _time * 0.012 * mote.z, 1.0)
		var at: Vector2 = Vector2(mote.x * size.x + sin(_time * 0.3 + mote.x * 20.0) * 12.0,
				rise * size.y)
		var tint: Color = NeonTheme.CYAN if mote.z > 0.7 else NeonTheme.MAGENTA
		var alpha: float = 0.35 * mote.z * sin(rise * PI)
		draw_rect(Rect2(at, Vector2(2.0, 2.0) * (1.0 + mote.z)), Color(tint, alpha))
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
