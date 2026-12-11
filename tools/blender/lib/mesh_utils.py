"""Primitive builders and mesh clean-up."""
import bmesh
import bpy
from mathutils import Matrix


def reset_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def make_box(name, size, base_at_origin=True):
    """Flat-shaded box with its origin at the base centre."""
    mesh = bpy.data.meshes.new(name)
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    if base_at_origin:
        bmesh.ops.translate(bm, vec=(0.0, 0.0, size[2] / 2.0), verts=bm.verts)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    flat_shade(obj)
    return obj


def join(name, parts):
    """Merges boxes into one object with a single material, so it is one draw call."""
    # A glowing part moves the whole mesh to the emissive material (black elsewhere).
    glowing = [m for p in parts for m in p.data.materials if m.name.endswith("_emissive")]
    material = glowing[0] if glowing else parts[0].data.materials[0]
    for part in parts:
        part.data.materials[0] = material
    bpy.ops.object.select_all(action="DESELECT")
    for part in parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    parts[0].name = name
    apply_transforms(parts[0])
    return parts[0]


def flat_shade(obj):
    for polygon in obj.data.polygons:
        polygon.use_smooth = False


def apply_transforms(obj):
    obj.data.transform(obj.matrix_basis)
    obj.matrix_basis = Matrix.Identity(4)


def triangle_count(obj):
    depsgraph = bpy.context.evaluated_depsgraph_get()
    evaluated = obj.evaluated_get(depsgraph)
    mesh = evaluated.to_mesh()
    mesh.calc_loop_triangles()
    count = len(mesh.loop_triangles)
    evaluated.to_mesh_clear()
    return count


def make_lod(obj, level, ratio):
    """Decimated copy named <Name>_LOD<level>; the exporter applies the modifier."""
    copy = obj.copy()
    copy.data = obj.data.copy()
    copy.name = f"{obj.name}_LOD{level}"
    bpy.context.scene.collection.objects.link(copy)
    modifier = copy.modifiers.new("decimate", "DECIMATE")
    modifier.ratio = ratio
    return copy
