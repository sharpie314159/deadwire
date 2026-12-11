class_name WeaponProgress
extends RefCounted
## Weapon XP, levels and camo unlocks, worked out from profile counters.

const MAX_LEVEL: int = 20
const KILL_XP: int = 10
const HEADSHOT_XP: int = 5
## Level L needs this times (L - 1) squared XP.
const XP_STEP: int = 60


static func level_for(xp: int) -> int:
	return clampi(1 + int(sqrt(float(xp) / XP_STEP)), 1, MAX_LEVEL)


static func xp_for(counters: Dictionary) -> int:
	var kills: int = counters.get("kills", 0)
	var headshots: int = counters.get("headshots", 0)
	return kills * KILL_XP + headshots * HEADSHOT_XP


static func stats(profile: Dictionary, weapon_id: String) -> Dictionary:
	var all: Dictionary = profile.get("weapon_stats", {})
	return all.get(weapon_id, {})


static func level(profile: Dictionary, weapon_id: String) -> int:
	var xp: float = stats(profile, weapon_id).get("xp", 0)
	return level_for(int(xp))


static func camo_unlocked(profile: Dictionary, weapon_id: String, camo: CamoData) -> bool:
	match camo.requirement:
		&"secret":
			var earned: Array = profile.get("unlocked_cosmetics", [])
			return earned.has(String(camo.id))
		&"level":
			return level(profile, weapon_id) >= camo.amount
		&"all_camos":
			for other: CamoData in Armoury.camos():
				if other.requirement != &"all_camos" and other.requirement != &"secret" \
						and not camo_unlocked(profile, weapon_id, other):
					return false
			return true
	var count: float = stats(profile, weapon_id).get(String(camo.requirement), 0)
	return int(count) >= camo.amount


## Adds a finished match to the profile.
static func apply(profile: Dictionary, summary: RunSummary) -> void:
	var all: Dictionary = profile.get_or_add("weapon_stats", {})
	for weapon_id: String in summary.weapons:
		var counters: Dictionary = summary.weapons[weapon_id]
		var totals: Dictionary = all.get_or_add(weapon_id, {})
		for key: String in counters:
			totals[key] = totals.get(key, 0) + counters[key]
		totals["xp"] = totals.get("xp", 0) + xp_for(counters)
	var earned: Array = profile.get_or_add("unlocked_cosmetics", [])
	for cosmetic: StringName in summary.cosmetics:
		if not earned.has(String(cosmetic)):
			earned.append(String(cosmetic))
