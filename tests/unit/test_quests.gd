extends GutTest
## Quest steps: triggers, power gates, defending and bosses.

var director: QuestDirector
var map: GameMap


func before_each() -> void:
	map = GameMap.new()
	map.powered = false
	add_child_autofree(map)
	director = QuestDirector.new()
	add_child_autofree(director)
	director.map = map
	var quests: Array[QuestData] = [
		load("res://data/quests/counter_signal.tres"),
		load("res://data/quests/static_lance.tres"),
	]
	director.setup(quests)


func test_steps_come_in_order_and_each_trigger_counts_once() -> void:
	assert_false(director.wants(&"uplink_dish"), "Shards first")
	director.fire(&"shard_atrium")
	director.fire(&"shard_atrium")
	director.fire(&"shard_drains")
	assert_eq(director.current_step(&"counter_signal").id, &"shards")
	director.fire(&"shard_spire")
	assert_eq(director.current_step(&"counter_signal").id, &"dish")


func test_the_dish_needs_power_then_the_broadcast_is_defended() -> void:
	for shard: StringName in [&"shard_atrium", &"shard_drains", &"shard_spire"]:
		director.fire(shard)
	assert_false(director.wants(&"uplink_dish"))
	map.turn_on_power()
	director.fire(&"uplink_dish")
	watch_signals(director)
	director.fire(&"uplink_console")
	assert_false(director.wants(&"uplink_console"), "Already running")
	for i: int in 61:
		director.step(1.0)
	assert_eq(director.current_step(&"counter_signal").id, &"choir")
	assert_signal_emitted(director, "boss_wanted")
	var boss: EnemyData = director.current_step(&"counter_signal").boss
	Events.enemy_died.emit(boss, Vector3.ZERO, 1)
	assert_null(director.current_step(&"counter_signal"))
	assert_has(director.earned, &"camo_ghost_signal")


func test_the_lance_is_a_side_quest_reward_only() -> void:
	var cache_pool: String = FileAccess.get_file_as_string("res://scenes/maps/lantern_row/lantern_row.tscn")
	assert_false(cache_pool.contains("weapon_static_lance"))
	var quest: QuestData = load("res://data/quests/static_lance.tres")
	assert_eq(quest.reward_weapon.id, &"static_lance")
