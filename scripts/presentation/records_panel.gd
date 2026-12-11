class_name RecordsPanel
extends ProgressPanel
## The Contracts board: challenges, today's and this week's, and lifetime records.


## contracts, secrets or achievements.
var page: StringName = &"contracts"

const CARDS: String = "user://cards"

var _tools: HFlowContainer
var _chosen: Dictionary = {}
var _chosen_from: String = ""


func build() -> void:
	for entry: Array in [["Contracts", &"contracts"], ["Secrets", &"secrets"],
			["Achievements", &"achievements"], ["Leaderboards", &"boards"]]:
		var title: String = entry[0]
		var wanted: StringName = entry[1]
		button(tabs, title.to_upper(), func() -> void:
			page = wanted
			refresh()
			focus_first())


## Your best runs, then friends' cards, board by board.
func _refresh_boards() -> void:
	header.text = "LEADERBOARDS"
	list_title.text = "BOARDS"
	detail_title.text = "SCORE CARD"
	clear(list)
	var any: bool = false
	for which: String in [LeaderboardStore.LOCAL, LeaderboardStore.FRIENDS]:
		var boards: Dictionary = LeaderboardStore.load_boards(which)
		for key: String in boards:
			button(list, "%s  %s" % ["Yours:" if which == LeaderboardStore.LOCAL
					else "Friends:", key], func() -> void: pass)
			var board: Array = boards[key]
			for i: int in mini(board.size(), 5):
				var entry: Dictionary = board[i]
				any = true
				button(list, "    %d. %s" % [i + 1, ScoreCard.line(entry)],
						_choose.bind(entry, which))
	if not any:
		detail.text = "No ranked runs yet. Survival, Static Run and the Gauntlet count."


func _choose(entry: Dictionary, which: String) -> void:
	_chosen = entry
	_chosen_from = which
	detail.text = "%s\nSeed %d, Heat %d\n%s\nCarried: %s" % [ScoreCard.line(entry),
			LeaderboardStore.number(entry, "seed"), LeaderboardStore.number(entry, "heat"),
			entry.get("date", ""), entry.get("loadout", "")]


## Export, copy, import and verify, shown on the boards page only.
func _card_tools(shown: bool) -> void:
	if _tools == null:
		_tools = HFlowContainer.new()
		actions.add_child(_tools)
		_tools.custom_minimum_size.x = 600.0
		button(_tools, "Export file", _export)
		button(_tools, "Copy code", _copy)
		button(_tools, "Import pasted code", func() -> void:
			_import(DisplayServer.clipboard_get()))
		button(_tools, "Import card files", _import_files)
		button(_tools, "Verify", _verify)
	_tools.visible = shown


func _export() -> void:
	if _chosen.is_empty():
		detail.text = "Pick an entry first."
		return
	DirAccess.make_dir_recursive_absolute(CARDS)
	var path: String = CARDS.path_join("%s.dwcard" % _chosen.get("id", "card"))
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		detail.text = "Could not write the card."
		return
	file.store_string(ScoreCard.to_text(_chosen))
	detail.text = "Card written to %s" % ProjectSettings.globalize_path(path)


func _copy() -> void:
	if _chosen.is_empty():
		detail.text = "Pick an entry first."
		return
	DisplayServer.clipboard_set(ScoreCard.to_code(_chosen))
	detail.text = "Code copied. It carries no replay, so it will show as unverified."


func _import(text: String) -> bool:
	var record: Dictionary = ScoreCard.parse(text)
	if record.is_empty():
		detail.text = "That is not a score card."
		return false
	LeaderboardStore.submit(record, LeaderboardStore.FRIENDS)
	AchievementTracker.new(ProgressionService.profile).add(&"cards_imported")
	ProgressionService.save_profile()
	redraw()
	detail.text = "Imported %s" % ScoreCard.line(record)
	return true


func _import_files() -> void:
	DirAccess.make_dir_recursive_absolute(CARDS)
	var own: Dictionary = {}
	for board: Array in LeaderboardStore.load_boards(LeaderboardStore.LOCAL).values():
		for entry: Dictionary in board:
			own[entry.get("id")] = true
	var count: int = 0
	for file: String in DirAccess.get_files_at(CARDS):
		var record: Dictionary = ScoreCard.parse(
				FileAccess.get_file_as_string(CARDS.path_join(file)))
		if not record.is_empty() and not own.has(record.get("id")):
			count += int(_import(FileAccess.get_file_as_string(CARDS.path_join(file))))
	detail.text = "Imported %d card(s) from %s" % [count, ProjectSettings.globalize_path(CARDS)]


