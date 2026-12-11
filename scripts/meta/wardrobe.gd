class_name Wardrobe
extends RefCounted
## What can be worn, what is unlocked and what is on.

const FOLDER: String = "res://data/cosmetics"
const KINDS: Array[StringName] = [&"charm", &"finish", &"trim", &"livery", &"trail", &"card"]

static var _all: Array[CosmeticData] = []


static func all() -> Array[CosmeticData]:
	if _all.is_empty():
		for file: String in ResourceLoader.list_directory(FOLDER):
			if file.ends_with(".tres"):
				_all.append(load(FOLDER.path_join(file)) as CosmeticData)
		_all.append_array(_achievement_cards())
		_all.sort_custom(func(a: CosmeticData, b: CosmeticData) -> bool:
			return a.order < b.order)
	return _all


static func of_kind(kind: StringName) -> Array[CosmeticData]:
	return all().filter(func(item: CosmeticData) -> bool: return item.kind == kind)


static func find(id: StringName) -> CosmeticData:
	for item: CosmeticData in all():
		if item.id == id:
			return item
	return null


static func is_unlocked(profile: Dictionary, item: CosmeticData) -> bool:
	var earned: Array = profile.get("unlocked_cosmetics", [])
	if earned.has(String(item.id)):
		return true
	return not item.stat.is_empty() \
			and AchievementTracker.new(profile).value(item.stat) >= item.goal


## Null when nothing of this kind is on.
static func worn(profile: Dictionary, kind: StringName) -> CosmeticData:
	var wearing: Dictionary = profile.get("worn", {})
	var item: CosmeticData = find(StringName(str(wearing.get(String(kind), ""))))
	return item if item != null and item.kind == kind and is_unlocked(profile, item) else null


## An empty id takes it off. False if it is still locked.
static func wear(profile: Dictionary, kind: StringName, id: StringName) -> bool:
	var wearing: Dictionary = profile.get_or_add("worn", {})
	if id.is_empty():
		wearing.erase(String(kind))
		return true
	var item: CosmeticData = find(id)
	if item == null or item.kind != kind or not is_unlocked(profile, item):
		return false
	wearing[String(kind)] = String(id)
	return true


## Each achievement that promises a calling card gets one, coloured by its tier.
static func _achievement_cards() -> Array[CosmeticData]:
	var cards: Array[CosmeticData] = []
	var tiers: Array[Color] = [Color(0.72, 0.45, 0.25), Color(0.75, 0.8, 0.86),
			Color(1.0, 0.78, 0.25)]
	for feat: AchievementData in AchievementTracker.all():
		if not String(feat.reward).begins_with("card_"):
			continue
		var card: CosmeticData = CosmeticData.new()
		card.id = feat.reward
		card.kind = &"card"
		card.title = feat.title
		card.how = feat.description
		card.colour = tiers[clampi(feat.tier, 0, tiers.size() - 1)]
		card.order = 100 + feat.order
		cards.append(card)
	return cards
