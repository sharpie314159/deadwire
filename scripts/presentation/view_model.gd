class_name ViewModel
extends Node3D
## The weapon seen in first person: hip and aimed poses, sway, kick, reload dip, knife
## swing and muzzle flash. Only reads the player.

const HIP: Vector3 = Vector3(0.24, -0.19, -0.55)
## The sight line sits this far under the exact centre, so the target stays visible.
const SIGHT_DROP: float = 0.004
const RECOVERY: float = 14.0
const SWAY_PER_RADIAN: float = 0.6
const SWAY_LIMIT: float = 0.05
const FLASH_SECONDS: float = 0.045
const ARMS: PackedScene = preload("res://assets/models/players/player_fp_arms.glb")

var _player: PlayerSim
var _model: Node3D
## Null for models that were built without animations.
var _animator: AnimationPlayer
## Hidden while aiming, as it would fill the view. Null on weapons without one.
var _stock: Node3D
var _weapon: ResolvedWeapon
var _flash: Node3D
var _flash_left: float = 0.0
var _sight: float = 0.1
var _kick: float = 0.0
var _swing: float = 0.0
## How far into the climbing and sliding poses, 0 to 1.
var _climb: float = 0.0
var _slide: float = 0.0
## The free hand that reaches for a ledge.
var _reach: Node3D
var _bump: float = 0.0
var _sway: Vector2 = Vector2.ZERO
var _last_look: Vector2 = Vector2.ZERO


func _ready() -> void:
	position = HIP
	_flash = _build_flash()
	add_child(_flash)
	_reach = _take_arm("ArmLeft")
	_reach.hide()
	add_child(_reach)
	Events.weapon_fired.connect(_on_weapon_fired)
	Events.melee_swung.connect(_on_melee_swung)


func bind(player: PlayerSim) -> void:
	_player = player
	player.inventory.weapon_changed.connect(_show_weapon)
	player.cyberware.changed.connect(func() -> void: _show_weapon(player.inventory.current()))
	player.weapons.shell_loaded.connect(func() -> void: _bump = 1.0)
	player.weapons.reload_started.connect(_on_reload_started)
	player.weapons.reload_ended.connect(_on_reload_ended)
	_show_weapon(player.inventory.current())


## Where tracers start, in the world.
func muzzle_position() -> Vector3:
	return global_position if _weapon == null else to_global(_weapon.muzzle_offset)


func _process(delta: float) -> void:
	if _player == null:
		return
	var fade: float = exp(-RECOVERY * delta)
	_kick *= fade
	_bump *= fade
	_swing *= exp(-RECOVERY * 0.5 * delta)
	_flash_left = maxf(_flash_left - delta, 0.0)
	_flash.visible = _flash_left > 0.0

	var aim: float = _player.weapons.aim_amount
	_update_sway(delta, aim)
	if _model != null:
		_model.visible = _weapon == null or not _weapon.scoped or aim < 0.9
	if _stock != null:
		_stock.visible = aim < 0.5
	var sight: float = 0.1 if _weapon == null else _sight
	var distance: float = 0.45 if _weapon == null else _weapon.aim_distance
	var rest: Vector3 = HIP.lerp(
			Vector3(0.0, -sight - SIGHT_DROP, -distance), smoothstep(0.0, 1.0, aim))
	# An animated reload moves the gun itself, so it needs no dip.
	var dipping: bool = _player.weapons.is_reloading() and not _has_animation(&"reload")
	var dip: float = 0.12 if dipping else 0.0
	position = rest + Vector3(
			_sway.x - _swing * 0.2, _sway.y - dip + _bump * 0.025, _kick * 0.07 * (1.0 - aim * 0.5))
	rotation = Vector3(
			_kick * 0.22 * (1.0 - aim * 0.7) - dip * 3.0, _swing * 1.2 + _sway.x, 0.0)
	_pose_movement(delta)


## The gun lags a little behind the view.
func _update_sway(delta: float, aim: float) -> void:
	var camera: Node3D = get_parent_node_3d()
	var look: Vector2 = Vector2(camera.global_rotation.y, camera.global_rotation.x)
	var turned: Vector2 = Vector2(
			angle_difference(_last_look.x, look.x), look.y - _last_look.y)
	_last_look = look
	var target: Vector2 = Vector2(turned.x, -turned.y) * SWAY_PER_RADIAN * (1.0 - aim * 0.8)
	_sway = (_sway + target).limit_length(SWAY_LIMIT) * exp(-10.0 * delta)


func _show_weapon(state: WeaponState) -> void:
	if _model != null:
		_model.queue_free()
		_model = null
	_animator = null
	_stock = null
	_weapon = null if state == null else state.weapon
	if _weapon != null and _weapon.view_model != null:
		_model = WeaponAssembler.build(_weapon)
		add_child(_model)
		_flash.position = _weapon.muzzle_offset
		_sight = WeaponAssembler.sight_height(_model, _weapon)
		_animator = _model.find_child("AnimationPlayer", true, false) as AnimationPlayer
		_stock = _model.find_child("*Stock", true, false) as Node3D
		if _weapon.overclocked:
			_glow(_model)
		_add_hand("ArmRight", _weapon.right_hand, _weapon.right_hand_part)
		_add_hand("ArmLeft", _weapon.left_hand, _weapon.left_hand_part)
		_play(&"draw")


