class_name SalvageCardData
extends Resource
## One run-only upgrade.

enum Rarity { COMMON, RARE, EPIC }

@export var id: StringName
@export var title: String
@export var description: String
@export var rarity: Rarity = Rarity.COMMON
@export var tags: PackedStringArray = []
## Power with a drawback.
@export var curse: bool = false
@export var max_stacks: int = 3
@export var modifiers: Array[StatModifier] = []
## Behaviour handled by the salvage system. Empty for plain stat cards.
@export var effect: StringName
@export var amount: float = 0.0
