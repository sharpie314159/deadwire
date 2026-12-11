extends GutTest
## Everything wearable has a way to be earned and a model where it needs one.


func _profile() -> Dictionary:
	return {"feats": {}, "achievements": {}, "unlocked_cosmetics": [], "xp": 0}


func test_the_counts_the_design_asks_for() -> void:
	assert_gte(Armoury.camos().size(), 25)
	assert_eq(Wardrobe.of_kind(&"finish").size(), 8)
	assert_eq(Wardrobe.of_kind(&"trim").size(), 16)
	for kind: StringName in Wardrobe.KINDS:
		assert_gt(Wardrobe.of_kind(kind).size(), 0, String(kind))


func test_every_item_says_how_it_is_earned() -> void:
	for item: CosmeticData in Wardrobe.all():
		assert_ne(item.how, "", String(item.id))
		assert_false(Wardrobe.is_unlocked(_profile(), item), "%s starts locked" % item.id)


func test_wearing_needs_the_unlock() -> void:
	var profile: Dictionary = _profile()
	assert_false(Wardrobe.wear(profile, &"charm", &"charm_data_chip"))
	profile["feats"] = {"matches": 10}
	assert_true(Wardrobe.wear(profile, &"charm", &"charm_data_chip"))
	assert_eq(Wardrobe.worn(profile, &"charm").id, &"charm_data_chip")
	Wardrobe.wear(profile, &"charm", &"")
	assert_null(Wardrobe.worn(profile, &"charm"))


func test_every_charm_and_skin_has_its_model() -> void:
	for item: CosmeticData in Wardrobe.of_kind(&"charm"):
		assert_true(ResourceLoader.exists(WeaponAssembler.CHARM_PATH % item.id), String(item.id))
	for weapon: WeaponData in Armoury.weapons():
		var stem: String = weapon.view_model.resource_path.get_file().get_basename() \
				.trim_prefix("weapon_").trim_suffix("_base")
		for style: String in ["street", "corp", "salvage"]:
			assert_true(ResourceLoader.exists(WeaponAssembler.SKIN_PATH % [stem, style]),
					"%s %s" % [stem, style])
