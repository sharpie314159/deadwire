class_name PoolManager
extends Node
## Pre-built enemies of each type, so nothing is instantiated during combat.

var _free: Dictionary[StringName, Array] = {}
var _types: Dictionary[EnemySim, StringName] = {}
var _data: Dictionary[StringName, EnemyData] = {}


func prewarm(data: EnemyData, count: int) -> void:
	if not _free.has(data.id):
		_free[data.id] = []
	_data[data.id] = data
	for i: int in count:
		var enemy: EnemySim = data.scene.instantiate()
		add_child(enemy)
		_free[data.id].append(enemy)
		_types[enemy] = data.id


## The data a type was prewarmed from.
func data_for(id: StringName) -> EnemyData:
	return _data.get(id)


## Null when every enemy of the type is in use.
func acquire(id: StringName) -> EnemySim:
	var free: Array = _free.get(id, [])
	return null if free.is_empty() else free.pop_back()


func release(enemy: EnemySim) -> void:
	var free: Array = _free[_types[enemy]]
	if enemy in free:
		return
	enemy.release()
	free.append(enemy)


func free_count(id: StringName) -> int:
	var free: Array = _free.get(id, [])
	return free.size()


func size() -> int:
	return _types.size()
