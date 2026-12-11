class_name LobbyPanel
extends Control
## Host or join a co-op game by address, then pick the mission.

signal closed

## Mode id to the maps it can be played on.

var _name: LineEdit
var _address: LineEdit
var _status: Label
var _roster: Label
var _mission: OptionButton
## [label, mode id, map id] for everything this player has unlocked.
var _missions: Array[Array] = []
var _host: Button
var _join: Button
var _start: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var back: ColorRect = ColorRect.new()
	back.color = Color(0.03, 0.04, 0.07)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	var rows: VBoxContainer = VBoxContainer.new()
	rows.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	rows.grow_horizontal = Control.GROW_DIRECTION_BOTH
	rows.grow_vertical = Control.GROW_DIRECTION_BOTH
	rows.custom_minimum_size.x = 560.0
	rows.add_theme_constant_override("separation", 12)
	add_child(rows)
	var title: Label = Label.new()
	title.text = "Co-op (2 to 4)"
	title.add_theme_font_size_override("font_size", 32)
	rows.add_child(title)
	_name = _field(rows, "Your name", Settings.player_name)
	_address = _field(rows, "Host address", "127.0.0.1")
	_host = _button(rows, "Host", _on_host)
	_join = _button(rows, "Join", _on_join)
	_mission = OptionButton.new()
	for map: MapData in MissionSelect.all_maps():
		if not MissionSelect.is_unlocked(map, ProgressionService.profile):
			continue
		for mode_id: StringName in map.modes:
			if mode_id == &"survival" or mode_id == &"static_run":
				var label: String = "Survival" if mode_id == &"survival" else "Static Run"
				_missions.append(["%s: %s" % [label, map.display_name], mode_id, map.id])
	for entry: Array in _missions:
		_mission.add_item(str(entry[0]))
	rows.add_child(_mission)
	_roster = Label.new()
	rows.add_child(_roster)
	_start = _button(rows, "Start", _on_start)
	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rows.add_child(_status)
	_button(rows, "Back", func() -> void:
		NetSession.leave()
		hide()
		closed.emit())
	NetSession.roster_changed.connect(_refresh)
	NetSession.left.connect(func(reason: String) -> void:
		_status.text = reason
		_refresh())
	_refresh()
	_host.grab_focus()


func open() -> void:
	show()
	_status.text = ""
	_refresh()
	if not NetSession.is_networked():
		_host.grab_focus()


## This player's own gear, to bring along.
static func own_loadout() -> Dictionary:
	var config: MatchConfig = MatchConfig.new()
	ProgressionService.fill_config(config)
	return {"skills": config.skills, "implants": config.implants, "builds": config.builds,
			"weapon_levels": config.weapon_levels, "meal": config.meal}


func _on_host() -> void:
	if NetSession.host(_name.text, own_loadout()):
		_status.text = "Hosting on port %d. Others join with your address." % NetSession.PORT
	else:
		_status.text = "Could not host: is port %d already in use?" % NetSession.PORT
	_refresh()


func _on_join() -> void:
	if NetSession.join(_address.text.strip_edges(), _name.text, own_loadout()):
		_status.text = "Joining..."
	else:
		_status.text = "That address could not be used."
	_refresh()


func _on_start() -> void:
	var entry: Array = _missions[_mission.selected]
	var config: MatchConfig = MatchConfig.new()
	config.mode_id = entry[1]
	config.map_id = entry[2]
	config.seed_value = randi()
	var ids: PackedInt32Array = []
	for id: int in NetSession.roster:
		ids.append(id)
		var member: Dictionary = NetSession.roster[id]
		config.loadouts[id] = member["loadout"]
	ids.sort()
	config.peer_ids = ids
	NetSession.start_match(config.to_setup())


func _refresh() -> void:
	var online: bool = NetSession.is_networked()
	var hosting: bool = online and NetSession.is_authority()
	_host.disabled = online
	_join.disabled = online
	_mission.visible = hosting
	_start.visible = hosting
	_start.disabled = NetSession.roster.size() < 2
	var names: PackedStringArray = []
	for id: int in NetSession.roster:
		var member: Dictionary = NetSession.roster[id]
		names.append(str(member["name"]))
	_roster.text = "" if names.is_empty() else "In the lobby: %s" % ", ".join(names)


func _field(rows: VBoxContainer, label: String, text: String) -> LineEdit:
	var line: HBoxContainer = HBoxContainer.new()
	rows.add_child(line)
	var caption: Label = Label.new()
	caption.text = label
	caption.custom_minimum_size.x = 160.0
	line.add_child(caption)
	var field: LineEdit = LineEdit.new()
	field.text = text
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(field)
	return field


func _button(rows: VBoxContainer, text: String, action: Callable) -> Button:
	var made: Button = Button.new()
	made.text = text
	made.pressed.connect(action)
	rows.add_child(made)
	return made
