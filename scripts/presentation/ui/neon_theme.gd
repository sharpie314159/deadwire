class_name NeonTheme
extends RefCounted
## The game's one UI Theme: dark navy panels, cyan and magenta neon edges, cut corners.
## Built in code so every colour and size lives here. main.gd installs it into Godot's
## default theme at boot, so every Control inherits it, including those under a
## CanvasLayer or plain Node, where a theme set on a parent would stop. Screens pick looks by type variation name
## (`theme_type_variation`), never by overriding colours one at a time.

const DEEP: Color = Color("060a13")
const PANEL: Color = Color(0.043, 0.075, 0.13, 0.94)
const PANEL_HI: Color = Color("12203a")
const INSET: Color = Color(0.02, 0.035, 0.07, 0.9)
const CYAN: Color = Color("1ee8f2")
const CYAN_DIM: Color = Color("12707e")
const CYAN_FAINT: Color = Color(0.12, 0.91, 0.95, 0.12)
const MAGENTA: Color = Color("ff2d8f")
const MAGENTA_DIM: Color = Color("7a1747")
const VIOLET: Color = Color("a77bff")
const AMBER: Color = Color("ffbd3d")
const TEXT: Color = Color("dcf6ff")
const MUTED: Color = Color("7d97ad")
const LOCKED: Color = Color("47566a")
const GOOD: Color = Color("5dffa0")
const BAD: Color = Color("ff5468")

const FONT_SIZE: int = 21
## Chakra Petch (SIL OFL 1.1, see assets/fonts/CREDITS.md).
const BODY_FONT: FontFile = preload("res://assets/fonts/chakra_petch/chakra_petch_regular.ttf")
const STRONG_FONT: FontFile = preload(
		"res://assets/fonts/chakra_petch/chakra_petch_semibold.ttf")
const DISPLAY_FONT: FontFile = preload(
		"res://assets/fonts/chakra_petch/chakra_petch_bold_italic.ttf")
const CUT: int = 10

static var _made: Theme
static var _installed: bool = false


## Makes the neon look the default for every Control in the game. Safe to call twice.
static func install() -> void:
	if not _installed:
		ThemeDB.get_default_theme().merge_with(get_theme())
		_installed = true


## The shared Theme, built once.
static func get_theme() -> Theme:
	if _made == null:
		_made = _build()
	return _made


## Italic heavy face for the wordmark, screen titles and big numbers.
static func display_font() -> Font:
	return get_theme().get_font(&"font", &"TitleLabel")


## A box with two cut corners (top left, bottom right), the look of every frame.
static func frame(fill: Color, edge: Color, width: int = 2, cut: int = CUT,
		glow: float = 0.0) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(width)
	box.corner_detail = 1
	box.corner_radius_top_left = cut
	box.corner_radius_bottom_right = cut
	box.anti_aliasing = true
	box.content_margin_left = 14.0
	box.content_margin_right = 14.0
	box.content_margin_top = 8.0
	box.content_margin_bottom = 8.0
	if glow > 0.0:
		box.shadow_color = Color(edge, glow)
		box.shadow_size = 8
	return box


## An eight-sided node for the skill tree, `size` across.
static func octagon(fill: Color, edge: Color, size: float, width: int = 3,
		glow: float = 0.0) -> StyleBoxFlat:
	var box: StyleBoxFlat = frame(fill, edge, width, 0, glow)
	box.set_corner_radius_all(int(size * 0.29))
	box.set_content_margin_all(4.0)
	return box


static func _build() -> Theme:
	var theme: Theme = Theme.new()
	var body: FontVariation = FontVariation.new()
	body.base_font = BODY_FONT
	body.spacing_glyph = 1
	var strong: FontVariation = FontVariation.new()
	strong.base_font = STRONG_FONT
	strong.spacing_glyph = 1
	var display: FontVariation = FontVariation.new()
	display.base_font = DISPLAY_FONT
	display.spacing_glyph = 2
	theme.default_font = body
	theme.default_font_size = FONT_SIZE

	_labels(theme, display, strong)
	_buttons(theme, strong)
	_panels(theme)
	_inputs(theme, strong)
	_ranges(theme)
	_tabs(theme, strong)
	return theme


