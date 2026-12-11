class_name LeaderboardStore
extends RefCounted
## Local boards and friends' boards, one file each, ranked as the design sets out.

const RANKED: Array[StringName] = [&"survival", &"static_run", &"boss_rush",
		&"gauntlet_extended"]
const KEPT: int = 20
const LOCAL: String = "local"
const FRIENDS: String = "friends"

## Tests point this elsewhere.
static var folder: String = "user://leaderboards"


## One board per mode, map, ruleset and difficulty; other versions are kept apart.
static func key_of(record: Dictionary) -> String:
	var key: String = "%s/%s/%s/%d" % [record.get("mode", ""), record.get("map", ""),
			"pure" if record.get("pure") == true else "modded", number(record, "difficulty")]
	if str(record.get("version", "")) != version():
		key += " v%s" % record.get("version", "?")
	return key


static func version() -> String:
	return str(ProjectSettings.get_setting("application/config/version", "0.1"))


static func number(record: Dictionary, field: String) -> int:
	var value: Variant = record.get(field)
	if value is int or value is float:
		var found: float = value
		return int(found)
	return 0


## Whether `a` belongs above `b`.
static func better(a: Dictionary, b: Dictionary) -> bool:
	var mode: String = str(a.get("mode", ""))
	if mode == "survival":
		if number(a, "round") != number(b, "round"):
			return number(a, "round") > number(b, "round")
		return number(a, "ticks") < number(b, "ticks")
	if a.get("cleared") != b.get("cleared"):
		return a.get("cleared") == true
	if a.get("cleared") != true:
		return number(a, "round") > number(b, "round")
	if number(a, "ticks") != number(b, "ticks"):
		return number(a, "ticks") < number(b, "ticks")
	if mode == "static_run":
		return number(a, "heat") > number(b, "heat")
	return number(a, "hits") < number(b, "hits")


static func load_boards(which: String) -> Dictionary:
	var path: String = folder.path_join(which + ".json")
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


static func entries(which: String, key: String) -> Array:
	var found: Variant = load_boards(which).get(key, [])
	return found if found is Array else []


## The place taken, counting from 1, or 0 if it did not make the board.
static func submit(record: Dictionary, which: String = LOCAL) -> int:
	var boards: Dictionary = load_boards(which)
	var key: String = key_of(record)
	var board: Array = boards.get(key, [])
	var place: int = 0
	while place < board.size():
		var listed: Dictionary = board[place]
		if better(record, listed):
			break
		# The same card twice is one entry.
		if listed.get("id") == record.get("id"):
			return place + 1
		place += 1
	if place >= KEPT:
		return 0
	board.insert(place, record)
	boards[key] = board.slice(0, KEPT)
	_save(which, boards)
	return place + 1


## Marks a friend's entry as checked.
static func mark(which: String, id: String, verified: bool) -> void:
	var boards: Dictionary = load_boards(which)
	for key: String in boards:
		for entry: Dictionary in boards[key]:
			if entry.get("id") == id:
				entry["verified"] = verified
	_save(which, boards)


static func _save(which: String, boards: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	var file: FileAccess = FileAccess.open(folder.path_join(which + ".json"), FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(boards))
