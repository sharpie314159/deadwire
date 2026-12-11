class_name LeaperBehaviour
extends EnemyBehaviour
## Crosses the last few metres in one bound. A lost leg ends it.

const WINDUP_SECONDS: float = 0.35
const FLIGHT_SECONDS: float = 0.55
const CLOSEST: float = 3.0
const HEIGHT: float = 1.2
## Nothing taller than this may be in the way.
const CLEARANCE: float = 1.2
const LEGS: Array[StringName] = [&"thigh_l", &"thigh_r", &"shin_l", &"shin_r"]

var _from: Vector3
var _to: Vector3
var _flight: float = -1.0


func step(brain: EnemyBrain, target: PlayerSim, _players: Array[PlayerSim], delta: float,
		push: Vector3) -> bool:
	var enemy: EnemySim = brain.enemy
	if _flight >= 0.0:
		_fly(brain, delta)
		return true
	cooldown = maxf(cooldown - delta, 0.0)
	for leg: StringName in LEGS:
		if enemy.dismember.is_severed(leg):
			windup = 0.0
			return false
	if target == null:
		return false
	var distance: float = brain.flat_distance(target.global_position)
	if windup <= 0.0:
		if cooldown > 0.0 or distance > enemy.data.special_range or distance < CLOSEST \
				or enemy.status.blocks_blink() or not brain.can_see(target, CLEARANCE):
			return false
		windup = WINDUP_SECONDS
		Events.sounded.emit("Servo whine", enemy.global_position)
	brain.stand(delta, push)
	brain.face(target.global_position)
	windup -= delta
	if windup <= 0.0:
		_from = enemy.global_position
		# Lands a step short, ready to swing.
		var away: Vector3 = _from - target.global_position
		away.y = 0.0
		_to = target.global_position + away.normalized() * 1.2
		_flight = 0.0
		brain.attack_started.emit()
	return true


func _fly(brain: EnemyBrain, delta: float) -> void:
	var enemy: EnemySim = brain.enemy
	_flight += delta / FLIGHT_SECONDS
	var share: float = minf(_flight, 1.0)
	var next: Vector3 = _from.lerp(_to, share)
	next.y += sin(share * PI) * HEIGHT
	# The path was checked at take-off, so it carries over anything low.
	enemy.velocity = (next - enemy.global_position) / delta
	enemy.global_position = next
	if share >= 1.0:
		enemy.velocity = Vector3.ZERO
		_flight = -1.0
		cooldown = enemy.data.special_cooldown
