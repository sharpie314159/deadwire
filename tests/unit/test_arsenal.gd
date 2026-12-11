extends GutTest
## Every weapon's data, burst fire and the launcher's shells.

const PLAYER: PackedScene = preload("res://scenes/actors/player/player.tscn")
const IDS: Array[String] = [
	"tally9", "breaker", "hornet", "longhaul", "meridian", "grinder", "hammerfall", "flux", "static_lance",
]
const DELTA: float = 1.0 / 60.0


func test_every_weapon_is_complete_and_animated() -> void:
	for id: String in IDS:
		var data: WeaponData = load("res://data/weapons/weapon_%s.tres" % id)
		assert_eq(String(data.id), id)
		assert_not_null(data.fire_sound, id)
		var model: Node = data.view_model.instantiate()
		var animator: AnimationPlayer = model.find_child("AnimationPlayer", true, false)
		for animation: String in ["draw", "fire", "reload"]:
			assert_true(animator.has_animation(animation), "%s %s" % [id, animation])
		for part: StringName in [data.right_hand_part, data.left_hand_part]:
			assert_not_null(model.find_child(String(part), true, false), "%s %s" % [id, part])
		model.free()


func test_a_burst_fires_three_from_one_press() -> void:
	var player: PlayerSim = PLAYER.instantiate()
	add_child_autofree(player)
	var data: WeaponData = load("res://data/weapons/weapon_meridian.tres")
	player.weapons.give(WeaponState.create(ResolvedWeapon.from_data(data), player.modifiers))
	var command: PlayerCommand = PlayerCommand.new()
	command.buttons = PlayerCommand.Flag.FIRE
	var shots: int = 0
	for i: int in 40:
		if player.weapons.step(command, DELTA) == WeaponController.Action.FIRE:
			shots += 1
	assert_eq(shots, 3)
	assert_eq(player.inventory.current().ammo, 27)