static func _labels(theme: Theme, display: Font, strong: Font) -> void:
	theme.set_color(&"font_color", &"Label", TEXT)
	theme.set_color(&"font_shadow_color", &"Label", Color(0, 0, 0, 0))
	for entry: Array in [
			[&"TitleLabel", display, 56, MAGENTA], [&"ScreenTitle", display, 34, CYAN],
			[&"HeroLabel", display, 46, TEXT], [&"BigValue", display, 40, AMBER],
			[&"SectionLabel", strong, 19, CYAN], [&"StripLabel", strong, 18, DEEP],
			[&"ValueLabel", strong, 20, AMBER], [&"MagentaLabel", strong, 20, MAGENTA],
			[&"MutedLabel", null, 17, MUTED], [&"HintLabel", strong, 15, MUTED]]:
		var type: StringName = entry[0]
		theme.set_type_variation(type, &"Label")
		if entry[1] != null:
			theme.set_font(&"font", type, entry[1] as Font)
		theme.set_font_size(&"font_size", type, entry[2] as int)
		theme.set_color(&"font_color", type, entry[3] as Color)
	theme.set_constant(&"outline_size", &"TitleLabel", 0)
	theme.set_color(&"font_shadow_color", &"TitleLabel", Color(MAGENTA, 0.45))
	theme.set_constant(&"shadow_offset_x", &"TitleLabel", 0)
	theme.set_constant(&"shadow_offset_y", &"TitleLabel", 0)
	theme.set_constant(&"shadow_outline_size", &"TitleLabel", 10)
	theme.set_color(&"font_shadow_color", &"ScreenTitle", Color(CYAN, 0.35))
	theme.set_constant(&"shadow_outline_size", &"ScreenTitle", 8)
	theme.set_constant(&"shadow_offset_x", &"ScreenTitle", 0)
	theme.set_constant(&"shadow_offset_y", &"ScreenTitle", 0)
	theme.set_stylebox(&"normal", &"TooltipPanel", frame(PANEL_HI, CYAN, 1, 6))
	theme.set_color(&"font_color", &"TooltipLabel", TEXT)


## One button family: the base look, then variations that change only what differs.
static func _button_set(theme: Theme, type: StringName, normal: StyleBox, hover: StyleBox,
		pressed: StyleBox, focus: StyleBox, disabled: StyleBox) -> void:
	theme.set_stylebox(&"normal", type, normal)
	theme.set_stylebox(&"hover", type, hover)
	theme.set_stylebox(&"pressed", type, pressed)
	theme.set_stylebox(&"hover_pressed", type, pressed)
	theme.set_stylebox(&"focus", type, focus)
	theme.set_stylebox(&"disabled", type, disabled)


static func _focus_ring(color: Color, cut: int = CUT) -> StyleBoxFlat:
	var ring: StyleBoxFlat = frame(Color(0, 0, 0, 0), color, 2, cut)
	ring.expand_margin_left = 3.0
	ring.expand_margin_right = 3.0
	ring.expand_margin_top = 3.0
	ring.expand_margin_bottom = 3.0
	return ring


