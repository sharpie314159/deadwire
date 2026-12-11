"""First-person arms: the Courier's coat sleeves and chrome cyber hands.

Two objects, each with its origin where the hand holds. The game places them on a weapon.
The right hand is closed on a grip; the left cups a handguard or magazine from below.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from mathutils import Matrix, Vector  # noqa: E402

from lib import export, mesh_utils, preview  # noqa: E402
from lib.gunsmith import assemble, box, rod  # noqa: E402


def forearm(wrist, elbow):
    """Chrome wrist, a cyan trim ring and the coat sleeve back to the elbow."""
    wrist, elbow = Vector(wrist), Vector(elbow)
    step = lambda t: wrist.lerp(elbow, t)
    return [
        rod("worn_steel", step(0.0), step(0.3), 0.027, 6),
        rod("neon_cyan", step(0.16), step(0.19), 0.029, 6),
        rod("dark_steel", step(0.3), step(0.36), 0.037, 6),
        rod("cloth_grey", step(0.36), step(1.0), 0.043, 6),
        rod("polymer_black", step(0.36), step(0.42), 0.047, 6),
    ]


def right_hand():
    # Wraps a grip 0.034 wide running up and down through the origin.
    parts = [box("chrome", (0.02, 0.058, 0.075), (0.03, -0.014, -0.012)),
             box("dark_steel", (0.012, 0.03, 0.05), (0.041, -0.014, -0.01))]
    for i, z in enumerate((0.0, -0.022, -0.044)):
        parts.append(box("chrome" if i % 2 == 0 else "worn_steel", (0.052, 0.016, 0.019), (0.006, 0.024, z)))
        parts.append(box("worn_steel", (0.016, 0.034, 0.019), (-0.024, 0.006, z)))
    parts += [
        box("chrome", (0.018, 0.045, 0.016), (-0.026, 0.0, 0.022)),  # thumb
        box("chrome", (0.014, 0.05, 0.014), (0.022, 0.012, 0.024)),  # trigger finger, along the frame
    ]
    return parts + forearm((0.032, -0.05, -0.03), (0.17, -0.33, -0.17))


def left_hand():
    # Cups something about 0.05 wide from underneath.
    parts = [box("chrome", (0.07, 0.07, 0.022), (-0.004, 0.0, -0.036)),
             box("dark_steel", (0.044, 0.044, 0.01), (-0.004, 0.0, -0.05))]
    for y in (-0.022, 0.0, 0.022):
        parts.append(box("worn_steel", (0.016, 0.018, 0.045), (0.038, y, -0.012)))
        parts.append(box("chrome", (0.016, 0.018, 0.016), (0.033, y, 0.018)))
    parts.append(box("chrome", (0.016, 0.042, 0.02), (-0.042, 0.006, -0.016)))  # thumb
    return parts + forearm((-0.03, -0.035, -0.05), (-0.2, -0.28, -0.22))


def build():
    mesh_utils.reset_scene()
    right = assemble("ArmRight", right_hand())
    left = assemble("ArmLeft", left_hand())
    export.export_glb("player", "fp_arms", [right, left], "fp_arms")
    right.data.transform(Matrix.Translation((0.09, 0, 0)))
    left.data.transform(Matrix.Translation((-0.09, 0, 0)))
    preview.render_preview("player_fp_arms", target=(0.0, -0.1, -0.06), distance=0.9)


build()
