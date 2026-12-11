class_name GunsmithPanel
extends ProgressPanel
## The Gunsmith: pick a weapon, its parts, element, camo and reticle, and save builds.
## Weapons down the left; the turning weapon in the middle with a row of part categories
## and a shelf of parts for the chosen one; stats and fitted parts on the right; five
## build slots as tabs. Every control takes gamepad focus.

const BUILD_SLOTS: int = 5
const RETICLES: PackedStringArray = ["Red", "Green", "Cyan", "Magenta"]
const FIRE_MODES: PackedStringArray = ["Semi-auto", "Automatic", "Burst"]
## Label, stat, and whether more is better.
const BARS: Array = [
	["Damage", StatIds.WEAPON_DAMAGE, true], ["Fire rate", StatIds.WEAPON_FIRE_RATE, true],
	["Magazine", StatIds.WEAPON_MAG_SIZE, true], ["Reload", StatIds.WEAPON_RELOAD_TIME, false],
	["Recoil", StatIds.WEAPON_RECOIL_UP, false], ["Spread", StatIds.WEAPON_SPREAD, false],
	["Range", StatIds.WEAPON_FALLOFF_END, true], ["Aim time", StatIds.WEAPON_AIM_TIME, false],
]
## Part categories after the attachment slots.
const EXTRAS: Array[StringName] = [&"element", &"camo", &"skin", &"reticle"]
## id, name and the weapon level that opens it.
const SKINS: Array[Array] = [["", "Factory", 1], ["street", "Street wrap", 4],
		["corp", "Corp shroud", 9], ["salvage", "Salvage plate", 16]]

var _weapons: Array[WeaponData] = []
var _build: WeaponBuild = WeaponBuild.new()
var _data: WeaponData
var _slot: int = 0
var _category: StringName = &"optic"
var _weapon_list: VBoxContainer
var _name: Label
var _kind: Label
var _categories: HBoxContainer
var _shelf: HBoxContainer
var _shelf_scroll: ScrollContainer
var _bars: Array[StatBar] = []
## Middle value of each stat across every weapon: a typical weapon fills half the bar,
## so bars compare between weapons without one outlier squashing the rest.
var _scale: Dictionary[StringName, float] = {}
var _budget_bar: SegmentBar
var _budget: Label
var _fitted: VBoxContainer
var _message: Label
var _stage: Node3D
var _model: Node3D


func build() -> void:
	_weapons = Armoury.weapons()
	_weapons.sort_custom(func(a: WeaponData, b: WeaponData) -> bool:
		return a.display_name < b.display_name)
	for entry: Array in BARS:
		var stat: StringName = entry[1]
		var values: Array[float] = []
		for data: WeaponData in _weapons:
			values.append(ResolvedWeapon.from_data(data).stat(stat))
		values.sort()
		_scale[stat] = maxf(values[int(values.size() * 0.5)], 0.001)
	_data = _weapons[0]
	for i: int in BUILD_SLOTS:
		button(tabs, "BUILD %d" % (i + 1), _load_slot.bind(i))
	back_button.text = "SAVE AND BACK"
	var row: HBoxContainer = UiKit.hbox(custom_body(), 24)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_weapon_column(row)
	_bench(row)
	_stats_column(row)
	_pick_weapon(0)


func refresh() -> void:
	if _name == null:
		return
	header.text = "GUNSMITH"
	UiKit.light_tab(tabs, _slot)
	set_stats([["Weapon level", _level()]])


func focus_first() -> void:
	if _weapon_list == null:
		return
	var index: int = _weapons.find(_data)
	if index >= 0 and index < _weapon_list.get_child_count():
		(_weapon_list.get_child(index) as Button).grab_focus()


func close() -> void:
	ProgressionService.save_build(String(_data.id), _slot, _build.to_dict())
	super()


func _process(delta: float) -> void:
	if is_visible_in_tree() and _stage != null:
		_stage.rotation.y += delta * 0.6


# ---- layout -------------------------------------------------------------------------

