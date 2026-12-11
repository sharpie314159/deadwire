class_name SlammerBehaviour
extends EnemyBehaviour
## A slow brute that brings both fists down on the floor around it.

const WINDUP_SECONDS: float = 1.0
const RADIUS: float = 3.2


func step(brain: EnemyBrain, target: PlayerSim, players: Array[PlayerSim], delta: float,
		push: Vector3) -> bool:
	var enemy: EnemySim = brain.enemy
	cooldown = maxf(cooldown - delta, 0.0)
	if windup <= 0.0:
		if target == null or cooldown > 0.0 or enemy.dismember.arms_lost() >= 2 \
				or brain.flat_distance(target.global_position) > enemy.data.special_range:
			return false
		windup = WINDUP_SECONDS
		brain.attack_started.emit()
		Events.sounded.emit("Heavy wind-up", enemy.global_position)
	brain.stand(delta, push)
	windup -= delta
	if windup > 0.0:
		return true
	cooldown = enemy.data.special_cooldown
	Events.sounded.emit("Slam", enemy.global_position)
	for player: PlayerSim in players:
		var offset: Vector3 = player.global_position - enemy.global_position
		# A jump clears it.
		if Vector2(offset.x, offset.z).length() <= RADIUS and offset.y < 0.4:
			player.health.apply_damage(enemy.data.special_damage, enemy.net_id, &"torso")
	return true
