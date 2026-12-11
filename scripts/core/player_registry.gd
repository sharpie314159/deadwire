class_name PlayerRegistry
extends Node
## The players in a match, keyed by peer id. There may be none or several.

var _players: Dictionary[int, PlayerSim] = {}


func add_player(peer_id: int, player: PlayerSim) -> void:
	player.net_id = peer_id
	_players[peer_id] = player


func get_player(peer_id: int) -> PlayerSim:
	return _players.get(peer_id)


func peer_ids() -> Array[int]:
	return _players.keys()


func count() -> int:
	return _players.size()


func remove_player(peer_id: int) -> void:
	_players.erase(peer_id)
