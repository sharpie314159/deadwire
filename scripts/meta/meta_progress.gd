class_name MetaProgress
extends RefCounted
## Player levels, Cipher Chips, challenges, skill and cyberware ownership. All pure
## functions on the profile Dictionary.

const MAX_LEVEL: int = 50
const PRESETS: int = 3
const ROUNDS_PER_CHIP: int = 5
const PRESTIGE_CHIPS: int = 25
const BASE_LOAD: int = 10
const MAX_LOAD: int = 24
## Counter, name, targets and the chips each target pays.
const CHALLENGES: Array = [
	["kills", "Put down the Wired", [100, 500, 2500, 10000], [2, 4, 8, 15]],
	["headshots", "Clean shots", [50, 250, 1000, 4000], [2, 4, 8, 15]],
	["slide_kills", "Kills while sliding", [10, 50, 200], [3, 6, 12]],
	["melee_kills", "Knife work", [10, 50, 200], [2, 4, 8]],
	["best_round", "Hold out", [5, 10, 20, 30], [2, 5, 10, 20]],
	["quests", "Secrets uncovered", [1, 5, 15], [3, 8, 20]],
	["bosses", "Boss kills", [1, 6, 30], [5, 10, 25]],
	["matches", "Show up", [5, 25, 100], [2, 5, 10]],
]
## Offline daily and weekly challenges are picked from these by the date.
const ROTATING: Array = [
	["kills", "kills", 150], ["headshots", "headshots", 60], ["slide_kills", "slide kills", 15],
	["melee_kills", "knife kills", 12], ["matches", "matches", 3],
]
const DAILY_CHIPS: int = 3
const WEEKLY_CHIPS: int = 10
const WEEKLY_SCALE: int = 5


static func xp_to_reach(target: int) -> int:
	return 250 * (target - 1) + 15 * (target - 1) * (target - 1)


static func level_for(xp: int) -> int:
	var reached: int = 1
	while reached < MAX_LEVEL and xp >= xp_to_reach(reached + 1):
		reached += 1
	return reached


static func match_xp(summary: RunSummary) -> int:
	var xp: int = summary.round_reached * 100 + summary.quests * 500 + summary.bosses * 400
	for weapon_id: String in summary.weapons:
		var counters: Dictionary = summary.weapons[weapon_id]
		var kills: int = counters.get("kills", 0)
		var headshots: int = counters.get("headshots", 0)
		xp += kills * 10 + headshots * 5
	# Heat pays more.
	return roundi(xp * (1.0 + 0.15 * summary.heat))


static func number(profile: Dictionary, key: String) -> int:
	var value: float = profile.get(key, 0)
	return int(value)


static func level(profile: Dictionary) -> int:
	return level_for(number(profile, "xp"))


## One skill point a level, plus those kept through prestige.
static func skill_points_left(profile: Dictionary) -> int:
	var unlocked: Array = profile.get("skills", [])
	return level(profile) + number(profile, "banked_points") - SkillTree.cost_of(unlocked)


static func unlock_skill(profile: Dictionary, id: StringName) -> bool:
	var data: SkillNodeData = SkillTree.node(id)
	var unlocked: Array = profile["skills"]
	# Choices can both be unlocked; only equipping them is exclusive.
	if data == null or unlocked.has(String(id)) or data.cost > skill_points_left(profile) \
			or data.chips > number(profile, "chips") \
			or (not data.requires.is_empty() and not unlocked.has(String(data.requires))):
		return false
	unlocked.append(String(id))
	profile["chips"] = number(profile, "chips") - data.chips
	return true


static func preset(profile: Dictionary, kind: String, index: int) -> Array:
	var all: Dictionary = profile[kind]
	return all.get(str(index), [])


static func selected(profile: Dictionary, kind: String) -> int:
	return number(profile, kind + "_selected")


