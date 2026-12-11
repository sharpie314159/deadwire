extends GutTest
## Armour plates, arc clouds, blinking and the Overclock Bench.

const PLAYER: PackedScene = preload("res://scenes/actors/player/player.tscn")


func _enemy(id: String) -> EnemySim:
	var data: EnemyData = load("res://data/enemies/enemy_%s.tres" % id)
	var enemy: EnemySim = data.scene.instantiate()
	add_child_autofree(enemy)
	enemy.reset_for_spawn(1000, data, 200.0, 1.4, Vector3.ZERO, null)
	return enemy


func test_every_type_builds_and_has_its_animations() -> void:
	for id: String in ["husk", "scuttler", "plated_husk", "capacitor", "glitcher"]:
		var enemy: EnemySim = _enemy(id)
		var animator: AnimationPlayer = enemy.find_child("AnimationPlayer", true, false)
		for animation: String in ["idle", "walk", "run", "attack_a", "death_a", "tear_plank"]:
			assert_true(animator.has_animation(animation), "%s %s" % [id, animation])


func test_a_plate_covers_until_it_is_shot_off() -> void:
	var enemy: EnemySim = _enemy("plated_husk")
	assert_eq(enemy.dismember.plate_on(&"head"), &"plate_helmet")
	enemy.dismember.apply_hit(&"plate_helmet", 150.0, 1.0, false, Vector3.UP, Vector3.FORWARD)
	assert_eq(enemy.dismember.plate_on(&"head"), &"")
	var helmet: Node3D = enemy.find_child("PlateHelmet", true, false)
	assert_false(helmet.visible)


func test_a_capacitor_leaves_an_arc_cloud_that_hurts() -> void:
	var clouds: ArcCloudSystem = ArcCloudSystem.new()
	add_child_autofree(clouds)
	var registry: PlayerRegistry = PlayerRegistry.new()
	add_child_autofree(registry)
	var player: PlayerSim = PLAYER.instantiate()
	add_child_autofree(player)
	registry.add_player(1, player)
	clouds.players = registry
	var enemy: EnemySim = _enemy("capacitor")
	enemy.health.apply_damage(10000.0, 1, &"torso")
	assert_eq(clouds.active_count(), 1)
	for i: int in 40:
		clouds.step(1.0 / 60.0)
	assert_lt(player.health.current, 100.0)


func test_overclocking_doubles_damage_once() -> void:
	var data: WeaponData = load("res://data/weapons/weapon_hornet.tres")
	var base: ResolvedWeapon = ResolvedWeapon.from_data(data)
	var better: ResolvedWeapon = base.overclock()
	assert_eq(better.stat(StatIds.WEAPON_DAMAGE, null), 2.0 * base.stat(StatIds.WEAPON_DAMAGE, null))
	assert_eq(better.display_name, "Hornet Mk II: Swarmcaller")
	assert_false(base.overclocked)
	assert_eq(better.view_model, base.view_model)


func test_holster_frame_adds_a_slot() -> void:
	var player: PlayerSim = PLAYER.instantiate()
	add_child_autofree(player)
	var frame: CyberwareData = load("res://data/cyberware/holster_frame.tres")
	player.cyberware.install(frame)
	for id: String in ["tally9", "breaker", "hornet"]:
		var data: WeaponData = load("res://data/weapons/weapon_%s.tres" % id)
		player.inventory.give(WeaponState.create(ResolvedWeapon.from_data(data)))
	assert_eq(player.inventory.weapons.size(), 3)
