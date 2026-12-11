class_name GameOverScreen
extends Control
## Shown when the match ends. Reports the choice upwards.

signal restart_requested
signal quit_requested
signal hub_requested

var _card: CallingCard

@onready var _round_label: Label = %RoundLabel
@onready var _points_label: Label = %FinalPointsLabel
@onready var _hub_button: Button = %HubButton
@onready var _restart_button: Button = %RestartButton
@onready var _quit_button: Button = %GameOverQuitButton


func _ready() -> void:
	_restart_button.pressed.connect(restart_requested.emit)
	_hub_button.pressed.connect(hub_requested.emit)
	_quit_button.pressed.connect(quit_requested.emit)


func open(round_reached: int, points: int, stats: MatchStats, headline: String = "") -> void:
	_points_label.text = "Points: %d\nKills: %d   Headshots: %d   Knife: %d" % [
			points, stats.kills, stats.headshots, stats.melee_kills]
	_round_label.text = "Round reached: %d" % round_reached if headline.is_empty() else headline
	var earned: Dictionary = ProgressionService.profile.get("last_run", {})
	if not earned.is_empty():
		_points_label.text += "\n+%d XP   +%d Chips   Level %d" % [
				earned["xp"], earned["chips"], MetaProgress.level(ProgressionService.profile)]
	if _card == null:
		_card = CallingCard.new()
		_card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_points_label.add_sibling(_card)
	_card.show_card(Wardrobe.worn(ProgressionService.profile, &"card"))
	show()
	_hub_button.grab_focus()
