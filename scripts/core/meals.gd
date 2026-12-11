class_name Meals
extends RefCounted
## Small sidegrades from the food court (design doc 24.4).

## id: name, description, stat, fraction.
const DISHES: Dictionary = {
	"noodles": ["Lantern noodles", "Sprint 5% longer", &"move.sprint_stamina", 0.05],
	"skewers": ["Pier skewers", "Reload 5% faster", &"weapon.reload_time", -0.05],
	"synth_brew": ["Synth brew", "Charge returns 10% faster", &"cyber.charge_regen", 0.1],
	"pixel_bun": ["Pixel bun", "5% more reserve ammunition", &"weapon.reserve", 0.05],
}


static func modifier(dish: String) -> StatModifier:
	if not DISHES.has(dish):
		return null
	var entry: Array = DISHES[dish]
	var stat: StringName = entry[2]
	var value: float = entry[3]
	return StatModifier.create(
			stat, StatModifier.Op.MULTIPLY, value, &"meal", StatModifier.Source.MEAL)
