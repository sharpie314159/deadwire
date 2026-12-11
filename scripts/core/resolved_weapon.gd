class_name ResolvedWeapon
extends RefCounted
## The final stats the game fires with. It never looks at how they were built.

var id: StringName
var display_name: String
var fire_mode: WeaponData.FireMode
var stats: StatBlock
var view_model: PackedScene
var sight_height: float = 0.1
var muzzle_offset: Vector3
var aim_distance: float = 0.45
var fire_sound: AudioStream
var reload_one_at_a_time: bool = false
var right_hand: Vector3
var left_hand: Vector3
var right_hand_part: StringName
var left_hand_part: StringName
var burst_count: int = 3
var burst_delay: float = 0.18
var projectile: bool = false
var scoped: bool = false
var overclock_name: String
var overclocked: bool = false
## Elemental ammunition, or null for plain rounds.
var element: ElementSubtypeData
var attachments: Array[AttachmentData] = []
var camo: CamoData
var skin: StringName
var reticle: int = 0
var suppressed: bool = false


static func from_data(data: WeaponData) -> ResolvedWeapon:
	var weapon: ResolvedWeapon = ResolvedWeapon.new()
	weapon.id = data.id
	weapon.display_name = data.display_name
	weapon.fire_mode = data.fire_mode
	weapon.stats = StatBlock.new()
	weapon.stats.values = data.stats.values.duplicate()
	weapon.view_model = data.view_model
	weapon.right_hand = data.right_hand
	weapon.left_hand = data.left_hand
	weapon.right_hand_part = data.right_hand_part
	weapon.left_hand_part = data.left_hand_part
	weapon.burst_count = data.burst_count
	weapon.burst_delay = data.burst_delay
	weapon.projectile = data.projectile
	weapon.scoped = data.scoped
	weapon.element = data.element
	weapon.overclock_name = data.overclock_name
	weapon.sight_height = data.sight_height
	weapon.muzzle_offset = data.muzzle_offset
	weapon.fire_sound = data.fire_sound
	weapon.aim_distance = data.aim_distance
	weapon.reload_one_at_a_time = data.reload_one_at_a_time
	return weapon


func stat(stat_id: StringName, modifiers: ModifierStack = null) -> float:
	var base: float = stats.get_value(stat_id)
	return modifiers.get_stat(stat_id, base) if modifiers != null else base


## A copy with double damage and half again as much ammunition (design doc 8).
func overclock() -> ResolvedWeapon:
	var better: ResolvedWeapon = ResolvedWeapon.new()
	for property: Dictionary in get_property_list():
		if property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE:
			var field: StringName = property["name"]
			better.set(field, get(field))
	better.stats = StatBlock.new()
	better.stats.values = stats.values.duplicate()
	better.stats.values[StatIds.WEAPON_DAMAGE] *= 2.0
	for stat_id: StringName in [StatIds.WEAPON_MAG_SIZE, StatIds.WEAPON_RESERVE]:
		better.stats.values[stat_id] = roundf(better.stats.values[stat_id] * 1.5)
	better.display_name = overclock_name if not overclock_name.is_empty() else display_name + " Mk II"
	better.overclocked = true
	return better
