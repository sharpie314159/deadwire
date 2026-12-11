class_name HubTalker
extends Interactable
## A named regular with a few things to say.

@export var speaker: String
@export var lines: PackedStringArray = []
## Said once the named record is reached, in place of the rest.
@export var impressed_line: String
@export var impressed_best_round: int = 15

var _next: int = 0


func _init() -> void:
	hold_seconds = 0.0


func get_prompt(_player: PlayerSim) -> String:
	return "Press {interact} to talk to %s" % speaker


func can_interact(_player: PlayerSim) -> bool:
	return not lines.is_empty()


func interact(_player: PlayerSim) -> void:
	var counters: Dictionary = ProgressionService.profile.get("counters", {})
	var best: int = MetaProgress.number(counters, "best_round")
	var line: String = lines[_next % lines.size()]
	if not impressed_line.is_empty() and best >= impressed_best_round and _next == 0:
		line = impressed_line
	_next += 1
	Events.announced.emit("%s: %s" % [speaker, line])
