class_name PlayerSim
extends CharacterBody3D
## Authoritative player body. Moves only when handed a command.

## How fast recoil settles.
const RECOIL_RECOVERY: float = 11.0
## Spread multiplier while sprinting or airborne.
const MOVING_SPREAD: float = 1.5
## How much longer aiming takes out of a slide.
const SLIDE_AIM_SLOWDOWN: float = 1.6

@export var movement: PlayerMovement
@export var modifiers: ModifierStack
@export var collision: CollisionShape3D
## The aim origin. Cameras and weapons follow it; it never follows them.
@export var view_pivot: Node3D
@export var health: HealthComponent
@export var inventory: InventoryComponent
@export var weapons: WeaponController
@export var interactor: InteractorComponent
@export var traversal: TraversalComponent
@export var cyberware: CyberwareComponent
@export var moves: SpecialMoves

## Weapon id to chosen build, to saved builds, and to weapon level.
var builds: Dictionary = {}
var saved_builds: Dictionary = {}
var weapon_levels: Dictionary = {}
## Skill and implant rules in force, by name.
var perks: Dictionary[StringName, bool] = {}
## Seconds of extended blades left.
var blades_left: float = 0.0
## Speed multiplier from abilities that bend time.
var tempo: float = 1.0
var net_id: int = 0
## Bleeding out in co-op, waiting for a teammate.
var down: bool = false
## Ticks for which aiming is knocked out.
var _stagger_ticks: int = 0
## Ticks for which abilities are blocked.
var _jam_ticks: int = 0
## Set by the match. Null where grenades are not allowed.
var grenade_system: GrenadeSystem
## Knife damage this round.
var melee_damage: float = CombatResolver.MELEE_DAMAGE
var yaw: float = 0.0
## Recoil still on the aim, as (yaw, pitch) radians. It settles back on its own.
var recoil: Vector2 = Vector2.ZERO
var pitch: float = 0.0
## The match replaces this with its seeded generator.
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _capsule: CapsuleShape3D
var _grenade_held: bool = false


func _ready() -> void:
	_capsule = CapsuleShape3D.new()
	_capsule.radius = movement.config.radius
	collision.shape = _capsule
	_apply_stance(false)


func has_perk(perk: StringName) -> bool:
	return perks.has(perk)


## Places the player, facing `facing_yaw` radians.
func spawn_at(position_in_world: Vector3, facing_yaw: float) -> void:
	global_position = position_in_world
	velocity = Vector3.ZERO
	yaw = facing_yaw
	pitch = 0.0
	recoil = Vector2.ZERO
	traversal.cancel()
	view_pivot.rotation = Vector3(pitch, yaw, 0.0)
	reset_physics_interpolation()


## Advances one physics tick. Call only from `_physics_process`.
func simulate(command: PlayerCommand, delta: float) -> void:
	if not NetSession.is_authority():
		return
	if health.is_dead():
		# A downed player can still look around.
		if down:
			_look(command)
			_apply_aim()
		return
	health.step(delta)
	if _stagger_ticks > 0:
		_stagger_ticks -= 1
		command = _masked(command, PlayerCommand.Flag.AIM)
	if _jam_ticks > 0:
		_jam_ticks -= 1
		command = _masked(command, PlayerCommand.Flag.ABILITY_1
				| PlayerCommand.Flag.ABILITY_2 | PlayerCommand.Flag.ABILITY_3)
	cyberware.step(command, delta)
	blades_left = maxf(blades_left - delta, 0.0)
	_look(command)
	recoil *= exp(-RECOIL_RECOVERY * delta)
	if predict_movement(command, delta):
		weapons.suspend(command)
		return
	interactor.step(command, self, delta)
	_step_grenade(command, delta)
	var aim_slowdown: float = SLIDE_AIM_SLOWDOWN \
			if movement.state == PlayerMovement.State.SLIDE else 1.0
	match weapons.step(command, delta, aim_slowdown):
		WeaponController.Action.FIRE:
			var state: WeaponState = inventory.current()
			if state.weapon.projectile:
				_launch(state.weapon, delta)
			else:
				CombatResolver.fire(self, state, rng)
			_kick(state.weapon)
		WeaponController.Action.MELEE:
			CombatResolver.melee(self)


## What a client does for its own player ahead of the host: look, move and handle the
## gun. Returns the weapon action so it can be shown at once; nothing here deals damage.
func predict(command: PlayerCommand, delta: float) -> WeaponController.Action:
	if health.is_dead():
		_look(command)
		_apply_aim()
		return WeaponController.Action.NONE
	_look(command)
	recoil *= exp(-RECOIL_RECOVERY * delta)
	if predict_movement(command, delta):
		weapons.suspend(command)
		return WeaponController.Action.NONE
	interactor.preview(self)
	var aim_slowdown: float = SLIDE_AIM_SLOWDOWN \
			if movement.state == PlayerMovement.State.SLIDE else 1.0
	var action: WeaponController.Action = weapons.step(command, delta, aim_slowdown)
	if action == WeaponController.Action.FIRE:
		_kick(inventory.current().weapon)
	return action


