class_name SkillTree
extends RefCounted
## Rules for unlocking and equipping skill nodes.

const BRANCHES: Array[StringName] = [
	&"runner", &"marksman", &"survivor", &"tinkerer", &"seeker"]
## Most points that can be equipped at once.
const EQUIP_CAP: int = 40


static func node(id: StringName) -> SkillNodeData:
	return Armoury.skill(id)


static func equip_budget(level: int) -> int:
	return mini(level + 2, EQUIP_CAP)


static func cost_of(ids: Array) -> int:
	var total: int = 0
	for id: String in ids:
		var data: SkillNodeData = node(StringName(id))
		if data != null:
			total += data.cost
	return total


## Whether `id` could be added to this set of nodes: its parent is there and no rival is.
static func fits(id: StringName, ids: Array) -> bool:
	var data: SkillNodeData = node(id)
	if data == null or ids.has(String(id)):
		return false
	if not data.requires.is_empty() and not ids.has(String(data.requires)):
		return false
	if not data.choice_group.is_empty():
		for other: String in ids:
			var rival: SkillNodeData = node(StringName(other))
			if rival != null and rival.choice_group == data.choice_group:
				return false
	return true


## Drops nodes whose parent was removed, until the set is consistent.
static func pruned(ids: Array) -> Array:
	var kept: Array = []
	var added: bool = true
	while added:
		added = false
		for id: String in ids:
			if not kept.has(id) and fits(StringName(id), kept):
				kept.append(id)
				added = true
	return kept
