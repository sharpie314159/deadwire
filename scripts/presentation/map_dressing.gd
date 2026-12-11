class_name MapDressing
extends Node3D
## Covers a map's grey-box colliders with the modular kit and adds the weather: wet
## floors, reflections under the lamps and rain. Collision is never touched.

const KIT: Dictionary[StringName, PackedScene] = {
	&"floor": preload("res://assets/models/modular/modular_floor.glb"),
	&"wall": preload("res://assets/models/modular/modular_wall.glb"),
	&"ledge": preload("res://assets/models/modular/modular_ledge.glb"),
	&"vault_block": preload("res://assets/models/modular/modular_vault_block.glb"),
}
const FRAME: PackedScene = preload("res://assets/models/props/prop_barricade_frame.glb")
const PLANK: PackedScene = preload("res://assets/models/props/prop_barricade_plank.glb")
const WET: Material = preload("res://assets/materials/mat_wet.tres")
## Sizes the kit pieces were modelled at.
const TILE: float = 2.0
const WALL_HEIGHT: float = 3.5
const LEDGE_HEIGHT: float = 1.4
const RAIN_HEIGHT: float = 9.0

@export var map: GameMap
@export var environment: WorldEnvironment
## Indoors it stays dry.
@export var rainy: bool = true

var _placed: Dictionary[StringName, Array] = {}
var _rain: GPUParticles3D


func _ready() -> void:
	for node: Node in map.find_children("*", "StaticBody3D", true, false):
		_dress_body(node as StaticBody3D)
	for piece: StringName in _placed:
		_build_batch(piece)
	for node: Node in map.interactables():
		if node is Barricade:
			_dress_barricade(node as Barricade)
		else:
			StationDressing.dress(node as Interactable, map)
	for node: Node in map.find_children("Lamp*", "MeshInstance3D", true, false):
		_light_lamp(node as MeshInstance3D)
	_add_floor_glows()
	_rain = _build_rain()
	add_child(_rain)
	_rain.visible = rainy
	_rain.emitting = rainy
	Settings.changed.connect(_apply_quality)
	_apply_quality()


func _process(_delta: float) -> void:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera != null:
		_rain.global_position = camera.global_position + Vector3.UP * RAIN_HEIGHT * 0.5


func _dress_body(body: StaticBody3D) -> void:
	var collision: CollisionShape3D = body.get_node_or_null("Collision") as CollisionShape3D
	var grey: MeshInstance3D = body.get_node_or_null("Mesh") as MeshInstance3D
	if collision == null or grey == null or not collision.shape is BoxShape3D:
		return
	var size: Vector3 = (collision.shape as BoxShape3D).size
	var centre: Vector3 = body.global_position
	var low: Vector3 = centre - size * 0.5
	var thin: float = minf(size.x, size.z)
	if size.y <= 0.6 and thin > 0.7 and centre.y < 0.0:
		_dress_floor(low, size)
	elif thin <= 0.6:
		_dress_wall(low, size)
	else:
		var piece: StringName = &"ledge" if size.y > 1.2 else &"vault_block"
		var native: Vector3 = Vector3(TILE, LEDGE_HEIGHT, TILE) if piece == &"ledge" \
				else Vector3(TILE, 1.0, 1.0)
		var along_x: bool = size.x >= size.z
		var basis_to: Basis = Basis.IDENTITY if along_x else Basis(Vector3.UP, PI / 2.0)
		var wide: float = size.x if along_x else size.z
		var deep: float = size.z if along_x else size.x
		var corner: Vector3 = low + (Vector3(0, 0, size.z) if along_x else Vector3(size.x, 0, size.z))
		_place(piece, basis_to, Vector3(wide / native.x, size.y / native.y, deep / native.z), corner)
	grey.hide()


## Tiles the top face.
func _dress_floor(low: Vector3, size: Vector3) -> void:
	var across: int = maxi(roundi(size.x / TILE), 1)
	var deep: int = maxi(roundi(size.z / TILE), 1)
	var tile: Vector3 = Vector3(size.x / across, 1.0, size.z / deep)
	for x: int in across:
		for z: int in deep:
			var corner: Vector3 = Vector3(
					low.x + x * tile.x, low.y + size.y, low.z + (z + 1) * tile.z)
			_place(&"floor", Basis.IDENTITY, Vector3(tile.x / TILE, 1.0, tile.z / TILE), corner)


## Panels on both long faces, and a cap on each end.
func _dress_wall(low: Vector3, size: Vector3) -> void:
	var along_x: bool = size.x >= size.z
	var length: float = size.x if along_x else size.z
	var thickness: float = size.z if along_x else size.x
	var count: int = maxi(roundi(length / TILE), 1)
	var step: float = length / count
	var scale_by: Vector3 = Vector3(step / TILE, size.y / WALL_HEIGHT, 1.0)
	var centre: Vector3 = low + Vector3(size.x * 0.5, 0.0, size.z * 0.5)
	_occlude(centre + Vector3.UP * size.y * 0.5, size)
	var run: Vector3 = Vector3.RIGHT if along_x else Vector3.BACK
	var out: Vector3 = Vector3.BACK if along_x else Vector3.RIGHT
	for face: float in [1.0, -1.0]:
		# The panel's front is its local +Z, and it runs along its local +X.
		var normal: Vector3 = out * face
		var right: Vector3 = Vector3.UP.cross(normal)
		var turned: Basis = Basis(right, Vector3.UP, normal)
		for i: int in count:
			var at: Vector3 = centre + run * (-length * 0.5 + (i + 0.5) * step)
			var corner: Vector3 = at - right * step * 0.5 + normal * thickness * 0.5
			_place(&"wall", turned, scale_by, corner)


