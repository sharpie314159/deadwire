"""Tapered boxes: the building block for characters and chunks, in the Hornet's flat style."""
import bmesh
import bpy

from . import mesh_utils, palette


def slab(swatch, bottom, top, bevel=0.0, name="part"):
    """A box between two rectangles, each (centre x, centre y, z, width, depth)."""
    bm = bmesh.new()
    corners = []
    for cx, cy, z, width, depth in (bottom, top):
        w, d = width / 2.0, depth / 2.0
        corners.append([bm.verts.new((cx + x, cy + y, z))
                        for x, y in ((-w, -d), (w, -d), (w, d), (-w, d))])
    low, high = corners
    bm.faces.new(low)
    bm.faces.new(high)
    sides = []
    for i in range(4):
        bm.faces.new((low[i], low[(i + 1) % 4], high[(i + 1) % 4], high[i]))
        sides.append(bm.edges.get((low[i], high[i])))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    if bevel:
        # One segment on the long silhouette edges only, to catch the light.
        bmesh.ops.bevel(bm, geom=sides, offset=bevel, segments=1, affect="EDGES")
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    mesh_utils.flat_shade(obj)
    palette.assign_swatch(obj, swatch)
    return obj


def box(swatch, size, centre, name="part"):
    cx, cy, cz = centre
    return slab(swatch, (cx, cy, cz - size[2] / 2.0, size[0], size[1]),
                (cx, cy, cz + size[2] / 2.0, size[0], size[1]), name=name)