func _weapon_column(row: HBoxContainer) -> void:
	var box: VBoxContainer = UiKit.titled_panel("Weapon", row)
	(box.get_parent() as Control).custom_minimum_size.x = 380.0
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	box.add_child(scroll)
	_weapon_list = UiKit.vbox(scroll, 8)
	_weapon_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for i: int in _weapons.size():
		var data: WeaponData = _weapons[i]
		var entry: Button = Button.new()
		entry.theme_type_variation = &"TileButton"
		entry.alignment = HORIZONTAL_ALIGNMENT_LEFT
		entry.custom_minimum_size.y = 70.0
		entry.add_theme_font_size_override(&"font_size", 19)
		entry.text = "%s\n%s" % [data.display_name.to_upper(),
				FIRE_MODES[data.fire_mode] if data.fire_mode < FIRE_MODES.size() else ""]
		entry.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		entry.pressed.connect(_pick_weapon.bind(i))
		_weapon_list.add_child(entry)
		entry.icon = _thumbnail(data, entry)
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			for view: Node in find_children("Thumb", "SubViewport", true, false):
				(view as SubViewport).render_target_update_mode = SubViewport.UPDATE_ONCE)


## A side-on render of a weapon in its factory form, for its list entry. Rendered once
## each time the screen opens, not every frame.
func _thumbnail(data: WeaponData, holder: Node) -> Texture2D:
	var view: SubViewport = SubViewport.new()
	view.name = "Thumb"
	view.size = Vector2i(150, 60)
	view.own_world_3d = true
	view.transparent_bg = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	holder.add_child(view)
	var model: Node3D = WeaponAssembler.build(ResolvedWeapon.from_data(data))
	if model == null:
		return view.get_texture()
	view.add_child(model)
	var bounds: AABB = AABB()
	var first: bool = true
	for found: Node in model.find_children("*", "MeshInstance3D", true, false):
		var mesh: MeshInstance3D = found as MeshInstance3D
		var box: AABB = mesh.global_transform * mesh.get_aabb()
		bounds = box if first else bounds.merge(box)
		first = false
	var camera: Camera3D = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	var aspect: float = float(view.size.x) / float(view.size.y)
	camera.size = maxf(bounds.size.y, bounds.size.z / aspect) * 1.1 + 0.01
	view.add_child(camera)
	var centre: Vector3 = bounds.get_center()
	camera.look_at_from_position(centre + Vector3(3.0, 0.0, 0.0), centre, Vector3.UP)
	var key: DirectionalLight3D = DirectionalLight3D.new()
	view.add_child(key)
	key.look_at_from_position(Vector3(1.0, 1.0, 0.4), Vector3.ZERO, Vector3.UP)
	var rim: DirectionalLight3D = DirectionalLight3D.new()
	rim.light_color = NeonTheme.MAGENTA
	rim.light_energy = 0.8
	view.add_child(rim)
	rim.look_at_from_position(Vector3(-0.5, -0.3, 1.0), Vector3.ZERO, Vector3.UP)
	return view.get_texture()


func _bench(row: HBoxContainer) -> void:
	var column: VBoxContainer = UiKit.vbox(row, 12)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name = UiKit.label("", &"HeroLabel", column)
	_name.add_theme_font_size_override(&"font_size", 52)
	_kind = UiKit.label("", &"MutedLabel", column)
	_kind.add_theme_font_size_override(&"font_size", 22)
	var stage: PanelContainer = UiKit.panel(&"InsetPanel", column)
	stage.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stage.draw.connect(_draw_pedestal.bind(stage))
	stage.add_child(_preview())
	_categories = UiKit.hbox(column, 6)
	for category: StringName in WeaponBuild.SLOTS + EXTRAS:
		var tab: Button = Button.new()
		tab.theme_type_variation = &"TileButton"
		tab.text = String(category).to_upper()
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.custom_minimum_size = Vector2(0.0, 52.0)
		tab.add_theme_font_size_override(&"font_size", 13)
		tab.set_meta(&"category", category)
		tab.pressed.connect(_pick_category.bind(category))
		_categories.add_child(tab)
	var shelf_panel: PanelContainer = UiKit.panel(&"InsetPanel", column)
	_shelf_scroll = ScrollContainer.new()
	_shelf_scroll.custom_minimum_size.y = 104.0
	_shelf_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_shelf_scroll.follow_focus = true
	shelf_panel.add_child(_shelf_scroll)
	_shelf = UiKit.hbox(_shelf_scroll, 10)


func _stats_column(row: HBoxContainer) -> void:
	var box: VBoxContainer = UiKit.titled_panel("Stats", row)
	(box.get_parent() as Control).custom_minimum_size.x = 400.0
	for entry: Array in BARS:
		var bar: StatBar = StatBar.new()
		box.add_child(bar)
		_bars.append(bar)
	box.add_child(HSeparator.new())
	_budget = UiKit.label("", &"SectionLabel", box)
	_budget_bar = SegmentBar.new()
	_budget_bar.segments = WeaponBuild.BUDGET
	_budget_bar.color = NeonTheme.MAGENTA
	box.add_child(_budget_bar)
	UiKit.section("Fitted", box)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	_fitted = UiKit.vbox(scroll, 4)
	_fitted.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_message = UiKit.label("", &"MagentaLabel", box)
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


