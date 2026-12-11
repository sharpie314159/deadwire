"""Longhaul, Meridian Carbine, Grinder, Hammerfall and Flux Launcher in the Hornet's style.

Each is a weapon kit: body, magazine, moving action, stock and sights, with sockets.
Origin at the grip, barrel pointing +Y (forward in Godot).
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from lib import export, mesh_utils, preview  # noqa: E402
from lib.gunsmith import assemble, box, finish, inlay, keys, rod, side  # noqa: E402


def rect(swatch, y0, y1, z0, z1, width, bevel=0.0, x=0.0):
    return side(swatch, [(y0, z0), (y1, z0), (y1, z1), (y0, z1)], width, x, bevel)


def slashes(y, z, half_width):
    """The unit marking every weapon carries."""
    parts = []
    for start in (y, y + 0.018):
        parts += inlay("retro_cream", [(start, z), (start + 0.008, z), (start + 0.02, z + 0.022),
                                       (start + 0.012, z + 0.022)], half_width)
    return parts


def lamp(y0, y1, z, half_width):
    return inlay("sodium_amber_lamp", [(y0, z), (y1, z), (y1, z + 0.009), (y0, z + 0.009)],
                 half_width)


def grip(width=0.036):
    return [
        side("gunmetal", [(-0.05, 0.016), (0.01, 0.016), (-0.018, -0.095), (-0.074, -0.095)],
             width, bevel=0.004),
        *inlay("polymer_black", [(-0.04, -0.006), (-0.006, -0.006), (-0.026, -0.08),
                                 (-0.06, -0.08)], width / 2 + 0.0002),
        side("gunmetal", [(0.008, -0.026), (0.062, -0.024), (0.064, -0.015), (0.006, -0.017)], 0.012),
        side("gunmetal", [(0.056, -0.022), (0.065, -0.022), (0.072, 0.016), (0.062, 0.016)], 0.012),
    ]


def trigger_part():
    return [side("polymer_black", [(0.02, 0.016), (0.031, 0.016), (0.028, 0.0), (0.037, -0.012),
                                   (0.03, -0.015), (0.019, -0.002)], 0.008)]


def posts(rear_y, front_y, z):
    """Notch and post with the sight line at z + 0.006."""
    return [
        box("gunmetal", (0.006, 0.01, 0.012), (-0.009, rear_y, z)),
        box("gunmetal", (0.006, 0.01, 0.012), (0.009, rear_y, z)),
        box("polymer_black", (0.004, 0.008, 0.012), (0.0, front_y, z)),
        box("sodium_amber_lamp", (0.003, 0.001, 0.003), (0.0, front_y - 0.005, z + 0.004)),
    ]


def longhaul():
    body = grip() + [
        rect("worn_steel", -0.08, 0.2, 0.016, 0.075, 0.046, 0.003),
        rect("steel", 0.2, 0.4, 0.024, 0.062, 0.04, 0.003),
        rod("gunmetal", (0, 0.2, 0.062), (0, 0.66, 0.062), 0.012),
        rect("polymer_black", 0.655, 0.7, 0.045, 0.08, 0.036, 0.002),
        rect("polymer_black", -0.06, 0.18, 0.075, 0.08, 0.02),
        *slashes(0.11, 0.028, 0.0235), *lamp(0.23, 0.33, 0.036, 0.0205),
        # Scope tube on two rings, with a lit objective
        rect("gunmetal", -0.02, 0.0, 0.08, 0.1, 0.016), rect("gunmetal", 0.11, 0.13, 0.08, 0.1, 0.016),
        rod("polymer_black", (0, -0.07, 0.116), (0, 0.17, 0.116), 0.019),
        rod("dark_steel", (0, 0.17, 0.116), (0, 0.21, 0.116), 0.025),
        rod("neon_cyan", (0, -0.073, 0.116), (0, -0.07, 0.116), 0.012),
    ]
    action = [rod("worn_steel", (0.02, -0.01, 0.062), (0.055, -0.016, 0.05), 0.006, 6),
              rod("polymer_black", (0.05, -0.015, 0.052), (0.064, -0.018, 0.046), 0.011, 6)]
    magazine = [side("gunmetal", [(0.06, 0.02), (0.14, 0.02), (0.132, -0.06), (0.07, -0.056)], 0.03,
                     bevel=0.003)]
    stock = [
        side("steel", [(-0.08, 0.016), (-0.08, 0.07), (-0.2, 0.078), (-0.34, 0.07),
                       (-0.34, -0.05), (-0.28, -0.056), (-0.18, 0.006)], 0.042, bevel=0.004),
        rect("polymer_black", -0.36, -0.34, -0.052, 0.072, 0.048, 0.002),
        rect("polymer_black", -0.25, -0.13, 0.076, 0.092, 0.03, 0.003),
    ]
    return dict(body=body, action=action, mag=magazine, stock=stock, sights=posts(-0.065, 0.62, 0.082))


def meridian():
    body = grip() + [
        rect("steel", -0.08, 0.2, 0.016, 0.082, 0.05, 0.003),
        side("worn_steel", [(0.2, 0.024), (0.4, 0.024), (0.38, 0.082), (0.2, 0.082)], 0.048,
             bevel=0.003),
        rect("polymer_black", -0.06, 0.37, 0.082, 0.09, 0.022),
        rod("gunmetal", (0, 0.39, 0.052), (0, 0.5, 0.052), 0.012),
        rect("polymer_black", 0.495, 0.53, 0.038, 0.067, 0.03, 0.002),
        *slashes(0.13, 0.03, 0.0255), *lamp(-0.05, 0.03, 0.036, 0.0255),
    ]
    for y in (0.23, 0.275, 0.32):
        body += inlay("polymer_black", [(y, 0.058), (y + 0.028, 0.058), (y + 0.02, 0.072),
                                        (y - 0.008, 0.072)], 0.0245)
    action = [box("gunmetal", (0.014, 0.022, 0.01), (0.03, 0.07, 0.068))]
    magazine = [side("gunmetal", [(0.075, 0.018), (0.145, 0.018), (0.165, -0.11), (0.1, -0.122)],
                     0.028, bevel=0.003),
                *inlay("sodium_amber_lamp", [(0.104, -0.04), (0.114, -0.04), (0.122, -0.09),
                                             (0.112, -0.09)], 0.0142)]
    stock = [side("gunmetal", [(-0.08, 0.026), (-0.08, 0.078), (-0.28, 0.074), (-0.28, -0.04),
                               (-0.23, -0.044), (-0.17, 0.026)], 0.036, bevel=0.003),
             rect("polymer_black", -0.298, -0.28, -0.042, 0.076, 0.042, 0.002)]
    return dict(body=body, action=action, mag=magazine, stock=stock, sights=posts(-0.045, 0.355, 0.096))


def grinder():
    body = grip(0.04) + [
        rect("steel", -0.09, 0.24, 0.016, 0.1, 0.072, 0.004),
        rect("dark_steel", 0.24, 0.42, 0.03, 0.09, 0.062, 0.004),
        rod("gunmetal", (0, 0.4, 0.066), (0, 0.62, 0.066), 0.019),
        rod("polymer_black", (0, 0.62, 0.066), (0, 0.66, 0.066), 0.027),
        rod("rust", (0, 0.42, 0.04), (0, 0.55, 0.04), 0.007, 6),
        rect("polymer_black", -0.06, 0.2, 0.1, 0.108, 0.03),
        # Carry handle
        rect("gunmetal", 0.26, 0.28, 0.09, 0.15, 0.012), rect("gunmetal", 0.38, 0.4, 0.09, 0.15, 0.012),
        rect("polymer_black", 0.26, 0.4, 0.14, 0.158, 0.024, 0.003),
        *slashes(0.14, 0.04, 0.0365), *lamp(-0.06, 0.04, 0.05, 0.0365),
    ]
    action = [box("worn_steel", (0.016, 0.03, 0.014), (0.043, 0.05, 0.076))]
    magazine = [rect("gunmetal", 0.05, 0.2, -0.13, 0.016, 0.1, 0.01, -0.012),
                rect("polymer_black", 0.065, 0.185, -0.115, -0.02, 0.006, 0.002, -0.065),
                rect("sodium_amber_lamp", 0.08, 0.17, -0.075, -0.063, 0.004, 0.0, -0.068),
                rect("brass", 0.07, 0.18, 0.012, 0.026, 0.05)]
    stock = [side("gunmetal", [(-0.09, 0.03), (-0.09, 0.09), (-0.3, 0.08), (-0.3, -0.06),
                               (-0.25, -0.064), (-0.18, 0.03)], 0.05, bevel=0.004),
             rect("polymer_black", -0.322, -0.3, -0.062, 0.082, 0.056, 0.002)]
    return dict(body=body, action=action, mag=magazine, stock=stock, sights=posts(-0.04, 0.58, 0.114))


def hammerfall():
    body = grip(0.04) + [
        rect("worn_steel", -0.05, 0.02, 0.016, 0.086, 0.036, 0.002),
        rect("worn_steel", 0.02, 0.1, 0.07, 0.086, 0.036),
        rect("worn_steel", 0.02, 0.1, 0.016, 0.028, 0.036),
        side("steel", [(0.1, 0.016), (0.25, 0.036), (0.25, 0.086), (0.1, 0.086)], 0.04, bevel=0.003),
        rod("polymer_black", (0, 0.2485, 0.068), (0, 0.253, 0.068), 0.01),
        rect("polymer_black", -0.03, 0.24, 0.086, 0.092, 0.016),
        *slashes(0.13, 0.048, 0.0205),
    ]
    action = [side("polymer_black", [(-0.068, 0.07), (-0.048, 0.062), (-0.044, 0.084),
                                     (-0.06, 0.098)], 0.012)]
    magazine = [rod("gunmetal", (0, 0.022, 0.049), (0, 0.098, 0.049), 0.027)]
    for x, z in ((0.0275, 0.049), (-0.0275, 0.049), (0.016, 0.027), (-0.016, 0.027)):
        magazine.append(rod("sodium_amber_lamp", (x * 0.98, 0.045, z), (x * 0.98, 0.075, z), 0.0035, 6))
    return dict(body=body, action=action, mag=magazine, stock=[], sights=posts(-0.03, 0.235, 0.096))


def flux_launcher():
    body = grip(0.042) + [
        rect("steel", -0.1, 0.12, 0.016, 0.07, 0.056, 0.004),
        rod("dark_steel", (0, -0.06, 0.108), (0, 0.46, 0.108), 0.05),
        rod("worn_steel", (0, 0.46, 0.108), (0, 0.5, 0.108), 0.062),
        rod("polymer_black", (0, 0.499, 0.108), (0, 0.503, 0.108), 0.038),
        rod("neon_magenta", (0, 0.14, 0.108), (0, 0.17, 0.108), 0.054),
        rod("neon_magenta", (0, 0.24, 0.108), (0, 0.27, 0.108), 0.054),
        rod("neon_magenta", (0, 0.34, 0.108), (0, 0.37, 0.108), 0.054),
        rect("gunmetal", 0.18, 0.24, -0.03, 0.062, 0.034, 0.004),
        *slashes(-0.01, 0.03, 0.0285), *lamp(-0.085, -0.03, 0.04, 0.0285),
    ]
    action = [box("worn_steel", (0.016, 0.05, 0.016), (0.056, -0.02, 0.108))]
    magazine = [rod("gunmetal", (0, 0.07, 0.016), (0, 0.07, -0.075), 0.034),
                rod("neon_magenta", (0, 0.07, -0.075), (0, 0.07, -0.083), 0.022)]
    stock = [rect("polymer_black", -0.2, -0.06, 0.06, 0.15, 0.06, 0.006),
             side("gunmetal", [(-0.1, 0.02), (-0.1, 0.05), (-0.2, 0.07), (-0.2, 0.02)], 0.03)]
    return dict(body=body, action=action, mag=magazine, stock=stock, sights=posts(-0.03, 0.43, 0.178))


def static_lance():
    """A salvaged rail of coils around a glowing core: the map's wonder weapon."""
    body = grip(0.04) + [
        rect("dark_steel", -0.09, 0.18, 0.016, 0.082, 0.056, 0.004),
        rod("white_hot", (0, 0.18, 0.062), (0, 0.55, 0.062), 0.009, 6),
        rect("gunmetal", 0.18, 0.56, 0.02, 0.034, 0.03),
        *slashes(-0.02, 0.03, 0.0285), *lamp(0.08, 0.15, 0.036, 0.0285),
    ]
    for y in (0.22, 0.3, 0.38, 0.46):
        body.append(rod("wire_copper", (0, y, 0.062), (0, y + 0.035, 0.062), 0.027, 8))
        body.append(rod("neon_cyan", (0, y + 0.012, 0.062), (0, y + 0.022, 0.062), 0.029, 8))
    for x in (-0.024, 0.024):
        body.append(rect("worn_steel", 0.5, 0.59, 0.05, 0.074, 0.008, 0.0, x))
    action = [box("worn_steel", (0.014, 0.03, 0.012), (0.036, 0.06, 0.068))]
    magazine = [rect("gunmetal", 0.06, 0.15, -0.07, 0.018, 0.05, 0.008),
                *inlay("neon_cyan", [(0.075, -0.05), (0.135, -0.05), (0.135, -0.02), (0.075, -0.02)], 0.0255)]
    stock = [side("steel", [(-0.09, 0.02), (-0.09, 0.075), (-0.28, 0.07), (-0.28, -0.04),
                            (-0.23, -0.044), (-0.17, 0.02)], 0.036, bevel=0.004)]
    return dict(body=body, action=action, mag=magazine, stock=stock, sights=posts(-0.05, 0.54, 0.096))


