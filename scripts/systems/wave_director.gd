class_name WaveDirector
extends Node
## Runs rounds: breather, spawn queue, spawning up to the cap, round cleared.

signal swarm_ended(at: Vector3)

const FIRST_ENEMY_ID: int = 1000

var curve: RoundCurve
var enemy_data: EnemyData
## Rarer types mixed into normal rounds.
var extra_enemies: Array[EnemyData] = []
## Null where there are no swarm rounds.
var swarm_data: EnemyData
var map: GameMap
var state: GameState
var registry: EnemyRegistry
var pool: PoolManager
var lobs: LobSystem
var mode: GameModeController
var spawn_points: Array[SpawnPoint] = []
## The first round played; the stress map starts high.
var start_round: int = 1

## Holds the breather while a choice is on screen.
var held: bool = false
## Heat and anomalies.
var health_scale: float = 1.0
var speed_scale: float = 1.0
## Spawns only this type when set.
var forced_type: EnemyData
var to_spawn: int = 0
var swarm: bool = false
var next_swarm: int = 0
## Enemies replaced because they stopped making progress.
var stuck_replaced: int = 0

var _wait_ticks: int = -1
var _next_id: int = FIRST_ENEMY_ID
var _last_death: Vector3


func is_running() -> bool:
	return curve != null and not spawn_points.is_empty()


func step(delta: float, players: Array[PlayerSim]) -> void:
	if not NetSession.is_authority():
		return
	# Bosses are stepped even where there are no rounds.
	if registry != null:
		_step_enemies(delta, players)
	if not is_running():
		return
	if state.phase == GameState.Phase.GAME_OVER:
		return
	if state.phase == GameState.Phase.BREATHER:
		if held:
			return
		_step_breather(delta, players.size())
		return
	_wait_ticks = maxi(_wait_ticks - 1, 0)
	if to_spawn > 0 and _wait_ticks == 0 and registry.alive_count() < curve.max_alive:
		_spawn(delta)
	if to_spawn == 0 and registry.alive_count() == 0:
		if swarm:
			swarm = false
			swarm_ended.emit(_last_death)
		mode.on_round_cleared(state.round_number)
		Events.round_cleared.emit(state.round_number)
		_wait_ticks = -1


func _step_breather(delta: float, players: int) -> void:
	if _wait_ticks < 0:
		var seconds: float = curve.first_breather_seconds if state.round_number == 0 \
				else curve.breather_seconds
		_wait_ticks = roundi(seconds / delta)
	_wait_ticks -= 1
	if _wait_ticks > 0:
		return
	var next: int = start_round if state.round_number == 0 else state.round_number + 1
	mode.on_round_started(next)
	to_spawn = curve.enemy_count(next, players)
	if swarm_data != null:
		if next_swarm == 0:
			next_swarm = state.rng.randi_range(curve.swarm_gap_min, curve.swarm_gap_max)
		swarm = next >= next_swarm
		if swarm:
			next_swarm = next + state.rng.randi_range(curve.swarm_gap_min, curve.swarm_gap_max)
	_wait_ticks = 0
	Events.round_started.emit(next)


## A fresh enemy id, for spawns made outside the rounds.
func take_id() -> int:
	_next_id += 1
	return _next_id - 1


func _spawn(delta: float) -> void:
	var points: Array[SpawnPoint] = _open_points()
	if points.is_empty():
		return
	var data: EnemyData = swarm_data if swarm else _pick_type()
	if forced_type != null and not swarm:
		data = forced_type
	var enemy: EnemySim = pool.acquire(data.id)
	if enemy == null:
		return
	var point: SpawnPoint = points[state.rng.randi_range(0, points.size() - 1)]
	var tier: int = state.rng.rand_weighted(curve.tier_weights(state.round_number))
	var health: float = data.health if data.health > 0.0 \
			else curve.enemy_health(state.round_number) * data.health_multiplier
	health *= health_scale
	enemy.time_scale = 1.0
	enemy.lobs = lobs
	enemy.allies = registry
	enemy.reset_for_spawn(_next_id, data, health,
			data.tier_speeds[mini(tier, data.tier_speeds.size() - 1)] * data.speed_multiplier
			* speed_scale,
			point.global_position, point.barricade)
	_next_id += 1
	registry.add(enemy)
	to_spawn -= 1
	_wait_ticks = roundi(curve.spawn_interval(state.round_number) / delta)


## The basic enemy, or one of the rarer types that has joined by this round.
func _pick_type() -> EnemyData:
	var choices: Array[EnemyData] = [enemy_data]
	var weights: PackedFloat32Array = [1.0]
	for extra: EnemyData in extra_enemies:
		if state.round_number >= extra.min_round and _alive_of(extra.id) < extra.max_alive:
			choices.append(extra)
			weights.append(extra.spawn_weight)
	if choices.size() == 1:
		return enemy_data
	return choices[state.rng.rand_weighted(weights)]


func _alive_of(id: StringName) -> int:
	var count: int = 0
	for enemy: EnemySim in registry.enemies:
		if enemy.data.id == id:
			count += 1
	return count


func _open_points() -> Array[SpawnPoint]:
	if map == null:
		return spawn_points
	var open: Array[SpawnPoint] = []
	for point: SpawnPoint in spawn_points:
		if map.is_open(point.zone):
			open.append(point)
	return open


func _step_enemies(delta: float, players: Array[PlayerSim]) -> void:
	# Backwards, so removing does not skip anyone.
	for i: int in range(registry.enemies.size() - 1, -1, -1):
		var enemy: EnemySim = registry.enemies[i]
		enemy.brain.step(delta, players, registry.separation(enemy))
		if enemy.brain.finished or enemy.brain.stuck:
			if enemy.brain.stuck:
				stuck_replaced += 1
				to_spawn += 1
			else:
				_last_death = enemy.brain.pickup_point()
			registry.remove(enemy)
			pool.release(enemy)
