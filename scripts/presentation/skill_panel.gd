class_name SkillPanel
extends ProgressPanel
## The Skill terminal: unlock nodes, equip them into three presets, respec, prestige.
## Branches down the left, the chosen branch as a node tree in the middle, the node's card
## on the right, and XP and equip budget meters along the bottom.

## Each branch's colour on the tree.
const COLOURS: Dictionary[StringName, Color] = {
	&"runner": NeonTheme.CYAN, &"marksman": NeonTheme.MAGENTA, &"survivor": NeonTheme.VIOLET,
	&"tinkerer": NeonTheme.AMBER, &"seeker": NeonTheme.GOOD,
}

## Each branch's glyph on its button.
const BRANCH_ICONS: Dictionary[StringName, NeonIcon.Kind] = {
	&"runner": NeonIcon.Kind.RUNNER, &"marksman": NeonIcon.Kind.MARKSMAN,
	&"survivor": NeonIcon.Kind.SURVIVOR, &"tinkerer": NeonIcon.Kind.TINKERER,
	&"seeker": NeonIcon.Kind.SEEKER,
}

var _branch: StringName = &"runner"
var _chosen: StringName
var _branches: VBoxContainer
var _tree: SkillTreeView
var _level: Label
var _xp_bar: SegmentBar
var _xp_text: Label
var _budget_bar: SegmentBar
var _budget_text: Label
var _card_name: Label
## Large icon at the top of the detail card.
var _card_art: TextureRect
var _card_kind: Label
var _card_text: Label
var _card_stats: VBoxContainer
var _card_actions: VBoxContainer
var _tree_title: Label


func build() -> void:
	for i: int in MetaProgress.PRESETS:
		button(tabs, "PRESET %d" % (i + 1), func() -> void:
			ProgressionService.profile["skill_presets_selected"] = i
			refresh())
	var row: HBoxContainer = UiKit.hbox(custom_body(), 24)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sidebar(row)
	_middle(row)
	_card(row)


func refresh() -> void:
	if _tree == null:
		return
	var profile: Dictionary = ProgressionService.profile
	var index: int = MetaProgress.selected(profile, "skill_presets")
	var equipped: Array = MetaProgress.preset(profile, "skill_presets", index)
	var unlocked: Array = profile["skills"]
	var level: int = MetaProgress.level(profile)
	header.text = "SKILLS"
	UiKit.light_tab(tabs, index)
	set_stats([["Points", MetaProgress.skill_points_left(profile)],
			["Chips", MetaProgress.number(profile, "chips")],
			["Prestige", MetaProgress.number(profile, "prestige")]])
	_level.text = "LEVEL %d" % level
	var xp: int = MetaProgress.number(profile, "xp")
	var floor_xp: int = MetaProgress.xp_to_reach(level)
	var next_xp: int = MetaProgress.xp_to_reach(level + 1)
	if level >= MetaProgress.MAX_LEVEL:
		_xp_bar.set_values(1.0, 1.0)
		_xp_text.text = "XP %d  ·  MAX LEVEL" % xp
	else:
		_xp_bar.set_values(xp - floor_xp, next_xp - floor_xp)
		_xp_text.text = "XP %d / %d" % [xp, next_xp]
	var spent: int = SkillTree.cost_of(equipped)
	var budget: int = SkillTree.equip_budget(level)
	_budget_bar.set_values(spent, budget)
	_budget_text.text = "PRESET %d  ·  EQUIPPED %d / %d" % [index + 1, spent, budget]
	UiKit.light_tab(_branches, SkillTree.BRANCHES.find(_branch))
	_tree_title.text = "// %s BRANCH" % String(_branch).to_upper()
	var nodes: Array[SkillNodeData] = []
	var states: Dictionary[StringName, SkillTreeView.State] = {}
	for node: SkillNodeData in Armoury.skills():
		if node.branch != _branch:
			continue
		nodes.append(node)
		var state: SkillTreeView.State = SkillTreeView.State.LOCKED
		if equipped.has(String(node.id)):
			state = SkillTreeView.State.EQUIPPED
		elif unlocked.has(String(node.id)):
			state = SkillTreeView.State.UNLOCKED
		elif node.requires.is_empty() or unlocked.has(String(node.requires)):
			state = SkillTreeView.State.OPEN
		states[node.id] = state
	_tree.show_branch(nodes, states, COLOURS.get(_branch, NeonTheme.CYAN))
	if _chosen.is_empty() or Armoury.skill(_chosen) == null \
			or Armoury.skill(_chosen).branch != _branch:
		_chosen = nodes[0].id if not nodes.is_empty() else &""
	_describe(_chosen)


