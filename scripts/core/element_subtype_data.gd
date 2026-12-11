class_name ElementSubtypeData
extends Resource
## An ammunition element: which element, how much of the hit it is and what it causes.

@export var id: StringName
@export var display_name: String
@export var element: ElementData
@export var status: StatusEffectData
## Share of the weapon's damage delivered as the element.
@export var share: float = 0.2
## Buildup a body hit adds. The status triggers at 100.
@export var buildup: float = 20.0
## Plasma: a resistance does not reduce it.
@export var ignores_resistance: bool = false
## Gunsmith budget cost.
@export var cost: int = 2
## Weapon level that unlocks it.
@export var unlock_level: int = 3
