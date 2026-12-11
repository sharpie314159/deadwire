class_name AttachmentData
extends Resource
## One Gunsmith part or caliber. Every stat part has a downside (design doc 17).

@export var id: StringName
@export var display_name: String
## optic, muzzle, barrel, underbarrel, magazine, stock or caliber.
@export var slot: StringName
@export var cost: int = 1
## Weapon level that unlocks it.
@export var unlock_level: int = 1
@export var modifiers: Array[StatModifier] = []
## Shotguns only, or never on shotguns. Applies to calibers and shell types.
@export var for_shotguns: bool = false
@export var not_for_shotguns: bool = false
@export_group("Presentation")
@export var model: PackedScene
## Optics: height of the sight line above the socket.
@export var aim_height: float = 0.0
@export var scoped: bool = false
## Quieter shots.
@export var suppresses: bool = false
