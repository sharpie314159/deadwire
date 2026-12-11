extends Node
## Global bus for cross-system notifications. Holds no state.

@warning_ignore_start("unused_signal")
signal round_started(round_number: int)
signal round_cleared(round_number: int)
signal enemy_died(data: EnemyData, at: Vector3, killer_id: int)
## The elemental share of a hit on an enemy, before affinity.
signal element_hit(victim_id: int, subtype: ElementSubtypeData, raw: float, source_id: int)
## Short centre-screen announcement.
signal announced(text: String)
signal enemy_killed(enemy_id: int, killer_id: int, hit_zone: StringName)
## `normal` is zero when the shot hit nothing.
signal weapon_fired(player_id: int, weapon_id: StringName, end: Vector3, normal: Vector3,
		on_flesh: bool)
signal melee_swung(player_id: int)
## `floor_height` is where debris comes to rest.
signal part_severed(enemy_id: int, part: StringName, hit_position: Vector3, direction: Vector3,
		floor_height: float)
signal damage_dealt(attacker_id: int, victim_id: int, hit_zone: StringName, killed: bool)
signal player_died(player_id: int)
signal mission_select_requested(player_id: int)
signal service_requested(player_id: int, service: StringName)
## A sound worth knowing about, and where it came from.
signal sounded(text: String, at: Vector3)
signal course_timed(seconds: float, best: float)
@warning_ignore_restore("unused_signal")
