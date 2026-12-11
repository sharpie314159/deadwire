extends GutTest
## Levels, skills, presets, cyberware Load, challenges, prestige and migration.

var profile: Dictionary


func before_each() -> void:
	profile = ProfileMigrations.new_profile()


func _run_of(round_reached: int, kills: int) -> RunSummary:
	var summary: RunSummary = RunSummary.new()
	summary.round_reached = round_reached
	summary.weapons = {"hornet": {"kills": kills, "headshots": 0, "slide_kills": 0}}
	return summary


func _date() -> Dictionary:
	return {"year": 2026, "month": 12, "day": 11}


func test_there_are_five_branches_of_twelve_with_legal_parents() -> void:
	var counts: Dictionary = {}
	for node: SkillNodeData in Armoury.skills():
		counts[node.branch] = counts.get(node.branch, 0) + 1
		if not node.requires.is_empty():
			assert_not_null(Armoury.skill(node.requires), String(node.id))
	for branch: StringName in SkillTree.BRANCHES:
		var count: int = counts.get(branch, 0)
		assert_eq(count, 12, String(branch))


func test_a_match_grants_xp_levels_and_chips() -> void:
	MetaProgress.apply(profile, _run_of(10, 200), _date())
	assert_gt(MetaProgress.level(profile), 1)
	assert_gt(MetaProgress.number(profile, "chips"), 0)


func test_skills_need_points_and_their_parent() -> void:
	assert_false(MetaProgress.unlock_skill(profile, &"run_pace"), "Parent first")
	assert_true(MetaProgress.unlock_skill(profile, &"run_legs"))
	assert_false(MetaProgress.unlock_skill(profile, &"run_pace"), "Level 1 has one point")


func test_rival_choices_cannot_be_equipped_together() -> void:
	profile["xp"] = MetaProgress.xp_to_reach(20)
	for id: StringName in [&"run_legs", &"run_slide", &"run_spring", &"run_choice_air",
			&"run_choice_ground"]:
		assert_true(MetaProgress.unlock_skill(profile, id), String(id))
		if id != &"run_choice_ground":
			assert_true(MetaProgress.toggle_equip(profile, 0, id), String(id))
	assert_false(MetaProgress.toggle_equip(profile, 0, &"run_choice_ground"))
	MetaProgress.toggle_equip(profile, 0, &"run_legs")
	assert_eq(MetaProgress.preset(profile, "skill_presets", 0).size(), 0, "Children go too")
	MetaProgress.respec(profile)
	var left: Array = profile["skills"]
	assert_eq(left.size(), 0)


func test_load_capacity_limits_a_loadout_and_slots_swap() -> void:
	assert_true(MetaProgress.toggle_implant(profile, 0, &"subdermal_plating", []))
	assert_true(MetaProgress.toggle_implant(profile, 0, &"servo_hands", []))
	assert_false(MetaProgress.toggle_implant(profile, 0, &"spring_legs", []), "Over Load")
	assert_false(MetaProgress.toggle_implant(profile, 0, &"rapid_pulse", []), "Still locked")
	profile["chips"] = 100
	assert_true(MetaProgress.upgrade(profile, &"rapid_pulse"))
	assert_eq(MetaProgress.tier(profile, &"rapid_pulse"), 1)


func test_all_implants_load_and_cover_every_slot() -> void:
	var slots: Dictionary = {}
	for implant: CyberwareData in Armoury.implants():
		slots[implant.slot] = true
	assert_eq(slots.size(), 9)
	assert_eq(Armoury.implants().size(), 32)


func test_daily_challenges_come_from_the_date() -> void:
	var key: String = MetaProgress.day_key(_date())
	var first: Array = MetaProgress.rotating_challenge(key, 1)
	var second: Array = MetaProgress.rotating_challenge(key, 1)
	assert_eq(first, second)


func test_prestige_keeps_skills() -> void:
	profile["xp"] = MetaProgress.xp_to_reach(MetaProgress.MAX_LEVEL)
	MetaProgress.unlock_skill(profile, &"run_legs")
	assert_true(MetaProgress.prestige(profile))
	assert_eq(MetaProgress.level(profile), 1)
	var kept: Array = profile["skills"]
	assert_eq(kept, ["run_legs"])
	assert_eq(MetaProgress.skill_points_left(profile), 1)


func test_a_version_one_profile_reaches_the_current_schema() -> void:
	var migrated: Dictionary = ProfileMigrations.migrate(
			{"schema_version": 1.0, "unlocked_cosmetics": []})
	var version: int = migrated["schema_version"]
	assert_eq(version, ProfileMigrations.SCHEMA_VERSION)
	assert_true(migrated.has("loadouts"))
