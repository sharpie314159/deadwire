extends GutTest
## Architecture rule: devices are read only in scripts/input/.


func test_only_the_input_folder_reads_input() -> void:
	var pattern: RegEx = RegEx.create_from_string("\\bInput\\.")
	var hits: PackedStringArray = []
	_scan("res://scripts", pattern, hits)
	assert_eq(hits, PackedStringArray())


func _scan(directory: String, pattern: RegEx, hits: PackedStringArray) -> void:
	if directory == "res://scripts/input":
		return
	for child: String in DirAccess.get_directories_at(directory):
		_scan(directory.path_join(child), pattern, hits)
	for file: String in DirAccess.get_files_at(directory):
		var path: String = directory.path_join(file)
		if file.ends_with(".gd") and pattern.search(FileAccess.get_file_as_string(path)):
			hits.append(path)
