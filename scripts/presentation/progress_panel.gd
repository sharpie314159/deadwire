class_name ProgressPanel
extends Control
## Shared frame for the Aerie's menu screens: a header, a scrolling list of buttons and
## a detail pane. Every control takes gamepad focus.

signal closed

var header: Label
var list: VBoxContainer
var detail: Label
var actions: HBoxContainer
var tabs: HBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var back: ColorRect = ColorRect.new()
	back.color = Color(0.03, 0.04, 0.07)
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(back)
	var rows: VBoxContainer = VBoxContainer.new()
	rows.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, 32)
	add_child(rows)
	header = Label.new()
	header.add_theme_font_size_override("font_size", 28)
	rows.add_child(header)
	tabs = HBoxContainer.new()
	rows.add_child(tabs)
	var columns: HBoxContainer = HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 32)
	rows.add_child(columns)
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size.x = 620
	scroll.follow_focus = true
	columns.add_child(scroll)
	list = VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(list)
	var side: VBoxContainer = VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(side)
	detail = Label.new()
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side.add_child(detail)
	actions = HBoxContainer.new()
	side.add_child(actions)
	var done: Button = Button.new()
	done.text = "Back"
	done.pressed.connect(close)
	rows.add_child(done)
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			refresh()
			focus_first())
	build()
	refresh()
	focus_first()


func close() -> void:
	ProgressionService.save_profile()
	hide()
	closed.emit()


## Subclasses add their tabs here.
func build() -> void:
	pass


## Subclasses redraw header, list and detail here.
func refresh() -> void:
	pass


func focus_first() -> void:
	for child: Node in list.get_children():
		if child is Button and not child.is_queued_for_deletion():
			(child as Button).grab_focus()
			return


func clear(box: Container) -> void:
	for child: Node in box.get_children():
		box.remove_child(child)
		child.queue_free()


func button(box: Container, text: String, pressed: Callable) -> Button:
	var made: Button = Button.new()
	made.text = text
	made.alignment = HORIZONTAL_ALIGNMENT_LEFT
	made.pressed.connect(pressed)
	box.add_child(made)
	return made


## Redraws without losing the player's place in the list.
func redraw() -> void:
	var focused: Control = get_viewport().gui_get_focus_owner()
	var index: int = -1 if focused == null or focused.get_parent() != list \
			else focused.get_index()
	refresh()
	if index >= 0 and index < list.get_child_count():
		(list.get_child(index) as Control).grab_focus()
	elif focused == null or not is_instance_valid(focused) or not focused.is_inside_tree():
		focus_first()
