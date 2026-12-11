"""1 m pipeline test cube. The white face is the front, the glowing cyan face is the top."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from lib import export, mesh_utils, palette, preview  # noqa: E402


def build():
    mesh_utils.reset_scene()
    cube = mesh_utils.make_box("TestCube", (1.0, 1.0, 1.0))
    palette.assign_swatch(cube, "rust")
    polygons = cube.data.polygons
    # Blender +Y becomes Godot -Z (forward) in the glTF axis conversion.
    palette.assign_swatch(cube, "white", [p for p in polygons if p.normal.y > 0.9])
    palette.assign_swatch(cube, "neon_cyan", [p for p in polygons if p.normal.z > 0.9])
    export.export_glb("prop", "test_cube", [cube], "prop_small")
    preview.render_preview("prop_test_cube")


build()
