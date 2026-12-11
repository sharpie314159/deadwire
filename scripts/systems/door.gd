class_name Door
extends Interactable
## A shutter or debris pile. Buying it opens the way and wakes the zone behind it.

signal opened

@export var cost: int = 750
## The zone whose spawn points start working once this is open.
@export var zone: StringName
## Solid until opened. Must not be under the navigation region.
@export var blocker: StaticBody3D

var is_open: bool = false


func get_prompt(_player: PlayerSim) -> String:
	return "" if is_open or economy == null else "Hold {interact} to open — %d" % cost


func can_interact(player: PlayerSim) -> bool:
	return not is_open and economy != null and economy.get_points(player.net_id) >= cost


func interact(player: PlayerSim) -> void:
	if not NetSession.is_authority() or is_open or not economy.try_purchase(player.net_id, cost):
		return
	is_open = true
	blocker.collision_layer = 0
	if world != null:
		world.open_zone(zone)
	opened.emit()


func net_state() -> int:
	return int(is_open)


func apply_net_state(value: int) -> void:
	if value == 0 or is_open:
		return
	is_open = true
	blocker.collision_layer = 0
	if world != null:
		world.open_zone(zone)
	opened.emit()
