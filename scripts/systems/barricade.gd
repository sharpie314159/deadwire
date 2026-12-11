class_name Barricade
extends Interactable
## A window: enemies tear its planks and climb in; players hold Interact to repair.
## The node sits on the inside face of the window.

signal planks_changed(planks: int)

const MAX_PLANKS: int = 5

## Where an enemy stands to tear, and where it lands after climbing.
@export var outside_point: Marker3D
@export var inside_point: Marker3D

var planks: int = MAX_PLANKS
## Raised by a Survivor skill.
var max_planks: int = MAX_PLANKS

var _tearer_id: int = 0
var _tear_ticks: int = 0


func _init() -> void:
	# Holding the button keeps repairing.
	repeats = true


func get_prompt(_player: PlayerSim) -> String:
	return "" if planks >= max_planks else "Hold {interact} to repair"


func can_interact(_player: PlayerSim) -> bool:
	return planks < max_planks


func interact(player: PlayerSim) -> void:
	if not NetSession.is_authority() or planks >= max_planks:
		return
	planks += 1
	if economy != null:
		economy.award_repair(player.net_id)
	planks_changed.emit(planks)


## Every plank back at once.
func restore() -> void:
	planks = max_planks
	planks_changed.emit(planks)


## One enemy tears at a time. Call every tick while standing at the window.
func tear(enemy_id: int, interval: float, delta: float) -> void:
	if planks == 0 or (_tearer_id != 0 and _tearer_id != enemy_id):
		return
	if _tearer_id == 0:
		_tearer_id = enemy_id
		_tear_ticks = roundi(interval / delta)
	_tear_ticks -= 1
	if _tear_ticks <= 0:
		planks -= 1
		_tearer_id = 0
		planks_changed.emit(planks)


## Frees the window when the tearing enemy dies or leaves.
func release(enemy_id: int) -> void:
	if _tearer_id == enemy_id:
		_tearer_id = 0


func net_state() -> int:
	return planks + max_planks * 16


func apply_net_state(value: int) -> void:
	max_planks = value >> 4
	if planks != (value & 15):
		planks = value & 15
		planks_changed.emit(planks)