## The holo bench under the turning weapon: a floor grid in perspective, projector rings
## and corner readouts.
func _draw_pedestal(stage: Control) -> void:
	var size: Vector2 = stage.size
	var centre: Vector2 = Vector2(size.x * 0.5, size.y * 0.78)
	var line: Color = Color(NeonTheme.CYAN, 0.09)
	var horizon: float = size.y * 0.52
	for i: int in 17:
		var x: float = lerpf(-size.x * 0.6, size.x * 1.6, i / 16.0)
		stage.draw_line(Vector2(size.x * 0.5, horizon), Vector2(x, size.y), line)
	for i: int in 7:
		var t: float = pow(i / 6.0, 2.0)
		var y: float = lerpf(horizon, size.y, t)
		stage.draw_line(Vector2(0.0, y), Vector2(size.x, y), Color(line, 0.05 + 0.12 * t))
	stage.draw_polygon(PackedVector2Array([Vector2(0.0, horizon - 2.0),
			Vector2(size.x, horizon - 2.0), Vector2(size.x, size.y), Vector2(0.0, size.y)]),
			PackedColorArray([Color(NeonTheme.DEEP, 0.9), Color(NeonTheme.DEEP, 0.9),
			Color(NeonTheme.DEEP, 0.0), Color(NeonTheme.DEEP, 0.0)]))
	for i: int in 3:
		var radius: Vector2 = Vector2(260.0 - i * 70.0, 46.0 - i * 12.0)
		var points: PackedVector2Array = []
		for step: int in 49:
			var a: float = TAU * step / 48.0
			points.append(centre + Vector2(cos(a), sin(a)) * radius)
		stage.draw_polyline(points, Color(NeonTheme.MAGENTA if i == 0 else NeonTheme.CYAN,
				0.5 - i * 0.12), 2.0, true)
	stage.draw_polygon(PackedVector2Array([centre + Vector2(-120.0, 0.0),
			centre + Vector2(120.0, 0.0), centre + Vector2(220.0, -size.y * 0.55),
			centre + Vector2(-220.0, -size.y * 0.55)]), PackedColorArray([
			Color(NeonTheme.CYAN, 0.08), Color(NeonTheme.CYAN, 0.08), Color(NeonTheme.CYAN, 0.0),
			Color(NeonTheme.CYAN, 0.0)]))
	var font: Font = stage.get_theme_default_font()
	var dim: Color = Color(NeonTheme.CYAN, 0.6)
	stage.draw_string(font, Vector2(18.0, 30.0), "// LIVE PREVIEW", HORIZONTAL_ALIGNMENT_LEFT,
			-1.0, 15, dim)
	stage.draw_string(font, Vector2(size.x - 218.0, 30.0), "ROT AUTO  //  360",
			HORIZONTAL_ALIGNMENT_RIGHT, 200.0, 15, dim)
	stage.draw_string(font, Vector2(18.0, size.y - 16.0), "BENCH 01  //  HARDLINE",
			HORIZONTAL_ALIGNMENT_LEFT, -1.0, 13, Color(NeonTheme.MUTED, 0.7))
	NeonBackdrop.draw_slashes(stage, Vector2(size.x - 70.0, size.y - 30.0), 4,
			NeonTheme.MAGENTA)


func _preview() -> Control:
	var holder: SubViewportContainer = SubViewportContainer.new()
	holder.stretch = true
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var view: SubViewport = SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	holder.add_child(view)
	var camera: Camera3D = Camera3D.new()
	camera.position = Vector3(0.0, 0.06, 0.9)
	camera.fov = 42.0
	view.add_child(camera)
	var light: DirectionalLight3D = DirectionalLight3D.new()
	light.rotation = Vector3(-0.8, 0.6, 0.0)
	view.add_child(light)
	var fill: DirectionalLight3D = DirectionalLight3D.new()
	fill.rotation = Vector3(0.4, -2.2, 0.0)
	fill.light_color = Color(0.6, 0.5, 1.0)
	view.add_child(fill)
	# Neon rim lights in the screen's colours.
	var rim: OmniLight3D = OmniLight3D.new()
	rim.position = Vector3(-0.6, 0.3, -0.4)
	rim.light_color = NeonTheme.MAGENTA
	rim.light_energy = 0.7
	rim.omni_range = 2.0
	view.add_child(rim)
	var rim_cyan: OmniLight3D = OmniLight3D.new()
	rim_cyan.position = Vector3(0.6, -0.2, -0.3)
	rim_cyan.light_color = NeonTheme.CYAN
	rim_cyan.light_energy = 0.6
	rim_cyan.omni_range = 2.0
	view.add_child(rim_cyan)
	_stage = Node3D.new()
	view.add_child(_stage)
	return holder


