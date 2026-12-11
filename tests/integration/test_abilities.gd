extends GutTest
## Charge, Static, abilities and unlocked moves.

const PLAYER: PackedScene = preload("res://scenes/actors/player/player.tscn")
const TICK: float = 1.0 / 60.0

var player: PlayerSim
var system: AbilitySystem


func before_each() -> void:
	player = PLAYER.instantiate()
	add_child_autofree(player)
	system = AbilitySystem.new()
	add_child_autofree(system)
	system.register(player)


func _implant(id: String) -> CyberwareData:
	return load("res://data/cyberware/%s.tres" % id)


func test_an_active_costs_charge_and_raises_static() -> void:
	player.cyberware.equip(_implant("adrenal_pump"), 1)
	player.health.apply_damage(60.0, 0, &"torso")
	var command: PlayerCommand = PlayerCommand.new()
	command.buttons = PlayerCommand.Flag.ABILITY_1
	player.cyberware.step(command, TICK)
	assert_lt(player.cyberware.charge, 61.0)
	assert_gt(player.cyberware.static_level, 0.0)
	for i: int in 120:
		system.step(TICK)
	assert_gt(player.health.current, 80.0)


func test_a_hack_with_no_target_costs_nothing() -> void:
	player.cyberware.equip(_implant("hack_arc_jolt"), 1)
	player.cyberware.activate(0)
	assert_eq(player.cyberware.charge, CyberwareComponent.MAX_CHARGE)


func test_heavy_chrome_settles_into_static_that_adds_damage() -> void:
	for id: String in ["tempo_governor", "rapid_pulse", "razor_rails", "shock_boots"]:
		player.cyberware.equip(_implant(id), 1)
	var command: PlayerCommand = PlayerCommand.new()
	for i: int in 3000:
		player.cyberware.step(command, TICK)
	assert_eq(player.cyberware.band(), CyberwareComponent.Band.OVERDRIVE)
	assert_gt(player.modifiers.get_stat(StatIds.WEAPON_DAMAGE, 100.0), 100.0)
	player.cyberware.tune_up()
	assert_eq(player.cyberware.band(), CyberwareComponent.Band.CLEAN)


func test_tiers_raise_the_effect() -> void:
	player.cyberware.install(_implant("subdermal_plating"))
	assert_eq(player.health.maximum(), 150.0)
	player.cyberware.install(_implant("subdermal_plating"))
	assert_eq(player.health.maximum(), 175.0)


func test_last_breath_saves_once() -> void:
	player.health.last_breath = true
	player.health.apply_damage(500.0, 0, &"torso")
	assert_eq(player.health.current, 1.0)
	player.health.protected_ticks = 0
	player.health.apply_damage(500.0, 0, &"torso")
	assert_true(player.health.is_dead())
