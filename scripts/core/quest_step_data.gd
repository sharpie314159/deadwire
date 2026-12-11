class_name QuestStepData
extends Resource
## One step of a quest: fire some triggers, hold a spot, or kill a named enemy.

enum Kind { TRIGGERS, DEFEND, BOSS }

@export var id: StringName
## Shown when the step becomes current.
@export var hint: String
@export var kind: Kind = Kind.TRIGGERS
## TRIGGERS: the ids that count. DEFEND: the id that starts it. BOSS: where it appears.
@export var triggers: Array[StringName] = []
@export var defend_seconds: float = 60.0
## BOSS: who has to die.
@export var boss: EnemyData
@export var needs_power: bool = false
## TRIGGERS: a choice. The first one fired finishes the step.
@export var any_one: bool = false
## Choice steps: the cosmetic and the words that go with each trigger, in order.
@export var outcome_cosmetics: PackedStringArray = []
@export var outcome_lines: PackedStringArray = []
