class_name InventoryComponent
extends Node
## The weapons a player carries.

signal weapon_changed(state: WeaponState)
signal grenades_changed(count: int)

const MAX_GRENADES: int = 2

@export var slots: int = 2
@export var modifiers: ModifierStack

var weapons: Array[WeaponState] = []
var index: int = 0
var grenades: int = 0


func current() -> WeaponState:
	return null if weapons.is_empty() else weapons[index]


## Fills a free slot, otherwise replaces the weapon in hand.
func give(state: WeaponState) -> void:
	var capacity: int = slots if modifiers == null \
			else roundi(modifiers.get_stat(StatIds.INVENTORY_SLOTS, slots))
	if weapons.size() < capacity:
		weapons.append(state)
		index = weapons.size() - 1
	else:
		weapons[index] = state
	weapon_changed.emit(state)


func swap() -> bool:
	if weapons.size() < 2:
		return false
	index = (index + 1) % weapons.size()
	weapon_changed.emit(current())
	return true


func set_grenades(count: int) -> void:
	grenades = clampi(count, 0, MAX_GRENADES)
	grenades_changed.emit(grenades)
