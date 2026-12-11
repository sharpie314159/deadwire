class_name Hazard
extends Node3D
## A map feature tied to an element. Pools affect whoever stands in them; the others
## are set off by being shot, then need time to recover.

signal triggered(hazard: Hazard)

enum Mode { POOL, PULSE, SHOT }

const GUST_SECONDS: float = 1.5
## How far downwind a gust carries.
const GUST_REACH: float = 9.0

@export var subtype: ElementSubtypeData
@export var mode: Mode = Mode.POOL
@export var radius: float = 1.5
## POOL: per second. PULSE and SHOT: per burst.
@export var damage: float = 10.0
## PULSE: between bursts. SHOT: recovery.
@export var interval: float = 6.0
## Metres a second that a PULSE gust shoves players along the hazard's +Z.
@export var push: float = 0.0

var _left: float = 0.0
var _gust_left: float = 0.0


func _ready() -> void:
	_left = interval if mode == Mode.PULSE else 0.0
	if mode == Mode.SHOT:
		_add_target()


## Something for bullets to hit.
func _add_target() -> void:
	var area: Area3D = Area3D.new()
	area.collision_layer = HitboxComponent.HITBOX_LAYER_BIT
	area.collision_mask = 0
	area.monitoring = false
	area.set_meta(&"hazard", self)
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(0.7, 0.9, 0.5)
	shape.shape = box
	shape.position = Vector3(0.0, 0.8, 0.15)
	area.add_child(shape)
	add_child(area)


func is_pooling() -> bool:
	return mode == Mode.POOL


func is_armed() -> bool:
	return mode == Mode.SHOT and _left <= 0.0


## Called by a shot.
func set_off() -> void:
	if not NetSession.is_authority() or not is_armed():
		return
	_left = interval
	triggered.emit(self)


func step(delta: float) -> void:
	if mode == Mode.POOL:
		return
	_left -= delta
	if mode == Mode.PULSE and _left <= 0.0:
		_left = interval
		_gust_left = GUST_SECONDS
		triggered.emit(self)


## While a gust blows, anyone in its lane is carried along.
func shove(players: Array[PlayerSim], delta: float) -> void:
	if push <= 0.0 or _gust_left <= 0.0:
		return
	_gust_left -= delta
	for player: PlayerSim in players:
		var local: Vector3 = to_local(player.global_position)
		if absf(local.x) <= radius and local.z >= 0.0 and local.z <= GUST_REACH:
			player.move_and_collide(global_basis.z * push * delta)
