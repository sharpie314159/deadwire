extends GutTest

const DELTA: float = 1.0 / 60.0
const TALLY: WeaponData = preload("res://data/weapons/weapon_tally9.tres")

var _weapons: WeaponController
var _state: WeaponState


func before_each() -> void:
	var inventory: InventoryComponent = InventoryComponent.new()
	autofree(inventory)
	_state = WeaponState.create(ResolvedWeapon.from_data(TALLY))
	inventory.give(_state)
	_weapons = WeaponController.new()
	autofree(_weapons)
	_weapons.inventory = inventory


func test_semi_automatic_fires_once_per_press() -> void:
	assert_eq(_step(PlayerCommand.Flag.FIRE), WeaponController.Action.FIRE)
	for i: int in 30:
		assert_eq(_step(PlayerCommand.Flag.FIRE), WeaponController.Action.NONE)
	_step(0)
	assert_eq(_step(PlayerCommand.Flag.FIRE), WeaponController.Action.FIRE)
	assert_eq(_state.ammo, 10)


func test_reload_takes_from_the_reserve() -> void:
	_state.ammo = 3
	_step(PlayerCommand.Flag.RELOAD)
	assert_true(_weapons.is_reloading())
	assert_eq(_step(PlayerCommand.Flag.FIRE), WeaponController.Action.NONE)
	_idle(90)
	assert_eq(_state.ammo, 12)
	assert_eq(_state.reserve, 15)


func test_firing_empty_reloads_what_is_left() -> void:
	_state.ammo = 0
	_state.reserve = 5
	assert_eq(_step(PlayerCommand.Flag.FIRE), WeaponController.Action.NONE)
	_idle(90)
	assert_eq(_state.ammo, 5)
	assert_eq(_state.reserve, 0)


func test_knife_interrupts_a_reload() -> void:
	_state.ammo = 3
	_step(PlayerCommand.Flag.RELOAD)
	assert_eq(_step(PlayerCommand.Flag.MELEE), WeaponController.Action.MELEE)
	assert_false(_weapons.is_reloading())
	_idle(90)
	assert_eq(_state.ammo, 3)


func test_damage_zones_and_falloff() -> void:
	var weapon: ResolvedWeapon = _state.weapon
	assert_eq(DamageCalculator.compute(weapon, HitboxComponent.TORSO, 5.0), 40.0)
	assert_eq(DamageCalculator.compute(weapon, HitboxComponent.HEAD, 5.0), 100.0)
	assert_eq(DamageCalculator.compute(weapon, HitboxComponent.LEG, 5.0), 30.0)
	assert_almost_eq(DamageCalculator.compute(weapon, HitboxComponent.TORSO, 60.0), 24.0, 0.001)


func test_resolving_does_not_share_stats_with_the_data() -> void:
	_state.weapon.stats.set_value(StatIds.WEAPON_DAMAGE, 999.0)
	assert_eq(TALLY.stats.get_value(StatIds.WEAPON_DAMAGE), 40.0)


func test_shotgun_loads_one_shell_at_a_time() -> void:
	var state: WeaponState = _take_shotgun(2)
	_step(PlayerCommand.Flag.RELOAD)
	_idle(30)
	assert_eq(state.ammo, 3)
	assert_true(_weapons.is_reloading())
	_idle(90)
	assert_eq(state.ammo, 6)
	assert_eq(state.reserve, 26)
	assert_false(_weapons.is_reloading())


func test_firing_interrupts_a_shell_reload() -> void:
	var state: WeaponState = _take_shotgun(2)
	_step(PlayerCommand.Flag.RELOAD)
	_idle(30)
	assert_eq(_step(PlayerCommand.Flag.FIRE), WeaponController.Action.FIRE)
	assert_false(_weapons.is_reloading())
	assert_eq(state.ammo, 2)


func test_firing_on_empty_shoots_after_the_first_shell() -> void:
	var state: WeaponState = _take_shotgun(0)
	_step(PlayerCommand.Flag.RELOAD)
	_step(0)
	_step(PlayerCommand.Flag.FIRE)
	var fired: bool = false
	for i: int in 40:
		fired = _step(0) == WeaponController.Action.FIRE or fired
	assert_true(fired)
	assert_eq(state.ammo, 0)


func test_hornet_is_automatic_and_animated() -> void:
	var data: WeaponData = load("res://data/weapons/weapon_hornet.tres")
	assert_eq(data.fire_mode, WeaponData.FireMode.AUTO)
	var model: Node = data.view_model.instantiate()
	add_child_autofree(model)
	var animator: AnimationPlayer = model.find_child("AnimationPlayer", true, false)
	assert_not_null(animator)
	for animation: StringName in [&"draw", &"fire", &"reload", &"reload_empty"]:
		assert_true(animator.has_animation(animation), animation)


func _take_shotgun(ammo: int) -> WeaponState:
	var data: WeaponData = load("res://data/weapons/weapon_breaker.tres")
	var state: WeaponState = WeaponState.create(ResolvedWeapon.from_data(data))
	_weapons.inventory.give(state)
	state.ammo = ammo
	return state


func _step(buttons: int) -> WeaponController.Action:
	var command: PlayerCommand = PlayerCommand.new()
	command.buttons = buttons
	return _weapons.step(command, DELTA)


func _idle(ticks: int) -> void:
	for i: int in ticks:
		_step(0)
