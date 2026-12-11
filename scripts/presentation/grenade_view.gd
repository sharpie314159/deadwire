class_name GrenadeView
extends Node3D
## Draws the grenades in flight and their blasts. Only reads the simulation.

const MODEL: PackedScene = preload("res://assets/models/props/prop_frag_grenade.glb")
const SOUND: AudioStream = preload("res://assets/audio/explosion.wav")
const FLASH_SECONDS: float = 0.35

@export var system: GrenadeSystem

var _models: Array[Node3D] = []
var _flash: MeshInstance3D
var _light: OmniLight3D
var _sound: AudioStreamPlayer3D
var _flash_left: float = 0.0


func _ready() -> void:
	for i: int in GrenadeSystem.POOL_SIZE:
		var model: Node3D = MODEL.instantiate()
		model.hide()
		add_child(model)
		_models.append(model)
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(1.0, 0.62, 0.15, 0.7)
	var ball: SphereMesh = SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 8
	ball.rings = 4
	ball.material = material
	_flash = MeshInstance3D.new()
	_flash.mesh = ball
	_flash.hide()
	add_child(_flash)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.6, 0.2)
	_light.omni_range = GrenadeSystem.RADIUS * 2.0
	_light.hide()
	add_child(_light)
	_sound = AudioStreamPlayer3D.new()
	_sound.stream = SOUND
	_sound.unit_size = 14.0
	_sound.max_polyphony = 3
	add_child(_sound)
	system.exploded.connect(_on_exploded)


func _process(delta: float) -> void:
	for slot: int in _models.size():
		var model: Node3D = _models[slot]
		model.visible = system.is_live(slot)
		if model.visible:
			model.global_position = system.position_of(slot)
			model.rotate_x(delta * 9.0)
	if _flash_left <= 0.0:
		return
	_flash_left = maxf(_flash_left - delta, 0.0)
	var age: float = 1.0 - _flash_left / FLASH_SECONDS
	_flash.scale = Vector3.ONE * lerpf(0.4, GrenadeSystem.RADIUS * 0.6, sqrt(age))
	var ball: SphereMesh = _flash.mesh
	var material: StandardMaterial3D = ball.material
	material.albedo_color.a = 0.7 * (1.0 - age)
	_light.light_energy = 6.0 * (1.0 - age)
	_flash.visible = _flash_left > 0.0
	_light.visible = _flash_left > 0.0


func _on_exploded(_slot: int, at: Vector3) -> void:
	_flash_left = FLASH_SECONDS
	_flash.global_position = at + Vector3.UP * 0.4
	_light.global_position = at + Vector3.UP * 0.8
	_sound.global_position = at
	_sound.play()
