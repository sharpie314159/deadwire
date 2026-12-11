class_name SpawnPoint
extends Marker3D
## Where enemies appear.

## The window to enter by. Empty means they can walk straight to players.
@export var barricade: Barricade
## Empty for the starting area; otherwise it waits for a door to open this zone.
@export var zone: StringName
