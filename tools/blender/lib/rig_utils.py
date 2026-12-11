"""Armatures, rigid skinning and procedural animation."""
import math

import bpy
from mathutils import Euler, Vector

from . import mesh_utils


def build_armature(bones):
    """`bones` is a list of (name, parent or None, head, tail), parents first."""
    data = bpy.data.armatures.new("Armature")
    armature = bpy.data.objects.new("Armature", data)
    bpy.context.scene.collection.objects.link(armature)
    bpy.context.view_layer.objects.active = armature
    armature.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    for name, parent, head, tail in bones:
        bone = data.edit_bones.new(name)
        bone.head, bone.tail = head, tail
        if parent:
            bone.parent = data.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    return armature


def skin(armature, name, parts):
    """Joins (bone, object) pairs into one mesh, each part fully on its own bone."""
    for bone, part in parts:
        mesh_utils.apply_transforms(part)
        group = part.vertex_groups.new(name=bone)
        group.add([v.index for v in part.data.vertices], 1.0, "REPLACE")
    mesh = mesh_utils.join(name, [part for _, part in parts])
    mesh.data.name = name
    mesh.parent = armature
    modifier = mesh.modifiers.new("Armature", "ARMATURE")
    modifier.object = armature
    return mesh


def pose(armature, rotations, offsets):
    """Rotations are degrees (x, y, z) about the armature's axes, relative to the parent.
    +x tips something that hangs down forward (+Y), and something upright backward."""
    for bone in armature.pose.bones:
        rest = bone.bone.matrix_local.to_3x3()
        turn = Euler([math.radians(a) for a in rotations.get(bone.name, (0, 0, 0))])
        bone.rotation_mode = "QUATERNION"
        bone.rotation_quaternion = (rest.inverted() @ turn.to_matrix() @ rest).to_quaternion()
        bone.location = rest.inverted() @ Vector(offsets.get(bone.name, (0, 0, 0)))


def animate(armature, animations, fps=30):
    """`animations` maps a name to [(frame, rotations, offsets)]. One NLA track each."""
    data = armature.animation_data_create()
    for name, keys in animations.items():
        action = bpy.data.actions.new(name)
        data.action = action
        previous = {}
        for frame, rotations, offsets in keys:
            pose(armature, rotations, offsets)
            for bone in armature.pose.bones:
                # Keep quaternions on one side, or the exporter takes the long way round.
                if bone.name in previous:
                    bone.rotation_quaternion.make_compatible(previous[bone.name])
                previous[bone.name] = bone.rotation_quaternion.copy()
                bone.keyframe_insert("rotation_quaternion", frame=frame)
                bone.keyframe_insert("location", frame=frame)
        slot = data.action_slot
        data.action = None
        track = data.nla_tracks.new()
        track.name = name
        strip = track.strips.new(name, 0, action)
        strip.action_slot = slot
        track.mute = True
    for track in data.nla_tracks:
        track.mute = False
    bpy.context.scene.render.fps = fps
    pose(armature, {}, {})