static func _buttons(theme: Theme, strong: Font) -> void:
	_button_set(theme, &"Button",
			frame(PANEL, CYAN_DIM, 2), frame(PANEL_HI, CYAN, 2, CUT, 0.35),
			frame(Color(CYAN, 0.85), CYAN, 2, CUT, 0.5), _focus_ring(MAGENTA),
			frame(Color(PANEL, 0.6), Color(LOCKED, 0.6), 2))
	theme.set_font(&"font", &"Button", strong)
	theme.set_color(&"font_color", &"Button", TEXT)
	theme.set_color(&"font_hover_color", &"Button", Color.WHITE)
	theme.set_color(&"font_focus_color", &"Button", Color.WHITE)
	theme.set_color(&"font_pressed_color", &"Button", DEEP)
	theme.set_color(&"font_hover_pressed_color", &"Button", DEEP)
	theme.set_color(&"font_disabled_color", &"Button", LOCKED)
	theme.set_constant(&"h_separation", &"Button", 10)

	theme.set_type_variation(&"AccentButton", &"Button")
	_button_set(theme, &"AccentButton",
			frame(Color(MAGENTA_DIM, 0.35), MAGENTA, 2), frame(Color(MAGENTA_DIM, 0.6), MAGENTA, 2, CUT, 0.5),
			frame(MAGENTA, MAGENTA, 2, CUT, 0.6), _focus_ring(CYAN),
			frame(Color(PANEL, 0.6), Color(LOCKED, 0.6), 2))
	theme.set_color(&"font_color", &"AccentButton", Color("ffd6ea"))
	theme.set_font_size(&"font_size", &"AccentButton", 24)

	# Big left-aligned entries of the title menu.
	theme.set_type_variation(&"TitleMenuButton", &"Button")
	var menu_normal: StyleBoxFlat = frame(Color(PANEL, 0.55), Color(CYAN_DIM, 0.0), 0)
	menu_normal.border_width_left = 3
	menu_normal.border_color = Color(CYAN_DIM, 0.7)
	menu_normal.content_margin_left = 26.0
	var menu_hover: StyleBoxFlat = frame(Color(CYAN, 0.14), CYAN, 0, CUT, 0.0)
	menu_hover.border_width_left = 6
	menu_hover.content_margin_left = 34.0
	var menu_focus: StyleBoxFlat = frame(Color(MAGENTA, 0.12), MAGENTA, 0, CUT, 0.0)
	menu_focus.border_width_left = 6
	menu_focus.border_width_bottom = 2
	menu_focus.content_margin_left = 34.0
	_button_set(theme, &"TitleMenuButton", menu_normal, menu_hover, menu_hover, menu_focus, menu_normal)
	theme.set_font_size(&"font_size", &"TitleMenuButton", 30)
	theme.set_color(&"font_pressed_color", &"TitleMenuButton", CYAN)
	theme.set_color(&"font_hover_pressed_color", &"TitleMenuButton", CYAN)

	# Rows of a list: quiet until focused, then a bright left edge.
	theme.set_type_variation(&"RowButton", &"Button")
	var row: StyleBoxFlat = frame(Color(PANEL_HI, 0.55), Color(CYAN_DIM, 0.35), 1, 6)
	row.content_margin_top = 10.0
	row.content_margin_bottom = 10.0
	var row_hover: StyleBoxFlat = frame(Color(CYAN, 0.1), CYAN, 1, 6)
	row_hover.border_width_left = 4
	row_hover.content_margin_top = 10.0
	row_hover.content_margin_bottom = 10.0
	var row_pressed: StyleBoxFlat = frame(Color(CYAN, 0.22), CYAN, 1, 6)
	row_pressed.border_width_left = 4
	var row_focus: StyleBoxFlat = _focus_ring(MAGENTA, 6)
	row_focus.border_width_left = 4
	_button_set(theme, &"RowButton", row, row_hover, row_pressed, row_focus, row)
	theme.set_color(&"font_pressed_color", &"RowButton", TEXT)
	theme.set_color(&"font_hover_pressed_color", &"RowButton", TEXT)
	theme.set_font_size(&"font_size", &"RowButton", 19)

	# Square tiles: implant sockets, gunsmith parts.
	theme.set_type_variation(&"TileButton", &"Button")
	_button_set(theme, &"TileButton",
			frame(INSET, Color(CYAN_DIM, 0.8), 2, 8), frame(PANEL_HI, CYAN, 2, 8, 0.35),
			frame(Color(CYAN, 0.18), CYAN, 3, 8, 0.5), _focus_ring(MAGENTA, 8),
			frame(Color(INSET, 0.5), Color(LOCKED, 0.5), 2, 8))
	theme.set_color(&"font_pressed_color", &"TileButton", Color.WHITE)
	theme.set_color(&"font_hover_pressed_color", &"TileButton", Color.WHITE)
	theme.set_font_size(&"font_size", &"TileButton", 16)

	# A chosen tile: magenta, like the equipped part in the concepts.
	theme.set_type_variation(&"ChosenTile", &"TileButton")
	_button_set(theme, &"ChosenTile",
			frame(Color(MAGENTA_DIM, 0.35), MAGENTA, 3, 8, 0.35),
			frame(Color(MAGENTA_DIM, 0.55), MAGENTA, 3, 8, 0.5),
			frame(Color(MAGENTA_DIM, 0.7), MAGENTA, 3, 8, 0.6), _focus_ring(CYAN, 8),
			frame(Color(MAGENTA_DIM, 0.2), MAGENTA_DIM, 2, 8))


