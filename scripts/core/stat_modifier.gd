class_name StatModifier
extends Resource
## One change to one stat.

enum Op { ADD, MULTIPLY, OVERRIDE }
enum Source { CYBERWARE, CLINIC, SKILL_TREE, SALVAGE, ATTACHMENT_STAT, ELEMENT, MEAL, OTHER }

@export var stat_id: StringName
@export var op: Op = Op.ADD
## ADD: flat amount. MULTIPLY: fraction, so 0.33 means +33%. OVERRIDE: the new value.
@export var value: float = 0.0
@export var source_id: StringName
@export var source_type: Source = Source.OTHER
## If set, the modifier applies only while the stack has this tag, e.g. &"while_sliding".
@export var condition: StringName


static func create(stat: StringName, operation: Op, amount: float, source: StringName,
		type: Source = Source.OTHER) -> StatModifier:
	var modifier: StatModifier = StatModifier.new()
	modifier.stat_id = stat
	modifier.op = operation
	modifier.value = amount
	modifier.source_id = source
	modifier.source_type = type
	return modifier
