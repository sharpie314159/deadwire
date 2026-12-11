class_name GameIcons
extends RefCounted
## Finds the rendered icon for an implant or a skill node by id. Icons are made by
## tools/icons/build_icons.tscn into assets/ui/icons/; an id with no icon returns null and
## the screens fall back to text, so new data never breaks a menu.

const CYBERWARE: String = "res://assets/ui/icons/cyberware/%s.png"
const SKILLS: String = "res://assets/ui/icons/skills/%s.png"


static func implant(id: StringName) -> Texture2D:
	return _find(CYBERWARE % id)


static func skill(id: StringName) -> Texture2D:
	return _find(SKILLS % id)


## A texture rect that fills its parent, for an icon laid over a button.
static func overlay(texture: Texture2D, parent: Control, inset: float = 0.0) -> TextureRect:
	var made: TextureRect = TextureRect.new()
	made.texture = texture
	made.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	made.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	made.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Icons are 256 px and shown far smaller; mipmaps keep the thin lines from shimmering.
	made.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	made.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE,
			int(inset))
	parent.add_child(made)
	return made


static func _find(path: String) -> Texture2D:
	return load(path) as Texture2D if ResourceLoader.exists(path) else null
