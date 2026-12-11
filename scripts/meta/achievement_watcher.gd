class_name AchievementWatcher
extends Node
## Listens to a match and feeds the local player's feats to the tracker. Reads only.

const ARMS: Array[String] = ["upper_arm", "forearm"]
const LEGS: Array[String] = ["thigh", "shin"]
const NO_GUN_ROUND: int = 10
const COURSE_SECONDS: float = 60.0

var tracker: AchievementTracker
var game: GameRoot

var _player: PlayerSim
var _slide_run: int = 0
var _elements: Dictionary[StringName, bool] = {}
var _reactions: Dictionary[StringName, bool] = {}
var _hits: int = 0
var _hits_at_round: int = 0
var _hits_at_boss: int = 0
var _clean_rounds: int = 0
var _fired: bool = false
var _overdrive: float = 0.0
var _health: float = 0.0


func _ready() -> void:
	Events.damage_dealt.connect(_on_damage_dealt)
	Events.part_severed.connect(_on_part_severed)
	Events.enemy_died.connect(_on_enemy_died)
	Events.round_started.connect(_on_round_started)
	Events.round_cleared.connect(_on_round_cleared)
	Events.weapon_fired.connect(func(id: int, _weapon: StringName, _end: Vector3,
			_normal: Vector3, _flesh: bool) -> void:
		if id == _player.net_id:
			_fired = true)
	Events.course_timed.connect(func(seconds: float, _best: float) -> void:
		if seconds <= COURSE_SECONDS:
			tracker.add(&"course_fast"))


## Connects to the parts of this match that have no global event.
func watch(player: PlayerSim) -> void:
	_player = player
	_health = player.health.current
	player.health.changed.connect(func(current: float, _maximum: float) -> void:
		if current < _health:
			_hits += 1
		_health = current)
	tracker.best(&"best_implants", player.cyberware.installed.size())
	game.elements.reacted.connect(_on_reacted)
	game.power_ups.collected.connect(func(_kind: PowerUpSystem.Kind, id: int) -> void:
		if id == _player.net_id:
			tracker.add(&"powerups"))
	game.economy.points_changed.connect(func(id: int, points: int) -> void:
		if id == _player.net_id:
			tracker.best(&"best_points", points))
	game.bosses.boss_spawned.connect(func(_enemy: EnemySim) -> void: _hits_at_boss = _hits)
	for station: Interactable in game.stations():
		if station is Door:
			(station as Door).opened.connect(tracker.add.bind(&"doors"))
		elif station is SupplyCache:
			var cache: SupplyCache = station
			cache.state_changed.connect(func() -> void:
				if cache.state == SupplyCache.State.ROLLING:
					tracker.add(&"cache_uses"))
	tracker.refresh()


func _process(delta: float) -> void:
	if _player == null or _player.cyberware.band() < CyberwareComponent.Band.OVERDRIVE:
		return
	_overdrive += delta
	tracker.best(&"best_overdrive_seconds", floori(_overdrive))


func _on_damage_dealt(attacker: int, _victim: int, zone: StringName, killed: bool) -> void:
	if not killed or _player == null or attacker != _player.net_id:
		return
	tracker.add(&"kills")
	match zone:
		HitboxComponent.HEAD:
			tracker.add(&"head_kills")
		&"melee":
			tracker.add(&"melee_kills")
		&"element":
			tracker.add(&"element_kills")
	match _player.movement.state:
		PlayerMovement.State.SLIDE:
			tracker.add(&"slide_kills")
			_slide_run += 1
			tracker.best(&"best_slide_run", _slide_run)
		PlayerMovement.State.MANTLE, PlayerMovement.State.VAULT:
			tracker.add(&"mantle_kills")
		PlayerMovement.State.AIR:
			tracker.add(&"air_kills")
	var state: WeaponState = _player.inventory.current()
	if state == null:
		return
	if state.weapon.overclocked:
		tracker.add(&"overclocked_kills")
	if state.weapon.element != null:
		_elements[state.weapon.element.element.id] = true
		tracker.best(&"best_elements_run", _elements.size())


func _on_part_severed(_enemy_id: int, part: StringName, _at: Vector3, _direction: Vector3,
		_floor_height: float) -> void:
	var name_of: String = String(part)
	if name_of == "head":
		tracker.add(&"severed_heads")
		return
	for prefix: String in ARMS:
		if name_of.begins_with(prefix):
			tracker.add(&"severed_arms")
	for prefix: String in LEGS:
		if name_of.begins_with(prefix):
			tracker.add(&"severed_legs")


func _on_enemy_died(data: EnemyData, _at: Vector3, _killer: int) -> void:
	if not data is BossData:
		return
	tracker.add(&"bosses")
	tracker.add(StringName("boss_%s" % data.id))
	if _hits == _hits_at_boss:
		tracker.add(&"flawless_bosses")


func _on_reacted(reaction: StringName, _at: Vector3) -> void:
	tracker.add(StringName("reaction_%s" % reaction))
	_reactions[reaction] = true
	tracker.best(&"reaction_kinds", _reactions.size())


func _on_round_started(round_number: int) -> void:
	tracker.best(&"best_round", round_number)
	_hits_at_round = _hits
	_fired = false


func _on_round_cleared(round_number: int) -> void:
	_clean_rounds = _clean_rounds + 1 if _hits == _hits_at_round else 0
	tracker.best(&"best_clean_rounds", _clean_rounds)
	if round_number >= NO_GUN_ROUND and not _fired:
		tracker.add(&"no_gun_rounds")
