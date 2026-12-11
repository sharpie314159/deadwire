class_name HealthComponent
extends Node
## Authoritative hit points for an actor. Emits signals; presentation listens.

signal changed(current: float, maximum: float)
signal damaged(amount: float, source_id: int, hit_zone: StringName)
signal died(killer_id: int)
signal revived

## Protection after a self-revive.
const REVIVE_PROTECTION_TICKS: int = 150

@export var max_health: float = 100.0
@export var regen_enabled: bool = false
## Seconds without damage before health starts to return.
@export var regen_delay: float = 4.0
@export var regen_per_second: float = 50.0
@export var modifiers: ModifierStack

var current: float = 0.0
## Self-revives left.
var revives: int = 0
## Survives one killing blow at 1 HP.
var last_breath: bool = false
## While above zero nothing hurts.
var protected_ticks: int = 0

## Below 1 while shielded.
var damage_taken: float = 1.0

var _wait_ticks: int = 0


func _ready() -> void:
	reset()


func maximum() -> float:
	if modifiers == null:
		return max_health
	return modifiers.get_stat(StatIds.PLAYER_MAX_HEALTH, max_health)


func is_dead() -> bool:
	return current <= 0.0


func reset() -> void:
	current = maximum()
	_wait_ticks = 0
	protected_ticks = 0
	damage_taken = 1.0
	changed.emit(current, current)


func apply_packet(packet: DamagePacket) -> void:
	apply_damage(packet.physical, packet.source_id, packet.hit_part)


func apply_damage(amount: float, source_id: int, hit_zone: StringName) -> void:
	if not NetSession.is_authority() or is_dead() or amount <= 0.0 or protected_ticks > 0:
		return
	amount *= damage_taken
	if modifiers != null:
		amount *= maxf(modifiers.get_stat(StatIds.PLAYER_DAMAGE_TAKEN, 1.0), 0.1)
	current = maxf(current - amount, 0.0)
	_wait_ticks = -1
	if is_dead() and last_breath:
		last_breath = false
		current = 1.0
		protect(floori(REVIVE_PROTECTION_TICKS * 0.5))
	damaged.emit(amount, source_id, hit_zone)
	if is_dead() and revives > 0:
		revives -= 1
		current = maximum()
		protected_ticks = REVIVE_PROTECTION_TICKS
		revived.emit()
	changed.emit(current, maximum())
	if is_dead():
		died.emit(source_id)


func heal(amount: float) -> void:
	if is_dead() or amount <= 0.0:
		return
	current = minf(current + amount, maximum())
	changed.emit(current, maximum())


## Back on their feet with a share of their health.
func revive(fraction: float) -> void:
	current = maximum() * fraction
	_wait_ticks = -1
	protect(REVIVE_PROTECTION_TICKS)
	changed.emit(current, maximum())


## Copies the host's value on a client, which runs no damage rules of its own.
func replicate(value: float) -> void:
	if value == current:
		return
	current = value
	changed.emit(current, maximum())


func protect(ticks: int) -> void:
	protected_ticks = maxi(protected_ticks, ticks)


## Advances protection and regeneration by one physics tick.
func step(delta: float) -> void:
	protected_ticks = maxi(protected_ticks - 1, 0)
	if not regen_enabled or is_dead() or current >= maximum():
		return
	if _wait_ticks < 0:
		var delay: float = regen_delay if modifiers == null \
				else modifiers.get_stat(StatIds.PLAYER_REGEN_DELAY, regen_delay)
		_wait_ticks = roundi(delay / delta)
	if _wait_ticks > 0:
		_wait_ticks -= 1
		return
	current = minf(current + regen_per_second * delta, maximum())
	changed.emit(current, maximum())
