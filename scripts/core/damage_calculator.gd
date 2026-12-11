class_name DamageCalculator
extends RefCounted
## Physical damage = base x zone multiplier x distance falloff.


static func zone_multiplier(weapon: ResolvedWeapon, part: StringName,
		modifiers: ModifierStack = null) -> float:
	match part:
		HitboxComponent.HEAD:
			return weapon.stat(StatIds.WEAPON_HEAD_MULTIPLIER, modifiers)
		HitboxComponent.ARM, HitboxComponent.LEG:
			return weapon.stat(StatIds.WEAPON_LIMB_MULTIPLIER, modifiers)
	return 1.0


static func falloff(weapon: ResolvedWeapon, distance: float,
		modifiers: ModifierStack = null) -> float:
	var start: float = weapon.stat(StatIds.WEAPON_FALLOFF_START, modifiers)
	var end: float = weapon.stat(StatIds.WEAPON_FALLOFF_END, modifiers)
	var minimum: float = weapon.stat(StatIds.WEAPON_FALLOFF_MINIMUM, modifiers)
	if end <= start:
		return 1.0
	return lerpf(1.0, minimum, clampf((distance - start) / (end - start), 0.0, 1.0))


static func compute(weapon: ResolvedWeapon, part: StringName, distance: float,
		modifiers: ModifierStack = null) -> float:
	return weapon.stat(StatIds.WEAPON_DAMAGE, modifiers) \
			* zone_multiplier(weapon, part, modifiers) * falloff(weapon, distance, modifiers)
