class_name LobberBehaviour
extends EnemyBehaviour
## Stands off and lobs corrosive globs until the sac on its jaw is shot away.

const WINDUP_SECONDS: float = 0.8
const CLOSEST: float = 4.0


func step(brain: EnemyBrain, target: PlayerSim, _players: Array[PlayerSim], delta: float,
		push: Vector3) -> bool:
	var enemy: EnemySim = brain.enemy
	cooldown = maxf(cooldown - delta, 0.0)
	if target == null or enemy.lobs == null or enemy.dismember.is_severed(&"jaw"):
		windup = 0.0
		return false
	var distance: float = brain.flat_distance(target.global_position)
	if windup <= 0.0:
		if cooldown > 0.0 or distance > enemy.data.special_range or distance < CLOSEST \
				or not brain.can_see(target):
			return false
		windup = WINDUP_SECONDS
		brain.attack_started.emit()
	brain.stand(delta, push)
	brain.face(target.global_position)
	windup -= delta
	if windup <= 0.0:
		var mouth: Vector3 = enemy.global_position + Vector3.UP * 1.5
		enemy.lobs.lob(mouth, target.global_position, enemy.data.special_damage)
		cooldown = enemy.data.special_cooldown
	return true
