class_name DismemberComponent
extends Node
## Authoritative record of which parts an enemy has lost. Presentation listens.

signal severed(part: StringName, hit_position: Vector3, direction: Vector3)

const ARMS: Array[StringName] = [&"upper_arm_l", &"upper_arm_r"]
const FOREARMS: Array[StringName] = [&"forearm_l", &"forearm_r"]
const THIGHS: Array[StringName] = [&"thigh_l", &"thigh_r"]
const SHINS: Array[StringName] = [&"shin_l", &"shin_r"]

var data: DismemberData
## One bit per entry in `data.parts`.
var severed_mask: int = 0

var _health: PackedFloat32Array = []


func reset(parts: DismemberData, max_health: float) -> void:
	data = parts
	severed_mask = 0
	_health.clear()
	if data == null:
		return
	for part: PartData in data.parts:
		_health.append(part.health_fraction * max_health)


func is_severed(id: StringName) -> bool:
	var index: int = _index(id)
	return index >= 0 and severed_mask & (1 << index) != 0


## Applies damage taken at one hit location. `killed` is whether this hit was fatal.
func apply_hit(location: StringName, damage: float, force: float, killed: bool,
		hit_position: Vector3, direction: Vector3) -> void:
	if not NetSession.is_authority() or data == null:
		return
	_damage(location, damage, force, killed, hit_position, direction)
	var extra: PackedStringArray = data.also_damages.get(location, PackedStringArray())
	for id: String in extra:
		_damage(StringName(id), damage, force, killed, hit_position, direction)


## The plate still covering a hit location, or empty.
func plate_on(location: StringName) -> StringName:
	if data == null:
		return &""
	var plate: StringName = data.armour.get(location, &"")
	return &"" if plate.is_empty() or is_severed(plate) else plate


func arms_lost() -> int:
	var lost: int = 0
	for i: int in ARMS.size():
		if is_severed(ARMS[i]) or is_severed(FOREARMS[i]):
			lost += 1
	return lost


func is_crawling() -> bool:
	return is_severed(THIGHS[0]) or is_severed(THIGHS[1]) \
			or (is_severed(SHINS[0]) and is_severed(SHINS[1]))


func speed_multiplier() -> float:
	if data == null:
		return 1.0
	if is_crawling():
		return data.crawl_speed
	return data.limp_speed if is_severed(SHINS[0]) or is_severed(SHINS[1]) else 1.0


func damage_multiplier() -> float:
	return 1.0 if data == null or arms_lost() == 0 else data.one_arm_damage


func reach_multiplier() -> float:
	return 1.0 if data == null or arms_lost() < 2 else data.no_arm_reach


func tear_time_multiplier() -> float:
	return 1.0 if data == null or arms_lost() == 0 else data.one_arm_tear_time


func _damage(id: StringName, damage: float, force: float, killed: bool,
		hit_position: Vector3, direction: Vector3) -> void:
	var index: int = _index(id)
	if index < 0 or severed_mask & (1 << index) != 0:
		return
	var part: PartData = data.parts[index]
	_health[index] = maxf(_health[index] - damage, 0.0)
	if part.needs_kill:
		if not killed:
			return
	elif _health[index] > 0.0:
		return
	if force < part.sever_force:
		return
	_sever(index)
	severed.emit(id, hit_position, direction)


## Marks the part and everything hanging from it.
func _sever(index: int) -> void:
	severed_mask |= 1 << index
	for child: int in data.parts.size():
		if data.parts[child].parent == data.parts[index].id and severed_mask & (1 << child) == 0:
			_sever(child)


func _index(id: StringName) -> int:
	if data == null:
		return -1
	for i: int in data.parts.size():
		if data.parts[i].id == id:
			return i
	return -1


## Cuts whatever the host has cut, on a client.
func apply_mask(mask: int) -> void:
	if data == null:
		return
	for i: int in data.parts.size():
		var bit: int = 1 << i
		if mask & bit != 0 and severed_mask & bit == 0:
			severed_mask |= bit
			severed.emit(data.parts[i].id, Vector3.ZERO, Vector3.ZERO)
