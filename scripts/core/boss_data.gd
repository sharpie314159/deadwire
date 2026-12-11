class_name BossData
extends EnemyData
## A boss: an enemy with named attacks, phases and a weak point.

@export var title: String
@export var attacks: Array[BossAttackData] = []
## Health fractions at which the next phase begins, highest first.
@export var phase_thresholds: PackedFloat32Array = [0.66, 0.33]
## Hit location that takes head damage.
@export var weak_location: StringName = &"head"
@export var weak_hint: String
## Affinity worn in each phase, as ids in the element chart. Empty keeps its own.
@export var phase_affinities: PackedStringArray = []
## Fights alongside, sharing one health pool; close together they shield each other.
@export var twin: BossData
