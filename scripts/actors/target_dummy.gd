class_name TargetDummy
extends Node3D
## A practice target with hit zones. Falls when killed, then stands up again.

@export var health: HealthComponent
@export var hitboxes: Node3D
@export var body: StaticBody3D
@export var respawn_seconds: float = 3.0

var _respawn_ticks: int = 0


func _ready() -> void:
	for child: Node in hitboxes.get_children():
		var hitbox: HitboxComponent = child as HitboxComponent
		hitbox.owner_id = get_instance_id()
	health.died.connect(_on_died)


func _physics_process(delta: float) -> void:
	if _respawn_ticks == 0:
		if health.is_dead():
			_respawn_ticks = roundi(respawn_seconds / delta)
		return
	_respawn_ticks -= 1
	if _respawn_ticks == 0:
		health.reset()
		_set_standing(true)


func _on_died(_killer_id: int) -> void:
	_set_standing(false)


func _set_standing(standing: bool) -> void:
	visible = standing
	for child: Node in hitboxes.get_children():
		var hitbox: HitboxComponent = child as HitboxComponent
		hitbox.set_deferred(&"monitorable", standing)
		var shape: CollisionShape3D = hitbox.get_child(0) as CollisionShape3D
		shape.set_deferred(&"disabled", not standing)
	var body_shape: CollisionShape3D = body.get_child(0) as CollisionShape3D
	body_shape.set_deferred(&"disabled", not standing)
