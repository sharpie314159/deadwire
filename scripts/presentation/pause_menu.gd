class_name PauseMenu
extends Control
## Reports choices upwards; the game root does the pausing.

signal resume_requested
signal quit_requested
signal hub_requested

@onready var _resume_button: Button = %ResumeButton
@onready var _hub_button: Button = %PauseHubButton
@onready var _settings_button: Button = %PauseSettingsButton
@onready var _settings: SettingsPanel = %PauseSettings
@onready var _items: Control = %PauseItems
@onready var _quit_button: Button = %QuitToTitleButton


func _ready() -> void:
	_resume_button.pressed.connect(resume_requested.emit)
	_quit_button.pressed.connect(quit_requested.emit)
	_hub_button.pressed.connect(hub_requested.emit)
	_settings_button.pressed.connect(_show_settings)
	_settings.closed.connect(_show_items)
	visibility_changed.connect(_take_focus)


## Offered everywhere but the hub itself.
func offer_hub(offered: bool) -> void:
	_hub_button.visible = offered


func _take_focus() -> void:
	if is_visible_in_tree():
		_resume_button.grab_focus()
	elif _settings.visible:
		# Closed with the pause key while changing settings.
		_settings.close()


func _show_settings() -> void:
	_items.hide()
	_settings.open()


func _show_items() -> void:
	_items.show()
	if is_visible_in_tree():
		_settings_button.grab_focus()
