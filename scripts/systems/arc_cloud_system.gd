class_name ArcCloudSystem
extends Node
## Authoritative clouds of stored charge that hurt players standing in them.

signal appeared(slot: int, at: Vector3, radius: float, seconds: float)

const POOL_SIZE: int = 6
## Damage lands in pulses this far apart.
const PULSE_SECONDS: float = 0.5

var players: PlayerRegistry

var _places: PackedVector3Array = []
var _radius: PackedFloat32Array = []
var _damage: PackedFloat32Array = []
var _seconds: PackedFloat32Array = []
var _next: int = 0
var _pulse_left: float = PULSE_SECONDS


func _init() -> void:
	_places.resize(POOL_SIZE)
	_radius.resize(POOL_SIZE)
	_damage.resize(POOL_SIZE)
	_seconds.resize(POOL_SIZE)


func _ready() -> void:
	Events.enemy_died.connect(_on_enemy_died)


func active_count() -> int:
	var count: int = 0
	for left: float in _seconds:
		if left > 0.0:
			count += 1
	return count


func step(delta: float) -> void:
	if not NetSession.is_authority():
		return
	_pulse_left -= delta
	var pulse: bool = _pulse_left <= 0.0
	if pulse:
		_pulse_left += PULSE_SECONDS
	for slot: int in POOL_SIZE:
		if _seconds[slot] <= 0.0:
			continue
		_seconds[slot] -= delta
		if pulse:
			_zap(slot)


func _zap(slot: int) -> void:
	for id: int in players.peer_ids():
		var player: PlayerSim = players.get_player(id)
		if player.global_position.distance_to(_places[slot]) <= _radius[slot]:
			var taken: float = player.modifiers.get_stat(StatIds.PLAYER_ARC_TAKEN, 1.0)
			player.health.apply_damage(_damage[slot] * PULSE_SECONDS * taken, 0, &"torso")


func _on_enemy_died(data: EnemyData, at: Vector3, _killer_id: int) -> void:
	if data.burst_radius <= 0.0 or not NetSession.is_authority():
		return
	var slot: int = _next
	_next = (_next + 1) % POOL_SIZE
	_places[slot] = at
	_radius[slot] = data.burst_radius
	_damage[slot] = data.burst_damage_per_second
	_seconds[slot] = data.burst_seconds
	appeared.emit(slot, at, data.burst_radius, data.burst_seconds)
