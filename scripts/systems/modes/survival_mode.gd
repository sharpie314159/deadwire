class_name SurvivalMode
extends GameModeController
## Endless rounds. The match ends when every player is dead.

var _dead: Dictionary[int, bool] = {}


func on_round_started(round_number: int) -> void:
	state.round_number = round_number
	state.phase = GameState.Phase.ACTIVE


func on_round_cleared(_round_number: int) -> void:
	state.phase = GameState.Phase.BREATHER


func on_player_died(player_id: int) -> void:
	_dead[player_id] = true
	if check_end_condition() != null:
		state.phase = GameState.Phase.GAME_OVER


func check_end_condition() -> MatchResult:
	if players.count() == 0:
		return null
	for peer_id: int in players.peer_ids():
		if not _dead.has(peer_id):
			return null
	var result: MatchResult = MatchResult.new()
	result.round_reached = state.round_number
	return result
