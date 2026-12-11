class_name ChallengeTracker
extends RefCounted
## Counts what each weapon achieved during one match.

var weapons: Dictionary = {}


func record(weapon_id: StringName, headshot: bool, sliding: bool, overclocked: bool) -> void:
	var key: String = String(weapon_id)
	if not weapons.has(key):
		weapons[key] = {"kills": 0, "headshots": 0, "slide_kills": 0, "overclocked_kills": 0}
	var counters: Dictionary = weapons[key]
	counters["kills"] += 1
	if headshot:
		counters["headshots"] += 1
	if sliding:
		counters["slide_kills"] += 1
	if overclocked:
		counters["overclocked_kills"] += 1