func focus_first() -> void:
	if _tree == null:
		return
	var target: Button = _tree.button_for(_chosen)
	if target == null:
		target = _tree.first_button()
	if target != null:
		target.grab_focus()


# ---- layout -------------------------------------------------------------------------

func _sidebar(row: HBoxContainer) -> void:
	var box: VBoxContainer = UiKit.titled_panel("Branches", row)
	(box.get_parent() as Control).custom_minimum_size.x = 280.0
	_branches = UiKit.vbox(box, 10)
	for branch: StringName in SkillTree.BRANCHES:
		var tab: Button = Button.new()
		tab.text = String(branch).to_upper()
		tab.alignment = HORIZONTAL_ALIGNMENT_LEFT
		tab.custom_minimum_size.y = 64.0
		tab.add_theme_font_size_override(&"font_size", 22)
		var colour: Color = COLOURS.get(branch, NeonTheme.CYAN)
		tab.add_theme_stylebox_override(&"normal", NeonTheme.frame(NeonTheme.INSET,
				Color(colour, 0.45), 2))
		tab.add_theme_stylebox_override(&"hover", NeonTheme.frame(Color(colour, 0.12),
				colour, 2))
		tab.add_theme_stylebox_override(&"pressed", NeonTheme.frame(Color(colour, 0.22),
				colour, 3, NeonTheme.CUT, 0.45))
		tab.add_theme_color_override(&"font_color", Color(colour, 0.8))
		tab.add_theme_color_override(&"font_pressed_color", Color.WHITE)
		tab.add_theme_color_override(&"font_hover_pressed_color", Color.WHITE)
		tab.pressed.connect(func() -> void:
			_branch = branch
			_chosen = &""
			refresh()
			focus_first())
		_branches.add_child(tab)
		var glyph: NeonIcon = NeonIcon.make(BRANCH_ICONS.get(branch, NeonIcon.Kind.DOT), colour,
				34.0)
		glyph.size = glyph.custom_minimum_size
		glyph.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT,
				Control.PRESET_MODE_KEEP_SIZE, 16)
		tab.add_child(glyph)
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	var legend: VBoxContainer = UiKit.vbox(UiKit.panel(&"InsetPanel", box), 6)
	UiKit.label("KEY", &"SectionLabel", legend)
	for entry: Array in [["Locked", NeonTheme.LOCKED], ["Can unlock", NeonTheme.MUTED],
			["Unlocked", NeonTheme.CYAN], ["Equipped", Color.WHITE]]:
		var line: Label = UiKit.label("■  " + str(entry[0]), &"MutedLabel", legend)
		line.add_theme_color_override(&"font_color", entry[1] as Color)


func _middle(row: HBoxContainer) -> void:
	var column: VBoxContainer = UiKit.vbox(row, 16)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var screen: PanelContainer = UiKit.panel(&"NeonPanel", column)
	screen.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var inside: VBoxContainer = UiKit.vbox(screen, 8)
	_tree_title = UiKit.section("", inside).get_child(0) as Label
	_tree = SkillTreeView.new()
	_tree.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tree.node_pressed.connect(_press)
	_tree.node_focused.connect(_describe)
	inside.add_child(_tree)
	var meters: HBoxContainer = UiKit.hbox(UiKit.panel(&"InsetPanel", column), 28)
	var xp: VBoxContainer = UiKit.vbox(meters, 6)
	xp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var xp_line: HBoxContainer = UiKit.hbox(xp, 16)
	_level = UiKit.label("", &"ValueLabel", xp_line)
	_xp_text = UiKit.label("", &"MutedLabel", xp_line)
	_xp_bar = SegmentBar.new()
	_xp_bar.segments = 20
	_xp_bar.color = NeonTheme.CYAN
	_xp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	xp.add_child(_xp_bar)
	var budget: VBoxContainer = UiKit.vbox(meters, 6)
	budget.custom_minimum_size.x = 340.0
	_budget_text = UiKit.label("", &"MagentaLabel", budget)
	_budget_bar = SegmentBar.new()
	_budget_bar.segments = 10
	_budget_bar.color = NeonTheme.MAGENTA
	budget.add_child(_budget_bar)


