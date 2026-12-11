class_name SalvagePanel
extends ProgressPanel
## Pick one of three. Leaving without picking takes nothing.

const RARITY: PackedStringArray = ["Common", "Rare", "Epic"]

var system: SalvageSystem


func refresh() -> void:
	if system == null:
		return
	header.text = "SALVAGE"
	list_title.text = "CHOOSE ONE"
	clear(list)
	for card: SalvageCardData in system.current:
		var tag: String = "%s%s" % [RARITY[card.rarity], ", cursed" if card.curse else ""]
		button(list, "%s  [%s]\n%s" % [card.title, tag, card.description], _pick.bind(card))
	var again: Button = button(list, "Reroll (%d left)" % system.rerolls, _reroll)
	again.disabled = system.rerolls <= 0
	var held: PackedStringArray = []
	for id: StringName in system.stacks:
		held.append("%s x%d" % [String(id).capitalize(), system.stacks[id]])
	detail.text = "Carried: %s" % ("nothing yet" if held.is_empty() else ", ".join(held))


func _pick(card: SalvageCardData) -> void:
	system.take(card)
	close()


func _reroll() -> void:
	if system.reroll():
		redraw()