def travel(*frames):
    return keys(*[(f, (0.0, -back, 0.0)) for f, back in frames])


def animations(name, spec):
    """Draw, holster, fire, reload and inspect, shaped by the weapon's weight and action."""
    heavy, fire, back, reload = spec["heavy"], spec["fire"], spec["throw"], spec["reload"]
    body, action, mag = name, name + "Action", name + "Mag"
    fire_tracks = {body: keys((0, (0, 0, 0)), (2, (0, -0.02 - 0.03 * back, 0.004 + 0.01 * back),
                                               (4 + 10 * back, 2, -1)),
                              (max(6, fire // 2), (0, -0.004, 0.001), (1, 0, 0)), (fire, (0, 0, 0)))}
    kind = spec["action"]
    if kind == "bolt":
        fire_tracks[body] = keys((0, (0, 0, 0)), (2, (0, -0.05, 0.016), (12, 2, -1)),
                                 (9, (0, -0.008, 0.002), (2, 0, 0)), (16, (-0.008, 0, 0.012), (6, 26, 4)),
                                 (fire - 8, (-0.008, 0, 0.012), (6, 26, 4)), (fire, (0, 0, 0)))
        fire_tracks[action] = keys((0, (0, 0, 0)), (14, (0, 0, 0)), (18, (0, 0, 0.012)),
                                   (23, (0, -0.07, 0.012)), (28, (0, 0, 0.012)), (32, (0, 0, 0)),
                                   (fire, (0, 0, 0)))
    elif kind == "hammer":
        fire_tracks[action] = keys((0, (0, 0, 0)), (1, (0, 0, 0), (-30, 0, 0)), (fire, (0, 0, 0)))
        fire_tracks[mag] = keys((0, (0, 0, 0)), (fire, (0, 0, 0), (0, 60, 0)))
    else:
        fire_tracks[action] = travel((0, 0), (1, 0.035), (3, 0.008), (4, 0), (fire, 0))

    r = reload
    reload_tracks = {
        body: keys((0, (0, 0, 0)), (r * 0.15, (-0.012, -0.012, 0.02), (12, 30, 6)),
                   (r * 0.7, (-0.008, -0.01, 0.016), (10, 24, 5)),
                   (r * 0.78, (0.008, -0.01, 0.026), (15, 18, 4)), (r, (0, 0, 0))),
        mag: keys((0, (0, 0, 0)), (r * 0.18, (0, 0, 0)), (r * 0.3, (0, -0.02, -0.09), (-8, 0, 0)),
                  (r * 0.4, (0, -0.06, -0.34), (-30, 0, 0)), (r * 0.55, (0, 0, -0.3), (18, 0, 0)),
                  (r * 0.7, (0, -0.008, -0.04)), (r * 0.76, (0, 0, 0.004)), (r, (0, 0, 0))),
    }
    if kind == "hammer":
        # The cylinder swings out sideways instead of dropping.
        reload_tracks[mag] = keys((0, (0, 0, 0)), (r * 0.2, (0, 0, 0)),
                                  (r * 0.3, (-0.055, 0, -0.012), (0, 40, 0)),
                                  (r * 0.72, (-0.055, 0, -0.012), (0, 320, 0)),
                                  (r * 0.82, (0, 0, 0), (0, 360, 0)), (r, (0, 0, 0), (0, 360, 0)))
    drop = 0.2 + 0.06 * heavy
    return {
        "draw": (int(16 + 12 * heavy), {body: keys((0, (0.04, -0.06, -drop), (-52, -30, 16)),
                                                   (10 + 6 * heavy, (0, 0, 0.01), (7, 5, -2)),
                                                   (16 + 12 * heavy, (0, 0, 0)))}),
        "holster": (14, {body: keys((0, (0, 0, 0)), (14, (0.05, -0.07, -drop), (-55, -28, 15)))}),
        "fire": (fire, fire_tracks),
        "reload": (r, reload_tracks),
        "inspect": (90, {body: keys(
            (0, (0, 0, 0)), (18, (-0.03, 0, 0.03), (8, 55, 20)), (38, (-0.028, 0, 0.034), (12, 62, 24)),
            (56, (0.03, -0.01, 0.025), (10, -52, -22)), (74, (0.028, -0.01, 0.028), (14, -58, -25)),
            (90, (0, 0, 0)))}),
    }


WEAPONS = {
    "StaticLance": (static_lance, dict(muzzle=(0.59, 0.062), mag=(0.105, -0.07), optic=(0.04, 0.09),
                                       heavy=0.7, fire=18, throw=0.6, reload=90, action="slide")),
    "Longhaul": (longhaul, dict(muzzle=(0.7, 0.062), mag=(0.1, -0.058), optic=(0.05, 0.116),
                                heavy=0.6, fire=40, throw=1.0, reload=75, action="bolt")),
    "Meridian": (meridian, dict(muzzle=(0.53, 0.052), mag=(0.13, -0.11), optic=(0.08, 0.09),
                                heavy=0.4, fire=5, throw=0.2, reload=60, action="slide")),
    "Grinder": (grinder, dict(muzzle=(0.66, 0.066), mag=(0.125, -0.13), optic=(0.06, 0.108),
                              heavy=1.0, fire=5, throw=0.25, reload=140, action="slide")),
    "Hammerfall": (hammerfall, dict(muzzle=(0.253, 0.068), mag=(0.06, 0.049), optic=(0.04, 0.092),
                                    heavy=0.2, fire=14, throw=1.1, reload=70, action="hammer")),
    "FluxLauncher": (flux_launcher, dict(muzzle=(0.505, 0.108), mag=(0.07, -0.075),
                                         optic=(0.05, 0.16), heavy=0.9, fire=20, throw=0.9,
                                         reload=80, action="slide")),
}


def file_name(name):
    return "".join("_" + c.lower() if c.isupper() else c for c in name).lstrip("_")


def build():
    for name, (shape, spec) in WEAPONS.items():
        mesh_utils.reset_scene()
        parts = shape()
        muzzle_y, muzzle_z = spec["muzzle"]
        mag_y, mag_z = spec["mag"]
        sockets = {
            "socket_optic": (0.0, *spec["optic"]),
            "socket_muzzle": (0.0, muzzle_y, muzzle_z),
            "socket_barrel": (0.0, muzzle_y * 0.6, muzzle_z),
            "socket_underbarrel": (0.0, muzzle_y * 0.55, 0.01),
            "socket_mag": (0.0, mag_y, mag_z),
            "socket_stock": (0.0, -0.08, 0.045),
        }
        meshes = [assemble(name, parts["body"]),
                  assemble(name + "Mag", parts["mag"], sockets["socket_mag"]),
                  assemble(name + "Action", parts["action"], (0.0, 0.0, 0.062)),
                  assemble(name + "Sights", parts["sights"], sockets["socket_optic"]),
                  assemble(name + "Trigger", trigger_part(), (0.0, 0.026, 0.016))]
        if parts["stock"]:
            meshes.append(assemble(name + "Stock", parts["stock"], sockets["socket_stock"]))
        objects = finish(name, meshes, sockets, animations(name, spec))
        export.export_glb("weapon", file_name(name) + "_base", objects, "weapon_view",
                          animation_mode="NLA_TRACKS")
        preview.render_preview(f"weapon_{file_name(name)}_base", target=(0.0, 0.12, 0.02),
                               distance=1.45)


build()
