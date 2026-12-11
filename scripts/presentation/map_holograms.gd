class_name MapHolograms
extends Node3D
## A miniature of every mission over the AV. Locked ones are grey silhouettes.

const SCALE: float = 0.011
const SPACING: float = 1.0
const OPEN: Color = Color(0.1, 0.9, 1.0, 0.45)
const LOCKED: Color = Color(0.35, 0.38, 0.45, 0.3)


func _ready() -> void:
	var maps: Array[MapData] = MissionSelect.all_maps().filter(
			func(map: MapData) -> bool: return not map.footprint.is_empty())
	for i: int in maps.size():
		_build(maps[i], (i - (maps.size() - 1) * 0.5) * SPACING)


func _build(map: MapData, offset: float) -> void:
	var open: bool = MissionSelect.is_unlocked(map, ProgressionService.profile)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = OPEN if open else LOCKED
	var bounds: Rect2 = map.footprint[0]
	for room: Rect2 in map.footprint:
		bounds = bounds.merge(room)
	var model: Node3D = Node3D.new()
	model.name = String(map.id)
	model.position = Vector3(offset, 0.0, 0.0)
	add_child(model)
	for room: Rect2 in map.footprint:
		var box: BoxMesh = BoxMesh.new()
		box.size = Vector3(room.size.x - 1.0, 5.0, room.size.y - 1.0) * SCALE
		var piece: MeshInstance3D = MeshInstance3D.new()
		piece.mesh = box
		piece.material_override = material
		var at: Vector2 = (room.get_center() - bounds.get_center()) * SCALE
		piece.position = Vector3(at.x, 0.0, at.y)
		model.add_child(piece)
	var label: Label3D = Label3D.new()
	label.text = map.display_name if open else "???"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.pixel_size = 0.0016
	label.position = Vector3(0.0, 0.2, 0.0)
	model.add_child(label)
