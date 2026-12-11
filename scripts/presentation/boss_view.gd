class_name BossView
extends Node3D
## Warning rings, live floor and the boss health bar.

const RINGS: int = 16
const PATCHES: int = 48

var system: BossSystem

var _rings: Array[MeshInstance3D] = []
var _ring_time: PackedFloat32Array = []
var _ring_total: PackedFloat32Array = []
var _patches: Array[MeshInstance3D] = []
var _patch_time: PackedFloat32Array = []
var _next_ring: int = 0
var _next_patch: int = 0
var _layer: CanvasLayer
var _name: Label
var _bar: ProgressBar


func _ready() -> void:
	_ring_time.resize(RINGS)
	_ring_total.resize(RINGS)
	_patch_time.resize(PATCHES)
	for i: int in RINGS:
		_rings.append(_disc(Color(1.0, 0.2, 0.25, 0.3)))
	for i: int in PATCHES:
		_patches.append(_disc(Color(0.4, 0.8, 1.0, 0.4)))
	_layer = CanvasLayer.new()
	add_child(_layer)
	var rows: VBoxContainer = VBoxContainer.new()
	rows.set_anchors_preset(Control.PRESET_CENTER_TOP)
	rows.position = Vector2(-300.0, 24.0)
	rows.custom_minimum_size.x = 600.0
	_layer.add_child(rows)
	_name = Label.new()
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.add_theme_font_size_override("font_size", 26)
	rows.add_child(_name)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size.y = 18.0
	_bar.max_value = 1.0
	rows.add_child(_bar)
	_layer.hide()


func bind(boss_system: BossSystem) -> void:
	system = boss_system
	system.telegraphed.connect(_on_telegraphed)
	system.patch_laid.connect(_on_patch)


func _on_telegraphed(attack: BossAttackData, at: Vector3, seconds: float) -> void:
	var slot: int = _next_ring
	_next_ring = (_next_ring + 1) % RINGS
	_rings[slot].position = at + Vector3.UP * 0.05
	var material: StandardMaterial3D = _rings[slot].material_override
	material.albedo_color = Color(1.0, 0.75, 0.1) if Settings.colour_safe \
			else Color(1.0, 0.2, 0.25)
	var radius: float = attack.radius
	if attack.kind in [BossAttackData.Kind.CHARGE, BossAttackData.Kind.SUMMON,
			BossAttackData.Kind.TRAIL]:
		radius = 1.2
	_rings[slot].scale = Vector3(radius, 1.0, radius)
	_ring_time[slot] = seconds
	_ring_total[slot] = maxf(seconds, 0.01)
	_rings[slot].show()


func _on_patch(at: Vector3, radius: float, seconds: float) -> void:
	var slot: int = _next_patch
	_next_patch = (_next_patch + 1) % PATCHES
	_patches[slot].position = at + Vector3.UP * 0.03
	_patches[slot].scale = Vector3(radius, 1.0, radius)
	_patch_time[slot] = seconds
	_patches[slot].show()


func _process(delta: float) -> void:
	for i: int in RINGS:
		if _ring_time[i] <= 0.0:
			continue
		_ring_time[i] -= delta
		var material: StandardMaterial3D = _rings[i].material_override
		# Grows more solid as the blow nears.
		material.albedo_color.a = 0.15 + 0.55 * (1.0 - _ring_time[i] / _ring_total[i])
		_rings[i].visible = _ring_time[i] > 0.0
	for i: int in PATCHES:
		if _patch_time[i] > 0.0:
			_patch_time[i] -= delta
			_patches[i].visible = _patch_time[i] > 0.0
	_update_bar()


func _update_bar() -> void:
	if system == null or system.live().is_empty():
		_layer.hide()
		return
	_layer.show()
	var boss: EnemySim = system.live()[0]
	var data: BossData = boss.data as BossData
	_name.text = data.title + ("  (shielded)" if boss.health.damage_taken < 1.0 else "")
	_bar.value = boss.health.current / maxf(boss.health.maximum(), 1.0)


func _disc(colour: Color) -> MeshInstance3D:
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = 1.0
	mesh.bottom_radius = 1.0
	mesh.height = 0.04
	mesh.radial_segments = 24
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = colour
	var node: MeshInstance3D = MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = material
	node.hide()
	add_child(node)
	return node
