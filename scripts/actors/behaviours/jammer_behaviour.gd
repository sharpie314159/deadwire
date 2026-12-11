class_name JammerBehaviour
extends EnemyBehaviour
## Anyone close enough loses their cyberware abilities until it dies or they leave.

func step(brain: EnemyBrain, _target: PlayerSim, players: Array[PlayerSim], _delta: float,
		_push: Vector3) -> bool:
	var enemy: EnemySim = brain.enemy
	for player: PlayerSim in players:
		if player.global_position.distance_to(enemy.global_position) <= enemy.data.special_range:
			if not player.is_jammed():
				Events.sounded.emit("Jamming field", enemy.global_position)
			player.jam()
	return false