## Adds or removes an unlocked node from a preset, keeping it legal.
static func toggle_equip(profile: Dictionary, index: int, id: StringName) -> bool:
	var equipped: Array = preset(profile, "skill_presets", index).duplicate()
	var unlocked: Array = profile["skills"]
	if equipped.has(String(id)):
		equipped.erase(String(id))
		equipped = SkillTree.pruned(equipped)
	else:
		var data: SkillNodeData = SkillTree.node(id)
		if not unlocked.has(String(id)) or not SkillTree.fits(id, equipped) \
				or SkillTree.cost_of(equipped) + data.cost > SkillTree.equip_budget(level(profile)):
			return false
		equipped.append(String(id))
	var all: Dictionary = profile["skill_presets"]
	all[str(index)] = equipped
	return true


## Free outside a match: every point comes back. Chips spent on capstones do too.
static func respec(profile: Dictionary) -> void:
	for id: String in profile["skills"]:
		var data: SkillNodeData = SkillTree.node(StringName(id))
		if data != null:
			profile["chips"] = number(profile, "chips") + data.chips
	profile["skills"] = []
	profile["skill_presets"] = {}


# ---- cyberware ------------------------------------------------------------

static func tier(profile: Dictionary, id: StringName) -> int:
	var owned: Dictionary = profile["implants"]
	var data: CyberwareData = Armoury.implant(id)
	var starting: int = 1 if data != null and data.unlock_chips == 0 else 0
	var stored: float = owned.get(String(id), starting)
	return int(stored)


## Chips to unlock it, or to raise it a tier.
static func upgrade_price(profile: Dictionary, id: StringName) -> int:
	var data: CyberwareData = Armoury.implant(id)
	var now: int = tier(profile, id)
	if data == null or now >= CyberwareData.MAX_TIER:
		return -1
	return maxi(data.unlock_chips, 2) * (now + 1)


static func upgrade(profile: Dictionary, id: StringName) -> bool:
	var price: int = upgrade_price(profile, id)
	if price < 0 or price > number(profile, "chips"):
		return false
	profile["chips"] = number(profile, "chips") - price
	var owned: Dictionary = profile["implants"]
	owned[String(id)] = tier(profile, id) + 1
	return true


static func load_capacity(profile: Dictionary, skills: Array) -> int:
	var capacity: float = BASE_LOAD + level(profile) / 5.0
	for id: String in skills:
		var data: SkillNodeData = SkillTree.node(StringName(id))
		if data != null:
			for modifier: StatModifier in data.modifiers:
				if modifier.stat_id == StatIds.CYBER_LOAD:
					capacity += modifier.value
	return mini(int(capacity), MAX_LOAD)


static func slot_count(slot: StringName) -> int:
	return 3 if slot == &"cortex" else 1


static func load_used(profile: Dictionary, ids: Array) -> int:
	var total: int = 0
	for id: String in ids:
		var data: CyberwareData = Armoury.implant(StringName(id))
		if data != null:
			total += data.load_at(tier(profile, data.id))
	return total


## Puts an implant in a loadout, replacing what holds its slot, or takes it out.
static func toggle_implant(profile: Dictionary, index: int, id: StringName,
		skills: Array) -> bool:
	var data: CyberwareData = Armoury.implant(id)
	if data == null or tier(profile, id) < 1:
		return false
	var loadout: Array = preset(profile, "loadouts", index).duplicate()
	if loadout.has(String(id)):
		loadout.erase(String(id))
	else:
		var same: Array = loadout.filter(func(other: String) -> bool:
			var rival: CyberwareData = Armoury.implant(StringName(other))
			return rival != null and rival.slot == data.slot)
		if same.size() >= slot_count(data.slot):
			loadout.erase(same[0])
		loadout.append(String(id))
		if load_used(profile, loadout) > load_capacity(profile, skills):
			return false
	var all: Dictionary = profile["loadouts"]
	all[str(index)] = loadout
	return true


# ---- progression ------------------------------------------------------------

