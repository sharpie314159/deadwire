"""The Aerie's furniture and regulars. Origins at the base centre, fronts towards -Y."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from lib import export, mesh_utils, preview  # noqa: E402
from lib.gunsmith import assemble, box, rod  # noqa: E402


def block(swatch, x, y, z):
    return box(swatch, (x[1] - x[0], y[1] - y[0], z[1] - z[0]),
               ((x[0] + x[1]) / 2, (y[0] + y[1]) / 2, (z[0] + z[1]) / 2))


def av():
    parts = [block("gunmetal", (-1.2, 1.2), (-2.4, 2.0), (0.6, 1.9)),
             block("dark_steel", (-0.9, 0.9), (2.0, 3.0), (0.7, 1.5)),
             block("neon_cyan", (-0.85, 0.85), (3.0, 3.02), (1.1, 1.4)),
             block("neon_magenta", (-1.22, -1.2), (-2.0, 1.6), (1.0, 1.08)),
             block("neon_magenta", (1.2, 1.22), (-2.0, 1.6), (1.0, 1.08)),
             block("dark_steel", (-0.8, 0.8), (-3.2, -2.4), (1.2, 1.8))]
    for x in (-1.9, 1.9):
        for y in (-1.6, 1.4):
            parts.append(rod("steel", (x, y, 0.9), (x, y, 1.5), 0.55, 10))
            parts.append(rod("neon_cyan", (x, y, 0.86), (x, y, 0.9), 0.4, 10))
            parts.append(block("dark_steel", (min(x, 0), max(x, 0)), (y - 0.1, y + 0.1), (1.3, 1.45)))
    for x in (-0.8, 0.8):
        parts.append(block("polymer_black", (x - 0.12, x + 0.12), (-1.6, 1.4), (0, 0.6)))
    return parts


def console():
    return [rod("dark_steel", (0, 0, 0), (0, 0, 0.9), 0.18, 8),
            block("gunmetal", (-0.45, 0.45), (-0.3, 0.2), (0.9, 1.0)),
            block("neon_cyan", (-0.38, 0.38), (-0.24, 0.14), (1.0, 1.02)),
            rod("neon_cyan", (0, -0.05, 1.3), (0, -0.05, 1.5), 0.16, 6)]


def stall():
    parts = [block("retro_cream", (-1.0, 1.0), (0.1, 0.6), (0, 1.0)),
             block("dark_steel", (-1.05, 1.05), (0.05, 0.65), (1.0, 1.06)),
             block("cloth_brown", (-1.2, 1.2), (-0.1, 1.2), (2.2, 2.28)),
             block("neon_magenta", (-1.1, 1.1), (-0.11, -0.1), (2.1, 2.18))]
    for x in (-1.1, 1.1):
        parts.append(block("dark_steel", (x - 0.04, x + 0.04), (1.0, 1.08), (0, 2.2)))
        parts.append(block("dark_steel", (x - 0.04, x + 0.04), (0.1, 0.18), (1.06, 2.2)))
    return parts


def arcade():
    return [block("polymer_black", (-0.35, 0.35), (-0.3, 0.3), (0, 1.9)),
            block("neon_cyan", (-0.28, 0.28), (-0.31, -0.3), (1.15, 1.6)),
            block("neon_magenta", (-0.33, 0.33), (-0.32, -0.3), (1.68, 1.86)),
            block("gunmetal", (-0.33, 0.33), (-0.46, -0.3), (0.95, 1.03)),
            rod("sign_red", (-0.12, -0.38, 1.03), (-0.12, -0.38, 1.12), 0.025, 6)]


def kiosk():
    return [block("sign_red", (-0.3, 0.3), (-0.2, 0.2), (0, 1.6)),
            block("neon_cyan", (-0.22, 0.22), (-0.21, -0.2), (0.9, 1.4))]


def civilian(coat, trim):
    def parts():
        return [block("dark_steel", (-0.16, -0.03), (-0.08, 0.08), (0, 0.8)),
                block("dark_steel", (0.03, 0.16), (-0.08, 0.08), (0, 0.8)),
                block(coat, (-0.24, 0.24), (-0.14, 0.14), (0.8, 1.45)),
                block(trim, (-0.18, 0.18), (-0.15, -0.14), (1.2, 1.28)),
                block(coat, (-0.34, -0.24), (-0.07, 0.07), (0.75, 1.4)),
                block(coat, (0.24, 0.34), (-0.07, 0.07), (0.75, 1.4)),
                block("retro_cream", (-0.13, 0.13), (-0.12, 0.12), (1.48, 1.74)),
                block(trim, (-0.14, 0.14), (-0.13, 0.13), (1.68, 1.78))]
    return parts


PROPS = {
    "av": (av, "prop_large"), "console": (console, "prop_small"), "stall": (stall, "prop_small"),
    "arcade": (arcade, "prop_small"), "kiosk": (kiosk, "prop_small"),
    "civilian_a": (civilian("cloth_brown", "neon_cyan"), "prop_small"),
    "civilian_b": (civilian("cloth_grey", "sodium_amber"), "prop_small"),
    "civilian_c": (civilian("rust", "neon_magenta"), "prop_small"),
}


def build():
    for name, (piece, budget) in PROPS.items():
        mesh_utils.reset_scene()
        title = "".join(word.title() for word in name.split("_"))
        objects = [assemble(title, piece())]
        if budget == "prop_large":
            objects.append(assemble(title + "_LOD1", piece()[:6]))
        export.export_glb("prop", name, objects, budget)
        objects[0].hide_render = False
        for extra in objects[1:]:
            extra.hide_render = True
        preview.render_preview(f"prop_{name}", target=(0.0, 0.0, 1.0),
                               distance=11.0 if name == "av" else 5.0)


build()
