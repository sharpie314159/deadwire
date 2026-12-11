class_name AbilitySystem
extends Node
## Authoritative effects of active implants, hacks and special moves.

## Presentation: these enemies are outlined for this long.
signal tagged(seconds: float)
signal beam(from: Vector3, to: Vector3, colour: Color)

const SCAN_RANGE: float = 30.0
## Cosine of the quick-scan cone's half angle.
const SCAN_CONE: float = 0.94
const TEMPO_SCALE: float = 0.4
const TEMPO_PLAYER: float = 0.8

var enemies: EnemyRegistry
var elements: ElementSystem
var grenades: GrenadeSystem
var stations: Array[Interactable] = []

var _tempo_left: float = 0.0
var _heals: Dictionary[PlayerSim, Vector2] = {}
var _players: Array[PlayerSim] = []


func register(player: PlayerSim) -> void:
	_players.append(player)
	player.cyberware.used.connect(_on_used.bind(player))
	player.moves.shockwave.connect(_shockwave.bind(player))


func step(delta: float) -> void:
	if not NetSession.is_authority():
		return
	if _tempo_left > 0.0:
		_tempo_left -= delta
		if _tempo_left <= 0.0:
			_set_tempo(1.0, 1.0)
	for player: PlayerSim in _heals.keys():
		var heal: Vector2 = _heals[player]
		player.health.heal(heal.x * delta)
		heal.y -= delta
		if heal.y <= 0.0:
			_heals.erase(player)
		else:
			_heals[player] = heal


## Enemies spawned during a slow also run slow.
func tempo_scale() -> float:
	return TEMPO_SCALE if _tempo_left > 0.0 else 1.0


## The nearest enemy inside the aim cone.
func scan(player: PlayerSim) -> EnemySim:
	if enemies == null:
		return null
	var from: Vector3 = player.view_pivot.global_position
	var forward: Vector3 = -player.aim_basis().z
	var best: EnemySim = null
	var best_distance: float = SCAN_RANGE
	for enemy: EnemySim in enemies.enemies:
		var offset: Vector3 = enemy.global_position + Vector3.UP - from
		if not enemy.is_dead() and offset.length() < best_distance \
				and offset.normalized().dot(forward) >= SCAN_CONE:
			best = enemy
			best_distance = offset.length()
	return best


func _on_used(implant: CyberwareData, tier: int, player: PlayerSim) -> void:
	var strength: float = CyberwareData.strength(tier)
	var seconds: float = implant.duration * strength
	var at: Vector3 = player.global_position
	match implant.ability:
		&"threat_overlay", &"ghost_ping":
			tagged.emit(seconds)
		&"tempo":
			_tempo_left = seconds
			_set_tempo(TEMPO_SCALE, TEMPO_PLAYER)
		&"shock_palm":
			_blast(at, 3.0 * strength, &"arc", 90.0 * strength, player)
		&"palm_launcher":
			if grenades != null:
				grenades.launch(player, 140.0 * strength, 1.0 / Engine.physics_ticks_per_second)
		&"razor":
			player.blades_left = seconds
		&"shock_boots":
			_shockwave(4.0 * strength, 80.0 * strength, player)
		&"adrenal":
			_heals[player] = Vector2(30.0 * strength, 3.0)
		&"lockdown":
			if not _lockdown(player):
				player.cyberware.refund(implant)
		&"pulse_wipe":
			_stagger(at, 8.0 * strength, 2.0)
		&"decoy":
			_stagger(at - player.aim_basis().z * 6.0, 6.0, seconds)
		_:
			var target: EnemySim = scan(player)
			if target == null:
				player.cyberware.refund(implant)
				return
			_hack(implant.ability, target, strength, player)


## Hacks that need a target.
func _hack(ability: StringName, target: EnemySim, strength: float, player: PlayerSim) -> void:
	var chest: Vector3 = target.global_position + Vector3.UP
	beam.emit(player.view_pivot.global_position + Vector3.DOWN * 0.2, chest, Color(0.2, 0.9, 1.0))
	match ability:
		&"arc_jolt":
			_apply(target, &"arc", 60.0 * strength, player)
		&"cold_boot":
			_apply(target, &"frost", 20.0 * strength, player)
		&"flashburn":
			_apply(target, &"incendiary", 40.0 * strength, player)
		&"feedback":
			var cyber: bool = target.data.id in [&"glitcher", &"capacitor", &"choir_echo"]
			var damage: float = 150.0 * strength * (2.0 if cyber else 1.0)
			target.status.stun_left = maxf(target.status.stun_left, 1.0)
			target.health.apply_damage(damage, player.net_id, &"torso")
			Events.damage_dealt.emit(player.net_id, target.net_id, &"torso", target.is_dead())


func _apply(target: EnemySim, subtype_id: StringName, damage: float, player: PlayerSim) -> void:
	var subtype: ElementSubtypeData = Armoury.element(subtype_id)
	if elements != null and subtype != null:
		elements.apply(target, subtype, damage, player.net_id,
				100.0 / maxf(subtype.buildup, 1.0))


func _blast(at: Vector3, radius: float, subtype_id: StringName, damage: float,
		player: PlayerSim) -> void:
	var subtype: ElementSubtypeData = Armoury.element(subtype_id)
	if elements != null and subtype != null:
		elements.blast(at, radius, subtype, damage, player.net_id)


## Throws back and hurts everything close by.
func _shockwave(radius: float, damage: float, player: PlayerSim) -> void:
	if enemies == null:
		return
	for enemy: EnemySim in enemies.enemies.duplicate():
		var offset: Vector3 = enemy.global_position - player.global_position
		if enemy.is_dead() or offset.length() > radius:
			continue
		offset.y = 0.0
		enemy.move_and_collide(offset.normalized() * 1.5)
		enemy.status.stun_left = maxf(enemy.status.stun_left, 0.5)
		if damage > 0.0:
			enemy.health.apply_damage(damage, player.net_id, &"torso")
			Events.damage_dealt.emit(player.net_id, enemy.net_id, &"torso", enemy.is_dead())


func _stagger(at: Vector3, radius: float, seconds: float) -> void:
	if enemies == null:
		return
	for enemy: EnemySim in enemies.enemies:
		if not enemy.is_dead() and enemy.global_position.distance_to(at) <= radius:
			enemy.status.stun_left = maxf(enemy.status.stun_left, seconds)


## Repairs the nearest damaged barricade.
func _lockdown(player: PlayerSim) -> bool:
	var best: Barricade = null
	for station: Interactable in stations:
		var window: Barricade = station as Barricade
		if window != null and window.planks < window.max_planks \
				and window.global_position.distance_to(player.global_position) < 12.0 \
				and (best == null or window.global_position.distance_to(player.global_position)
						< best.global_position.distance_to(player.global_position)):
			best = window
	if best == null:
		return false
	best.restore()
	return true


func _set_tempo(enemy_scale: float, player_scale: float) -> void:
	for player: PlayerSim in _players:
		player.tempo = player_scale
	if enemies != null:
		for enemy: EnemySim in enemies.enemies:
			enemy.time_scale = enemy_scale
