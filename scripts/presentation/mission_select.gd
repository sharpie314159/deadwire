class_name MissionSelect
extends Control
## The AV console: pick a map, a mode and the options, check the loadout and launch.
## Only reports the choice.

signal launch_requested(mode_id: StringName, map_id: StringName)
signal closed

const WEAPONS: PackedStringArray = [
	"tally9", "breaker", "hornet", "longhaul", "meridian", "grinder", "hammerfall", "flux"]
const DIFFICULTIES: PackedStringArray = ["Normal", "Hard", "Nightmare"]

## Read by whoever builds the match: difficulty, heat, pure and seed.
var options: Dictionary = {}

var _maps: Array[MapData] = []
var _map_choice: OptionButton
var _mode_choice: OptionButton
var _difficulty: OptionButton
var _heat: OptionButton
var _pure: CheckButton
var _seed: LineEdit
var _about: Label
var _loadout: Label
var _weapons: Array[OptionButton] = []
var _launch: Button


func _ready() -> void:
	for child: Node in get_children():
		child.queue_free()
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0.02, 0.04, 0.1, 0.92)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var rows: VBoxContainer = VBoxContainer.new()
	rows.custom_minimum_size.x = 760
	rows.add_theme_constant_override("separation", 10)
	center.add_child(rows)
	var title: Label = Label.new()
	title.text = "%s — mission select" % Names.lookup(&"av")
	title.add_theme_font_size_override("font_size", 44)
	rows.add_child(title)
	_map_choice = _row(rows, "Mission")
	_mode_choice = _row(rows, "Mode")
	_difficulty = _row(rows, "Difficulty")
	for difficulty: String in DIFFICULTIES:
		_difficulty.add_item(difficulty)
	_heat = _row(rows, "Heat")
	for heat: int in 11:
		_heat.add_item("Off" if heat == 0 else "Heat %d" % heat)
	_pure = CheckButton.new()
	_pure.text = "Pure ruleset (no skills, loadout implants or part stats)"
	rows.add_child(_pure)
	_seed = LineEdit.new()
	_seed.placeholder_text = "Run seed (leave empty for a random one)"
	rows.add_child(_seed)
	for i: int in 2:
		var weapon: OptionButton = _row(rows, "Weapon %d" % (i + 1))
		for id: String in WEAPONS:
			weapon.add_item((load("res://data/weapons/weapon_%s.tres" % id)
					as WeaponData).display_name)
		weapon.select(i * 2 + 1)
		_weapons.append(weapon)
	_about = Label.new()
	_about.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(_about)
	_loadout = Label.new()
	_loadout.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(_loadout)
	_launch = Button.new()
	_launch.text = "Launch"
	_launch.add_theme_font_size_override("font_size", 36)
	_launch.pressed.connect(launch)
	rows.add_child(_launch)
	var back: Button = Button.new()
	back.text = "Back"
	back.pressed.connect(closed.emit)
	rows.add_child(back)
	_map_choice.item_selected.connect(func(_i: int) -> void: _fill_modes())
	_mode_choice.item_selected.connect(func(_i: int) -> void: _describe())
	_difficulty.item_selected.connect(func(_i: int) -> void: _describe())
	_pure.toggled.connect(func(_on: bool) -> void: _describe())
	_fill_maps()


func open() -> void:
	_fill_maps()
	show()
	_launch.grab_focus()


func launch() -> void:
	if _map_choice.selected < 0 or _mode_choice.selected < 0:
		return
	var map: MapData = _maps[_map_choice.selected]
	var mode_id: String = _mode_choice.get_selected_metadata()
	options = {"difficulty": _difficulty.selected, "heat": _heat.selected,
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


func _row(parent: Control, title: String) -> OptionButton:
	var row: HBoxContainer = HBoxContainer.new()
	var label: Label = Label.new()
	label.text = title
	label.custom_minimum_size.x = 180
	row.add_child(label)
	var choice: OptionButton = OptionButton.new()
	choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(choice)
	parent.add_child(row)
	return choice


func _fill_maps() -> void:
	var before: int = maxi(_map_choice.selected, 0)
	_maps = all_maps()
	_map_choice.clear()
	for map: MapData in _maps:
		var open_map: bool = is_unlocked(map, ProgressionService.profile)
		_map_choice.add_item(map.display_name if open_map else "??? — %s" % map.unlock_hint)
		_map_choice.set_item_disabled(_map_choice.item_count - 1, not open_map)
	_map_choice.select(mini(before, _maps.size() - 1))
	_fill_modes()


func _fill_modes() -> void:
	_mode_choice.clear()
	for mode_id: StringName in _maps[_map_choice.selected].modes:
		var path: String = GameRoot.MODE_PATH % mode_id
		if ResourceLoader.exists(path):
			var mode: GameModeData = load(path)
			if not _is_offered(mode):
				continue
			_mode_choice.add_item(mode.display_name)
			_mode_choice.set_item_metadata(_mode_choice.item_count - 1, String(mode_id))
	_describe()


func _is_offered(mode: GameModeData) -> bool:
	for map: MapData in _maps:
		if map.id == mode.needs_map:
			return is_unlocked(map, ProgressionService.profile)
	return true


func _describe() -> void:
	var map: MapData = _maps[_map_choice.selected]
	var mode_id: String = _mode_choice.get_selected_metadata()
	_about.text = "%s\n%s%s" % [
			map.description, record_line(ProgressionService.profile, mode_id, map.id),
			leader_line(mode_id, map.id, _pure.button_pressed, _difficulty.selected)]
	_loadout.text = _loadout_summary()
	var run: bool = _mode_choice.get_selected_metadata() == "static_run"
	var heat_open: bool = ProgressionService.profile.get("static_cleared", false)
	for heat: int in range(1, _heat.item_count):
		_heat.set_item_disabled(heat, not (run and heat_open))
	if not (run and heat_open):
		_heat.select(0)
	var path: String = GameRoot.MODE_PATH % _mode_choice.get_selected_metadata()
	var picks: bool = (load(path) as GameModeData).pick_weapons
	for weapon: OptionButton in _weapons:
		(weapon.get_parent() as Control).visible = picks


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
	var text: String = "Cyberware (%d / %d): %s\nSkills equipped: %d" % [used, capacity,
			"none" if implants.is_empty() else ", ".join(implants), skills.size()]
	if implants.is_empty():
		text += "\nWarning: no implants equipped."
	if used > capacity:
		text += "\nWarning: over Load."
	var meal: String = profile.get("meal", "")
	if Meals.DISHES.has(meal):
		var dish: Array = Meals.DISHES[meal]
		text += "\nWell fed: %s" % dish[0]
	return text
