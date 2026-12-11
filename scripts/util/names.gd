class_name Names
extends RefCounted
## Setting names, read once from setting_names.json. UI and dialogue ask for them by key.

const PATH: String = "res://data/localization/setting_names.json"

static var _names: Dictionary = {}


## The name for a key in the active set. Unknown keys are returned unchanged and reported.
static func lookup(key: StringName) -> String:
	if _names.is_empty():
		var data: Dictionary = load_data()
		_names = data[data["active"]]
	if not _names.has(String(key)):
		push_error("Unknown setting name key: %s" % key)
		return String(key)
	return _names[String(key)]


## Fills placeholders such as {city} or {clinic}.
static func format(text: String) -> String:
	lookup(&"city")
	return text.format(_names)


static func load_data() -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(PATH))
