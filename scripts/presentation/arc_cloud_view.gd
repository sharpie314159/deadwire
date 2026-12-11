class_name ArcCloudView
extends Node3D
## Draws arc clouds as flickering shells of sparks. Only listens.

@export var system: ArcCloudSystem

var _clouds: Array[MeshInstance3D] = []
var _left: PackedFloat32Array = []


func _ready() -> void:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = Color(0.7, 0.9, 1.0, 0.18)
	var ball: SphereMesh = SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 10
	ball.rings = 5
	ball.material = material
	for i: int in ArcCloudSystem.POOL_SIZE:
		var cloud: MeshInstance3D = MeshInstance3D.new()
		cloud.mesh = ball
		cloud.hide()
		var light: OmniLight3D = OmniLight3D.new()
		light.light_color = Color(0.6, 0.85, 1.0)
		cloud.add_child(light)
		add_child(cloud)
		_clouds.append(cloud)
	_left.resize(ArcCloudSystem.POOL_SIZE)
	system.appeared.connect(_on_appeared)


func _process(delta: float) -> void:
	for slot: int in _clouds.size():
		if _left[slot] <= 0.0:
			continue
		_left[slot] -= delta
		var cloud: MeshInstance3D = _clouds[slot]
		cloud.visible = _left[slot] > 0.0
		cloud.rotation.y += delta * 3.0
		(cloud.get_child(0) as OmniLight3D).light_energy = randf_range(0.4, 2.5)


func _on_appeared(slot: int, at: Vector3, radius: float, seconds: float) -> void:
	_clouds[slot].global_position = at + Vector3.UP * 0.6
	_clouds[slot].scale = Vector3(radius, radius * 0.6, radius)
	(_clouds[slot].get_child(0) as OmniLight3D).omni_range = 2.0
	_left[slot] = seconds
	_clouds[slot].show()
