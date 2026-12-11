class_name ParkourCourse
extends Node3D
## A timed loop over the hub's ledges: touch each checkpoint in order. Its best run is
## saved and replayed as a ghost.

const REACH: float = 1.6
const SAMPLE_SECONDS: float = 0.1

var _points: Array[Marker3D] = []
var _next: int = 0
var _time: float = 0.0
var _trace: PackedVector3Array = []
var _ghost: MeshInstance3D


func _ready() -> void:
	for node: Node in get_children():
		if node is Marker3D:
			_points.append(node as Marker3D)
	var body: CapsuleMesh = CapsuleMesh.new()
	body.radius = 0.3
	body.height = 1.7
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.3, 1.0, 0.9, 0.25)
	body.material = material
	_ghost = MeshInstance3D.new()
	_ghost.mesh = body
	_ghost.hide()
	add_child(_ghost)


func running() -> bool:
	return _next > 0


func best() -> float:
	return ProgressionService.profile.get("parkour_best", 0.0)


func step(player: PlayerSim, delta: float) -> void:
	if _points.size() < 2:
		return
	if running():
		_time += delta
		if int(_time / SAMPLE_SECONDS) >= _trace.size():
			_trace.append(player.global_position)
		_show_ghost()
	if player.global_position.distance_to(_points[_next].global_position) > REACH:
		return
	if _next == 0:
		_time = 0.0
		_trace = PackedVector3Array()
		Events.announced.emit("Rooftop loop: go")
	_next += 1
	if _next >= _points.size():
		_finish()


func _finish() -> void:
	_next = 0
	_ghost.hide()
	var record: float = best()
	if record <= 0.0 or _time < record:
		ProgressionService.profile["parkour_best"] = _time
		var stored: Array = []
		for point: Vector3 in _trace:
			stored.append([point.x, point.y, point.z])
		ProgressionService.profile["parkour_ghost"] = stored
		ProgressionService.save_profile()
		record = _time
	Events.course_timed.emit(_time, record)
	Events.announced.emit("Loop: %.1f s   Best: %.1f s" % [_time, record])


func _axis(point: Array, index: int) -> float:
	var value: float = point[index]
	return value


func _show_ghost() -> void:
	var stored: Array = ProgressionService.profile.get("parkour_ghost", [])
	var index: int = int(_time / SAMPLE_SECONDS)
	_ghost.visible = index < stored.size()
	if _ghost.visible:
		var point: Array = stored[index]
		_ghost.global_position = Vector3(_axis(point, 0), _axis(point, 1), _axis(point, 2)) + Vector3.UP * 0.85
