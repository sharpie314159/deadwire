class_name MapData
extends Resource
## One mission map. The console builds its list from `data/maps/`, so adding a map needs
## no code changes.

@export var id: StringName
@export var display_name: String
@export_multiline var description: String
@export var modes: Array[StringName] = [&"survival"]
## Best round on this map needed to unlock `unlock_after`; zero is always open.
@export var unlock_round: int = 0
@export var unlock_after: StringName
@export var unlock_hint: String
## Listing order.
@export var order: int = 0
## The rooms from above, for the hub's miniature. Empty shows none.
@export var footprint: Array[Rect2] = []
