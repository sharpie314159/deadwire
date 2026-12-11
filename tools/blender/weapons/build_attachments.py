"""Gunsmith parts. Origins at the weapon socket, pointing +Y."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from lib import export, mesh_utils, preview  # noqa: E402
from lib.gunsmith import assemble, box, rod  # noqa: E402


def frame(swatch, width, low, high, y, depth):
    """An open window to aim through."""
    return [box(swatch, (0.004, depth, high - low), (x, y, (low + high) / 2)) for x in
            (-width / 2, width / 2)] + [box(swatch, (width + 0.004, depth, 0.004), (0, y, z))
                                        for z in (low, high)]


def pinhole_reflex():
    return [box("dark_steel", (0.03, 0.05, 0.008), (0, 0, 0.004)),
            *frame("gunmetal", 0.026, 0.01, 0.038, 0.016, 0.006),
            box("neon_cyan", (0.008, 0.004, 0.003), (0, -0.026, 0.006))]


def lantern_holo():
    return [box("dark_steel", (0.036, 0.08, 0.012), (0, 0, 0.006)),
            *frame("gunmetal", 0.032, 0.014, 0.048, 0.012, 0.03),
            box("sodium_amber", (0.004, 0.03, 0.006), (0.02, -0.02, 0.008))]


def scope(length, radius, height):
    def parts():
        return [box("dark_steel", (0.014, 0.05, height), (0, 0, height / 2)),
                rod("gunmetal", (0, -length / 2, height), (0, length / 2, height), radius, 8),
                rod("dark_steel", (0, length / 2 - 0.02, height), (0, length / 2 + 0.01, height),
                    radius * 1.35, 8),
                rod("neon_cyan", (0, -length / 2 - 0.002, height), (0, -length / 2, height),
                    radius * 0.8, 8)]
    return parts


def flash_hider():
    return [rod("dark_steel", (0, -0.005, 0), (0, 0.035, 0), 0.012, 6),
            rod("polymer_black", (0, 0.035, 0), (0, 0.05, 0), 0.015, 6)]


def compensator():
    return [box("gunmetal", (0.03, 0.055, 0.028), (0, 0.022, 0)),
            *[box("polymer_black", (0.032, 0.006, 0.014), (0, y, 0.01)) for y in (0.012, 0.03)]]


def hush_can():
    return [rod("polymer_black", (0, -0.005, 0), (0, 0.17, 0), 0.022, 10),
            rod("dark_steel", (0, 0.02, 0), (0, 0.032, 0), 0.0235, 10)]


def choke():
    return [rod("worn_steel", (0, -0.005, 0), (0, 0.05, 0), 0.019, 8),
            rod("rust", (0, 0.04, 0), (0, 0.052, 0), 0.021, 8)]


def angled_grip():
    return [box("polymer_black", (0.022, 0.07, 0.012), (0, 0, -0.006)),
            rod("polymer_black", (0, 0.025, -0.008), (0, -0.025, -0.045), 0.011, 6)]


def vertical_grip():
    return [box("polymer_black", (0.024, 0.04, 0.01), (0, 0, -0.005)),
            rod("polymer_black", (0, 0, -0.008), (0, -0.006, -0.075), 0.013, 8)]


def bipod():
    return [box("dark_steel", (0.03, 0.03, 0.014), (0, 0, -0.007))] + [
        rod("steel", (x * 0.012, 0, -0.012), (x * 0.07, 0.015, -0.11), 0.006, 6) for x in (-1, 1)]


def flashlight():
    return [rod("gunmetal", (0, -0.035, -0.018), (0, 0.035, -0.018), 0.016, 8),
            rod("lamp_yellow_lamp", (0, 0.035, -0.018), (0, 0.038, -0.018), 0.013, 8),
            box("dark_steel", (0.012, 0.03, 0.01), (0, 0, -0.004))]


PARTS = {
    "pinhole_reflex": pinhole_reflex, "lantern_holo": lantern_holo,
    "fieldscope": scope(0.15, 0.018, 0.03), "hexglass": scope(0.22, 0.021, 0.034),
    "flash_hider": flash_hider, "compensator": compensator, "hush_can": hush_can,
    "choke": choke, "angled_grip": angled_grip, "vertical_grip": vertical_grip,
    "bipod": bipod, "flashlight": flashlight,
}


def build():
    for name, piece in PARTS.items():
        mesh_utils.reset_scene()
        obj = assemble("".join(word.title() for word in name.split("_")), piece())
        export.export_glb("attachment", name, [obj], "attachment")
        preview.render_preview(f"attachment_{name}", target=(0.0, 0.02, 0.0), distance=0.6)


build()
