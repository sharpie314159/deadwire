class_name CyberwareData
extends Resource
## One implant or hack program. Higher tiers raise its effect and its Load.

const MAX_TIER: int = 3

@export var id: StringName
@export var display_name: String
## optics, neural, hands, arms, legs, frame, skin, core or cortex.
@export var slot: StringName
@export var description: String
## Price of a clinic install, in match points.
@export var install_cost: int = 2000
## Load and Static at Mk I.
@export var load_cost: int = 3
@export var static_load: int = 1
## Cipher Chips to unlock in the Aerie. Zero starts unlocked.
@export var unlock_chips: int = 0
@export var modifiers: Array[StatModifier] = []
## Self-revives granted.
@export var revives: int = 0
@export var perk: StringName

@export_group("Active")
## Empty for passive implants.
@export var ability: StringName
@export var charge_cost: float = 0.0
@export var cooldown: float = 1.0
## Seconds the effect lasts, where it lasts at all.
@export var duration: float = 0.0
@export_group("")


func load_at(tier: int) -> int:
	return load_cost + clampi(tier, 1, MAX_TIER) - 1


## Mk II is half as strong again and Mk III twice.
static func strength(tier: int) -> float:
	return 1.0 + 0.5 * (clampi(tier, 1, MAX_TIER) - 1)


func clinic_price(tier: int) -> int:
	return roundi(install_cost * strength(tier))
