class_name MissionConsole
extends Interactable
## Opens mission select for whoever uses it.


func _init() -> void:
	hold_seconds = 0.0


func get_prompt(_player: PlayerSim) -> String:
	return "Press {interact} to choose a mission"


func can_interact(_player: PlayerSim) -> bool:
	return true


func interact(player: PlayerSim) -> void:
	Events.mission_select_requested.emit(player.net_id)
