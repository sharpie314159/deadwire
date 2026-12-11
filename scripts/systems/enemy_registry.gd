class_name EnemyRegistry
extends Node
## Enemies in play, including those still falling.

const SPACING: float = 0.7
const PUSH_SPEED: float = 2.0

var enemies: Array[EnemySim] = []


func add(enemy: EnemySim) -> void:
	enemies.append(enemy)


func remove(enemy: EnemySim) -> void:
	enemies.erase(enemy)


func alive_count() -> int:
	var count: int = 0
	for enemy: EnemySim in enemies:
		if not enemy.is_dead():
			count += 1
	return count


## A velocity that moves an enemy away from neighbours standing too close.
func separation(of: EnemySim) -> Vector3:
	var push: Vector3 = Vector3.ZERO
	for other: EnemySim in enemies:
		if other == of or other.is_dead():
			continue
		var away: Vector3 = of.global_position - other.global_position
		away.y = 0.0
		var distance: float = away.length()
		if distance < SPACING:
			if distance < 0.01:
				away = Vector3.RIGHT.rotated(Vector3.UP, of.net_id)
			push += away.normalized() * (1.0 - distance / SPACING)
	return push * PUSH_SPEED
