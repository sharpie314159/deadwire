"""The Husk: a rigged, dismemberment-ready office worker turned by the Ghost Signal.

Faces +Y, feet at the origin, the character's left on -X. One skinned mesh per LOD with
rigid weights, a stump cap per severable joint, and the animations the game plays. Styled
after the Hornet: flat panels, bevels on the silhouette, dark recesses, small bright accents.
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from lib import export, mesh_utils, preview, rig_utils  # noqa: E402
from lib.shapes import box, slab  # noqa: E402

SIDES = (("L", -1.0), ("R", 1.0))


def skeleton():
    bones = [
        ("root", None, (0, 0, 0), (0, 0, 0.2)),
        ("hips", "root", (0, 0, 0.92), (0, 0, 1.02)),
        ("spine", "hips", (0, 0, 1.02), (0, 0, 1.18)),
        ("chest", "spine", (0, 0, 1.18), (0, 0, 1.45)),
        ("neck", "chest", (0, 0, 1.45), (0, 0, 1.52)),
        ("head", "neck", (0, 0, 1.52), (0, 0, 1.72)),
        ("jaw", "head", (0, 0.05, 1.56), (0, 0.18, 1.52)),
        ("crown", "head", (0, 0, 1.72), (0, 0, 1.82)),
    ]
    for side, x in SIDES:
        bones += [
            (f"upper_arm.{side}", "chest", (x * 0.27, 0, 1.40), (x * 0.30, 0, 1.12)),
            (f"forearm.{side}", f"upper_arm.{side}", (x * 0.30, 0, 1.12), (x * 0.31, 0, 0.84)),
            (f"hand.{side}", f"forearm.{side}", (x * 0.31, 0, 0.84), (x * 0.31, 0, 0.70)),
            (f"thigh.{side}", "hips", (x * 0.12, 0, 0.92), (x * 0.12, 0, 0.50)),
            (f"shin.{side}", f"thigh.{side}", (x * 0.12, 0, 0.50), (x * 0.12, 0, 0.10)),
            (f"foot.{side}", f"shin.{side}", (x * 0.12, 0, 0.10), (x * 0.12, 0.18, 0.04)),
        ]
    return bones


def body(level):
    """(bone, mesh) pairs. Level 0 is full detail, 2 is one block per part."""
    near, mid = level == 0, level <= 1
    bevel = 0.025 if near else 0.0
    parts = []

    def add(bone, part):
        parts.append((bone, part))

    # Torso: shirt over a narrow waist, belted trousers
    add("hips", slab("cloth_brown", (0, 0, 0.84, 0.32, 0.2), (0, 0, 1.03, 0.34, 0.22), bevel))
    add("spine", slab("cloth_grey", (0, 0, 1.02, 0.32, 0.2), (0, 0.01, 1.19, 0.36, 0.23), bevel))
    add("chest", slab("cloth_grey", (0, 0.01, 1.18, 0.38, 0.24), (0, -0.01, 1.47, 0.48, 0.27),
                      bevel * 1.6))
    if mid:
        add("neck", slab("bruised_skin", (0, 0, 1.45, 0.13, 0.13), (0, 0.01, 1.54, 0.12, 0.12)))
    # Head, a little oversized so headshots read
    add("head", slab("sickly_skin", (0, 0.03, 1.52, 0.24, 0.24), (0, 0.02, 1.72, 0.31, 0.31), bevel))
    add("crown", slab("sickly_skin", (0, 0.02, 1.72, 0.31, 0.31), (0, 0.0, 1.81, 0.23, 0.23), bevel))
    if mid:
        add("jaw", slab("bruised_skin", (0, 0.13, 1.49, 0.16, 0.09), (0, 0.12, 1.555, 0.2, 0.12)))
        for _, x in SIDES:
            add("head", box("vein_cyan", (0.062, 0.012, 0.03), (x * 0.068, 0.188, 1.655)))
    if near:
        add("spine", box("polymer_black", (0.37, 0.235, 0.05), (0, 0.005, 1.04)))
        add("spine", box("brass", (0.06, 0.012, 0.045), (0, 0.126, 1.04)))
        # Collar, tie, torn pocket and the implant that let the signal in
        add("chest", slab("paper_cream", (-0.07, 0.12, 1.39, 0.09, 0.03), (-0.09, 0.118, 1.47, 0.11, 0.03)))
        add("chest", slab("paper_cream", (0.07, 0.12, 1.39, 0.09, 0.03), (0.09, 0.118, 1.47, 0.11, 0.03)))
        add("chest", slab("brick", (0.0, 0.135, 1.2, 0.07, 0.014), (0.0, 0.128, 1.4, 0.04, 0.02)))
        add("chest", box("sickly_skin", (0.11, 0.014, 0.12), (-0.11, 0.127, 1.27)))
        add("chest", box("vein_cyan", (0.012, 0.012, 0.1), (-0.115, 0.136, 1.275)))
        add("chest", box("vein_cyan", (0.06, 0.012, 0.012), (-0.095, 0.136, 1.3)))
        add("chest", box("dark_steel", (0.1, 0.035, 0.09), (0.13, 0.13, 1.34)))
        add("chest", box("sodium_amber_lamp", (0.05, 0.008, 0.014), (0.13, 0.151, 1.355)))
        # Face: brow, nose, teeth and a vein across one cheek
        add("head", slab("bruised_skin", (0, 0.172, 1.69, 0.24, 0.03), (0, 0.17, 1.715, 0.2, 0.03)))
        add("head", slab("sickly_skin", (0, 0.18, 1.585, 0.05, 0.03), (0, 0.165, 1.65, 0.03, 0.02)))
        add("head", box("polymer_black", (0.13, 0.014, 0.035), (0, 0.17, 1.545)))
        add("jaw", box("bone", (0.11, 0.012, 0.012), (0, 0.178, 1.553)))
        add("head", box("vein_cyan", (0.012, 0.01, 0.07), (0.105, 0.171, 1.61)))
        add("head", box("dark_steel", (0.02, 0.09, 0.07), (-0.155, 0.02, 1.65)))
        add("head", box("neon_cyan", (0.008, 0.03, 0.014), (-0.168, 0.02, 1.66)))
        add("crown", box("polymer_black", (0.17, 0.2, 0.02), (0, -0.01, 1.815)))

    for side, x in SIDES:
        chrome = side == "R"  # the right arm is the one that was augmented
        upper, fore, hand = f"upper_arm.{side}", f"forearm.{side}", f"hand.{side}"
        thigh, shin, foot = f"thigh.{side}", f"shin.{side}", f"foot.{side}"
        add(upper, slab("cloth_grey", (x * 0.30, 0, 1.11, 0.11, 0.12), (x * 0.285, 0, 1.43, 0.14, 0.16),
                        bevel))
        add(fore, slab("dark_steel" if chrome else "sickly_skin",
                       (x * 0.31, 0, 0.83, 0.085, 0.09), (x * 0.30, 0, 1.12, 0.11, 0.115), bevel * 0.7))
        if mid:
            add(hand, slab("worn_steel" if chrome else "bruised_skin",
                           (x * 0.31, 0.015, 0.70, 0.11, 0.1), (x * 0.31, 0, 0.84, 0.095, 0.09), bevel * 0.5))
        add(thigh, slab("cloth_brown", (x * 0.12, 0, 0.49, 0.14, 0.16), (x * 0.12, 0, 0.9, 0.17, 0.2),
                        bevel))
        add(shin, slab("cloth_brown", (x * 0.12, 0, 0.09, 0.115, 0.13), (x * 0.12, 0, 0.51, 0.14, 0.16),
                       bevel))
        add(foot, slab("polymer_black", (x * 0.12, 0.05, 0.0, 0.15, 0.28), (x * 0.12, 0.03, 0.1, 0.13, 0.2),
                       bevel * 0.7))
        if near:
            for finger in (-0.033, 0.0, 0.033):
                add(hand, box("chrome" if chrome else "sickly_skin", (0.024, 0.032, 0.065),
                              (x * 0.31 + finger, 0.05, 0.69)))
            add(upper, box("polymer_black", (0.13, 0.15, 0.03), (x * 0.30, 0, 1.15)))
            add(foot, box("steel", (0.154, 0.285, 0.018), (x * 0.12, 0.05, 0.009)))
            add(thigh, box("polymer_black", (0.07, 0.012, 0.09), (x * 0.12, 0.099, 0.66)))
            if chrome:
                add(fore, box("chrome", (0.025, 0.05, 0.2), (x * 0.355, 0.01, 0.98)))
                add(fore, box("neon_cyan", (0.008, 0.012, 0.14), (x * 0.372, 0.01, 0.98)))
                add(fore, box("wire_copper", (0.018, 0.018, 0.22), (x * 0.30, -0.06, 0.99)))
            else:
                add(fore, box("vein_cyan", (0.012, 0.012, 0.19), (x * 0.30, 0.058, 0.97)))
    return parts


# part: (bone it hangs from, joint position, stump axis size)
STUMPS = {
    "head": ("neck", (0, 0, 1.52), (0.12, 0.12)),
    "crown": ("head", (0, 0.02, 1.72), (0.27, 0.27)),
    "jaw": ("head", (0, 0.12, 1.545), (0.14, 0.09)),
}
for _side, _x in SIDES:
    STUMPS[f"upper_arm_{_side}"] = ("chest", (_x * 0.26, 0, 1.39), (0.11, 0.11))
    STUMPS[f"forearm_{_side}"] = (f"upper_arm.{_side}", (_x * 0.30, 0, 1.12), (0.095, 0.1))
    STUMPS[f"thigh_{_side}"] = ("hips", (_x * 0.12, 0, 0.9), (0.14, 0.16))
    STUMPS[f"shin_{_side}"] = (f"thigh.{_side}", (_x * 0.12, 0, 0.50), (0.12, 0.13))


def stump(armature, name, bone, at, size):
    """Dark ring, wet glow and two wires: what shows where a part came off."""
    x, y, z = at
    w, d = size
    pieces = [box("dark_steel", (w, d, 0.02), (x, y, z)),
              box("fluid_magenta" if "_R" in name else "fluid_cyan", (w * 0.55, d * 0.55, 0.03), (x, y, z)),
              box("wire_copper", (0.014, 0.014, 0.07), (x - w * 0.22, y + d * 0.1, z)),
              box("wire_copper", (0.012, 0.012, 0.055), (x + w * 0.2, y - d * 0.18, z))]
    return rig_utils.skin(armature, name, [(bone, piece) for piece in pieces])


def pose(arms=(80, 84), elbows=(6, -4), legs=(0, 0), knees=(0, 0), lean=8, head=(0, 0, 0),
         jaw=0, drop=0.0, forward=0.0, sway=0.0, tip=0, splay=0):
    """One key pose. Arms and legs are (left, right) angles; positive swings forward."""
    rotations = {
        "hips": (tip, 0, 0),
        "spine": (-lean * 0.5, sway, 0),
        "chest": (-lean * 0.5, sway * 0.5, 0),
        "neck": (head[0] * 0.5, head[1] * 0.5, 0),
        "head": (head[0] * 0.5, head[1] * 0.5, head[2]),
        "jaw": (-jaw, 0, 0),
    }
    for index, (side, x) in enumerate(SIDES):
        rotations[f"upper_arm.{side}"] = (arms[index] + lean, 0, x * splay)
        rotations[f"forearm.{side}"] = (elbows[index], 0, 0)
        rotations[f"hand.{side}"] = (-8, 0, 0)
        rotations[f"thigh.{side}"] = (legs[index], 0, 0)
        rotations[f"shin.{side}"] = (-knees[index], 0, 0)
        rotations[f"foot.{side}"] = (knees[index] * 0.4 - legs[index] * 0.4, 0, 0)
    return rotations, {"hips": (0, forward, -drop)}


def key(frame, **kwargs):
    return (frame, *pose(**kwargs))


def cycle(length, stride, knee, lean, arms, bounce, sway, head=(0, 6, 0)):
    """A gait: two contacts and two passing poses, looped."""
    keys = []
    for step, (phase, drop) in enumerate(((1, bounce), (0, 0.0), (-1, bounce), (0, 0.0), (1, bounce))):
        passing = phase == 0
        left_passing = passing and step == 1
        keys.append(key(
            round(length * step / 4), legs=(stride * phase, -stride * phase),
            knees=(knee if left_passing else 4, knee if passing and not left_passing else 4),
            arms=(arms - 7 * phase, arms + 7 * phase), lean=lean, drop=drop + 0.01,
            sway=sway * phase, head=head))
    return keys


def animations():
    crawl = dict(tip=-82, lean=-14, drop=0.7, head=(62, 0, 0), legs=(4, -4), knees=(8, 14))
    return {
        "idle": [key(0, head=(0, 8, 5)), key(24, drop=0.012, sway=3, head=(-4, -6, -4), arms=(76, 80), jaw=10),
                 key(48, head=(0, 8, 5))],
        "walk": cycle(30, 24, 38, 12, 76, 0.035, 6),
        "jog": cycle(20, 34, 62, 20, 68, 0.05, 4),
        "run": cycle(16, 48, 92, 30, 58, 0.07, 3, (10, 0, 0)),
        "crawl": [
            key(0, arms=(165, 105), elbows=(0, 30), sway=5, **crawl),
            key(12, arms=(135, 135), elbows=(18, 18), sway=0, **crawl),
            key(24, arms=(105, 165), elbows=(30, 0), sway=-5, **crawl),
            key(36, arms=(135, 135), elbows=(18, 18), sway=0, **crawl),
            key(48, arms=(165, 105), elbows=(0, 30), sway=5, **crawl),
        ],
        "attack_a": [key(0), key(9, arms=(40, 150), elbows=(20, 50), lean=-4, jaw=26),
                     key(15, arms=(70, 55), elbows=(4, -2), lean=30, jaw=30, forward=0.12), key(24)],
        "attack_b": [key(0), key(9, arms=(145, 145), elbows=(45, 45), lean=-12, jaw=24, head=(14, 0, 0)),
                     key(15, arms=(55, 55), elbows=(-4, -4), lean=34, jaw=32, forward=0.14), key(24)],
        # One arm gone: lunge with the other and twist into it.
        "attack_left": [key(0), key(9, arms=(140, 40), elbows=(55, 10), lean=-6, sway=-14, jaw=24),
                        key(15, arms=(58, 40), elbows=(-4, 10), lean=32, sway=16, jaw=30, forward=0.14),
                        key(24)],
        "attack_right": [key(0), key(9, arms=(40, 140), elbows=(10, 55), lean=-6, sway=14, jaw=24),
                         key(15, arms=(40, 58), elbows=(10, -4), lean=32, sway=-16, jaw=30, forward=0.14),
                         key(24)],
        "tear_plank": [key(0, arms=(92, 100), elbows=(2, 2), lean=16), key(12, arms=(96, 104), lean=22),
                       key(22, arms=(55, 62), elbows=(70, 76), lean=-6, drop=0.05, jaw=18),
                       key(30, arms=(92, 100), elbows=(2, 2), lean=16)],
        "hit_react": [key(0), key(3, lean=-20, head=(22, 10, 0), arms=(60, 100), jaw=20), key(10)],
        "death_a": [key(0), key(6, lean=-26, head=(30, 0, 12), arms=(115, 130), knees=(30, 20), jaw=30),
                    key(18, tip=84, lean=-6, drop=0.74, forward=-0.35, arms=(150, 170), elbows=(10, 30),
                        legs=(8, -6), knees=(12, 4), head=(8, 24, 20), splay=25, jaw=24)],
        "death_b": [key(0), key(7, lean=34, drop=0.3, legs=(40, 10), knees=(95, 100), arms=(35, 60), head=(-20, 0, 0)),
                    key(18, tip=-86, lean=-4, drop=0.74, forward=0.3, arms=(150, 20), elbows=(20, 10),
                        legs=(-6, 8), knees=(6, 20), head=(20, -25, 30), jaw=14)],
    }


def plates():
    """Armour that has to be shot off, as separate meshes (design doc 7)."""
    helmet = [slab("steel", (0, 0.02, 1.68, 0.35, 0.35), (0, 0.0, 1.86, 0.27, 0.27), 0.03),
              box("dark_steel", (0.3, 0.02, 0.06), (0, 0.2, 1.7)),
              box("sodium_amber_lamp", (0.06, 0.012, 0.016), (0, 0.213, 1.72))]
    chest = [slab("steel", (0, 0.13, 1.16, 0.36, 0.06), (0, 0.13, 1.44, 0.46, 0.07), 0.02),
             slab("worn_steel", (0, -0.14, 1.16, 0.34, 0.05), (0, -0.15, 1.44, 0.44, 0.06), 0.02),
             box("sodium_amber", (0.2, 0.012, 0.04), (0, 0.168, 1.34))]
    out = {"PlateHelmet": [("head", p) for p in helmet], "PlateChest": [("chest", p) for p in chest]}
    for side, x in SIDES:
        out[f"PlateArm{side}"] = [
            (f"forearm.{side}", slab("steel", (x * 0.315, 0, 0.86, 0.13, 0.14),
                                     (x * 0.305, 0, 1.09, 0.15, 0.16), 0.02)),
            (f"forearm.{side}", box("sodium_amber", (0.012, 0.1, 0.03), (x * 0.385, 0, 0.98)))]
    return out


def expansion_extras(variant, near):
    """The silhouettes of the later types."""
    parts = []
    if variant == "spitter":
        # A swollen sac under the jaw and vials of the stuff on its back
        parts.append(("jaw", slab("air_mint", (0, 0.17, 1.40, 0.2, 0.14), (0, 0.15, 1.52, 0.14, 0.1), 0.04)))
        for x in (-0.12, 0.0, 0.12):
            parts.append(("chest", box("air_mint", (0.07, 0.08, 0.26), (x, -0.19, 1.36))))
            if near:
                parts.append(("chest", box("dark_steel", (0.09, 0.1, 0.04), (x, -0.19, 1.51))))
    elif variant == "leaper":
        # Sprung blades for shins and a pair of pistons at the hips
        for side, x in SIDES:
            parts.append((f"shin.{side}", box("chrome", (0.05, 0.07, 0.42), (x * 0.12, -0.11, 0.3))))
            parts.append((f"shin.{side}", box("sodium_amber_lamp", (0.03, 0.02, 0.1), (x * 0.12, 0.09, 0.4))))
            parts.append((f"thigh.{side}", box("wire_copper", (0.07, 0.09, 0.3), (x * 0.2, 0, 0.72))))
            if near:
                parts.append((f"foot.{side}", box("chrome", (0.12, 0.14, 0.05), (x * 0.12, 0.22, 0.03))))
    elif variant == "screamer":
        # A speaker bolted over the throat and a thin aerial
        parts.append(("neck", box("dark_steel", (0.22, 0.1, 0.16), (0, 0.11, 1.48))))
        parts.append(("neck", box("neon_magenta", (0.16, 0.012, 0.1), (0, 0.167, 1.48))))
        parts.append(("head", box("chrome", (0.014, 0.014, 0.4), (0.12, -0.05, 2.0))))
        parts.append(("head", box("sign_red", (0.04, 0.04, 0.04), (0.12, -0.05, 2.22))))
        if near:
            for x in (-0.18, 0.18):
                parts.append(("chest", box("neon_magenta", (0.05, 0.012, 0.05), (x, 0.15, 1.3))))
    elif variant == "shieldbearer":
        parts.append(("chest", box("gunmetal", (0.56, 0.3, 0.1), (0, 0, 1.46))))
        parts.append(("head", box("dark_steel", (0.34, 0.34, 0.08), (0, 0.02, 1.8))))
    elif variant == "frostbound":
        # Crusted with coolant ice
        spikes = [(-0.28, -0.02, 1.55, 0.09), (0.3, 0.02, 1.52, 0.11), (-0.1, -0.18, 1.4, 0.1),
                  (0.12, -0.19, 1.2, 0.08), (0.06, -0.05, 1.88, 0.07), (-0.34, 0.04, 0.98, 0.06)]
        for i, (x, y, z, s) in enumerate(spikes if near else spikes[:3]):
            parts.append(("head" if z > 1.7 else "chest",
                          slab("water_blue" if i % 2 else "white_hot", (x, y, z, s, s), (x, y, z + s * 1.8, 0.015, 0.015))))
    elif variant == "hauler":
        # A cargo frame: slabs of iron on the shoulders and fists like crates
        parts.append(("chest", box("rust", (0.72, 0.36, 0.2), (0, -0.04, 1.5))))
        parts.append(("chest", box("dark_steel", (0.34, 0.2, 0.46), (0, -0.28, 1.28))))
        parts.append(("chest", box("sodium_amber_lamp", (0.3, 0.012, 0.05), (0, 0.19, 1.42))))
        for side, x in SIDES:
            parts.append((f"forearm.{side}", box("gunmetal", (0.22, 0.22, 0.26), (x * 0.31, 0.5, 1.36))))
    elif variant == "mender":
        # A medical rig with its drip bags
        parts.append(("chest", box("white", (0.34, 0.2, 0.42), (0, -0.26, 1.3))))
        parts.append(("chest", box("air_mint", (0.07, 0.012, 0.2), (0, -0.37, 1.3))))
        parts.append(("chest", box("air_mint", (0.2, 0.012, 0.07), (0, -0.37, 1.3))))
        parts.append(("head", box("white", (0.34, 0.34, 0.08), (0, 0.0, 1.8))))
        for x in (-0.22, 0.22):
            parts.append(("chest", box("chrome", (0.025, 0.025, 0.5), (x, -0.24, 1.72))))
            parts.append(("chest", box("fluid_cyan", (0.09, 0.06, 0.16), (x, -0.24, 1.9))))
    elif variant == "jammer":
        # Dishes and a coil crown
        parts.append(("head", box("dark_steel", (0.42, 0.42, 0.06), (0, 0, 1.8))))
        for x, y in ((-0.18, -0.18), (0.18, -0.18), (-0.18, 0.18), (0.18, 0.18)):
            parts.append(("head", box("wire_copper", (0.035, 0.035, 0.28), (x, y, 1.97))))
            parts.append(("head", box("neon_violet", (0.07, 0.07, 0.07), (x, y, 2.13))))
        for x in (-0.38, 0.38):
            parts.append(("chest", slab("worn_steel", (x, -0.04, 1.5, 0.05, 0.1), (x * 1.25, -0.04, 1.74, 0.06, 0.3), 0.02)))
    return parts


def gnats(level):
    """A knot of palm-sized drones where a torso would be."""
    spots = [(0, 0.05, 1.45), (-0.3, -0.05, 1.62), (0.28, 0.1, 1.3), (-0.18, 0.12, 1.15),
             (0.24, -0.1, 1.68), (-0.36, 0.0, 1.34), (0.05, -0.15, 1.2)]
    parts = []
    for i, (x, y, z) in enumerate(spots[:7 if level == 0 else 5 if level == 1 else 3]):
        parts.append(("chest", box("dark_steel", (0.14, 0.14, 0.07), (x, y, z))))
        parts.append(("chest", box(("neon_magenta", "neon_cyan")[i % 2], (0.05, 0.012, 0.025), (x, y + 0.076, z))))
        if level == 0:
            parts.append(("chest", box("chrome", (0.32, 0.03, 0.01), (x, y, z + 0.045))))
    return parts


def extras(variant, level):
    """What sets each variant's silhouette apart."""
    near = level == 0
    parts = []
    if level == 2:
        # Only a few triangles to spare this far out: one glowing block each.
        mark = {"capacitor": "electric_white", "glitcher": "neon_magenta", "spitter": "air_mint",
                "leaper": "sodium_amber_lamp", "screamer": "neon_magenta",
                "shieldbearer": "steel", "frostbound": "water_blue", "hauler": "rust",
                "mender": "air_mint", "jammer": "neon_violet"}.get(variant)
        return [("chest", box(mark, (0.3, 0.12, 0.3), (0, -0.2, 1.32)))] if mark else []
    parts += expansion_extras(variant, near)
    if variant == "capacitor":
        # Swollen with stored charge: a bulging gut, back cells and shoulder coils
        parts += [("spine", slab("cloth_grey", (0, 0.04, 1.0, 0.46, 0.36), (0, 0.04, 1.24, 0.54, 0.4), 0.06)),
                  ("chest", slab("dark_steel", (0, -0.19, 1.14, 0.34, 0.16), (0, -0.19, 1.5, 0.3, 0.14), 0.03))]
        for x in (-0.1, 0.1):
            parts.append(("chest", box("electric_white", (0.08, 0.06, 0.3), (x, -0.28, 1.32))))
        for _, x in SIDES:
            parts.append(("chest", box("wire_copper", (0.18, 0.2, 0.1), (x * 0.28, 0, 1.5))))
            parts.append(("chest", box("electric_white", (0.1, 0.12, 0.05), (x * 0.28, 0, 1.57))))
        if near:
            for z in (1.08, 1.18):
                parts.append(("spine", box("electric_white", (0.2, 0.012, 0.025), (0, 0.245, z))))
    elif variant == "glitcher":
        # Torn by neon static: a wide visor and shards hanging off the signal
        parts.append(("head", box("neon_magenta", (0.28, 0.02, 0.05), (0, 0.19, 1.655))))
        shards = [(-0.34, 0.1, 1.5, 0.05), (0.32, -0.12, 1.34, 0.07), (-0.24, -0.18, 1.72, 0.04),
                  (0.22, 0.16, 1.84, 0.05), (-0.28, 0.14, 1.1, 0.06), (0.36, 0.06, 0.92, 0.04)]
        for i, (x, y, z, s) in enumerate(shards if near else shards[:3]):
            swatch = "neon_magenta" if i % 2 == 0 else "white_hot"
            parts.append(("chest" if z > 1.1 else "hips", box(swatch, (s, s * 0.3, s * 1.8), (x, y, z))))
        parts.append(("chest", box("neon_magenta", (0.012, 0.02, 0.26), (-0.05, 0.15, 1.3))))
    return parts


