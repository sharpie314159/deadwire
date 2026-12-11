class_name ElementChart
extends Resource
## Which enemies are weak or resistant to what. Entries are element or subtype ids.

const WEAK_MULTIPLIER: float = 1.5
const RESIST_MULTIPLIER: float = 0.5

## Enemy id to the ids it takes more from.
@export var weak: Dictionary[StringName, PackedStringArray] = {}
@export var resist: Dictionary[StringName, PackedStringArray] = {}


## Never zero, and never above the weak multiplier, however many entries match.
func multiplier(enemy_id: StringName, subtype: ElementSubtypeData) -> float:
	if _lists(weak, enemy_id, subtype):
		return WEAK_MULTIPLIER
	if not subtype.ignores_resistance and _lists(resist, enemy_id, subtype):
		return RESIST_MULTIPLIER
	return 1.0


func _lists(table: Dictionary[StringName, PackedStringArray], enemy_id: StringName,
		subtype: ElementSubtypeData) -> bool:
	var listed: PackedStringArray = table.get(enemy_id, PackedStringArray())
	return listed.has(String(subtype.id)) or listed.has(String(subtype.element.id))
