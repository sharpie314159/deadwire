class_name PartData
extends Resource
## One severable part of an enemy.

@export var id: StringName
## The part this hangs from. Severing that one takes this with it.
@export var parent: StringName
## Damage the part soaks, as a share of the enemy's full health.
@export var health_fraction: float = 0.25
## The least weapon force that can take it off. Weaker hits only wound.
@export var sever_force: float = 1.0
## Only comes off with the killing blow (the whole head).
@export var needs_kill: bool = false
