extends Node
## Wraps the multiplayer API: hosting, joining, the lobby and the messages of a match.
## Single-player runs on Godot's default offline peer.

signal roster_changed
signal match_requested(setup: Dictionary)
signal left(reason: String)
signal command_received(peer_id: int, data: PackedByteArray)
signal snapshot_received(data: PackedByteArray)
signal event_received(name: StringName, args: Array)
signal choice_received(peer_id: int, kind: StringName, value: String)
signal peer_left(peer_id: int)

const PORT: int = 7777
const MAX_PLAYERS: int = 4

## Peer id to {name, loadout}. The host's copy is the true one.
var roster: Dictionary = {}
## Artificial one-way delay on outgoing match messages, for testing.
var latency_ms: int = 0

var _delayed: Array[Array] = []
var _my_name: String = "Courier"
var _my_loadout: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected)
	multiplayer.connection_failed.connect(leave.bind("Could not connect"))
	multiplayer.server_disconnected.connect(leave.bind("The host left"))


## Gameplay code checks this before changing rules state.
func is_authority() -> bool:
	return multiplayer.is_server()


## True while connected to other players, as host or client.
func is_networked() -> bool:
	return multiplayer.multiplayer_peer != null \
			and not multiplayer.multiplayer_peer is OfflineMultiplayerPeer


func host(player_name: String, loadout: Dictionary, port: int = PORT) -> bool:
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	if peer.create_server(port, MAX_PLAYERS - 1) != OK:
		return false
	multiplayer.multiplayer_peer = peer
	roster = {1: {"name": player_name, "loadout": NetCodec.clean_loadout(loadout)}}
	roster_changed.emit()
	return true


func join(address: String, player_name: String, loadout: Dictionary, port: int = PORT) -> bool:
	var peer: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	if address.is_empty() or peer.create_client(address, port) != OK:
		return false
	multiplayer.multiplayer_peer = peer
	_my_name = player_name
	_my_loadout = loadout
	roster = {}
	return true


func leave(reason: String = "") -> void:
	if not is_networked():
		return
	multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	roster = {}
	_delayed.clear()
	left.emit(reason)


## The host starts the match for everyone.
func start_match(setup: Dictionary) -> void:
	if not is_networked() or not is_authority():
		return
	_start.rpc(setup)
	match_requested.emit(setup)


func send_command(data: PackedByteArray) -> void:
	_later(func() -> void: _command.rpc_id(1, data))


func send_snapshot(data: PackedByteArray) -> void:
	_later(func() -> void: _snapshot.rpc(data))


## A one-off from the host. Reliable ones always arrive, in order.
func send_event(event: StringName, args: Array, reliable: bool = true) -> void:
	if reliable:
		_later(func() -> void: _event.rpc(event, args))
	else:
		_later(func() -> void: _quick_event.rpc(event, args))


## A client's menu pick, for the host to apply.
func send_choice(kind: StringName, value: String) -> void:
	_later(func() -> void: _choice.rpc_id(1, kind, value))


func _process(_delta: float) -> void:
	var now: int = Time.get_ticks_msec()
	while not _delayed.is_empty():
		var due: int = _delayed[0][0]
		if due > now:
			break
		var send: Callable = _delayed.pop_front()[1]
		if is_networked():
			send.call()


func _later(send: Callable) -> void:
	if not is_networked() or (is_authority() and multiplayer.get_peers().is_empty()):
		return
	if latency_ms <= 0:
		send.call()
	else:
		_delayed.append([Time.get_ticks_msec() + latency_ms, send])


func _on_connected() -> void:
	_register.rpc_id(1, _my_name, _my_loadout)


func _on_peer_disconnected(peer_id: int) -> void:
	if not is_authority():
		return
	roster.erase(peer_id)
	peer_left.emit(peer_id)
	_roster.rpc(roster)
	roster_changed.emit()


@rpc("any_peer", "call_remote", "reliable")
func _register(player_name: String, loadout: Dictionary) -> void:
	if not is_authority():
		return
	var id: int = multiplayer.get_remote_sender_id()
	# Nothing a client says is taken as it comes.
	roster[id] = {"name": player_name.left(24), "loadout": NetCodec.clean_loadout(loadout)}
	_roster.rpc(roster)
	roster_changed.emit()


@rpc("authority", "call_remote", "reliable")
func _roster(entries: Dictionary) -> void:
	roster = entries
	roster_changed.emit()


@rpc("authority", "call_remote", "reliable")
func _start(setup: Dictionary) -> void:
	match_requested.emit(setup)


@rpc("any_peer", "call_remote", "unreliable_ordered")
func _command(data: PackedByteArray) -> void:
	if is_authority() and data.size() < 1024:
		command_received.emit(multiplayer.get_remote_sender_id(), data)


@rpc("authority", "call_remote", "unreliable_ordered")
func _snapshot(data: PackedByteArray) -> void:
	snapshot_received.emit(data)


@rpc("authority", "call_remote", "reliable")
func _event(event: StringName, args: Array) -> void:
	event_received.emit(event, args)


@rpc("authority", "call_remote", "unreliable")
func _quick_event(event: StringName, args: Array) -> void:
	event_received.emit(event, args)


@rpc("any_peer", "call_remote", "reliable")
func _choice(kind: StringName, value: String) -> void:
	if is_authority():
		choice_received.emit(multiplayer.get_remote_sender_id(), kind, value.left(64))
