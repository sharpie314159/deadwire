extends GutTest


func test_single_player_is_authority() -> void:
	assert_true(NetSession.is_authority())
