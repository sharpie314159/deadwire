"""Validated GLB export. Any broken rule raises, and nothing is written."""
import re

import bpy

from . import mesh_utils, palette

# Triangle limits per LOD, from docs/ART_PIPELINE.md.
BUDGETS = {
    "enemy": (1500, 600, 200),
    "player_body": (2500, 1000),
    "fp_arms": (2000,),
    "weapon_view": (1800,),
    "weapon_world": (600,),
    "prop_large": (1200, 400),
    "prop_small": (300,),
    "modular": (200,),
    "chunk": (150,),
    "attachment": (300,),
    "skin": (400,),
    "charm": (150,),
    "implant": (300,),
}
# Folder under assets/models/ where it is not just the category plus "s".
FOLDERS = {"enemy": "enemies", "gore": "gore", "modular": "modular", "player_body": "players"}
NAME = re.compile(r"^[A-Z][A-Za-z0-9]*(_cap_[A-Za-z_]+)?(_LOD[12])?(-col|-convcol|-colonly)?$")


def validate(objects, budget):
    errors = []
    limits = BUDGETS[budget]
    for obj in objects:
        if obj.type == "EMPTY":
            # Attachment sockets, docs/ART_PIPELINE.md 8.1.
            if not obj.name.startswith(("socket_", "aim_point")):
                errors.append(f"{obj.name}: empty is not a socket")
            continue
        if obj.type == "ARMATURE":
            if obj.name != "Armature":
                errors.append(f"{obj.name}: armature must be named 'Armature'")
            continue
        if not NAME.match(obj.name):
            errors.append(f"{obj.name}: invalid object name")
        if any(abs(s - 1.0) > 1e-5 for s in obj.scale):
            errors.append(f"{obj.name}: unapplied scale")
        if any(abs(r) > 1e-5 for r in obj.rotation_euler):
            errors.append(f"{obj.name}: unapplied rotation")
        if obj.name.endswith("-colonly"):
            continue
        materials = [m.name if m else None for m in obj.data.materials]
        if not materials or any(m is None or not m.startswith(palette.MATERIAL_NAME) for m in materials):
            errors.append(f"{obj.name}: missing or non-palette material {materials}")
        if not obj.data.uv_layers:
            errors.append(f"{obj.name}: no UVs")
        match = re.search(r"_LOD(\d)", obj.name)
        level = int(match.group(1)) if match else 0
        if level >= len(limits):
            errors.append(f"{obj.name}: budget '{budget}' has no LOD{level}")
            continue
        # Dismemberment needs rigid weights: every vertex on exactly one bone.
        if obj.vertex_groups and any(len(v.groups) != 1 for v in obj.data.vertices):
            errors.append(f"{obj.name}: a vertex is not weighted to exactly one bone")
        triangles = mesh_utils.triangle_count(obj)
        if triangles > limits[level]:
            errors.append(f"{obj.name}: {triangles} tris exceeds {limits[level]}")
    if errors:
        raise ValueError("Export validation failed:\n  " + "\n  ".join(errors))


def export_glb(category, name, objects, budget, animation_mode="ACTIONS"):
    """Writes assets/models/<category>s/<category>_<name>.glb and returns its path."""
    validate(objects, budget)
    folder = FOLDERS.get(category, f"{category}s")
    path = palette.ROOT / "assets" / "models" / folder / f"{category}_{name}.glb"
    path.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
    bpy.ops.export_scene.gltf(
        filepath=str(path),
        export_format="GLB",
        use_selection=True,
        export_yup=True,
        export_apply=True,
        export_normals=True,
        export_tangents=False,
        export_materials="EXPORT",
        # Godot swaps in the shared material, so no copy of the texture is embedded.
        export_image_format="NONE",
        export_animations=True,
        export_animation_mode=animation_mode,
        # Keep still channels, so every animation resets every moving part.
        export_optimize_animation_size=False,
        export_optimize_animation_keep_anim_object=True,
        export_skins=True,
        export_morph=False,
        export_cameras=False,
        export_lights=False,
    )
    print(f"Exported {path.relative_to(palette.ROOT)}")
    return path
