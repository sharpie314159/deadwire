class_name Workbench
extends Interactable
## Swaps the weapon in hand to another of its saved Gunsmith builds. Needs power.

@export var cost: int = 1500


func get_prompt(player: PlayerSim) -> String:
	var next: int = next_slot(player)
	if economy == null or next < 0:
		return ""
	if world != null and not world.powered:
		return "Workbench offline — restore power"
	return "Hold {interact} to fit build %d — %d" % [next + 1, cost]


## The next saved build that differs from what is in hand, or -1.
func next_slot(player: PlayerSim) -> int:
	var state: WeaponState = player.inventory.current()
	if state == null:
		return -1
	var id: String = String(state.weapon.id)
	var saved: Dictionary = player.saved_builds.get(id, {})
	var current: Dictionary = player.builds.get(id, {})
	var slots: Array = saved.keys()
	slots.sort()
	for key: String in slots:
		if saved[key] != current:
			return int(key)
	return -1


func can_interact(player: PlayerSim) -> bool:
	return economy != null and next_slot(player) >= 0 and (world == null or world.powered) \
			and economy.get_points(player.net_id) >= cost


func interact(player: PlayerSim) -> void:
	if not NetSession.is_authority() or not can_interact(player):
		return
	var state: WeaponState = player.inventory.current()
	var id: String = String(state.weapon.id)
	var saved: Dictionary = player.saved_builds[id]
	var build: Dictionary = saved[str(next_slot(player))]
	if not economy.try_purchase(player.net_id, cost):
		return
	player.builds[id] = build.duplicate(true)
	var data: WeaponData = load("res://data/weapons/weapon_%s.tres" % id)
	var weapon: ResolvedWeapon = Armoury.for_player(data, player)
	state.weapon = weapon.overclock() if state.weapon.overclocked else weapon
	var fresh: WeaponState = WeaponState.create(state.weapon, player.modifiers)
	player.weapons.refill(state, fresh.ammo, fresh.reserve)
	player.inventory.weapon_changed.emit(state)
