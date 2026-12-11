class_name GrenadeSystem
extends Node3D
## Authoritative frag grenades: ray-stepped arcs and the blast. No physics bodies.

signal thrown(slot: int)
signal exploded(slot: int, at: Vector3)

const POOL_SIZE: int = 8
const FUSE_SECONDS: float = 2.2
const THROW_SPEED: float = 13.0
const THROW_LIFT: float = 3.5
const GRAVITY: float = 18.0
const BOUNCE: float = 0.35
const RADIUS: float = 4.5
const DAMAGE: float = 220.0
## Share of the damage left at the edge of the blast.
const EDGE_SHARE: float = 0.25
const SELF_DAMAGE: float = 60.0
## Inside this share of the radius the blast can take limbs off.
const SEVER_SHARE: float = 0.7
const LIMBS: Array[StringName] = [
	&"forearm_l", &"forearm_r", &"upper_arm_l", &"upper_arm_r",
	&"shin_l", &"shin_r", &"thigh_l", &"thigh_r",
]
const WORLD_MASK: int = 1
const ENEMY_MASK: int = 1 << 2
## Gap kept between a grenade and what it bounced off.
const SKIN: float = 0.05
const SHELL_SPEED: float = 32.0
const SHELL_LIFE_SECONDS: float = 4.0
## Shells fall far less than grenades.
const SHELL_GRAVITY_SHARE: float = 0.2

var enemies: EnemyRegistry
var players: PlayerRegistry
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _position: PackedVector3Array = []
var _velocity: PackedVector3Array = []
var _ticks: PackedInt32Array = []
var _owner: PackedInt32Array = []
## Zero for thrown grenades; otherwise a shell that bursts on contact with this damage.
var _impact: PackedFloat32Array = []


func _init() -> void:
	_position.resize(POOL_SIZE)
	_velocity.resize(POOL_SIZE)
	_ticks.resize(POOL_SIZE)
	_owner.resize(POOL_SIZE)
	_impact.resize(POOL_SIZE)


## False when every grenade is already in the air.
func throw_from(player: PlayerSim, delta: float) -> bool:
	if not NetSession.is_authority():
		return false
	var slot: int = _ticks.find(0)
	if slot < 0:
		return false
	var forward: Vector3 = -player.aim_basis().z
	_position[slot] = player.view_pivot.global_position
	_velocity[slot] = forward * THROW_SPEED + Vector3.UP * THROW_LIFT
	_ticks[slot] = roundi(FUSE_SECONDS / delta)
	_owner[slot] = player.net_id
	_impact[slot] = 0.0
	thrown.emit(slot)
	return true


## Fires an explosive shell along the aim.
func launch(player: PlayerSim, damage: float, delta: float) -> bool:
	if not NetSession.is_authority():
		return false
	var slot: int = _ticks.find(0)
	if slot < 0:
		return false
	var forward: Vector3 = -player.aim_basis().z
	_position[slot] = player.view_pivot.global_position
	_velocity[slot] = forward * SHELL_SPEED
	_ticks[slot] = roundi(SHELL_LIFE_SECONDS / delta)
	_owner[slot] = player.net_id
	_impact[slot] = damage
	thrown.emit(slot)
	return true


func step(delta: float) -> void:
	if not NetSession.is_authority():
		return
	for slot: int in POOL_SIZE:
		if _ticks[slot] <= 0:
			continue
		_fly(slot, delta)
		_ticks[slot] -= 1
		if _ticks[slot] == 0:
			explode(_position[slot], _owner[slot],
					_impact[slot] if _impact[slot] > 0.0 else DAMAGE)
			exploded.emit(slot, _position[slot])


func position_of(slot: int) -> Vector3:
	return _position[slot]


func is_live(slot: int) -> bool:
	return _ticks[slot] > 0


