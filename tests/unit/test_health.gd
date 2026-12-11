extends GutTest

const DELTA: float = 1.0 / 60.0

var _health: HealthComponent


func before_each() -> void:
	_health = HealthComponent.new()
	_health.regen_enabled = true
	add_child_autofree(_health)


func test_regenerates_only_after_four_quiet_seconds() -> void:
	_health.apply_damage(60.0, 0, &"torso")
	_step(239)
	assert_eq(_health.current, 40.0)
	_step(120)
	assert_eq(_health.current, 100.0)


func test_damage_restarts_the_wait() -> void:
	_health.apply_damage(30.0, 0, &"torso")
	_step(200)
	_health.apply_damage(10.0, 0, &"torso")
	_step(200)
	assert_eq(_health.current, 60.0)


func test_dies_once_and_stays_dead() -> void:
	watch_signals(_health)
	_health.apply_damage(500.0, 7, &"head")
	_health.apply_damage(500.0, 7, &"head")
	_step(600)
	assert_signal_emit_count(_health, "died", 1)
	assert_eq(_health.current, 0.0)


func _step(ticks: int) -> void:
	for i: int in ticks:
		_health.step(DELTA)
