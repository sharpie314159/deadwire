class_name SalvageSystem
extends Node
## Static Run's upgrades: offers of three, rerolls, and what the taken cards do.

signal offered(cards: Array[SalvageCardData])
signal taken(card: SalvageCardData)
signal rerolled

const FOLDER: String = "res://data/salvage"
const OFFER_SIZE: int = 3
## Chance weight by rarity.
const WEIGHTS: PackedFloat32Array = [70.0, 25.0, 5.0]
const LUCK_WEIGHTS: PackedFloat32Array = [58.0, 33.0, 9.0]
const BUFF_SECONDS: float = 4.0

var player: PlayerSim
var enemies: EnemyRegistry
var elements: ElementSystem
var economy: Economy
var power_ups: PowerUpSystem
var barricades: Array[Barricade] = []
## Its own generator, so what is offered does not depend on how well you shot.
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var luck: bool = false
var rerolls: int = 1
var current: Array[SalvageCardData] = []
## Card id to times taken.
var stacks: Dictionary[StringName, int] = {}

var _cards: Array[SalvageCardData] = []
var _effects: Dictionary[StringName, float] = {}
var _timers: Dictionary[StringName, float] = {}
var _taken: int = 0
var _kills: int = 0
var _health_seen: float = 0.0
var _min_rarity: int = 0
## Set while an effect is itself killing, so blasts do not cascade forever.
var _blasting: bool = false


func _ready() -> void:
	_cards = all_cards()
	Events.damage_dealt.connect(_on_damage)


static func all_cards() -> Array[SalvageCardData]:
	var found: Array[SalvageCardData] = []
	var files: PackedStringArray = ResourceLoader.list_directory(FOLDER)
	# A fixed order, or the same seed would not give the same cards.
	files.sort()
	for file: String in files:
		if file.ends_with(".tres"):
			found.append(load("%s/%s" % [FOLDER, file]))
	return found


## Three different cards of at least this rarity.
func offer(min_rarity: int = 0) -> Array[SalvageCardData]:
	_min_rarity = min_rarity
	var pool: Array[SalvageCardData] = []
	var weights: PackedFloat32Array = []
	var by_rarity: PackedFloat32Array = LUCK_WEIGHTS if luck else WEIGHTS
	for card: SalvageCardData in _cards:
		if card.rarity >= min_rarity and stacks.get(card.id, 0) < card.max_stacks:
			pool.append(card)
	var counts: PackedInt32Array = [0, 0, 0]
	for card: SalvageCardData in pool:
		counts[card.rarity] += 1
	for card: SalvageCardData in pool:
		# A rarity's weight is shared by its cards.
		weights.append(by_rarity[card.rarity] / counts[card.rarity])
	current = []
	while current.size() < OFFER_SIZE and not pool.is_empty():
		var index: int = rng.rand_weighted(weights)
		current.append(pool[index])
		pool.remove_at(index)
		weights.remove_at(index)
	offered.emit(current)
	return current


func reroll() -> bool:
	if rerolls <= 0:
		return false
	rerolls -= 1
	offer(_min_rarity)
	rerolled.emit()
	return true


func take(card: SalvageCardData) -> void:
	if not NetSession.is_authority():
		return
	current = []
	stacks[card.id] = stacks.get(card.id, 0) + 1
	_taken += 1
	for modifier: StatModifier in card.modifiers:
		player.modifiers.add(StatModifier.create(modifier.stat_id, modifier.op, modifier.value,
				StringName("salvage_%d" % _taken), StatModifier.Source.SALVAGE))
	if not card.effect.is_empty():
		_effects[card.effect] = _effects.get(card.effect, 0.0) + card.amount
		_on_taken(card)
	# A bigger health bar fills the difference.
	player.health.heal(1.0)
	taken.emit(card)


func has_effect(effect: StringName) -> bool:
	return _effects.has(effect)


func step(delta: float) -> void:
	if not NetSession.is_authority() or player == null:
		return
	for source: StringName in _timers.keys():
		_timers[source] -= delta
		if _timers[source] <= 0.0:
			_timers.erase(source)
			player.modifiers.remove_source(source)
	player.modifiers.set_tag(
			&"while_sliding", player.movement.state == PlayerMovement.State.SLIDE)
	player.modifiers.set_tag(&"while_airborne", not player.is_on_floor())
	var health: float = player.health.current
	if health < _health_seen and has_effect(&"thorns"):
		_blast(player.global_position, 4.0, _effects[&"thorns"])
	_health_seen = health


