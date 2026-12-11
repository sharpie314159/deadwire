extends Node3D
## Plays the Husk's animations from its brain state and shows what it has lost.

## Metres per second each gait was animated at.
const GAIT_SPEEDS: Dictionary[StringName, float] = {&"walk": 1.4, &"jog": 2.8, &"run": 5.0}
const CRAWL_SPEED: float = 0.7
const BLEND: float = 0.15
const DISSOLVE: ShaderMaterial = preload("res://assets/materials/mat_dissolve.tres")
## The body lies still this long before it burns away.
const DISSOLVE_DELAY: float = 0.7
## Beyond these distances the animation updates every 2nd or 4th frame.
const HALF_RATE_METRES: float = 18.0
const QUARTER_RATE_METRES: float = 32.0

@export var enemy: EnemySim
@export var brain: EnemyBrain
@export var model: Node3D

var _animator: AnimationPlayer
var _skeleton: Skeleton3D
var _caps: Dictionary[StringName, MeshInstance3D] = {}
## Armour plates by part id.
var _plates: Dictionary[StringName, MeshInstance3D] = {}
var _flinch: float = 0.0
var _swing: float = 0.0
var _skipped: float = 0.0
var _frame: int = 0
var _meshes: Array[MeshInstance3D] = []
var _dead_for: float = 0.0
var _flicker: float = 0.0
var _tinted: StringName


func _ready() -> void:
	_animator = model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	_animator.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_skeleton = model.find_child("Skeleton3D", true, false) as Skeleton3D
	for node: Node in _skeleton.get_children():
		var mesh: MeshInstance3D = node as MeshInstance3D
		if mesh != null:
			_meshes.append(mesh)
		if String(node.name).begins_with("Plate"):
			_plates[StringName(String(node.name).to_snake_case())] = mesh
		var split: PackedStringArray = String(node.name).split("_cap_")
		if split.size() == 2:
			var cap: MeshInstance3D = node as MeshInstance3D
			cap.hide()
			_caps[StringName(split[1].to_lower())] = cap
	brain.attack_started.connect(_on_attack)
	enemy.spawned.connect(_reset)
	enemy.health.damaged.connect(_on_damaged)
	enemy.dismember.severed.connect(_on_severed)
	brain.blinked.connect(func() -> void: _flicker = 0.18)


func _process(delta: float) -> void:
	_flinch = maxf(_flinch - delta, 0.0)
	_swing = maxf(_swing - delta, 0.0)
	_flicker = maxf(_flicker - delta, 0.0)
	# A blink arrives in a stutter of static.
	model.visible = _flicker <= 0.0 or fmod(_flicker, 0.06) < 0.03
	_tint()
	_choose_animation()
	if enemy.is_dead():
		_dissolve(delta)
	# Distant enemies animate less often.
	_frame += 1
	_skipped += delta
	var camera: Camera3D = get_viewport().get_camera_3d()
	var distance: float = 0.0 if camera == null \
			else camera.global_position.distance_to(global_position)
	var every: int = 4 if distance > QUARTER_RATE_METRES else 2 if distance > HALF_RATE_METRES else 1
	if (_frame + enemy.net_id) % every == 0:
		_animator.advance(_skipped)
		_skipped = 0.0


func _dissolve(delta: float) -> void:
	_dead_for += delta
	if _dead_for < DISSOLVE_DELAY:
		return
	var span: float = EnemyBrain.DEATH_SECONDS - DISSOLVE_DELAY
	var amount: float = clampf((_dead_for - DISSOLVE_DELAY) / span, 0.0, 1.0)
	for mesh: MeshInstance3D in _meshes:
		mesh.material_override = DISSOLVE
		mesh.set_instance_shader_parameter(&"amount", amount)


