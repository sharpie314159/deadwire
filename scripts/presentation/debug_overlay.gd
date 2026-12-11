class_name DebugOverlay
extends Label
## Balance numbers, on F3: round, enemies alive and queued, points a minute and damage a
## second.

var game: GameRoot

var _damage: float = 0.0
var _earned: int = 0
var _last_points: int = -1
var _seconds: float = 0.0
## Health seen on each enemy, to measure what was taken.
var _health: Dictionary[int, float] = {}


func _ready() -> void:
	position = Vector2(16.0, 140.0)
	add_theme_font_size_override("font_size", 18)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()


func _physics_process(delta: float) -> void:
	if game == null or game.players.count() == 0:
		return
	_seconds += delta
	for enemy: EnemySim in game.enemies.enemies:
		var before: float = _health.get(enemy.net_id, enemy.health.maximum())
		_damage += maxf(before - enemy.health.current, 0.0)
		_health[enemy.net_id] = enemy.health.current
	var points: int = game.economy.get_points(game.local_player_id())
	if _last_points >= 0:
		_earned += maxi(points - _last_points, 0)
	_last_points = points
	if visible:
		var minutes: float = maxf(_seconds / 60.0, 0.001)
		text = "round %d\nalive %d\nqueued %d\npoints/min %d\ndps %.1f\nfps %d" % [
				game.game_state.round_number, game.enemies.alive_count(), game.waves.to_spawn,
				roundi(_earned / minutes), _damage / maxf(_seconds, 0.001),
				roundi(Engine.get_frames_per_second())]
