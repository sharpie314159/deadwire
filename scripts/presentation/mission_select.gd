class_name MissionSelect
extends Control
## The AV console: pick a map, a mode and the options, check the loadout and launch.
## Only reports the choice. Laid out like the console's hologram: the chosen map in the
## middle, mission cards down the right (locked ones dimmed with their unlock hint), the
## run options underneath.

signal launch_requested(mode_id: StringName, map_id: StringName)
signal closed

const WEAPONS: PackedStringArray = [
	"tally9", "breaker", "hornet", "longhaul", "meridian", "grinder", "hammerfall", "flux"]
const DIFFICULTIES: PackedStringArray = ["Normal", "Hard", "Nightmare"]

## Read by whoever builds the match: difficulty, heat, pure and seed.
var options: Dictionary = {}

var _maps: Array[MapData] = []
var _map_index: int = 0
var _mode_ids: PackedStringArray = []
var _mode_index: int = 0
var _difficulty_index: int = 0
var _cards: VBoxContainer
var _hologram: MapHologramView
var _map_name: Label
var _map_record: Label
var _modes: HBoxContainer
var _difficulties: HBoxContainer
var _heat: OptionButton
var _pure: CheckButton
var _seed: LineEdit
var _about: Label
var _loadout: Label
var _weapon_row: HBoxContainer
var _weapons: Array[OptionButton] = []
var _launch: Button


func _ready() -> void:
	for child: Node in get_children():
		child.queue_free()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var backdrop: NeonBackdrop = NeonBackdrop.new()
	backdrop.fill_alpha = 0.9
	add_child(backdrop)
	var margin: MarginContainer = MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side: String in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 36)
	add_child(margin)
	var rows: VBoxContainer = UiKit.vbox(margin, 16)
	var title_row: HBoxContainer = UiKit.hbox(rows, 18)
	UiKit.label("%s  //  MISSION SELECT" % Names.lookup(&"av").to_upper(), &"ScreenTitle",
			title_row)
	var main: HBoxContainer = UiKit.hbox(rows, 24)
	main.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var left: VBoxContainer = UiKit.vbox(main, 16)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hologram_panel(left)
	_options_panel(left)
	_mission_list(main)
	_footer(rows)
	add_child(NeonFocus.new())
	add_child(NeonOverlay.new())
	_fill_maps()


func _unhandled_input(event: InputEvent) -> void:
	# Esc is also the pause key, which the game root uses to close this; take only the
	# gamepad's cancel button here.
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel") \
			and not event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		closed.emit()


func open() -> void:
	_fill_maps()
	show()
	_launch.grab_focus()
	modulate.a = 0.0
	create_tween().tween_property(self, ^"modulate:a", 1.0, 0.25)


func launch() -> void:
	if _maps.is_empty() or _mode_ids.is_empty():
		return
	var map: MapData = _maps[_map_index]
	var mode_id: String = _mode_ids[_mode_index]
	options = {"difficulty": _difficulty_index, "heat": _heat.selected,
			"pure": _pure.button_pressed, "seed": _seed.text.strip_edges(),
			"weapons": PackedStringArray([WEAPONS[_weapons[0].selected],
					WEAPONS[_weapons[1].selected]])}
	launch_requested.emit(StringName(mode_id), map.id)


## Every map in data/maps, in order.
static func all_maps() -> Array[MapData]:
	var found: Array[MapData] = []
	for file: String in ResourceLoader.list_directory("res://data/maps"):
		if file.ends_with(".tres"):
			found.append(load("res://data/maps/" + file))
	found.sort_custom(func(a: MapData, b: MapData) -> bool: return a.order < b.order)
	return found


static func record_line(profile: Dictionary, mode_id: String, map_id: StringName) -> String:
	var all: Dictionary = profile.get("records", {})
	var record: Dictionary = all.get("%s/%s" % [mode_id, map_id], {})
	if record.is_empty():
		return "No record yet."
	var line: String = "Runs %d   Best round %d" % [
			MetaProgress.number(record, "runs"), MetaProgress.number(record, "best_round")]
	var fastest: float = record.get("best_seconds", 0.0)
	if fastest > 0.0:
		line += "   Clears %d   Fastest %d:%02d" % [MetaProgress.number(record, "clears"),
				floori(fastest / 60.0), int(fastest) % 60]
	return line


## The best ranked run here, if any.
static func leader_line(mode_id: String, map_id: StringName, pure: bool, difficulty: int) -> String:
	var key: String = LeaderboardStore.key_of({"mode": mode_id, "map": String(map_id),
			"pure": pure, "difficulty": difficulty, "version": LeaderboardStore.version()})
	var board: Array = LeaderboardStore.entries(LeaderboardStore.LOCAL, key)
	if board.is_empty():
		return ""
	var leader: Dictionary = board[0]
	return "\nTop: %s" % ScoreCard.line(leader)


