class_name CombatResolver
extends RefCounted
## Turns a shot or swing into damage with a ray against the world and hitboxes.

const WORLD_LAYER: int = 1
const HITBOX_LAYER: int = 1 << 3
const MELEE_RANGE: float = 1.8
## One hit kills a round 1-9 enemy.
const MELEE_DAMAGE: float = 150.0
const MELEE_FORCE: float = 2.0
const BOSS_MELEE_CAP: float = 400.0
## How far an arc jumps, and the damage it keeps.
const CHAIN_REACH: float = 4.5
const CHAIN_SHARE: float = 0.8
## Damage kept after passing through a body.
const PIERCE_SHARE: float = 0.7


static func fire(player: PlayerSim, state: WeaponState, rng: RandomNumberGenerator) -> void:
	if not NetSession.is_authority():
		return
	var weapon: ResolvedWeapon = state.weapon
	var origin: Vector3 = player.view_pivot.global_position
	var spread: float = deg_to_rad(player.spread_degrees(weapon))
	var reach: float = weapon.stat(StatIds.WEAPON_RANGE, player.modifiers)
	var pellets: int = maxi(roundi(weapon.stat(StatIds.WEAPON_PELLETS, player.modifiers)), 1)
	# Pellets are totalled per target, so one shot scores one hit on each.
	var totals: Dictionary[HealthComponent, DamagePacket] = {}
	var owners: Dictionary[HealthComponent, int] = {}
	var bodies: Dictionary[HealthComponent, DismemberComponent] = {}
	var passes: int = 1 + maxi(roundi(
			weapon.stat(StatIds.WEAPON_PENETRATION, player.modifiers)), 0)
	for i: int in pellets:
		var direction: Vector3 = spread_direction(player.aim_basis(), spread, rng)
		var passed: Array[RID] = []
		var share: float = 1.0
		for through: int in passes:
			var hit: Dictionary = _cast(player, origin, direction, reach, passed)
			var end: Vector3 = origin + direction * reach
			var normal: Vector3 = Vector3.ZERO
			if not hit.is_empty():
				end = hit["position"]
				normal = hit["normal"]
			var flesh: bool = not hit.is_empty() and hit["collider"] is HitboxComponent
			# One tracer per pellet, to the first thing it reached.
			if through == 0:
				Events.weapon_fired.emit(player.net_id, weapon.id, end, normal, flesh)
			var struck_by: Object = null if hit.is_empty() else hit["collider"]
			if struck_by != null and struck_by.has_meta(&"hazard"):
				var hazard: Hazard = struck_by.get_meta(&"hazard")
				hazard.set_off()
			if struck_by is ShootTarget:
				var target: ShootTarget = struck_by
				target.hit()
			if not flesh:
				break
			var hitbox: HitboxComponent = hit["collider"]
			for part: Node in hitbox.get_parent().get_children():
				passed.append((part as CollisionObject3D).get_rid())
			if hitbox.health == null or hitbox.health.is_dead():
				continue
			# A riot shield stops the round dead.
			if EnemyBehaviour.blocks(hitbox.get_parent().get_parent() as EnemySim, hitbox.location,
					direction, weapon.element):
				Events.sounded.emit("Shield", end)
				break
			var packet: DamagePacket = totals.get(hitbox.health)
			if packet == null:
				packet = _packet(player, 0.0, hitbox.part, end, normal)
				packet.force = weapon.stat(StatIds.WEAPON_FORCE, player.modifiers)
				packet.direction = direction
				packet.element = weapon.element
				totals[hitbox.health] = packet
				owners[hitbox.health] = hitbox.owner_id
				bodies[hitbox.health] = hitbox.dismember
			elif hitbox.part == HitboxComponent.HEAD:
				packet.hit_part = hitbox.part
			var damage: float = share * DamageCalculator.compute(
					weapon, hitbox.part, origin.distance_to(end), player.modifiers)
			var location: StringName = hitbox.location
			var plate: StringName = &"" if hitbox.dismember == null \
					else hitbox.dismember.plate_on(location)
			if not plate.is_empty():
				# The plate takes the hit; only part of it reaches the body.
				packet.locations[plate] = packet.locations.get(plate, 0.0) + damage
				damage *= hitbox.dismember.data.armour_share
				location = &""
			packet.physical += damage
			if location != &"":
				packet.locations[location] = packet.locations.get(location, 0.0) + damage
			share *= PIERCE_SHARE
	for health: HealthComponent in totals:
		_apply(player, health, owners[health], bodies[health], totals[health])
	var arcs: int = roundi(weapon.stat(StatIds.WEAPON_CHAIN, player.modifiers))
	if arcs > 0 and not totals.is_empty():
		_chain(player, weapon, totals, arcs)


