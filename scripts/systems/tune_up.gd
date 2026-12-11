class_name TuneUp
extends Interactable
## A clinic chair that quiets the Static.

@export var cost: int = 1000


func get_prompt(player: PlayerSim) -> String:
	if economy == null or player.cyberware.static_level < 20.0:
		return ""
	return "Hold {interact} for a Tune-up — %d" % cost


func can_interact(player: PlayerSim) -> bool:
	return economy != null and player.cyberware.static_level >= 20.0 \
			and (world == null or world.powered) and economy.get_points(player.net_id) >= cost


func interact(player: PlayerSim) -> void:
	if NetSession.is_authority() and can_interact(player) \
			and economy.try_purchase(player.net_id, cost):
		player.cyberware.tune_up()
