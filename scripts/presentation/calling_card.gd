class_name CallingCard
extends Control
## A calling card drawn from its colour and id: no two stripe the same way.

var card: CosmeticData


func _init() -> void:
	custom_minimum_size = Vector2(360.0, 96.0)


func show_card(shown: CosmeticData) -> void:
	card = shown
	visible = card != null
	queue_redraw()


func _draw() -> void:
	if card == null:
		return
	var area: Vector2 = custom_minimum_size
	draw_rect(Rect2(Vector2.ZERO, area), Color(0.05, 0.06, 0.1))
	var seed_value: int = String(card.id).hash()
	for i: int in 6:
		var at: float = 150.0 + ((seed_value >> (i * 4)) & 15) * 13.0
		var wide: float = 6.0 + ((seed_value >> (i * 3)) & 7) * 3.0
		draw_colored_polygon(PackedVector2Array([Vector2(at, 0.0), Vector2(at + wide, 0.0),
				Vector2(at + wide - 40.0, area.y), Vector2(at - 40.0, area.y)]),
				Color(card.colour, 0.18 + 0.08 * (i % 3)))
	draw_rect(Rect2(Vector2.ZERO, area), card.colour, false, 3.0)
	draw_string(ThemeDB.fallback_font, Vector2(16.0, 38.0), card.title,
			HORIZONTAL_ALIGNMENT_LEFT, area.x - 32.0, 26, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(16.0, 70.0), Settings.player_name,
			HORIZONTAL_ALIGNMENT_LEFT, area.x - 32.0, 18, card.colour)
