"""The player seen from outside: the Husk's skeleton in courier gear, posed to hold a gun.

Styled after the Hornet: flat dark panels, a few bright accents. Faces +Y, feet at the
origin. The gun is a separate model the game holds in front of the chest.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "enemies"))
sys.path.insert(0, str(HERE.parent))

import build_husk as husk  # noqa: E402
from lib import export, mesh_utils, preview, rig_utils  # noqa: E402
from lib.shapes import box, slab  # noqa: E402

SIDES = husk.SIDES


def body(level):
    near, mid = level == 0, level <= 1
    bevel = 0.025 if near else 0.0
    parts = []

    def add(bone, part):
        parts.append((bone, part))

    add("hips", slab("polymer_black", (0, 0, 0.84, 0.32, 0.2), (0, 0, 1.03, 0.34, 0.22), bevel))
    add("spine", slab("gunmetal", (0, 0, 1.02, 0.3, 0.2), (0, 0, 1.19, 0.36, 0.22), bevel))
    # Armoured jacket and the courier's pack
    add("chest", slab("dark_steel", (0, 0, 1.18, 0.4, 0.26), (0, 0, 1.47, 0.5, 0.28), bevel * 1.6))
    add("chest", slab("polymer_black", (0, -0.19, 1.14, 0.3, 0.14), (0, -0.19, 1.46, 0.34, 0.14), bevel))
    add("head", slab("retro_cream", (0, 0.02, 1.53, 0.22, 0.22), (0, 0.02, 1.68, 0.25, 0.25), bevel))
    add("crown", slab("gunmetal", (0, 0.0, 1.68, 0.29, 0.29), (0, -0.01, 1.82, 0.22, 0.22), bevel))
    if mid:
        add("neck", slab("polymer_black", (0, 0, 1.45, 0.13, 0.13), (0, 0, 1.54, 0.12, 0.12)))
        add("head", box("neon_cyan", (0.2, 0.012, 0.045), (0, 0.143, 1.65)))
        add("chest", box("sodium_amber", (0.1, 0.012, 0.03), (0.13, 0.145, 1.36)))
        add("chest", box("neon_cyan", (0.012, 0.012, 0.18), (-0.14, 0.145, 1.3)))
        add("chest", box("sodium_amber_lamp", (0.2, 0.012, 0.02), (0, -0.266, 1.38)))
    if near:
        add("spine", box("polymer_black", (0.37, 0.235, 0.05), (0, 0.005, 1.04)))
        add("spine", box("steel", (0.06, 0.012, 0.045), (0, 0.126, 1.04)))
    for side, x in SIDES:
        upper, fore, hand = f"upper_arm.{side}", f"forearm.{side}", f"hand.{side}"
        thigh, shin, foot = f"thigh.{side}", f"shin.{side}", f"foot.{side}"
        add(upper, slab("dark_steel", (x * 0.30, 0, 1.11, 0.11, 0.12), (x * 0.29, 0, 1.43, 0.15, 0.17), bevel))
        add(fore, slab("gunmetal", (x * 0.31, 0, 0.83, 0.09, 0.095), (x * 0.30, 0, 1.12, 0.11, 0.115), bevel * 0.7))
        add(thigh, slab("gunmetal", (x * 0.12, 0, 0.49, 0.14, 0.16), (x * 0.12, 0, 0.9, 0.17, 0.2), bevel))
        add(shin, slab("polymer_black", (x * 0.12, 0, 0.09, 0.12, 0.135), (x * 0.12, 0, 0.51, 0.14, 0.16), bevel))
        add(foot, slab("dark_steel", (x * 0.12, 0.05, 0.0, 0.15, 0.28), (x * 0.12, 0.03, 0.1, 0.13, 0.2), bevel * 0.7))
        if mid:
            add(hand, slab("polymer_black", (x * 0.31, 0.015, 0.70, 0.11, 0.1), (x * 0.31, 0, 0.84, 0.095, 0.09), bevel * 0.5))
        if near:
            add(upper, box("sodium_amber", (0.012, 0.1, 0.03), (x * 0.38, 0, 1.36)))
            add(shin, box("steel", (0.13, 0.03, 0.1), (x * 0.12, 0.08, 0.48)))
            add(fore, box("neon_cyan", (0.008, 0.012, 0.12), (x * 0.36, 0.0, 0.98)))
    return parts


def hold(frame, arms=(52, 66), elbows=(52, 34), **kwargs):
    """A key with both hands on the gun."""
    return husk.key(frame, arms=arms, elbows=elbows, **kwargs)


def stride(length, legs, knees, lean, bounce, arms=(52, 66), elbows=(52, 34)):
    keys = []
    for step, (phase, drop) in enumerate(((1, bounce), (0, 0.0), (-1, bounce), (0, 0.0), (1, bounce))):
        passing = phase == 0
        keys.append(hold(round(length * step / 4), legs=(legs * phase, -legs * phase),
                         knees=(knees if passing and step == 1 else 4, knees if passing and step == 3 else 4),
                         lean=lean, drop=drop + 0.01, sway=3 * phase, arms=arms, elbows=elbows))
    return keys


def animations():
    low = dict(legs=(55, 5), knees=(95, 90), drop=0.36, lean=18)
    return {
        "idle": [hold(0, lean=4), hold(30, lean=5, drop=0.008), hold(60, lean=4)],
        "walk": stride(30, 24, 38, 6, 0.03),
        "run": stride(18, 44, 85, 14, 0.06),
        # The gun comes up across the chest and the body leans into it.
        "sprint": stride(14, 56, 100, 26, 0.08, arms=(30, 52), elbows=(88, 60)),
        "crouch_idle": [hold(0, **low), hold(30, **{**low, "drop": 0.37}), hold(60, **low)],
        "crouch_walk": [hold(0, legs=(66, -4), knees=(92, 100), drop=0.34, lean=20),
                        hold(10, legs=(45, 20), knees=(100, 80), drop=0.36, lean=20),
                        hold(20, legs=(20, 55), knees=(100, 92), drop=0.34, lean=20),
                        hold(30, legs=(45, 20), knees=(80, 100), drop=0.36, lean=20),
                        hold(40, legs=(66, -4), knees=(92, 100), drop=0.34, lean=20)],
        "slide": [hold(0, legs=(78, 58), knees=(6, 62), drop=0.52, lean=-24),
                  hold(20, legs=(80, 60), knees=(8, 64), drop=0.53, lean=-24)],
        "jump": [hold(0, legs=(30, -10), knees=(55, 40), lean=8),
                 hold(20, legs=(34, -6), knees=(60, 46), lean=8)],
        "mantle": [husk.key(0, arms=(160, 160), elbows=(20, 20), legs=(10, -5), knees=(20, 15)),
                   husk.key(12, arms=(70, 70), elbows=(80, 80), legs=(80, 20), knees=(100, 60), lean=30),
                   husk.key(24, arms=(30, 30), elbows=(30, 30), legs=(0, 0), knees=(0, 0))],
        "reload": [hold(0), hold(10, arms=(46, 34), elbows=(66, 84), head=(18, 0, 0)),
                   hold(24, arms=(46, 20), elbows=(66, 100), head=(18, 0, 0)), hold(40)],
        "death": [husk.key(0), husk.key(8, lean=-24, arms=(110, 130), knees=(40, 30), drop=0.2),
                  husk.key(24, tip=82, drop=0.74, forward=-0.35, arms=(150, 170), legs=(8, -6),
                           knees=(14, 4), splay=25)],
    }


def build():
    mesh_utils.reset_scene()
    armature = rig_utils.build_armature(husk.skeleton())
    meshes = [rig_utils.skin(armature, name, body(level))
              for level, name in enumerate(("PlayerBody", "PlayerBody_LOD1"))]
    for mesh in meshes:
        print(f"{mesh.name}: {mesh_utils.triangle_count(mesh)} tris")
    rig_utils.animate(armature, animations())
    export.export_glb("player_body", "full", [armature, *meshes], "player_body",
                      animation_mode="NLA_TRACKS")
    meshes[1].hide_render = True
    armature.animation_data_clear()
    rig_utils.pose(armature, *husk.pose(arms=(52, 66), elbows=(52, 34), legs=(20, -20), knees=(4, 30)))
    preview.render_preview("player_body_full", target=(0.0, 0.15, 0.95), distance=3.5)


if __name__ == "__main__":
    build()