static func is_unlocked(map: MapData, profile: Dictionary) -> bool:
	if map.unlock_round <= 0:
		return true
	var records: Dictionary = profile.get("map_best", {})
	var best: float = records.get(String(map.unlock_after), 0)
	if int(best) >= map.unlock_round:
		return true
	var all: Dictionary = profile.get("records", {})
	var run: Dictionary = all.get("static_run/%s" % map.unlock_after, {})
	return MetaProgress.number(run, "clears") > 0


# ---- layout -------------------------------------------------------------------------

func _hologram_panel(column: VBoxContainer) -> void:
	var frame: PanelContainer = UiKit.panel(&"NeonPanel", column)
	frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var stack: VBoxContainer = UiKit.vbox(frame, 6)
	var heading: HBoxContainer = UiKit.hbox(stack, 18)
	_map_name = UiKit.label("", &"HeroLabel", heading)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(spacer)
	_map_record = UiKit.label("", &"ValueLabel", heading)
	_map_record.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var view: HBoxContainer = UiKit.hbox(stack, 20)
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_hologram = MapHologramView.new()
	_hologram.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hologram.custom_minimum_size.y = 300.0
	view.add_child(_hologram)
	_about = UiKit.label("", &"", view)
	_about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_about.custom_minimum_size.x = 360.0
	_about.size_flags_vertical = Control.SIZE_SHRINK_END


func _options_panel(column: VBoxContainer) -> void:
	var box: VBoxContainer = UiKit.titled_panel("Run options", column)
	var first: HBoxContainer = UiKit.hbox(box, 18)
	UiKit.label("MODE", &"SectionLabel", first).custom_minimum_size.x = 110.0
	_modes = UiKit.hbox(first, 4)
	var second: HBoxContainer = UiKit.hbox(box, 18)
	UiKit.label("THREAT", &"SectionLabel", second).custom_minimum_size.x = 110.0
	_difficulties = UiKit.hbox(second, 4)
	for i: int in DIFFICULTIES.size():
		var tab: Button = Button.new()
		tab.theme_type_variation = &"TabButton"
		tab.text = DIFFICULTIES[i].to_upper()
		tab.pressed.connect(func() -> void:
			_difficulty_index = i
			_describe())
		_difficulties.add_child(tab)
	_heat = OptionButton.new()
	for heat: int in 11:
		_heat.add_item("Heat off" if heat == 0 else "Heat %d" % heat)
	_heat.custom_minimum_size.x = 170.0
	second.add_child(_heat)
	_pure = CheckButton.new()
	_pure.text = "PURE RULESET"
	_pure.tooltip_text = "No skills, loadout implants or part stats"
	_pure.toggled.connect(func(_on: bool) -> void: _describe())
	second.add_child(_pure)
	var third: HBoxContainer = UiKit.hbox(box, 18)
	UiKit.label("SEED", &"SectionLabel", third).custom_minimum_size.x = 110.0
	_seed = LineEdit.new()
	_seed.placeholder_text = "Random (type to share a run)"
	_seed.custom_minimum_size.x = 340.0
	third.add_child(_seed)
	_weapon_row = UiKit.hbox(third, 12)
	UiKit.label("WEAPONS", &"SectionLabel", _weapon_row)
	for i: int in 2:
		var weapon: OptionButton = OptionButton.new()
		for id: String in WEAPONS:
			weapon.add_item((load("res://data/weapons/weapon_%s.tres" % id)
					as WeaponData).display_name)
		weapon.select(i * 2 + 1)
		weapon.custom_minimum_size.x = 200.0
		_weapon_row.add_child(weapon)
		_weapons.append(weapon)


func _mission_list(main: HBoxContainer) -> void:
	var box: VBoxContainer = UiKit.titled_panel("Missions", main)
	(box.get_parent() as Control).custom_minimum_size.x = 470.0
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	box.add_child(scroll)
	_cards = UiKit.vbox(scroll, 10)
	_cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL


func _footer(rows: VBoxContainer) -> void:
	var line: HBoxContainer = UiKit.hbox(UiKit.panel(&"InsetPanel", rows), 24)
	UiKit.label("LOADOUT", &"SectionLabel", line).size_flags_vertical = \
			Control.SIZE_SHRINK_CENTER
	_loadout = UiKit.label("", &"MutedLabel", line)
	_loadout.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_loadout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var back: Button = Button.new()
	back.text = "BACK"
	back.custom_minimum_size = Vector2(180.0, 60.0)
	back.pressed.connect(closed.emit)
	line.add_child(back)
	_launch = Button.new()
	_launch.text = "LAUNCH"
	_launch.theme_type_variation = &"AccentButton"
	_launch.custom_minimum_size = Vector2(300.0, 60.0)
	_launch.add_theme_font_size_override(&"font_size", 30)
	_launch.pressed.connect(launch)
	line.add_child(_launch)


# ---- contents -----------------------------------------------------------------------