func _card(row: HBoxContainer) -> void:
	var box: VBoxContainer = UiKit.titled_panel("Node", row)
	(box.get_parent() as Control).custom_minimum_size.x = 400.0
	_card_art = TextureRect.new()
	_card_art.custom_minimum_size = Vector2(0.0, 190.0)
	_card_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_card_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	box.add_child(_card_art)
	_card_name = UiKit.label("", &"HeroLabel", box)
	_card_name.add_theme_font_size_override(&"font_size", 32)
	_card_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_kind = UiKit.label("", &"MagentaLabel", box)
	_card_text = UiKit.label("", &"", box)
	_card_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiKit.section("Cost", box)
	_card_stats = UiKit.vbox(box, 8)
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	_card_actions = UiKit.vbox(box, 10)
	detail = _card_text


# ---- behaviour ----------------------------------------------------------------------

## First press unlocks; after that it equips and unequips.
func _press(id: StringName) -> void:
	var profile: Dictionary = ProgressionService.profile
	var unlocked: Array = profile["skills"]
	if unlocked.has(String(id)):
		MetaProgress.toggle_equip(
				profile, MetaProgress.selected(profile, "skill_presets"), id)
	else:
		MetaProgress.unlock_skill(profile, id)
	_chosen = id
	refresh()
	focus_first()


func _describe(id: StringName) -> void:
	_chosen = id
	clear(_card_stats)
	clear(_card_actions)
	var node: SkillNodeData = Armoury.skill(id)
	if node == null:
		return
	var profile: Dictionary = ProgressionService.profile
	var unlocked: Array = profile["skills"]
	var equipped: Array = MetaProgress.preset(profile, "skill_presets",
			MetaProgress.selected(profile, "skill_presets"))
	_card_name.text = node.display_name.to_upper()
	_card_art.texture = GameIcons.skill(id)
	_card_art.modulate = Color.WHITE if unlocked.has(String(id)) else Color(0.6, 0.62, 0.7)
	var status: String = "EQUIPPED" if equipped.has(String(id)) else (
			"UNLOCKED" if unlocked.has(String(id)) else "LOCKED")
	_card_kind.text = "// %s  ·  %s" % [String(node.branch).to_upper(), status]
	_card_text.text = node.description
	UiKit.pair("Skill points", str(node.cost), _card_stats)
	if node.chips > 0:
		UiKit.pair("Cipher Chips", str(node.chips), _card_stats)
	if not node.requires.is_empty():
		var needed: SkillNodeData = Armoury.skill(node.requires)
		UiKit.pair("Needs", needed.display_name, _card_stats,
				&"ValueLabel" if unlocked.has(String(node.requires)) else &"MagentaLabel")
	if not node.choice_group.is_empty():
		var note: Label = UiKit.label("A choice: only one of the pair can be equipped.",
				&"MutedLabel", _card_stats)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var act: Button = Button.new()
	act.theme_type_variation = &"AccentButton"
	act.text = "UNEQUIP" if equipped.has(String(id)) else (
			"EQUIP" if unlocked.has(String(id)) else "UNLOCK")
	act.pressed.connect(_press.bind(id))
	_card_actions.add_child(act)
	var respec: Button = Button.new()
	respec.text = "RESPEC (FREE)"
	respec.pressed.connect(func() -> void:
		MetaProgress.respec(ProgressionService.profile)
		refresh()
		focus_first())
	_card_actions.add_child(respec)
	if MetaProgress.can_prestige(profile):
		var prestige: Button = Button.new()
		prestige.text = "PRESTIGE"
		prestige.pressed.connect(func() -> void:
			MetaProgress.prestige(ProgressionService.profile)
			refresh()
			focus_first())
		_card_actions.add_child(prestige)
