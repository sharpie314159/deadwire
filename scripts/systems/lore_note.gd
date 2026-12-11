class_name LoreNote
extends Interactable
## A scrap of the story, shown on screen when read.

signal read(player_id: int)

@export_multiline var text: String


func get_prompt(_player: PlayerSim) -> String:
	return "Press {interact} to read"


func can_interact(_player: PlayerSim) -> bool:
	return true


func interact(player: PlayerSim) -> void:
	Events.announced.emit(text)
	read.emit(player.net_id)


func _init() -> void:
	hold_seconds = 0.0