## A cheap sheen in the element's colour while a status lasts.
func _tint() -> void:
	var status: StatusComponent = enemy.status
	var shown: StringName = &"" if enemy.is_dead() else status.status_id()
	if shown == _tinted:
		return
	_tinted = shown
	var sheen: StandardMaterial3D = null
	if not shown.is_empty():
		sheen = StandardMaterial3D.new()
		sheen.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		sheen.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		sheen.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		sheen.albedo_color = Color(status.active.element.colour, 0.3)
	for mesh: MeshInstance3D in _meshes:
		mesh.material_overlay = sheen


func _choose_animation() -> void:
	if enemy.is_dead():
		_play(&"death_a" if enemy.net_id % 2 == 0 else &"death_b")
		return
	var moving: float = Vector2(enemy.velocity.x, enemy.velocity.z).length()
	if enemy.dismember.is_crawling():
		_play(&"crawl", moving / CRAWL_SPEED if moving > 0.1 else 0.4)
	elif _swing > 0.0:
		pass
	elif _flinch > 0.0:
		_play(&"hit_react")
	elif brain.state == EnemyBrain.State.BREACH:
		_play(&"tear_plank")
	elif brain.state == EnemyBrain.State.CLIMB:
		_play(&"jog")
	elif moving > 0.25:
		var gait: StringName = &"walk" if moving < 2.0 else &"jog" if moving < 3.6 else &"run"
		_play(gait, moving / GAIT_SPEEDS[gait])
	else:
		_play(&"idle")


func _play(animation: StringName, speed: float = 1.0) -> void:
	if _animator.assigned_animation != animation:
		_animator.play(animation, BLEND)
	_animator.speed_scale = speed


func _on_attack() -> void:
	if enemy.dismember.is_crawling():
		return
	var animation: StringName = &"attack_a" if enemy.net_id % 2 == 0 else &"attack_b"
	var parts: DismemberComponent = enemy.dismember
	if parts.arms_lost() == 1:
		var left_gone: bool = parts.is_severed(&"upper_arm_l") or parts.is_severed(&"forearm_l")
		animation = &"attack_right" if left_gone else &"attack_left"
	if not _animator.has_animation(animation):
		animation = &"attack_a"
	var windup: float = enemy.data.attack_windup
	# The strike lands at frame 15 of 24, which the simulation reaches after the wind-up.
	_play(animation, 0.5 / maxf(windup, 0.1))
	_swing = _animator.get_animation(animation).length * windup / 0.5


func _on_damaged(_amount: float, _source: int, zone: StringName) -> void:
	if enemy.data is BossData:
		return
	var still: bool = Vector2(enemy.velocity.x, enemy.velocity.z).length() < 0.25
	if zone == &"head" or still:
		_flinch = 0.25


func _on_severed(part: StringName, _at: Vector3, _direction: Vector3) -> void:
	if Settings.gore == Settings.Gore.OFF:
		return
	# Bones use ".L"; part ids use "_l".
	var bone_name: String = String(part)
	if bone_name.ends_with("_l") or bone_name.ends_with("_r"):
		bone_name = bone_name.left(-2) + "." + bone_name.right(1).to_upper()
	var bone: int = _skeleton.find_bone(bone_name)
	if bone >= 0:
		_skeleton.set_bone_pose_scale(bone, Vector3.ZERO)
	if _caps.has(part):
		_caps[part].show()
	# Anything hanging from the lost part goes with it.
	for plate: StringName in _plates:
		if enemy.dismember.is_severed(plate):
			_plates[plate].hide()


func _reset() -> void:
	model.scale = Vector3.ONE * enemy.data.body_scale
	_flinch = 0.0
	_swing = 0.0
	_skipped = 0.0
	_flicker = 0.0
	_tinted = &""
	for mesh: MeshInstance3D in _meshes:
		mesh.material_overlay = null
	for plate: StringName in _plates:
		_plates[plate].show()
	_dead_for = 0.0
	for mesh: MeshInstance3D in _meshes:
		mesh.material_override = null
	for bone: int in _skeleton.get_bone_count():
		_skeleton.set_bone_pose_scale(bone, Vector3.ONE)
	for part: StringName in _caps:
		_caps[part].hide()
	_animator.stop()
	_animator.play(&"idle")
	_animator.advance(0.0)
