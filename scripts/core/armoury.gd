class_name Armoury
extends RefCounted
## Looks up weapons, parts, elements and camos by id, and builds a player's weapons.

static var _tables: Dictionary[String, Dictionary] = {}


static func attachment(id: StringName) -> AttachmentData:
	return _table("res://data/attachments").get(id)


static func attachments() -> Array[AttachmentData]:
	var found: Array[AttachmentData] = []
	for part: AttachmentData in _table("res://data/attachments").values():
		found.append(part)
	found.sort_custom(func(a: AttachmentData, b: AttachmentData) -> bool:
		return a.unlock_level < b.unlock_level)
	return found


static func element(id: StringName) -> ElementSubtypeData:
	return _table("res://data/elements").get(id)


static func elements() -> Array[ElementSubtypeData]:
	var found: Array[ElementSubtypeData] = []
	for entry: Resource in _table("res://data/elements").values():
		if entry is ElementSubtypeData:
			found.append(entry)
	return found


static func camo(id: StringName) -> CamoData:
	return _table("res://data/camos").get(id)


static func camos() -> Array[CamoData]:
	var found: Array[CamoData] = []
	for entry: CamoData in _table("res://data/camos").values():
		found.append(entry)
	found.sort_custom(func(a: CamoData, b: CamoData) -> bool: return a.order < b.order)
	return found


static func weapons() -> Array[WeaponData]:
	var found: Array[WeaponData] = []
	for entry: WeaponData in _table("res://data/weapons").values():
		found.append(entry)
	return found


static func skill(id: StringName) -> SkillNodeData:
	return _table("res://data/skills").get(id)


static func skills() -> Array[SkillNodeData]:
	var found: Array[SkillNodeData] = []
	for entry: SkillNodeData in _table("res://data/skills").values():
		found.append(entry)
	found.sort_custom(func(a: SkillNodeData, b: SkillNodeData) -> bool:
		return a.order < b.order)
	return found


static func implant(id: StringName) -> CyberwareData:
	return _table("res://data/cyberware").get(id)


static func implants() -> Array[CyberwareData]:
	var found: Array[CyberwareData] = []
	for entry: CyberwareData in _table("res://data/cyberware").values():
		found.append(entry)
	found.sort_custom(func(a: CyberwareData, b: CyberwareData) -> bool:
		return String(a.slot) + a.display_name < String(b.slot) + b.display_name)
	return found


## The weapon with this player's chosen build on it.
static func for_player(data: WeaponData, player: PlayerSim) -> ResolvedWeapon:
	var build: Dictionary = player.builds.get(String(data.id), {})
	var level: int = player.weapon_levels.get(String(data.id), 1)
	var budget: int = roundi(player.modifiers.get_stat(StatIds.GUNSMITH_BUDGET, WeaponBuild.BUDGET))
	return WeaponBuild.from_dict(build).resolve(
			data, level, player.modifiers.pure_ruleset, budget)


## Resources in a folder by their id.
static func _table(folder: String) -> Dictionary:
	if not _tables.has(folder):
		var table: Dictionary = {}
		for file: String in ResourceLoader.list_directory(folder):
			if not file.ends_with(".tres"):
				continue
			var entry: Resource = load(folder.path_join(file))
			if entry != null and "id" in entry:
				var id: StringName = entry.get("id")
				table[id] = entry
		_tables[folder] = table
	return _tables[folder]
