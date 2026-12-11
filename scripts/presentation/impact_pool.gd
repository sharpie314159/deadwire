class_name ImpactPool
extends Node3D
## Pre-built shot effects: sparks, bullet marks and tracers. The oldest is reused first.

const SPARKS: int = 32
const MARKS: int = 64
const TRACERS: int = 24
const SPARK_SECONDS: float = 0.15
const TRACER_SECONDS: float = 0.05
## Shots shorter than this draw no tracer.
const TRACER_MINIMUM: float = 1.5

var _player: PlayerSim
var _view_model: ViewModel
var _sparks: Array[MeshInstance3D] = []
var _marks: Array[MeshInstance3D] = []
var _tracers: Array[MeshInstance3D] = []
var _spark_left: PackedFloat32Array = []
var _tracer_left: PackedFloat32Array = []
var _next_spark: int = 0
var _next_mark: int = 0
var _next_tracer: int = 0
var _wall_spark: StandardMaterial3D
var _flesh_spark: StandardMaterial3D


func _ready() -> void:
	_wall_spark = _flat(Color(1.0, 0.95, 0.48))
	_flesh_spark = _flat(Color(0.1, 0.9, 1.0))
	var spark: BoxMesh = BoxMesh.new()
	spark.size = Vector3.ONE * 0.06
	var mark: QuadMesh = QuadMesh.new()
	mark.size = Vector2.ONE * 0.09
	mark.material = _flat(Color(0.02, 0.02, 0.03))
	var tracer: BoxMesh = BoxMesh.new()
	tracer.size = Vector3(0.012, 0.012, 1.0)
	tracer.material = _flat(Color(1.0, 0.85, 0.5))
	_fill(_sparks, SPARKS, spark)
	_fill(_marks, MARKS, mark)
	_fill(_tracers, TRACERS, tracer)
	_spark_left.resize(SPARKS)
	_tracer_left.resize(TRACERS)
	Events.weapon_fired.connect(_on_weapon_fired)


func bind(player: PlayerSim, view_model: ViewModel) -> void:
	_player = player
	_view_model = view_model


func _process(delta: float) -> void:
	_age(_sparks, _spark_left, delta)
	_age(_tracers, _tracer_left, delta)


func _age(pool: Array[MeshInstance3D], left: PackedFloat32Array, delta: float) -> void:
	for i: int in pool.size():
		if pool[i].visible:
			left[i] -= delta
			pool[i].visible = left[i] > 0.0


func _flat(colour: Color) -> StandardMaterial3D:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = colour
	return material


func _fill(pool: Array[MeshInstance3D], count: int, mesh: Mesh) -> void:
	for i: int in count:
		var instance: MeshInstance3D = MeshInstance3D.new()
		instance.mesh = mesh
		instance.visible = false
		instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		instance.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(instance)
		pool.append(instance)


func _on_weapon_fired(player_id: int, _weapon: StringName, end: Vector3, normal: Vector3,
		on_flesh: bool) -> void:
	if _player != null and player_id == _player.net_id:
		_draw_tracer(_view_model.muzzle_position(), end)
	if normal.is_zero_approx():
		return
	var spark: MeshInstance3D = _sparks[_next_spark]
	spark.position = end
	spark.material_override = _flesh_spark if on_flesh else _wall_spark
	spark.visible = true
	_spark_left[_next_spark] = SPARK_SECONDS
	_next_spark = (_next_spark + 1) % SPARKS
	# Marks stay on the world only: enemies move.
	if on_flesh:
		return
	var mark: MeshInstance3D = _marks[_next_mark]
	var up: Vector3 = Vector3.RIGHT if absf(normal.y) > 0.9 else Vector3.UP
	mark.basis = Basis.looking_at(-normal, up)
	mark.position = end + normal * 0.004
	mark.visible = true
	_next_mark = (_next_mark + 1) % MARKS


func _draw_tracer(from: Vector3, to: Vector3) -> void:
	var length: float = from.distance_to(to)
	if length < TRACER_MINIMUM:
		return
	var tracer: MeshInstance3D = _tracers[_next_tracer]
	var direction: Vector3 = (to - from) / length
	var up: Vector3 = Vector3.RIGHT if absf(direction.y) > 0.9 else Vector3.UP
	# Stretched along its own length.
	tracer.basis = Basis.looking_at(direction, up).scaled_local(Vector3(1.0, 1.0, length))
	tracer.position = from.lerp(to, 0.5)
	tracer.visible = true
	_tracer_left[_next_tracer] = TRACER_SECONDS
	_next_tracer = (_next_tracer + 1) % TRACERS
