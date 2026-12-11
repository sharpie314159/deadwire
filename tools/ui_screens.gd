extends Node
## Saves a PNG of every menu screen, for reviewing UI changes without playing.
## Needs a real renderer (not --headless):
##   godot --path . res://tools/ui_screens.tscn --resolution 1920x1080 -- <folder>

const MAIN: String = "res://scenes/main/main.tscn"

var _out: String = "res://build/ui_screens"


func _ready() -> void:
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	if not arguments.is_empty():
		_out = arguments[0]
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
	for i: int in 12:
		await get_tree().process_frame
	var path: String = _out.path_join(name + ".png")
	get_viewport().get_texture().get_image().save_png(path)
	print("saved ", ProjectSettings.globalize_path(path))
