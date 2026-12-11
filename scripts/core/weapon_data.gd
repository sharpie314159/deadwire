class_name WeaponData
extends Resource
## A base weapon. Attachments and calibers join this in milestone 5.

enum FireMode { SEMI, AUTO, BURST }

@export var id: StringName
@export var display_name: String
## Name once overclocked.
@export var overclock_name: String
@export var fire_mode: FireMode = FireMode.SEMI
@export var stats: StatBlock
@export var burst_count: int = 3
## Pause after a burst, in seconds.
@export var burst_delay: float = 0.18
## Fires an exploding projectile instead of a bullet.
@export var projectile: bool = false
## Aiming looks through a scope, so the model gets out of the way.
@export var scoped: bool = false
## Reload time is then per round, and firing interrupts.
@export var reload_one_at_a_time: bool = false
## Gunsmith slots this weapon accepts.
@export var slots: PackedStringArray = [
	"optic", "muzzle", "barrel", "underbarrel", "magazine", "stock", "caliber", "element"]
## Natively elemental, like the Static Lance.
@export var element: ElementSubtypeData
## Presentation only.
@export var view_model: PackedScene
## Height of the sight line above the model's origin, for aiming down it.
@export var sight_height: float = 0.1
## How far the model's origin is from the eye when aiming.
@export var aim_distance: float = 0.45
## Barrel tip, in the model's space.
@export var muzzle_offset: Vector3 = Vector3(0.0, 0.06, -0.2)
@export var fire_sound: AudioStream
## Where the first-person hands hold the weapon, in the model's space.
@export var right_hand: Vector3 = Vector3(0.0, -0.035, 0.025)
@export var left_hand: Vector3 = Vector3(0.0, -0.07, 0.035)
## Parts the hands ride on, so they follow the animations. Empty keeps them still.
@export var right_hand_part: StringName
@export var left_hand_part: StringName
