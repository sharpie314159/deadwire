extends SceneTree
## One peer of a networked soak test; tools/net_soak.py starts several.
## After `--`: --role=host|client --players=N --seconds=S --latency=ms --round=N

var net: Node
var game: Node
var options: Dictionary = {}
var started_at: int = 0
var ticks: int = 0
var largest: int = 0
var snapshots: int = 0
var peak_enemies: int = 0
var asked: bool = false
var born: int = Time.get_ticks_msec()
var everyone: String = ""


func _initialize() -> void:
	for argument: String in OS.get_cmdline_user_args():
		var parts: PackedStringArray = argument.trim_prefix("--").split("=", true, 1)
		options[parts[0]] = parts[1] if parts.size() > 1 else ""


func _process(_delta: float) -> bool:
	if net == null:
		net = root.get_node("NetSession")
		net.latency_ms = int(options.get("latency", "0"))
		net.match_requested.connect(_start)
		net.snapshot_received.connect(func(data: PackedByteArray) -> void:
			snapshots += 1
			largest = maxi(largest, data.size()))
		if options["role"] == "host":
			net.host("host", {})
		else:
			net.join("127.0.0.1", "client", {})
		return false
	if Time.get_ticks_msec() - born > (int(options.get("seconds", "60")) + 90) * 1000:
		print("SOAK FAIL: timed out")
		return true
	if options["role"] == "host" and not asked and net.roster.size() >= int(options["players"]):
		asked = true
		var ids: PackedInt32Array = []
		for id: int in net.roster:
			ids.append(id)
		ids.sort()
		net.start_match({"mode": "survival", "map": "lantern_row", "seed": 7, "peers": ids,
				"loadouts": {}})
	if game == null:
		return false
	var elapsed: float = (Time.get_ticks_msec() - started_at) / 1000.0
	peak_enemies = maxi(peak_enemies, game.enemies.alive_count())
	# The host stops last, so no client is cut off before it has reported.
	var length: float = float(options.get("seconds", "60"))
	if options["role"] == "host":
		length += 8.0
	# Where the host has everyone, taken while all are still connected.
	if options["role"] == "host" and elapsed < length - 9.0:
		everyone = ""
		for id: int in game.players.peer_ids():
			everyone += " %s" % str(game.players.get_player(id).global_position.snappedf(0.1))
	if elapsed < length:
		return false
	var own: Node3D = game.players.get_player(game.local_player_id())
	print("SOAK %s: round %d, players %d, enemies %d (peak %d), at %s, snapshots %d (largest %d B)" % [
			options["role"], game.game_state.round_number, game.players.count(),
			game.enemies.alive_count(), peak_enemies, own.global_position.snappedf(0.1),
			snapshots, largest])
	if options["role"] == "client":
		print("SOAK client corrections %d, worst gap %.2f m" % [game.net.corrections, game.net.worst_gap])
	if options["role"] == "host":
		print("SOAK host saw players at%s" % everyone)
	return true


func _start(setup: Dictionary) -> void:
	var config: Object = load("res://scripts/core/match_config.gd").from_setup(setup)
	game = (load("res://scenes/main/game_root.tscn") as PackedScene).instantiate()
	game.name = "GameRoot"
	root.add_child(game)
	var map: Node = load("res://scenes/maps/lantern_row/lantern_row.tscn").instantiate()
	map.start_round = int(options.get("round", "1"))
	game.start(config, map)
	game.driver = _drive
	started_at = Time.get_ticks_msec()


## Walks a slow circle and shoots at whatever is nearest. The host also keeps everyone
## alive and thins the crowd so rounds move on.
func _drive() -> RefCounted:
	ticks += 1
	var command: Object = load("res://scripts/core/player_command.gd").new()
	var own: Node3D = game.players.get_player(game.local_player_id())
	command.move = Vector2(sin(ticks * 0.02), cos(ticks * 0.02)) * 0.8
	command.look_delta = Vector2(0.02, 0.0)
	if ticks % 20 < 10:
		command.buttons = 1
	if ticks % 300 == 0:
		command.buttons |= 4
	if options["role"] == "host":
		for id: int in game.players.peer_ids():
			game.players.get_player(id).health.protect(60)
		if ticks % 150 == 0:
			for enemy: Node in game.enemies.enemies:
				if not enemy.is_dead():
					enemy.health.apply_damage(100000.0, own.net_id, &"torso")
					break
	return command