# ---- data ---------------------------------------------------------------------------

func _level() -> int:
	return WeaponProgress.level(ProgressionService.profile, String(_data.id))


func _pick_weapon(index: int) -> void:
	_data = _weapons[index]
	UiKit.light_tab(_weapon_list, index)
	var slot: int = ProgressionService.selected_slot(String(_data.id))
	_load_slot(slot)
	if not _data.slots.has(String(_category)) and _category not in EXTRAS:
		_category = &"element"
		for slot_name: StringName in WeaponBuild.SLOTS:
			if _data.slots.has(String(slot_name)):
				_category = slot_name
				break
	_pick_category(_category, false)


func _load_slot(slot: int) -> void:
	_slot = slot
	_build = WeaponBuild.from_dict(ProgressionService.build_in(String(_data.id), slot))
	_message.text = ""
	refresh()
	_show()
	_fill_shelf()


func _pick_category(category: StringName, focus: bool = true) -> void:
	_category = category
	for tab: Node in _categories.get_children():
		var button_tab: Button = tab as Button
		var which: StringName = button_tab.get_meta(&"category")
		button_tab.toggle_mode = true
		button_tab.set_pressed_no_signal(which == category)
		button_tab.disabled = _options(which).size() <= 1
	_fill_shelf()
	if focus and _shelf.get_child_count() > 1:
		(_shelf.get_child(1) as Control).grab_focus()


## Each choice for a category: [id, title, note, open, chosen].
func _options(category: StringName) -> Array[Array]:
	var level: int = _level()
	var found: Array[Array] = []
	match category:
		&"element":
			found.append(["", "None", "", true, _build.element.is_empty()])
			if _data.slots.has("element"):
				for subtype: ElementSubtypeData in Armoury.elements():
					found.append([String(subtype.id), "%s\n%s" % [subtype.element.display_name,
							subtype.display_name], _cost_note(subtype.cost, subtype.unlock_level),
							subtype.unlock_level <= level, _build.element == subtype.id])
		&"camo":
			found.append(["", "Factory", "", true, _build.camo.is_empty()])
			for camo: CamoData in Armoury.camos():
				var open: bool = WeaponProgress.camo_unlocked(
						ProgressionService.profile, String(_data.id), camo)
				found.append([String(camo.id), camo.display_name, "" if open else _how(camo),
						open, _build.camo == camo.id])
		&"skin":
			for skin: Array in SKINS:
				var needed: int = skin[2]
				found.append([str(skin[0]), str(skin[1]),
						"" if level >= needed else "Level %d" % needed, level >= needed,
						String(_build.skin) == str(skin[0])])
		&"reticle":
			for i: int in RETICLES.size():
				found.append([str(i), RETICLES[i], "", true, _build.reticle == i])
		_:
			found.append(["", "Standard", "", true, not _build.parts.has(category)])
			for part: AttachmentData in Armoury.attachments():
				if part.slot == category and WeaponBuild.fits(_data, part):
					found.append([String(part.id), part.display_name,
							_cost_note(part.cost, part.unlock_level), part.unlock_level <= level,
							_build.parts.get(category, &"") == part.id])
	return found


func _cost_note(cost: int, unlock: int) -> String:
	return "%d pt%s" % [cost, "" if cost == 1 else "s"] if unlock <= _level() \
			else "Level %d" % unlock


static func _how(camo: CamoData) -> String:
	match camo.requirement:
		&"secret":
			return "Hidden"
		&"level":
			return "Level %d" % camo.amount
		&"all_camos":
			return "All other camos"
	return "%d %s" % [camo.amount, String(camo.requirement).replace("_", " ")]


