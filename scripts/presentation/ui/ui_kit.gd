class_name UiKit
extends RefCounted
## Builders for the pieces every menu screen repeats, so screens stay short and alike.


static func label(text: String, variation: StringName = &"", parent: Node = null) -> Label:
	var made: Label = Label.new()
	made.text = text
	made.theme_type_variation = variation
	if parent != null:
		parent.add_child(made)
	return made


static func panel(variation: StringName, parent: Node = null) -> PanelContainer:
	var made: PanelContainer = PanelContainer.new()
	made.theme_type_variation = variation
	if parent != null:
		parent.add_child(made)
	return made


static func vbox(parent: Node = null, separation: int = 8) -> VBoxContainer:
	var made: VBoxContainer = VBoxContainer.new()
	made.add_theme_constant_override(&"separation", separation)
	if parent != null:
		parent.add_child(made)
	return made


static func hbox(parent: Node = null, separation: int = 8) -> HBoxContainer:
	var made: HBoxContainer = HBoxContainer.new()
	made.add_theme_constant_override(&"separation", separation)
	if parent != null:
		parent.add_child(made)
	return made


## A neon panel opened by a filled cyan title strip, as on the concept side panels.
## Returns the box to fill.
static func titled_panel(title: String, parent: Node, variation: StringName = &"NeonPanel"
		) -> VBoxContainer:
	var frame: PanelContainer = panel(variation, parent)
	var rows: VBoxContainer = vbox(frame, 10)
	var strip: PanelContainer = panel(&"StripPanel", rows)
	strip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	strip.custom_minimum_size.x = 220.0
	label(title.to_upper(), &"StripLabel", strip)
	PanelDecor.attach(frame, strip, "SYS.%03X" % (hash(title) & 0xFFF))
	return rows


## "// OPTICS        1 / 1": the heading above a group of sockets or a list.
static func section(title: String, parent: Node, count: String = "") -> HBoxContainer:
	var row: HBoxContainer = hbox(parent)
	label("// " + title.to_upper(), &"SectionLabel", row)
	var spacer: Control = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	if not count.is_empty():
		label(count, &"SectionLabel", row)
	return row


## One key hint for a footer: a boxed key and what it does.
static func key_hint(key: String, action: String, parent: Node) -> void:
	var row: HBoxContainer = hbox(parent, 8)
	var box: PanelContainer = panel(&"InsetPanel", row)
	box.add_theme_stylebox_override(&"panel", NeonTheme.frame(NeonTheme.INSET,
			NeonTheme.CYAN_DIM, 1, 4))
	label(key, &"HintLabel", box)
	label(action.to_upper(), &"HintLabel", row)


## Name on the left, value on the right.
static func pair(title: String, value: String, parent: Node,
		value_variation: StringName = &"ValueLabel") -> Label:
	var row: HBoxContainer = hbox(parent)
	var name_label: Label = label(title, &"", row)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return label(value, value_variation, row)


## Makes buttons in `box` a radio set and lights the one at `index`.
static func light_tab(box: Container, index: int) -> void:
	var i: int = 0
	for child: Node in box.get_children():
		var tab: Button = child as Button
		if tab == null:
			continue
		tab.toggle_mode = true
		tab.set_pressed_no_signal(i == index)
		i += 1
