class_name FlightOverlay
extends Control
## Rain past the AV's window while a map loads, fading out on landing.

const FADE_SECONDS: float = 0.7
const STREAKS: int = 160

var _label: Label
var _time: float = 0.0
var _landing: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 40)
	_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	add_child(_label)


func begin(homeward: bool) -> void:
	_label.text = "Heading back to the Aerie" if homeward else "In flight"
	_landing = false
	modulate.a = 1.0
	show()


func land() -> void:
	_landing = true


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	if _landing:
		modulate.a -= delta / FADE_SECONDS
		if modulate.a <= 0.0:
			hide()
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.03, 0.08))
	for i: int in STREAKS:
		var seeded: float = fmod(sin(i * 91.7) * 4378.5, 1.0)
		var across: float = absf(seeded) * (size.x + 400.0) - 200.0
		var fall: float = fmod(_time * (900.0 + 500.0 * absf(seeded)) + i * 137.0, size.y + 100.0)
		var from: Vector2 = Vector2(across - fall * 0.35, fall - 50.0)
		draw_line(from, from + Vector2(-14.0, 40.0), Color(0.4, 0.7, 1.0, 0.35), 1.5)