func _fill_shelf() -> void:
	clear(_shelf)
	var left: NeonIcon = NeonIcon.make(NeonIcon.Kind.LEFT, NeonTheme.CYAN_DIM, 28.0)
	_shelf.add_child(left)
	for option: Array in _options(_category):
		var open: bool = option[3]
		var chosen: bool = option[4]
		var card: Button = Button.new()
		card.theme_type_variation = &"ChosenTile" if chosen else &"TileButton"
		card.custom_minimum_size = Vector2(160.0, 88.0)
		card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var note: String = option[2]
		card.text = str(option[1]) + ("\n" + note if not note.is_empty() else "")
		if not open:
			card.add_theme_color_override(&"font_color", NeonTheme.MUTED)
			card.add_theme_color_override(&"font_focus_color", NeonTheme.MUTED)
			var lock: NeonIcon = NeonIcon.make(NeonIcon.Kind.LOCK, NeonTheme.MUTED, 18.0)
			lock.position = Vector2(136.0, 6.0)
			card.add_child(lock)
		elif chosen:
			var tick: NeonIcon = NeonIcon.make(NeonIcon.Kind.CHECK, NeonTheme.MAGENTA, 18.0)
			tick.position = Vector2(136.0, 6.0)
			card.add_child(tick)
		card.pressed.connect(_choose.bind(_category, str(option[0]), open))
		_shelf.add_child(card)
	_shelf.add_child(NeonIcon.make(NeonIcon.Kind.RIGHT, NeonTheme.CYAN_DIM, 28.0))


func _choose(category: StringName, id: String, open: bool) -> void:
	if not open:
		_message.text = "Locked. Level this weapon or finish its challenge to open it."
		return
	var edited: WeaponBuild = WeaponBuild.from_dict(_build.to_dict())
	match category:
		&"element":
			edited.element = StringName(id)
		&"camo":
			edited.camo = StringName(id)
		&"skin":
			edited.skin = StringName(id)
		&"reticle":
			edited.reticle = int(id)
		_:
			if id.is_empty():
				edited.parts.erase(category)
			else:
				edited.parts[category] = StringName(id)
	if edited.cost() > WeaponBuild.BUDGET:
		_message.text = "That would be %d of %d points." % [edited.cost(), WeaponBuild.BUDGET]
		return
	_message.text = ""
	_build = edited
	_show()
	var index: int = -1
	var focused: Control = get_viewport().gui_get_focus_owner()
	if focused != null and focused.get_parent() == _shelf:
		index = focused.get_index()
	_fill_shelf()
	if index > 0 and index < _shelf.get_child_count():
		(_shelf.get_child(index) as Control).grab_focus()


func _show() -> void:
	var base: ResolvedWeapon = ResolvedWeapon.from_data(_data)
	var weapon: ResolvedWeapon = _build.resolve(_data, _level())
	_name.text = _data.display_name.to_upper()
	_kind.text = "%s  //  LEVEL %d  //  BUILD %d" % [
			FIRE_MODES[_data.fire_mode].to_upper() if _data.fire_mode < FIRE_MODES.size()
			else "", _level(), _slot + 1]
	_budget.text = "// MOD BUDGET   %d / %d" % [_build.cost(), WeaponBuild.BUDGET]
	_budget_bar.set_values(_build.cost(), WeaponBuild.BUDGET)
	var problems: PackedStringArray = _build.errors(_data, _level())
	if not problems.is_empty():
		_message.text = "\n".join(problems)
	for i: int in BARS.size():
		var stat: StringName = BARS[i][1]
		var good: bool = BARS[i][2]
		var before: float = base.stat(stat)
		var after: float = weapon.stat(stat)
		var middle: float = _scale.get(stat, 1.0)
		# Longer is always better on screen, so "less is better" stats are flipped.
		var base_fill: float = _fill(before, middle, good)
		var fill: float = _fill(after, middle, good)
		_bars[i].show_stat(BARS[i][0], String.num(after, 2), base_fill, fill,
				fill >= base_fill)
	clear(_fitted)
	for slot: StringName in WeaponBuild.SLOTS:
		if not _data.slots.has(String(slot)):
			continue
		var part: AttachmentData = Armoury.attachment(_build.parts.get(slot, &""))
		UiKit.pair(String(slot).capitalize(), part.display_name if part != null else "Standard",
				_fitted, &"ValueLabel" if part != null else &"MutedLabel")
	var element: ElementSubtypeData = null
	for subtype: ElementSubtypeData in Armoury.elements():
		if subtype.id == _build.element:
			element = subtype
	if element != null:
		UiKit.pair("Element", element.display_name, _fitted)
	_show_model(weapon)


static func _fill(value: float, middle: float, more_is_better: bool) -> float:
	var share: float = maxf(value, 0.0) / (maxf(value, 0.0) + middle)
	return share if more_is_better else 1.0 - share


func _show_model(weapon: ResolvedWeapon) -> void:
	if _model != null:
		_model.queue_free()
	_model = WeaponAssembler.build(weapon)
	if _model != null:
		_stage.add_child(_model)
		_model.position.z = weapon.muzzle_offset.z * -0.35
