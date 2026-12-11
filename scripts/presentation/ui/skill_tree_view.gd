class_name SkillTreeView
extends Control
## One branch of the skill tree as octagon nodes joined by circuit lines, laid out from
## each node's `requires`, so new nodes in data appear without code changes.

## Pressed and focused nodes, by id.
signal node_pressed(id: StringName)
signal node_focused(id: StringName)

enum State { LOCKED, OPEN, UNLOCKED, EQUIPPED }

const NODE_SIZE: float = 104.0
## How bright a node's icon is in each state: locked, open, unlocked, equipped.
const ICON_SHADE: Array[Color] = [Color(0.35, 0.38, 0.45, 0.8), Color(0.7, 0.72, 0.8, 1.0),
		Color(1, 1, 1, 1), Color(1.15, 1.15, 1.15, 1)]

var tint: Color = NeonTheme.CYAN

var _nodes: Array[SkillNodeData] = []
var _states: Dictionary[StringName, State] = {}
var _buttons: Dictionary[StringName, Button] = {}
var _spots: Dictionary[StringName, Vector2] = {}


func _ready() -> void:
	resized.connect(_place)


## Rebuilds the view for `nodes` (one branch), with each node's state.
func show_branch(nodes: Array[SkillNodeData], states: Dictionary[StringName, State],
		color: Color) -> void:
	_nodes = nodes
	_states = states
	tint = color
	for button: Button in _buttons.values():
		remove_child(button)
		button.queue_free()
	_buttons.clear()
	for node: SkillNodeData in _nodes:
		var made: Button = Button.new()
		made.custom_minimum_size = Vector2(NODE_SIZE, NODE_SIZE)
		made.size = made.custom_minimum_size
		var state: State = _states.get(node.id, State.LOCKED)
		var art: Texture2D = GameIcons.skill(node.id)
		if art == null:
			made.text = node.display_name
			made.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			made.clip_text = true
			made.add_theme_font_size_override(&"font_size", 14)
		else:
			made.tooltip_text = node.display_name
			var picture: TextureRect = GameIcons.overlay(art, made)
			picture.modulate = ICON_SHADE[state]
			var holder: CenterContainer = CenterContainer.new()
			holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
			holder.position = Vector2(-50.0, NODE_SIZE + 4.0)
			holder.size = Vector2(NODE_SIZE + 100.0, 22.0)
			made.add_child(holder)
			var caption: Label = UiKit.label(node.display_name, &"HintLabel", holder)
			# A dark tab behind the name so connector lines don't run through it.
			var tab: StyleBoxFlat = StyleBoxFlat.new()
			tab.bg_color = Color(NeonTheme.DEEP, 0.92)
			tab.content_margin_left = 6.0
			tab.content_margin_right = 6.0
			caption.add_theme_stylebox_override(&"normal", tab)
			caption.add_theme_color_override(&"font_color", Color.WHITE if state ==
					State.EQUIPPED else NeonTheme.TEXT if state == State.UNLOCKED
					else NeonTheme.MUTED)
		_style(made, state, art != null)
		made.pressed.connect(node_pressed.emit.bind(node.id))
		made.focus_entered.connect(node_focused.emit.bind(node.id))
		add_child(made)
		_buttons[node.id] = made
	_place()


## The button for a node, to give it focus.
func button_for(id: StringName) -> Button:
	return _buttons.get(id)


func first_button() -> Button:
	return null if _nodes.is_empty() else _buttons.get(_nodes[0].id)


