@abstract
class_name GameModeController
extends Node
## Owns the flow of a match. Everything mode-specific lives in subclasses.

var config: MatchConfig
var mode: GameModeData
var state: GameState
var players: PlayerRegistry


func setup_match(match_config: MatchConfig, mode_data: GameModeData,
		game_state: GameState, registry: PlayerRegistry) -> void:
	config = match_config
	mode = mode_data
	state = game_state
	players = registry


@abstract func on_round_started(round_number: int) -> void
@abstract func on_round_cleared(round_number: int) -> void
@abstract func on_player_died(player_id: int) -> void
## Null while the match is running.
@abstract func check_end_condition() -> MatchResult


func build_run_summary() -> RunSummary:
	var summary: RunSummary = RunSummary.new()
	summary.mode_id = config.mode_id
	summary.map_id = config.map_id
	summary.round_reached = state.round_number
	return summary
