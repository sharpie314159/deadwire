"""Quest items and secrets on Lantern Row. Origins at the base centre."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from lib import export, mesh_utils, preview  # noqa: E402
from lib.gunsmith import assemble, box, rod  # noqa: E402


def block(swatch, x, y, z):
    return box(swatch, (x[1] - x[0], y[1] - y[0], z[1] - z[0]),
               ((x[0] + x[1]) / 2, (y[0] + y[1]) / 2, (z[0] + z[1]) / 2))


def data_shard():
    return [block("dark_steel", (-0.16, 0.16), (-0.12, 0.12), (0, 0.9)),
            block("neon_magenta", (-0.05, 0.05), (-0.015, 0.015), (0.98, 1.2)),
            block("white_hot", (-0.015, 0.015), (-0.02, 0.02), (1.02, 1.16))]


def uplink_dish():
    return [rod("dark_steel", (0, 0, 0), (0, 0, 1.2), 0.07, 6),
            rod("worn_steel", (0, 0.02, 1.35), (0, -0.14, 1.48), 0.55, 10),
            rod("gunmetal", (0, -0.14, 1.48), (0, -0.4, 1.7), 0.015, 6),
            block("sign_red", (-0.05, 0.05), (-0.44, -0.36), (1.68, 1.76))]


def terminal():
    return [block("dark_steel", (-0.25, 0.25), (-0.2, 0), (0, 0.9)),
            block("gunmetal", (-0.28, 0.28), (-0.26, 0), (0.9, 1.35)),
            block("neon_cyan", (-0.2, 0.2), (-0.27, -0.26), (1.0, 1.26))]


def neon_cat():
    parts = [block("neon_magenta", (-0.07, 0.07), (-0.05, 0.05), (0, 0.14)),
             block("neon_magenta", (-0.06, 0.06), (-0.06, 0.05), (0.14, 0.24)),
             block("white_hot", (-0.035, -0.015), (-0.065, -0.06), (0.19, 0.21)),
             block("white_hot", (0.015, 0.035), (-0.065, -0.06), (0.19, 0.21))]
    for x in (-0.055, 0.025):
        parts.append(block("neon_magenta", (x, x + 0.03), (-0.04, 0.02), (0.24, 0.29)))
    return parts


def lantern():
    return [rod("polymer_black", (0, 0, 0.3), (0, 0, 0.34), 0.1, 8),
            rod("sign_red", (0, 0, 0.04), (0, 0, 0.3), 0.14, 8),
            rod("lamp_yellow_lamp", (0, 0, 0.1), (0, 0, 0.24), 0.145, 8),
            rod("polymer_black", (0, 0, 0), (0, 0, 0.04), 0.09, 8),
            rod("rust", (0, 0, 0.34), (0, 0, 0.6), 0.008, 4)]


def jukebox():
    return [block("brick", (-0.4, 0.4), (-0.35, 0), (0, 1.15)),
            rod("brick", (-0.4, -0.175, 1.15), (0.4, -0.175, 1.15), 0.175, 10),
            block("neon_violet", (-0.36, -0.3), (-0.37, -0.35), (0.1, 1.1)),
            block("neon_violet", (0.3, 0.36), (-0.37, -0.35), (0.1, 1.1)),
            block("lamp_yellow_lamp", (-0.24, 0.24), (-0.37, -0.35), (0.8, 1.05)),
            block("polymer_black", (-0.24, 0.24), (-0.37, -0.35), (0.15, 0.65))]


def note():
    return [block("paper_cream", (-0.12, 0.12), (-0.015, 0), (1.2, 1.5)),
            block("sign_red", (-0.02, 0.02), (-0.025, -0.015), (1.45, 1.49))]


def part():
    return [block("dark_steel", (-0.2, 0.2), (-0.12, 0.12), (0.7, 0.76)),
            block("wire_copper", (-0.14, 0.14), (-0.06, 0.06), (0.76, 0.86)),
            block("neon_cyan", (-0.15, 0.15), (-0.02, 0.02), (0.8, 0.83)),
            rod("steel", (0, 0, 0), (0, 0, 0.7), 0.04, 6)]


PROPS = {
    "data_shard": data_shard, "uplink_dish": uplink_dish, "log_terminal": terminal,
    "neon_cat": neon_cat, "red_lantern": lantern, "jukebox": jukebox, "lore_note": note,
    "lance_part": part,
}


def build():
    for name, piece in PROPS.items():
        mesh_utils.reset_scene()
        obj = assemble("".join(word.title() for word in name.split("_")), piece())
        export.export_glb("prop", name, [obj], "prop_small")
        preview.render_preview(f"prop_{name}", target=(0.0, -0.1, 0.7), distance=4.0)


build()