func _style(button: Button, state: State, pictured: bool = false) -> void:
	var edge: Color = tint
	var fill: Color = Color(NeonTheme.INSET, 0.95)
	var text: Color = NeonTheme.TEXT
	var glow: float = 0.0
	match state:
		State.LOCKED:
			edge = NeonTheme.LOCKED
			text = NeonTheme.LOCKED
		State.OPEN:
			edge = Color(tint, 0.55)
			text = NeonTheme.MUTED
		State.UNLOCKED:
			glow = 0.25
		State.EQUIPPED:
			fill = Color(tint, 0.3)
			text = Color.WHITE
			glow = 0.55
	if pictured:
		# The icon carries its own plate; the node only rings it to show its state.
		fill = Color(0, 0, 0, 0)
		edge = Color(edge, 0.0 if state == State.LOCKED or state == State.OPEN else 0.9)
	var normal: StyleBoxFlat = NeonTheme.octagon(fill, edge, NODE_SIZE, 3, glow)
	if pictured:
		for side: Side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
			normal.set_expand_margin(side, 6.0)
	var hover: StyleBoxFlat = NeonTheme.octagon(Color(tint, 0.18), tint, NODE_SIZE, 3, 0.5)
	var focus: StyleBoxFlat = NeonTheme.octagon(Color(0, 0, 0, 0), Color.WHITE, NODE_SIZE, 2)
	if pictured:
		hover.bg_color = Color(0, 0, 0, 0)
		for side: Side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
			hover.set_expand_margin(side, 6.0)
	for side: Side in [SIDE_LEFT, SIDE_RIGHT, SIDE_TOP, SIDE_BOTTOM]:
		focus.set_expand_margin(side, 10.0 if pictured else 5.0)
	for key: StringName in [&"normal", &"disabled"]:
		button.add_theme_stylebox_override(key, normal)
	for key: StringName in [&"hover", &"pressed", &"hover_pressed"]:
		button.add_theme_stylebox_override(key, hover)
	button.add_theme_stylebox_override(&"focus", focus)
	for key: StringName in [&"font_color", &"font_focus_color"]:
		button.add_theme_color_override(key, text)
	if state == State.LOCKED:
		var lock: NeonIcon = NeonIcon.make(NeonIcon.Kind.LOCK, NeonTheme.LOCKED, 18.0)
		lock.position = Vector2(NODE_SIZE * 0.5 - 9.0, 8.0)
		button.add_child(lock)
	elif state == State.EQUIPPED:
		var tick: NeonIcon = NeonIcon.make(NeonIcon.Kind.CHECK, Color.WHITE, 18.0)
		tick.position = Vector2(NODE_SIZE * 0.5 - 9.0, 6.0)
		button.add_child(tick)


## Depth from `requires`; leaves spread evenly and parents sit over their children.
func _place() -> void:
	_spots.clear()
	if _nodes.is_empty():
		queue_redraw()
		return
	var children: Dictionary[StringName, Array] = {}
	var roots: Array[StringName] = []
	var known: Dictionary[StringName, bool] = {}
	for node: SkillNodeData in _nodes:
		known[node.id] = true
	for node: SkillNodeData in _nodes:
		if node.requires.is_empty() or not known.has(node.requires):
			roots.append(node.id)
		else:
			if not children.has(node.requires):
				children[node.requires] = []
			children[node.requires].append(node.id)
	var columns: Dictionary[StringName, float] = {}
	var depths: Dictionary[StringName, int] = {}
	var next_leaf: Array[float] = [0.0]
	for root: StringName in roots:
		_lay_out(root, 0, children, columns, depths, next_leaf)
	var leaves: float = maxf(next_leaf[0], 1.0)
	var deepest: int = 0
	for depth: int in depths.values():
		deepest = maxi(deepest, depth)
	var step_x: float = size.x / leaves
	var step_y: float = minf((size.y - NODE_SIZE) / maxf(deepest, 1.0), NODE_SIZE * 1.6)
	var top: float = (size.y - step_y * deepest - NODE_SIZE) * 0.5
	for id: StringName in columns:
		var centre: Vector2 = Vector2(step_x * (columns[id] + 0.5),
				top + NODE_SIZE * 0.5 + step_y * depths[id])
		_spots[id] = centre
		var button: Button = _buttons[id]
		button.position = centre - button.size * 0.5
	queue_redraw()


func _lay_out(id: StringName, depth: int, children: Dictionary[StringName, Array],
		columns: Dictionary[StringName, float], depths: Dictionary[StringName, int],
		next_leaf: Array[float]) -> void:
	depths[id] = depth
	var kids: Array = children.get(id, [])
	if kids.is_empty():
		columns[id] = next_leaf[0]
		next_leaf[0] += 1.0
		return
	var total: float = 0.0
	for kid: StringName in kids:
		_lay_out(kid, depth + 1, children, columns, depths, next_leaf)
		total += columns[kid]
	columns[id] = total / kids.size()


func _draw() -> void:
	for node: SkillNodeData in _nodes:
		if not _spots.has(node.id) or not _spots.has(node.requires):
			continue
		var from: Vector2 = _spots[node.requires] + Vector2(0.0, NODE_SIZE * 0.5)
		var to: Vector2 = _spots[node.id] - Vector2(0.0, NODE_SIZE * 0.5)
		var mid: float = (from.y + to.y) * 0.5
		var state: State = _states.get(node.id, State.LOCKED)
		var color: Color = Color(NeonTheme.LOCKED, 0.8) if state == State.LOCKED \
				else (tint if state >= State.UNLOCKED else Color(tint, 0.45))
		var path: PackedVector2Array = [from, Vector2(from.x, mid), Vector2(to.x, mid), to]
		if state >= State.UNLOCKED:
			draw_polyline(path, Color(tint, 0.18), 8.0)
		draw_polyline(path, color, 2.5)
		draw_circle(from, 4.0, color)