static func apply(profile: Dictionary, summary: RunSummary, date: Dictionary) -> void:
	var before: int = level(profile)
	var gained: int = match_xp(summary)
	profile["xp"] = number(profile, "xp") + gained
	var counters: Dictionary = profile.get_or_add("counters", {})
	var match_counts: Dictionary = {"kills": 0, "headshots": 0, "slide_kills": 0,
			"melee_kills": summary.melee_kills, "quests": summary.quests,
			"bosses": summary.bosses, "matches": 1}
	for weapon_id: String in summary.weapons:
		var weapon: Dictionary = summary.weapons[weapon_id]
		for key: String in ["kills", "headshots", "slide_kills"]:
			var amount: int = weapon.get(key, 0)
			match_counts[key] += amount
	var chips: int = floori(float(summary.round_reached) / ROUNDS_PER_CHIP) + summary.bosses * 3
	for key: String in match_counts:
		var total: int = number(counters, key) + match_counts[key]
		chips += _crossed(key, number(counters, key), total)
		counters[key] = total
	chips += _crossed("best_round", number(counters, "best_round"), summary.round_reached)
	counters["best_round"] = maxi(number(counters, "best_round"), summary.round_reached)
	chips += _rotating(profile, "daily", day_key(date), match_counts, 1, DAILY_CHIPS)
	chips += _rotating(profile, "weekly", week_key(date), match_counts, WEEKLY_SCALE,
			WEEKLY_CHIPS)
	profile["chips"] = number(profile, "chips") + chips
	profile["last_run"] = {"xp": gained, "chips": chips, "levels": level(profile) - before}


static func _crossed(key: String, before: int, after: int) -> int:
	var chips: int = 0
	for challenge: Array in CHALLENGES:
		if challenge[0] != key:
			continue
		var targets: Array = challenge[2]
		for i: int in targets.size():
			var target: int = targets[i]
			if before < target and after >= target:
				var pay: int = challenge[3][i]
				chips += pay
	return chips


static func day_key(date: Dictionary) -> String:
	return "%d-%02d-%02d" % [date["year"], date["month"], date["day"]]


static func week_key(date: Dictionary) -> String:
	var unix: int = Time.get_unix_time_from_datetime_dict(
			{"year": date["year"], "month": date["month"], "day": date["day"]})
	return "w%d" % floori(unix / 604800.0)


## The same date always gives the same challenge.
static func rotating_challenge(key: String, scale: int) -> Array:
	var pick: Array = ROTATING[absi(hash(key)) % ROTATING.size()]
	var target: int = pick[2]
	return [pick[0], pick[1], target * scale]


static func _rotating(profile: Dictionary, which: String, key: String, counts: Dictionary,
		scale: int, pays: int) -> int:
	var state: Dictionary = profile.get(which, {})
	if state.get("key", "") != key:
		state = {"key": key, "progress": 0, "done": false}
	var challenge: Array = rotating_challenge(key, scale)
	var counter: String = challenge[0]
	var target: int = challenge[2]
	var gained: int = counts.get(counter, 0)
	state["progress"] = number(state, "progress") + gained
	profile[which] = state
	if state["done"] or state["progress"] < target:
		return 0
	state["done"] = true
	return pays


static func can_prestige(profile: Dictionary) -> bool:
	return level(profile) >= MAX_LEVEL


## Levels start again. Unlocked skills are kept, and their points are banked.
static func prestige(profile: Dictionary) -> bool:
	if not can_prestige(profile):
		return false
	var unlocked: Array = profile["skills"]
	profile["banked_points"] = SkillTree.cost_of(unlocked)
	profile["xp"] = 0
	profile["prestige"] = number(profile, "prestige") + 1
	profile["chips"] = number(profile, "chips") + PRESTIGE_CHIPS
	var cosmetics: Array = profile["unlocked_cosmetics"]
	cosmetics.append("badge_prestige_%d" % number(profile, "prestige"))
	return true
