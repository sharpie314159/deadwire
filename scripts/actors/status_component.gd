class_name StatusComponent
extends RefCounted
## One enemy's elemental state: buildup per element and the single active status.

const THRESHOLD: float = 100.0
## Buildup lost per second.
const DECAY: float = 15.0
const REACTION_COOLDOWN: float = 4.0

## Element id to buildup.
var buildup: Dictionary[StringName, float] = {}
var active: ElementSubtypeData
var seconds_left: float = 0.0
var stun_left: float = 0.0
var reaction_left: float = 0.0
## Who applied the active status, for kills over time.
var source_id: int = 0


func clear() -> void:
	buildup.clear()
	active = null
	seconds_left = 0.0
	stun_left = 0.0
	reaction_left = 0.0
	source_id = 0


## True when this hit fills the bar and the status begins.
func add(subtype: ElementSubtypeData, amount: float, source: int) -> bool:
	var element: StringName = subtype.element.id
	var total: float = buildup.get(element, 0.0) + amount
	if total < THRESHOLD:
		buildup[element] = total
		return false
	buildup[element] = 0.0
	active = subtype
	seconds_left = subtype.status.seconds
	stun_left = subtype.status.stun_seconds
	source_id = source
	return true


func step(delta: float) -> void:
	reaction_left = maxf(reaction_left - delta, 0.0)
	stun_left = maxf(stun_left - delta, 0.0)
	for element: StringName in buildup:
		buildup[element] = maxf(buildup[element] - DECAY * delta, 0.0)
	if active == null:
		return
	seconds_left -= delta
	if seconds_left <= 0.0:
		active = null


func status_id() -> StringName:
	return &"" if active == null else active.status.id


func speed_multiplier() -> float:
	if stun_left > 0.0:
		return 0.0
	return 1.0 if active == null else active.status.speed_multiplier


func is_stunned() -> bool:
	return stun_left > 0.0


func blocks_blink() -> bool:
	return active != null and active.status.stops_blinking
