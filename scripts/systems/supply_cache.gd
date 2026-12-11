class_name SupplyCache
extends Interactable
## The random weapon box. Pay, wait for it to roll, then take the offer or leave it.
## After a few uses it moves to another of its locations.

signal state_changed
signal moved

enum State { IDLE, ROLLING, OFFER }

const ROLL_SECONDS: float = 2.0
const OFFER_SECONDS: float = 8.0

@export var cost: int = 950
@export var pool: Array[WeaponData] = []
## Where it can stand. It starts on the first.
@export var locations: Array[Marker3D] = []
@export var min_uses: int = 3
@export var max_uses: int = 6

var state: State = State.IDLE
var offer: WeaponData
var location: int = 0

var _ticks: int = 0
var _buyer: int = 0
var _uses_left: int = 0


func _ready() -> void:
	if not locations.is_empty():
		global_transform = locations[0].global_transform


func get_prompt(player: PlayerSim) -> String:
	if economy == null:
		return ""
	match state:
		State.IDLE:
			return "Hold {interact} to open the Supply Cache — %d" % cost
		State.OFFER:
			if player.net_id == _buyer:
				return "Hold {interact} to take %s" % offer.display_name
	return ""


func can_interact(player: PlayerSim) -> bool:
	if economy == null:
		return false
	match state:
		State.IDLE:
			return economy.get_points(player.net_id) >= cost
		State.OFFER:
			return player.net_id == _buyer
	return false


func interact(player: PlayerSim) -> void:
	if not NetSession.is_authority() or not can_interact(player):
		return
	if state == State.OFFER:
		player.weapons.give(
				WeaponState.create(Armoury.for_player(offer, player), player.modifiers))
		_finish()
	elif economy.try_purchase(player.net_id, cost):
		_buyer = player.net_id
		offer = _roll(player)
		if _uses_left <= 0:
			_uses_left = rng.randi_range(min_uses, max_uses)
		_set_state(State.ROLLING)


func step(delta: float) -> void:
	if state == State.IDLE:
		return
	# The timer is set in seconds when the state starts and counted here.
	if _ticks < 0:
		_ticks = roundi((ROLL_SECONDS if state == State.ROLLING else OFFER_SECONDS) / delta)
	_ticks -= 1
	if _ticks > 0:
		return
	if state == State.ROLLING:
		_set_state(State.OFFER)
	else:
		_finish()


## Never offers something already carried, if there is anything else.
func _roll(player: PlayerSim) -> WeaponData:
	var choices: Array[WeaponData] = []
	for data: WeaponData in pool:
		var owned: bool = false
		for held: WeaponState in player.inventory.weapons:
			owned = owned or held.weapon.id == data.id
		if not owned:
			choices.append(data)
	if choices.is_empty():
		choices = pool
	return choices[rng.randi_range(0, choices.size() - 1)]


func _set_state(next: State) -> void:
	state = next
	_ticks = -1
	state_changed.emit()


func _finish() -> void:
	_set_state(State.IDLE)
	_uses_left -= 1
	if _uses_left > 0 or locations.size() < 2:
		return
	location = (location + rng.randi_range(1, locations.size() - 1)) % locations.size()
	global_transform = locations[location].global_transform
	moved.emit()


func net_state() -> int:
	var offered: int = 0 if offer == null else pool.find(offer) + 1
	return state + location * 8 + offered * 64 + _buyer * 4096


func apply_net_state(value: int) -> void:
	var where: int = (value >> 3) & 7
	if where != location and where < locations.size():
		location = where
		global_transform = locations[location].global_transform
		moved.emit()
	var offered: int = (value >> 6) & 63
	offer = null if offered == 0 else pool[offered - 1]
	_buyer = value >> 12
	if (value & 7) != state:
		state = (value & 7) as State
		state_changed.emit()