static func _panels(theme: Theme) -> void:
	theme.set_stylebox(&"panel", &"PanelContainer", frame(PANEL, Color(CYAN, 0.75), 2, 14))
	theme.set_stylebox(&"panel", &"Panel", frame(PANEL, Color(CYAN, 0.75), 2, 14))
	theme.set_type_variation(&"NeonPanel", &"PanelContainer")
	var neon: StyleBoxFlat = frame(PANEL, Color(CYAN, 0.8), 2, 16, 0.18)
	neon.set_content_margin_all(18.0)
	theme.set_stylebox(&"panel", &"NeonPanel", neon)
	theme.set_type_variation(&"MagentaPanel", &"PanelContainer")
	var hot: StyleBoxFlat = frame(Color(0.09, 0.03, 0.08, 0.92), MAGENTA, 2, 14, 0.2)
	hot.set_content_margin_all(16.0)
	theme.set_stylebox(&"panel", &"MagentaPanel", hot)
	theme.set_type_variation(&"InsetPanel", &"PanelContainer")
	var inset: StyleBoxFlat = frame(INSET, Color(CYAN_DIM, 0.6), 1, 8)
	inset.set_content_margin_all(12.0)
	theme.set_stylebox(&"panel", &"InsetPanel", inset)
	# The filled title strip on top of a panel ("// AUGMENT SYS").
	theme.set_type_variation(&"StripPanel", &"PanelContainer")
	var strip: StyleBoxFlat = frame(CYAN, CYAN, 0, 8)
	strip.corner_radius_top_left = 0
	strip.corner_radius_top_right = 12
	strip.corner_radius_bottom_right = 0
	strip.content_margin_top = 3.0
	strip.content_margin_bottom = 3.0
	theme.set_stylebox(&"panel", &"StripPanel", strip)
	theme.set_type_variation(&"BarPanel", &"PanelContainer")
	var bar: StyleBoxFlat = StyleBoxFlat.new()
	bar.bg_color = Color(DEEP, 0.92)
	bar.border_color = Color(CYAN, 0.55)
	bar.border_width_bottom = 2
	bar.content_margin_left = 28.0
	bar.content_margin_right = 28.0
	bar.content_margin_top = 10.0
	bar.content_margin_bottom = 10.0
	theme.set_stylebox(&"panel", &"BarPanel", bar)
	theme.set_type_variation(&"FooterPanel", &"PanelContainer")
	var foot: StyleBoxFlat = bar.duplicate() as StyleBoxFlat
	foot.border_width_bottom = 0
	foot.border_width_top = 1
	theme.set_stylebox(&"panel", &"FooterPanel", foot)
	var popup: StyleBoxFlat = frame(Color(PANEL_HI, 0.98), CYAN, 2, 8)
	popup.set_content_margin_all(6.0)
	theme.set_stylebox(&"panel", &"PopupMenu", popup)
	theme.set_stylebox(&"panel", &"PopupPanel", popup)
	var hover: StyleBoxFlat = frame(Color(CYAN, 0.2), Color(CYAN, 0.0), 0, 4)
	theme.set_stylebox(&"hover", &"PopupMenu", hover)
	theme.set_color(&"font_color", &"PopupMenu", TEXT)
	theme.set_color(&"font_hover_color", &"PopupMenu", Color.WHITE)
	theme.set_color(&"font_disabled_color", &"PopupMenu", LOCKED)
	theme.set_color(&"font_separator_color", &"PopupMenu", CYAN)
	theme.set_constant(&"v_separation", &"PopupMenu", 10)
	var separator: StyleBoxLine = StyleBoxLine.new()
	separator.color = Color(CYAN, 0.35)
	separator.thickness = 1
	theme.set_stylebox(&"separator", &"HSeparator", separator)
	theme.set_constant(&"separation", &"HSeparator", 12)


