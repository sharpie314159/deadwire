class_name MatchConfig
extends RefCounted
## What a match is. In co-op the host builds it and sends it to clients.

var mode_id: StringName = &"survival"
var map_id: StringName = &"test_map"
var seed_value: int = 0
var difficulty: int = 0
var heat: int = 0
var pure_ruleset: bool = false
## Copied from the profile when the match is set up; the profile is not read after that.
var builds: Dictionary = {}
var saved_builds: Dictionary = {}
var weapon_levels: Dictionary = {}
## Equipped skill node ids, and implant id to tier.
var skills: Array = []
var implants: Dictionary = {}
var meal: String = ""
## Implants owned, which a Static Run may hand out.
var unlocked_implants: PackedStringArray = []
## Weapon ids chosen on the mission console.
var weapons: PackedStringArray = []
## Peers taking part. Single-player is just peer 1.
var peer_ids: PackedInt32Array = [1]
## In co-op, peer id to that player's own cleaned loadout. Empty in single-player.
var loadouts: Dictionary = {}


## What the host sends so every peer builds the same match.
func to_setup() -> Dictionary:
	return {"mode": String(mode_id), "map": String(map_id), "seed": seed_value,
			"difficulty": difficulty, "heat": heat, "pure": pure_ruleset,
			"peers": peer_ids, "loadouts": loadouts}


static func from_setup(setup: Dictionary) -> MatchConfig:
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = StringName(str(setup.get("mode", "survival")))
	config.map_id = StringName(str(setup.get("map", "lantern_row")))
	config.seed_value = setup.get("seed", 0)
	config.difficulty = setup.get("difficulty", 0)
	config.heat = setup.get("heat", 0)
	config.pure_ruleset = setup.get("pure", false)
	config.peer_ids = setup.get("peers", PackedInt32Array([1]))
	config.loadouts = setup.get("loadouts", {})
	return config
