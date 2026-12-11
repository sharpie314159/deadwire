class_name HealerBehaviour
extends EnemyBehaviour
## Hangs back and patches up the Wired around it. Kill it first.

const RADIUS: float = 9.0
const SHARE: float = 0.3
const KEEP_AWAY: float = 7.0


func step(brain: EnemyBrain, target: PlayerSim, _players: Array[PlayerSim], delta: float,
		push: Vector3) -> bool:
	var enemy: EnemySim = brain.enemy
	cooldown = maxf(cooldown - delta, 0.0)
	if enemy.allies == null:
		return false
	var hurt: Array[EnemySim] = []
	var company: bool = false
	for other: EnemySim in enemy.allies.enemies:
		if other == enemy or other.is_dead() or other.data is BossData \
				or other.data.behaviour == &"healer" \
				or other.global_position.distance_to(enemy.global_position) > RADIUS:
			continue
		company = true
		if other.health.current < other.health.maximum():
			hurt.append(other)
	if cooldown <= 0.0 and not hurt.is_empty():
		cooldown = enemy.data.special_cooldown
		for other: EnemySim in hurt:
			other.health.heal(other.health.maximum() * SHARE)
		Events.sounded.emit("Mending", enemy.global_position)
	# With nobody left to tend, it fights like the rest.
	if target == null or not company or brain.flat_distance(target.global_position) > KEEP_AWAY:
		return false
	brain.stand(delta, push)
	brain.face(target.global_position)
	return true
