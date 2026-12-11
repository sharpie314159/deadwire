class_name EconomyConfig
extends Resource
## Point values (design doc section 5).

@export var start_points: int = 500
@export var hit_points: int = 10
@export var body_kill_points: int = 60
@export var head_kill_points: int = 100
@export var melee_kill_points: int = 130
@export var repair_points: int = 10
@export_group("Movement kills")
@export var slide_kill_bonus: int = 20
@export var air_kill_bonus: int = 20
@export var mantle_kill_bonus: int = 30
@export_group("")
@export var repair_cap_per_round: int = 50
