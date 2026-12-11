class_name ReviveSystem
extends Node
## Co-op downs: a downed player bleeds out unless a teammate holds Interact beside them.
## Those who bleed out watch until the next round.

signal changed

const BLEED_SECONDS: float = 30.0
const HOLD_SECONDS: float = 3.0
const REACH: float = 2.0
const REVIVE_HEALTH: float = 0.5

var players: PlayerRegistry
## Downed player id to seconds left.
var bleeding: Dictionary[int, float] = {}
## Downed player id to seconds of help received.
var progress: Dictionary[int, float] = {}
## Players waiting for the next round.
var out: Dictionary[int, bool] = {}


func down(player_id: int) -> void:
	var player: PlayerSim = players.get_player(player_id)
	player.down = true
	player.velocity = Vector3.ZERO
	bleeding[player_id] = BLEED_SECONDS
	progress[player_id] = 0.0
	changed.emit()


## Nobody left standing.
func everyone_down() -> bool:
	for id: int in players.peer_ids():
		if not players.get_player(id).health.is_dead():
			return false
	return true


## `buttons` is each player's held buttons this tick.
func step(buttons: Dictionary, delta: float) -> void:
	for id: int in bleeding.keys():
		var fallen: PlayerSim = players.get_player(id)
		if fallen == null:
			_forget(id)
			continue
		if _being_helped(fallen, buttons):
			progress[id] += delta
			if progress[id] >= HOLD_SECONDS:
				_raise(fallen, REVIVE_HEALTH)
			continue
		progress[id] = 0.0
		bleeding[id] -= delta
		if bleeding[id] <= 0.0:
			_forget(id)
			fallen.down = false
			out[id] = true
			changed.emit()


## A new round brings back whoever was out.
func new_round(spawn: Transform3D) -> void:
	for id: int in out.keys():
		var player: PlayerSim = players.get_player(id)
		if player != null:
			player.spawn_at(spawn.origin, spawn.basis.get_euler().y)
			_raise(player, 1.0)
	out.clear()


func _being_helped(fallen: PlayerSim, buttons: Dictionary) -> bool:
	for id: int in players.peer_ids():
		var other: PlayerSim = players.get_player(id)
		if other == fallen or other.health.is_dead():
			continue
		var held: int = buttons.get(id, 0)
		if held & PlayerCommand.Flag.INTERACT \
				and other.global_position.distance_to(fallen.global_position) <= REACH:
			return true
	return false


func _raise(player: PlayerSim, fraction: float) -> void:
	_forget(player.net_id)
	player.down = false
	player.health.revive(fraction)
	changed.emit()


func _forget(id: int) -> void:
	bleeding.erase(id)
	progress.erase(id)
