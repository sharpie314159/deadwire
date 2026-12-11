class_name MapChecker
extends RefCounted
## What a finished map must have, and that all of it can be walked to.

## How far a station may sit from walkable floor.
const REACH: float = 1.6
const MINIMUM_BUYS: int = 5


static func check(tree: SceneTree, id: String) -> PackedStringArray:
	var problems: PackedStringArray = []
	var packed: PackedScene = load("res://scenes/maps/%s/%s.tscn" % [id, id]) as PackedScene
	if packed == null:
		return ["no scene"]
	var map: GameMap = packed.instantiate() as GameMap
	# A world of its own, so nothing else's floor gets into the answers.
	var room: SubViewport = SubViewport.new()
	room.own_world_3d = true
	room.render_target_update_mode = SubViewport.UPDATE_DISABLED
	tree.root.add_child(room)
	room.add_child(map)
	var world: RID = map.get_world_3d().navigation_map
	# Sync on the main thread, so the answers are about this map and no other.
	NavigationServer3D.map_set_use_async_iterations(world, false)
	for i: int in 5:
		await tree.physics_frame
	var start: Vector3 = map.player_spawn.global_position

	var buys: int = 0
	var clinics: int = 0
	var benches: int = 0
	var switches: int = 0
	var zones: Dictionary[StringName, bool] = {&"": true}
	var known: Dictionary[StringName, bool] = {}
	for node: Node in map.find_children("*", "Node3D", true, false):
		if node is WallBuy:
			buys += 1
		elif node is Clinic:
			clinics += 1
		elif node is Workbench:
			benches += 1
		elif node is PowerSwitch:
			switches += 1
		elif node is Door:
			zones[(node as Door).zone] = true
		if node is QuestTrigger:
			known[(node as QuestTrigger).trigger_id] = true
		elif node is ShootTarget:
			known[(node as ShootTarget).trigger_id] = true
		if node is Interactable and not node is Barricade:
			var at: Vector3 = (node as Node3D).global_position
			if not _walkable(world, start, at):
				problems.append("%s cannot be reached" % node.name)

	if buys < MINIMUM_BUYS:
		problems.append("only %d wall-buys" % buys)
	if clinics == 0:
		problems.append("no clinic")
	if benches == 0:
		problems.append("no Workbench")
	if switches == 0:
		problems.append("no power switch")
	var seen: Dictionary[StringName, bool] = {}
	for point: SpawnPoint in map.spawn_points():
		seen[point.zone] = true
		if not zones.has(point.zone):
			problems.append("%s is in a zone no door opens" % point.name)
		if point.barricade != null \
				and not _walkable(world, start, point.barricade.inside_point.global_position):
			problems.append("no way in from %s" % point.barricade.name)
	for zone: StringName in zones:
		if not seen.has(zone):
			problems.append("zone '%s' has no spawn points" % zone)
	for quest: QuestData in map.quests:
		for step: QuestStepData in quest.steps:
			for trigger: StringName in step.triggers:
				if not known.has(trigger):
					problems.append("%s wants '%s', which is not on the map" % [quest.id, trigger])
	room.free()
	return problems


## Whether a path from `start` ends close enough to `target` along the floor.
static func _walkable(world: RID, start: Vector3, target: Vector3) -> bool:
	var floor_target: Vector3 = Vector3(target.x, 0.0, target.z)
	var path: PackedVector3Array = NavigationServer3D.map_get_path(world, start, floor_target, true)
	if path.is_empty():
		return false
	var end: Vector3 = path[path.size() - 1]
	return Vector2(end.x - target.x, end.z - target.z).length() <= REACH
