class_name ProfileMigrations
extends RefCounted
## Brings old profiles up to the current shape. Every shape change adds a step and a test.

const SCHEMA_VERSION: int = 4


static func new_profile() -> Dictionary:
	return _to_4(_to_3(_to_2({"schema_version": SCHEMA_VERSION, "unlocked_cosmetics": []})))


## Version 4 adds achievements and what counts toward them.
static func _to_4(profile: Dictionary) -> Dictionary:
	for key: String in ["feats", "achievements"]:
		profile.get_or_add(key, {})
	profile["schema_version"] = 4
	return profile


## Version 3 adds levels, skills, cyberware and challenges.
static func _to_3(profile: Dictionary) -> Dictionary:
	for key: String in ["xp", "chips", "prestige", "banked_points", "skill_presets_selected",
			"loadouts_selected"]:
		profile.get_or_add(key, 0)
	profile.get_or_add("skills", [])
	for key: String in ["skill_presets", "implants", "loadouts", "counters"]:
		profile.get_or_add(key, {})
	profile["schema_version"] = 3
	return profile


## Version 2 adds weapon progress and Gunsmith builds.
static func _to_2(profile: Dictionary) -> Dictionary:
	profile.get_or_add("weapon_stats", {})
	profile.get_or_add("builds", {})
	profile.get_or_add("selected_builds", {})
	profile["schema_version"] = 2
	return profile


## Returns an empty Dictionary for data this build cannot safely read.
static func migrate(profile: Dictionary) -> Dictionary:
	var stored: Variant = profile.get("schema_version")
	# JSON numbers load as floats.
	if not (stored is float or stored is int):
		return {}
	var version: int = stored
	if version < 1 or version > SCHEMA_VERSION:
		return {}
	# Later steps run here in order.
	if version < 2:
		profile = _to_2(profile)
	if version < 3:
		profile = _to_3(profile)
	if version < 4:
		profile = _to_4(profile)
	return profile
