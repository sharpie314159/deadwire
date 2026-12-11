class_name Clinic
extends Interactable
## A back-alley clinic booth that installs one kind of implant for points.

@export var implant: CyberwareData


func get_prompt(player: PlayerSim) -> String:
	if economy == null or player.cyberware.tier_of(implant.id) >= CyberwareData.MAX_TIER:
		return ""
	if world != null and not world.powered:
		return "Clinic offline — restore power"
	if not player.cyberware.can_install(implant):
		return "No room for more implants"
	var verb: String = "upgrade" if player.cyberware.has(implant.id) else "install"
	return "Hold {interact} to %s %s — %d" % [
			verb, implant.display_name, player.cyberware.price_of(implant)]


func can_interact(player: PlayerSim) -> bool:
	return economy != null and (world == null or world.powered) \
			and player.cyberware.can_install(implant) \
			and economy.get_points(player.net_id) >= player.cyberware.price_of(implant)


func interact(player: PlayerSim) -> void:
	if NetSession.is_authority() and can_interact(player) \
			and economy.try_purchase(player.net_id, player.cyberware.price_of(implant)):
		player.cyberware.install(implant)