static func _inputs(theme: Theme, strong: Font) -> void:
	_button_set(theme, &"OptionButton",
			frame(INSET, CYAN_DIM, 2, 8), frame(PANEL_HI, CYAN, 2, 8, 0.3),
			frame(PANEL_HI, CYAN, 2, 8), _focus_ring(MAGENTA, 8),
			frame(Color(INSET, 0.5), Color(LOCKED, 0.5), 2, 8))
	theme.set_icon(&"arrow", &"OptionButton", _chevron(CYAN))
	theme.set_color(&"font_pressed_color", &"OptionButton", TEXT)
	theme.set_color(&"font_hover_pressed_color", &"OptionButton", TEXT)
	theme.set_font(&"font", &"OptionButton", strong)
	var edit: StyleBoxFlat = frame(INSET, CYAN_DIM, 2, 8)
	theme.set_stylebox(&"normal", &"LineEdit", edit)
	theme.set_stylebox(&"focus", &"LineEdit", _focus_ring(MAGENTA, 8))
	theme.set_stylebox(&"read_only", &"LineEdit", edit)
	theme.set_color(&"font_color", &"LineEdit", TEXT)
	theme.set_color(&"font_placeholder_color", &"LineEdit", MUTED)
	theme.set_color(&"caret_color", &"LineEdit", CYAN)
	theme.set_color(&"selection_color", &"LineEdit", Color(CYAN, 0.35))
	# CheckButton: a pill switch, cyan when on.
	var empty: StyleBoxEmpty = StyleBoxEmpty.new()
	empty.set_content_margin_all(4.0)
	for state: StringName in [&"normal", &"hover", &"pressed", &"hover_pressed", &"disabled"]:
		theme.set_stylebox(state, &"CheckButton", empty)
		theme.set_stylebox(state, &"CheckBox", empty)
	theme.set_stylebox(&"focus", &"CheckButton", _focus_ring(MAGENTA, 6))
	theme.set_stylebox(&"focus", &"CheckBox", _focus_ring(MAGENTA, 6))
	theme.set_icon(&"checked", &"CheckButton", _switch(true))
	theme.set_icon(&"unchecked", &"CheckButton", _switch(false))
	theme.set_icon(&"checked_disabled", &"CheckButton", _switch(true))
	theme.set_icon(&"unchecked_disabled", &"CheckButton", _switch(false))
	theme.set_icon(&"checked", &"CheckBox", _box(true))
	theme.set_icon(&"unchecked", &"CheckBox", _box(false))
	for type: StringName in [&"CheckButton", &"CheckBox"]:
		theme.set_color(&"font_color", type, TEXT)
		theme.set_color(&"font_pressed_color", type, CYAN)
		theme.set_color(&"font_hover_pressed_color", type, CYAN)
		theme.set_color(&"font_hover_color", type, Color.WHITE)
		theme.set_color(&"font_focus_color", type, Color.WHITE)


static func _ranges(theme: Theme) -> void:
	var track: StyleBoxFlat = StyleBoxFlat.new()
	track.bg_color = Color(CYAN_DIM, 0.35)
	track.content_margin_top = 3.0
	track.content_margin_bottom = 3.0
	var fill: StyleBoxFlat = StyleBoxFlat.new()
	fill.bg_color = CYAN
	fill.content_margin_top = 3.0
	fill.content_margin_bottom = 3.0
	fill.shadow_color = Color(CYAN, 0.4)
	fill.shadow_size = 4
	theme.set_stylebox(&"slider", &"HSlider", track)
	theme.set_stylebox(&"grabber_area", &"HSlider", fill)
	theme.set_stylebox(&"grabber_area_highlight", &"HSlider", fill)
	theme.set_icon(&"grabber", &"HSlider", _diamond(CYAN))
	theme.set_icon(&"grabber_highlight", &"HSlider", _diamond(MAGENTA))
	theme.set_icon(&"grabber_disabled", &"HSlider", _diamond(LOCKED))
	var bar_back: StyleBoxFlat = frame(INSET, Color(CYAN_DIM, 0.6), 1, 4)
	bar_back.set_content_margin_all(0.0)
	var bar_fill: StyleBoxFlat = frame(CYAN, CYAN, 0, 4)
	bar_fill.set_content_margin_all(0.0)
	theme.set_stylebox(&"background", &"ProgressBar", bar_back)
	theme.set_stylebox(&"fill", &"ProgressBar", bar_fill)
	theme.set_color(&"font_color", &"ProgressBar", TEXT)
	theme.set_type_variation(&"MagentaBar", &"ProgressBar")
	theme.set_stylebox(&"fill", &"MagentaBar", frame(MAGENTA, MAGENTA, 0, 4))
	theme.set_type_variation(&"ThinBar", &"ProgressBar")
	var thin_back: StyleBoxFlat = StyleBoxFlat.new()
	thin_back.bg_color = Color(CYAN_DIM, 0.3)
	var thin_fill: StyleBoxFlat = StyleBoxFlat.new()
	thin_fill.bg_color = CYAN
	theme.set_stylebox(&"background", &"ThinBar", thin_back)
	theme.set_stylebox(&"fill", &"ThinBar", thin_fill)
	var scroll: StyleBoxFlat = StyleBoxFlat.new()
	scroll.bg_color = Color(CYAN_DIM, 0.15)
	scroll.content_margin_left = 3.0
	scroll.content_margin_right = 3.0
	var grab: StyleBoxFlat = StyleBoxFlat.new()
	grab.bg_color = Color(CYAN, 0.6)
	var grab_hi: StyleBoxFlat = StyleBoxFlat.new()
	grab_hi.bg_color = CYAN
	for type: StringName in [&"VScrollBar", &"HScrollBar"]:
		theme.set_stylebox(&"scroll", type, scroll)
		theme.set_stylebox(&"grabber", type, grab)
		theme.set_stylebox(&"grabber_highlight", type, grab_hi)
		theme.set_stylebox(&"grabber_pressed", type, grab_hi)


