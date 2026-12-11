class_name EnemyData
extends Resource
## One enemy type.

enum Tier { WALK, JOG, RUN, SPRINT }

@export var id: StringName
@export var scene: PackedScene
## Zero uses the round curve's health.
@export var health: float = 0.0
## Standing height of the body.
@export var height: float = 1.8
## Scales the model and hit boxes.
@export var body_scale: float = 1.0
## Multiplies the round curve's health when `health` is zero.
@export var health_multiplier: float = 1.0
## Multiplies the tier speed.
@export var speed_multiplier: float = 1.0

@export_group("Spawning")
@export var min_round: int = 1
## Chance weight against the basic enemy's 1.
@export var spawn_weight: float = 0.0
## Most of this type alive at once, and how many are built.
@export var max_alive: int = 24

@export_group("Special")
## Extra points for the kill.
@export var bonus_points: int = 0
## On death, leaves an arc cloud of this radius.
@export var burst_radius: float = 0.0
@export var burst_seconds: float = 4.0
@export var burst_damage_per_second: float = 18.0
## The behaviour module that adds to the plain chase: lobber, leaper, screamer, shield or
## frostbound. Empty for none.
@export var behaviour: StringName
## Seconds between uses of the behaviour's special move.
@export var special_cooldown: float = 4.0
@export var special_range: float = 12.0
@export var special_damage: float = 20.0
## Seconds between short teleports along its path. Zero never blinks.
@export var blink_interval: float = 0.0
@export var blink_distance: float = 3.5
@export_group("Hatching")
## Egg sacs: what climbs out, how many and when.
@export var hatch_into: EnemyData
@export var hatch_count: int = 0
@export var hatch_seconds: float = 8.0
@export_group("")
@export var dismember: DismemberData
@export var attack_damage: float = 35.0
@export var attack_range: float = 1.5
## Seconds from starting a swing to it landing.
@export var attack_windup: float = 0.5
@export var attack_cooldown: float = 0.8
@export var tear_interval: float = 1.5
@export var climb_seconds: float = 1.2
## Enemies haul themselves up ledges far slower than a player.
@export var mantle_seconds: float = 1.6
@export var tier_speeds: PackedFloat32Array = [1.4, 2.8, 4.4, 6.0]
