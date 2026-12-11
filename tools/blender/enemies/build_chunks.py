"""The shared gore library: chunky pieces that fly off, in flesh and chrome versions."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from lib import export, mesh_utils  # noqa: E402
from lib.shapes import box, slab  # noqa: E402

# Each chunk is built around its own centre.
FLESH = {"skin": "sickly_skin", "dark": "bruised_skin", "cloth": "cloth_grey", "leg": "cloth_brown",
         "glow": "fluid_cyan"}
CHROME = {"skin": "worn_steel", "dark": "dark_steel", "cloth": "chrome", "leg": "gunmetal",
          "glow": "fluid_magenta"}


def end(c, z, w):
    return box(c["glow"], (w, w, 0.02), (0, 0, z))


def chunks(c):
    return {
        "Arm": [slab(c["cloth"], (0, 0, -0.18, 0.1, 0.11), (0, 0, 0.18, 0.13, 0.14), 0.02), end(c, 0.185, 0.08)],
        "Forearm": [slab(c["skin"], (0, 0, -0.14, 0.085, 0.09), (0, 0, 0.12, 0.11, 0.11)),
                    box(c["dark"], (0.1, 0.1, 0.1), (0, 0.01, -0.19)), end(c, 0.125, 0.07)],
        "Leg": [slab(c["leg"], (0, 0, -0.2, 0.13, 0.15), (0, 0, 0.2, 0.17, 0.2), 0.02), end(c, 0.205, 0.1)],
        "Shin": [slab(c["leg"], (0, 0, -0.15, 0.11, 0.13), (0, 0, 0.18, 0.14, 0.16)),
                 box("polymer_black", (0.14, 0.26, 0.09), (0, 0.05, -0.19)), end(c, 0.185, 0.09)],
        "Head": [slab(c["skin"], (0, 0, -0.14, 0.24, 0.24), (0, 0, 0.13, 0.3, 0.3), 0.025),
                 box("vein_cyan", (0.06, 0.012, 0.03), (-0.065, 0.15, 0.0)),
                 box("vein_cyan", (0.06, 0.012, 0.03), (0.065, 0.15, 0.0)), end(c, -0.145, 0.11)],
        "Crown": [slab(c["skin"], (0, 0, -0.035, 0.28, 0.28), (0, 0, 0.045, 0.2, 0.2), 0.02), end(c, -0.04, 0.18)],
        "Jaw": [slab(c["dark"], (0, 0, -0.03, 0.15, 0.09), (0, 0, 0.03, 0.2, 0.12)),
                box("bone", (0.12, 0.014, 0.016), (0, 0.04, 0.035))],
        "Shard": [slab(c["glow"], (0, 0, -0.025, 0.05, 0.035), (0.012, 0.008, 0.03, 0.012, 0.01))],
        "Scrap": [slab(c["dark"], (0, 0, -0.012, 0.09, 0.06), (0.02, 0.0, 0.016, 0.04, 0.03)),
                  box("wire_copper", (0.012, 0.012, 0.09), (0.02, 0, 0))],
    }


def build():
    mesh_utils.reset_scene()
    meshes = []
    for suffix, colours in (("", FLESH), ("Chrome", CHROME)):
        for name, pieces in chunks(colours).items():
            mesh = mesh_utils.join(f"Chunk{name}{suffix}", pieces)
            mesh.data.name = mesh.name
            meshes.append(mesh)
    export.export_glb("gore", "chunks", meshes, "chunk")


build()
