class_name ChunkSpawner
extends Node3D
## Throws pooled debris when parts come off: ballistic arcs with one bounce, no physics.

const LIBRARY: PackedScene = preload("res://assets/models/gore/gore_chunks.glb")
const POOL_SIZE: int = 64
const MAX_SEVERS_PER_FRAME: int = 8
const LIFE_SECONDS: float = 6.0
const SHRINK_SECONDS: float = 0.5
const GRAVITY: float = 14.0
const REST_HEIGHT: float = 0.06
const CHUNKS: Dictionary[StringName, String] = {
	&"head": "Head", &"crown": "Crown", &"jaw": "Jaw", &"upper_arm_l": "Arm",
	&"upper_arm_r": "Arm", &"forearm_l": "Forearm", &"forearm_r": "Forearm",
	&"thigh_l": "Leg", &"thigh_r": "Leg", &"shin_l": "Shin", &"shin_r": "Shin",
	&"plate_helmet": "Scrap", &"plate_chest": "Scrap", &"plate_arm_l": "Scrap",
	&"plate_arm_r": "Scrap",
}

var _meshes: Dictionary[String, Mesh] = {}
var _pool: Array[MeshInstance3D] = []
var _velocity: PackedVector3Array = []
var _spin: PackedVector3Array = []
var _age: PackedFloat32Array = []
var _floor: PackedFloat32Array = []
var _bounced: PackedByteArray = []
var _size: PackedFloat32Array = []
var _next: int = 0
var _severs_this_frame: int = 0
## Cosmetic only, so it need not follow the match seed.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	var library: Node = LIBRARY.instantiate()
	for node: Node in library.find_children("Chunk*", "MeshInstance3D", true, false):
		var instance: MeshInstance3D = node as MeshInstance3D
		_meshes[String(instance.name).trim_prefix("Chunk")] = instance.mesh
	library.free()
	for i: int in POOL_SIZE:
		var chunk: MeshInstance3D = MeshInstance3D.new()
		chunk.visible = false
		chunk.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(chunk)
		_pool.append(chunk)
	_velocity.resize(POOL_SIZE)
	_spin.resize(POOL_SIZE)
	_age.resize(POOL_SIZE)
	_floor.resize(POOL_SIZE)
	_bounced.resize(POOL_SIZE)
	_size.resize(POOL_SIZE)
	Events.part_severed.connect(_on_part_severed)


func _process(delta: float) -> void:
	_severs_this_frame = 0
	for i: int in POOL_SIZE:
		var chunk: MeshInstance3D = _pool[i]
		if not chunk.visible:
			continue
		_age[i] += delta
		if _age[i] >= LIFE_SECONDS:
			chunk.hide()
			continue
		if _age[i] > LIFE_SECONDS - SHRINK_SECONDS:
			chunk.scale = Vector3.ONE * _size[i] * (LIFE_SECONDS - _age[i]) / SHRINK_SECONDS
		if _velocity[i] != Vector3.ZERO:
			_fly(i, chunk, delta)


func active_count() -> int:
	var count: int = 0
	for chunk: MeshInstance3D in _pool:
		if chunk.visible:
			count += 1
	return count


func clear() -> void:
	for chunk: MeshInstance3D in _pool:
		chunk.hide()


func _fly(i: int, chunk: MeshInstance3D, delta: float) -> void:
	_velocity[i] += Vector3.DOWN * GRAVITY * delta
	chunk.position += _velocity[i] * delta
	chunk.rotation += _spin[i] * delta
	if chunk.position.y > _floor[i] + REST_HEIGHT or _velocity[i].y >= 0.0:
		return
	chunk.position.y = _floor[i] + REST_HEIGHT
	if _bounced[i] == 0:
		_bounced[i] = 1
		_velocity[i] *= Vector3(0.5, -0.3, 0.5)
	else:
		_velocity[i] = Vector3.ZERO


func _on_part_severed(_enemy_id: int, part: StringName, hit_position: Vector3,
		direction: Vector3, floor_height: float) -> void:
	if Settings.gore == Settings.Gore.OFF or _severs_this_frame >= MAX_SEVERS_PER_FRAME:
		return
	_severs_this_frame += 1
	var full: bool = Settings.gore == Settings.Gore.FULL
	var chrome: String = "Chrome" if String(part).ends_with("_r") else ""
	var main: String = CHUNKS.get(part, "Shard")
	_throw(main + chrome, hit_position, direction, floor_height, 1.0 if full else 0.7, 1.0)
	if not full:
		return
	for piece: String in ["Shard", "Shard", "Scrap"]:
		_throw(piece + chrome, hit_position, direction, floor_height, 1.0, 1.6)


func _throw(chunk_name: String, at: Vector3, direction: Vector3, floor_height: float,
		size: float, scatter: float) -> void:
	var i: int = _next
	_next = (_next + 1) % POOL_SIZE
	var chunk: MeshInstance3D = _pool[i]
	chunk.mesh = _meshes.get(chunk_name)
	chunk.position = at
	chunk.rotation = Vector3(_rng.randf(), _rng.randf(), _rng.randf()) * TAU
	chunk.scale = Vector3.ONE * size
	chunk.show()
	var spread: Vector3 = Vector3(_rng.randf_range(-1.0, 1.0), 0.0, _rng.randf_range(-1.0, 1.0))
	_velocity[i] = direction * 2.5 + spread * scatter + Vector3.UP * _rng.randf_range(1.5, 3.5)
	_spin[i] = Vector3(_rng.randf_range(-9.0, 9.0), _rng.randf_range(-9.0, 9.0),
			_rng.randf_range(-9.0, 9.0))
	_age[i] = 0.0
	_floor[i] = floor_height
	_bounced[i] = 0
	_size[i] = size
