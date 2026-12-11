class_name PlayerView
extends Node3D
## The player's whole body and gun, shown in third person. Only reads the simulation.

const BODY_PATH: String = "res://assets/models/players/player_body_full.glb"
const BLEND: float = 0.15
## Metres per second each gait was animated at.
const GAIT_SPEEDS: Dictionary[StringName, float] = {
	&"walk": 2.0, &"run": 4.5, &"sprint": 6.5, &"crouch_walk": 2.2}
## Where the gun sits, relative to the shoulders.
const GUN_AT: Vector3 = Vector3(0.16, -0.17, -0.32)

var _player: PlayerSim
var _model: Node3D
var _animator: AnimationPlayer
var _skeleton: Skeleton3D
var _chest: int = -1
var _gun: Node3D
var _implants: Array[Node] = []


func _ready() -> void:
	top_level = true
	var body: PackedScene = load(BODY_PATH)
	_model = body.instantiate()
	# Built facing +Y in Blender, which is -Z here.
	add_child(_model)
	ChromePaint.apply_worn(_model)
	_animator = _model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	_animator.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	_skeleton = _model.find_child("Skeleton3D", true, false) as Skeleton3D
	_chest = _skeleton.find_bone("chest")
	_gun = Node3D.new()
	add_child(_gun)


func bind(player: PlayerSim) -> void:
	_player = player
	player.inventory.weapon_changed.connect(show_weapon)
	player.cyberware.changed.connect(show_implants)
	show_implants()
	show_weapon(player.inventory.current())


func show_implants() -> void:
	for holder: Node in _implants:
		holder.queue_free()
	_implants = ImplantView.dress_body(_skeleton, _player.cyberware.installed)


func show_weapon(state: WeaponState) -> void:
	for child: Node in _gun.get_children():
		child.queue_free()
	if state == null:
		return
	# The same builder as in first person, so the parts and camo show.
	var model: Node3D = WeaponAssembler.build(state.weapon)
	if model != null:
		_gun.add_child(model)


## Which animation suits what the player is doing.
func wanted() -> StringName:
	if _player.health.is_dead():
		return &"death"
	var speed: float = Vector2(_player.velocity.x, _player.velocity.z).length()
	match _player.movement.state:
		PlayerMovement.State.SLIDE:
			return &"slide"
		PlayerMovement.State.MANTLE, PlayerMovement.State.VAULT:
			return &"mantle"
		PlayerMovement.State.AIR:
			return &"jump"
		PlayerMovement.State.CROUCH:
			return &"crouch_walk" if speed > 0.4 else &"crouch_idle"
	if _player.weapons.is_reloading() and speed < 0.4:
		return &"reload"
	if speed < 0.4:
		return &"idle"
	return &"walk" if speed < 3.0 else &"run" if speed < 5.5 else &"sprint"


func _process(delta: float) -> void:
	if _player == null or not visible:
		return
	var at: Transform3D = _player.get_global_transform_interpolated()
	global_transform = Transform3D(Basis(Vector3.UP, _player.yaw), at.origin)
	var animation: StringName = wanted()
	if _animator.assigned_animation != animation:
		_animator.play(animation, BLEND)
	var speed: float = Vector2(_player.velocity.x, _player.velocity.z).length()
	_animator.speed_scale = speed / GAIT_SPEEDS[animation] if GAIT_SPEEDS.has(animation) else 1.0
	_animator.advance(delta)
	_aim()


## The torso and gun follow where the player looks.
func _aim() -> void:
	var pitch: float = _player.view_pivot.rotation.x
	if _chest >= 0 and not _player.health.is_dead():
		var turn: Quaternion = Quaternion(Vector3.RIGHT, pitch * 0.6)
		_skeleton.set_bone_pose_rotation(_chest, turn * _skeleton.get_bone_pose_rotation(_chest))
	var shoulders: Vector3 = Vector3(0.0, _player.view_pivot.position.y - 0.18, 0.0)
	_gun.transform = Transform3D(Basis.IDENTITY, shoulders) \
			* Transform3D(Basis(Vector3.RIGHT, pitch), Vector3.ZERO) \
			* Transform3D(Basis.IDENTITY, GUN_AT)
	_gun.visible = not _player.health.is_dead() \
			and _player.movement.state != PlayerMovement.State.MANTLE
