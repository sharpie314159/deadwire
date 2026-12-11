class_name ElementSystem
extends Node3D
## Authoritative elemental rules: affinity damage, statuses, reactions and map hazards.

signal reacted(reaction: StringName, at: Vector3)
## An area burst, for presentation.
signal burst(subtype: ElementSubtypeData, at: Vector3, radius: float)

## Damage over time lands in pulses this far apart.
const PULSE_SECONDS: float = 0.5
const CONDUCT_RADIUS: float = 4.5
const CONDUCT_BONUS: float = 0.3
const SHATTER_SHARE: float = 0.25
## Health-share effects are cut down against bosses.
const BOSS_SHARE: float = 0.2
const STEAM_RADIUS: float = 3.5
const STEAM_STUN: float = 3.0
const FIRESTORM_RADIUS: float = 3.5
const MAGNET_RADIUS: float = 4.0
const REACTION_DAMAGE: float = 80.0
const LIMBS: Array[StringName] = [
	&"upper_arm_l", &"upper_arm_r", &"forearm_l", &"forearm_r", &"shin_l", &"shin_r"]

@export var chart: ElementChart

var enemies: EnemyRegistry
## Salvage can stretch the Conduct reaction.
var conduct_scale: float = 1.0
## The match's seeded generator, so replays agree.
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var _hazards: Array[Hazard] = []
var _pulse_left: float = PULSE_SECONDS


func _ready() -> void:
	Events.element_hit.connect(_on_element_hit)


func add_hazard(hazard: Hazard) -> void:
	_hazards.append(hazard)
	hazard.triggered.connect(_on_hazard_triggered)


func enemy_by_id(id: int) -> EnemySim:
	if enemies == null:
		return null
	for enemy: EnemySim in enemies.enemies:
		if enemy.net_id == id:
			return enemy
	return null


## `raw` is the elemental share of a hit before affinity.
func apply(enemy: EnemySim, subtype: ElementSubtypeData, raw: float, source_id: int,
		buildup_scale: float = 1.0) -> void:
	if not NetSession.is_authority() or enemy.is_dead():
		return
	var multiplier: float = 1.0 if chart == null else chart.multiplier(enemy.affinity_id, subtype)
	var damage: float = raw * multiplier
	var status: StatusComponent = enemy.status
	if status.reaction_left <= 0.0 and status.active != null:
		damage *= _react(enemy, status.active, subtype, source_id)
	_damage(enemy, damage, source_id)
	if enemy.is_dead():
		return
	if status.add(subtype, subtype.buildup * multiplier * buildup_scale, source_id):
		_begin(enemy, subtype.status)


func step(delta: float) -> void:
	if not NetSession.is_authority() or enemies == null:
		return
	_pulse_left -= delta
	var pulse: bool = _pulse_left <= 0.0
	if pulse:
		_pulse_left += PULSE_SECONDS
	# Deaths can remove enemies while this runs.
	for enemy: EnemySim in enemies.enemies.duplicate():
		if enemy.is_dead():
			continue
		var status: StatusComponent = enemy.status
		status.step(delta)
		if not pulse or status.active == null:
			continue
		var effect: StatusEffectData = status.active.status
		if effect.plate_damage_per_second > 0.0:
			_strip_plates(enemy, effect.plate_damage_per_second * PULSE_SECONDS)
		var share: float = effect.max_health_per_second * enemy.health.maximum()
		var per_second: float = effect.damage_per_second \
				+ share * (BOSS_SHARE if enemy.data is BossData else 1.0)
		_damage(enemy, per_second * PULSE_SECONDS, status.source_id)
	for hazard: Hazard in _hazards:
		hazard.step(delta)
		if pulse and hazard.is_pooling():
			for enemy: EnemySim in _within(hazard.global_position, hazard.radius):
				apply(enemy, hazard.subtype, hazard.damage * PULSE_SECONDS, 0)


## An area burst: damage and buildup to everyone inside.
func blast(at: Vector3, radius: float, subtype: ElementSubtypeData, damage: float,
		source_id: int) -> void:
	burst.emit(subtype, at, radius)
	for enemy: EnemySim in _within(at, radius):
		apply(enemy, subtype, damage, source_id, 100.0 / maxf(subtype.buildup, 1.0))


