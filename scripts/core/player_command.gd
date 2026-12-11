class_name PlayerCommand
extends RefCounted
## Everything a player asks for in one physics tick. The only thing the simulation reads.

enum Flag {
	FIRE = 1 << 0, AIM = 1 << 1, RELOAD = 1 << 2, INTERACT = 1 << 3, SPRINT = 1 << 4,
	CROUCH = 1 << 5, JUMP = 1 << 6, MELEE = 1 << 7, GRENADE = 1 << 8, SWAP = 1 << 9,
	ABILITY_1 = 1 << 10, ABILITY_2 = 1 << 11, ABILITY_3 = 1 << 12,
}

var tick: int = 0
## x: right, y: back (so forward is negative). Length at most 1.
var move: Vector2 = Vector2.ZERO
## Radians to add this tick. x: yaw (positive turns left), y: pitch (positive looks up).
var look_delta: Vector2 = Vector2.ZERO
var buttons: int = 0


func is_pressed(flag: Flag) -> bool:
	return buttons & flag != 0
