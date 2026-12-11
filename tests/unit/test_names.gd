extends GutTest
## Borrowed setting names may appear only in the JSON, the docs and CLAUDE.md (CLAUDE.md §10).

const SKIP: PackedStringArray = [
	"res://addons", "res://docs", "res://data/localization", "res://CLAUDE.md",
]
const TEXT_TYPES: PackedStringArray = [
	"gd", "tscn", "tres", "py", "json", "gdshader", "godot", "cfg", "txt", "import", "md",
]


func test_both_sets_have_the_same_keys() -> void:
	var data: Dictionary = Names.load_data()
	var borrowed_set: Dictionary = data["borrowed"]
	var original_set: Dictionary = data["original"]
	var borrowed: Array = borrowed_set.keys()
	var original: Array = original_set.keys()
	borrowed.sort()
	original.sort()
	assert_eq(borrowed, original)


func test_lookup_and_format_use_the_active_set() -> void:
	var data: Dictionary = Names.load_data()
	var active: Dictionary = data[data["active"]]
	var city: String = active["city"]
	assert_eq(Names.lookup(&"city"), city)
	assert_eq(Names.format("To {clinic}"), "To %s" % active["clinic"])


func test_borrowed_terms_appear_nowhere_else() -> void:
	var terms: PackedStringArray = []
	var borrowed: Dictionary = Names.load_data()["borrowed"]
	for value: String in borrowed.values():
		terms.append(value.to_lower())
	var files: PackedStringArray = []
	_collect("res://", files)
	assert_gt(files.size(), 20, "The scan found the project files")
	var hits: PackedStringArray = []
	for path: String in files:
		var text: String = FileAccess.get_file_as_string(path).to_lower()
		for term: String in terms:
			if text.contains(term) or path.to_lower().contains(term.replace(" ", "_")):
				hits.append("%s: %s" % [path, term])
	assert_eq(hits, PackedStringArray())


func _collect(directory: String, files: PackedStringArray) -> void:
	for child: String in DirAccess.get_directories_at(directory):
		var path: String = directory.path_join(child)
		if path not in SKIP and not child.begins_with("."):
			_collect(path, files)
	for file: String in DirAccess.get_files_at(directory):
		var path: String = directory.path_join(file)
		if path not in SKIP and file.get_extension() in TEXT_TYPES:
			files.append(path)