## Between rounds: whatever the cards pay out.
func end_round() -> void:
	if has_effect(&"interest") and economy != null:
		economy.award(player.net_id,
				roundi(economy.get_points(player.net_id) * _effects[&"interest"]))
	if has_effect(&"carpenter"):
		for barricade: Barricade in barricades:
			barricade.restore()
	if has_effect(&"quartermaster"):
		for state: WeaponState in player.inventory.weapons:
			var fresh: WeaponState = WeaponState.create(state.weapon, player.modifiers)
			var extra: int = roundi(fresh.reserve * _effects[&"quartermaster"])
			player.weapons.refill(state, state.ammo, mini(state.reserve + extra, fresh.reserve))
	if has_effect(&"bandolier"):
		player.inventory.set_grenades(InventoryComponent.MAX_GRENADES)


func _on_taken(card: SalvageCardData) -> void:
	match card.effect:
		&"revive":
			player.health.revives += 1
		&"magnet":
			if power_ups != null:
				power_ups.reach = PowerUpSystem.REACH + _effects[&"magnet"]
		&"surge":
			if elements != null:
				elements.conduct_scale = 1.0 + _effects[&"surge"]
		&"upgrade":
			for implant: CyberwareData in player.cyberware.installed.duplicate():
				if player.cyberware.tier_of(implant.id) < CyberwareData.MAX_TIER \
						and player.cyberware.can_install(implant):
					player.cyberware.install(implant)
					break


func _on_damage(attacker: int, victim_id: int, zone: StringName, killed: bool) -> void:
	if not killed or player == null or attacker != player.net_id \
			or not NetSession.is_authority():
		return
	_kills += 1
	var victim: EnemySim = elements.enemy_by_id(victim_id) if elements != null else null
	if has_effect(&"vampire"):
		player.health.heal(_effects[&"vampire"])
	if has_effect(&"bounty") and economy != null:
		economy.award(player.net_id, roundi(_effects[&"bounty"]))
	if has_effect(&"adrenal"):
		_buff(&"salvage_adrenal", StatIds.MOVE_SPRINT_SPEED, _effects[&"adrenal"])
	if has_effect(&"hot_hands") and zone == &"melee":
		_buff(&"salvage_hot", StatIds.WEAPON_RELOAD_TIME, -_effects[&"hot_hands"])
	if has_effect(&"headhunter") and zone == HitboxComponent.HEAD:
		var state: WeaponState = player.inventory.current()
		if state != null:
			var size: int = roundi(state.weapon.stat(StatIds.WEAPON_MAG_SIZE, player.modifiers))
			player.weapons.refill(state,
					mini(state.ammo + roundi(_effects[&"headhunter"]), size), state.reserve)
	if has_effect(&"scavenger") and _kills % maxi(roundi(20.0 / _effects[&"scavenger"]), 1) == 0:
		player.inventory.set_grenades(player.inventory.grenades + 1)
	if victim == null or _blasting:
		return
	if has_effect(&"pyro") and victim.status.status_id() == &"burning":
		for other: EnemySim in _near(victim.global_position, 3.5):
			other.status.add(victim.status.active, StatusComponent.THRESHOLD, player.net_id)
	if has_effect(&"volatile") and rng.randf() < _effects[&"volatile"]:
		_blast(victim.global_position, 3.0, 150.0)


func _buff(source: StringName, stat: StringName, value: float) -> void:
	if not _timers.has(source):
		player.modifiers.add(StatModifier.create(stat, StatModifier.Op.MULTIPLY, value, source,
				StatModifier.Source.SALVAGE))
	_timers[source] = BUFF_SECONDS


func _blast(at: Vector3, radius: float, damage: float) -> void:
	_blasting = true
	for enemy: EnemySim in _near(at, radius):
		enemy.health.apply_damage(damage, player.net_id, &"torso")
		Events.damage_dealt.emit(player.net_id, enemy.net_id, &"blast", enemy.is_dead())
	_blasting = false


func _near(at: Vector3, radius: float) -> Array[EnemySim]:
	var found: Array[EnemySim] = []
	if enemies != null:
		for enemy: EnemySim in enemies.enemies:
			if not enemy.is_dead() and enemy.global_position.distance_to(at) <= radius:
				found.append(enemy)
	return found
