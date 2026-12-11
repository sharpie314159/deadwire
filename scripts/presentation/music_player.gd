class_name MusicPlayer
extends Node
## One looping track at a time, crossfaded. Only listens.

const TRACKS: Dictionary[StringName, AudioStream] = {
	&"hub": preload("res://assets/audio/music_hub.wav"),
	&"combat": preload("res://assets/audio/music_combat.wav"),
	&"boss": preload("res://assets/audio/music_boss.wav"),
}
const FADE_SECONDS: float = 1.5
const SILENT_DB: float = -50.0

var current: StringName

var _players: Array[AudioStreamPlayer] = []
var _active: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i: int in 2:
		var player: AudioStreamPlayer = AudioStreamPlayer.new()
		player.bus = &"Music"
		player.volume_db = SILENT_DB
		add_child(player)
		_players.append(player)


func play(track: StringName) -> void:
	if track == current:
		return
	current = track
	# No one is listening, and a playback left running leaks at exit.
	if DisplayServer.get_name() == "headless":
		return
	var stream: AudioStreamWAV = TRACKS[track]
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
	_active = 1 - _active
	_players[_active].stream = stream
	_players[_active].play()


func _exit_tree() -> void:
	for player: AudioStreamPlayer in _players:
		player.stop()
		player.stream = null


func _process(delta: float) -> void:
	for i: int in 2:
		var target: float = 0.0 if i == _active else SILENT_DB
		_players[i].volume_db = move_toward(
				_players[i].volume_db, target, -SILENT_DB / FADE_SECONDS * delta)
		if i != _active and _players[i].volume_db <= SILENT_DB:
			_players[i].stop()