func _fill_maps() -> void:
	_maps = all_maps()
	_map_index = clampi(_map_index, 0, maxi(_maps.size() - 1, 0))
	if not _maps.is_empty() and not is_unlocked(_maps[_map_index], ProgressionService.profile):
		_map_index = 0
	for child: Node in _cards.get_children():
		_cards.remove_child(child)
		child.queue_free()
	for i: int in _maps.size():
		var map: MapData = _maps[i]
		var open_map: bool = is_unlocked(map, ProgressionService.profile)
		var card: Button = Button.new()
		card.theme_type_variation = &"TileButton"
		card.alignment = HORIZONTAL_ALIGNMENT_LEFT
		card.custom_minimum_size.y = 84.0
		card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		card.add_theme_font_size_override(&"font_size", 20)
		card.text = map.display_name.to_upper() if open_map \
				else "???\n%s" % map.unlock_hint
		card.disabled = not open_map
		if not open_map:
			card.add_theme_font_size_override(&"font_size", 16)
			var lock: NeonIcon = NeonIcon.make(NeonIcon.Kind.LOCK, NeonTheme.MUTED, 28.0)
			lock.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
			lock.position.x -= 24.0
			card.add_child(lock)
		card.pressed.connect(func() -> void:
			_map_index = i
			_fill_modes())
		_cards.add_child(card)
	_fill_modes()


func _fill_modes() -> void:
	UiKit.light_tab(_cards, _map_index)
	var previous: String = _mode_ids[_mode_index] if _mode_index < _mode_ids.size() else ""
	_mode_ids.clear()
	for child: Node in _modes.get_children():
		_modes.remove_child(child)
		child.queue_free()
	if _maps.is_empty():
		return
	for mode_id: StringName in _maps[_map_index].modes:
		var path: String = GameRoot.MODE_PATH % mode_id
		if not ResourceLoader.exists(path):
			continue
		var mode: GameModeData = load(path)
		if not _is_offered(mode):
			continue
		var index: int = _mode_ids.size()
		_mode_ids.append(String(mode_id))
		var tab: Button = Button.new()
		tab.theme_type_variation = &"TabButton"
		tab.text = mode.display_name.to_upper()
		tab.pressed.connect(func() -> void:
			_mode_index = index
			_describe())
		_modes.add_child(tab)
	_mode_index = maxi(_mode_ids.find(previous), 0)
	_describe()


func _is_offered(mode: GameModeData) -> bool:
	for map: MapData in _maps:
		if map.id == mode.needs_map:
			return is_unlocked(map, ProgressionService.profile)
	return true


func _describe() -> void:
	if _maps.is_empty():
		return
	UiKit.light_tab(_modes, _mode_index)
	UiKit.light_tab(_difficulties, _difficulty_index)
	var map: MapData = _maps[_map_index]
	var mode_id: String = _mode_ids[_mode_index] if _mode_index < _mode_ids.size() else ""
	_map_name.text = map.display_name.to_upper()
	_hologram.show_map(map, true)
	_map_record.text = record_line(ProgressionService.profile, mode_id, map.id)
	_about.text = "%s%s" % [map.description,
			leader_line(mode_id, map.id, _pure.button_pressed, _difficulty_index)]
	_loadout.text = _loadout_summary()
	var run: bool = mode_id == "static_run"
	var heat_open: bool = ProgressionService.profile.get("static_cleared", false)
	for heat: int in range(1, _heat.item_count):
		_heat.set_item_disabled(heat, not (run and heat_open))
	if not (run and heat_open):
		_heat.select(0)
	_heat.disabled = not (run and heat_open)
	var path: String = GameRoot.MODE_PATH % mode_id
	_weapon_row.visible = not mode_id.is_empty() and (load(path) as GameModeData).pick_weapons


func _loadout_summary() -> String:
	var profile: Dictionary = ProgressionService.profile
	var loadout: Array = MetaProgress.preset(
			profile, "loadouts", MetaProgress.selected(profile, "loadouts"))
	var skills: Array = MetaProgress.preset(
			profile, "skill_presets", MetaProgress.selected(profile, "skill_presets"))
	var implants: PackedStringArray = []
	for id: String in loadout:
		implants.append(Armoury.implant(StringName(id)).display_name)
	var capacity: int = MetaProgress.load_capacity(profile, skills)
	var used: int = MetaProgress.load_used(profile, loadout)
	var text: String = "Cyberware (%d / %d): %s     Skills equipped: %d" % [used, capacity,
			"none" if implants.is_empty() else ", ".join(implants), skills.size()]
	if implants.is_empty():
		text += "\nWarning: no implants equipped."
	if used > capacity:
		text += "\nWarning: over Load."
	var meal: String = profile.get("meal", "")
	if Meals.DISHES.has(meal):
		var dish: Array = Meals.DISHES[meal]
		text += "     Well fed: %s" % dish[0]
	return text
