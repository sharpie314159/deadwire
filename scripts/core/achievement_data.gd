class_name AchievementData
extends Resource
## One achievement: a named stat reaching a goal. Rewards are cosmetic only.

enum Tier { BRONZE, SILVER, GOLD, SECRET }

@export var id: StringName
@export var title: String
@export var description: String
@export var tier: Tier = Tier.BRONZE
## Which counter it watches; see AchievementTracker.
@export var stat: StringName
@export var goal: int = 1
## Cosmetic id handed out with it, or empty.
@export var reward: StringName
@export var order: int = 0


## Secrets stay unnamed until they are earned.
func is_hidden() -> bool:
	return tier == Tier.SECRET
