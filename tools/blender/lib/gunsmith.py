"""Weapon-kit helpers in the Hornet's style: traced side profiles, sockets and animations.

Weapons point +Y with the origin at the grip. Profiles are (y, z) points in metres.
"""
import math

import bmesh
import bpy
from mathutils import Matrix, Vector

from . import mesh_utils, palette

REST = ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0))


def _finish(bm, swatch):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new("part")
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new("part", mesh)
    bpy.context.scene.collection.objects.link(obj)
    mesh_utils.flat_shade(obj)
    palette.assign_swatch(obj, swatch)
    return obj


def side(swatch, profile, width, x=0.0, bevel=0.0):
    """A side profile extruded across the weapon, bevelled on its silhouette edges."""
    bm = bmesh.new()
    face = bm.faces.new([bm.verts.new((x - width / 2.0, y, z)) for y, z in profile])
    extruded = bmesh.ops.extrude_face_region(bm, geom=[face])
    moved = [v for v in extruded["geom"] if isinstance(v, bmesh.types.BMVert)]
    bmesh.ops.translate(bm, vec=(width, 0.0, 0.0), verts=moved)
    if bevel:
        edges = [e for e in bm.edges if abs(e.verts[0].co.x - e.verts[1].co.x) < 1e-6]
        bmesh.ops.bevel(bm, geom=edges, offset=bevel, segments=1, affect="EDGES")
    return _finish(bm, swatch)


def inlay(swatch, profile, half_width, thickness=0.0012):
    """A thin panel, light or marking on each flank."""
    return [side(swatch, profile, thickness, flank * half_width) for flank in (-1.0, 1.0)]


def box(swatch, size, centre):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    bmesh.ops.translate(bm, vec=centre, verts=bm.verts)
    return _finish(bm, swatch)


def rod(swatch, start, end, radius, sides=8):
    """Capped low-sided cylinder between two points."""
    start, end = Vector(start), Vector(end)
    axis = end - start
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=sides, radius1=radius, radius2=radius,
                          depth=axis.length)
    bmesh.ops.rotate(bm, verts=bm.verts, matrix=axis.to_track_quat("Z", "Y").to_matrix())
    bmesh.ops.translate(bm, vec=(start + end) / 2.0, verts=bm.verts)
    return _finish(bm, swatch)


def assemble(name, parts, origin=(0.0, 0.0, 0.0)):
    obj = mesh_utils.join(name, parts)
    obj.data.transform(Matrix.Translation(-Vector(origin)))
    obj.location = origin
    obj.data.name = name
    return obj


def socket(name, location):
    empty = bpy.data.objects.new(name, None)
    empty.empty_display_size = 0.02
    empty.location = location
    bpy.context.scene.collection.objects.link(empty)
    return empty


def keys(*frames):
    """(frame, (x, y, z)[, (pitch, roll, yaw)]) with the turn defaulting to none."""
    return [(k[0], k[1], k[2] if len(k) > 2 else (0.0, 0.0, 0.0)) for k in frames]


def animate(objects, animations):
    """`animations` maps a name to (length, {object name: keys}).

    Every moving object gets a track in every animation, so each one resets all parts.
    Offsets are from rest. +pitch lifts the muzzle, +roll turns the left side up.
    """
    moving = sorted({name for _, tracks in animations.values() for name in tracks})
    rest = {name: objects[name].location.copy() for name in moving}
    for animation, (length, tracks) in animations.items():
        for name in moving:
            obj = objects[name]
            data = obj.animation_data or obj.animation_data_create()
            action = bpy.data.actions.new(f"{name}_{animation}")
            data.action = action
            for frame, move, turn in tracks.get(name, keys((0, (0, 0, 0)), (length, (0, 0, 0)))):
                obj.location = rest[name] + Vector(move)
                obj.rotation_euler = tuple(math.radians(a) for a in turn)
                obj.keyframe_insert("location", frame=frame)
                obj.keyframe_insert("rotation_euler", frame=frame)
            slot = data.action_slot
            data.action = None
            track = data.nla_tracks.new()
            track.name = animation
            strip = track.strips.new(animation, 0, action)
            strip.action_slot = slot
            track.mute = True
            obj.location = rest[name]
            obj.rotation_euler = (0.0, 0.0, 0.0)
    for name in moving:
        for track in objects[name].animation_data.nla_tracks:
            track.mute = False
    bpy.context.scene.render.fps = 30
    bpy.context.scene.frame_set(0)


def finish(name, meshes, sockets, animations, budget=1800):
    """Parents the parts to the first mesh, animates them and returns the export list."""
    total = sum(mesh_utils.triangle_count(obj) for obj in meshes)
    if total > budget:
        raise ValueError(f"{name} is {total} tris, over the {budget} budget")
    print(f"{name}: {total} tris")
    empties = [socket(key, location) for key, location in sockets.items()]
    objects = {obj.name: obj for obj in meshes + empties}
    for obj in meshes[1:] + empties:
        obj.parent = meshes[0]  # the root sits at the origin, so local space is unchanged
    animate(objects, animations)
    return meshes + empties
