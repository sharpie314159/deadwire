extends GutTest

var system: GrenadeSystem


func before_each() -> void:
	system = GrenadeSystem.new()
	add_child_autofree(system)


func test_falloff_ends_at_the_radius() -> void:
	assert_eq(GrenadeSystem.falloff(0.0), 1.0)
	assert_eq(GrenadeSystem.falloff(GrenadeSystem.RADIUS), GrenadeSystem.EDGE_SHARE)
	assert_eq(GrenadeSystem.falloff(GrenadeSystem.RADIUS + 0.1), 0.0)


func test_blast_kills_a_near_enemy_and_spares_a_far_one() -> void:
	var registry: EnemyRegistry = EnemyRegistry.new()
	add_child_autofree(registry)
	system.enemies = registry
	var near: EnemySim = _husk(registry, Vector3(1.0, 0.0, 0.0))
	var far: EnemySim = _husk(registry, Vector3(12.0, 0.0, 0.0))
	await get_tree().physics_frame
	system.explode(Vector3.ZERO, 1)
	assert_true(near.is_dead())
	assert_false(far.is_dead())


func test_blast_does_not_pass_through_walls() -> void:
	var registry: EnemyRegistry = EnemyRegistry.new()
	add_child_autofree(registry)
	system.enemies = registry
	var wall: StaticBody3D = StaticBody3D.new()
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(0.4, 4.0, 4.0)
	shape.shape = box
	wall.add_child(shape)
	add_child_autofree(wall)
	wall.global_position = Vector3(1.0, 1.0, 0.0)
	var hidden: EnemySim = _husk(registry, Vector3(2.0, 0.0, 0.0))
	await get_tree().physics_frame
	await get_tree().physics_frame
	system.explode(Vector3.ZERO, 1)
	assert_false(hidden.is_dead())


func test_a_thrown_grenade_comes_to_rest_on_the_floor() -> void:
	var floor_body: StaticBody3D = StaticBody3D.new()
	var shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(40.0, 0.5, 40.0)
	shape.shape = box
	floor_body.add_child(shape)
	add_child_autofree(floor_body)
	floor_body.global_position = Vector3(0.0, -0.25, 0.0)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var ends: Array[Vector3] = []
	system.exploded.connect(func(_slot: int, at: Vector3) -> void: ends.append(at))
	var player: PlayerSim = (load("res://scenes/actors/player/player.tscn") as PackedScene).instantiate()
	add_child_autofree(player)
	player.spawn_at(Vector3.ZERO, 0.0)
	assert_true(system.throw_from(player, 1.0 / 60.0))
	for i: int in 200:
		system.step(1.0 / 60.0)
	assert_eq(ends.size(), 1)
	assert_gt(ends[0].y, 0.0)


func _husk(registry: EnemyRegistry, at: Vector3) -> EnemySim:
	var scene: PackedScene = load("res://scenes/actors/enemies/husk.tscn")
	var enemy: EnemySim = scene.instantiate()
	add_child_autofree(enemy)
	var data: EnemyData = load("res://data/enemies/enemy_husk.tres")
	enemy.reset_for_spawn(registry.enemies.size() + 1000, data, 150.0, 1.4, at, null)
	registry.add(enemy)
	return enemy
