class_name PowerSwitch
extends Interactable
## Restores power to the map. Clinics and later the Overclock Bench need it.


func get_prompt(_player: PlayerSim) -> String:
	return "" if world == null or world.powered else "Hold {interact} to restore power"


func can_interact(_player: PlayerSim) -> bool:
	return world != null and not world.powered


func interact(player: PlayerSim) -> void:
	if NetSession.is_authority() and can_interact(player):
		world.turn_on_power()


func net_state() -> int:
	return int(world != null and world.powered)


func apply_net_state(value: int) -> void:
	if value == 1 and world != null and not world.powered:
		world.turn_on_power()
