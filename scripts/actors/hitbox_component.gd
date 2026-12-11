class_name HitboxComponent
extends Area3D
## A damageable part of an actor, on the hitbox physics layer.

## The physics layer bullets look for.
const HITBOX_LAYER_BIT: int = 1 << 3
const HEAD: StringName = &"head"
const TORSO: StringName = &"torso"
const ARM: StringName = &"arm"
const LEG: StringName = &"leg"

@export var part: StringName = TORSO
@export var health: HealthComponent
## Where on the body this is, for severing. Empty on things that cannot lose parts.
@export var location: StringName
## Set by the owner when it can lose parts.
var dismember: DismemberComponent
## Who owns this hitbox, for events.
var owner_id: int = 0
