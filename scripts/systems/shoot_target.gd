class_name ShootTarget
extends Area3D
## A small secret that counts once when shot.

signal shot(trigger_id: StringName)

@export var trigger_id: StringName

var done: bool = false


func _ready() -> void:
	collision_layer = HitboxComponent.HITBOX_LAYER_BIT
	collision_mask = 0
	monitoring = false


func hit() -> void:
	if done or not NetSession.is_authority():
		return
	done = true
	shot.emit(trigger_id)
