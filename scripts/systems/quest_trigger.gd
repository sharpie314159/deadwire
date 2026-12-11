class_name QuestTrigger
extends Interactable
## Something to pick up or switch on for a quest. Only offers itself when wanted.

signal used

@export var trigger_id: StringName
@export var prompt_text: String = "take"
## Picked-up things vanish once used.
@export var vanishes: bool = false

## Set by the match.
var director: QuestDirector


func get_prompt(_player: PlayerSim) -> String:
	return "Hold {interact} to %s" % prompt_text if _wanted() else ""


func can_interact(_player: PlayerSim) -> bool:
	return _wanted()


func interact(_player: PlayerSim) -> void:
	if not NetSession.is_authority() or not _wanted():
		return
	director.fire(trigger_id)
	used.emit()
	if vanishes:
		hide()


func _wanted() -> bool:
	return director != null and director.wants(trigger_id)
