extends GutTest

const PATH: String = "user://test_profile.json"
const Service: GDScript = preload("res://scripts/meta/progression_service.gd")


func before_each() -> void:
	_clean()


func after_all() -> void:
	_clean()


func test_new_profile_is_versioned() -> void:
	var service: Node = _service()
	service.call("load_profile", PATH)
	var version: int = _profile(service)["schema_version"]
	assert_eq(version, ProfileMigrations.SCHEMA_VERSION)


func test_save_round_trip_keeps_a_backup() -> void:
	var service: Node = _service()
	_profile(service)["unlocked_cosmetics"] = ["first"]
	assert_eq(_save(service), OK)
	_profile(service)["unlocked_cosmetics"] = ["second"]
	assert_eq(_save(service), OK)
	assert_false(FileAccess.file_exists(PATH + ".tmp"))
	var loaded: Node = _service()
	loaded.call("load_profile", PATH)
	assert_eq(_cosmetics(loaded), ["second"])
	_write(PATH, "{ broken")
	loaded.call("load_profile", PATH)
	assert_eq(_cosmetics(loaded), ["first"])


func test_unreadable_profile_is_never_overwritten() -> void:
	var newer: String = '{"schema_version": 999}'
	_write(PATH, newer)
	var service: Node = _service()
	service.call("load_profile", PATH)
	assert_eq(_save(service), ERR_FILE_CORRUPT)
	assert_eq(FileAccess.get_file_as_string(PATH), newer)
	assert_push_warning("will not be overwritten")


func _service() -> Node:
	var service: Node = Service.new()
	autofree(service)
	return service


func _save(service: Node) -> Error:
	return service.call("save_profile", PATH)


func _cosmetics(service: Node) -> Array:
	return _profile(service)["unlocked_cosmetics"]


func _profile(service: Node) -> Dictionary:
	return service.get("profile")


func _write(path: String, text: String) -> void:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _clean() -> void:
	for suffix: String in ["", ".bak", ".tmp"]:
		DirAccess.remove_absolute(PATH + suffix)
