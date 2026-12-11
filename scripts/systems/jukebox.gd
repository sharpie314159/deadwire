class_name Jukebox
extends Interactable
## The old machine in the atrium. It still works.

signal played


func _init() -> void:
	hold_seconds = 1.0


func get_prompt(_player: PlayerSim) -> String:
	return "Hold {interact} to play a song"


func can_interact(_player: PlayerSim) -> bool:
	return true


func interact(_player: PlayerSim) -> void:
	played.emit()
