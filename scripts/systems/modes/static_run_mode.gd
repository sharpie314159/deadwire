class_name StaticRunMode
extends GameModeController
## Twenty rounds, a card after each, a mini-boss every fifth. Dying ends the run.

const ROUNDS: int = 20
const ELITE_EVERY: int = 5
const ANOMALIES: PackedStringArray = ["surge", "glitch", "jackpot", "blackout"]
const ANOMALY_NAMES: Dictionary[String, String] = {
	"surge": "Anomaly: Overclocked static", "glitch": "Anomaly: Glitch rain",
	"jackpot": "Anomaly: Loose cargo", "blackout": "Anomaly: Blackout",
}
const MAX_HEAT: int = 10

var won: bool = false
## Round to anomaly id.
var anomalies: Dictionary[int, String] = {}

var _dead: Dictionary[int, bool] = {}


## Decided up front from the seed.
func plan(rng: RandomNumberGenerator) -> void:
	anomalies.clear()
	while anomalies.size() < 3:
		var round_number: int = rng.randi_range(3, ROUNDS - 1)
		if round_number % ELITE_EVERY != 0 and not anomalies.has(round_number):
			anomalies[round_number] = ANOMALIES[rng.randi_range(0, ANOMALIES.size() - 1)]


static func is_elite(round_number: int) -> bool:
	return round_number % ELITE_EVERY == 0


func on_round_started(round_number: int) -> void:
	state.round_number = round_number
	state.phase = GameState.Phase.ACTIVE


func on_round_cleared(round_number: int) -> void:
	state.phase = GameState.Phase.BREATHER
	if round_number >= ROUNDS:
		won = true


func on_player_died(player_id: int) -> void:
	_dead[player_id] = true
	if check_end_condition() != null:
		state.phase = GameState.Phase.GAME_OVER


func check_end_condition() -> MatchResult:
	if players.count() == 0:
		return null
	var all_down: bool = true
	for peer_id: int in players.peer_ids():
		all_down = all_down and _dead.has(peer_id)
	if not all_down and not won:
		return null
	var result: MatchResult = MatchResult.new()
	result.won = won
	result.round_reached = state.round_number
	return result
