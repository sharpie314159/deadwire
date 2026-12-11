class_name CyberwarePanel
extends ProgressPanel
## The Aerie's clinic: fill body slots within Load, three loadouts, upgrades for Chips.
## Laid out like a body scan: meters on the left, slot groups around a wireframe body,
## the implants that fit the chosen slot underneath, and the implant's card on the right.

## Slot groups left and right of the body, top to bottom.
const LEFT_SLOTS: Array[StringName] = [&"neural", &"cortex", &"arms", &"hands"]
const RIGHT_SLOTS: Array[StringName] = [&"optics", &"core", &"skin", &"frame", &"legs"]
## Static load that fills the risk meter. Only for drawing; the rules have no cap.
const STATIC_SCALE: int = 12
const TIERS: PackedStringArray = ["", "Mk I", "Mk II", "Mk III"]

## The vendor sells only hack programs.
var hacks_only: bool = false

var _chosen: StringName
var _slot: StringName = &"neural"
var _load_value: Label
var _load_bar: SegmentBar
var _static_value: Label
var _static_bar: SegmentBar
var _summary: VBoxContainer
var _figure: BodyFigure
var _wires: Control
var _groups: Dictionary[StringName, Control] = {}
var _sockets: Dictionary[StringName, HBoxContainer] = {}
var _picker_title: Label
var _picker: HFlowContainer
var _card_name: Label
## Large icon at the top of the detail card.
var _card_art: TextureRect
var _card_kind: Label
var _card_text: Label
var _card_stats: VBoxContainer
var _card_actions: VBoxContainer
var _message: Label


func build() -> void:
	if hacks_only:
		_slot = &"cortex"
	for i: int in MetaProgress.PRESETS:
		button(tabs, "LOADOUT %d" % (i + 1), func() -> void:
			ProgressionService.profile["loadouts_selected"] = i
			refresh())
	var row: HBoxContainer = UiKit.hbox(custom_body(), 24)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_meters(row)
	_body_scan(row)
	_card(row)


func refresh() -> void:
	if _figure == null:
		return
	var profile: Dictionary = ProgressionService.profile
	var index: int = MetaProgress.selected(profile, "loadouts")
	var loadout: Array = MetaProgress.preset(profile, "loadouts", index)
	header.text = Names.lookup(&"hack_vendor").to_upper() if hacks_only else "CYBERWARE"
	UiKit.light_tab(tabs, index)
	set_stats([["Chips", MetaProgress.number(profile, "chips")]])
	var used: int = MetaProgress.load_used(profile, loadout)
	var capacity: int = MetaProgress.load_capacity(profile, _skills())
	_load_value.text = "%d / %d" % [used, capacity]
	_load_bar.set_values(used, capacity)
	_load_bar.over = used > capacity
	var risk: int = _static(loadout)
	_static_value.text = str(risk)
	_static_bar.set_values(risk, STATIC_SCALE)
	clear(_summary)
	UiKit.pair("Implants fitted", str(loadout.size()), _summary)
	UiKit.pair("Load free", str(maxi(capacity - used, 0)), _summary)
	UiKit.pair("Skill preset", str(MetaProgress.selected(profile, "skill_presets") + 1),
			_summary)
	_figure.filled.clear()
	for slot: StringName in _sockets:
		_fill_sockets(slot, loadout)
	_figure.chosen = _slot
	_figure.queue_redraw()
	_wires.queue_redraw()
	_fill_picker(loadout)
	if _chosen.is_empty() or Armoury.implant(_chosen) == null:
		_chosen = _first_in(_slot)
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


func _offered(implant: CyberwareData) -> bool:
	return not hacks_only or String(implant.id).begins_with("hack_")


func _first_in(slot: StringName) -> StringName:
	for implant: CyberwareData in Armoury.implants():
		if implant.slot == slot and _offered(implant):
			return implant.id
	return &""


# ---- layout -----------------------------------------------------------------------

