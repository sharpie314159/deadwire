class_name LobView
extends Node3D
## Globs in the air and the puddles they leave. Only listens.

const COLOUR: Color = Color(0.49, 1.0, 0.5)

var _globs: Array[MeshInstance3D] = []
var _velocity: PackedVector3Array = []
var _puddles: Array[MeshInstance3D] = []
var _left: PackedFloat32Array = []


func bind(system: LobSystem) -> void:
	_velocity.resize(LobSystem.POOL_SIZE)
	_left.resize(LobSystem.POOL_SIZE)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(COLOUR, 0.55)
	var ball: SphereMesh = SphereMesh.new()
	ball.radius = 0.18
	ball.height = 0.36
	ball.radial_segments = 6
	ball.rings = 3
	var disc: CylinderMesh = CylinderMesh.new()
	disc.top_radius = 1.0
	disc.bottom_radius = 1.0
	disc.height = 0.03
	disc.radial_segments = 16
	for i: int in LobSystem.POOL_SIZE:
		_globs.append(_piece(ball, material))
		_puddles.append(_piece(disc, material))
	system.thrown.connect(_on_thrown)
	system.landed.connect(_on_landed)


func _piece(mesh: Mesh, material: Material) -> MeshInstance3D:
	var node: MeshInstance3D = MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.hide()
	add_child(node)
	return node


func _on_thrown(slot: int, from: Vector3, velocity: Vector3) -> void:
	_globs[slot].position = from
	_velocity[slot] = velocity
	_globs[slot].show()
	Events.sounded.emit("Spit", from)


func _on_landed(slot: int, at: Vector3, radius: float, seconds: float) -> void:
	_globs[slot].hide()
	_puddles[slot].position = at + Vector3.UP * 0.03
	_puddles[slot].scale = Vector3(radius, 1.0, radius)
	_puddles[slot].show()
	_left[slot] = seconds


func _process(delta: float) -> void:
	for i: int in _globs.size():
		if _globs[i].visible:
			var velocity: Vector3 = _velocity[i]
			velocity.y -= LobSystem.GRAVITY * delta
			_velocity[i] = velocity
			_globs[i].position += velocity * delta
		if _left[i] > 0.0:
			_left[i] -= delta
			_puddles[i].visible = _left[i] > 0.0