def build(variant, preview_it):
    mesh_utils.reset_scene()
    title = "".join(word.title() for word in variant.split("_"))
    armature = rig_utils.build_armature(skeleton())
    meshes = [rig_utils.skin(armature, name, gnats(level) if variant == "gnats"
                             else body(level) + extras(variant, level))
              for level, name in enumerate((title, f"{title}_LOD1", f"{title}_LOD2"))]
    for mesh in meshes:
        print(f"{mesh.name}: {mesh_utils.triangle_count(mesh)} tris")
    caps = [stump(armature, f"{title}_cap_{part}", *spec) for part, spec in STUMPS.items()
            if variant != "gnats"]
    armour = []
    if variant == "plated_husk":
        armour = [rig_utils.skin(armature, name, parts) for name, parts in plates().items()]
    if variant == "shieldbearer":
        # Carried by the left arm, but hung from the chest so it stays upright.
        slabbed = [slab("dark_steel", (-0.06, 0.4, 0.55, 0.66, 0.05), (-0.06, 0.4, 1.5, 0.6, 0.05), 0.02),
                   box("sodium_amber_lamp", (0.36, 0.012, 0.04), (-0.06, 0.434, 1.28)),
                   box("polymer_black", (0.3, 0.012, 0.07), (-0.06, 0.433, 1.38))]
        armour = [rig_utils.skin(armature, "PlateShield", [("chest", part) for part in slabbed])]
    rig_utils.animate(armature, animations())
    export.export_glb("enemy", variant, [armature, *meshes, *caps, *armour], "enemy",
                      animation_mode="NLA_TRACKS")
    if not preview_it:
        return
    for hidden in meshes[1:] + caps:
        hidden.hide_render = True
    # Preview in the walking pose, which is how it is mostly seen.
    armature.animation_data_clear()
    rig_utils.pose(armature, *pose(legs=(20, -20), knees=(4, 30)))
    preview.render_preview(f"enemy_{variant}", target=(0.0, 0.15, 0.95), distance=3.5)


if __name__ == "__main__":
    for name in ("husk", "plated_husk", "capacitor", "glitcher", "spitter", "leaper",
                 "screamer", "shieldbearer", "frostbound",
                 "hauler", "mender", "jammer", "gnats"):
        build(name, True)
