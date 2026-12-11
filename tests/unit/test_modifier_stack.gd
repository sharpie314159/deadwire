extends GutTest

const SPEED: StringName = StatIds.MOVE_WALK_SPEED

var _stack: ModifierStack


func before_each() -> void:
	_stack = autofree(ModifierStack.new())


func test_adds_then_summed_multipliers() -> void:
	_add(StatModifier.Op.MULTIPLY, 0.5, &"a")
	_add(StatModifier.Op.ADD, 1.0, &"b")
	_add(StatModifier.Op.MULTIPLY, 0.25, &"c")
	assert_almost_eq(_stack.get_stat(SPEED, 3.0), 7.0, 0.001)


func test_override_wins_until_its_source_is_removed() -> void:
	_add(StatModifier.Op.ADD, 1.0, &"a")
	_add(StatModifier.Op.OVERRIDE, 2.0, &"b")
	assert_eq(_stack.get_stat(SPEED, 5.0), 2.0)
	_stack.remove_source(&"b")
	assert_eq(_stack.get_stat(SPEED, 5.0), 6.0)


func test_conditions_follow_tags() -> void:
	var modifier: StatModifier = StatModifier.create(SPEED, StatModifier.Op.ADD, 2.0, &"a")
	modifier.condition = &"while_sliding"
	_stack.add(modifier)
	assert_eq(_stack.get_stat(SPEED, 5.0), 5.0)
	_stack.set_tag(&"while_sliding", true)
	assert_eq(_stack.get_stat(SPEED, 5.0), 7.0)


func test_pure_ruleset_ignores_skill_tree_only() -> void:
	_add(StatModifier.Op.ADD, 1.0, &"skill", StatModifier.Source.SKILL_TREE)
	_add(StatModifier.Op.ADD, 2.0, &"clinic", StatModifier.Source.CLINIC)
	_stack.pure_ruleset = true
	assert_eq(_stack.get_stat(SPEED, 5.0), 7.0)


func _add(op: StatModifier.Op, value: float, source: StringName,
		type: StatModifier.Source = StatModifier.Source.OTHER) -> void:
	_stack.add(StatModifier.create(SPEED, op, value, source, type))
