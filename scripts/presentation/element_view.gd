class_name ElementView
extends Node3D
## Shows elemental bursts and reactions as short-lived coloured spheres. Only listens.

const POOL_SIZE: int = 8
const SECONDS: float = 0.5
const REACTION_RADIUS: float = 2.5
const REACTION_COLOURS: Dictionary[StringName, Color] = {
	&"conduct": Color(0.9, 0.95, 0.5), &"steam": Color(0.8, 0.8, 0.8),
	&"shatter": Color(0.6, 0.85, 1.0), &"firestorm": Color(1.0, 0.5, 0.15),
	&"magnet_storm": Color(0.7, 0.5, 1.0),
}

@export var system: ElementSystem

var _puffs: Array[MeshInstance3D] = []
var _left: PackedFloat32Array = []
var _radius: PackedFloat32Array = []
var _next: int = 0


func _ready() -> void:
	var ball: SphereMesh = SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 10
	ball.rings = 5
	for i: int in POOL_SIZE:
		var puff: MeshInstance3D = MeshInstance3D.new()
		puff.mesh = ball
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		puff.material_override = material
		puff.hide()
		add_child(puff)
		_puffs.append(puff)
	_left.resize(POOL_SIZE)
	_radius.resize(POOL_SIZE)
	system.burst.connect(func(subtype: ElementSubtypeData, at: Vector3, radius: float) -> void:
		_show(at, radius, subtype.element.colour))
	system.reacted.connect(func(reaction: StringName, at: Vector3) -> void:
		var colour: Color = REACTION_COLOURS.get(reaction, Color.WHITE)
		_show(at + Vector3.UP, REACTION_RADIUS, colour))


func _process(delta: float) -> void:
	for i: int in POOL_SIZE:
		if _left[i] <= 0.0:
			continue
		_left[i] -= delta
		var life: float = clampf(_left[i] / SECONDS, 0.0, 1.0)
		_puffs[i].visible = life > 0.0
		_puffs[i].scale = Vector3.ONE * _radius[i] * (1.0 - life * 0.6)
		(_puffs[i].material_override as StandardMaterial3D).albedo_color.a = life * 0.35


func _show(at: Vector3, radius: float, colour: Color) -> void:
	var puff: MeshInstance3D = _puffs[_next]
	puff.global_position = at
	(puff.material_override as StandardMaterial3D).albedo_color = colour
	_left[_next] = SECONDS
	_radius[_next] = radius
	_next = (_next + 1) % POOL_SIZE
