extends GutTest


func test_enemy_counts_follow_the_curve() -> void:
	var curve: RoundCurve = RoundCurve.new()
	assert_eq(curve.enemy_count(1), 8)
	assert_eq(curve.enemy_count(10), 37)
	assert_eq(curve.enemy_count(1, 2), 12)


func test_health_is_flat_then_compounds() -> void:
	var curve: RoundCurve = RoundCurve.new()
	assert_eq(curve.enemy_health(9), 150.0)
	assert_almost_eq(curve.enemy_health(10), 165.0, 0.01)
	assert_almost_eq(curve.enemy_health(11), 181.5, 0.01)


func test_spawns_speed_up_to_a_floor() -> void:
	var curve: RoundCurve = RoundCurve.new()
	assert_almost_eq(curve.spawn_interval(2), 1.9, 0.001)
	assert_eq(curve.spawn_interval(100), 0.35)


func test_faster_tiers_arrive_later() -> void:
	var curve: RoundCurve = RoundCurve.new()
	assert_eq(curve.tier_weights(1)[2], 0.0)
	assert_gt(curve.tier_weights(8)[2], 0.5)
	assert_gt(curve.tier_weights(15)[3], 0.0)
