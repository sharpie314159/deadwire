extends GutTest

var _economy: Economy


func before_each() -> void:
	var node: Economy = Economy.new()
	add_child_autofree(node)
	_economy = node
	_economy.setup(EconomyConfig.new(), [1] as Array[int])


func test_starts_with_five_hundred() -> void:
	assert_eq(_economy.get_points(1), 500)


func test_points_per_hit_and_kind_of_kill() -> void:
	Events.damage_dealt.emit(1, 9, &"torso", false)
	assert_eq(_economy.get_points(1), 510)
	Events.damage_dealt.emit(1, 9, &"torso", true)
	assert_eq(_economy.get_points(1), 570)
	Events.damage_dealt.emit(1, 9, &"head", true)
	assert_eq(_economy.get_points(1), 670)
	Events.damage_dealt.emit(1, 9, &"melee", true)
	assert_eq(_economy.get_points(1), 800)


func test_cannot_overspend() -> void:
	assert_false(_economy.try_purchase(1, 501))
	assert_false(_economy.try_purchase(1, -5))
	assert_true(_economy.try_purchase(1, 500))
	assert_eq(_economy.get_points(1), 0)


func test_repair_points_are_capped_per_round() -> void:
	for i: int in 9:
		_economy.award_repair(1)
	assert_eq(_economy.get_points(1), 550)
	Events.round_started.emit(2)
	_economy.award_repair(1)
	assert_eq(_economy.get_points(1), 560)
