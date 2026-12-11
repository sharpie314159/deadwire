class_name StatBlock
extends Resource
## A set of named base values, e.g. a weapon's stats before modifiers.

@export var values: Dictionary[StringName, float] = {}


func has_stat(stat_id: StringName) -> bool:
	return values.has(stat_id)


func get_value(stat_id: StringName, fallback: float = 0.0) -> float:
	return values.get(stat_id, fallback)


func set_value(stat_id: StringName, value: float) -> void:
	values[stat_id] = value
