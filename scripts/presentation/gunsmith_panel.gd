class_name GunsmithPanel
extends Control
## The Gunsmith: pick a weapon, its parts, element, camo and reticle, and save builds.
## Every control takes gamepad focus.

signal closed

const BUILD_SLOTS: int = 5
const RETICLES: PackedStringArray = ["Red", "Green", "Cyan", "Magenta"]
## Label, stat, and whether more is better.
const BARS: Array = [
	["Damage", StatIds.WEAPON_DAMAGE, true], ["Fire rate", StatIds.WEAPON_FIRE_RATE, true],
	["Magazine", StatIds.WEAPON_MAG_SIZE, true], ["Reload", StatIds.WEAPON_RELOAD_TIME, false],
	["Recoil", StatIds.WEAPON_RECOIL_UP, false], ["Spread", StatIds.WEAPON_SPREAD, false],
	["Range", StatIds.WEAPON_FALLOFF_END, true], ["Aim time", StatIds.WEAPON_AIM_TIME, false],
]

var _weapons: Array[WeaponData] = []
var _build: WeaponBuild = WeaponBuild.new()
var _data: WeaponData
var _weapon_choice: OptionButton
var _slot_choice: OptionButton
var _choices: Dictionary[StringName, OptionButton] = {}
var _element_choice: OptionButton
var _camo_choice: OptionButton
var _skin_choice: OptionButton
var _reticle_choice: OptionButton
var _budget: Label
var _bars: Array[Label] = []
var _stage: Node3D
var _model: Node3D


## id, name and the weapon level that opens it.
const SKINS: Array[Array] = [["", "Factory", 1], ["street", "Street wrap", 4],
		["corp", "Corp shroud", 9], ["salvage", "Salvage plate", 16]]


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_weapons = Armoury.weapons()
	_weapons.sort_custom(func(a: WeaponData, b: WeaponData) -> bool:
		return a.display_name < b.display_name)
	var back: ColorRect = ColorRect.new()
	back.color = Color(0.03, 0.04, 0.07)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	var columns: HBoxContainer = HBoxContainer.new()
	columns.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 32)
	columns.add_theme_constant_override("separation", 32)
	add_child(columns)
	var left: VBoxContainer = VBoxContainer.new()
	left.custom_minimum_size.x = 520
	columns.add_child(left)
	_weapon_choice = _row(left, "Weapon")
	for data: WeaponData in _weapons:
		_weapon_choice.add_item(data.display_name)
	_weapon_choice.item_selected.connect(func(_index: int) -> void: _pick_weapon())
	_slot_choice = _row(left, "Build")
	for i: int in BUILD_SLOTS:
		_slot_choice.add_item("Build %d" % (i + 1))
	_slot_choice.item_selected.connect(func(index: int) -> void: _load_slot(index))
	for slot: StringName in WeaponBuild.SLOTS:
		var choice: OptionButton = _row(left, String(slot).capitalize())
		choice.item_selected.connect(func(_index: int) -> void: _changed())
		_choices[slot] = choice
	_element_choice = _row(left, "Element")
	_camo_choice = _row(left, "Camo")
	_skin_choice = _row(left, "Skin")
	_reticle_choice = _row(left, "Reticle")
	for reticle: String in RETICLES:
		_reticle_choice.add_item(reticle)
	for choice: OptionButton in [_element_choice, _camo_choice, _skin_choice,
			_reticle_choice]:
		choice.item_selected.connect(func(_index: int) -> void: _changed())
	var done: Button = Button.new()
	done.text = "Save and back"
	done.pressed.connect(close)
	left.add_child(done)

	var right: VBoxContainer = VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(right)
	right.add_child(_preview())
	_budget = Label.new()
	right.add_child(_budget)
	for entry: Array in BARS:
		var line: Label = Label.new()
		right.add_child(line)
		_bars.append(line)
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			_pick_weapon()
			_weapon_choice.grab_focus())
	_pick_weapon()


func close() -> void:
	ProgressionService.save_build(String(_data.id), _slot_choice.selected, _build.to_dict())
	hide()
	closed.emit()


func _process(delta: float) -> void:
	if is_visible_in_tree() and _stage != null:
		_stage.rotation.y += delta * 0.6


func _row(parent: Control, title: String) -> OptionButton:
	var row: HBoxContainer = HBoxContainer.new()
	var label: Label = Label.new()
	label.text = title
	label.custom_minimum_size.x = 140
	row.add_child(label)
	var choice: OptionButton = OptionButton.new()
	choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(choice)
	parent.add_child(row)
	return choice


func _preview() -> Control:
	var holder: SubViewportContainer = SubViewportContainer.new()
	holder.stretch = true
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var view: SubViewport = SubViewport.new()
	view.own_world_3d = true
	holder.add_child(view)
	var camera: Camera3D = Camera3D.new()
	camera.position = Vector3(0.0, 0.08, 1.0)
	camera.fov = 42.0
	view.add_child(camera)
	var light: DirectionalLight3D = DirectionalLight3D.new()
	light.rotation = Vector3(-0.8, 0.6, 0.0)
	view.add_child(light)
	var fill: DirectionalLight3D = DirectionalLight3D.new()
	fill.rotation = Vector3(0.4, -2.2, 0.0)
	fill.light_color = Color(0.6, 0.5, 1.0)
	view.add_child(fill)
	_stage = Node3D.new()
	view.add_child(_stage)
	return holder


func _level() -> int:
	return WeaponProgress.level(ProgressionService.profile, String(_data.id))


