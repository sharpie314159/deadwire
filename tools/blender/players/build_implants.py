"""Visible cyberware: shells that sit over the first-person arms and the third-person body.

Arm pieces are named for the arm they go on and share its origin (the hand). Body pieces
are named for the bone they ride and sit where that bone rests.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

from lib import export, mesh_utils  # noqa: E402
from lib.gunsmith import assemble, box, rod  # noqa: E402

# Wrist and elbow of each arm, as build_fp_arms lays them
ARMS = {"ArmRight": ((0.032, -0.05, -0.03), (0.17, -0.33, -0.17)),
        "ArmLeft": ((-0.03, -0.035, -0.05), (-0.2, -0.28, -0.22))}


def along(arm, t, lift=0.0):
    wrist, elbow = Vector(ARMS[arm][0]), Vector(ARMS[arm][1])
    return wrist.lerp(elbow, t) + Vector((0, 0, lift))


def piston_arms(arm):
    return [rod("chrome", along(arm, 0.2, 0.052), along(arm, 0.62, 0.052), 0.011, 6),
            rod("sodium_amber_lamp", along(arm, 0.36, 0.052), along(arm, 0.42, 0.052), 0.014, 6),
            rod("dark_steel", along(arm, 0.62, 0.05), along(arm, 0.78, 0.05), 0.018, 6)]


def razor_rails(arm):
    return [rod("chrome", along(arm, 0.14, 0.048), along(arm, 0.9, 0.05), 0.006, 4),
            rod("sign_red", along(arm, 0.18, 0.056), along(arm, 0.6, 0.058), 0.002, 4)]


def hand_spot(arm):
    return Vector((0.043, -0.012, -0.008)) if arm == "ArmRight" else Vector((-0.004, 0.0, -0.062))


def servo_hands(arm):
    at = hand_spot(arm)
    return [box("brass", (0.012, 0.034, 0.034), at),
            box("interact_cyan", (0.014, 0.012, 0.012), at)]


def arc_knuckles(arm):
    at = hand_spot(arm)
    return [box("dark_steel", (0.014, 0.05, 0.018), at + Vector((0, 0.01, 0.018))),
            box("electric_white", (0.016, 0.01, 0.01), at + Vector((0, -0.004, 0.03))),
            box("electric_white", (0.016, 0.01, 0.01), at + Vector((0, 0.022, 0.03)))]


def palm_launcher(arm):
    # Only the off hand carries one.
    if arm == "ArmRight":
        return [box("dark_steel", (0.006, 0.006, 0.006), along(arm, 0.2))]
    return [rod("gunmetal", along(arm, 0.02, -0.04), along(arm, 0.3, -0.045), 0.022, 6),
            rod("fire_orange", along(arm, 0.0, -0.04), along(arm, 0.03, -0.04), 0.017, 6)]


ARM_PIECES = {"piston_arms": piston_arms, "razor_rails": razor_rails, "servo_hands": servo_hands,
              "arc_knuckles": arc_knuckles, "palm_launcher": palm_launcher}

SIDES = (("L", -1.0), ("R", 1.0))


def legs(swatch, light, height):
    return {f"OnShin{side}": [box(swatch, (0.06, 0.05, 0.3), (x * 0.12, -0.1, 0.3)),
                              box(light, (0.065, 0.055, 0.03), (x * 0.12, -0.1, height))]
            for side, x in SIDES}


def chest(swatch, light, size, at):
    return {"OnChest": [box(swatch, size, at),
                        box(light, (size[0] * 0.4, size[1] + 0.012, size[2] * 0.2), at)]}


def head(swatch, size, at):
    return {"OnHead": [box(swatch, size, at)]}


# Built late: each call makes objects, and the scene is cleared between models.
BODY_PIECES = {
    "spring_legs": lambda: legs("chrome", "sodium_amber_lamp", 0.4),
    "shock_boots": lambda: legs("dark_steel", "electric_white", 0.14),
    "gyro_stabilisers": lambda: legs("steel", "interact_cyan", 0.28),
    "subdermal_plating": lambda: chest("steel", "worn_steel", (0.4, 0.34, 0.26), (0, 0, 1.34)),
    "insulated_skin": lambda: chest("cloth_brown", "brass", (0.44, 0.31, 0.16), (0, 0, 1.18)),
    "heat_sink_weave": lambda: chest("dark_steel", "fire_orange", (0.28, 0.4, 0.24), (0, -0.06, 1.32)),
    "ballast_frame": lambda: chest("gunmetal", "sodium_amber_lamp", (0.5, 0.24, 0.12), (0, -0.04, 1.48)),
    "holster_frame": lambda: chest("polymer_black", "brass", (0.46, 0.32, 0.07), (0, 0, 1.04)),
    "backup_heart": lambda: chest("dark_steel", "sign_red", (0.12, 0.31, 0.12), (-0.09, 0, 1.36)),
    "coolant_loop": lambda: chest("steel", "fluid_cyan", (0.16, 0.18, 0.34), (0, -0.2, 1.28)),
    "adrenal_pump": lambda: chest("dark_steel", "air_mint", (0.14, 0.14, 0.2), (0.1, -0.18, 1.2)),
    "rapid_pulse": lambda: head("neon_magenta", (0.34, 0.06, 0.03), (0, -0.08, 1.74)),
    "tempo_governor": lambda: head("neon_violet", (0.34, 0.06, 0.03), (0, -0.08, 1.68)),
    "scope_lens": lambda: head("chrome", (0.09, 0.09, 0.07), (0.08, 0.17, 1.7)),
    "threat_overlay": lambda: head("sign_red", (0.3, 0.02, 0.04), (0, 0.19, 1.7)),
    "cortex_deck": lambda: head("interact_cyan", (0.04, 0.12, 0.08), (-0.18, -0.02, 1.68)),
}


if __name__ == "__main__":
    for name, make in ARM_PIECES.items():
        mesh_utils.reset_scene()
        objects = [assemble(arm, make(arm)) for arm in ARMS]
        export.export_glb("implant", name, objects, "implant")
    for name, pieces in BODY_PIECES.items():
        mesh_utils.reset_scene()
        objects = [assemble(bone, parts) for bone, parts in pieces().items()]
        export.export_glb("implant", name, objects, "implant")
