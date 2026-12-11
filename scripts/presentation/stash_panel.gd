class_name StashPanel
extends ProgressPanel
## The locker: pick what to wear. Everything here is earned and nothing is for sale.

const TITLES: Dictionary[StringName, String] = {
	&"charm": "Weapon charms", &"finish": "Chrome finishes", &"trim": "Trim colours",
	&"livery": "AV liveries", &"trail": "Movement trails", &"card": "Calling cards",
}

var page: StringName = &"charm"

var _preview: CallingCard


func build() -> void:
	for kind: StringName in Wardrobe.KINDS:
		button(tabs, TITLES[kind], func() -> void:
			page = kind
			refresh()
			focus_first())
	_preview = CallingCard.new()
	actions.add_child(_preview)


func refresh() -> void:
	var profile: Dictionary = ProgressionService.profile
	var items: Array[CosmeticData] = Wardrobe.of_kind(page)
	var open: int = 0
	for item: CosmeticData in items:
		open += 1 if Wardrobe.is_unlocked(profile, item) else 0
	header.text = "STASH"
	list_title.text = "%s  %d / %d" % [str(TITLES[page]).to_upper(), open, items.size()]
	set_stats([["Level", MetaProgress.level(profile)],
			["Prestige", MetaProgress.number(profile, "prestige")]])
	clear(list)
	var worn: CosmeticData = Wardrobe.worn(profile, page)
	button(list, "None" + ("   (worn)" if worn == null else ""), _wear.bind(&""))
	for item: CosmeticData in items:
		var text: String = item.title
		if not Wardrobe.is_unlocked(profile, item):
			text = "Locked: %s (%s)" % [item.title, item.how]
		elif item == worn:
			text += "   (worn)"
		var made: Button = button(list, text, _wear.bind(item.id))
		made.add_theme_color_override("font_color", item.colour.lerp(Color.WHITE, 0.4))
	_preview.show_card(Wardrobe.worn(profile, &"card") if page == &"card" else null)
	var best: float = profile.get("parkour_best", 0.0)
	var cats: Array = profile.get("figurines", [])
	detail.text = "Rooftop loop best: %s\nNeon cats: %d / %d\n\nWeapon skins and camos are at the Gunsmith." % [
			"none" if best <= 0.0 else "%.1f s" % best, cats.size(), HiddenFigurine.TOTAL]


func _wear(id: StringName) -> void:
	if Wardrobe.wear(ProgressionService.profile, page, id):
		ProgressionService.save_profile()
		redraw()
