class_name GameModeData
extends Resource
## Rules of one mode. `controller` is a GameModeController subclass.

@export var id: StringName
@export var display_name: String
@export var controller: GDScript
@export var map_ids: Array[StringName] = []
## Offered only once this map is unlocked.
@export var needs_map: StringName
@export var starting_weapons: Array[WeaponData] = []
@export var economy_enabled: bool = true
@export var wall_buys_enabled: bool = true
@export var cache_enabled: bool = true
@export var regen_enabled: bool = true
@export var pure_ruleset_allowed: bool = true
## Off in the hub: weapons stay holstered.
@export var combat_enabled: bool = true
@export var round_curve: RoundCurve
@export var enemy: EnemyData
## Rarer types that join normal rounds later on.
@export var extra_enemies: Array[EnemyData] = []
## The swarm-round enemy. Empty means no swarm rounds.
@export var swarm_enemy: EnemyData
@export var economy: EconomyConfig
## Gauntlet order, the hidden last one, and who may drop in on a survival round.
@export var bosses: Array[BossData] = []
@export var secret_boss: BossData
@export var event_bosses: Array[BossData] = []
## Salvage, layout shuffling, a random start and anomalies.
@export var salvage_run: bool = false
@export var quests_enabled: bool = true
## The player chooses what to carry on the mission console.
@export var pick_weapons: bool = false