func _meters(row: HBoxContainer) -> void:
	var box: VBoxContainer = UiKit.titled_panel("Augment sys", row)
	(box.get_parent() as Control).custom_minimum_size.x = 330.0
	var capacity: VBoxContainer = UiKit.vbox(UiKit.panel(&"InsetPanel", box), 6)
	UiKit.label("CAPACITY", &"ValueLabel", capacity)
	_load_value = UiKit.label("", &"BigValue", capacity)
	_load_bar = SegmentBar.new()
	capacity.add_child(_load_bar)
	var risk: VBoxContainer = UiKit.vbox(UiKit.panel(&"MagentaPanel", box), 6)
	UiKit.label("STATIC LOAD", &"MagentaLabel", risk)
	_static_value = UiKit.label("", &"BigValue", risk)
	_static_value.add_theme_color_override(&"font_color", NeonTheme.MAGENTA)
	_static_bar = SegmentBar.new()
	_static_bar.color = NeonTheme.MAGENTA
	risk.add_child(_static_bar)
	var note: Label = UiKit.label("Static builds while you fight. Heavier chrome, louder Signal.",
			&"MutedLabel", risk)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(HSeparator.new())
	_summary = UiKit.vbox(box, 8)


func _body_scan(row: HBoxContainer) -> void:
	var middle: VBoxContainer = UiKit.vbox(row, 14)
	middle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var scan: Control = Control.new()
	scan.size_flags_vertical = Control.SIZE_EXPAND_FILL
	middle.add_child(scan)
	var columns: HBoxContainer = UiKit.hbox(scan, 18)
	columns.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var left: VBoxContainer = _slot_column(columns, LEFT_SLOTS)
	_figure = BodyFigure.new()
	_figure.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(_figure)
	var right: VBoxContainer = _slot_column(columns, RIGHT_SLOTS)
	left.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	right.size_flags_horizontal = Control.SIZE_SHRINK_END
	_wires = Control.new()
	_wires.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wires.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_wires.draw.connect(_draw_wires)
	scan.add_child(_wires)
	scan.resized.connect(_wires.queue_redraw)
	var shelf: VBoxContainer = UiKit.vbox(UiKit.panel(&"NeonPanel", middle), 10)
	_picker_title = UiKit.section("", shelf).get_child(0) as Label
	_picker = HFlowContainer.new()
	_picker.add_theme_constant_override(&"h_separation", 10)
	_picker.add_theme_constant_override(&"v_separation", 10)
	shelf.add_child(_picker)


func _slot_column(columns: HBoxContainer, slots: Array[StringName]) -> VBoxContainer:
	var column: VBoxContainer = UiKit.vbox(columns, 12)
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.custom_minimum_size.x = 300.0
	for slot: StringName in slots:
		if hacks_only and slot != &"cortex":
			continue
		var group: PanelContainer = UiKit.panel(&"InsetPanel", column)
		var rows: VBoxContainer = UiKit.vbox(group, 6)
		UiKit.section(String(slot), rows, "0/0")
		_sockets[slot] = UiKit.hbox(rows, 8)
		_groups[slot] = group
	return column


func _card(row: HBoxContainer) -> void:
	var box: VBoxContainer = UiKit.titled_panel("Implant detail", row)
	(box.get_parent() as Control).custom_minimum_size.x = 430.0
	_card_art = TextureRect.new()
	_card_art.custom_minimum_size = Vector2(0.0, 190.0)
	_card_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_card_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	box.add_child(_card_art)
	_card_name = UiKit.label("", &"HeroLabel", box)
	_card_name.add_theme_font_size_override(&"font_size", 34)
	_card_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_kind = UiKit.label("", &"MagentaLabel", box)
	_card_text = UiKit.label("", &"", box)
	_card_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiKit.section("Cost", box)
	_card_stats = UiKit.vbox(box, 8)
	var spacer: Control = Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)
	_message = UiKit.label("", &"MagentaLabel", box)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_actions = UiKit.vbox(box, 10)
	# The detail pane of the shared frame is unused here; keep `detail` pointing at
	# something visible for code that writes to it.
	detail = _message


