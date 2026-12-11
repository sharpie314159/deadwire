class_name CyberwarePanel
extends ProgressPanel
## The Aerie's clinic: fill body slots within Load, three loadouts, upgrades for Chips.

## The vendor sells only hack programs.
var hacks_only: bool = false

var _chosen: StringName


func build() -> void:
	for i: int in MetaProgress.PRESETS:
		button(tabs, "Loadout %d" % (i + 1), func() -> void:
			ProgressionService.profile["loadouts_selected"] = i
			redraw())


func refresh() -> void:
	var profile: Dictionary = ProgressionService.profile
	var index: int = MetaProgress.selected(profile, "loadouts")
	var loadout: Array = MetaProgress.preset(profile, "loadouts", index)
	header.text = "CYBERWARE   Chips %d   Loadout %d   Load %d / %d   Static %d" % [
			MetaProgress.number(profile, "chips"), index + 1,
			MetaProgress.load_used(profile, loadout),
			MetaProgress.load_capacity(profile, _skills()), _static(loadout)]
	clear(list)
	for implant: CyberwareData in Armoury.implants():
		if hacks_only and not String(implant.id).begins_with("hack_"):
			continue
		var tier: int = MetaProgress.tier(profile, implant.id)
		var mark: String = "[E]" if loadout.has(String(implant.id)) \
				else ("[ ]" if tier > 0 else "[locked]")
		var row: Button = button(list, "%s %s — %s%s" % [mark, String(implant.slot).capitalize(),
				implant.display_name, " Mk %d" % tier if tier > 1 else ""],
				_press.bind(implant.id))
		row.focus_entered.connect(_describe.bind(implant.id))
	if not _chosen.is_empty():
		_describe(_chosen)


func _skills() -> Array:
	var profile: Dictionary = ProgressionService.profile
	return MetaProgress.preset(
			profile, "skill_presets", MetaProgress.selected(profile, "skill_presets"))


func _static(loadout: Array) -> int:
	var total: int = 0
	for id: String in loadout:
		total += Armoury.implant(StringName(id)).static_load
	return maxi(total, 0)


func _press(id: StringName) -> void:
	var profile: Dictionary = ProgressionService.profile
	MetaProgress.toggle_implant(
			profile, MetaProgress.selected(profile, "loadouts"), id, _skills())
	redraw()


func _describe(id: StringName) -> void:
	_chosen = id
	var profile: Dictionary = ProgressionService.profile
	var implant: CyberwareData = Armoury.implant(id)
	var tier: int = MetaProgress.tier(profile, id)
	var lines: PackedStringArray = [implant.display_name, implant.description, "",
			"Slot: %s" % String(implant.slot).capitalize(),
			"Load %d    Static %d" % [implant.load_at(maxi(tier, 1)), implant.static_load]]
	if not implant.ability.is_empty():
		lines.append("Active: %d Charge" % implant.charge_cost)
	detail.text = "\n".join(lines)
	clear(actions)
	var price: int = MetaProgress.upgrade_price(profile, id)
	if price >= 0:
		button(actions, "%s — %d Chips" % ["Unlock" if tier == 0 else "Upgrade", price],
				func() -> void:
			MetaProgress.upgrade(ProgressionService.profile, id)
			redraw())
