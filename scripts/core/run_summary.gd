class_name RunSummary
extends RefCounted
## What a finished match hands to meta-progression.

var mode_id: StringName
var map_id: StringName
var round_reached: int = 0
## Weapon id to the counters earned with it: kills, headshots, slide_kills, overclocked_kills.
var weapons: Dictionary = {}
## Cosmetic ids earned from quests and secrets.
var cosmetics: Array[StringName] = []
var melee_kills: int = 0
var quests: int = 0
var bosses: int = 0
var heat: int = 0
var cleared: bool = false
var quest_ids: Array[StringName] = []
var seconds: float = 0.0
var hits_taken: int = 0
var difficulty: int = 0
var pure: bool = false
var seed_value: int = 0
## For ranked runs: the recording, its length and what was carried.
var replay: String = ""
var ticks: int = 0
var loadout: PackedStringArray = []
