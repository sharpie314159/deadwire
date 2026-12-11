class_name SkillNodeData
extends Resource
## One node of the skill tree: a small boost, a new option, a choice or a capstone.

@export var id: StringName
@export var display_name: String
@export var description: String
@export var branch: StringName
## Position in the branch, for listing.
@export var order: int = 0
## Skill points to unlock and to equip.
@export var cost: int = 1
## Cipher Chips on top, for capstones.
@export var chips: int = 0
## Node that must be unlocked first.
@export var requires: StringName
## Nodes sharing a group exclude each other.
@export var choice_group: StringName
@export var modifiers: Array[StatModifier] = []
## Rules the game checks by name.
@export var perk: StringName
