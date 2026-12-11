class_name BossRushMode
extends GameModeController
## The Gauntlet: bosses in turn. Falling ends it; clearing them all wins it.

var bosses: BossSystem

var _dead: Dictionary[int, bool] = {}


func on_round_started(_round_number: int) -> void:
	pass


func on_round_cleared(_round_number: int) -> void:
	pass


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
	var finished: bool = bosses != null and bosses.won
	if not all_down and not finished:
		return null
	var result: MatchResult = MatchResult.new()
	result.won = finished
	result.round_reached = state.round_number
	return result