## One tick of walking, sliding and climbing. True while climbing, when the hands are busy.
func predict_movement(command: PlayerCommand, delta: float) -> bool:
	var was_crouching: bool = movement.crouching
	if traversal.is_active() or traversal.try_start(command, self, delta):
		# Climbing: no walking, shooting or using things.
		movement.observe(command)
		if movement.crouching != was_crouching:
			_apply_stance(movement.crouching)
		traversal.step(self)
		_apply_aim()
		return true
	velocity = movement.step(command, velocity, yaw, is_on_floor(),
			not was_crouching or _has_headroom(), delta,
			get_floor_normal() if is_on_floor() else Vector3.UP)
	if movement.crouching != was_crouching:
		_apply_stance(movement.crouching)
	_apply_aim()
	moves.step(command, delta)
	var normal_velocity: Vector3 = velocity
	velocity *= tempo
	move_and_slide()
	if tempo != 1.0:
		velocity = normal_velocity
	return false


## Puts a replicated or reconciled player in its stance.
func set_stance(crouched: bool) -> void:
	movement.crouching = crouched
	_apply_stance(crouched)


func apply_aim() -> void:
	_apply_aim()


## Knocked out of the aim, with a jolt.
func stagger(seconds: float) -> void:
	_stagger_ticks = roundi(seconds * Engine.physics_ticks_per_second)
	recoil += Vector2(rng.randf_range(-0.03, 0.03), 0.05)
	_apply_aim()


## Called each tick by whatever is doing the jamming.
func jam() -> void:
	_jam_ticks = 3


func is_jammed() -> bool:
	return _jam_ticks > 0


## The command with some buttons held back.
static func _masked(command: PlayerCommand, blocked: int) -> PlayerCommand:
	var copy: PlayerCommand = PlayerCommand.new()
	copy.tick = command.tick
	copy.move = command.move
	copy.look_delta = command.look_delta
	copy.buttons = command.buttons & ~blocked
	return copy


func _look(command: PlayerCommand) -> void:
	var limit: float = deg_to_rad(movement.config.max_pitch_degrees)
	yaw = wrapf(yaw + command.look_delta.x, -PI, PI)
	pitch = clampf(pitch + command.look_delta.y, -limit, limit)


## Where the player is aiming; -Z is forward.
func aim_basis() -> Basis:
	return Basis.from_euler(Vector3(pitch + recoil.y, yaw + recoil.x, 0.0))


## Spread in degrees for the next shot, after aiming and movement.
func spread_degrees(weapon: ResolvedWeapon) -> float:
	var spread: float = weapon.stat(StatIds.WEAPON_SPREAD, modifiers)
	spread *= lerpf(1.0, weapon.stat(StatIds.WEAPON_AIM_SPREAD, modifiers), weapons.aim_amount)
	if movement.state in [PlayerMovement.State.SPRINT, PlayerMovement.State.AIR,
			PlayerMovement.State.SLIDE]:
		spread *= MOVING_SPREAD
	return spread


func _step_grenade(command: PlayerCommand, delta: float) -> void:
	var held: bool = command.is_pressed(PlayerCommand.Flag.GRENADE)
	var pressed: bool = held and not _grenade_held
	_grenade_held = held
	if pressed and grenade_system != null and inventory.grenades > 0 \
			and grenade_system.throw_from(self, delta):
		inventory.set_grenades(inventory.grenades - 1)


func _launch(weapon: ResolvedWeapon, delta: float) -> void:
	if grenade_system == null:
		return
	grenade_system.launch(self, weapon.stat(StatIds.WEAPON_DAMAGE, modifiers), delta)
	var muzzle: Vector3 = view_pivot.global_position - aim_basis().z
	Events.weapon_fired.emit(net_id, weapon.id, muzzle, Vector3.ZERO, false)


func _kick(weapon: ResolvedWeapon) -> void:
	var up: float = deg_to_rad(weapon.stat(StatIds.WEAPON_RECOIL_UP, modifiers))
	var side: float = deg_to_rad(weapon.stat(StatIds.WEAPON_RECOIL_SIDE, modifiers))
	# Aiming steadies the gun.
	var steady: float = lerpf(1.0, 0.65, weapons.aim_amount)
	recoil += Vector2(rng.randf_range(-side, side), up) * steady
	_apply_aim()


func _apply_aim() -> void:
	view_pivot.rotation = Vector3(pitch + recoil.y, yaw + recoil.x, 0.0)


func _has_headroom() -> bool:
	var rise: float = movement.config.stand_height - movement.config.crouch_height
	return not test_move(global_transform, Vector3.UP * rise)


func _apply_stance(crouched: bool) -> void:
	var config: MovementConfig = movement.config
	_capsule.height = config.crouch_height if crouched else config.stand_height
	collision.position.y = _capsule.height / 2.0
	view_pivot.position.y = config.crouch_eye_height if crouched else config.stand_eye_height
