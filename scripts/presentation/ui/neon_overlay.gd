class_name NeonOverlay
extends ColorRect
## Screen-wide finish laid over a menu: faint scanlines, a slow bright sweep and a dark
## vignette (assets/shaders/ui_crt.gdshader). It takes no input and only tints.

const SHADER: Shader = preload("res://assets/shaders/ui_crt.gdshader")


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	color = Color.WHITE
	var paint: ShaderMaterial = ShaderMaterial.new()
	paint.shader = SHADER
	material = paint


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
