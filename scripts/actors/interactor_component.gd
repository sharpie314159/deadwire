class_name InteractorComponent
extends Node
## Finds what the player is facing and runs hold-to-use.

signal prompt_changed(text: String)

const REACH: float = 2.4
## Cosine of the widest angle that still counts as facing it.
const FACING: float = 0.5

var targets: Array[Interactable] = []
var prompt: String = ""

var _focus: Interactable
var _held_ticks: int = 0
var _spent: bool = false


func step(command: PlayerCommand, player: PlayerSim, delta: float) -> void:
	var focus: Interactable = _find(player)
	if focus != _focus:
		# A hold on one thing does not carry straight over to another.
		if _focus != null and focus != null and command.is_pressed(PlayerCommand.Flag.INTERACT):
			_spent = true
		_focus = focus
		_held_ticks = 0
	if not command.is_pressed(PlayerCommand.Flag.INTERACT):
		_held_ticks = 0
		_spent = false
	elif _focus != null and not _spent and _focus.can_interact(player):
		_held_ticks += 1
		if _held_ticks >= maxi(roundi(_focus.hold_seconds / delta), 1):
			_held_ticks = 0
			_spent = not _focus.repeats
			_focus.interact(player)
	_set_prompt("" if _focus == null else _focus.get_prompt(player))


## Shows what could be used, without using it. For a client's own player.
func preview(player: PlayerSim) -> void:
	var focus: Interactable = _find(player)
	_set_prompt("" if focus == null else focus.get_prompt(player))


func _find(player: PlayerSim) -> Interactable:
	var best: Interactable = null
	var best_distance: float = REACH
	var forward: Vector3 = -Basis(Vector3.UP, player.yaw).z
	for target: Interactable in targets:
		var offset: Vector3 = target.global_position - player.global_position
		offset.y = 0.0
		var distance: float = offset.length()
		if distance < best_distance and offset.normalized().dot(forward) >= FACING \
				and not target.get_prompt(player).is_empty():
			best = target
			best_distance = distance
	return best


func _set_prompt(text: String) -> void:
	if text != prompt:
		prompt = text
		prompt_changed.emit(text)
