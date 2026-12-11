"""The Scuttler: a low, fast quadruped on cyber legs that comes in packs (design doc 7).

Faces +Y, feet at the origin. A gaunt torso slung between four bent chrome legs, with a
single wide visor so it reads at a glance. Rigid weights, three LODs.
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from lib import export, mesh_utils, preview, rig_utils  # noqa: E402
from lib.shapes import box, slab  # noqa: E402

# name: (x sign, y of the shoulder)
LEGS = {"fl": (-1.0, 0.22), "fr": (1.0, 0.22), "bl": (-1.0, -0.24), "br": (1.0, -0.24)}


def skeleton():
    bones = [
        ("root", None, (0, 0, 0), (0, 0, 0.1)),
        ("body", "root", (0, -0.2, 0.45), (0, 0.2, 0.47)),
        ("head", "body", (0, 0.3, 0.5), (0, 0.55, 0.52)),
    ]
    for name, (x, y) in LEGS.items():
        knee = (x * 0.36, y * 1.25, 0.46)
        bones += [
            (f"upper_{name}", "body", (x * 0.14, y, 0.45), knee),
            (f"lower_{name}", f"upper_{name}", knee, (x * 0.42, y * 1.35, 0.02)),
        ]
    return bones


def strut(swatch, start, end, thick, thin, bevel=0.0):
    """A tapered limb segment from one joint to the next."""
    (x0, y0, z0), (x1, y1, z1) = start, end
    low, high = ((x0, y0, z0), thick), ((x1, y1, z1), thin)
    if z1 < z0:
        low, high = ((x1, y1, z1), thin), ((x0, y0, z0), thick)
    return slab(swatch, (low[0][0], low[0][1], low[0][2], low[1], low[1]),
                (high[0][0], high[0][1], high[0][2], high[1], high[1]), bevel)


def body(level):
    near, mid = level == 0, level <= 1
    bevel = 0.02 if near else 0.0
    parts = [
        ("body", slab("cloth_grey", (0, -0.02, 0.36, 0.26, 0.55), (0, -0.04, 0.58, 0.2, 0.44), bevel)),
        ("head", slab("sickly_skin", (0, 0.4, 0.4, 0.2, 0.24), (0, 0.38, 0.6, 0.18, 0.2), bevel)),
        ("head", box("vein_cyan", (0.15, 0.012, 0.035), (0, 0.525, 0.52))),
    ]
    if mid:
        parts += [
            ("head", box("polymer_black", (0.12, 0.03, 0.045), (0, 0.51, 0.43))),
            ("body", box("dark_steel", (0.09, 0.4, 0.05), (0, -0.06, 0.61))),
            ("body", box("neon_magenta", (0.016, 0.28, 0.012), (0, -0.06, 0.64))),
        ]
    if near:
        parts += [
            ("head", box("bone", (0.1, 0.014, 0.016), (0, 0.518, 0.45))),
            ("body", box("rust", (0.28, 0.09, 0.1), (0, -0.22, 0.45))),
            ("body", box("wire_copper", (0.018, 0.34, 0.018), (-0.12, -0.05, 0.57))),
            ("body", box("wire_copper", (0.018, 0.3, 0.018), (0.12, 0.0, 0.55))),
        ]
        for y in (-0.16, -0.04, 0.08):
            parts.append(("body", box("bruised_skin", (0.05, 0.045, 0.05), (0, y, 0.65))))
    for name, (x, y) in LEGS.items():
        hip, knee = (x * 0.14, y, 0.45), (x * 0.36, y * 1.25, 0.46)
        foot = (x * 0.42, y * 1.35, 0.02)
        parts += [(f"upper_{name}", strut("dark_steel", hip, knee, 0.085, 0.06, bevel * 0.5)),
                  (f"lower_{name}", strut("chrome", knee, foot, 0.07, 0.03, bevel * 0.5))]
        if mid:
            parts.append((f"lower_{name}", box("polymer_black", (0.06, 0.09, 0.03),
                                               (foot[0], foot[1] + 0.02, 0.015))))
        if near:
            parts.append((f"upper_{name}", box("neon_cyan", (0.045, 0.045, 0.045), knee)))
    return parts


def pose(legs=None, lift=None, bob=0.0, tip=0.0, head=0.0, forward=0.0, roll=0.0):
    """`legs` swings each leg fore and aft in degrees; `lift` raises it."""
    legs, lift = legs or {}, lift or {}
    rotations = {"body": (tip, roll, 0), "head": (head, 0, 0)}
    for name, (x, _) in LEGS.items():
        # Yaw about the shoulder swings a leg that sticks out sideways.
        rotations[f"upper_{name}"] = (0, -x * lift.get(name, 0.0), x * legs.get(name, 0.0))
        rotations[f"lower_{name}"] = (0, x * lift.get(name, 0.0) * 0.8, 0)
    return rotations, {"body": (0, forward, bob)}


def key(frame, **kwargs):
    return (frame, *pose(**kwargs))


def trot(length, stride, height, bob):
    """Diagonal pairs move together."""
    keys = []
    for step, phase in enumerate((1, 0, -1, 0, 1)):
        legs = {"fl": stride * phase, "br": -stride * phase, "fr": stride * phase, "bl": -stride * phase}
        lifted = ("fl", "br") if step == 1 else ("fr", "bl") if step == 3 else ()
        keys.append(key(round(length * step / 4), legs=legs, lift={n: height for n in lifted},
                        bob=bob if phase == 0 else 0.0, head=-4 * phase))
    return keys


def animations():
    all_up = {name: 40.0 for name in LEGS}
    return {
        "idle": [key(0), key(20, bob=-0.03, head=12), key(40)],
        "walk": trot(24, 18, 25, 0.025),
        "jog": trot(16, 26, 35, 0.04),
        "run": trot(10, 34, 45, 0.07),
        "crawl": trot(24, 18, 25, 0.025),
        "attack_a": [key(0), key(7, tip=18, forward=-0.1, head=20),
                     key(11, tip=-14, forward=0.3, bob=0.12, lift={"fl": 55, "fr": 55}), key(20)],
        "attack_b": [key(0), key(7, bob=-0.12, head=-14),
                     key(11, bob=0.3, forward=0.25, lift=all_up, head=18), key(20)],
        "tear_plank": [key(0, tip=14), key(8, tip=24, lift={"fl": 60}, head=20),
                       key(16, tip=14), key(24, tip=24, lift={"fr": 60}, head=20), key(32, tip=14)],
        "hit_react": [key(0), key(3, bob=-0.07, tip=-10, head=-18), key(9)],
        "death_a": [key(0), key(8, roll=35, bob=-0.18, lift=all_up),
                    key(18, roll=88, bob=-0.26, lift=all_up, head=25)],
        "death_b": [key(0), key(7, bob=0.12, tip=-20),
                    key(18, bob=-0.34, lift={name: -35.0 for name in LEGS}, head=-30)],
    }


def build():
    mesh_utils.reset_scene()
    armature = rig_utils.build_armature(skeleton())
    meshes = [rig_utils.skin(armature, name, body(level))
              for level, name in enumerate(("Scuttler", "Scuttler_LOD1", "Scuttler_LOD2"))]
    rig_utils.animate(armature, animations())
    export.export_glb("enemy", "scuttler", [armature] + meshes, "enemy", animation_mode="NLA_TRACKS")
    for mesh in meshes[1:]:
        mesh.hide_render = True
    preview.render_preview("enemy_scuttler", target=(0.0, 0.0, 0.35), distance=2.6)


build()
