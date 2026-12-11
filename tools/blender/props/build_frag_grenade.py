"""Frag grenade: a chunky segmented canister with an amber arming light."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from lib import export, mesh_utils, preview  # noqa: E402
from lib.shapes import box, slab  # noqa: E402


def build():
    mesh_utils.reset_scene()
    parts = [
        slab("gunmetal", (0, 0, -0.055, 0.056, 0.056), (0, 0, 0.04, 0.07, 0.07), 0.012),
        slab("steel", (0, 0, 0.04, 0.07, 0.07), (0, 0, 0.058, 0.04, 0.04)),
        box("polymer_black", (0.076, 0.076, 0.012), (0, 0, -0.008)),
        box("worn_steel", (0.026, 0.026, 0.02), (0, 0, 0.068)),
        box("worn_steel", (0.012, 0.05, 0.008), (0, 0.022, 0.076)),
        box("sodium_amber_lamp", (0.018, 0.004, 0.01), (0, 0.037, 0.018)),
        box("sodium_amber_lamp", (0.018, 0.004, 0.01), (0, -0.037, 0.018)),
    ]
    grenade = mesh_utils.join("FragGrenade", parts)
    export.export_glb("prop", "frag_grenade", [grenade], "prop_small")
    preview.render_preview("prop_frag_grenade", target=(0.0, 0.0, 0.01), distance=0.4)


build()
