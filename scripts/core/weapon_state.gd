class_name WeaponState
extends RefCounted
## One carried weapon and its ammunition.

var weapon: ResolvedWeapon
var ammo: int = 0
var reserve: int = 0


static func create(resolved: ResolvedWeapon, modifiers: ModifierStack = null) -> WeaponState:
	var state: WeaponState = WeaponState.new()
	state.weapon = resolved
	state.ammo = roundi(resolved.stat(StatIds.WEAPON_MAG_SIZE, modifiers))
	state.reserve = roundi(resolved.stat(StatIds.WEAPON_RESERVE, modifiers))
	return state
