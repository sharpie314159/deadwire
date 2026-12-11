class_name GhostTrace
extends MeshInstance3D
## A best run replayed as a faint figure. Feed it positions while recording.

const SAMPLE_SECONDS: float = 0.1

var _recording: PackedVector3Array = []
var _best: PackedVector3Array = []


func _ready() -> void:
	var body: CapsuleMesh = CapsuleMesh.new()
	body.radius = 0.3
	body.height = 1.7
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.3, 1.0, 0.9, 0.25)
	body.material = material
	mesh = body
	top_level = true
	hide()


func begin() -> void:
	_recording = PackedVector3Array()


## `seconds` into the current run, with the runner at `at`.
func sample(seconds: float, at: Vector3) -> void:
	var index: int = int(seconds / SAMPLE_SECONDS)
	if index >= _recording.size():
		_recording.append(at)
	visible = index < _best.size()
	if visible:
		global_position = _best[index] + Vector3.UP * 0.85


## Ends the run; `record` keeps it as the one to chase.
func finish(record: bool) -> void:
	if record:
		_best = _recording.duplicate()
	hide()


func has_best() -> bool:
	return not _best.is_empty()
