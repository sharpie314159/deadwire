class_name Flood
extends Node3D
## Water that creeps up the low ground each round: it slows whoever wades and carries
## any electric hazard to them.

## Floor areas that flood, as x, z, width and depth.
@export var areas: Array[Rect2] = []
@export var rise_per_round: float = 0.06
@export var deepest: float = 0.45
## Rounds before the water shows.
@export var first_round: int = 3

const SLOW: float = -0.25
const WADING: float = 0.15
const SHOCK: float = 15.0

var depth: float = 0.0

var _sheets: Array[MeshInstance3D] = []


func _ready() -> void:
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.1, 0.35, 0.6, 0.4)
	for area: Rect2 in areas:
		var plane: PlaneMesh = PlaneMesh.new()
		plane.size = area.size
		var sheet: MeshInstance3D = MeshInstance3D.new()
		sheet.mesh = plane
		sheet.material_override = material
		sheet.position = Vector3(area.get_center().x, 0.0, area.get_center().y)
		sheet.hide()
		add_child(sheet)
		_sheets.append(sheet)
	Events.round_started.connect(set_round)


func set_round(round_number: int) -> void:
	depth = clampf((round_number - first_round + 1) * rise_per_round, 0.0, deepest)
	for sheet: MeshInstance3D in _sheets:
		sheet.visible = depth > 0.0
		sheet.position.y = depth


func is_wading(player: PlayerSim) -> bool:
	if depth < WADING or player.global_position.y > depth:
		return false
	var at: Vector2 = Vector2(player.global_position.x, player.global_position.z)
	return areas.any(func(area: Rect2) -> bool: return area.has_point(at))


func step(players: Array[PlayerSim]) -> void:
	for player: PlayerSim in players:
		player.modifiers.remove_source(&"flood")
		if is_wading(player):
			for stat: StringName in [StatIds.MOVE_WALK_SPEED, StatIds.MOVE_SPRINT_SPEED]:
				player.modifiers.add(StatModifier.create(stat, StatModifier.Op.MULTIPLY, SLOW,
						&"flood", StatModifier.Source.OTHER))


## An electric burst anywhere in the water reaches everyone wading near it.
func conduct(hazard: Hazard, players: Array[PlayerSim]) -> void:
	if hazard.subtype.id != &"shock":
		return
	for player: PlayerSim in players:
		if is_wading(player) \
				and player.global_position.distance_to(hazard.global_position) < hazard.radius * 5.0:
			player.health.apply_damage(SHOCK, 0, &"torso")
