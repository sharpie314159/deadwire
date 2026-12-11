class_name PowerUpView
extends Node3D
## Spinning, labelled pickups for the drops lying on the floor. Only listens.

const COLOURS: Array[Color] = [
	Color(0.09, 0.9, 1.0), Color(1.0, 0.18, 0.25), Color(1.0, 0.97, 0.69),
	Color(1.0, 0.65, 0.19), Color(0.49, 1.0, 0.78),
]
const HEIGHT: float = 0.9

@export var system: PowerUpSystem

var _pickups: Array[Node3D] = []
var _time: float = 0.0


func _ready() -> void:
	for i: int in PowerUpSystem.POOL_SIZE:
		var pickup: Node3D = Node3D.new()
		var mesh: MeshInstance3D = MeshInstance3D.new()
		var gem: SphereMesh = SphereMesh.new()
		gem.radius = 0.2
		gem.height = 0.5
		gem.radial_segments = 4
		gem.rings = 1
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.emission_enabled = true
		material.emission_energy_multiplier = 2.5
		gem.material = material
		mesh.mesh = gem
		pickup.add_child(mesh)
		var light: OmniLight3D = OmniLight3D.new()
		light.omni_range = 3.0
		pickup.add_child(light)
		var label: Label3D = Label3D.new()
		label.position.y = 0.5
		label.pixel_size = 0.004
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		pickup.add_child(label)
		pickup.hide()
		add_child(pickup)
		_pickups.append(pickup)
	system.dropped.connect(_on_dropped)
	system.removed.connect(func(slot: int) -> void: _pickups[slot].hide())


func _process(delta: float) -> void:
	_time += delta
	for pickup: Node3D in _pickups:
		if pickup.visible:
			var mesh: Node3D = pickup.get_child(0)
			mesh.rotation.y = _time * 2.5
			mesh.position.y = sin(_time * 3.0) * 0.08


func _on_dropped(slot: int, kind: PowerUpSystem.Kind, at: Vector3) -> void:
	var pickup: Node3D = _pickups[slot]
	pickup.global_position = at + Vector3.UP * HEIGHT
	var gem: SphereMesh = (pickup.get_child(0) as MeshInstance3D).mesh
	var material: StandardMaterial3D = gem.material
	material.albedo_color = COLOURS[kind]
	material.emission = COLOURS[kind]
	(pickup.get_child(1) as OmniLight3D).light_color = COLOURS[kind]
	(pickup.get_child(2) as Label3D).text = PowerUpSystem.NAMES[kind]
	pickup.show()
