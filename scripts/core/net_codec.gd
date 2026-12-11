class_name NetCodec
extends RefCounted
## What goes over the wire, and the checks on what comes back.

## Commands repeated in each packet, so one lost packet costs nothing.
const REDUNDANCY: int = 4
const MAX_RAW: int = 65536


static func pack_commands(commands: Array[Dictionary]) -> PackedByteArray:
	var rows: Array = []
	for entry: Dictionary in commands:
		var command: PlayerCommand = entry["command"]
		rows.append([command.tick, command.move, command.look_delta, command.buttons,
				entry["yaw"], entry["pitch"]])
	return var_to_bytes(rows)


## Empty for anything malformed. Each entry is {command, yaw, pitch}.
static func unpack_commands(data: PackedByteArray) -> Array[Dictionary]:
	var found: Array[Dictionary] = []
	var parsed: Variant = bytes_to_var(data)
	if not parsed is Array:
		return found
	var rows: Array = parsed
	if rows.size() > REDUNDANCY:
		return found
	for row: Variant in rows:
		if not row is Array:
			return []
		var fields: Array = row
		if fields.size() != 6:
			return []
		if not (fields[0] is int and fields[1] is Vector2 and fields[2] is Vector2
				and fields[3] is int and fields[4] is float and fields[5] is float):
			return []
		var move: Vector2 = fields[1]
		var look: Vector2 = fields[2]
		var yaw: float = fields[4]
		var pitch: float = fields[5]
		if not (move.is_finite() and look.is_finite() and is_finite(yaw) and is_finite(pitch)):
			return []
		var command: PlayerCommand = PlayerCommand.new()
		command.tick = fields[0]
		command.move = move.limit_length(1.0)
		command.look_delta = look.limit_length(PI)
		command.buttons = fields[3]
		found.append({"command": command, "yaw": wrapf(yaw, -PI, PI),
				"pitch": clampf(pitch, -PI / 2.0, PI / 2.0)})
	return found


static func pack(state: Dictionary, _limit: int = MAX_RAW) -> PackedByteArray:
	var raw: PackedByteArray = var_to_bytes(state)
	var packed: PackedByteArray = PackedByteArray()
	packed.resize(4)
	packed.encode_u32(0, raw.size())
	packed.append_array(raw.compress(FileAccess.COMPRESSION_ZSTD))
	return packed


static func unpack(data: PackedByteArray, limit: int = MAX_RAW) -> Dictionary:
	if data.size() < 5:
		return {}
	var size: int = data.decode_u32(0)
	if size <= 0 or size > limit:
		return {}
	var raw: PackedByteArray = data.slice(4).decompress(size, FileAccess.COMPRESSION_ZSTD)
	var state: Variant = bytes_to_var(raw)
	return state if state is Dictionary else {}


## A loadout reduced to what the rules allow.
static func clean_loadout(loadout: Dictionary) -> Dictionary:
	var meal: Variant = loadout.get("meal", "")
	var cleaned: Dictionary = {"skills": _clean_skills(loadout.get("skills")),
			"implants": _clean_implants(_dictionary(loadout.get("implants"))),
			"meal": meal if meal is String else ""}
	var all_builds: Dictionary = _dictionary(loadout.get("builds"))
	var all_levels: Dictionary = _dictionary(loadout.get("weapon_levels"))
	var builds: Dictionary = {}
	var levels: Dictionary = {}
	for data: WeaponData in Armoury.weapons():
		var weapon_id: String = String(data.id)
		if all_builds.get(weapon_id) is Dictionary:
			builds[weapon_id] = all_builds[weapon_id]
		if all_levels.get(weapon_id) is int:
			var level: int = all_levels[weapon_id]
			levels[weapon_id] = clampi(level, 1, 100)
	cleaned["builds"] = builds
	cleaned["weapon_levels"] = levels
	return cleaned


static func _dictionary(value: Variant) -> Dictionary:
	return value if value is Dictionary else {}


static func _clean_skills(offered: Variant) -> Array:
	var skills: Array = []
	if not offered is Array:
		return skills
	var wanted: Array = []
	var listed: Array = offered
	for id: Variant in listed:
		if id is String and not wanted.has(id):
			wanted.append(id)
	for id: String in SkillTree.pruned(wanted):
		if SkillTree.cost_of(skills + [id]) <= SkillTree.EQUIP_CAP:
			skills.append(id)
	return SkillTree.pruned(skills)


static func _clean_implants(asked: Dictionary) -> Dictionary:
	var implants: Dictionary = {}
	var slots: Dictionary = {}
	var load_used: int = 0
	for id: Variant in asked:
		if not id is String or not asked[id] is int:
			continue
		var implant_id: String = id
		var data: CyberwareData = Armoury.implant(StringName(implant_id))
		if data == null:
			continue
		var asked_tier: int = asked[id]
		var tier: int = clampi(asked_tier, 1, CyberwareData.MAX_TIER)
		var held: int = slots.get(data.slot, 0)
		var cost: int = data.load_at(tier)
		if held >= MetaProgress.slot_count(data.slot) or load_used + cost > MetaProgress.MAX_LOAD:
			continue
		slots[data.slot] = held + 1
		load_used += cost
		implants[implant_id] = tier
	return implants