## Walls hide what is behind them from the renderer.
func _occlude(centre: Vector3, size: Vector3) -> void:
	var box: BoxOccluder3D = BoxOccluder3D.new()
	box.size = size
	var occluder: OccluderInstance3D = OccluderInstance3D.new()
	occluder.occluder = box
	add_child(occluder)
	occluder.global_position = centre


## `scale_by` applies along the piece's own axes.
func _place(piece: StringName, turned: Basis, scale_by: Vector3, at: Vector3) -> void:
	if not _placed.has(piece):
		_placed[piece] = []
	_placed[piece].append(Transform3D(turned * Basis.from_scale(scale_by), at))


func _build_batch(piece: StringName) -> void:
	var batch: MultiMesh = MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = _mesh_of(KIT[piece])
	var places: Array = _placed[piece]
	batch.instance_count = places.size()
	for i: int in places.size():
		var place: Transform3D = places[i]
		batch.set_instance_transform(i, place)
	var instance: MultiMeshInstance3D = MultiMeshInstance3D.new()
	instance.name = "Kit_%s" % piece
	instance.multimesh = batch
	if piece == &"floor":
		instance.material_override = WET
	add_child(instance)


static func _mesh_of(scene: PackedScene) -> Mesh:
	var root_node: Node = scene.instantiate()
	var found: Array[Node] = root_node.find_children("*", "MeshInstance3D", true, false)
	var mesh: Mesh = (found[0] as MeshInstance3D).mesh
	root_node.free()
	return mesh


func _dress_barricade(barricade: Barricade) -> void:
	var frame: Node3D = FRAME.instantiate()
	add_child(frame)
	frame.global_transform = barricade.global_transform
	var planks: Node = barricade.get_node_or_null("Planks")
	if planks == null:
		return
	var mesh: Mesh = _mesh_of(PLANK)
	var tilts: Array[float] = [3.0, -4.0, 1.5, -2.0, 4.0]
	for i: int in planks.get_child_count():
		var plank: MeshInstance3D = planks.get_child(i) as MeshInstance3D
		plank.mesh = mesh
		# Nailed on in a hurry.
		plank.rotation.z = deg_to_rad(tilts[i % tilts.size()])


## A warm light at each lamp and its smeared reflection on the wet floor.
func _light_lamp(lamp: MeshInstance3D) -> void:
	var light: OmniLight3D = OmniLight3D.new()
	light.light_color = Color(1.0, 0.65, 0.19)
	light.light_energy = 1.6
	light.omni_range = 6.5
	add_child(light)
	# A lamp's +Z points into the room it lights.
	light.global_position = lamp.global_position + lamp.global_basis.z * 0.6


## Magenta and cyan, alternating across every floor.
func _add_floor_glows() -> void:
	var index: int = 0
	for node: Node in map.find_children("Floor*", "StaticBody3D", true, false):
		var body: StaticBody3D = node as StaticBody3D
		var size: Vector3 = ((body.get_node("Collision") as CollisionShape3D).shape as BoxShape3D).size
		var corner: Vector3 = Vector3(size.x * 0.3, 0.0, size.z * 0.3)
		var at: Vector3 = body.global_position + Vector3.UP * 3.0
		if index % 2 == 0:
			_add_glow(at + corner, Color(1.0, 0.17, 0.84), 0.9)
		else:
			_add_glow(at - corner, Color(0.09, 0.9, 1.0), 0.8)
		_add_glow(at + Vector3(-corner.x, 0.0, corner.z), Color(0.35, 0.45, 1.0), 0.6)
		index += 1


## Neon spill from signs out of sight.
func _add_glow(at: Vector3, colour: Color, energy: float) -> void:
	var light: OmniLight3D = OmniLight3D.new()
	light.light_color = colour
	light.light_energy = energy
	light.omni_range = 9.0
	add_child(light)
	light.position = at


func _build_rain() -> GPUParticles3D:
	var drop: StandardMaterial3D = StandardMaterial3D.new()
	drop.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drop.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	drop.albedo_color = Color(0.55, 0.7, 0.95, 0.2)
	# Drops right at the lens would show as thick bars.
	drop.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	drop.distance_fade_min_distance = 0.8
	drop.distance_fade_max_distance = 3.0
	var streak: BoxMesh = BoxMesh.new()
	streak.size = Vector3(0.006, 0.32, 0.006)
	streak.material = drop
	var fall: ParticleProcessMaterial = ParticleProcessMaterial.new()
	fall.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	fall.emission_box_extents = Vector3(11.0, 0.5, 11.0)
	fall.direction = Vector3.DOWN
	fall.spread = 2.0
	fall.initial_velocity_min = 11.0
	fall.initial_velocity_max = 13.0
	fall.gravity = Vector3.ZERO
	var rain: GPUParticles3D = GPUParticles3D.new()
	rain.process_material = fall
	rain.draw_pass_1 = streak
	rain.lifetime = 0.8
	rain.preprocess = 0.8
	rain.local_coords = false
	rain.visibility_aabb = AABB(Vector3(-14, -14, -14), Vector3(28, 28, 28))
	return rain


func _apply_quality() -> void:
	var drops: Array[int] = [300, 900, 1800]
	_rain.amount = drops[Settings.quality]
	if environment != null:
		environment.environment.ssr_enabled = Settings.quality == Settings.Quality.HIGH


## The anomaly: the ambient light drops until the next round.
func set_blackout(dark: bool) -> void:
	environment.environment.ambient_light_energy = 0.12 if dark else 0.8
