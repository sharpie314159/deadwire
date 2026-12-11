class_name HiddenFigurine
extends Interactable
## A neon cat tucked away in the hub. Finding them all earns a charm.

const TOTAL: int = 3
const REWARD: String = "charm_aerie_cat"

@export var figurine_id: String


func _init() -> void:
	hold_seconds = 0.0


func get_prompt(_player: PlayerSim) -> String:
	return "" if _found().has(figurine_id) else "Press {interact} to pet the neon cat"


func can_interact(_player: PlayerSim) -> bool:
	return not _found().has(figurine_id)


func interact(_player: PlayerSim) -> void:
	var found: Array = _found()
	found.append(figurine_id)
	ProgressionService.profile["figurines"] = found
	if found.size() >= TOTAL:
		var cosmetics: Array = ProgressionService.profile["unlocked_cosmetics"]
		if not cosmetics.has(REWARD):
			cosmetics.append(REWARD)
	Events.announced.emit("Neon cats found: %d / %d" % [found.size(), TOTAL])
	ProgressionService.save_profile()


func _found() -> Array:
	return ProgressionService.profile.get("figurines", [])
