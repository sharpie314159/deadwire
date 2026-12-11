class_name MatchStats
extends RefCounted
## What happened in one match, for the end screen and progression.

var kills: int = 0
var headshots: int = 0
var melee_kills: int = 0


func count(zone: StringName) -> void:
	kills += 1
	if zone == HitboxComponent.HEAD:
		headshots += 1
	elif zone == &"melee":
		melee_kills += 1