static func _tabs(theme: Theme, strong: Font) -> void:
	# Slanted tabs, as in the Gunsmith concept: filled cyan when chosen.
	theme.set_type_variation(&"TabButton", &"Button")
	var idle: StyleBoxFlat = StyleBoxFlat.new()
	idle.bg_color = Color(PANEL_HI, 0.0)
	idle.skew = Vector2(0.25, 0.0)
	idle.content_margin_left = 22.0
	idle.content_margin_right = 22.0
	idle.content_margin_top = 8.0
	idle.content_margin_bottom = 8.0
	var lit: StyleBoxFlat = idle.duplicate() as StyleBoxFlat
	lit.bg_color = Color(CYAN, 0.14)
	lit.border_color = CYAN
	lit.border_width_bottom = 2
	var chosen: StyleBoxFlat = idle.duplicate() as StyleBoxFlat
	chosen.bg_color = CYAN
	chosen.shadow_color = Color(CYAN, 0.4)
	chosen.shadow_size = 8
	var ring: StyleBoxFlat = idle.duplicate() as StyleBoxFlat
	ring.bg_color = Color(0, 0, 0, 0)
	ring.border_color = MAGENTA
	ring.set_border_width_all(2)
	ring.draw_center = false
	_button_set(theme, &"TabButton", idle, lit, chosen, ring, idle)
	theme.set_color(&"font_color", &"TabButton", MUTED)
	theme.set_color(&"font_hover_color", &"TabButton", CYAN)
	theme.set_color(&"font_focus_color", &"TabButton", TEXT)
	theme.set_color(&"font_pressed_color", &"TabButton", DEEP)
	theme.set_color(&"font_hover_pressed_color", &"TabButton", DEEP)
	theme.set_font_size(&"font_size", &"TabButton", 19)

	var tab_idle: StyleBoxFlat = idle.duplicate() as StyleBoxFlat
	var tab_lit: StyleBoxFlat = lit.duplicate() as StyleBoxFlat
	var tab_chosen: StyleBoxFlat = chosen.duplicate() as StyleBoxFlat
	theme.set_stylebox(&"tab_unselected", &"TabContainer", tab_idle)
	theme.set_stylebox(&"tab_hovered", &"TabContainer", tab_lit)
	theme.set_stylebox(&"tab_selected", &"TabContainer", tab_chosen)
	theme.set_stylebox(&"tab_disabled", &"TabContainer", tab_idle)
	theme.set_stylebox(&"tab_focus", &"TabContainer", ring)
	var tab_panel: StyleBoxFlat = frame(PANEL, Color(CYAN, 0.7), 2, 14)
	tab_panel.set_content_margin_all(22.0)
	theme.set_stylebox(&"panel", &"TabContainer", tab_panel)
	theme.set_stylebox(&"tabbar_background", &"TabContainer", StyleBoxEmpty.new())
	theme.set_font(&"font", &"TabContainer", strong)
	theme.set_font_size(&"font_size", &"TabContainer", 19)
	theme.set_color(&"font_unselected_color", &"TabContainer", MUTED)
	theme.set_color(&"font_hovered_color", &"TabContainer", CYAN)
	theme.set_color(&"font_selected_color", &"TabContainer", DEEP)
	theme.set_constant(&"side_margin", &"TabContainer", 10)
	for key: StringName in [&"tab_unselected", &"tab_hovered", &"tab_selected", &"tab_focus"]:
		theme.set_stylebox(key, &"TabBar", theme.get_stylebox(key, &"TabContainer"))
	theme.set_color(&"font_unselected_color", &"TabBar", MUTED)
	theme.set_color(&"font_hovered_color", &"TabBar", CYAN)
	theme.set_color(&"font_selected_color", &"TabBar", DEEP)


