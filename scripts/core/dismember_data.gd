class_name DismemberData
extends Resource
## An enemy type's parts and what losing them does.

@export var parts: Array[PartData] = []
## Hit location to the parts it damages, where that is more than the part of the same name.
@export var also_damages: Dictionary[StringName, PackedStringArray] = {}
## Hit location to the armour plate covering it.
@export var armour: Dictionary[StringName, StringName] = {}
## Share of the damage that gets through a plate to the body.
@export var armour_share: float = 0.35

@export_group("Arms")
@export var one_arm_damage: float = 0.75
@export var one_arm_tear_time: float = 1.5
@export var no_arm_reach: float = 0.75
## An enemy with no arms cannot tear planks, so it bleeds out at the window.
@export var no_arm_bleed_seconds: float = 6.0

@export_group("Legs")
@export var limp_speed: float = 0.6
@export var crawl_speed: float = 0.35
