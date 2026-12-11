class_name OverclockBench
extends Interactable
## Upgrades the weapon in hand, once. Needs power.

@export var cost: int = 5000


func get_prompt(player: PlayerSim) -> String:
	var state: WeaponState = player.inventory.current()
	if economy == null or state == null or state.weapon.overclocked:
		return ""
	if world != null and not world.powered:
		return "Overclock Bench offline — restore power"
	return "Hold {interact} to overclock %s — %d" % [state.weapon.display_name, cost]


func can_interact(player: PlayerSim) -> bool:
	var state: WeaponState = player.inventory.current()
	return economy != null and state != null and not state.weapon.overclocked \
			and (world == null or world.powered) and economy.get_points(player.net_id) >= cost


func interact(player: PlayerSim) -> void:
	if not NetSession.is_authority() or not can_interact(player) \
			or not economy.try_purchase(player.net_id, cost):
		return
	var state: WeaponState = player.inventory.current()
	state.weapon = state.weapon.overclock()
	var fresh: WeaponState = WeaponState.create(state.weapon, player.modifiers)
	player.weapons.refill(state, fresh.ammo, fresh.reserve)
	player.inventory.weapon_changed.emit(state)
