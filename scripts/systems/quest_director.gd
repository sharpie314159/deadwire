class_name QuestDirector
extends Node
## Authoritative quest progress. Triggers report to it; it never looks for them.

signal step_started(quest: QuestData, step: QuestStepData)
signal completed(quest: QuestData)
## A BOSS step wants its enemy put into the world.
signal boss_wanted(data: EnemyData, trigger_id: StringName)

var economy: Economy
var players: PlayerRegistry
var map: GameMap
## Cosmetic ids earned this match, for the progression service.
var earned: Array[StringName] = []
var finished: int = 0
var finished_ids: Array[StringName] = []
var bosses_killed: int = 0

var _quests: Array[QuestData] = []
var _step: Dictionary[StringName, int] = {}
## Trigger ids already counted in the current step of each quest.
var _fired: Dictionary[StringName, Dictionary] = {}
## DEFEND steps counting down, in seconds.
var _timers: Dictionary[StringName, float] = {}


func _ready() -> void:
	Events.enemy_died.connect(_on_enemy_died)


func setup(quests: Array[QuestData]) -> void:
	_quests = quests
	for quest: QuestData in quests:
		_step[quest.id] = 0
		_fired[quest.id] = {}


## Null once the quest is done.
func current_step(quest_id: StringName) -> QuestStepData:
	for quest: QuestData in _quests:
		if quest.id == quest_id:
			var index: int = _step[quest_id]
			return null if index >= quest.steps.size() else quest.steps[index]
	return null


## True while this trigger would move a quest on.
func wants(trigger_id: StringName) -> bool:
	for quest: QuestData in _quests:
		var current: QuestStepData = current_step(quest.id)
		if current == null or not trigger_id in current.triggers:
			continue
		if current.needs_power and map != null and not map.powered:
			continue
		if current.kind == QuestStepData.Kind.TRIGGERS and not _fired[quest.id].has(trigger_id):
			return true
		if current.kind == QuestStepData.Kind.DEFEND and not _timers.has(quest.id):
			return true
	return false


func fire(trigger_id: StringName) -> void:
	if not NetSession.is_authority() or not wants(trigger_id):
		return
	for quest: QuestData in _quests:
		var current: QuestStepData = current_step(quest.id)
		if current == null or not trigger_id in current.triggers:
			continue
		if current.kind == QuestStepData.Kind.DEFEND:
			_timers[quest.id] = current.defend_seconds
			Events.announced.emit("Hold out for %d seconds" % roundi(current.defend_seconds))
		elif current.kind == QuestStepData.Kind.TRIGGERS:
			_fired[quest.id][trigger_id] = true
			if current.any_one:
				_choose(current, trigger_id)
			if current.any_one or _fired[quest.id].size() >= current.triggers.size():
				_advance(quest)
			else:
				Events.announced.emit("%s  %d / %d" % [
						quest.title, _fired[quest.id].size(), current.triggers.size()])


func _choose(step_data: QuestStepData, trigger_id: StringName) -> void:
	var index: int = step_data.triggers.find(trigger_id)
	if index < step_data.outcome_cosmetics.size():
		earned.append(StringName(step_data.outcome_cosmetics[index]))
	if index < step_data.outcome_lines.size():
		Events.announced.emit(step_data.outcome_lines[index])


func seconds_left(quest_id: StringName) -> float:
	return _timers.get(quest_id, 0.0)


func step(delta: float) -> void:
	if not NetSession.is_authority():
		return
	for quest: QuestData in _quests:
		if not _timers.has(quest.id):
			continue
		_timers[quest.id] -= delta
		if _timers[quest.id] <= 0.0:
			_timers.erase(quest.id)
			_advance(quest)


func _advance(quest: QuestData) -> void:
	_step[quest.id] += 1
	_fired[quest.id] = {}
	var next: QuestStepData = current_step(quest.id)
	if next == null:
		finished += 1
		finished_ids.append(quest.id)
		_reward(quest)
		completed.emit(quest)
		return
	Events.announced.emit(next.hint)
	step_started.emit(quest, next)
	if next.kind == QuestStepData.Kind.BOSS:
		boss_wanted.emit(next.boss, next.triggers[0])


func _reward(quest: QuestData) -> void:
	Events.announced.emit("%s complete" % quest.title)
	if not quest.reward_cosmetic.is_empty():
		earned.append(quest.reward_cosmetic)
	if players == null:
		return
	for id: int in players.peer_ids():
		var player: PlayerSim = players.get_player(id)
		if economy != null and quest.reward_points > 0:
			economy.award(id, quest.reward_points)
		if quest.reward_weapon != null:
			player.weapons.give(WeaponState.create(
					Armoury.for_player(quest.reward_weapon, player), player.modifiers))
		if quest.reward_ammo:
			for state: WeaponState in player.inventory.weapons:
				var fresh: WeaponState = WeaponState.create(state.weapon, player.modifiers)
				player.weapons.refill(state, fresh.ammo, fresh.reserve)


func _on_enemy_died(data: EnemyData, _at: Vector3, _killer_id: int) -> void:
	for quest: QuestData in _quests:
		var current: QuestStepData = current_step(quest.id)
		if current != null and current.kind == QuestStepData.Kind.BOSS and current.boss.id == data.id:
			bosses_killed += 1
			_advance(quest)
