class_name GameMap
extends Node3D
## The root of every playable map.

signal power_restored
signal zone_opened(zone: StringName)

## Players appear here, facing the marker's -Z.
@export var player_spawn: Marker3D
## Baked from the map's static colliders when it loads.
@export var navigation: NavigationRegion3D
## Overrides the first round (stress map).
@export var start_round: int = 1
## Kinds of Wired this map adds to its mode's.
@export var extra_enemies: Array[EnemyData] = []
## Drops in on this map and ends its Static Run.
@export var boss: BossData
## False where a switch has to be thrown first.
@export var powered: bool = true
## Easter eggs and quests that can be done here.
@export var quests: Array[QuestData] = []

var _open_zones: Dictionary[StringName, bool] = {}


func turn_on_power() -> void:
	if not powered:
		powered = true
		power_restored.emit()


## Spawn points with no zone are always open.
func is_open(zone: StringName) -> bool:
	return zone.is_empty() or _open_zones.has(zone)


func open_zone(zone: StringName) -> void:
	_open_zones[zone] = true
	zone_opened.emit(zone)


func _ready() -> void:
	if navigation != null:
		navigation.bake_navigation_mesh(false)


func spawn_points() -> Array[SpawnPoint]:
	var found: Array[SpawnPoint] = []
	for node: Node in find_children("*", "Marker3D", true, false):
		if node is SpawnPoint:
			found.append(node)
	return found


func interactables() -> Array[Interactable]:
	var found: Array[Interactable] = []
	for node: Node in find_children("*", "Node3D", true, false):
		if node is Interactable:
			found.append(node)
	return found
