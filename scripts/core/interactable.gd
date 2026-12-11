@abstract
class_name Interactable
extends Node3D
## Something a player uses with Interact. Only the authority calls `interact`.

## Zero acts on the press itself.
@export var hold_seconds: float = 0.4
## Acts again for as long as the button stays held.
@export var repeats: bool = false

## Set by the match. Null where there is no economy.
var economy: Economy
## The map it stands on, and the match's seeded generator. Set by the match.
var world: GameMap
var rng: RandomNumberGenerator


## Stations with timers override this.
func step(_delta: float) -> void:
	pass


## Empty when there is nothing to offer. `{interact}` stands for the button.
@abstract func get_prompt(player: PlayerSim) -> String
@abstract func can_interact(player: PlayerSim) -> bool
@abstract func interact(player: PlayerSim) -> void


## What co-op clients need to show this, as one number.
func net_state() -> int:
	return 0


func apply_net_state(_value: int) -> void:
	pass
