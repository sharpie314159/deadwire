extends GutTest
## Every implant and skill node has a rendered icon (tools/icons/build_icons.tscn), and
## the icons keep mipmaps so they stay clean when drawn small.


func test_every_implant_has_an_icon() -> void:
	for implant: CyberwareData in Armoury.implants():
		assert_not_null(GameIcons.implant(implant.id), "icon for %s" % implant.id)


func test_every_skill_has_an_icon() -> void:
	for node: SkillNodeData in Armoury.skills():
		assert_not_null(GameIcons.skill(node.id), "icon for %s" % node.id)


func test_icons_have_mipmaps() -> void:
	var icon: Texture2D = GameIcons.skill(Armoury.skills()[0].id)
	assert_true(icon.get_image().has_mipmaps())


func test_unknown_id_has_no_icon() -> void:
	assert_null(GameIcons.implant(&"no_such_implant"))