# ---- small generated icons -----------------------------------------------------------

static func _canvas(width: int, height: int) -> Image:
	var image: Image = Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	return image


## Fills every pixel whose centre passes `inside`, with a soft edge from supersampling.
static func _paint(image: Image, color: Color, inside: Callable) -> void:
	for y: int in image.get_height():
		for x: int in image.get_width():
			var hits: int = 0
			for sample: Vector2 in [Vector2(0.25, 0.25), Vector2(0.75, 0.25),
					Vector2(0.25, 0.75), Vector2(0.75, 0.75)]:
				if inside.call(Vector2(x, y) + sample):
					hits += 1
			if hits > 0:
				var under: Color = image.get_pixel(x, y)
				image.set_pixel(x, y, under.blend(Color(color, color.a * hits / 4.0)))


static func _diamond(color: Color) -> ImageTexture:
	var image: Image = _canvas(22, 22)
	_paint(image, Color(color, 0.3), func(p: Vector2) -> bool:
		return absf(p.x - 11.0) + absf(p.y - 11.0) <= 10.5)
	_paint(image, color, func(p: Vector2) -> bool:
		return absf(p.x - 11.0) + absf(p.y - 11.0) <= 7.0)
	return ImageTexture.create_from_image(image)


static func _chevron(color: Color) -> ImageTexture:
	var image: Image = _canvas(16, 12)
	_paint(image, color, func(p: Vector2) -> bool:
		var d: float = absf(p.x - 8.0)
		return p.y >= 2.0 + d * 0.75 and p.y <= 5.5 + d * 0.75 and d <= 7.0)
	return ImageTexture.create_from_image(image)


static func _switch(on: bool) -> ImageTexture:
	var image: Image = _canvas(52, 26)
	var edge: Color = CYAN if on else CYAN_DIM
	_paint(image, Color(CYAN, 0.25) if on else INSET, func(p: Vector2) -> bool:
		return p.x > 2.0 and p.x < 50.0 and p.y > 3.0 and p.y < 23.0)
	_paint(image, edge, func(p: Vector2) -> bool:
		var inside: bool = p.x > 2.0 and p.x < 50.0 and p.y > 3.0 and p.y < 23.0
		var core: bool = p.x > 4.0 and p.x < 48.0 and p.y > 5.0 and p.y < 21.0
		return inside and not core)
	var knob: float = 37.0 if on else 15.0
	_paint(image, CYAN if on else MUTED, func(p: Vector2) -> bool:
		return absf(p.x - knob) <= 8.0 and absf(p.y - 13.0) <= 6.0)
	return ImageTexture.create_from_image(image)


static func _box(on: bool) -> ImageTexture:
	var image: Image = _canvas(24, 24)
	_paint(image, CYAN if on else CYAN_DIM, func(p: Vector2) -> bool:
		var outer: bool = p.x > 2.0 and p.x < 22.0 and p.y > 2.0 and p.y < 22.0
		var inner: bool = p.x > 4.0 and p.x < 20.0 and p.y > 4.0 and p.y < 20.0
		return outer and not inner)
	if on:
		_paint(image, CYAN, func(p: Vector2) -> bool:
			return p.x > 7.0 and p.x < 17.0 and p.y > 7.0 and p.y < 17.0)
	return ImageTexture.create_from_image(image)
