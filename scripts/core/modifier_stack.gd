class_name ModifierStack
extends Node
## All stat modifiers on one actor.
## Order: base, then every ADD, then the summed MULTIPLY fractions, then OVERRIDE.

signal changed

## Pure ruleset: persistent-progression sources are ignored.
var pure_ruleset: bool = false:
	set(value):
		pure_ruleset = value
		_invalidate()

var _modifiers: Array[StatModifier] = []
var _tags: Dictionary[StringName, bool] = {}
## stat id -> Vector3(add, multiply, override); override is NAN when absent.
var _cache: Dictionary[StringName, Vector3] = {}


func add(modifier: StatModifier) -> void:
	_modifiers.append(modifier)
	_invalidate()


func remove_source(source_id: StringName) -> void:
	for i: int in range(_modifiers.size() - 1, -1, -1):
		if _modifiers[i].source_id == source_id:
			_modifiers.remove_at(i)
	_invalidate()


## Switches a condition tag on or off.
func set_tag(tag: StringName, active: bool) -> void:
	if _tags.has(tag) == active:
		return
	if active:
		_tags[tag] = true
	else:
		_tags.erase(tag)
	_invalidate()


func get_stat(stat_id: StringName, base: float) -> float:
	if not _cache.has(stat_id):
		_cache[stat_id] = _collect(stat_id)
	var totals: Vector3 = _cache[stat_id]
	if not is_nan(totals.z):
		return totals.z
	return (base + totals.x) * (1.0 + totals.y)


func _collect(stat_id: StringName) -> Vector3:
	var totals: Vector3 = Vector3(0.0, 0.0, NAN)
	for modifier: StatModifier in _modifiers:
		if modifier.stat_id != stat_id or not _applies(modifier):
			continue
		match modifier.op:
			StatModifier.Op.ADD:
				totals.x += modifier.value
			StatModifier.Op.MULTIPLY:
				totals.y += modifier.value
			StatModifier.Op.OVERRIDE:
				totals.z = modifier.value
	return totals


func _applies(modifier: StatModifier) -> bool:
	if pure_ruleset and modifier.source_type in [
			StatModifier.Source.SKILL_TREE, StatModifier.Source.ATTACHMENT_STAT]:
		return false
	return modifier.condition.is_empty() or _tags.has(modifier.condition)


func _invalidate() -> void:
	_cache.clear()
	changed.emit()
