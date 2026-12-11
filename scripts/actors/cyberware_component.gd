class_name CyberwareComponent
extends Node
## Implants in the body: passive modifiers, the Charge and Static meters and actives.

signal changed
signal meters_changed(charge: float, static_level: float)
## An active implant fired; the ability system carries it out.
signal used(implant: CyberwareData, tier: int)
signal fizzled

enum Band { CLEAN, HUM, OVERDRIVE, REDLINE }

const MAX_CLINIC_INSTALLS: int = 4
const MAX_CHARGE: float = 100.0
const MAX_ABILITIES: int = 3
const CHARGE_PER_SECOND: float = 2.0
const CHARGE_PER_KILL: float = 4.0
const CHARGE_SKILL_BONUS: float = 4.0
## Static each point of installed Static load settles at.
const STATIC_PER_LOAD: float = 6.0
const STATIC_PER_CHARGE: float = 0.25
const STATIC_DECAY: float = 2.0
const REDLINE_RESET: float = 40.0
const BROWNOUT_SECONDS: float = 3.0
## Chance each second of a brownout while in Overdrive.
const BROWNOUT_CHANCE: float = 0.08
const HUM_DAMAGE: float = 0.05
const OVERDRIVE_DAMAGE: float = 0.15
const STATIC_SOURCE: StringName = &"static"

@export var modifiers: ModifierStack
@export var health: HealthComponent

var installed: Array[CyberwareData] = []
var charge: float = MAX_CHARGE
var static_level: float = 0.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _tiers: Dictionary[StringName, int] = {}
var _from_clinic: Dictionary[StringName, bool] = {}
var _cooldowns: Dictionary[StringName, float] = {}
var _browned: StringName
var _browned_left: float = 0.0
var _second: float = 0.0
var _band: Band = Band.CLEAN
var _previous: int = 0


func _ready() -> void:
	health.revived.connect(_spend_revive)


func has(id: StringName) -> bool:
	return _tiers.has(id)


func tier_of(id: StringName) -> int:
	return _tiers.get(id, 0)


func clinic_installs() -> int:
	return _from_clinic.size()


## A clinic installs a new implant, or raises one already there.
func can_install(implant: CyberwareData) -> bool:
	if has(implant.id) and tier_of(implant.id) >= CyberwareData.MAX_TIER:
		return false
	return clinic_installs() < MAX_CLINIC_INSTALLS or _from_clinic.has(implant.id)


## What the clinic charges for the next step.
func price_of(implant: CyberwareData) -> int:
	var price: float = implant.clinic_price(tier_of(implant.id) + 1)
	return roundi(modifiers.get_stat(StatIds.ECONOMY_CLINIC_PRICE, price))


func install(implant: CyberwareData) -> void:
	if not can_install(implant):
		return
	var next: int = tier_of(implant.id) + 1
	_from_clinic[implant.id] = true
	_put(implant, next, StatModifier.Source.CLINIC)


## Installs what the player brought into the match.
func equip(implant: CyberwareData, tier: int) -> void:
	_put(implant, tier, StatModifier.Source.CYBERWARE)


func remove(id: StringName) -> void:
	for i: int in range(installed.size() - 1, -1, -1):
		if installed[i].id == id:
			installed.remove_at(i)
	_tiers.erase(id)
	_from_clinic.erase(id)
	modifiers.remove_source(id)
	changed.emit()


## Actives in the order they sit on the ability buttons.
func actives() -> Array[CyberwareData]:
	var found: Array[CyberwareData] = []
	for implant: CyberwareData in installed:
		if not implant.ability.is_empty() and found.size() < MAX_ABILITIES:
			found.append(implant)
	return found


func static_load() -> int:
	var total: int = 0
	for implant: CyberwareData in installed:
		total += implant.static_load
	return total


func band() -> Band:
	return _band


## Resets Static, as a clinic Tune-up does.
func tune_up() -> void:
	static_level = 0.0
	_update_band()


func on_kill(headshot: bool, moving_kill: bool) -> void:
	var gain: float = CHARGE_PER_KILL
	if headshot:
		gain += CHARGE_SKILL_BONUS
	if moving_kill:
		gain += CHARGE_SKILL_BONUS
	charge = minf(charge + gain, MAX_CHARGE)


