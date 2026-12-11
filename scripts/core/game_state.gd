class_name GameState
extends Node
## Match-wide state. All simulation randomness comes from `rng`.

enum Phase { BREATHER, ACTIVE, GAME_OVER }

var round_number: int = 0
var phase: Phase = Phase.BREATHER
var power_on: bool = false
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


func reset(seed_value: int) -> void:
	round_number = 0
	phase = Phase.BREATHER
	power_on = false
	rng.seed = seed_value
