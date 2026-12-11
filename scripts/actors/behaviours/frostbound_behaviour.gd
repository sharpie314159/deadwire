class_name FrostboundBehaviour
extends EnemyBehaviour
## Slowed by its crust of ice, until fire takes the ice off.

const THAWED: float = 1.4

var _thawed: bool = false


func step(brain: EnemyBrain, _target: PlayerSim, _players: Array[PlayerSim], _delta: float,
		_push: Vector3) -> bool:
	var enemy: EnemySim = brain.enemy
	if not _thawed and enemy.status.status_id() == &"burning":
		_thawed = true
		enemy.speed *= THAWED
	return false
