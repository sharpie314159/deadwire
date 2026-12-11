class_name CourseTimer
extends Node
## Times a run: leaving the start pad starts the clock, touching the finish stops it.
## Counted in physics ticks.

@export var start_area: Area3D
@export var finish_area: Area3D

var running: bool = false
var seconds: float = 0.0
## Zero until the course has been finished once this session.
var best: float = 0.0

var _ticks: int = 0
var _runner: Node3D
var _ghost: GhostTrace


func _ready() -> void:
	_ghost = GhostTrace.new()
	add_child(_ghost)
	start_area.body_entered.connect(_on_start_entered)
	start_area.body_exited.connect(_on_start_exited)
	finish_area.body_entered.connect(_on_finish_entered)


func _physics_process(delta: float) -> void:
	if not running:
		return
	_ticks += 1
	seconds = _ticks * delta
	if _runner != null:
		_ghost.sample(seconds, _runner.global_position)
	_report()


func _on_start_entered(_body: Node3D) -> void:
	running = false
	_ticks = 0
	seconds = 0.0
	_report()


func _on_start_exited(body: Node3D) -> void:
	running = true
	_ticks = 0
	_runner = body
	_ghost.begin()


func _on_finish_entered(_body: Node3D) -> void:
	if not running:
		return
	running = false
	var record: bool = best == 0.0 or seconds < best
	if record:
		best = seconds
	_ghost.finish(record)
	_report()


func _report() -> void:
	Events.course_timed.emit(seconds, best)