## Jumps from the last body struck to the nearest one not yet struck.
static func _chain(player: PlayerSim, weapon: ResolvedWeapon,
		struck: Dictionary[HealthComponent, DamagePacket], arcs: int) -> void:
	var done: Dictionary[HealthComponent, bool] = {}
	var from: Vector3
	for health: HealthComponent in struck:
		done[health] = true
		from = struck[health].hit_position
	var damage: float = weapon.stat(StatIds.WEAPON_DAMAGE, player.modifiers)
	var sphere: SphereShape3D = SphereShape3D.new()
	sphere.radius = CHAIN_REACH
	var space: PhysicsDirectSpaceState3D = player.get_world_3d().direct_space_state
	for i: int in arcs:
		var query: PhysicsShapeQueryParameters3D = PhysicsShapeQueryParameters3D.new()
		query.shape = sphere
		query.transform = Transform3D(Basis.IDENTITY, from)
		query.collision_mask = HITBOX_LAYER
		query.collide_with_areas = true
		query.collide_with_bodies = false
		var best: HitboxComponent = null
		for found: Dictionary in space.intersect_shape(query, 64):
			var found_area: Object = found["collider"]
			var hitbox: HitboxComponent = found_area as HitboxComponent
			if hitbox == null or hitbox.health == null or hitbox.health.is_dead() \
					or done.has(hitbox.health) or hitbox.part == HitboxComponent.HEAD:
				continue
			if best == null or from.distance_squared_to(hitbox.global_position) \
					< from.distance_squared_to(best.global_position):
				best = hitbox
		if best == null:
			return
		damage *= CHAIN_SHARE
		done[best.health] = true
		var packet: DamagePacket = _packet(
				player, damage, best.part, best.global_position, Vector3.UP)
		packet.element = weapon.element
		Events.weapon_fired.emit(player.net_id, weapon.id, best.global_position, Vector3.UP, true)
		from = best.global_position
		_apply(player, best.health, best.owner_id, best.dismember, packet)


static func melee(player: PlayerSim) -> void:
	if not NetSession.is_authority():
		return
	Events.melee_swung.emit(player.net_id)
	var strength: float = player.modifiers.get_stat(StatIds.PLAYER_MELEE_MULTIPLIER, 1.0)
	var damage: float = player.melee_damage * strength
	if player.blades_left > 0.0:
		damage = 100000.0
	var origin: Vector3 = player.view_pivot.global_position
	var hit: Dictionary = _cast(player, origin, -player.aim_basis().z, MELEE_RANGE)
	if hit.is_empty() or not hit["collider"] is HitboxComponent:
		return
	var hitbox: HitboxComponent = hit["collider"]
	var position: Vector3 = hit["position"]
	var normal: Vector3 = hit["normal"]
	if EnemyBehaviour.blocks(hitbox.get_parent().get_parent() as EnemySim, hitbox.location,
			-player.aim_basis().z, null):
		Events.sounded.emit("Shield", position)
		return
	if hitbox.health != null and not hitbox.health.is_dead():
		var packet: DamagePacket = _packet(player, damage, &"melee", position, normal)
		packet.force = MELEE_FORCE
		packet.direction = -player.aim_basis().z
		var owner_node: Node = hitbox.get_parent().get_parent()
		var is_boss: bool = owner_node is EnemySim and (owner_node as EnemySim).data is BossData
		if is_boss:
			# No blade one-shots a boss.
			packet.physical = minf(packet.physical, BOSS_MELEE_CAP * strength)
		var plate: StringName = &"" if hitbox.dismember == null \
				else hitbox.dismember.plate_on(hitbox.location)
		if not plate.is_empty():
			packet.locations[plate] = damage * (4.0 if player.has_perk(&"piston") else 1.0)
			packet.physical *= hitbox.dismember.data.armour_share
		elif hitbox.location != &"":
			packet.locations[hitbox.location] = damage
		if player.has_perk(&"piston") and not is_boss:
			var struck: Node = hitbox.get_parent().get_parent()
			if struck is EnemySim:
				(struck as EnemySim).move_and_collide(-player.aim_basis().z * Vector3(1, 0, 1) * 2.0)
		_apply(player, hitbox.health, hitbox.owner_id, hitbox.dismember, packet)


## A random direction in a cone of the given half angle around -Z of `basis`.
static func spread_direction(basis: Basis, half_angle: float,
		rng: RandomNumberGenerator) -> Vector3:
	var radius: float = tan(half_angle) * sqrt(rng.randf())
	var turn: float = rng.randf() * TAU
	var local: Vector3 = Vector3(cos(turn) * radius, sin(turn) * radius, -1.0)
	return (basis * local).normalized()


static func _cast(player: PlayerSim, origin: Vector3, direction: Vector3,
		reach: float, exclude: Array[RID] = []) -> Dictionary:
	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
			origin, origin + direction * reach, WORLD_LAYER | HITBOX_LAYER)
	query.collide_with_areas = true
	query.exclude = exclude
	return player.get_world_3d().direct_space_state.intersect_ray(query)


static func _packet(player: PlayerSim, amount: float, zone: StringName, position: Vector3,
		normal: Vector3) -> DamagePacket:
	var packet: DamagePacket = DamagePacket.new()
	packet.physical = amount
	packet.source_id = player.net_id
	packet.hit_part = zone
	packet.hit_position = position
	packet.hit_normal = normal
	return packet


static func _apply(player: PlayerSim, health: HealthComponent, victim_id: int,
		body: DismemberComponent, packet: DamagePacket) -> void:
	if packet.element != null:
		var raw: float = packet.physical * packet.element.share
		packet.physical -= raw
		packet.elemental = raw
	health.apply_packet(packet)
	if body != null:
		for location: StringName in packet.locations:
			body.apply_hit(location, packet.locations[location], packet.force, health.is_dead(),
					packet.hit_position, packet.direction)
	Events.damage_dealt.emit(player.net_id, victim_id, packet.hit_part, health.is_dead())
	if packet.element != null and not health.is_dead():
		Events.element_hit.emit(victim_id, packet.element, packet.elemental, player.net_id)
