class_name WeaponBuild
extends RefCounted
## A choice of parts for one weapon. Resolving it gives the weapon the game fires.

const SLOTS: Array[StringName] = [
	&"optic", &"muzzle", &"barrel", &"underbarrel", &"magazine", &"stock", &"caliber"]
const BUDGET: int = 10

## Slot to attachment id.
var parts: Dictionary[StringName, StringName] = {}
var element: StringName
var camo: StringName
## street, corp or salvage; empty is factory.
var skin: StringName
var reticle: int = 0


static func from_dict(data: Dictionary) -> WeaponBuild:
	var build: WeaponBuild = WeaponBuild.new()
	var stored: Dictionary = data.get("parts", {})
	for slot: String in stored:
		var id: String = stored[slot]
		build.parts[StringName(slot)] = StringName(id)
	var element_id: String = data.get("element", "")
	build.element = StringName(element_id)
	var camo_id: String = data.get("camo", "")
	build.camo = StringName(camo_id)
	var skin_id: String = data.get("skin", "")
	build.skin = StringName(skin_id)
	var reticle_index: float = data.get("reticle", 0)
	build.reticle = int(reticle_index)
	return build


func to_dict() -> Dictionary:
	var stored: Dictionary = {}
	for slot: StringName in parts:
		stored[String(slot)] = String(parts[slot])
	return {"parts": stored, "element": String(element), "camo": String(camo), "skin": String(skin),
			"reticle": reticle}


static func is_shotgun(data: WeaponData) -> bool:
	return data.stats.get_value(StatIds.WEAPON_PELLETS) > 1.0


## Whether the weapon has the slot and the part suits it, whatever its level or budget.
static func fits(data: WeaponData, part: AttachmentData) -> bool:
	if part == null or not data.slots.has(String(part.slot)):
		return false
	if part.for_shotguns and not is_shotgun(data):
		return false
	return not (part.not_for_shotguns and is_shotgun(data))


func cost() -> int:
	var total: int = 0
	for slot: StringName in parts:
		var part: AttachmentData = Armoury.attachment(parts[slot])
		if part != null:
			total += part.cost
	var subtype: ElementSubtypeData = Armoury.element(element)
	return total + (0 if subtype == null else subtype.cost)


## Everything wrong with this build at that weapon level; empty when it is legal.
func errors(data: WeaponData, level: int) -> PackedStringArray:
	var found: PackedStringArray = []
	for slot: StringName in parts:
		var part: AttachmentData = Armoury.attachment(parts[slot])
		if part == null or part.slot != slot or not fits(data, part):
			found.append("%s does not fit" % parts[slot])
		elif part.unlock_level > level:
			found.append("%s unlocks at level %d" % [part.display_name, part.unlock_level])
	if not element.is_empty():
		var subtype: ElementSubtypeData = Armoury.element(element)
		if subtype == null or not data.slots.has("element"):
			found.append("%s cannot be loaded" % element)
		elif subtype.unlock_level > level:
			found.append("%s unlocks at level %d" % [subtype.display_name, subtype.unlock_level])
	if cost() > BUDGET:
		found.append("Over budget: %d of %d" % [cost(), BUDGET])
	return found


## Parts that are not allowed are left off. `pure` drops all stat changes and elements.
func resolve(data: WeaponData, level: int, pure: bool = false,
		budget: int = BUDGET) -> ResolvedWeapon:
	var weapon: ResolvedWeapon = ResolvedWeapon.from_data(data)
	weapon.camo = Armoury.camo(camo)
	weapon.skin = skin
	weapon.reticle = reticle
	var used: int = 0
	var modifiers: Array[StatModifier] = []
	for slot: StringName in SLOTS:
		var id: StringName = parts.get(slot, &"")
		var part: AttachmentData = Armoury.attachment(id)
		if part == null or part.slot != slot or not fits(data, part) \
				or part.unlock_level > level or used + part.cost > budget:
			continue
		used += part.cost
		weapon.attachments.append(part)
		weapon.suppressed = weapon.suppressed or part.suppresses
		if slot == &"optic":
			weapon.scoped = part.scoped
		if not pure:
			modifiers.append_array(part.modifiers)
	var subtype: ElementSubtypeData = Armoury.element(element)
	if not pure and subtype != null and data.slots.has("element") \
			and subtype.unlock_level <= level and used + subtype.cost <= budget:
		weapon.element = subtype
	_apply(weapon.stats, modifiers)
	return weapon


static func _apply(stats: StatBlock, modifiers: Array[StatModifier]) -> void:
	var add: Dictionary[StringName, float] = {}
	var multiply: Dictionary[StringName, float] = {}
	var override: Dictionary[StringName, float] = {}
	var touched: Dictionary[StringName, bool] = {}
	for modifier: StatModifier in modifiers:
		var stat: StringName = modifier.stat_id
		touched[stat] = true
		match modifier.op:
			StatModifier.Op.ADD:
				add[stat] = add.get(stat, 0.0) + modifier.value
			StatModifier.Op.MULTIPLY:
				multiply[stat] = multiply.get(stat, 0.0) + modifier.value
			StatModifier.Op.OVERRIDE:
				override[stat] = modifier.value
	for stat: StringName in touched:
		var value: float = (stats.get_value(stat) + add.get(stat, 0.0)) \
				* (1.0 + multiply.get(stat, 0.0))
		value = override.get(stat, value)
		if stat in [StatIds.WEAPON_MAG_SIZE, StatIds.WEAPON_RESERVE]:
			value = maxf(roundf(value), 1.0)
		stats.values[stat] = value