func _verify() -> void:
	if _chosen.is_empty() or _chosen_from != LeaderboardStore.FRIENDS:
		detail.text = "Pick a friend's entry first."
		return
	detail.text = "Replaying... this takes as long as the run did."
	var result: Dictionary = await ReplayVerifier.verify(get_tree(), _chosen)
	var passed: bool = result["ok"]
	LeaderboardStore.mark(LeaderboardStore.FRIENDS, str(_chosen.get("id")), passed)
	redraw()
	detail.text = str(result["reason"])


## Earned ones first-class, the rest with progress; secrets stay unnamed.
func _refresh_achievements() -> void:
	var tracker: AchievementTracker = AchievementTracker.new(ProgressionService.profile)
	tracker.refresh()
	clear(list)
	var earned: int = 0
	for data: AchievementData in AchievementTracker.all():
		var done: bool = tracker.is_unlocked(data.id)
		earned += int(done)
		var text: String = "??????"
		if done or not data.is_hidden():
			text = "%s: %s" % [data.title, data.description]
			var row: Button = progress_row(list, text, data.goal if done
					else tracker.value(data.stat), data.goal, func() -> void: pass)
			if done:
				row.add_theme_color_override(&"font_color", NeonTheme.GOOD)
		else:
			button(list, text, func() -> void: pass)
	header.text = "ACHIEVEMENTS"
	list_title.text = "EARNED %d / %d" % [earned, AchievementTracker.all().size()]
	detail_title.text = "REWARDS"
	detail.text = "Every reward is cosmetic."


## Every quest and secret: named once done, a silhouette until then.
func _refresh_secrets() -> void:
	header.text = "SECRETS"
	list_title.text = "QUESTS"
	detail_title.text = "CLUES"
	clear(list)
	var done: Array = ProgressionService.profile.get("quests_done", [])
	var files: PackedStringArray = ResourceLoader.list_directory("res://data/quests")
	files.sort()
	var found: int = 0
	for file: String in files:
		if not file.ends_with(".tres"):
			continue
		var quest: QuestData = load("res://data/quests/" + file)
		var known: bool = done.has(String(quest.id))
		found += int(known)
		button(list, quest.title if known else "??????", func() -> void: pass)
	detail.text = "Found %d. Every one leaves a clue on its map." % found


func refresh() -> void:
	var profile_now: Dictionary = ProgressionService.profile
	set_stats([["Chips", MetaProgress.number(profile_now, "chips")],
			["Prestige", MetaProgress.number(profile_now, "prestige")]])
	UiKit.light_tab(tabs, [&"contracts", &"secrets", &"achievements", &"boards"].find(page))
	if page == &"secrets":
		_refresh_secrets()
		return
	_card_tools(page == &"boards")
	if page == &"boards":
		_refresh_boards()
		return
	if page == &"achievements":
		_refresh_achievements()
		return
	var profile: Dictionary = ProgressionService.profile
	header.text = "CONTRACTS"
	list_title.text = "ACTIVE CONTRACTS"
	detail_title.text = "PAYOUT"
	clear(list)
	var counters: Dictionary = profile["counters"]
	var date: Dictionary = Time.get_date_dict_from_system()
	for entry: Array in [["Today", "daily", MetaProgress.day_key(date), 1],
			["This week", "weekly", MetaProgress.week_key(date), MetaProgress.WEEKLY_SCALE]]:
		var key: String = entry[2]
		var scale: int = entry[3]
		var challenge: Array = MetaProgress.rotating_challenge(key, scale)
		var state: Dictionary = profile.get(entry[1], {})
		var done: int = 0 if state.get("key", "") != key \
				else MetaProgress.number(state, "progress")
		var goal: int = challenge[2]
		progress_row(list, "%s: %d %s" % [str(entry[0]).to_upper(), goal, challenge[1]],
				done, goal, func() -> void: pass)
	for challenge: Array in MetaProgress.CHALLENGES:
		var key: String = challenge[0]
		var count: int = MetaProgress.number(counters, key)
		var target: int = 0
		for step: int in challenge[2]:
			target = step
			if count < step:
				break
		progress_row(list, str(challenge[1]), count, target, func() -> void: pass)
	detail.text = ("Finish contracts to earn Cipher Chips.\n\nToday's contract pays %d, "
			+ "this week's pays %d. Lifetime contracts pay more at every step.") % [
			MetaProgress.DAILY_CHIPS, MetaProgress.WEEKLY_CHIPS]
