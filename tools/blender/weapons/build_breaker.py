"""Breaker pump shotgun kit. Origin at the grip, barrel pointing +Y (forward in Godot).

Same family as the Hornet: flat grey receiver, black rail, amber shell display and cream
slashes, with a heavy barrel shroud, an oversized pump and a solid stock.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from lib import export, mesh_utils, preview  # noqa: E402
from lib.gunsmith import assemble, box, finish, inlay, keys, rod, side  # noqa: E402

SOCKETS = {
    "socket_optic": (0.0, 0.03, 0.096),
    "socket_muzzle": (0.0, 0.57, 0.075),
    "socket_barrel": (0.0, 0.16, 0.075),
    "socket_underbarrel": (0.0, 0.3, 0.01),
    "socket_mag": (0.0, 0.06, 0.004),
    "socket_stock": (0.0, -0.09, 0.045),
}


def receiver():
    parts = [
        side("worn_steel", [(-0.092, 0.012), (0.17, 0.012), (0.17, 0.082), (0.154, 0.096),
                            (-0.07, 0.096), (-0.092, 0.07)], 0.058, bevel=0.003),
        side("polymer_black", [(-0.06, 0.096), (0.15, 0.096), (0.148, 0.101), (-0.058, 0.101)], 0.022),
        # Loading port underneath and ejection port on the right
        side("polymer_black", [(0.02, 0.008), (0.11, 0.008), (0.106, 0.013), (0.024, 0.013)], 0.034),
        side("polymer_black", [(-0.01, 0.052), (0.09, 0.052), (0.09, 0.084), (-0.01, 0.084)], 0.003,
             0.0292),
        # Grip and trigger guard
        side("gunmetal", [(-0.07, 0.016), (-0.012, 0.016), (-0.042, -0.098), (-0.098, -0.098)],
             0.036, bevel=0.004),
        *inlay("polymer_black", [(-0.058, -0.008), (-0.026, -0.008), (-0.05, -0.084),
                                 (-0.082, -0.084)], 0.0182),
        side("gunmetal", [(-0.012, -0.024), (0.05, -0.022), (0.052, -0.014), (-0.014, -0.016)], 0.012),
        side("gunmetal", [(0.044, -0.02), (0.052, -0.02), (0.06, 0.012), (0.05, 0.012)], 0.012),
        box("sodium_amber_lamp", (0.022, 0.002, 0.007), (0.0, -0.0905, 0.062)),
    ]
    for y in (0.108, 0.128):
        parts += inlay("retro_cream", [(y, 0.024), (y + 0.009, 0.024), (y + 0.024, 0.048),
                                       (y + 0.015, 0.048)], 0.0295)
    # Shell gauge
    parts += inlay("sodium_amber_lamp", [(-0.052, 0.028), (-0.012, 0.028), (-0.012, 0.038),
                                         (-0.052, 0.038)], 0.0295)
    return parts


def barrel():
    parts = [
        rod("gunmetal", (0.0, 0.16, 0.075), (0.0, 0.555, 0.075), 0.017),
        rod("gunmetal", (0.0, 0.16, 0.034), (0.0, 0.46, 0.034), 0.015),
        # Squared shroud over the top, with cooling slots
        side("steel", [(0.16, 0.08), (0.44, 0.08), (0.43, 0.097), (0.16, 0.097)], 0.044, bevel=0.002),
        side("polymer_black", [(0.545, 0.054), (0.57, 0.054), (0.57, 0.096), (0.545, 0.096)], 0.046,
             bevel=0.003),
        box("polymer_black", (0.036, 0.012, 0.058), (0.0, 0.455, 0.055)),
        rod("polymer_black", (0.0, 0.5695, 0.075), (0.0, 0.572, 0.075), 0.01),
    ]
    for y in (0.2, 0.25, 0.3):
        parts += inlay("polymer_black", [(y, 0.086), (y + 0.028, 0.086), (y + 0.022, 0.093),
                                         (y - 0.006, 0.093)], 0.0225)
    return parts


def pump():
    parts = [side("gunmetal", [(0.21, 0.002), (0.37, 0.002), (0.38, 0.016), (0.38, 0.056),
                               (0.2, 0.056), (0.2, 0.016)], 0.062, bevel=0.006)]
    for y in (0.232, 0.262, 0.292, 0.322, 0.352):
        parts += inlay("polymer_black", [(y, 0.01), (y + 0.012, 0.01), (y + 0.012, 0.048),
                                         (y, 0.048)], 0.0318)
    return parts


def stock():
    return [
        side("steel", [(-0.09, 0.02), (-0.09, 0.082), (-0.2, 0.074), (-0.31, 0.066),
                       (-0.31, -0.028), (-0.27, -0.032), (-0.2, 0.012)], 0.042, bevel=0.004),
        side("polymer_black", [(-0.31, -0.034), (-0.31, 0.07), (-0.328, 0.066), (-0.328, -0.03)],
             0.046, bevel=0.002),
        *inlay("polymer_black", [(-0.27, 0.0), (-0.19, 0.03), (-0.19, 0.05), (-0.27, 0.044)], 0.0215),
    ]


def sights():
    return [
        box("gunmetal", (0.005, 0.01, 0.01), (-0.0075, -0.05, 0.105)),
        box("gunmetal", (0.005, 0.01, 0.01), (0.0075, -0.05, 0.105)),
        box("gunmetal", (0.006, 0.008, 0.016), (0.0, 0.55, 0.102)),
        box("sodium_amber_lamp", (0.004, 0.001, 0.004), (0.0, 0.5455, 0.1085)),
    ]


def trigger():
    return [side("polymer_black", [(0.006, 0.016), (0.018, 0.016), (0.015, 0.0), (0.024, -0.012),
                                   (0.017, -0.014), (0.005, -0.002)], 0.008)]


def shell():
    return [rod("sign_red", (0.0, 0.035, -0.006), (0.0, 0.08, -0.006), 0.0095, 8),
            rod("brass", (0.0, 0.02, -0.006), (0.0, 0.035, -0.006), 0.0102, 8)]


def along(*frames):
    return keys(*[(f, (0.0, -back, 0.0)) for f, back in frames])


# The shell hides inside the receiver except while one is being loaded.
HIDDEN = (0.0, 0.0, 0.034)


def hide(length):
    return keys((0, HIDDEN), (length, HIDDEN))


ANIMATIONS = {
    "draw": (18, {"Breaker": keys((0, (0.04, -0.06, -0.24), (-52, -30, 16)),
                                  (10, (0, 0, 0.012), (8, 5, -2)), (18, (0, 0, 0))),
                  "BreakerShell": hide(18)}),
    "holster": (14, {"Breaker": keys((0, (0, 0, 0)), (14, (0.05, -0.07, -0.26), (-55, -28, 15))),
                     "BreakerShell": hide(14)}),
    # Recoil, then rack the pump
    "fire": (24, {
        "Breaker": keys((0, (0, 0, 0)), (2, (0, -0.045, 0.014), (11, 2, -1)),
                        (7, (0, -0.012, 0.004), (3, 0, 0)), (12, (0, -0.004, 0), (4, 12, 3)),
                        (18, (0, 0, 0), (2, 8, 2)), (24, (0, 0, 0))),
        "BreakerPump": along((0, 0), (8, 0), (13, 0.07), (15, 0.07), (20, 0), (24, 0)),
        "BreakerTrigger": keys((0, (0, 0, 0)), (1, (0, 0, 0), (-18, 0, 0)), (5, (0, 0, 0))),
        "BreakerShell": hide(24),
    }),
    # One shell: roll the gun, lift it to the port and thumb it in
    "reload": (15, {
        "Breaker": keys((0, (0, 0, 0)), (4, (-0.01, -0.01, 0.02), (14, -26, -4)),
                        (10, (-0.01, -0.01, 0.02), (14, -26, -4)), (15, (0, 0, 0))),
        "BreakerShell": keys((0, HIDDEN), (1, (0.0, -0.05, -0.12)), (7, (0.0, -0.006, -0.012)),
                             (10, (0.0, 0.03, 0.0)), (11, HIDDEN), (15, HIDDEN)),
    }),
    "inspect": (90, {"Breaker": keys(
        (0, (0, 0, 0)), (18, (-0.03, 0, 0.03), (8, 55, 20)), (38, (-0.028, 0, 0.034), (12, 62, 24)),
        (56, (0.03, -0.01, 0.025), (10, -52, -22)), (74, (0.028, -0.01, 0.028), (14, -58, -25)),
        (90, (0, 0, 0))), "BreakerShell": hide(90)}),
}


def build():
    mesh_utils.reset_scene()
    meshes = [
        assemble("Breaker", receiver()),
        assemble("BreakerBarrel", barrel(), SOCKETS["socket_barrel"]),
        assemble("BreakerPump", pump(), (0.0, 0.29, 0.03)),
        assemble("BreakerStock", stock(), SOCKETS["socket_stock"]),
        assemble("BreakerSights", sights(), SOCKETS["socket_optic"]),
        assemble("BreakerTrigger", trigger(), (0.0, 0.012, 0.016)),
        assemble("BreakerShell", shell(), (0.0, 0.05, -0.006)),
    ]
    objects = finish("Breaker", meshes, SOCKETS, ANIMATIONS)
    export.export_glb("weapon", "breaker_base", objects, "weapon_view", animation_mode="NLA_TRACKS")
    preview.render_preview("weapon_breaker_base", target=(0.0, 0.1, 0.02), distance=1.25)


build()
