class_name DamagePacket
extends RefCounted
## One hit.

var physical: float = 0.0
## The elemental share, before the target's affinity.
var element: ElementSubtypeData
var elemental: float = 0.0
## How hard the weapon hits, for severing.
var force: float = 0.0
## The share of `physical` that landed on each hit location.
var locations: Dictionary[StringName, float] = {}
var direction: Vector3
var source_id: int = 0
var hit_part: StringName
var hit_position: Vector3
var hit_normal: Vector3
