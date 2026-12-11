class_name QuestData
extends Resource
## An ordered list of steps and what finishing them gives (design doc 18).

@export var id: StringName
@export var title: String
## Secrets and side quests stay silent until first touched.
@export var is_main: bool = false
@export var steps: Array[QuestStepData] = []

@export_group("Reward")
@export var reward_points: int = 0
@export var reward_weapon: WeaponData
@export var reward_ammo: bool = false
## A cosmetic id recorded for the profile.
@export var reward_cosmetic: StringName
