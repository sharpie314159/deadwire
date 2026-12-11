extends Node
## Saves a PNG of every menu screen, for reviewing UI changes without playing.
## Needs a real renderer (not --headless):
##   godot --path . res://tools/ui_screens.tscn --resolution 1920x1080 -- <folder> [--demo]
## --demo fills the in-memory profile with some progress (never saved) so locked,
## unlocked and equipped states all show.

const MAIN: String = "res://scenes/main/main.tscn"

var _out: String = "res://build/ui_screens"


func _ready() -> void:
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	if not arguments.is_empty() and not arguments[0].begins_with("--"):
		_out = arguments[0]
	if arguments.has("--demo"):
		_demo_profile()
	DirAccess.make_dir_recursive_absolute(_out)
	DisplayServer.window_set_size(Vector2i(1920, 1080))
	var main: Node = (load(MAIN) as PackedScene).instantiate()
	add_child(main)
	var title: TitleScreen = main.get_node("UI/TitleScreen") as TitleScreen
	await _shot("01_title")
	var settings: SettingsPanel = title.find_child("SettingsPanel") as SettingsPanel
	(title.find_child("SettingsButton") as Button).pressed.emit()
	await _shot("02_settings")
	settings.close()
	for entry: Array in [["03_gunsmith", GunsmithPanel], ["04_skills", SkillPanel],
			["05_cyberware", CyberwarePanel], ["06_contracts", RecordsPanel],
			["08_stash", StashPanel], ["09_lobby", LobbyPanel]]:
		var screen: Control = (entry[1] as GDScript).new()
		title.add_child(screen)
		await _shot(entry[0])
		screen.queue_free()
	var console: MissionSelect = MissionSelect.new()
	title.add_child(console)
	console.open()
	await _shot("07_mission_select")
	get_tree().quit()


func _shot(name: String) -> void:
	# Let open animations finish.
	await get_tree().create_timer(0.6).timeout
	for i: int in 12:
		await get_tree().process_frame
	var path: String = _out.path_join(name + ".png")
	get_viewport().get_texture().get_image().save_png(path)
	print("saved ", ProjectSettings.globalize_path(path))


func _demo_profile() -> void:
	var profile: Dictionary = ProgressionService.profile.duplicate(true)
	profile["xp"] = MetaProgress.xp_to_reach(14) + 420
	profile["chips"] = 40
	for id: StringName in [&"run_legs", &"run_pace", &"run_slide", &"run_stride", &"run_spring",
			&"run_dodge"]:
		MetaProgress.unlock_skill(profile, id)
	for id: StringName in [&"run_legs", &"run_pace", &"run_slide"]:
		MetaProgress.toggle_equip(profile, 0, id)
	var owned: Dictionary = profile["implants"]
	for id: String in ["rapid_pulse", "scope_lens", "hack_arc_jolt", "ballistics_daemon",
			"spring_legs", "subdermal_plating"]:
		owned[id] = 2 if id == "rapid_pulse" else 1
	for id: StringName in [&"rapid_pulse", &"scope_lens", &"hack_arc_jolt", &"spring_legs"]:
		MetaProgress.toggle_implant(profile, 0, id, [])
	ProgressionService.profile = profile
