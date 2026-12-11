"""Map stations and hazard placeholders. Origins at the base centre, fronts facing -Y."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from lib import export, mesh_utils, preview  # noqa: E402
from lib.gunsmith import assemble, box, rod, side  # noqa: E402


def block(swatch, x, y, z):
    return box(swatch, (x[1] - x[0], y[1] - y[0], z[1] - z[0]),
               ((x[0] + x[1]) / 2, (y[0] + y[1]) / 2, (z[0] + z[1]) / 2))


def shutter():
    """Fills a 2.4 m doorway to the ceiling."""
    parts = [block("gunmetal", (-1.2, 1.2), (-0.06, 0.06), (0, 3.5))]
    for i in range(9):
        z = 0.12 + i * 0.36
        for y in ((-0.085, -0.06), (0.06, 0.085)):
            parts.append(block("steel", (-1.18, 1.18), y, (z, z + 0.22)))
    for y in ((-0.092, -0.085), (0.085, 0.092)):
        parts.append(block("sodium_amber", (-0.5, 0.5), y, (1.2, 1.42)))
    return parts


def power_switch():
    return [block("dark_steel", (-0.35, 0.35), (-0.18, 0), (0.7, 1.8)),
            block("steel", (-0.3, 0.3), (-0.2, -0.18), (0.75, 1.75)),
            block("polymer_black", (-0.05, 0.05), (-0.23, -0.2), (0.95, 1.45)),
            rod("rust", (-0.28, -0.06, 1.8), (-0.28, -0.06, 3.4), 0.04, 6),
            rod("rust", (0.28, -0.06, 1.8), (0.28, -0.06, 3.4), 0.04, 6),
            block("sodium_amber", (-0.25, 0.25), (-0.21, -0.2), (1.55, 1.68))]


def lever():
    """Pivots at its origin; up is off."""
    return [rod("worn_steel", (0, 0, 0), (0, -0.05, 0.26), 0.022, 6),
            rod("sign_red", (-0.07, -0.055, 0.27), (0.07, -0.055, 0.27), 0.03, 6)]


def cache():
    parts = [block("dark_steel", (-0.75, 0.75), (-0.4, 0.4), (0, 0.55)),
             block("gunmetal", (-0.78, 0.78), (-0.43, 0.43), (0.55, 0.68)),
             block("neon_violet", (-0.7, 0.7), (-0.44, -0.43), (0.45, 0.5)),
             block("polymer_black", (-0.6, 0.6), (-0.28, 0.28), (0.68, 0.7))]
    for x in (-0.62, 0.52):
        parts.append(block("brass", (x, x + 0.1), (-0.445, -0.41), (0.05, 0.62)))
    for x in (-0.3, 0.0, 0.3):
        parts.append(block("sodium_amber_lamp", (x - 0.06, x + 0.06), (-0.405, -0.4), (0.2, 0.3)))
    return parts


def clinic():
    parts = [block("dark_steel", (-0.8, 0.8), (-0.12, 0), (0, 2.5)),
             block("gunmetal", (-0.8, -0.66), (-0.7, -0.12), (0, 2.5)),
             block("gunmetal", (0.66, 0.8), (-0.7, -0.12), (0, 2.5)),
             block("steel", (-0.85, 0.85), (-0.8, 0), (2.5, 2.66)),
             block("worn_steel", (-0.3, 0.3), (-0.5, -0.12), (0.6, 0.72)),
             rod("chrome", (0.35, -0.3, 1.9), (0.12, -0.55, 1.35), 0.025, 6),
             rod("chrome", (-0.35, -0.3, 1.9), (-0.16, -0.5, 1.5), 0.025, 6),
             block("neon_cyan", (-0.12, 0.12), (-0.135, -0.12), (1.45, 1.52)),
             block("neon_cyan", (-0.035, 0.035), (-0.135, -0.12), (1.36, 1.61))]
    return parts


def clinic_sign():
    return [block("neon_magenta", (-0.7, 0.7), (-0.82, -0.8), (2.53, 2.62))]


def puddle():
    return [rod("water_blue", (0, 0, 0.0), (0, 0, 0.012), 1.2, 10),
            rod("water_blue", (0.8, 0.5, 0.0), (0.8, 0.5, 0.011), 0.55, 8)]


def fuse_box():
    return [block("rust", (-0.3, 0.3), (-0.14, 0), (0.8, 1.6)),
            block("dark_steel", (-0.24, 0.24), (-0.16, -0.14), (0.86, 1.54)),
            block("spark_yellow", (-0.04, 0.04), (-0.17, -0.16), (1.1, 1.34)),
            rod("polymer_black", (-0.15, -0.07, 0.8), (-0.3, -0.1, 0), 0.025, 6),
            rod("wire_copper", (0.15, -0.07, 0.8), (0.28, -0.12, 0), 0.015, 6)]


def steam_vent():
    parts = [block("dark_steel", (-0.5, 0.5), (-0.5, 0.5), (0, 0.04))]
    for i in range(5):
        x = -0.4 + i * 0.2
        parts.append(block("worn_steel", (x - 0.04, x + 0.04), (-0.42, 0.42), (0.04, 0.06)))
    return parts


def gas_line():
    parts = [rod("sodium_amber", (-1.5, -0.1, 0.4), (1.5, -0.1, 0.4), 0.07, 8)]
    for x in (-1.2, 0.0, 1.2):
        parts.append(block("dark_steel", (x - 0.06, x + 0.06), (-0.2, 0), (0.28, 0.52)))
    parts.append(rod("sign_red", (0.5, -0.22, 0.4), (0.5, -0.18, 0.4), 0.14, 8))
    return parts


def fan():
    parts = [rod("gunmetal", (0, 0, 0), (0, 0, 0.5), 0.8, 10),
             rod("polymer_black", (0, 0, 0.5), (0, 0, 0.52), 0.68, 10)]
    for dx, dy in ((0.6, 0.12), (0.12, 0.6)):
        parts.append(block("worn_steel", (-dx, dx), (-dy, dy), (0.52, 0.54)))
    return parts


def bench():
    parts = [block("dark_steel", (-0.7, 0.7), (-0.6, 0), (0, 0.85)),
             block("steel", (-0.75, 0.75), (-0.65, 0), (0.85, 0.95)),
             block("gunmetal", (-0.6, 0.6), (-0.12, 0), (0.95, 1.9)),
             block("neon_magenta", (-0.5, 0.5), (-0.14, -0.12), (1.6, 1.68)),
             block("neon_cyan", (-0.5, 0.5), (-0.67, -0.65), (0.5, 0.55))]
    for x in (-0.5, 0.5):
        parts.append(rod("chrome", (x, -0.15, 1.8), (x * 0.5, -0.4, 1.3), 0.03, 6))
        parts.append(block("neon_magenta", (x * 0.5 - 0.05, x * 0.5 + 0.05), (-0.45, -0.35), (1.2, 1.3)))
    return parts


# name: (parts, category budget)
def coolant():
    return [rod("fluid_cyan", (0, 0, 0.0), (0, 0, 0.012), 1.2, 10),
            rod("white_hot", (-0.6, 0.4, 0.0), (-0.6, 0.4, 0.014), 0.35, 8),
            rod("steel", (0.9, -0.5, 0.0), (0.9, -0.5, 0.35), 0.1, 6)]


def busbar():
    parts = [block("dark_steel", (-0.7, 0.7), (-0.18, 0.18), (0, 0.06))]
    for x in (-0.5, 0.0, 0.5):
        parts.append(block("wire_copper", (x - 0.07, x + 0.07), (-0.16, 0.16), (0.06, 0.16)))
        parts.append(block("spark_yellow", (x - 0.02, x + 0.02), (-0.12, 0.12), (0.16, 0.18)))
    return parts


def wind():
    parts = [block("gunmetal", (-0.6, 0.6), (-0.12, 0), (0.4, 1.8)),
             block("polymer_black", (-0.5, 0.5), (-0.14, -0.12), (0.5, 1.7))]
    for z in (0.7, 1.0, 1.3, 1.6):
        parts.append(block("air_mint", (-0.46, 0.46), (-0.16, -0.14), (z, z + 0.05)))
    return parts


def lightning_rod():
    return [rod("dark_steel", (0, 0, 0), (0, 0, 0.25), 0.3, 8),
            rod("chrome", (0, 0, 0.25), (0, 0, 2.9), 0.04, 6),
            rod("electric_white", (0, 0, 2.9), (0, 0, 3.2), 0.07, 6),
            rod("wire_copper", (0, 0, 1.4), (0, 0, 1.5), 0.14, 8)]


def fuel_drum():
    return [rod("sign_red", (0, -0.35, 0), (0, -0.35, 1.0), 0.33, 10),
            rod("dark_steel", (0, -0.35, 0.3), (0, -0.35, 0.36), 0.345, 10),
            rod("dark_steel", (0, -0.35, 0.7), (0, -0.35, 0.76), 0.345, 10),
            block("spark_yellow", (-0.1, 0.1), (-0.69, -0.67), (0.45, 0.65))]


def gas_pocket():
    return [block("rust", (-0.3, 0.3), (-0.16, 0), (0.3, 1.2)),
            rod("fire_orange", (0, -0.2, 0.75), (0, -0.2, 0.85), 0.18, 8),
            rod("worn_steel", (-0.3, -0.1, 0.9), (0.3, -0.1, 0.9), 0.07, 6)]


def sprinkler():
    parts = [rod("water_blue", (0, 0, 0.0), (0, 0, 0.01), 1.1, 10),
             rod("chrome", (0, 0, 0), (0, 0, 0.45), 0.05, 6),
             rod("brass", (0, 0, 0.45), (0, 0, 0.55), 0.12, 8)]
    return parts


def laser():
    parts = []
    for x in (-0.9, 0.9):
        parts.append(block("dark_steel", (x - 0.12, x + 0.12), (-0.12, 0.12), (0, 0.9)))
    for z in (0.35, 0.65):
        parts.append(block("sign_red", (-0.8, 0.8), (-0.015, 0.015), (z, z + 0.025)))
    return parts


PROPS = {
    "shutter": (shutter, "prop_large"), "power_switch": (power_switch, "prop_small"),
    "power_lever": (lever, "prop_small"), "supply_cache": (cache, "prop_small"),
    "clinic_booth": (clinic, "prop_small"), "clinic_sign": (clinic_sign, "prop_small"),
    "hazard_puddle": (puddle, "prop_small"), "hazard_fuse_box": (fuse_box, "prop_small"),
    "hazard_steam_vent": (steam_vent, "prop_small"), "hazard_gas_line": (gas_line, "prop_small"),
    "hazard_fan": (fan, "prop_small"),
    "hazard_coolant": (coolant, "prop_small"), "hazard_busbar": (busbar, "prop_small"),
    "hazard_wind": (wind, "prop_small"), "hazard_lightning_rod": (lightning_rod, "prop_small"),
    "hazard_fuel_drum": (fuel_drum, "prop_small"), "hazard_gas_pocket": (gas_pocket, "prop_small"),
    "hazard_sprinkler": (sprinkler, "prop_small"), "hazard_laser": (laser, "prop_small"), "overclock_bench": (bench, "prop_small"),
}


def build():
    for name, (piece, budget) in PROPS.items():
        mesh_utils.reset_scene()
        obj = assemble("".join(word.title() for word in name.split("_")), piece())
        export.export_glb("prop", name, [obj], budget)
        preview.render_preview(f"prop_{name}", target=(0.0, -0.2, 1.0), distance=6.0)


build()
