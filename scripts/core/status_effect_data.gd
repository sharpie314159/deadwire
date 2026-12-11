class_name StatusEffectData
extends Resource
## What happens to an enemy once an element's buildup fills.

@export var id: StringName
@export var seconds: float = 4.0
@export var damage_per_second: float = 0.0
## Share of the damage over time taken as a fraction of maximum health instead.
@export var max_health_per_second: float = 0.0
## Movement multiplier while it lasts.
@export var speed_multiplier: float = 1.0
## Seconds the enemy cannot move or attack, from the moment it starts.
@export var stun_seconds: float = 0.0
## Metres thrown back when it starts.
@export var knockback: float = 0.0
## Pulls others within this radius towards the victim.
@export var pull_radius: float = 0.0
## Spreads the buildup to others within this radius.
@export var spread_radius: float = 0.0
## Damage per second to armour plates.
@export var plate_damage_per_second: float = 0.0
@export var stops_blinking: bool = false