func _pick_weapon() -> void:
	_data = _weapons[maxi(_weapon_choice.selected, 0)]
	var slot: int = ProgressionService.selected_slot(String(_data.id))
	_slot_choice.select(slot)
	_load_slot(slot)


func _load_slot(slot: int) -> void:
	_build = WeaponBuild.from_dict(ProgressionService.build_in(String(_data.id), slot))
	_fill()
	_show()


## Rebuilds every list for this weapon, greying out what is still locked.
func _fill() -> void:
	var level: int = _level()
	for slot: StringName in WeaponBuild.SLOTS:
		var choice: OptionButton = _choices[slot]
		choice.clear()
		choice.add_item("Standard")
		choice.set_item_metadata(0, "")
		for part: AttachmentData in Armoury.attachments():
			if part.slot == slot and WeaponBuild.fits(_data, part):
				_option(choice, part.display_name, part.cost, part.unlock_level, level,
						String(part.id), _chosen(slot) == part.id)
		choice.disabled = choice.item_count == 1
	_element_choice.clear()
	_element_choice.add_item("None")
	_element_choice.set_item_metadata(0, "")
	if _data.slots.has("element"):
		for subtype: ElementSubtypeData in Armoury.elements():
			_option(_element_choice,
					"%s — %s" % [subtype.element.display_name, subtype.display_name],
					subtype.cost, subtype.unlock_level, level, String(subtype.id),
					_build.element == subtype.id)
	_element_choice.disabled = _element_choice.item_count == 1
	_camo_choice.clear()
	_camo_choice.add_item("Factory")
	_camo_choice.set_item_metadata(0, "")
	for camo: CamoData in Armoury.camos():
		var index: int = _camo_choice.item_count
		var open: bool = WeaponProgress.camo_unlocked(
				ProgressionService.profile, String(_data.id), camo)
		_camo_choice.add_item(camo.display_name if open else
				"%s (%s)" % [camo.display_name, _how(camo)])
		_camo_choice.set_item_metadata(index, String(camo.id))
		_camo_choice.set_item_disabled(index, not open)
		if _build.camo == camo.id:
			_camo_choice.select(index)
	_skin_choice.clear()
	for i: int in SKINS.size():
		var skin: Array = SKINS[i]
		var needed: int = skin[2]
		var title: String = skin[1]
		_skin_choice.add_item(title if level >= needed else "%s (level %d)" % [title, needed])
		_skin_choice.set_item_metadata(i, skin[0])
		_skin_choice.set_item_disabled(i, level < needed)
		if String(_build.skin) == str(skin[0]):
			_skin_choice.select(i)
	_reticle_choice.select(_build.reticle % RETICLES.size())


func _chosen(slot: StringName) -> StringName:
	return _build.parts.get(slot, &"")


func _option(choice: OptionButton, title: String, cost: int, unlock: int, level: int,
		id: String, chosen: bool) -> void:
	var index: int = choice.item_count
	var open: bool = unlock <= level
	choice.add_item("%s  [%d]" % [title, cost] if open else "%s  (level %d)" % [title, unlock])
	choice.set_item_metadata(index, id)
	choice.set_item_disabled(index, not open)
	if chosen:
		choice.select(index)


static func _how(camo: CamoData) -> String:
	match camo.requirement:
		&"secret":
			return "hidden"
		&"level":
			return "level %d" % camo.amount
		&"all_camos":
			return "all other camos"
	return "%d %s" % [camo.amount, String(camo.requirement).replace("_", " ")]


func _changed() -> void:
	var edited: WeaponBuild = WeaponBuild.new()
	for slot: StringName in WeaponBuild.SLOTS:
		var id: String = _choices[slot].get_selected_metadata()
		if not id.is_empty():
			edited.parts[slot] = StringName(id)
	var element_id: String = _element_choice.get_selected_metadata()
	edited.element = StringName(element_id)
	var camo_id: String = _camo_choice.get_selected_metadata()
	edited.camo = StringName(camo_id)
	edited.skin = StringName(str(_skin_choice.get_selected_metadata()))
	edited.reticle = _reticle_choice.selected
	if edited.cost() > WeaponBuild.BUDGET:
		_fill()
		_budget.text = "That would be %d of %d points" % [edited.cost(), WeaponBuild.BUDGET]
		return
	_build = edited
	_show()


func _show() -> void:
	var base: ResolvedWeapon = ResolvedWeapon.from_data(_data)
	var weapon: ResolvedWeapon = _build.resolve(_data, _level())
	_budget.text = "Weapon level %d      Budget %d / %d" % [
			_level(), _build.cost(), WeaponBuild.BUDGET]
	for error: String in _build.errors(_data, _level()):
		_budget.text += "\n" + error
	for i: int in BARS.size():
		var stat: StringName = BARS[i][1]
		var before: float = base.stat(stat)
		var after: float = weapon.stat(stat)
		var good: bool = BARS[i][2]
		var mark: String = "" if is_equal_approx(before, after) else \
				("  ▲ better" if (after > before) == good else "  ▼ worse")
		_bars[i].text = "%s: %s%s" % [BARS[i][0], String.num(after, 2), mark]
		_bars[i].modulate = Color.WHITE if mark.is_empty() \
				else (Color(0.5, 1.0, 0.6) if mark.contains("better") else Color(1.0, 0.5, 0.5))
	if _model != null:
		_model.queue_free()
	_model = WeaponAssembler.build(weapon)
	if _model != null:
		_stage.add_child(_model)
		_model.position.z = weapon.muzzle_offset.z * -0.35