## Lines from each slot group to its joint on the body.
func _draw_wires() -> void:
	for slot: StringName in _groups:
		var group: Control = _groups[slot]
		var box: Rect2 = Rect2(group.global_position - _wires.global_position, group.size)
		var joint: Vector2 = _figure.global_position - _wires.global_position \
				+ _figure.anchor(slot)
		var from: Vector2 = Vector2(box.end.x if joint.x > box.get_center().x else box.position.x,
				box.get_center().y)
		var bend: Vector2 = Vector2(lerpf(from.x, joint.x, 0.4), from.y)
		var color: Color = NeonTheme.MAGENTA if slot == _slot else Color(NeonTheme.CYAN, 0.6)
		_wires.draw_polyline(PackedVector2Array([from, bend, joint]), color, 2.0, true)


# ---- contents -----------------------------------------------------------------------

func _fill_sockets(slot: StringName, loadout: Array) -> void:
	var row: HBoxContainer = _sockets[slot]
	clear(row)
	var fitted: Array[CyberwareData] = []
	for id: String in loadout:
		var implant: CyberwareData = Armoury.implant(StringName(id))
		if implant != null and implant.slot == slot:
			fitted.append(implant)
	_figure.filled[slot] = not fitted.is_empty()
	var count: int = MetaProgress.slot_count(slot)
	var heading: HBoxContainer = row.get_parent().get_child(0) as HBoxContainer
	(heading.get_child(heading.get_child_count() - 1) as Label).text = "%d/%d" % [
			fitted.size(), count]
	for i: int in count:
		var socket: Button = Button.new()
		socket.custom_minimum_size = Vector2(76.0, 76.0)
		socket.clip_text = true
		socket.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		socket.add_theme_font_size_override(&"font_size", 13)
		if i < fitted.size():
			socket.theme_type_variation = &"ChosenTile"
			var art: Texture2D = GameIcons.implant(fitted[i].id)
			if art == null:
				socket.text = fitted[i].display_name
			else:
				socket.tooltip_text = fitted[i].display_name
				GameIcons.overlay(art, socket, 5.0)
			socket.pressed.connect(_choose_slot.bind(slot, fitted[i].id))
			socket.focus_entered.connect(_describe.bind(fitted[i].id))
		else:
			socket.theme_type_variation = &"TileButton"
			socket.add_child(_centred(NeonIcon.make(NeonIcon.Kind.PLUS, NeonTheme.CYAN_DIM)))
			socket.pressed.connect(_choose_slot.bind(slot, &""))
		socket.set_meta(&"slot", slot)
		row.add_child(socket)


func _fill_picker(loadout: Array) -> void:
	var profile: Dictionary = ProgressionService.profile
	_picker_title.text = "// FITS %s" % String(_slot).to_upper()
	clear(_picker)
	for implant: CyberwareData in Armoury.implants():
		if implant.slot != _slot or not _offered(implant):
			continue
		var tier: int = MetaProgress.tier(profile, implant.id)
		var fitted: bool = loadout.has(String(implant.id))
		var tile: Button = Button.new()
		tile.custom_minimum_size = Vector2(230.0, 84.0)
		tile.theme_type_variation = &"ChosenTile" if fitted else &"TileButton"
		tile.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tile.text = "%s\n%s" % [implant.display_name,
				TIERS[tier] if tier > 0 else "LOCKED"]
		tile.alignment = HORIZONTAL_ALIGNMENT_LEFT
		tile.icon = GameIcons.implant(implant.id)
		tile.expand_icon = true
		tile.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		tile.add_theme_constant_override(&"icon_max_width", 64)
		if tier == 0:
			tile.add_theme_color_override(&"font_color", NeonTheme.MUTED)
			for key: StringName in [&"icon_normal_color", &"icon_focus_color",
					&"icon_hover_color"]:
				tile.add_theme_color_override(key, Color(0.5, 0.52, 0.6, 0.8))
			var lock: NeonIcon = NeonIcon.make(NeonIcon.Kind.LOCK, NeonTheme.MUTED, 18.0)
			lock.position = Vector2(206.0, 6.0)
			tile.add_child(lock)
		tile.set_meta(&"implant", implant.id)
		tile.pressed.connect(_press.bind(implant.id))
		tile.focus_entered.connect(_describe.bind(implant.id))
		_picker.add_child(tile)


