class_name ProgressPanel
extends Control
## Shared frame for the Aerie's menu screens: a top bar with the wordmark, screen title,
## tabs and currency chips; a body (by default a scrolling list and a detail pane); and a
## footer with key hints and Back. Subclasses that need their own layout fill `body`
## through `custom_body()`. Every control takes gamepad focus.

signal closed

var header: Label
var list: VBoxContainer
var detail: Label
var actions: HBoxContainer
var tabs: HBoxContainer
## Currency and counters on the right of the top bar.
var stats: HBoxContainer
## Everything between the top bar and the footer.
var body: MarginContainer
## Title above the list and above the detail pane.
var list_title: Label
var detail_title: Label
var hints: HBoxContainer
var back_button: Button

var _columns: HBoxContainer
var _rows: VBoxContainer
var _intro: Tween


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(NeonBackdrop.new())
	var rows: VBoxContainer = UiKit.vbox(self, 0)
	rows.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_rows = rows
	_top_bar(rows)
	body = MarginContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	for side: String in ["left", "right"]:
		body.add_theme_constant_override("margin_" + side, 36)
	body.add_theme_constant_override(&"margin_top", 24)
	body.add_theme_constant_override(&"margin_bottom", 20)
	rows.add_child(body)
	_columns = UiKit.hbox(body, 28)
	var left: VBoxContainer = UiKit.titled_panel("Index", _columns)
	(left.get_parent() as Control).custom_minimum_size.x = 720
	list_title = (left.get_child(0) as Control).get_child(0) as Label
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.follow_focus = true
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left.add_child(scroll)
	list = UiKit.vbox(scroll, 6)
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var side_box: VBoxContainer = UiKit.titled_panel("Detail", _columns)
	(side_box.get_parent() as Control).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_title = (side_box.get_child(0) as Control).get_child(0) as Label
	detail = Label.new()
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.size_flags_vertical = Control.SIZE_EXPAND_FILL
	side_box.add_child(detail)
	actions = UiKit.hbox(side_box, 12)
	_footer(rows)
	add_child(NeonFocus.new())
	add_child(NeonOverlay.new())
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			refresh()
			focus_first()
			play_intro())
	build()
	refresh()
	focus_first()
	play_intro()


## Fades the screen in and lifts its content into place.
func play_intro() -> void:
	if _intro != null:
		_intro.kill()
	_rows.modulate.a = 0.0
	_rows.position.y = 18.0
	_intro = create_tween().set_parallel().set_ease(Tween.EASE_OUT) \
			.set_trans(Tween.TRANS_CUBIC)
	_intro.tween_property(_rows, ^"modulate:a", 1.0, 0.22)
	_intro.tween_property(_rows, ^"position:y", 0.0, 0.28)


## Back on Esc or the gamepad's cancel button, also on the title screen where no game
## root is listening for pause.
func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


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


## Swaps the default list and detail columns for a layout of the subclass's own.
func custom_body() -> Control:
	_columns.hide()
	var holder: Control = Control.new()
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_child(holder)
	return holder


## Shows counters on the right of the top bar: pairs of [title, value].
func set_stats(pairs: Array) -> void:
	clear(stats)
	for entry: Array in pairs:
		var chip: HBoxContainer = UiKit.hbox(stats, 6)
		UiKit.label(str(entry[0]).to_upper(), &"MutedLabel", chip)
		UiKit.label(str(entry[1]), &"ValueLabel", chip)


func focus_first() -> void:
	for child: Node in list.get_children():
		if child is Button and not child.is_queued_for_deletion():
			(child as Button).grab_focus()
			return
	if not list.is_visible_in_tree():
		_focus_any(body)


func clear(box: Container) -> void:
	for child: Node in box.get_children():
		box.remove_child(child)
		child.queue_free()


func button(box: Container, text: String, pressed: Callable) -> Button:
	var made: Button = Button.new()
	made.text = text
	if box == tabs:
		made.theme_type_variation = &"TabButton"
	elif box == list:
		made.theme_type_variation = &"RowButton"
		made.alignment = HORIZONTAL_ALIGNMENT_LEFT
	made.pressed.connect(pressed)
	box.add_child(made)
	return made


## A list row with a progress bar under its text.
func progress_row(box: Container, text: String, value: int, goal: int,
		pressed: Callable) -> Button:
	var row: Button = button(box, text, pressed)
	row.custom_minimum_size.y = 58.0
	row.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
	var stylebox: StyleBoxFlat = row.get_theme_stylebox(&"normal").duplicate() as StyleBoxFlat
	stylebox.content_margin_bottom = 22.0
	row.add_theme_stylebox_override(&"normal", stylebox)
	var count: Label = UiKit.label("%d / %d" % [mini(value, goal), goal], &"ValueLabel", row)
	count.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	count.offset_left = -160.0
	count.offset_right = -16.0
	count.offset_top = 8.0
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var bar: ProgressBar = ProgressBar.new()
	bar.theme_type_variation = &"ThinBar"
	bar.show_percentage = false
	bar.max_value = maxi(goal, 1)
	bar.value = mini(value, goal)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_left = 14.0
	bar.offset_right = -14.0
	bar.offset_top = -16.0
	bar.offset_bottom = -10.0
	row.add_child(bar)
	return row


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


func _focus_any(node: Node) -> bool:
	for child: Node in node.get_children():
		var control: Control = child as Control
		if control == null or not control.is_visible_in_tree():
			continue
		if control.focus_mode == Control.FOCUS_ALL and control is BaseButton:
			control.grab_focus()
			return true
		if _focus_any(control):
			return true
	return false


func _top_bar(rows: VBoxContainer) -> void:
	var bar: PanelContainer = UiKit.panel(&"BarPanel", rows)
	var line: HBoxContainer = UiKit.hbox(bar, 22)
	var mark: Label = UiKit.label("DEADWIRE", &"TitleLabel", line)
	mark.add_theme_font_size_override(&"font_size", 34)
	var year: Label = UiKit.label("2088", &"MagentaLabel", line)
	year.add_theme_font_size_override(&"font_size", 14)
	year.size_flags_vertical = Control.SIZE_SHRINK_END
	var divider: VSeparator = VSeparator.new()
	line.add_child(divider)
	header = UiKit.label("", &"ScreenTitle", line)
	tabs = UiKit.hbox(line, 4)
	tabs.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(spacer)
	stats = UiKit.hbox(line, 26)


func _footer(rows: VBoxContainer) -> void:
	var foot: PanelContainer = UiKit.panel(&"FooterPanel", rows)
	var line: HBoxContainer = UiKit.hbox(foot, 26)
	hints = UiKit.hbox(line, 26)
	UiKit.key_hint("ENTER", "Select", hints)
	UiKit.key_hint("ESC", "Back", hints)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(spacer)
	back_button = Button.new()
	back_button.text = "BACK"
	back_button.custom_minimum_size.x = 220.0
	back_button.theme_type_variation = &"AccentButton"
	back_button.pressed.connect(close)
	line.add_child(back_button)