## A pulsing neon sheen over an overclocked weapon.
func _glow(model: Node) -> void:
	var sheen: StandardMaterial3D = StandardMaterial3D.new()
	sheen.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sheen.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sheen.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	sheen.albedo_color = Color(1.0, 0.17, 0.84, 0.22)
	for node: Node in model.find_children("*", "MeshInstance3D", true, false):
		(node as MeshInstance3D).material_overlay = sheen


func _add_hand(arm_name: String, at: Vector3, part_name: StringName) -> void:
	var arm: Node3D = _take_arm(arm_name)
	ImplantView.dress_arm(arm, arm_name, _player.cyberware.installed)
	ChromePaint.apply_worn(arm)
	var part: Node3D = null
	if not part_name.is_empty():
		part = _model.find_child(String(part_name), true, false) as Node3D
	var parent: Node3D = _model if part == null else part
	parent.add_child(arm)
	arm.global_transform = _model.global_transform * Transform3D(Basis.IDENTITY, at)


static func _take_arm(arm_name: String) -> Node3D:
	var arms: Node = ARMS.instantiate()
	var arm: Node3D = arms.find_child(arm_name, true, false) as Node3D
	arm.owner = null
	arm.get_parent().remove_child(arm)
	arms.free()
	return arm


## Mantling drops the gun and puts a hand on the ledge, vaulting does it briefly, and a
## slide cants the gun over.
func _pose_movement(delta: float) -> void:
	var moving: PlayerMovement.State = _player.movement.state
	var climbing: bool = moving == PlayerMovement.State.MANTLE or moving == PlayerMovement.State.VAULT
	_climb = move_toward(_climb, 1.0 if climbing else 0.0, delta * 7.0)
	_slide = move_toward(_slide, 1.0 if moving == PlayerMovement.State.SLIDE else 0.0, delta * 6.0)
	position += Vector3(_climb * 0.1 - _slide * 0.05, -_climb * 0.22 + _slide * 0.02, 0.0)
	rotation += Vector3(-_climb * 0.6, _climb * 0.3, _slide * 0.4)
	_reach.visible = _climb > 0.05
	# Held in the camera's space, so the gun's own tilt does not carry it away.
	var at: Vector3 = Vector3(-0.22, lerpf(-0.55, -0.2, _climb), -0.5)
	_reach.global_transform = get_parent_node_3d().global_transform * Transform3D(
			Basis.from_euler(Vector3(0.5, -0.2, 0.0)), at)


func _has_animation(animation: StringName) -> bool:
	return _animator != null and _animator.has_animation(animation)


## Restarts the animation if it is already running, as automatic fire needs.
func _play(animation: StringName, seconds: float = 0.0) -> void:
	if not _has_animation(animation):
		return
	var speed: float = 1.0
	if seconds > 0.0:
		speed = _animator.get_animation(animation).length / seconds
	_animator.stop()
	_animator.play(animation, -1.0, speed)


func _on_reload_started(seconds: float) -> void:
	var state: WeaponState = _player.inventory.current()
	var empty: bool = state.ammo == 0 and _has_animation(&"reload_empty")
	_play(&"reload_empty" if empty else &"reload", seconds)


## A cancelled reload must not leave the magazine hanging.
func _on_reload_ended() -> void:
	if _animator == null or not _animator.current_animation.begins_with("reload"):
		return
	# Every animation but draw ends at rest; the end of fire is the shortest way there.
	_play(&"fire")
	_animator.advance(_animator.get_animation(&"fire").length)


func _build_flash() -> Node3D:
	var flash: Node3D = Node3D.new()
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(1.0, 0.8, 0.35)
	material.emission_enabled = true
	material.emission = Color(1.0, 0.6, 0.2)
	material.emission_energy_multiplier = 3.0
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = Vector3(0.045, 0.045, 0.09)
	mesh.material = material
	for roll: float in [0.0, PI / 4.0]:
		var part: MeshInstance3D = MeshInstance3D.new()
		part.mesh = mesh
		part.rotation.z = roll
		part.position.z = -0.045
		flash.add_child(part)
	var light: OmniLight3D = OmniLight3D.new()
	light.light_color = Color(1.0, 0.65, 0.3)
	light.light_energy = 1.5
	light.omni_range = 5.0
	flash.add_child(light)
	flash.visible = false
	return flash


func _on_weapon_fired(player_id: int, _id: StringName, _end: Vector3, _normal: Vector3,
		_on_flesh: bool) -> void:
	if _player != null and player_id == _player.net_id:
		_kick = 1.0
		_flash_left = FLASH_SECONDS
		_flash.rotation.z = randf() * TAU
		_play(&"fire")


func _on_melee_swung(player_id: int) -> void:
	if _player != null and player_id == _player.net_id:
		_swing = 1.0
