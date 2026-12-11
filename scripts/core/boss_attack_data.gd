class_name BossAttackData
extends Resource
## One boss attack. Every attack is telegraphed before it lands.

enum Kind {
	SHOCKWAVE, ## A ring around the boss; jump or slide under it.
	SLAM, ## A marked spot under the target.
	CHARGE, ## A rush to where the target stood.
	SUMMON, ## Calls help.
	TRAIL, ## Leaves live floor behind it for a while.
	VOLLEY, ## Several marked spots around the target.
	BEAT, ## Pulses on a rhythm; a well-timed dodge pays off.
	PULL, ## Drags everyone in range towards the boss.
}

@export var kind: Kind
@export var title: String
@export var telegraph: float = 1.0
@export var cooldown: float = 8.0
@export var radius: float = 3.0
@export var damage: float = 40.0
## Summons, volley spots or beats.
@export var count: int = 1
## Distance to the target at which it may be chosen.
@export var reach_min: float = 0.0
@export var reach_max: float = 30.0
@export var min_phase: int = 0
@export var min_difficulty: int = 0
@export var summon: EnemyData
## TRAIL: seconds of laying and seconds each patch lasts.
@export var seconds: float = 4.0
