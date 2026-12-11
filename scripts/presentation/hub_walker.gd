class_name HubWalker
extends Node3D
## A civilian strolling a short loop. Pure scenery: no collision, no rules.

@export var target: Vector3
@export var speed: float = 1.0

var _from: Vector3
var _time: float = 0.0


func _ready() -> void:
	_from = position
	_time = randf() * 20.0


func _process(delta: float) -> void:
	_time += delta
	var length: float = maxf(_from.distance_to(target), 0.1)
	var along: float = pingpong(_time * speed, length) / length
	var before: Vector3 = position
	position = _from.lerp(target, along) + Vector3.UP * absf(sin(_time * 7.0)) * 0.04
	var heading: Vector3 = position - before
	if Vector2(heading.x, heading.z).length() > 0.001:
		rotation.y = atan2(-heading.x, -heading.z)
