class_name LobSystem
extends Node
## Authoritative lobbed globs and the puddles they leave.

signal thrown(slot: int, from: Vector3, velocity: Vector3)
signal landed(slot: int, at: Vector3, radius: float, seconds: float)

const POOL_SIZE: int = 8
const GRAVITY: float = 12.0
const FLIGHT_SECONDS: float = 0.9
const HIT_RADIUS: float = 0.8
const PUDDLE_RADIUS: float = 1.6
const PUDDLE_SECONDS: float = 4.0
const PUDDLE_SHARE: float = 0.5
const PULSE_SECONDS: float = 0.5

var players: PlayerRegistry

var _position: PackedVector3Array = []
var _velocity: PackedVector3Array = []
var _damage: PackedFloat32Array = []
## Seconds airborne, or -1 when the slot is free.
var _age: PackedFloat32Array = []
var _puddle: PackedFloat32Array = []
var _pulse_left: float = PULSE_SECONDS


func _init() -> void:
	_position.resize(POOL_SIZE)
	_velocity.resize(POOL_SIZE)
	_damage.resize(POOL_SIZE)
	_age.resize(POOL_SIZE)
	_puddle.resize(POOL_SIZE)
	_age.fill(-1.0)


func puddle_count() -> int:
	var count: int = 0
	for left: float in _puddle:
		if left > 0.0:
			count += 1
	return count


## Throws a glob that comes down on `to`. False when every slot is busy.
func lob(from: Vector3, to: Vector3, damage: float) -> bool:
	if not NetSession.is_authority():
		return false
	for slot: int in POOL_SIZE:
		if _age[slot] >= 0.0 or _puddle[slot] > 0.0:
			continue
		_position[slot] = from
		var velocity: Vector3 = (to - from) / FLIGHT_SECONDS
		velocity.y += 0.5 * GRAVITY * FLIGHT_SECONDS
		_velocity[slot] = velocity
		_damage[slot] = damage
		_age[slot] = 0.0
		thrown.emit(slot, from, velocity)
		return true
	return false


func step(delta: float) -> void:
	if not NetSession.is_authority() or players == null:
		return
	_pulse_left -= delta
	var pulse: bool = _pulse_left <= 0.0
	if pulse:
		_pulse_left += PULSE_SECONDS
	for slot: int in POOL_SIZE:
		if _age[slot] >= 0.0:
			_fly(slot, delta)
		elif _puddle[slot] > 0.0:
			_puddle[slot] -= delta
			if pulse:
				_hurt(_position[slot], PUDDLE_RADIUS, _damage[slot] * PUDDLE_SHARE * PULSE_SECONDS)


func _fly(slot: int, delta: float) -> void:
	_age[slot] += delta
	var velocity: Vector3 = _velocity[slot]
	velocity.y -= GRAVITY * delta
	_velocity[slot] = velocity
	_position[slot] += velocity * delta
	var struck: bool = false
	for id: int in players.peer_ids():
		var chest: Vector3 = players.get_player(id).global_position + Vector3.UP
		struck = struck or chest.distance_to(_position[slot]) <= HIT_RADIUS
	if struck:
		_hurt(_position[slot], HIT_RADIUS + 0.5, _damage[slot])
	# Down at the height it was thrown to.
	elif _age[slot] < FLIGHT_SECONDS:
		return
	_age[slot] = -1.0
	_puddle[slot] = PUDDLE_SECONDS
	landed.emit(slot, _position[slot], PUDDLE_RADIUS, PUDDLE_SECONDS)


func _hurt(at: Vector3, radius: float, damage: float) -> void:
	for id: int in players.peer_ids():
		var player: PlayerSim = players.get_player(id)
		var offset: Vector3 = player.global_position - at
		if Vector2(offset.x, offset.z).length() <= radius and absf(offset.y) < 1.8:
			player.health.apply_damage(damage, 0, &"torso")
