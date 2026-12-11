class_name PowerUpSystem
extends Node
## Authoritative power-up drops: the chance on a kill, collection and the effects.

signal dropped(slot: int, kind: Kind, at: Vector3)
signal removed(slot: int)
signal collected(kind: Kind, player_id: int)

enum Kind { FULL_LOAD, PURGE, IRON_WILL, WINDFALL, FREE_LABOUR }

const NAMES: Array[String] = ["Full Load", "Purge", "Iron Will", "Windfall", "Free Labour"]
const POOL_SIZE: int = 6
const CHANCE: float = 0.02
const MAX_PER_ROUND: int = 4
## Kills without a drop before one is certain.
const PITY_KILLS: int = 70
const LIFE_SECONDS: float = 25.0
const REACH: float = 1.2
const TIMED_SECONDS: float = 30.0
const PURGE_POINTS: int = 400
const REPAIR_POINTS: int = 200

var enemies: EnemyRegistry
var players: PlayerRegistry
var economy: Economy
var barricades: Array[Barricade] = []
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var chance: float = CHANCE
var reach: float = REACH

var _kinds: PackedInt32Array = []
var _places: PackedVector3Array = []
var _ticks: PackedInt32Array = []
var _this_round: int = 0
var _kills_since: int = 0
var _windfall_ticks: int = 0


func _init() -> void:
	_kinds.resize(POOL_SIZE)
	_places.resize(POOL_SIZE)
	_ticks.resize(POOL_SIZE)


func _ready() -> void:
	Events.damage_dealt.connect(_on_damage_dealt)
	Events.round_started.connect(func(_number: int) -> void: _this_round = 0)


## Places a pickup. -1 takes a random kind. False when every slot is taken.
func drop(at: Vector3, kind: int = -1) -> bool:
	if not NetSession.is_authority():
		return false
	var slot: int = _ticks.find(0)
	if slot < 0:
		return false
	_kinds[slot] = rng.randi_range(0, Kind.size() - 1) if kind < 0 else kind
	_places[slot] = at
	# Counted down in step, which knows the tick length.
	_ticks[slot] = -1
	dropped.emit(slot, _kinds[slot], at)
	return true


func step(delta: float) -> void:
	if not NetSession.is_authority():
		return
	if _windfall_ticks > 0:
		_windfall_ticks -= 1
		if _windfall_ticks == 0:
			economy.multiplier = 1
	for slot: int in POOL_SIZE:
		if _ticks[slot] == 0:
			continue
		if _ticks[slot] < 0:
			_ticks[slot] = roundi(LIFE_SECONDS / delta)
		_ticks[slot] -= 1
		var taker: PlayerSim = _taker(_places[slot])
		if taker != null:
			_ticks[slot] = 0
			apply(_kinds[slot], taker, delta)
		if _ticks[slot] == 0:
			removed.emit(slot)


func apply(kind: Kind, taker: PlayerSim, delta: float) -> void:
	match kind:
		Kind.FULL_LOAD:
			for id: int in players.peer_ids():
				_reload(players.get_player(id))
		Kind.PURGE:
			for enemy: EnemySim in enemies.enemies:
				if not enemy.is_dead():
					enemy.health.apply_damage(enemy.health.current, 0, &"torso")
			economy.award(taker.net_id, PURGE_POINTS)
		Kind.IRON_WILL:
			for id: int in players.peer_ids():
				players.get_player(id).health.protect(roundi(TIMED_SECONDS / delta))
		Kind.WINDFALL:
			economy.multiplier = 2
			_windfall_ticks = roundi(TIMED_SECONDS / delta)
		Kind.FREE_LABOUR:
			for barricade: Barricade in barricades:
				barricade.restore()
			economy.award(taker.net_id, REPAIR_POINTS)
	collected.emit(kind, taker.net_id)


func _reload(player: PlayerSim) -> void:
	for state: WeaponState in player.inventory.weapons:
		var fresh: WeaponState = WeaponState.create(state.weapon, player.modifiers)
		player.weapons.refill(state, fresh.ammo, fresh.reserve)
	player.inventory.set_grenades(InventoryComponent.MAX_GRENADES)


func _taker(at: Vector3) -> PlayerSim:
	for id: int in players.peer_ids():
		var player: PlayerSim = players.get_player(id)
		if not player.health.is_dead() and player.global_position.distance_to(at) <= reach:
			return player
	return null


func _on_damage_dealt(_attacker: int, victim_id: int, _zone: StringName, killed: bool) -> void:
	if not killed or not NetSession.is_authority() or enemies == null:
		return
	var victim: EnemySim = null
	for enemy: EnemySim in enemies.enemies:
		if enemy.net_id == victim_id:
			victim = enemy
	if victim == null:
		return
	_kills_since += 1
	if _this_round >= MAX_PER_ROUND or (rng.randf() >= chance and _kills_since < PITY_KILLS):
		return
	# Kills at a window drop on the inside, where it can be reached.
	var at: Vector3 = victim.brain.pickup_point()
	if drop(at):
		_this_round += 1
		_kills_since = 0
