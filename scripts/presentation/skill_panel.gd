class_name SkillPanel
extends ProgressPanel
## The Skill terminal: unlock nodes, equip them into three presets, respec, prestige.

var _branch: StringName = &"runner"
var _chosen: StringName


func build() -> void:
	for branch: StringName in SkillTree.BRANCHES:
		button(tabs, String(branch).capitalize(), func() -> void:
			_branch = branch
			refresh()
			focus_first())
	for i: int in MetaProgress.PRESETS:
		button(tabs, "Preset %d" % (i + 1), func() -> void:
			ProgressionService.profile["skill_presets_selected"] = i
			redraw())


func refresh() -> void:
	var profile: Dictionary = ProgressionService.profile
	var index: int = MetaProgress.selected(profile, "skill_presets")
	var equipped: Array = MetaProgress.preset(profile, "skill_presets", index)
	var level: int = MetaProgress.level(profile)
	header.text = "SKILLS   Level %d   XP %d   Points %d   Chips %d   Preset %d: %d / %d" % [
			level, MetaProgress.number(profile, "xp"), MetaProgress.skill_points_left(profile),
			MetaProgress.number(profile, "chips"), index + 1, SkillTree.cost_of(equipped),
			SkillTree.equip_budget(level)]
	clear(list)
	var unlocked: Array = profile["skills"]
	for node: SkillNodeData in Armoury.skills():
		if node.branch != _branch:
			continue
		var mark: String = "[ ]"
		if equipped.has(String(node.id)):
			mark = "[E]"
		elif unlocked.has(String(node.id)):
			mark = "[+]"
		var row: Button = button(list, "%s %s" % [mark, node.display_name], _press.bind(node.id))
		row.focus_entered.connect(_describe.bind(node.id))
	clear(actions)
	button(actions, "Respec (free)", func() -> void:
		MetaProgress.respec(ProgressionService.profile)
		refresh()
		focus_first())
	if MetaProgress.can_prestige(profile):
		button(actions, "Prestige", func() -> void:
			MetaProgress.prestige(ProgressionService.profile)
			refresh()
			focus_first())
	if not _chosen.is_empty():
		_describe(_chosen)


## First press unlocks; after that it equips and unequips.
func _press(id: StringName) -> void:
	var profile: Dictionary = ProgressionService.profile
	var unlocked: Array = profile["skills"]
	if unlocked.has(String(id)):
		MetaProgress.toggle_equip(
				profile, MetaProgress.selected(profile, "skill_presets"), id)
	else:
		MetaProgress.unlock_skill(profile, id)
	redraw()


func _describe(id: StringName) -> void:
	_chosen = id
	var node: SkillNodeData = Armoury.skill(id)
	var lines: PackedStringArray = [node.display_name, node.description, "",
			"Costs %d point%s" % [node.cost, "" if node.cost == 1 else "s"]]
	if node.chips > 0:
		lines.append("and %d Cipher Chips" % node.chips)
	if not node.requires.is_empty():
		lines.append("Needs: %s" % Armoury.skill(node.requires).display_name)
	if not node.choice_group.is_empty():
		lines.append("A choice: only one of the pair can be equipped")
	lines.append("")
	lines.append("[ ] locked    [+] unlocked    [E] equipped")
	detail.text = "\n".join(lines)
