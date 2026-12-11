class_name SoundPlayer
extends Node
## The local player's sounds. Only listens.

const VOICES: int = 12
const RELOAD: AudioStream = preload("res://assets/audio/reload.wav")
const SHELL: AudioStream = preload("res://assets/audio/shell.wav")
const HIT: AudioStream = preload("res://assets/audio/hit.wav")
const HEAD_HIT: AudioStream = preload("res://assets/audio/head_hit.wav")
const KILL: AudioStream = preload("res://assets/audio/kill.wav")
const MELEE: AudioStream = preload("res://assets/audio/melee.wav")
const HURT: AudioStream = preload("res://assets/audio/hurt.wav")
const STEP: AudioStream = preload("res://assets/audio/step.wav")
const LAND: AudioStream = preload("res://assets/audio/land.wav")
const SLIDE: AudioStream = preload("res://assets/audio/slide.wav")
const CLIMB: AudioStream = preload("res://assets/audio/climb.wav")
const ROUND_START: AudioStream = preload("res://assets/audio/round_start.wav")
const ROUND_END: AudioStream = preload("res://assets/audio/round_end.wav")

var _player: PlayerSim
var _voices: Array[AudioStreamPlayer] = []
var _next: int = 0
var _health: float = 0.0
## One sound per kind per frame, so shotgun pellets do not stack.
var _heard: Dictionary[AudioStream, int] = {}


func _ready() -> void:
	for i: int in VOICES:
		var voice: AudioStreamPlayer = AudioStreamPlayer.new()
		voice.bus = &"SFX"
		add_child(voice)
		_voices.append(voice)
	Events.weapon_fired.connect(_on_weapon_fired)
	Events.melee_swung.connect(_on_melee_swung)
	Events.damage_dealt.connect(_on_damage_dealt)
	Events.round_started.connect(func(_number: int) -> void: _play(ROUND_START))
	Events.round_cleared.connect(func(_number: int) -> void: _play(ROUND_END))


func bind(player: PlayerSim, camera: CameraRig) -> void:
	player.movement.movement_state_changed.connect(_on_movement_changed)
	camera.stepped.connect(_play.bind(STEP))
	camera.landed.connect(func(_speed: float) -> void: _play(LAND))
	_player = player
	_health = player.health.current
	player.health.changed.connect(_on_health_changed)
	player.weapons.reload_started.connect(func(_seconds: float) -> void: _play(RELOAD))
	player.weapons.shell_loaded.connect(_play.bind(SHELL))


func _on_movement_changed(state: PlayerMovement.State) -> void:
	match state:
		PlayerMovement.State.SLIDE:
			_play(SLIDE)
		PlayerMovement.State.MANTLE, PlayerMovement.State.VAULT:
			_play(CLIMB)


func _play(stream: AudioStream) -> void:
	var frame: int = Engine.get_process_frames()
	if stream == null or _heard.get(stream, -1) == frame:
		return
	_heard[stream] = frame
	var voice: AudioStreamPlayer = _voices[_next]
	_next = (_next + 1) % VOICES
	voice.stream = stream
	voice.pitch_scale = randf_range(0.96, 1.04)
	voice.play()


func _on_weapon_fired(player_id: int, _id: StringName, _end: Vector3, _normal: Vector3,
		_on_flesh: bool) -> void:
	if _player != null and player_id == _player.net_id:
		_play(_player.inventory.current().weapon.fire_sound)


func _on_melee_swung(player_id: int) -> void:
	if _player != null and player_id == _player.net_id:
		_play(MELEE)


func _on_damage_dealt(attacker_id: int, _victim_id: int, zone: StringName, killed: bool) -> void:
	if _player == null or attacker_id != _player.net_id:
		return
	if killed:
		_play(KILL)
	else:
		_play(HEAD_HIT if zone == HitboxComponent.HEAD else HIT)


func _on_health_changed(current: float, _maximum: float) -> void:
	if current < _health:
		_play(HURT)
	_health = current
