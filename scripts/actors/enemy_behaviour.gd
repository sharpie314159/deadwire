@abstract
class_name EnemyBehaviour
extends RefCounted
## One enemy's special trick, added to the plain chase. Uses only what the brain and the
## simulation offer to anyone.

## Seconds until the special move is ready, and how far into it the enemy is.
var cooldown: float = 0.0
var windup: float = 0.0


static func create(id: StringName) -> EnemyBehaviour:
	match id:
		&"lobber":
			return LobberBehaviour.new()
		&"leaper":
			return LeaperBehaviour.new()
		&"screamer":
			return ScreamerBehaviour.new()
		&"frostbound":
			return FrostboundBehaviour.new()
		&"slammer":
			return SlammerBehaviour.new()
		&"healer":
			return HealerBehaviour.new()
		&"jammer":
			return JammerBehaviour.new()
	return null


## Called each tick before the plain behaviour. True when this took the tick.
func step(_brain: EnemyBrain, _target: PlayerSim, _players: Array[PlayerSim], _delta: float,
		_push: Vector3) -> bool:
	return false


## Whether a shot travelling `direction` at this location is stopped.
static func blocks(enemy: EnemySim, location: StringName, direction: Vector3,
		element: ElementSubtypeData) -> bool:
	if enemy == null or enemy.data.behaviour != &"shield" or enemy.status.is_stunned() \
			or enemy.dismember.is_severed(&"plate_shield"):
		return false
	# Arc jumps round the edge; the arms that hold it stick out.
	if element != null and element.id == &"arc":
		return false
	if String(location).contains("arm"):
		return false
	var facing: Vector3 = -enemy.global_basis.z
	return direction.dot(facing) < -0.4
