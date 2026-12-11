extends GutTest


func test_ends_only_when_every_player_is_dead() -> void:
	var state: GameState = autofree(GameState.new())
	var registry: PlayerRegistry = autofree(PlayerRegistry.new())
	for peer_id: int in [1, 2]:
		var player: PlayerSim = PlayerSim.new()
		autofree(player)
		registry.add_player(peer_id, player)
	var mode: SurvivalMode = autofree(SurvivalMode.new())
	mode.setup_match(MatchConfig.new(), GameModeData.new(), state, registry)
	mode.on_round_started(3)
	mode.on_player_died(1)
	assert_null(mode.check_end_condition())
	mode.on_player_died(2)
	assert_eq(mode.check_end_condition().round_reached, 3)
	assert_eq(state.phase, GameState.Phase.GAME_OVER)
	assert_eq(mode.build_run_summary().round_reached, 3)
