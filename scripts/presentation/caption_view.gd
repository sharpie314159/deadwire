class_name CaptionView
extends Label
## Captions for sounds that carry information, with the direction they came from.

const SECONDS: float = 2.0

var _left: float = 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top = -200.0
	offset_bottom = -170.0
	horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_font_size_override("font_size", 22)
	Events.sounded.connect(show_caption)
	Events.round_started.connect(
			func(_n: int) -> void: show_caption("A horn sounds", Vector3.INF))
	hide()


## `at` of INF means it is everywhere.
func show_caption(sound: String, at: Vector3) -> void:
	if not Settings.captions:
		return
	text = "[%s%s]" % [sound, "" if at == Vector3.INF else ", %s" % direction(at)]
	_left = SECONDS
	show()


func direction(at: Vector3) -> String:
	var camera: Camera3D = get_viewport().get_camera_3d()
	if camera == null:
		return "nearby"
	var local: Vector3 = camera.global_transform.affine_inverse() * at
	if absf(local.x) < absf(local.z):
		return "ahead" if local.z < 0.0 else "behind"
	return "right" if local.x > 0.0 else "left"


func _process(delta: float) -> void:
	_left -= delta
	if _left <= 0.0:
		hide()