## Damages everything in range that the blast can see.
func explode(at: Vector3, owner_id: int, damage: float = DAMAGE) -> void:
	var centre: Vector3 = at + Vector3.UP * 0.3
	if enemies != null:
		for enemy: EnemySim in enemies.enemies:
			if not enemy.is_dead():
				_hit_enemy(enemy, centre, owner_id, damage)
	if players == null:
		return
	for id: int in players.peer_ids():
		var player: PlayerSim = players.get_player(id)
		var chest: Vector3 = player.global_position + Vector3.UP
		var share: float = falloff(centre.distance_to(chest))
		if share > 0.0 and _sees(centre, chest):
			var taken: float = player.modifiers.get_stat(StatIds.PLAYER_BLAST_TAKEN, 1.0)
			player.health.apply_damage(SELF_DAMAGE * share * taken, owner_id, &"torso")


## 1 at the centre, EDGE_SHARE at the edge, 0 beyond.
static func falloff(distance: float) -> float:
	if distance > RADIUS:
		return 0.0
	return lerpf(1.0, EDGE_SHARE, distance / RADIUS)


func _hit_enemy(enemy: EnemySim, centre: Vector3, owner_id: int, damage: float) -> void:
	var chest: Vector3 = enemy.global_position + Vector3.UP
	var distance: float = centre.distance_to(chest)
	var share: float = falloff(distance)
	if share <= 0.0 or not _sees(centre, chest):
		return
	var away: Vector3 = (chest - centre).normalized()
	enemy.health.apply_damage(damage * share, owner_id, &"torso")
	if distance <= RADIUS * SEVER_SHARE:
		for i: int in 2:
			var limb: StringName = LIMBS[rng.randi_range(0, LIMBS.size() - 1)]
			enemy.dismember.apply_hit(
					limb, damage * share, 3.0, enemy.is_dead(), chest, away)
	Events.damage_dealt.emit(owner_id, enemy.net_id, &"torso", enemy.is_dead())


func _fly(slot: int, delta: float) -> void:
	# At rest: a ray that starts on the floor would miss it and let the grenade sink.
	if _velocity[slot] == Vector3.ZERO:
		return
	var shell: bool = _impact[slot] > 0.0
	var pull: float = GRAVITY * (SHELL_GRAVITY_SHARE if shell else 1.0)
	_velocity[slot] += Vector3.DOWN * pull * delta
	var from: Vector3 = _position[slot]
	var to: Vector3 = from + _velocity[slot] * delta
	var reach: Vector3 = to + (to - from).normalized() * SKIN
	# Shells also burst on enemies; grenades bounce past them.
	var hit: Dictionary = _cast(from, reach, WORLD_MASK | ENEMY_MASK if shell else WORLD_MASK)
	if hit.is_empty():
		_position[slot] = to
		return
	var normal: Vector3 = hit["normal"]
	var point: Vector3 = hit["position"]
	_position[slot] = point + normal * SKIN
	if shell:
		_ticks[slot] = 1
		_velocity[slot] = Vector3.ZERO
		return
	_velocity[slot] = _velocity[slot].bounce(normal) * BOUNCE
	if _velocity[slot].length() < 1.0 and normal.y > 0.7:
		_velocity[slot] = Vector3.ZERO


func _sees(from: Vector3, to: Vector3) -> bool:
	return _cast(from, to).is_empty()


func _cast(from: Vector3, to: Vector3, mask: int = WORLD_MASK) -> Dictionary:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(from, to, mask)
	return get_world_3d().direct_space_state.intersect_ray(query)


func live_positions() -> PackedVector3Array:
	var found: PackedVector3Array = []
	for slot: int in POOL_SIZE:
		if is_live(slot):
			found.append(_position[slot])
	return found


## Shows the host's grenades on a client.
func replicate(positions: PackedVector3Array) -> void:
	for slot: int in POOL_SIZE:
		var live: bool = slot < positions.size()
		_ticks[slot] = int(live)
		if live:
			_position[slot] = positions[slot]
