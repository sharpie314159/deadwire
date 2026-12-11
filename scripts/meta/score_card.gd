class_name ScoreCard
extends RefCounted
## A result to hand to a friend: a file with its replay, or a short text code without.

const PREFIX: String = "DW1:"
const MAX_TEXT: int = 12000000


static func record_of(summary: RunSummary, player_name: String) -> Dictionary:
	var record: Dictionary = {
		"name": player_name.left(24), "date": Time.get_date_string_from_system(),
		"version": LeaderboardStore.version(), "mode": String(summary.mode_id),
		"map": String(summary.map_id), "pure": summary.pure, "difficulty": summary.difficulty,
		"heat": summary.heat, "seed": summary.seed_value, "round": summary.round_reached,
		"ticks": summary.ticks, "hits": summary.hits_taken, "cleared": summary.cleared,
		"loadout": ", ".join(summary.loadout), "replay": summary.replay,
	}
	record["id"] = ("%s|%s|%d|%d|%d|%s" % [record["name"], record["mode"], summary.seed_value,
			summary.ticks, summary.round_reached, record["date"]]).sha256_text().left(16)
	return record


static func to_text(record: Dictionary) -> String:
	return JSON.stringify(record)


## The code leaves the replay out, so it cannot be verified.
static func to_code(record: Dictionary) -> String:
	var short: Dictionary = record.duplicate()
	short["replay"] = ""
	return PREFIX + Marshalls.raw_to_base64(NetCodec.pack(short))


## Reads a card file's text or a code. Empty if it is neither.
static func parse(text: String) -> Dictionary:
	text = text.strip_edges()
	if text.length() > MAX_TEXT:
		return {}
	var record: Dictionary = {}
	if text.begins_with(PREFIX):
		record = NetCodec.unpack(Marshalls.base64_to_raw(text.trim_prefix(PREFIX)))
	elif text.begins_with("{"):
		var parsed: Variant = JSON.parse_string(text)
		if parsed is Dictionary:
			record = parsed
	if not (record.get("name") is String and record.get("mode") is String
			and record.get("map") is String and record.get("id") is String):
		return {}
	record["verified"] = false
	return record


static func line(record: Dictionary) -> String:
	var seconds: int = floori(LeaderboardStore.number(record, "ticks") / 60.0)
	var result: String = "round %d" % LeaderboardStore.number(record, "round")
	if record.get("cleared") == true:
		result = "cleared"
	return "%s   %s   %d:%02d%s" % [record.get("name", "?"), result,
			floori(seconds / 60.0), seconds % 60,
			"   (verified)" if record.get("verified") == true else ""]
