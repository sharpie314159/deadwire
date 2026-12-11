class_name ServicePortal
extends Interactable
## A shop counter or console in the hub. It only says what was asked for.

@export var service: StringName
@export var prompt_text: String


func _init() -> void:
	hold_seconds = 0.0


func get_prompt(_player: PlayerSim) -> String:
	return "Press {interact} to %s" % prompt_text


func can_interact(_player: PlayerSim) -> bool:
	return true


func interact(player: PlayerSim) -> void:
	Events.service_requested.emit(player.net_id, service)
