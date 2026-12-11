class_name TitleScreen
extends Control
## Title screen with the settings panel. Reports choices upwards.

signal play_requested
signal quit_requested

var _gunsmith: GunsmithPanel
var _lobby: LobbyPanel
var _screens: Dictionary[String, Control] = {}

@onready var _title: Label = %Title
@onready var _menu: Control = %Menu
@onready var _settings: SettingsPanel = %SettingsPanel
@onready var _play_button: Button = %PlayButton
@onready var _gunsmith_button: Button = %GunsmithButton
@onready var _settings_button: Button = %SettingsButton
@onready var _quit_button: Button = %QuitButton
@onready var _tagline: Label = %Tagline
@onready var _build: Label = %Build


func _ready() -> void:
	_title.text = ProjectSettings.get_setting("application/config/name")
	var version: String = ProjectSettings.get_setting("application/config/version", "")
	_build.text = "%s%s  //  2088" % [_title.text, "  v" + version if not version.is_empty() else ""]
	_play_button.pressed.connect(play_requested.emit)
	_quit_button.pressed.connect(quit_requested.emit)
	_settings_button.pressed.connect(_show_settings.bind(true))
	_settings.closed.connect(_show_settings.bind(false))
	_gunsmith_button.pressed.connect(_open_gunsmith)
	_add_screen("Skills", SkillPanel)
	_add_screen("Cyberware", CyberwarePanel)
	_add_screen("Contracts", RecordsPanel)
	var co_op: Button = _menu_button("Co-op")
	_menu.add_child(co_op)
	_menu.move_child(co_op, _play_button.get_index() + 1)
	co_op.pressed.connect(open_lobby)
	add_child(NeonFocus.new())
	add_child(NeonOverlay.new())
	visibility_changed.connect(_take_focus)
	_take_focus()
	_reveal()


## Brings the menu entries in one after another.
func _reveal() -> void:
	var tween: Tween = create_tween().set_parallel()
	var delay: float = 0.15
	for entry: Node in _menu.get_children():
		var item: Control = entry as Control
		item.modulate.a = 0.0
		tween.tween_property(item, ^"modulate:a", 1.0, 0.25).set_delay(delay)
		delay += 0.06


## Gamepad navigation needs something focused.
func _take_focus() -> void:
	if is_visible_in_tree():
		_play_button.grab_focus()


func _show_settings(shown: bool) -> void:
	_menu.visible = not shown
	_tagline.visible = not shown
	if shown:
		_settings.open()
	else:
		_settings_button.grab_focus()


func _menu_button(title: String) -> Button:
	var made: Button = Button.new()
	made.text = title.to_upper()
	made.theme_type_variation = &"TitleMenuButton"
	made.alignment = HORIZONTAL_ALIGNMENT_LEFT
	return made


## A menu button for a screen that is built when first asked for.
func _add_screen(title: String, kind: GDScript) -> void:
	var entry: Button = _menu_button(title)
	_menu.add_child(entry)
	_menu.move_child(entry, _gunsmith_button.get_index() + 1 + _screens.size())
	_screens[title] = null
	entry.pressed.connect(func() -> void:
		if _screens[title] == null:
			var made: Control = kind.new()
			_screens[title] = made
			add_child(made)
			(made as ProgressPanel).closed.connect(entry.grab_focus)
		else:
			(_screens[title] as Control).show())


## Built when first asked for.
func open_lobby() -> void:
	if _lobby == null:
		_lobby = LobbyPanel.new()
		add_child(_lobby)
		_lobby.closed.connect(_play_button.grab_focus)
	else:
		_lobby.open()


## Built when first asked for.
func _open_gunsmith() -> void:
	if _gunsmith == null:
		_gunsmith = GunsmithPanel.new()
		add_child(_gunsmith)
		_gunsmith.closed.connect(_gunsmith_button.grab_focus)
	else:
		_gunsmith.show()
