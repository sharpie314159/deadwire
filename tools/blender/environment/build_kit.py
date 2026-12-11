"""Modular kit on a 2 m grid, plus the barricade frame and plank.

Kit pieces have their origin at a grid corner (docs/ART_PIPELINE.md 3). Walls face -Y in
Blender with their back at y = 0; floors have their walking surface at z = 0.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from lib import export, mesh_utils, preview  # noqa: E402
from lib.gunsmith import assemble, box, rod, side  # noqa: E402


def block(swatch, x, y, z):
    """A box from (low, high) pairs."""
    return box(swatch, (x[1] - x[0], y[1] - y[0], z[1] - z[0]),
               ((x[0] + x[1]) / 2, (y[0] + y[1]) / 2, (z[0] + z[1]) / 2))


def floor():
    parts = [block("near_black_blue", (0, 2), (0, 2), (-0.04, -0.005))]
    for x in (0.0, 1.0):
        for y in (0.0, 1.0):
            parts.append(block("wet_asphalt", (x + 0.02, x + 0.98), (y + 0.02, y + 0.98), (-0.03, 0.0)))
    parts.append(block("dark_steel", (0.75, 1.25), (0.9, 1.1), (-0.01, 0.002)))
    return parts


def wall_panels(x0, x1):
    """Skirting, concrete panel, steel band and a conduit between two x positions."""
    return [
        block("wet_asphalt", (x0, x1), (-0.03, 0), (0.0, 3.5)),
        block("dark_steel", (x0, x1), (-0.07, -0.03), (0.0, 0.18)),
        block("steel", (x0 + 0.04, x1 - 0.04), (-0.05, -0.03), (0.22, 1.1)),
        block("gunmetal", (x0, x1), (-0.065, -0.03), (1.1, 1.22)),
        block("dark_steel", (x0, x1), (-0.05, -0.03), (3.28, 3.5)),
    ]


def wall():
    return wall_panels(0, 2) + [
        block("gunmetal", (0.0, 0.06), (-0.055, -0.03), (1.22, 3.28)),
        rod("rust", (0.0, -0.075, 2.86), (2.0, -0.075, 2.86), 0.035, 6),
        block("neon_cyan", (1.4, 1.7), (-0.058, -0.05), (2.4, 2.43)),
    ]


def wall_window():
    return (wall_panels(0, 0.1) + wall_panels(1.9, 2)
            + [block("steel", (0.1, 1.9), (-0.05, 0), (0, 0.9)),
               block("wet_asphalt", (0.1, 1.9), (-0.03, 0), (2.6, 3.5))])


def doorway():
    return (wall_panels(0, 0.3) + wall_panels(1.7, 2)
            + [block("wet_asphalt", (0.3, 1.7), (-0.03, 0), (2.5, 3.5)),
               block("dark_steel", (0.26, 0.34), (-0.1, 0), (0, 2.54)),
               block("dark_steel", (1.66, 1.74), (-0.1, 0), (0, 2.54)),
               block("neon_magenta", (0.34, 1.66), (-0.09, -0.05), (2.52, 2.56))])


def stairs():
    """Rises 1.4 m over 2 m towards +Y."""
    parts = []
    for i in range(7):
        y0, top = i * 2 / 7, (i + 1) * 0.2
        parts.append(block("steel", (0, 2), (y0, y0 + 2 / 7), (0, top)))
        parts.append(block("sodium_amber", (0.1, 1.9), (y0, y0 + 0.04), (top, top + 0.005)))
    return parts


def pillar():
    return [block("dark_steel", (0, 0.5), (0, 0.5), (0, 0.3)),
            block("steel", (0.06, 0.44), (0.06, 0.44), (0.3, 3.3)),
            block("dark_steel", (0, 0.5), (0, 0.5), (3.3, 3.5)),
            block("neon_cyan", (0.22, 0.28), (0.045, 0.06), (0.8, 2.6))]


def ledge():
    """A mantle ledge, 2 x 2 m and 1.4 m high, with a bright lip on every side."""
    parts = [block("wet_asphalt", (0.05, 1.95), (0.05, 1.95), (0, 1.3)),
             block("steel", (0, 2), (0, 2), (1.3, 1.4))]
    for x, y in (((0, 2), (-0.01, 0.01)), ((0, 2), (1.99, 2.01)),
                 ((-0.01, 0.01), (0, 2)), ((1.99, 2.01), (0, 2))):
        parts.append(block("sodium_amber_lamp", x, y, (1.32, 1.37)))
    return parts


def vault_block():
    """A 2 x 1 x 1 m counter to hop over."""
    parts = [block("dark_steel", (0.04, 1.96), (0.04, 0.96), (0, 0.9)),
             block("steel", (0, 2), (0, 1), (0.9, 1.0))]
    for y in ((0.025, 0.045), (0.955, 0.975)):
        for x in (0.2, 0.9, 1.6):
            parts.append(block("sodium_amber", (x, x + 0.2), y, (0.35, 0.65)))
    return parts


def barricade_frame():
    """Surrounds a 1.8 m window from sill (0.9) to lintel (2.6). Faces -Y into the room."""
    parts = []
    for x in (-0.98, 0.9):
        parts.append(block("rust", (x, x + 0.08), (-0.1, 0), (0.82, 2.68)))
        for z in (1.0, 1.75, 2.5):
            parts.append(block("worn_steel", (x - 0.02, x + 0.1), (-0.12, -0.1), (z - 0.04, z + 0.04)))
    parts += [block("rust", (-0.9, 0.9), (-0.1, 0), (0.82, 0.9)),
              block("rust", (-0.9, 0.9), (-0.1, 0), (2.6, 2.68))]
    return parts


def plank():
    parts = [side("cloth_brown", [(-0.035, -0.085), (0.035, -0.085), (0.035, 0.085), (-0.035, 0.085)],
                  2.0, bevel=0.012),
             block("rust", (-0.55, 0.3), (-0.037, -0.03), (-0.025, -0.01))]
    for x in (-0.9, 0.9):
        parts.append(block("worn_steel", (x - 0.02, x + 0.02), (-0.05, -0.035), (-0.02, 0.02)))
    return parts


PIECES = {
    "floor": floor, "wall": wall, "wall_window": wall_window, "doorway": doorway,
    "stairs": stairs, "pillar": pillar, "ledge": ledge, "vault_block": vault_block,
}


def build():
    for name, piece in PIECES.items():
        mesh_utils.reset_scene()
        obj = assemble("".join(word.title() for word in name.split("_")), piece())
        export.export_glb("modular", name, [obj], "modular")
        preview.render_preview(f"modular_{name}", target=(1.0, 0.5, 1.0), distance=6.5)
    for name, piece, budget in (("barricade_frame", barricade_frame, "prop_small"),
                                ("barricade_plank", plank, "prop_small")):
        mesh_utils.reset_scene()
        obj = assemble("".join(word.title() for word in name.split("_")), piece())
        export.export_glb("prop", name, [obj], budget)
        preview.render_preview(f"prop_{name}", target=(0.0, 0.0, 1.5 if "frame" in name else 0.0),
                               distance=4.0)


build()
