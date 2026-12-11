class_name ArmouryPanel
extends ProgressPanel
## Between Gauntlet fights: health and ammunition are restored, pick one buff and make one
## swap.

## id: title, stat, fraction.
const BUFFS: Dictionary = {
	"hollow_points": ["+20% damage", &"weapon.damage", 0.2],
	"quick_hands": ["20% faster reload", &"weapon.reload_time", -0.2],
	"reinforced": ["+30% health", &"player.max_health", 0.3],
	"light_feet": ["+10% movement", &"move.speed", 0.1],
	"deep_mags": ["+30% magazine", &"weapon.mag_size", 0.3],
	"steady": ["30% less recoil", &"weapon.recoil", -0.3],
}

signal chosen(kind: StringName, value: String)

var player: PlayerSim
var next_title: String

var _offer: PackedStringArray = []
var _buffed: bool = false
var _swapped: bool = false
var _taken: int = 0


## Refills the player and rolls a new pair of buffs.
func offer(who: PlayerSim, coming: String, rng: RandomNumberGenerator) -> void:
	player = who
	next_title = coming
	_buffed = false
	_swapped = false
	player.health.reset()
	for state: WeaponState in player.inventory.weapons:
		var fresh: WeaponState = WeaponState.create(state.weapon, player.modifiers)
		player.weapons.refill(state, fresh.ammo, fresh.reserve)
	player.inventory.set_grenades(InventoryComponent.MAX_GRENADES)
	var ids: Array = BUFFS.keys()
	_offer = PackedStringArray()
	while _offer.size() < 2:
		var id: String = ids[rng.randi_range(0, ids.size() - 1)]
		if not _offer.has(id):
			_offer.append(id)
	refresh()


func refresh() -> void:
	if player == null:
		return
	header.text = "ARMOURY BREAK"
	set_stats([["Next", next_title]])
	clear(list)
	for id: String in _offer:
		var entry: Array = BUFFS[id]
		button(list, "Buff: %s" % entry[0], _take_buff.bind(id)).disabled = _buffed
	for implant: CyberwareData in _spare_implants() if NetSession.is_authority() else []:
		button(list, "Swap in implant: %s" % implant.display_name,
				_swap.bind(implant)).disabled = _swapped
	detail.text = "Health and ammunition restored. Back to start the fight."


func _take_buff(id: String) -> void:
	if NetSession.is_authority():
		apply_buff(player, id, _taken)
	else:
		NetSession.send_choice(&"armoury_buff", id)
	chosen.emit(&"armoury_buff", id)
	_taken += 1
	_buffed = true
	redraw()


static func apply_buff(who: PlayerSim, id: String, serial: int) -> void:
	var entry: Array = BUFFS[id]
	var stat: StringName = entry[1]
	var value: float = entry[2]
	who.modifiers.add(StatModifier.create(stat, StatModifier.Op.MULTIPLY, value,
			StringName("armoury_%s_%d" % [id, serial]),
			StatModifier.Source.OTHER))
	if stat == &"player.max_health":
		who.health.reset()


## One implant for the Gauntlet's sake: it replaces whatever sat in that slot.
func _swap(implant: CyberwareData) -> void:
	chosen.emit(&"armoury_swap", String(implant.id))
	player.cyberware.install(implant)
	if not implant.perk.is_empty():
		player.perks[implant.perk] = true
	_swapped = true
	redraw()


func _spare_implants() -> Array[CyberwareData]:
	var found: Array[CyberwareData] = []
	if player.modifiers.pure_ruleset:
		return found
	for implant: CyberwareData in Armoury.implants():
		if MetaProgress.tier(ProgressionService.profile, implant.id) > 0 \
				and not player.cyberware.installed.has(implant) \
				and player.cyberware.can_install(implant):
			found.append(implant)
	return found.slice(0, 6)
