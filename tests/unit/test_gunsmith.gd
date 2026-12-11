extends GutTest
## Builds, budgets, compatibility, unlocks, weapon XP, camos and migration.

func _weapon(id: String) -> WeaponData:
	return load("res://data/weapons/weapon_%s.tres" % id)


func _build(parts: Dictionary, element: String = "") -> WeaponBuild:
	return WeaponBuild.from_dict({"parts": parts, "element": element})


func test_every_stat_part_has_a_cost_and_every_slot_has_parts() -> void:
	var slots: Dictionary = {}
	for part: AttachmentData in Armoury.attachments():
		slots[part.slot] = true
		assert_gt(part.cost, 0, String(part.id))
		assert_gt(part.modifiers.size(), 0, String(part.id))
	for slot: StringName in WeaponBuild.SLOTS:
		assert_true(slots.has(slot), String(slot))


func test_parts_change_the_resolved_stats() -> void:
	var base: ResolvedWeapon = ResolvedWeapon.from_data(_weapon("hornet"))
	var built: ResolvedWeapon = _build({"magazine": "mag_extended"}).resolve(_weapon("hornet"), 20)
	assert_gt(built.stat(StatIds.WEAPON_MAG_SIZE), base.stat(StatIds.WEAPON_MAG_SIZE))
	assert_gt(built.stat(StatIds.WEAPON_RELOAD_TIME), base.stat(StatIds.WEAPON_RELOAD_TIME))
	assert_eq(base.stat(StatIds.WEAPON_MAG_SIZE), 32.0, "The base data is untouched")


func test_locked_parts_are_reported_and_left_off() -> void:
	var build: WeaponBuild = _build({"optic": "hexglass"})
	assert_eq(build.errors(_weapon("hornet"), 1).size(), 1)
	assert_eq(build.resolve(_weapon("hornet"), 1).attachments.size(), 0)
	assert_eq(build.resolve(_weapon("hornet"), 12).attachments.size(), 1)


func test_the_budget_holds() -> void:
	var build: WeaponBuild = _build({"optic": "hexglass", "barrel": "barrel_heavy",
			"magazine": "mag_drum", "caliber": "cal_heavy"})
	assert_gt(build.cost(), WeaponBuild.BUDGET)
	var weapon: ResolvedWeapon = build.resolve(_weapon("hornet"), 20)
	var used: int = 0
	for part: AttachmentData in weapon.attachments:
		used += part.cost
	assert_lte(used, WeaponBuild.BUDGET)


func test_shotgun_shells_and_chokes_only_fit_shotguns() -> void:
	assert_false(WeaponBuild.fits(_weapon("hornet"), Armoury.attachment(&"choke")))
	assert_false(WeaponBuild.fits(_weapon("breaker"), Armoury.attachment(&"cal_heavy")))
	var slug: ResolvedWeapon = _build({"caliber": "shell_slug"}).resolve(_weapon("breaker"), 20)
	assert_eq(slug.stat(StatIds.WEAPON_PELLETS), 1.0)


func test_element_ammo_loads_and_pure_drops_it() -> void:
	var build: WeaponBuild = _build({"barrel": "barrel_long"}, "incendiary")
	assert_eq(build.resolve(_weapon("hornet"), 20).element.id, &"incendiary")
	var pure: ResolvedWeapon = build.resolve(_weapon("hornet"), 20, true)
	assert_null(pure.element)
	assert_eq(pure.stat(StatIds.WEAPON_FALLOFF_END), 28.0)


func test_weapon_xp_levels_and_camos() -> void:
	var profile: Dictionary = ProfileMigrations.new_profile()
	var summary: RunSummary = RunSummary.new()
	var tracker: ChallengeTracker = ChallengeTracker.new()
	for i: int in 30:
		tracker.record(&"hornet", i % 2 == 0, false, false)
	summary.weapons = tracker.weapons
	WeaponProgress.apply(profile, summary)
	assert_gt(WeaponProgress.level(profile, "hornet"), 1)
	assert_true(WeaponProgress.camo_unlocked(profile, "hornet", Armoury.camo(&"wet_asphalt")))
	assert_false(WeaponProgress.camo_unlocked(profile, "hornet", Armoury.camo(&"live_signal")))
	assert_false(WeaponProgress.camo_unlocked(profile, "tally9", Armoury.camo(&"wet_asphalt")))


func test_there_are_at_least_ten_camos() -> void:
	assert_gte(Armoury.camos().size(), 10)


func test_a_version_one_profile_migrates() -> void:
	var old: Dictionary = {"schema_version": 1.0, "unlocked_cosmetics": ["x"]}
	var migrated: Dictionary = ProfileMigrations.migrate(old)
	var version: int = migrated["schema_version"]
	assert_eq(version, ProfileMigrations.SCHEMA_VERSION)
	assert_true(migrated.has("builds"))
	var cosmetics: Array = migrated["unlocked_cosmetics"]
	assert_eq(cosmetics, ["x"])
