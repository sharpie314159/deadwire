extends Node
## Loads scenes on a background thread. One request at a time.

signal scene_loaded(scene: PackedScene)
signal load_failed(path: String)

var _path: String = ""


func _ready() -> void:
	set_process(false)


func is_loading() -> bool:
	return not _path.is_empty()


## Returns false if a load is already running or the request is rejected.
func request(path: String) -> bool:
	if is_loading() or ResourceLoader.load_threaded_request(path, "PackedScene") != OK:
		return false
	_path = path
	set_process(true)
	return true


func _process(_delta: float) -> void:
	var status: ResourceLoader.ThreadLoadStatus = ResourceLoader.load_threaded_get_status(_path)
	if status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		return
	var path: String = _path
	_path = ""
	set_process(false)
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		scene_loaded.emit(ResourceLoader.load_threaded_get(path) as PackedScene)
	else:
		load_failed.emit(path)
