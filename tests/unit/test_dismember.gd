extends GutTest

const DATA: DismemberData = preload("res://data/enemies/dismember_husk.tres")
const HEALTH: float = 150.0

var body: DismemberComponent


func before_each() -> void:
	body = DismemberComponent.new()
	add_child_autofree(body)
	body.reset(DATA, HEALTH)


func test_weak_force_only_wounds() -> void:
	_hit(&"upper_arm_l", 500.0, 1.0)
	assert_false(body.is_severed(&"upper_arm_l"))
	_hit(&"upper_arm_l", 1.0, 3.0)
	assert_true(body.is_severed(&"upper_arm_l"), "a forceful hit finishes a wrecked part")


func test_upper_arm_takes_the_forearm() -> void:
	_hit(&"upper_arm_r", 500.0, 3.0)
	assert_true(body.is_severed(&"forearm_r"))
	assert_eq(body.arms_lost(), 1)
	assert_eq(body.damage_multiplier(), 0.75)
	assert_eq(body.tear_time_multiplier(), 1.5)


func test_losing_both_arms_shortens_reach() -> void:
	_hit(&"forearm_l", 500.0, 1.0)
	_hit(&"forearm_r", 500.0, 1.0)
	assert_eq(body.arms_lost(), 2)
	assert_lt(body.reach_multiplier(), 1.0)


func test_one_shin_limps_and_a_thigh_crawls() -> void:
	_hit(&"shin_l", 500.0, 1.0)
	assert_false(body.is_crawling())
	assert_eq(body.speed_multiplier(), 0.6)
	_hit(&"thigh_r", 500.0, 3.0)
	assert_true(body.is_crawling())
	assert_eq(body.speed_multiplier(), 0.35)


func test_head_only_comes_off_with_the_kill() -> void:
	_hit(&"head", 500.0, 3.0)
	assert_false(body.is_severed(&"head"))
	assert_true(body.is_severed(&"crown"), "damage stages show on the way")
	_hit(&"head", 10.0, 3.0, true)
	assert_true(body.is_severed(&"head"))


func test_reset_restores_every_part() -> void:
	_hit(&"thigh_l", 500.0, 3.0)
	body.reset(DATA, HEALTH)
	assert_eq(body.severed_mask, 0)
	assert_false(body.is_crawling())


func _hit(location: StringName, damage: float, force: float, killed: bool = false) -> void:
	body.apply_hit(location, damage, force, killed, Vector3.ZERO, Vector3.FORWARD)
