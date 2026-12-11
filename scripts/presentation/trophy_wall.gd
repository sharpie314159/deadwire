class_name TrophyWall
extends Node3D
## A board of plaques, one per achievement; the earned ones are lit.

const COLUMNS: int = 13
const SPACING: float = 0.17
const COLOURS: Array[Color] = [
	Color(0.8, 0.5, 0.2), Color(0.75, 0.8, 0.85), Color(1.0, 0.8, 0.25), Color(1.0, 0.18, 0.84)]


func _ready() -> void:
	var done: Dictionary = ProgressionService.profile.get("achievements", {})
	var plate: BoxMesh = BoxMesh.new()
	plate.size = Vector3(0.13, 0.13, 0.03)
	var materials: Dictionary[int, StandardMaterial3D] = {}
	var index: int = 0
	for data: AchievementData in AchievementTracker.all():
		var kind: int = data.tier if done.has(String(data.id)) else -1
		if not materials.has(kind):
			var material: StandardMaterial3D = StandardMaterial3D.new()
			material.albedo_color = Color(0.08, 0.09, 0.12) if kind < 0 else COLOURS[kind]
			material.emission_enabled = kind >= 0
			material.emission = material.albedo_color
			materials[kind] = material
		var plaque: MeshInstance3D = MeshInstance3D.new()
		plaque.mesh = plate
		plaque.material_override = materials[kind]
		plaque.position = Vector3(
				(index % COLUMNS - (COLUMNS - 1) / 2.0) * SPACING,
				2.9 - floorf(float(index) / COLUMNS) * SPACING, 0.0)
		add_child(plaque)
		index += 1
