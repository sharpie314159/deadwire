class_name EnemyAudio
extends AudioStreamPlayer3D
## One enemy's voice: idle groans, a cry on giving chase, attacks and death.

const IDLE: AudioStream = preload("res://assets/audio/husk_idle.wav")
const AGGRO: AudioStream = preload("res://assets/audio/husk_aggro.wav")
const ATTACK: AudioStream = preload("res://assets/audio/husk_attack.wav")
const DIE: AudioStream = preload("res://assets/audio/husk_die.wav")

@export var enemy: EnemySim
@export var brain: EnemyBrain
## Replaces the plain attack snarl for types with a voice of their own.
@export var attack_sound: AudioStream
## Smaller enemies speak higher.
@export var pitch: float = 1.0

var _wait: float = 0.0
var _chasing: bool = false


func _ready() -> void:
	bus = &"SFX"
	unit_size = 6.0
	max_distance = 40.0
	enemy.spawned.connect(_reset)
	enemy.died.connect(func(_killer_id: int) -> void: _say(DIE))
	brain.attack_started.connect(func() -> void:
		Events.sounded.emit("Snarl", enemy.global_position)
		_say(ATTACK if attack_sound == null else attack_sound))


func _process(delta: float) -> void:
	if not enemy.active or enemy.is_dead():
		return
	if not _chasing and brain.state == EnemyBrain.State.CHASE:
		_chasing = true
		_say(AGGRO)
	_wait -= delta
	if _wait <= 0.0:
		# Cosmetic only, so it need not follow the match seed.
		_wait = randf_range(4.0, 10.0)
		if not playing:
			_say(IDLE)


func _say(sound: AudioStream) -> void:
	stream = sound
	pitch_scale = pitch * randf_range(0.85, 1.15)
	play()


func _reset() -> void:
	_chasing = false
	_wait = randf_range(0.5, 6.0)
