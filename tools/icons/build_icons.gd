extends Node
## Renders the cyberware and skill icons to assets/ui/icons/ (256 px PNGs).
## Run: godot --path . res://tools/icons/build_icons.tscn [-- --sheet <png>]
## Needs a renderer (not --headless). Each icon is drawn at 1024 px: a plate, the glyph
## layer with a hot core on every stroke, then two bloom passes, and is scaled down 4x.

const OUT_SIZE: int = 256
const CYBERWARE_DIR: String = "res://data/cyberware"
const SKILLS_DIR: String = "res://data/skills"
const OUT_CYBERWARE: String = "res://assets/ui/icons/cyberware"
const OUT_SKILLS: String = "res://assets/ui/icons/skills"
const PREMUL: Shader = preload("res://tools/icons/icon_premul.gdshader")

## Colour of each cyberware slot; hack programs use HACK.
const SLOT_COLOURS: Dictionary[StringName, Color] = {
	&"neural": Color("ff2d8f"), &"cortex": Color("a77bff"), &"optics": Color("ffbd3d"),
	&"core": Color("ff5468"), &"frame": Color("ffbd3d"), &"arms": Color("1ee8f2"),
	&"hands": Color("ff2d8f"), &"skin": Color("5dffa0"), &"legs": Color("1ee8f2"),
}
const HACK: Color = Color("1ee8f2")
## Must match SkillPanel.COLOURS.
const BRANCH_COLOURS: Dictionary[StringName, Color] = {
	&"runner": Color("1ee8f2"), &"marksman": Color("ff2d8f"), &"survivor": Color("a77bff"),
	&"tinkerer": Color("ffbd3d"), &"seeker": Color("5dffa0"),
}

var _glyph_view: SubViewport
var _final_view: SubViewport
var _painter: IconPainter
var _plate: IconPlate
var _rendered: Array[Image] = []


func _ready() -> void:
	_build_rig()
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	var sheet: String = ""
	var at: int = arguments.find("--sheet")
	if at >= 0 and at + 1 < arguments.size():
		sheet = arguments[at + 1]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_CYBERWARE))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_SKILLS))
	var missing: PackedStringArray = []
	for data: CyberwareData in _load_all(CYBERWARE_DIR):
		var colour: Color = HACK if String(data.id).begins_with("hack_") \
				else SLOT_COLOURS.get(data.slot, HACK)
		var drawn: bool = await _render(IconPlate.Shape.CUT, colour, data.id,
				func(p: IconPainter) -> bool: return CyberwareGlyphs.draw(data.id, p),
				func(p: IconPainter) -> void: _cyberware_marks(p, data))
		if not drawn:
			missing.append(String(data.id))
		_save(OUT_CYBERWARE.path_join(String(data.id) + ".png"))
	for data: SkillNodeData in _load_all(SKILLS_DIR):
		var colour: Color = BRANCH_COLOURS.get(data.branch, HACK)
		var drawn: bool = await _render(IconPlate.Shape.OCTAGON, colour, data.id,
				func(p: IconPainter) -> bool: return SkillGlyphs.draw(data.id, p),
				func(p: IconPainter) -> void: _skill_marks(p, data))
		if not drawn:
			missing.append(String(data.id))
		_save(OUT_SKILLS.path_join(String(data.id) + ".png"))
	if not missing.is_empty():
		push_warning("No glyph for: " + ", ".join(missing))
	if not sheet.is_empty():
		_save_sheet(sheet)
	print("ICONS OK: %d" % _rendered.size())
	get_tree().quit()


func _build_rig() -> void:
	_glyph_view = _viewport()
	add_child(_glyph_view)
	_painter = IconPainter.new()
	_glyph_view.add_child(_painter)
	_final_view = _viewport()
	add_child(_final_view)
	_plate = IconPlate.new()
	_final_view.add_child(_plate)
	# Wide soft bloom, tight bloom, then the sharp layer.
	for settings: Vector3 in [Vector3(56.0, 0.9, 0.25), Vector3(16.0, 0.8, 0.35),
			Vector3(0.0, 1.0, 1.0)]:
		var layer: TextureRect = TextureRect.new()
		layer.texture = _glyph_view.get_texture()
		layer.size = Vector2(IconPainter.SIZE, IconPainter.SIZE)
		var paint: ShaderMaterial = ShaderMaterial.new()
		paint.shader = PREMUL
		paint.set_shader_parameter(&"radius", settings.x)
		paint.set_shader_parameter(&"strength", settings.y)
		paint.set_shader_parameter(&"alpha_scale", settings.z)
		layer.material = paint
		_final_view.add_child(layer)


