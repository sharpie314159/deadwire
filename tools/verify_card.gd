extends SceneTree
## Checks a score card by replaying it without a window:
##   godot --headless --fixed-fps 60 --path . -s tools/verify_card.gd -- path/to.dwcard

var _started: bool = false


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_check()
	return false


func _check() -> void:
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	var cards: GDScript = load("res://scripts/meta/score_card.gd")
	var record: Dictionary = cards.call(&"parse",
			"" if arguments.is_empty() else FileAccess.get_file_as_string(arguments[0]))
	if record.is_empty():
		print("VERIFY FAILED: not a score card")
		quit(1)
		return
	var verifier: GDScript = load("res://scripts/meta/replay_verifier.gd")
	var result: Dictionary = await verifier.call(&"verify", self, record)
	print("VERIFY %s: %s" % ["OK" if result["ok"] else "FAILED", result["reason"]])
	quit(0 if result["ok"] else 1)
