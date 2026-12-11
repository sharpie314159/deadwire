class_name MovementConfig
extends Resource
## Movement tuning. Modifiers change the results; nothing edits these values at runtime.

@export var walk_speed: float = 5.0
@export var sprint_speed: float = 7.5
@export var crouch_speed: float = 2.5
@export var sprint_stamina_seconds: float = 4.0
@export var stamina_regen_delay_seconds: float = 1.0
@export var stamina_regen_per_second: float = 1.0
@export var ground_acceleration: float = 60.0
@export var air_acceleration: float = 8.0
@export var jump_height: float = 1.0
@export var gravity: float = 20.0
@export var max_pitch_degrees: float = 89.0
@export var radius: float = 0.35
@export var stand_height: float = 1.8
@export var crouch_height: float = 1.2
@export var stand_eye_height: float = 1.65
@export var crouch_eye_height: float = 1.05

@export_group("Slide")
@export var slide_speed: float = 10.0
## Speed a flat slide has fallen to when it ends.
@export var slide_end_speed: float = 5.0
@export var slide_seconds: float = 0.8
@export var slide_cooldown_seconds: float = 0.6
## How late after sprinting, or early before landing, a crouch press still slides.
@export var slide_buffer_seconds: float = 0.1

@export_group("Momentum")
## How fast speed above a sprint wears off on the ground.
@export var momentum_decay: float = 4.0
@export var speed_cap: float = 13.0
@export var coyote_seconds: float = 0.12
@export var jump_buffer_seconds: float = 0.15

@export_group("Traversal")
## Ledge heights are measured from the last ground stood on.
@export var mantle_min_height: float = 0.45
@export var mantle_max_height: float = 2.0
@export var mantle_seconds: float = 0.35
## Holding forward against a ledge this long climbs it without jumping.
@export var mantle_hold_seconds: float = 0.2
@export var vault_max_height: float = 1.05
@export var vault_seconds: float = 0.25
