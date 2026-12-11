class_name Economy
extends Node
## Per-player points. The only thing that adds or removes them.

signal points_changed(player_id: int, points: int)

var config: EconomyConfig
var enabled: bool = false
## Doubled by the Windfall power-up. Applies to points earned, not spent.
var multiplier: int = 1
## For movement kill bonuses.
var players: PlayerRegistry

var _points: Dictionary[int, int] = {}
var _repair_earned: Dictionary[int, int] = {}


func setup(economy_config: EconomyConfig, peer_ids: Array[int]) -> void:
	config = economy_config
	enabled = config != null
	_points.clear()
	_repair_earned.clear()
	if not enabled:
		return
	for peer_id: int in peer_ids:
		_points[peer_id] = config.start_points
	Events.damage_dealt.connect(_on_damage_dealt)
	Events.enemy_died.connect(func(data: EnemyData, _at: Vector3, killer_id: int) -> void:
		award(killer_id, data.bonus_points))
	Events.round_started.connect(_on_round_started)


func get_points(player_id: int) -> int:
	return _points.get(player_id, 0)


func try_purchase(player_id: int, cost: int) -> bool:
	if not NetSession.is_authority() or not enabled or cost < 0 or get_points(player_id) < cost:
		return false
	_set_points(player_id, get_points(player_id) - cost)
	return true


## Points earned, including any bonus running.
func award(player_id: int, amount: int) -> void:
	if NetSession.is_authority() and _points.has(player_id) and amount > 0:
		_set_points(player_id, get_points(player_id) + amount * multiplier)


## Points for one repaired plank, up to the cap each round.
func award_repair(player_id: int) -> void:
	var earned: int = _repair_earned.get(player_id, 0)
	var amount: int = mini(config.repair_points, config.repair_cap_per_round - earned) \
			if enabled else 0
	if amount <= 0:
		return
	_repair_earned[player_id] = earned + amount
	award(player_id, amount)


func _on_damage_dealt(attacker_id: int, _victim_id: int, zone: StringName, killed: bool) -> void:
	if not NetSession.is_authority() or not _points.has(attacker_id):
		return
	var amount: int = config.hit_points
	if killed:
		match zone:
			HitboxComponent.HEAD:
				amount = config.head_kill_points
			&"melee":
				amount = config.melee_kill_points
			_:
				amount = config.body_kill_points
		amount += _movement_bonus(attacker_id)
	award(attacker_id, amount)


func _movement_bonus(player_id: int) -> int:
	var player: PlayerSim = null if players == null else players.get_player(player_id)
	if player == null:
		return 0
	match player.movement.state:
		PlayerMovement.State.SLIDE:
			return config.slide_kill_bonus
		PlayerMovement.State.AIR:
			return config.air_kill_bonus
		PlayerMovement.State.MANTLE, PlayerMovement.State.VAULT:
			return config.mantle_kill_bonus
	return 0


func _on_round_started(_round_number: int) -> void:
	_repair_earned.clear()


func _set_points(player_id: int, points: int) -> void:
	_points[player_id] = points
	points_changed.emit(player_id, points)


## Copies the host's total on a client.
func replicate(player_id: int, points: int) -> void:
	if enabled and get_points(player_id) != points:
		_set_points(player_id, points)
