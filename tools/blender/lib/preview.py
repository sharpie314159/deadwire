"""3/4-view PNG of the built asset, for visual checks."""
import math

import bpy
from mathutils import Vector

from . import palette


def render_preview(name, target=(0.0, 0.0, 0.5), distance=3.5):
    scene = bpy.context.scene
    camera = bpy.data.objects.new("PreviewCamera", bpy.data.cameras.new("PreviewCamera"))
    scene.collection.objects.link(camera)
    # Viewed from +Y, the side that faces forward in Godot.
    direction = Vector((0.6, 1.0, 0.6)).normalized()
    camera.location = Vector(target) + direction * distance
    camera.rotation_euler = (-direction).to_track_quat("-Z", "Y").to_euler()
    camera.data.angle = math.radians(35.0)
    scene.camera = camera
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.color_type = "TEXTURE"
    scene.view_settings.view_transform = "Standard"
    scene.render.resolution_x = scene.render.resolution_y = 512
    scene.render.filepath = str(palette.ROOT / "tools" / "blender" / "previews" / f"{name}.png")
    bpy.ops.render.render(write_still=True)