func _centred(icon: Control) -> CenterContainer:
	var holder: CenterContainer = CenterContainer.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(icon)
	return holder


func _choose_slot(slot: StringName, id: StringName) -> void:
	_slot = slot
	_chosen = id if not id.is_empty() else _first_in(slot)
	_message.text = ""
	refresh()
	_focus_picker(_chosen)


func _focus_picker(id: StringName) -> void:
	for tile: Node in _picker.get_children():
		if tile.get_meta(&"implant", &"") == id:
			(tile as Button).grab_focus()
			return
	if _picker.get_child_count() > 0:
		(_picker.get_child(0) as Button).grab_focus()


## Owned: fit or remove. Locked: just show what it costs.
func _press(id: StringName) -> void:
	var profile: Dictionary = ProgressionService.profile
	_chosen = id
	_message.text = ""
	if MetaProgress.tier(profile, id) < 1:
		_message.text = "Locked. Unlock it with Cipher Chips first."
	elif not MetaProgress.toggle_implant(
			profile, MetaProgress.selected(profile, "loadouts"), id, _skills()):
		_message.text = "Not enough Load free for that."
	refresh()
	_focus_picker(id)


func _upgrade(id: StringName) -> void:
	if not MetaProgress.upgrade(ProgressionService.profile, id):
		_message.text = "Not enough Cipher Chips."
	else:
		_message.text = ""
	refresh()
	_focus_picker(id)


func _describe(id: StringName) -> void:
	_chosen = id
	var implant: CyberwareData = Armoury.implant(id)
	clear(_card_stats)
	clear(_card_actions)
	if implant == null:
		_card_name.text = "EMPTY SOCKET"
		_card_art.texture = null
		_card_kind.text = "// %s" % String(_slot).to_upper()
		_card_text.text = "Pick an implant from the shelf below the body."
		return
	var profile: Dictionary = ProgressionService.profile
	var tier: int = MetaProgress.tier(profile, id)
	_card_art.texture = GameIcons.implant(id)
	_card_art.modulate = Color.WHITE if tier > 0 else Color(0.55, 0.58, 0.66)
	_card_name.text = implant.display_name.to_upper() + \
			(" " + TIERS[tier].to_upper() if tier > 1 else "")
	_card_kind.text = "// %s  ·  %s" % [String(implant.slot).to_upper(),
			"ACTIVE" if not implant.ability.is_empty() else "PASSIVE"]
	_card_text.text = implant.description
	UiKit.pair("Capacity (Load)", str(implant.load_at(maxi(tier, 1))), _card_stats)
	UiKit.pair("Static load", "+%d" % implant.static_load, _card_stats, &"MagentaLabel")
	if not implant.ability.is_empty():
		UiKit.pair("Charge per use", str(roundi(implant.charge_cost)), _card_stats)
	UiKit.pair("Tier", TIERS[tier] if tier > 0 else "Locked", _card_stats)
	var loadout: Array = MetaProgress.preset(
			profile, "loadouts", MetaProgress.selected(profile, "loadouts"))
	if tier > 0:
		var fit: Button = Button.new()
		fit.theme_type_variation = &"AccentButton"
		fit.text = "UNEQUIP" if loadout.has(String(id)) else "EQUIP"
		fit.pressed.connect(_press.bind(id))
		_card_actions.add_child(fit)
	var price: int = MetaProgress.upgrade_price(profile, id)
	if price >= 0:
		var upgrade: Button = Button.new()
		upgrade.text = "%s  —  %d CHIPS" % ["UNLOCK" if tier == 0 else "UPGRADE", price]
		upgrade.disabled = price > MetaProgress.number(profile, "chips")
		upgrade.pressed.connect(_upgrade.bind(id))
		_card_actions.add_child(upgrade)
