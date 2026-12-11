extends GutTest
## Rebinding, records, captions, the secrets page, music and cosmetic earn paths.


func after_each() -> void:
	Settings.bindings.clear()
	Settings.apply_bindings()


func test_a_key_can_be_rebound_and_restored() -> void:
	var key: InputEventKey = InputEventKey.new()
	key.physical_keycode = KEY_T
	Settings.rebind(&"reload", key)
	assert_eq(InputGlyphs.label(&"reload", false), "T")
	assert_eq(InputGlyphs.label(&"reload", true), "X", "The gamepad binding stays")
	Settings.clear_bindings()
	assert_eq(InputGlyphs.label(&"reload", false), "R")


func test_every_action_has_a_gamepad_binding() -> void:
	for action: StringName in ControlsPanel.ACTIONS:
		assert_ne(InputGlyphs.label(action, true), "—", String(action))


func test_a_record_line_reads_back() -> void:
	var profile: Dictionary = {"records": {"survival/lantern_row": {
			"runs": 2, "best_round": 14}}}
	assert_string_contains(
			MissionSelect.record_line(profile, "survival", &"lantern_row"), "Best round 14")
	assert_eq(MissionSelect.record_line({}, "survival", &"lantern_row"), "No record yet.")


func test_the_secrets_page_hides_what_is_not_found() -> void:
	var saved: Dictionary = ProgressionService.profile.duplicate(true)
	ProgressionService.profile["quests_done"] = []
	var panel: RecordsPanel = RecordsPanel.new()
	add_child_autofree(panel)
	panel.page = &"secrets"
	panel.refresh()
	var first: Button = panel.list.get_child(0) as Button
	assert_eq(first.text, "??????")
	ProgressionService.profile = saved


func test_captions_only_when_asked() -> void:
	var view: CaptionView = CaptionView.new()
	add_child_autofree(view)
	view.show_caption("Snarl", Vector3.INF)
	assert_false(view.visible)
	Settings.captions = true
	view.show_caption("Snarl", Vector3.INF)
	assert_eq(view.text, "[Snarl]")
	Settings.captions = false


func test_every_music_track_loads() -> void:
	var music: MusicPlayer = MusicPlayer.new()
	add_child_autofree(music)
	for track: StringName in MusicPlayer.TRACKS:
		music.play(track)
		assert_eq(music.current, track)


func test_every_camo_can_be_earned() -> void:
	var rewards: Array[StringName] = []
	for file: String in ResourceLoader.list_directory("res://data/quests"):
		if file.ends_with(".tres"):
			rewards.append((load("res://data/quests/" + file) as QuestData).reward_cosmetic)
	var known: Array[StringName] = [
			&"kills", &"headshots", &"slide_kills", &"overclocked_kills", &"level", &"all_camos"]
	for file: String in ResourceLoader.list_directory("res://data/camos"):
		if not file.ends_with(".tres"):
			continue
		var camo: CamoData = load("res://data/camos/" + file)
		if camo.requirement == &"secret":
			assert_has(rewards, camo.id)
		else:
			assert_has(known, camo.requirement)
