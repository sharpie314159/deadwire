class_name DamageZone
extends Area3D
## Hurts players standing in it. Test-map tool until enemies exist.

@export var damage_per_second: float = 40.0


func _physics_process(delta: float) -> void:
	for body: Node3D in get_overlapping_bodies():
		var player: PlayerSim = body as PlayerSim
		if player != null:
			player.health.apply_damage(damage_per_second * delta, 0, &"hazard")
