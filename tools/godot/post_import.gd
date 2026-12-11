@tool
extends EditorScenePostImport
## Replaces the exported palette material with the shared one on every imported model.

const SHARED: Dictionary = {
	"mat_palette": "res://assets/materials/mat_palette.tres",
	"mat_palette_emissive": "res://assets/materials/mat_palette_emissive.tres",
}


## Where each hand-made level of detail takes over, in metres.
const LOD_ENDS: Array[float] = [14.0, 30.0, 0.0]


func _post_import(scene: Node) -> Object:
	_apply(scene)
	return scene


func _apply(node: Node) -> void:
	var animator := node as AnimationPlayer
	if animator != null:
		_prepare_animations(animator)
	var instance := node as MeshInstance3D
	if instance != null:
		_set_range(instance)
	if instance != null and instance.mesh != null:
		for surface: int in instance.mesh.get_surface_count():
			var current: Material = instance.mesh.surface_get_material(surface)
			if current != null and SHARED.has(current.resource_name):
				var path: String = SHARED[current.resource_name]
				instance.mesh.surface_set_material(surface, load(path) as Material)
	for child: Node in node.get_children():
		_apply(child)


## Gaits loop. Bones lose their scale tracks, so a severed (zero-scaled) bone stays gone.
func _prepare_animations(animator: AnimationPlayer) -> void:
	for animation_name: StringName in animator.get_animation_list():
		var animation: Animation = animator.get_animation(animation_name)
		if str(animation_name) in ["idle", "walk", "jog", "run", "crawl", "tear_plank"]:
			animation.loop_mode = Animation.LOOP_LINEAR
		for track: int in range(animation.get_track_count() - 1, -1, -1):
			if animation.track_get_type(track) == Animation.TYPE_SCALE_3D \
					and animation.track_get_path(track).get_subname_count() > 0:
				animation.remove_track(track)


func _set_range(instance: MeshInstance3D) -> void:
	var name_text: String = String(instance.name)
	if not instance.get_parent() is Skeleton3D or "_cap_" in name_text \
			or name_text.begins_with("Plate"):
		return
	var level: int = 0
	if name_text.ends_with("_LOD1"):
		level = 1
	elif name_text.ends_with("_LOD2"):
		level = 2
	instance.visibility_range_begin = 0.0 if level == 0 else LOD_ENDS[level - 1]
	instance.visibility_range_end = LOD_ENDS[level]
