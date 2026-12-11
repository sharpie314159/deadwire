"""Tally 9 pistol kit. Origin at the grip, barrel pointing +Y (forward in Godot).

Same family as the Hornet: flat grey panels, black recesses, amber status lights and a
cream unit marking. Slide, magazine, trigger and sights are separate so they can move or
be replaced.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from lib import export, mesh_utils, preview  # noqa: E402
from lib.gunsmith import assemble, box, finish, inlay, keys, rod, side  # noqa: E402

SOCKETS = {
    "socket_optic": (0.0, 0.0, 0.088),
    "socket_muzzle": (0.0, 0.165, 0.064),
    "socket_barrel": (0.0, 0.15, 0.064),
    "socket_underbarrel": (0.0, 0.09, 0.022),
    "socket_mag": (0.0, -0.03, -0.095),
    "socket_stock": (0.0, -0.075, 0.03),
}


def frame():
    parts = [
        side("steel", [(-0.062, 0.016), (0.13, 0.016), (0.145, 0.03), (0.145, 0.044),
                       (-0.07, 0.044), (-0.075, 0.032)], 0.036, bevel=0.002),
        # Grip, raked back, with black panels
        side("gunmetal", [(-0.05, 0.018), (0.012, 0.018), (-0.012, -0.092), (-0.07, -0.092)],
             0.034, bevel=0.004),
        *inlay("polymer_black", [(-0.038, -0.004), (-0.002, -0.004), (-0.02, -0.078),
                                 (-0.054, -0.078)], 0.0172),
        # Trigger guard
        side("gunmetal", [(0.012, -0.022), (0.06, -0.02), (0.062, -0.012), (0.01, -0.014)], 0.012),
        side("gunmetal", [(0.054, -0.018), (0.062, -0.018), (0.07, 0.018), (0.06, 0.018)], 0.012),
        # Forward rail block
        side("polymer_black", [(0.07, 0.016), (0.13, 0.016), (0.128, 0.006), (0.074, 0.006)], 0.028),
    ]
    parts += inlay("sodium_amber_lamp", [(0.082, 0.025), (0.122, 0.025), (0.122, 0.034),
                                         (0.082, 0.034)], 0.0182)
    return parts


def slide():
    parts = [
        side("worn_steel", [(-0.072, 0.044), (0.15, 0.044), (0.15, 0.074), (0.138, 0.086),
                            (-0.062, 0.086), (-0.072, 0.074)], 0.042, bevel=0.003),
        # Flat black top, as on the Hornet's rail
        side("polymer_black", [(-0.05, 0.086), (0.128, 0.086), (0.126, 0.089), (-0.048, 0.089)],
             0.02),
        rod("gunmetal", (0.0, 0.148, 0.064), (0.0, 0.163, 0.064), 0.009),
        rod("polymer_black", (0.0, 0.1625, 0.064), (0.0, 0.1655, 0.064), 0.0045),
        # Ammo status display facing the player
        box("sodium_amber_lamp", (0.016, 0.002, 0.005), (0.0, -0.0725, 0.062)),
    ]
    # Cocking serrations and the unit marking
    for y in (-0.058, -0.044, -0.03):
        parts += inlay("polymer_black", [(y, 0.05), (y + 0.006, 0.05), (y + 0.01, 0.08),
                                         (y + 0.004, 0.08)], 0.0215)
    for y in (0.058, 0.074):
        parts += inlay("retro_cream", [(y, 0.052), (y + 0.008, 0.052), (y + 0.018, 0.068),
                                       (y + 0.01, 0.068)], 0.0214)
    return parts


def sights():
    parts = []
    for flank in (-1.0, 1.0):
        parts.append(box("gunmetal", (0.006, 0.012, 0.012), (0.0095 * flank, -0.056, 0.095)))
    parts.append(box("polymer_black", (0.004, 0.01, 0.012), (0.0, 0.132, 0.095)))
    parts.append(box("sodium_amber_lamp", (0.003, 0.001, 0.003), (0.0, 0.1268, 0.0995)))
    return parts


def magazine():
    return [
        side("gunmetal", [(-0.045, -0.004), (-0.008, -0.004), (-0.028, -0.092), (-0.065, -0.092)],
             0.024),
        side("worn_steel", [(-0.074, -0.092), (-0.012, -0.092), (-0.016, -0.104),
                            (-0.078, -0.104)], 0.036, bevel=0.002),
    ]


def trigger():
    return [side("polymer_black", [(0.022, 0.018), (0.032, 0.018), (0.03, 0.002), (0.038, -0.01),
                                   (0.032, -0.012), (0.021, 0.0)], 0.007)]


def swap(length, extra=()):
    """The gun cants over while the magazine drops out and a fresh one goes in."""
    return keys((0, (0, 0, 0)), (6, (-0.01, -0.01, 0.015), (12, 30, 6)),
                (24, (-0.008, -0.01, 0.012), (10, 26, 5)), (28, (0.01, -0.01, 0.022), (15, 20, 4)),
                (32, (-0.004, -0.006, 0.008), (8, 22, 4)), *extra, (length, (0, 0, 0)))


def mag_swap(length):
    return keys((0, (0, 0, 0)), (7, (0, 0, 0)), (11, (0, -0.012, -0.07), (-6, 0, 0)),
                (15, (0, -0.05, -0.33), (-30, 0, 0)), (19, (0, 0.0, -0.3), (20, 0, 0)),
                (25, (0, -0.008, -0.045), (0, 0, 0)), (28, (0, 0.001, 0.004), (0, 0, 0)),
                (30, (0, 0, 0)), (length, (0, 0, 0)))


def travel(*frames):
    return keys(*[(f, (0.0, -back, 0.0)) for f, back in frames])


ANIMATIONS = {
    "draw": (14, {"Tally9": keys((0, (0.03, -0.05, -0.2), (-50, -30, 16)),
                                 (8, (0, 0, 0.01), (8, 5, -2)), (14, (0, 0, 0)))}),
    "holster": (10, {"Tally9": keys((0, (0, 0, 0)), (10, (0.04, -0.05, -0.2), (-55, -28, 14)))}),
    "fire": (6, {
        "Tally9": keys((0, (0, 0, 0)), (1, (0, -0.014, 0.006), (7, 1, 0)),
                       (3, (0, -0.004, 0.002), (2, 0, 0)), (6, (0, 0, 0))),
        "Tally9Slide": travel((0, 0), (1, 0.04), (3, 0.012), (4, 0), (6, 0)),
        "Tally9Trigger": keys((0, (0, 0, 0)), (1, (0, 0, 0), (-18, 0, 0)), (3, (0, 0, 0), (-18, 0, 0)),
                              (6, (0, 0, 0))),
    }),
    "reload": (40, {"Tally9": swap(40), "Tally9Mag": mag_swap(40)}),
    "reload_empty": (48, {
        "Tally9": swap(48, [(40, (0.0, 0.006, 0.004), (4, -10, -2))]),
        "Tally9Mag": mag_swap(48),
        "Tally9Slide": travel((0, 0.03), (36, 0.03), (39, 0.045), (42, 0), (44, 0.003), (48, 0)),
    }),
    "inspect": (80, {"Tally9": keys(
        (0, (0, 0, 0)), (16, (-0.025, 0, 0.025), (8, 60, 20)), (34, (-0.022, 0, 0.028), (12, 66, 24)),
        (50, (0.025, -0.01, 0.02), (10, -55, -22)), (66, (0.022, -0.01, 0.024), (14, -60, -25)),
        (80, (0, 0, 0)))}),
}


def build():
    mesh_utils.reset_scene()
    meshes = [
        assemble("Tally9", frame()),
        assemble("Tally9Slide", slide(), (0.0, 0.0, 0.064)),
        assemble("Tally9Mag", magazine(), SOCKETS["socket_mag"]),
        assemble("Tally9Trigger", trigger(), (0.0, 0.027, 0.018)),
        assemble("Tally9Sights", sights(), SOCKETS["socket_optic"]),
    ]
    # The sights ride on the slide, so they are parented to it after the kit is built.
    objects = finish("Tally9", meshes, SOCKETS, ANIMATIONS)
    sights_part, slide_part = meshes[4], meshes[1]
    sights_part.parent = slide_part
    sights_part.location = (0.0, 0.0, SOCKETS["socket_optic"][2] - 0.064)
    export.export_glb("weapon", "tally9_base", objects, "weapon_view", animation_mode="NLA_TRACKS")
    preview.render_preview("weapon_tally9_base", target=(0.0, 0.03, 0.01), distance=0.62)


build()
