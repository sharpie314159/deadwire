class_name AbilityView
extends Node3D
## Outlines tagged enemies through walls, draws hack beams, shows the Charge and
## Static meters and highlights secrets for those who can sense them. Only reads.

const WEAK_COLOUR: Color = Color(1.0, 0.85, 0.2)
const PLAIN_COLOUR: Color = Color(1.0, 0.2, 0.3)
const SECRET_COLOUR: Color = Color(0.3, 1.0, 0.9)
const BEAM_SECONDS: float = 0.2

@export var system: AbilitySystem
@export var game: GameRoot

var _tag_left: float = 0.0
var _markers: Array[MeshInstance3D] = []
var _secrets: Array[Node3D] = []
var _beam: MeshInstance3D
var _beam_left: float = 0.0
var _meters: Label
var _secret_marks: Array[MeshInstance3D] = []


func _ready() -> void:
	system.tagged.connect(func(seconds: float) -> void: _tag_left = seconds)
	system.beam.connect(_on_beam)
	var layer: CanvasLayer = CanvasLayer.new()
	add_child(layer)
	_meters = Label.new()
	_meters.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 24)
	_meters.position.y -= 90.0
	layer.add_child(_meters)
	_beam = MeshInstance3D.new()
	var box: BoxMesh = BoxMesh.new()
	box.size = Vector3(0.03, 0.03, 1.0)
	_beam.mesh = box
	_beam.material_override = _glow(Color(0.2, 0.9, 1.0), false)
	_beam.hide()
	add_child(_beam)


func _process(delta: float) -> void:
	var player: PlayerSim = game.players.get_player(game.local_player_id())
	if player == null:
		return
	_beam_left -= delta
	_beam.visible = _beam_left > 0.0
	_tag_left = maxf(_tag_left - delta, 0.0)
	_mark_enemies()
	_mark_secrets(player)
	_show_meters(player.cyberware)


func _mark_enemies() -> void:
	var shown: int = 0
	if _tag_left > 0.0:
		for enemy: EnemySim in game.enemies.enemies:
			if enemy.is_dead():
				continue
			var marker: MeshInstance3D = _marker(_markers, shown, Vector3(0.5, 1.7, 0.4))
			marker.global_position = enemy.global_position + Vector3.UP * 0.9
			var weak: bool = system.elements.chart.weak.has(enemy.affinity_id)
			marker.material_override = _glow(WEAK_COLOUR if weak else PLAIN_COLOUR, true)
			shown += 1
	for i: int in range(shown, _markers.size()):
		_markers[i].hide()


## Quest items nearby glow for players with the sense for it.
func _mark_secrets(player: PlayerSim) -> void:
	var shown: int = 0
	if player.has_perk(&"secret_glow"):
		if _secrets.is_empty():
			for node: Node in game.find_children("*", "Node3D", true, false):
				if node is QuestTrigger or node is ShootTarget or node is LoreNote:
					_secrets.append(node as Node3D)
		for secret: Node3D in _secrets:
			if secret.visible and secret.global_position.distance_to(player.global_position) < 20.0:
				var marker: MeshInstance3D = _marker(_secret_marks, shown, Vector3.ONE * 0.12)
				marker.global_position = secret.global_position + Vector3.UP * 1.4
				marker.material_override = _glow(SECRET_COLOUR, true)
				shown += 1
	for i: int in range(shown, _secret_marks.size()):
		_secret_marks[i].hide()


func _show_meters(cyberware: CyberwareComponent) -> void:
	if cyberware.installed.is_empty():
		_meters.text = ""
		return
	var lines: PackedStringArray = []
	var actives: Array[CyberwareData] = cyberware.actives()
	var keys: PackedStringArray = ["Z", "X", "C"]
	for i: int in actives.size():
		lines.append("[%s] %s  %d" % [keys[i], actives[i].display_name, actives[i].charge_cost])
	lines.append("CHARGE %d    STATIC %d%%" % [cyberware.charge, cyberware.static_level])
	_meters.text = "\n".join(lines)
	var band: CyberwareComponent.Band = cyberware.band()
	_meters.modulate = Color.WHITE
	if band == CyberwareComponent.Band.HUM:
		_meters.modulate = Color(1.0, 0.85, 0.5)
	elif band == CyberwareComponent.Band.OVERDRIVE:
		_meters.modulate = Color(1.0, 0.45, 0.7)


func _marker(pool: Array[MeshInstance3D], index: int, size: Vector3) -> MeshInstance3D:
	while pool.size() <= index:
		var marker: MeshInstance3D = MeshInstance3D.new()
		var box: BoxMesh = BoxMesh.new()
		box.size = size
		marker.mesh = box
		add_child(marker)
		pool.append(marker)
	pool[index].show()
	return pool[index]


var _materials: Dictionary[Color, StandardMaterial3D] = {}


func _glow(colour: Color, through: bool) -> StandardMaterial3D:
	if not _materials.has(colour):
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color = Color(colour, 0.3)
		material.no_depth_test = through
		_materials[colour] = material
	return _materials[colour]


func _on_beam(from: Vector3, to: Vector3, _colour: Color) -> void:
	var length: float = from.distance_to(to)
	if length < 0.01:
		return
	_beam.global_position = (from + to) * 0.5
	_beam.look_at(to)
	_beam.scale = Vector3(1.0, 1.0, length)
	_beam_left = BEAM_SECONDS