func _viewport() -> SubViewport:
	var view: SubViewport = SubViewport.new()
	view.size = Vector2i(int(IconPainter.SIZE), int(IconPainter.SIZE))
	view.transparent_bg = true
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	return view


func _render(kind: IconPlate.Shape, colour: Color, id: StringName, glyph: Callable,
		marks: Callable) -> bool:
	var drawn: Array[bool] = [true]
	_plate.shape = kind
	_plate.color = colour
	_plate.seed_text = String(id)
	_plate.queue_redraw()
	_painter.color = colour
	_painter.accent = Color("ff2d8f") if colour == Color("1ee8f2") else Color("1ee8f2")
	_painter.job = func(p: IconPainter) -> void:
		IconPlate.rim(p, kind, colour)
		drawn[0] = glyph.call(p)
		if not drawn[0]:
			IconMotifs.chip(p, Vector2(50, 50), 50)
		marks.call(p)
	_painter.queue_redraw()
	for i: int in 4:
		await RenderingServer.frame_post_draw
	var image: Image = _final_view.get_texture().get_image()
	image.resize(OUT_SIZE, OUT_SIZE, Image.INTERPOLATE_LANCZOS)
	_unpremultiply(image)
	_rendered.append(image)
	return drawn[0]


## Small corner marks shared by all implants: active abilities.
func _cyberware_marks(p: IconPainter, data: CyberwareData) -> void:
	if data.ability != &"":
		IconMotifs.bolt(p, Vector2(0, 96), 14, p.accent, 0.6)


## Marks for skill nodes: rule unlocks, either-or choices and ranks.
func _skill_marks(p: IconPainter, data: SkillNodeData) -> void:
	if data.perk != &"":
		IconMotifs.spark(p, Vector2(50, -12), 6, p.accent)
	if data.choice_group != &"":
		# A fork: this node excludes its sibling.
		p.path(PackedVector2Array([Vector2(12, 100), Vector2(12, 92), Vector2(5, 84)]), false,
				p.accent, 1.4)
		p.line(Vector2(12, 92), Vector2(19, 84), p.accent, 1.4)
	if String(data.id).ends_with("2"):
		IconMotifs.rank(p, 2, p.accent)


func _save(path: String) -> void:
	_rendered[_rendered.size() - 1].save_png(ProjectSettings.globalize_path(path))
	# A new icon gets import settings with mipmaps, as icons are drawn far below 256 px.
	var settings: String = ProjectSettings.globalize_path(path + ".import")
	if not FileAccess.file_exists(settings):
		var file: FileAccess = FileAccess.open(settings, FileAccess.WRITE)
		file.store_string("[remap]\n\nimporter=\"texture\"\ntype=\"CompressedTexture2D\"\n\n"
				+ "[params]\n\nmipmaps/generate=true\n")


func _save_sheet(path: String) -> void:
	var columns: int = 12
	var rows: int = ceili(_rendered.size() / float(columns))
	var sheet: Image = Image.create_empty(columns * OUT_SIZE, rows * OUT_SIZE, false,
			Image.FORMAT_RGBA8)
	sheet.fill(Color("060a13"))
	for i: int in _rendered.size():
		var at: Vector2i = Vector2i(i % columns, i / columns) * OUT_SIZE
		sheet.blend_rect(_rendered[i], Rect2i(Vector2i.ZERO, Vector2i(OUT_SIZE, OUT_SIZE)), at)
	sheet.save_png(path)


static func _unpremultiply(image: Image) -> void:
	for y: int in image.get_height():
		for x: int in image.get_width():
			var c: Color = image.get_pixel(x, y)
			if c.a > 0.0 and c.a < 1.0:
				image.set_pixel(x, y, Color(minf(c.r / c.a, 1.0), minf(c.g / c.a, 1.0),
						minf(c.b / c.a, 1.0), c.a))


static func _load_all(folder: String) -> Array[Resource]:
	var found: Array[Resource] = []
	var files: PackedStringArray = ResourceLoader.list_directory(folder)
	var sorted: Array[String] = []
	for file: String in files:
		if file.ends_with(".tres"):
			sorted.append(file)
	sorted.sort()
	for file: String in sorted:
		found.append(load(folder.path_join(file)))
	return found
