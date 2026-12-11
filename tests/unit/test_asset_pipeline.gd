extends GutTest
## Guards the Blender -> Godot contract: scale, origin, forward axis, shared material.

const CUBE: PackedScene = preload("res://assets/models/props/prop_test_cube.glb")
const MATERIAL: String = "res://assets/materials/mat_palette_emissive.tres"
# Must match tools/blender/lib/palette.py.
const WHITE: String = "ffffff"
const NEON_CYAN: String = "18e6ff"

var _mesh: Mesh


func before_each() -> void:
	var root: Node = add_child_autofree(CUBE.instantiate())
	_mesh = (root.find_child("TestCube") as MeshInstance3D).mesh


func test_is_one_metre_with_origin_at_base() -> void:
	var bounds: AABB = _mesh.get_aabb()
	assert_almost_eq(bounds.position, Vector3(-0.5, 0.0, -0.5), Vector3.ONE * 0.001)
	assert_almost_eq(bounds.size, Vector3.ONE, Vector3.ONE * 0.001)


func test_uses_shared_material() -> void:
	assert_eq(_mesh.surface_get_material(0).resource_path, MATERIAL)


func test_front_faces_godot_forward() -> void:
	assert_eq(_colour_of_face(Vector3.FORWARD), WHITE)


func test_top_swatch() -> void:
	assert_eq(_colour_of_face(Vector3.UP), NEON_CYAN)


func test_only_glowing_swatches_emit() -> void:
	var material: StandardMaterial3D = _mesh.surface_get_material(0) as StandardMaterial3D
	assert_true(material.emission_enabled)
	var glow: Image = material.emission_texture.get_image()
	assert_gt(_sample(glow, Vector3.UP).get_luminance(), 0.2)
	assert_eq(_sample(glow, Vector3.FORWARD).to_html(false), "000000")


func _colour_of_face(direction: Vector3) -> String:
	var material: StandardMaterial3D = _mesh.surface_get_material(0) as StandardMaterial3D
	return _sample(material.albedo_texture.get_image(), direction).to_html(false)


func _sample(image: Image, direction: Vector3) -> Color:
	var arrays: Array = _mesh.surface_get_arrays(0)
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	for i: int in normals.size():
		if normals[i].dot(direction) > 0.9:
			return image.get_pixelv(Vector2i(uvs[i] * Vector2(image.get_size())))
	fail_test("No face points %s" % direction)
	return Color.MAGENTA
