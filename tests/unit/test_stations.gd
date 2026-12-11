extends GutTest
## Doors, power, implants, the cache and drops.

const PLAYER: PackedScene = preload("res://scenes/actors/player/player.tscn")

var _player: PlayerSim
var _economy: Economy
var _map: GameMap


func before_each() -> void:
	_player = PLAYER.instantiate()
	add_child_autofree(_player)
	_player.net_id = 1
	_economy = Economy.new()
	add_child_autofree(_economy)
	var config: EconomyConfig = EconomyConfig.new()
	config.start_points = 10000
	var ids: Array[int] = [1]
	_economy.setup(config, ids)
	_map = GameMap.new()
	add_child_autofree(_map)


func _setup(station: Interactable) -> void:
	add_child_autofree(station)
	station.economy = _economy
	station.world = _map
	station.rng = RandomNumberGenerator.new()


func test_a_door_costs_points_and_wakes_its_zone() -> void:
	var door: Door = Door.new()
	door.zone = &"atrium"
	door.blocker = StaticBody3D.new()
	door.add_child(door.blocker)
	_setup(door)
	assert_false(_map.is_open(&"atrium"))
	door.interact(_player)
	assert_true(_map.is_open(&"atrium"))
	assert_eq(_economy.get_points(1), 10000 - door.cost)
	assert_eq(door.blocker.collision_layer, 0)


func test_clinics_need_power_and_plating_raises_health() -> void:
	_map.powered = false
	var clinic: Clinic = Clinic.new()
	clinic.implant = load("res://data/cyberware/subdermal_plating.tres")
	_setup(clinic)
	assert_false(clinic.can_interact(_player))
	_map.turn_on_power()
	clinic.interact(_player)
	assert_eq(_player.health.maximum(), 150.0)
	assert_eq(_player.health.current, 150.0)
	_economy.award(1, 20000)
	clinic.interact(_player)
	clinic.interact(_player)
	assert_eq(_player.health.maximum(), 200.0, "Raised a tier each time")
	assert_false(clinic.can_interact(_player), "Mk III is the top")


func test_backup_heart_saves_once() -> void:
	var heart: CyberwareData = load("res://data/cyberware/backup_heart.tres")
	_player.cyberware.install(heart)
	_player.health.apply_damage(1000.0, 0, &"torso")
	assert_false(_player.health.is_dead())
	assert_false(_player.cyberware.has(&"backup_heart"))
	_player.health.protected_ticks = 0
	_player.health.apply_damage(1000.0, 0, &"torso")
	assert_true(_player.health.is_dead())


func test_the_cache_rolls_offers_and_hands_over() -> void:
	var cache: SupplyCache = SupplyCache.new()
	cache.pool = [load("res://data/weapons/weapon_breaker.tres")]
	_setup(cache)
	cache.interact(_player)
	assert_eq(cache.state, SupplyCache.State.ROLLING)
	for i: int in 121:
		cache.step(1.0 / 60.0)
	assert_eq(cache.state, SupplyCache.State.OFFER)
	cache.interact(_player)
	assert_eq(_player.inventory.current().weapon.id, &"breaker")
	assert_eq(_economy.get_points(1), 10000 - cache.cost)


func test_windfall_doubles_points_earned() -> void:
	_economy.multiplier = 2
	_economy.award(1, 100)
	assert_eq(_economy.get_points(1), 10200)
