extends SceneTree
## Checks that every mission map is complete and walkable.
##   godot --headless --path . -s tools/validate_map.gd [-- map_id ...]



func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var wanted: PackedStringArray = OS.get_cmdline_user_args()
	if wanted.is_empty():
		wanted = ["lantern_row", "cold_aisle", "helipad_9", "undertow", "glasshouse"]
	var failures: int = 0
	# Loaded late: it names classes that need the autoloads, which are not up yet at start.
	var checker: GDScript = load("res://tools/map_checker.gd")
	for id: String in wanted:
		@warning_ignore("unsafe_method_access")
		var problems: PackedStringArray = await checker.check(self, id)
		failures += problems.size()
		print("%s: %s" % [id, "ok" if problems.is_empty() else "%d problem(s)" % problems.size()])
		for problem: String in problems:
			print("  - ", problem)
	quit(0 if failures == 0 else 1)
