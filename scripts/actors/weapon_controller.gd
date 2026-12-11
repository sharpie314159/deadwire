class_name WeaponController
extends Node
## Decides when the player's command becomes a shot or a knife swing. Tick-based;
## the hit itself is resolved by CombatResolver.

signal reload_started(seconds: float)
signal reload_ended
## One round went in during a shell-by-shell reload.
signal shell_loaded
signal ammo_changed(ammo: int, reserve: int)

enum Action { NONE, FIRE, MELEE }

## How long an early press of a semi-automatic is remembered.
const FIRE_BUFFER_TICKS: int = 6
const MELEE_COOLDOWN_SECONDS: float = 0.6

@export var inventory: InventoryComponent
@export var modifiers: ModifierStack

var reload_ticks: int = 0
## How far into aiming down the sights, 0 to 1.
var aim_amount: float = 0.0
## False while weapons are holstered, as in the hub.
var enabled: bool = true

var _cooldown_ticks: int = 0
var _melee_ticks: int = 0
var _fire_buffer: int = 0
var _previous_buttons: int = 0
## Shots still owed to the current burst.
var _burst_left: int = 0
## Fire was pressed on an empty gun mid-reload: shoot once a round is in.
var _fire_queued: bool = false


func is_reloading() -> bool:
	return reload_ticks > 0


func step(command: PlayerCommand, delta: float, aim_slowdown: float = 1.0) -> Action:
	var pressed: int = command.buttons & ~_previous_buttons
	_previous_buttons = command.buttons
	if not enabled:
		return Action.NONE
	_step_aim(command, delta / aim_slowdown)
	_cooldown_ticks = maxi(_cooldown_ticks - 1, 0)
	_melee_ticks = maxi(_melee_ticks - 1, 0)
	_fire_buffer = maxi(_fire_buffer - 1, 0)

	if pressed & PlayerCommand.Flag.SWAP and inventory.swap():
		_cancel_reload()
		_burst_left = 0
		_emit_ammo()
	if pressed & PlayerCommand.Flag.MELEE and _melee_ticks == 0:
		_cancel_reload()
		_burst_left = 0
		_melee_ticks = roundi(MELEE_COOLDOWN_SECONDS / delta)
		return Action.MELEE

	var state: WeaponState = inventory.current()
	if state == null or _melee_ticks > 0:
		return Action.NONE
	if reload_ticks > 0 and state.weapon.reload_one_at_a_time \
			and pressed & PlayerCommand.Flag.FIRE:
		if state.ammo > 0:
			_cancel_reload()
		else:
			_fire_queued = true
	if reload_ticks > 0:
		reload_ticks -= 1
		if reload_ticks == 0:
			_finish_reload(state, delta)
		return Action.NONE
	if _burst_left > 0:
		if _cooldown_ticks > 0:
			return Action.NONE
		if state.ammo > 0:
			_burst_left -= 1
			return _shoot(state, delta)
		_burst_left = 0
	if pressed & PlayerCommand.Flag.RELOAD:
		_start_reload(state, delta)
		return Action.NONE

	if pressed & PlayerCommand.Flag.FIRE:
		_fire_buffer = FIRE_BUFFER_TICKS
	var held: bool = command.is_pressed(PlayerCommand.Flag.FIRE)
	var automatic: bool = state.weapon.fire_mode == WeaponData.FireMode.AUTO
	if _cooldown_ticks > 0 or not (_fire_buffer > 0 or (automatic and held)):
		return Action.NONE
	_fire_buffer = 0
	if state.ammo == 0:
		_start_reload(state, delta)
		return Action.NONE
	if state.weapon.fire_mode == WeaponData.FireMode.BURST:
		_burst_left = state.weapon.burst_count - 1
	return _shoot(state, delta)


func _shoot(state: WeaponState, delta: float) -> Action:
	state.ammo -= 1
	var rate: float = state.weapon.stat(StatIds.WEAPON_FIRE_RATE, modifiers)
	var seconds: float = 60.0 / rate
	if state.weapon.fire_mode == WeaponData.FireMode.BURST and _burst_left == 0:
		seconds += state.weapon.burst_delay
	_cooldown_ticks = maxi(roundi(seconds / delta), 1)
	_emit_ammo()
	return Action.FIRE


func _step_aim(command: PlayerCommand, delta: float) -> void:
	var state: WeaponState = inventory.current()
	var aiming: bool = state != null and command.is_pressed(PlayerCommand.Flag.AIM) \
			and reload_ticks == 0 and _melee_ticks == 0
	var seconds: float = 0.2 if state == null \
			else maxf(state.weapon.stat(StatIds.WEAPON_AIM_TIME, modifiers), delta)
	aim_amount = move_toward(aim_amount, 1.0 if aiming else 0.0, delta / seconds)


## For ticks where the hands are busy: drops aim and ignores the trigger.
func suspend(command: PlayerCommand) -> void:
	_previous_buttons = command.buttons
	_fire_buffer = 0
	_burst_left = 0
	aim_amount = 0.0


## Puts a new weapon in hand.
func give(state: WeaponState) -> void:
	_cancel_reload()
	_burst_left = 0
	inventory.give(state)
	_emit_ammo()


func refill(state: WeaponState, ammo: int, reserve: int) -> void:
	if state == inventory.current():
		_cancel_reload()
	state.ammo = ammo
	state.reserve = reserve
	_emit_ammo()


func _start_reload(state: WeaponState, delta: float) -> void:
	var magazine: int = roundi(state.weapon.stat(StatIds.WEAPON_MAG_SIZE, modifiers))
	if state.ammo >= magazine or state.reserve == 0:
		return
	var seconds: float = state.weapon.stat(StatIds.WEAPON_RELOAD_TIME, modifiers)
	reload_ticks = maxi(roundi(seconds / delta), 1)
	reload_started.emit(seconds)


func _finish_reload(state: WeaponState, delta: float) -> void:
	var magazine: int = roundi(state.weapon.stat(StatIds.WEAPON_MAG_SIZE, modifiers))
	var single: bool = state.weapon.reload_one_at_a_time
	var taken: int = mini(1 if single else magazine - state.ammo, state.reserve)
	state.ammo += taken
	state.reserve -= taken
	_emit_ammo()
	if single:
		shell_loaded.emit()
	if single and not _fire_queued and state.ammo < magazine and state.reserve > 0:
		_start_reload(state, delta)
		return
	if _fire_queued:
		_fire_queued = false
		_fire_buffer = FIRE_BUFFER_TICKS
	reload_ended.emit()


func _cancel_reload() -> void:
	_fire_queued = false
	if reload_ticks > 0:
		reload_ticks = 0
		reload_ended.emit()


func _emit_ammo() -> void:
	var state: WeaponState = inventory.current()
	if state != null:
		ammo_changed.emit(state.ammo, state.reserve)
