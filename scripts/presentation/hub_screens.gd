class_name HubScreens
extends Control
## Opens the screen a hub service asks for, building each the first time.

signal closed

var current: Control

var _screens: Dictionary[StringName, Control] = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func has_service(service: StringName) -> bool:
	return service in [&"gunsmith", &"cyberware", &"hacks", &"skills", &"contracts", &"stash",
			&"trophies",
			&"meal", &"arcade", &"settings"]


func open(service: StringName) -> void:
	if not _screens.has(service):
		var made: Control = _make(service)
		add_child(made)
		_screens[service] = made
		made.connect(&"closed", _on_closed)
		if made is SettingsPanel:
			(made as SettingsPanel).open()
	else:
		_screens[service].show()
		if _screens[service] is SettingsPanel:
			(_screens[service] as SettingsPanel).open()
	current = _screens[service]
	show()


func close() -> void:
	if current != null and current.has_method(&"close"):
		current.call(&"close")


func _on_closed() -> void:
	current = null
	hide()
	closed.emit()


func _make(service: StringName) -> Control:
	match service:
		&"gunsmith":
			return GunsmithPanel.new()
		&"cyberware", &"hacks":
			var panel: CyberwarePanel = CyberwarePanel.new()
			panel.hacks_only = service == &"hacks"
			return panel
		&"skills":
			return SkillPanel.new()
		&"contracts":
			return RecordsPanel.new()
		&"trophies":
			var trophies: RecordsPanel = RecordsPanel.new()
			trophies.page = &"achievements"
			return trophies
		&"stash":
			return StashPanel.new()
		&"meal":
			return MealPanel.new()
		&"arcade":
			return ArcadePanel.new()
	var settings: SettingsPanel = SettingsPanel.new()
	settings.set_anchors_preset(Control.PRESET_CENTER)
	settings.position = Vector2(600.0, 220.0)
	return settings
