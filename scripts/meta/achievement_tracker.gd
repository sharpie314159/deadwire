class_name AchievementTracker
extends RefCounted
## Counts toward achievements and unlocks them into a profile. Stats named `best_*` keep
## their highest value; a few are read from the rest of the profile; the others add up.

signal unlocked(achievement: AchievementData)

const FOLDER: String = "res://data/achievements"

var profile: Dictionary

static var _all: Array[AchievementData] = []


func _init(target: Dictionary) -> void:
	profile = target
	profile.get_or_add("feats", {})
	profile.get_or_add("achievements", {})


static func all() -> Array[AchievementData]:
	if _all.is_empty():
		for file: String in ResourceLoader.list_directory(FOLDER):
			if file.ends_with(".tres"):
				_all.append(load(FOLDER.path_join(file)) as AchievementData)
		_all.sort_custom(func(a: AchievementData, b: AchievementData) -> bool:
			return a.order < b.order)
	return _all


func is_unlocked(id: StringName) -> bool:
	var done: Dictionary = profile["achievements"]
	return done.has(String(id))


func add(stat: StringName, amount: int = 1) -> void:
	var feats: Dictionary = profile["feats"]
	feats[String(stat)] = MetaProgress.number(feats, String(stat)) + amount
	_check(stat)


## Raises a record; lower values are ignored.
func best(stat: StringName, amount: int) -> void:
	var feats: Dictionary = profile["feats"]
	if amount > MetaProgress.number(feats, String(stat)):
		feats[String(stat)] = amount
		_check(stat)


func value(stat: StringName) -> int:
	match stat:
		&"level":
			return MetaProgress.level(profile)
		&"prestige":
			return MetaProgress.number(profile, "prestige")
		&"figurines":
			var cats: Array = profile.get("figurines", [])
			return cats.size()
		&"arcade_best":
			return MetaProgress.number(profile, "arcade_best")
		&"skills_unlocked":
			var nodes: Array = profile.get("skills", [])
			return nodes.size()
		&"implants_owned":
			var owned: Dictionary = profile.get("implants", {})
			return owned.size()
		&"built_weapons":
			var builds: Dictionary = profile.get("builds", {})
			return builds.size()
		&"weapon_level":
			var highest: int = 0
			for data: WeaponData in Armoury.weapons():
				highest = maxi(highest, WeaponProgress.level(profile, String(data.id)))
			return highest
	var feats: Dictionary = profile.get("feats", {})
	return MetaProgress.number(feats, String(stat))


## Checks everything, for the stats that change outside a match.
func refresh() -> void:
	for data: AchievementData in all():
		_try(data)


## What a finished match adds.
func apply_run(summary: RunSummary) -> void:
	add(&"matches")
	best(StringName("round_%s" % summary.map_id), summary.round_reached)
	for id: StringName in summary.quest_ids:
		add(StringName("quest_%s" % id))
	if summary.cleared:
		add(StringName("clears_%s" % summary.mode_id))
		best(&"best_heat", summary.heat)
		if summary.pure:
			add(&"pure_clears")
		if summary.difficulty >= 2:
			add(&"hard_clears")
	refresh()


func _check(stat: StringName) -> void:
	for data: AchievementData in all():
		if data.stat == stat:
			_try(data)


func _try(data: AchievementData) -> void:
	if is_unlocked(data.id) or value(data.stat) < data.goal:
		return
	var done: Dictionary = profile["achievements"]
	done[String(data.id)] = Time.get_date_string_from_system()
	if not data.reward.is_empty():
		var cosmetics: Array = profile.get_or_add("unlocked_cosmetics", [])
		if not cosmetics.has(String(data.reward)):
			cosmetics.append(String(data.reward))
	unlocked.emit(data)
