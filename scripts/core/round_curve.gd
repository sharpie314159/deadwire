class_name RoundCurve
extends Resource
## How rounds grow (design doc section 6).

@export var base_health: float = 150.0
## From this round, health compounds.
@export var health_growth_round: int = 10
@export var health_growth: float = 0.10
## The knife kills in one hit up to this round.
@export var melee_one_hit_rounds: int = 3
@export var melee_damage_early: float = 150.0
@export var melee_damage_late: float = 100.0
@export var max_alive: int = 24
## Rounds between swarm rounds, picked anew each time.
@export var swarm_gap_min: int = 5
@export var swarm_gap_max: int = 7
@export var first_breather_seconds: float = 3.0
@export var breather_seconds: float = 10.0
@export var spawn_interval_start: float = 2.0
@export var spawn_interval_floor: float = 0.35
@export var spawn_interval_decay: float = 0.95


func enemy_count(round_number: int, players: int = 1) -> int:
	var solo: float = floorf(6.0 + round_number * 2.2 + 0.09 * round_number * round_number)
	return floori(solo * (1.0 + 0.5 * (maxi(players, 1) - 1)))


func enemy_health(round_number: int) -> float:
	var steps: int = maxi(round_number - health_growth_round + 1, 0)
	return base_health * pow(1.0 + health_growth, steps)


func spawn_interval(round_number: int) -> float:
	return maxf(spawn_interval_start * pow(spawn_interval_decay, round_number - 1),
			spawn_interval_floor)


func melee_damage(round_number: int) -> float:
	return melee_damage_early if round_number <= melee_one_hit_rounds else melee_damage_late


## Relative chance of each speed tier (walk, jog, run, sprint).
func tier_weights(round_number: int) -> PackedFloat32Array:
	if round_number <= 3:
		return [0.9, 0.1, 0.0, 0.0]
	if round_number <= 7:
		return [0.5, 0.5, 0.0, 0.0]
	if round_number <= 14:
		return [0.05, 0.25, 0.7, 0.0]
	return [0.0, 0.15, 0.65, 0.2]
