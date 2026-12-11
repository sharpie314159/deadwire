class_name HubMode
extends GameModeController
## The safe hub: no rounds, no combat, no way to lose.


func on_round_started(_round_number: int) -> void:
	pass


func on_round_cleared(_round_number: int) -> void:
	pass


func on_player_died(_player_id: int) -> void:
	pass


func check_end_condition() -> MatchResult:
	return null
