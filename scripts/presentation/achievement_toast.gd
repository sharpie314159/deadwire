class_name AchievementToast
extends PanelContainer
## Slides in a line for each achievement as it unlocks, one after another.

const SECONDS: float = 3.5

var _label: Label
var _queue: Array[AchievementData] = []
var _left: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	offset_top = 24.0
	offset_right = -24.0
	_label = Label.new()
	_label.add_theme_font_size_override(&"font_size", 22)
	add_child(_label)
	hide()


func push(achievement: AchievementData) -> void:
	_queue.append(achievement)


func _process(delta: float) -> void:
	_left -= delta
	if _left > 0.0:
		return
	hide()
	if _queue.is_empty():
		return
	var next: AchievementData = _queue.pop_front()
	_label.text = "ACHIEVEMENT: %s\n%s" % [next.title, next.description]
	_left = SECONDS
	show()