## Uses the active on one button. False when it fizzled.
func activate(index: int) -> bool:
	var list: Array[CyberwareData] = actives()
	if index >= list.size():
		return false
	var implant: CyberwareData = list[index]
	if charge < implant.charge_cost or _cooldowns.get(implant.id, 0.0) > 0.0 \
			or _browned == implant.id:
		fizzled.emit()
		return false
	charge -= implant.charge_cost
	_cooldowns[implant.id] = implant.cooldown
	_add_static(implant.charge_cost * STATIC_PER_CHARGE)
	used.emit(implant, tier_of(implant.id))
	return true


## Gives the Charge back when an ability found no target.
func refund(implant: CyberwareData) -> void:
	charge = minf(charge + implant.charge_cost, MAX_CHARGE)
	_cooldowns.erase(implant.id)
	fizzled.emit()


func step(command: PlayerCommand, delta: float) -> void:
	var pressed: int = command.buttons & ~_previous
	_previous = command.buttons
	for i: int in MAX_ABILITIES:
		var flag: int = PlayerCommand.Flag.ABILITY_1 << i
		if pressed & flag:
			activate(i)
	for id: StringName in _cooldowns:
		_cooldowns[id] = maxf(_cooldowns[id] - delta, 0.0)
	if installed.is_empty() and static_level <= 0.0:
		return
	var regen: float = modifiers.get_stat(StatIds.CYBER_CHARGE_REGEN, CHARGE_PER_SECOND)
	charge = minf(charge + regen * (1.5 if _band == Band.OVERDRIVE else 1.0) * delta, MAX_CHARGE)
	var settles: float = minf(static_load() * STATIC_PER_LOAD, 100.0 - 1.0)
	var rate: float = modifiers.get_stat(StatIds.CYBER_STATIC_DECAY, STATIC_DECAY)
	static_level = move_toward(static_level, settles, rate * delta)
	_browned_left -= delta
	if _browned_left <= 0.0:
		_browned = &""
	_second += delta
	if _second >= 1.0:
		_second -= 1.0
		_roll_brownout()
	_update_band()
	meters_changed.emit(charge, static_level)


func _add_static(amount: float) -> void:
	static_level += modifiers.get_stat(StatIds.CYBER_STATIC_GAIN, amount)
	if static_level >= 100.0:
		# Redline: everything dumps.
		_band = Band.REDLINE
		static_level = REDLINE_RESET
		charge = 0.0
		Events.announced.emit("REDLINE")
	_update_band()


func _roll_brownout() -> void:
	var list: Array[CyberwareData] = actives()
	if _band == Band.OVERDRIVE and not list.is_empty() and rng.randf() < BROWNOUT_CHANCE:
		_browned = list[rng.randi_range(0, list.size() - 1)].id
		_browned_left = BROWNOUT_SECONDS
		Events.announced.emit("Brownout")


func _update_band() -> void:
	var next: Band = Band.CLEAN
	if static_level >= 70.0:
		next = Band.OVERDRIVE
	elif static_level >= 40.0:
		next = Band.HUM
	if next == _band:
		return
	_band = next
	modifiers.remove_source(STATIC_SOURCE)
	var bonus: float = HUM_DAMAGE if next == Band.HUM \
			else (OVERDRIVE_DAMAGE if next == Band.OVERDRIVE else 0.0)
	if bonus > 0.0:
		modifiers.add(StatModifier.create(StatIds.WEAPON_DAMAGE, StatModifier.Op.MULTIPLY,
				bonus, STATIC_SOURCE, StatModifier.Source.CYBERWARE))


func _put(implant: CyberwareData, tier: int, source: StatModifier.Source) -> void:
	var before: float = health.maximum()
	var revives_before: int = implant.revives if has(implant.id) else 0
	modifiers.remove_source(implant.id)
	if not has(implant.id):
		installed.append(implant)
	_tiers[implant.id] = tier
	var strength: float = CyberwareData.strength(tier)
	for modifier: StatModifier in implant.modifiers:
		# Slots and other whole counts do not grow with tier.
		var value: float = modifier.value if modifier.stat_id == StatIds.INVENTORY_SLOTS \
				else modifier.value * strength
		modifiers.add(StatModifier.create(
				modifier.stat_id, modifier.op, value, implant.id, source))
	health.revives += implant.revives - revives_before
	# Extra health arrives filled.
	health.heal(health.maximum() - before)
	changed.emit()


func _spend_revive() -> void:
	for implant: CyberwareData in installed:
		if implant.revives > 0:
			remove(implant.id)
			return
