extends Node
## Loads and saves the local player profile. Never read during a match.

const PATH: String = "user://profile.json"

var profile: Dictionary = ProfileMigrations.new_profile()

## Set when a profile exists but cannot be read, so that saving never destroys it.
var _read_only: bool = false


func _ready() -> void:
	load_profile()


## Falls back to the rolling backup if the main file is unreadable.
func load_profile(path: String = PATH) -> void:
	profile = ProfileMigrations.new_profile()
	_read_only = false
	for candidate: String in [path, path + ".bak"]:
		var loaded: Dictionary = _read(candidate)
		if not loaded.is_empty():
			profile = loaded
			return
	_read_only = FileAccess.file_exists(path)
	if _read_only:
		push_warning("Profile could not be read and will not be overwritten: %s" % path)


## Writes to a temporary file first so a crash cannot leave a half-written profile.
func save_profile(path: String = PATH) -> Error:
	if _read_only:
		return ERR_FILE_CORRUPT
	var temporary: String = path + ".tmp"
	var file: FileAccess = FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(JSON.stringify(profile, "\t"))
	file.close()
	# Only a readable file may replace the backup.
	if not _read(path).is_empty():
		DirAccess.copy_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(temporary, path)


func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(path)) != OK or not json.data is Dictionary:
		return {}
	var data: Dictionary = json.data
	return ProfileMigrations.migrate(data)


## The best of each mode on each map, and which secrets have been done.
func _record(summary: RunSummary) -> void:
	var all: Dictionary = profile.get_or_add("records", {})
	var record: Dictionary = all.get_or_add("%s/%s" % [summary.mode_id, summary.map_id], {})
	record["runs"] = MetaProgress.number(record, "runs") + 1
	record["best_round"] = maxi(MetaProgress.number(record, "best_round"), summary.round_reached)
	if summary.cleared:
		record["clears"] = MetaProgress.number(record, "clears") + 1
		var fastest: float = record.get("best_seconds", 0.0)
		if fastest <= 0.0 or summary.seconds < fastest:
			record["best_seconds"] = summary.seconds
		record["best_heat"] = maxi(MetaProgress.number(record, "best_heat"), summary.heat)
	var done: Array = profile.get_or_add("quests_done", [])
	for id: StringName in summary.quest_ids:
		if not done.has(String(id)):
			done.append(String(id))


## Puts a ranked run on the local board and sees whether it beats a friend.
func _rank(summary: RunSummary, tracker: AchievementTracker) -> void:
	var record: Dictionary = ScoreCard.record_of(summary, Settings.player_name)
	LeaderboardStore.submit(record)
	var friends: Array = LeaderboardStore.entries(
			LeaderboardStore.FRIENDS, LeaderboardStore.key_of(record))
	if friends.is_empty():
		return
	var leader: Dictionary = friends[0]
	if LeaderboardStore.better(record, leader):
		tracker.add(&"cards_beaten")


## Records a finished match and saves.
func apply_run(summary: RunSummary) -> void:
	# A meal lasts one mission.
	profile["meal"] = ""
	WeaponProgress.apply(profile, summary)
	MetaProgress.apply(profile, summary, Time.get_date_dict_from_system())
	var records: Dictionary = profile.get_or_add("map_best", {})
	var key: String = String(summary.map_id)
	records[key] = maxi(MetaProgress.number(records, key), summary.round_reached)
	profile["run_unseen"] = true
	_record(summary)
	var tracker: AchievementTracker = AchievementTracker.new(profile)
	tracker.apply_run(summary)
	if not summary.replay.is_empty():
		_rank(summary, tracker)
	if summary.cleared and summary.mode_id == &"static_run":
		profile["static_cleared"] = true
	save_profile()


## A weapon's saved build in a slot from 0 to 4.
func build_in(weapon_id: String, slot: int) -> Dictionary:
	var all: Dictionary = profile["builds"]
	var saved: Dictionary = all.get(weapon_id, {})
	return saved.get(str(slot), {})


func selected_slot(weapon_id: String) -> int:
	var selected: Dictionary = profile["selected_builds"]
	var slot: float = selected.get(weapon_id, 0)
	return int(slot)


func save_build(weapon_id: String, slot: int, build: Dictionary) -> void:
	var all: Dictionary = profile["builds"]
	var saved: Dictionary = all.get_or_add(weapon_id, {})
	saved[str(slot)] = build
	var selected: Dictionary = profile["selected_builds"]
	selected[weapon_id] = slot
	save_profile()


## Copies what a match needs out of the profile.
func fill_config(config: MatchConfig) -> void:
	var all: Dictionary = profile["builds"]
	config.saved_builds = all.duplicate(true)
	config.skills = MetaProgress.preset(profile, "skill_presets",
			MetaProgress.selected(profile, "skill_presets")).duplicate()
	config.meal = profile.get("meal", "")
	config.implants = {}
	for id: String in MetaProgress.preset(profile, "loadouts",
			MetaProgress.selected(profile, "loadouts")):
		config.implants[id] = MetaProgress.tier(profile, StringName(id))
	config.unlocked_implants = []
	for implant: CyberwareData in Armoury.implants():
		if implant.unlock_chips == 0 or MetaProgress.tier(profile, implant.id) > 0:
			config.unlocked_implants.append(String(implant.id))
	config.builds = {}
	config.weapon_levels = {}
	for data: WeaponData in Armoury.weapons():
		var weapon_id: String = String(data.id)
		config.builds[weapon_id] = build_in(weapon_id, selected_slot(weapon_id)).duplicate(true)
		config.weapon_levels[weapon_id] = WeaponProgress.level(profile, weapon_id)
