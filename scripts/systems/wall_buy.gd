class_name WallBuy
extends Interactable
## Sells a weapon, or half-price ammunition for one already carried.

@export var weapon: WeaponData
@export var cost: int = 750


func get_prompt(player: PlayerSim) -> String:
	if economy == null:
		return ""
	var owned: WeaponState = _owned(player)
	if owned == null:
		return "Hold {interact} to buy %s — %d" % [weapon.display_name, cost]
	if _is_full(player, owned):
		return ""
	return "Hold {interact} to buy ammo — %d" % [ammo_cost(player)]


func ammo_cost(player: PlayerSim = null) -> int:
	var price: float = floorf(cost / 2.0)
	if player != null:
		price = player.modifiers.get_stat(StatIds.ECONOMY_AMMO_PRICE, price)
	return roundi(price)


func can_interact(player: PlayerSim) -> bool:
	if economy == null:
		return false
	var owned: WeaponState = _owned(player)
	if owned == null:
		return economy.get_points(player.net_id) >= cost
	return not _is_full(player, owned) and economy.get_points(player.net_id) >= ammo_cost(player)


func interact(player: PlayerSim) -> void:
	if not NetSession.is_authority() or not can_interact(player):
		return
	var owned: WeaponState = _owned(player)
	if owned == null:
		if economy.try_purchase(player.net_id, cost):
			player.weapons.give(
					WeaponState.create(Armoury.for_player(weapon, player), player.modifiers))
	elif economy.try_purchase(player.net_id, ammo_cost(player)):
		var fresh: WeaponState = WeaponState.create(owned.weapon, player.modifiers)
		player.weapons.refill(owned, fresh.ammo, fresh.reserve)


func _owned(player: PlayerSim) -> WeaponState:
	for state: WeaponState in player.inventory.weapons:
		if state.weapon.id == weapon.id:
			return state
	return null


func _is_full(player: PlayerSim, owned: WeaponState) -> bool:
	var fresh: WeaponState = WeaponState.create(owned.weapon, player.modifiers)
	return owned.ammo >= fresh.ammo and owned.reserve >= fresh.reserve