func _on_element_hit(victim_id: int, subtype: ElementSubtypeData, raw: float,
		source_id: int) -> void:
	var enemy: EnemySim = enemy_by_id(victim_id)
	if enemy != null:
		apply(enemy, subtype, raw, source_id)


func _on_hazard_triggered(hazard: Hazard) -> void:
	blast(hazard.global_position, hazard.radius * 2.0, hazard.subtype, hazard.damage, 0)


func _damage(enemy: EnemySim, amount: float, source_id: int) -> void:
	if amount <= 0.0 or enemy.is_dead():
		return
	enemy.health.apply_damage(amount, source_id, &"torso")
	Events.damage_dealt.emit(source_id, enemy.net_id, &"element", enemy.is_dead())


func _begin(enemy: EnemySim, effect: StatusEffectData) -> void:
	var at: Vector3 = enemy.global_position
	if effect.knockback > 0.0 and not enemy.data is BossData:
		enemy.move_and_collide(enemy.global_basis.z * effect.knockback)
	if effect.pull_radius > 0.0:
		_pull(at, effect.pull_radius, enemy)
	if effect.spread_radius > 0.0:
		for other: EnemySim in _within(at, effect.spread_radius):
			if other != enemy:
				other.status.add(enemy.status.active, 60.0, enemy.status.source_id)


## The multiplier for the incoming hit after any reaction it sets off.
func _react(enemy: EnemySim, first: ElementSubtypeData, second: ElementSubtypeData,
		source_id: int) -> float:
	var at: Vector3 = enemy.global_position
	var was: StringName = first.status.id
	var element: StringName = second.element.id
	var name: StringName = &""
	var scale: float = 1.0
	if was == &"wet" and element == &"electric":
		name = &"conduct"
		scale = 1.0 + CONDUCT_BONUS
		for other: EnemySim in _within(at, CONDUCT_RADIUS * conduct_scale):
			if other != enemy:
				_damage(other, REACTION_DAMAGE, source_id)
	elif was == &"wet" and element == &"fire":
		name = &"steam"
		for other: EnemySim in _within(at, STEAM_RADIUS):
			other.status.stun_left = STEAM_STUN
	elif was == &"frozen" and second.id == &"seismic":
		name = &"shatter"
		_damage(enemy, enemy.health.maximum() * SHATTER_SHARE
				* (BOSS_SHARE if enemy.data is BossData else 1.0), source_id)
		for i: int in 2:
			enemy.dismember.apply_hit(LIMBS[rng.randi_range(0, LIMBS.size() - 1)], 10000.0, 3.0,
					enemy.is_dead(), at + Vector3.UP, Vector3.UP)
	elif was == &"burning" and second.id == &"gale":
		name = &"firestorm"
		for other: EnemySim in _within(at, FIRESTORM_RADIUS):
			if other != enemy:
				other.status.add(first, StatusComponent.THRESHOLD, source_id)
	elif was == &"magnetised" and second.id == &"arc":
		name = &"magnet_storm"
		_pull(at, MAGNET_RADIUS, enemy)
		for other: EnemySim in _within(at, MAGNET_RADIUS):
			_damage(other, REACTION_DAMAGE, source_id)
	if name.is_empty():
		return 1.0
	enemy.status.reaction_left = StatusComponent.REACTION_COOLDOWN
	reacted.emit(name, at)
	return scale


func _within(at: Vector3, radius: float) -> Array[EnemySim]:
	var found: Array[EnemySim] = []
	if enemies != null:
		for enemy: EnemySim in enemies.enemies:
			if not enemy.is_dead() and enemy.global_position.distance_to(at) <= radius:
				found.append(enemy)
	return found


func _pull(at: Vector3, radius: float, except: EnemySim) -> void:
	for enemy: EnemySim in _within(at, radius):
		if enemy == except or enemy.data is BossData:
			continue
		var offset: Vector3 = at - enemy.global_position
		offset.y = 0.0
		enemy.move_and_collide(offset * 0.7)


func _strip_plates(enemy: EnemySim, amount: float) -> void:
	if enemy.dismember.data == null:
		return
	for plate: StringName in enemy.dismember.data.armour.values():
		enemy.dismember.apply_hit(plate, amount, 3.0, false,
				enemy.global_position + Vector3.UP, Vector3.UP)
