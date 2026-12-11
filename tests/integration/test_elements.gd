extends GutTest
## Affinities, buildup, statuses, reactions and hazards.

var system: ElementSystem
var registry: EnemyRegistry


func before_each() -> void:
	system = ElementSystem.new()
	system.chart = load("res://data/elements/element_chart.tres")
	add_child_autofree(system)
	registry = EnemyRegistry.new()
	add_child_autofree(registry)
	system.enemies = registry


func _subtype(id: String) -> ElementSubtypeData:
	return load("res://data/elements/subtype_%s.tres" % id)


func _enemy(id: String, at: Vector3 = Vector3.ZERO, net_id: int = 1000) -> EnemySim:
	var data: EnemyData = load("res://data/enemies/enemy_%s.tres" % id)
	var enemy: EnemySim = data.scene.instantiate()
	add_child_autofree(enemy)
	enemy.reset_for_spawn(net_id, data, 1000.0, 1.4, at, null)
	registry.add(enemy)
	return enemy


func test_all_fifteen_subtypes_load() -> void:
	var ids: PackedStringArray = []
	for file: String in DirAccess.get_files_at("res://data/elements"):
		if file.begins_with("subtype_"):
			var subtype: ElementSubtypeData = load("res://data/elements/" + file.trim_suffix(".remap"))
			assert_not_null(subtype.element, file)
			assert_not_null(subtype.status, file)
			ids.append(String(subtype.id))
	assert_eq(ids.size(), 15)


func test_affinity_is_capped_and_plasma_ignores_resistance() -> void:
	var chart: ElementChart = system.chart
	assert_eq(chart.multiplier(&"scuttler", _subtype("incendiary")), 1.5)
	assert_eq(chart.multiplier(&"plated_husk", _subtype("incendiary")), 0.5)
	assert_eq(chart.multiplier(&"plated_husk", _subtype("plasma")), 1.0)
	assert_eq(chart.multiplier(&"husk", _subtype("incendiary")), 1.0)


func test_buildup_triggers_a_status_that_does_damage() -> void:
	var enemy: EnemySim = _enemy("husk")
	for i: int in 5:
		system.apply(enemy, _subtype("incendiary"), 1.0, 1)
	assert_eq(enemy.status.status_id(), &"burning")
	var before: float = enemy.health.current
	for i: int in 70:
		system.step(1.0 / 60.0)
	assert_lt(enemy.health.current, before - 20.0)


func test_frost_stuns_then_slows() -> void:
	var enemy: EnemySim = _enemy("husk")
	for i: int in 6:
		system.apply(enemy, _subtype("frost"), 1.0, 1)
	assert_true(enemy.status.is_stunned())
	assert_eq(enemy.status.speed_multiplier(), 0.0)
	for i: int in 100:
		system.step(1.0 / 60.0)
	assert_eq(enemy.status.speed_multiplier(), 0.45)


func test_soaked_enemies_conduct_to_their_neighbours() -> void:
	var enemy: EnemySim = _enemy("husk")
	var neighbour: EnemySim = _enemy("husk", Vector3(2, 0, 0), 1001)
	for i: int in 3:
		system.apply(enemy, _subtype("soak"), 1.0, 1)
	assert_eq(enemy.status.status_id(), &"wet")
	watch_signals(system)
	system.apply(enemy, _subtype("arc"), 10.0, 1)
	assert_signal_emitted(system, "reacted")
	assert_lt(neighbour.health.current, 1000.0)
	neighbour.health.reset()
	system.apply(enemy, _subtype("arc"), 10.0, 1)
	assert_eq(neighbour.health.current, 1000.0, "A reaction has a cooldown")


func test_corrosive_strips_plates() -> void:
	var enemy: EnemySim = _enemy("plated_husk")
	for i: int in 4:
		system.apply(enemy, _subtype("corrosive"), 1.0, 1)
	for i: int in 300:
		system.step(1.0 / 60.0)
	assert_eq(enemy.dismember.plate_on(&"head"), &"")


func test_a_shot_hazard_bursts_once_until_it_recovers() -> void:
	var enemy: EnemySim = _enemy("husk")
	var hazard: Hazard = Hazard.new()
	hazard.mode = Hazard.Mode.SHOT
	hazard.subtype = _subtype("shock")
	hazard.damage = 100.0
	add_child_autofree(hazard)
	system.add_hazard(hazard)
	hazard.set_off()
	hazard.set_off()
	assert_eq(enemy.health.current, 900.0)
	assert_eq(enemy.status.status_id(), &"shocked")
