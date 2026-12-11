class_name ReplayRecorder
extends RefCounted
## The setup of a match, every command given in it and the menu picks. Feeding them to the
## same build again plays the same match.

const BYTES_PER_TICK: int = 20
## Two hours of ticks.
const MAX_TICKS: int = 432000
const MAX_RAW: int = MAX_TICKS * BYTES_PER_TICK + 65536

var setup: Dictionary = {}
var choices: Array = []

var _frames: StreamPeerBuffer = StreamPeerBuffer.new()
var _count: int = 0


func record(command: PlayerCommand) -> void:
	if _count >= MAX_TICKS:
		return
	_count += 1
	_frames.put_float(command.move.x)
	_frames.put_float(command.move.y)
	_frames.put_float(command.look_delta.x)
	_frames.put_float(command.look_delta.y)
	_frames.put_u32(command.buttons)


func choose(tick: int, kind: StringName, value: String) -> void:
	choices.append([tick, String(kind), value])


## Text, to travel inside a score card.
func pack() -> String:
	var packed: PackedByteArray = NetCodec.pack(
			{"setup": setup, "frames": _frames.data_array, "choices": choices}, MAX_RAW)
	return Marshalls.raw_to_base64(packed)


## Empty for anything that is not a replay.
static func unpack(text: String) -> Dictionary:
	var data: Dictionary = NetCodec.unpack(Marshalls.base64_to_raw(text), MAX_RAW)
	if not (data.get("setup") is Dictionary and data.get("frames") is PackedByteArray
			and data.get("choices") is Array):
		return {}
	return data


static func command_at(frames: PackedByteArray, index: int) -> PlayerCommand:
	var at: int = index * BYTES_PER_TICK
	var command: PlayerCommand = PlayerCommand.new()
	command.tick = index
	command.move = Vector2(frames.decode_float(at), frames.decode_float(at + 4))
	command.look_delta = Vector2(frames.decode_float(at + 8), frames.decode_float(at + 12))
	command.buttons = frames.decode_u32(at + 16)
	return command


## Everything in a config that changes how a match plays.
static func setup_of(config: MatchConfig, start_round: int) -> Dictionary:
	return {"mode": String(config.mode_id), "map": String(config.map_id),
			"seed": config.seed_value, "difficulty": config.difficulty, "heat": config.heat,
			"pure": config.pure_ruleset, "builds": config.builds, "levels": config.weapon_levels,
			"skills": config.skills, "implants": config.implants, "meal": config.meal,
			"weapons": config.weapons, "unlocked": config.unlocked_implants,
			"start_round": start_round}


## Null if the setup does not hold up. Gear is cut to the rules, as in co-op.
static func config_of(setup_data: Dictionary) -> MatchConfig:
	var mode: String = str(setup_data.get("mode", ""))
	var map: String = str(setup_data.get("map", ""))
	if not LeaderboardStore.RANKED.has(StringName(mode)) or not map.is_valid_ascii_identifier():
		return null
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = StringName(mode)
	config.map_id = StringName(map)
	config.seed_value = _int(setup_data, "seed")
	config.difficulty = clampi(_int(setup_data, "difficulty"), 0, 2)
	config.heat = clampi(_int(setup_data, "heat"), 0, 5)
	config.pure_ruleset = setup_data.get("pure") == true
	var clean: Dictionary = NetCodec.clean_loadout({"skills": setup_data.get("skills"),
			"implants": setup_data.get("implants"), "builds": setup_data.get("builds"),
			"weapon_levels": setup_data.get("levels"), "meal": setup_data.get("meal")})
	config.skills = clean["skills"]
	config.implants = clean["implants"]
	config.builds = clean["builds"]
	config.weapon_levels = clean["weapon_levels"]
	config.meal = clean["meal"]
	for key: String in ["weapons", "unlocked"]:
		var given: Variant = setup_data.get(key)
		if given is PackedStringArray:
			var names: PackedStringArray = given
			if key == "weapons":
				config.weapons = names
			else:
				config.unlocked_implants = names
	return config


static func _int(from: Dictionary, key: String) -> int:
	var value: Variant = from.get(key)
	if value is int:
		var whole: int = value
		return whole
	return 0
