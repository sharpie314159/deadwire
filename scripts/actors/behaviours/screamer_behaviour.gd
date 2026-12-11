class_name ScreamerBehaviour
extends EnemyBehaviour
## Its scream knocks players out of their aim and drives the Wired around it to a sprint.

const WINDUP_SECONDS: float = 0.9
const STAGGER_RADIUS: float = 10.0
const STAGGER_SECONDS: float = 1.2
const HASTE_SECONDS: float = 5.0


func step(brain: EnemyBrain, target: PlayerSim, players: Array[PlayerSim], delta: float,
		push: Vector3) -> bool:
	var enemy: EnemySim = brain.enemy
	cooldown = maxf(cooldown - delta, 0.0)
	if target == null:
		return false
	if windup <= 0.0:
		if cooldown > 0.0 \
				or brain.flat_distance(target.global_position) > enemy.data.special_range:
			return false
		windup = WINDUP_SECONDS
		brain.attack_started.emit()
		Events.sounded.emit("Screech", enemy.global_position)
	brain.stand(delta, push)
	brain.face(target.global_position)
	windup -= delta
	if windup > 0.0:
		return true
	cooldown = enemy.data.special_cooldown
	for player: PlayerSim in players:
		if player.global_position.distance_to(enemy.global_position) <= STAGGER_RADIUS:
			player.stagger(STAGGER_SECONDS)
	if enemy.allies != null:
		for other: EnemySim in enemy.allies.enemies:
			if other != enemy and not other.is_dead() \
					and other.global_position.distance_to(enemy.global_position) <= STAGGER_RADIUS:
				other.haste_left = HASTE_SECONDS
	return true
