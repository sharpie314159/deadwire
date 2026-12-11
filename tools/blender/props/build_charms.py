"""Weapon charms: a short chain and something small on the end. Origin at the ring."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from lib import export, mesh_utils  # noqa: E402
from lib.shapes import box, slab  # noqa: E402


def chain():
    return [box("chrome", (0.004, 0.012, 0.004), (0, 0, 0)),
            box("chrome", (0.003, 0.003, 0.02), (0, 0, -0.012)),
            box("chrome", (0.003, 0.003, 0.014), (0, 0.002, -0.028))]


def cat(colour):
    return [box(colour, (0.016, 0.018, 0.016), (0, 0, -0.056)),
            box(colour, (0.018, 0.016, 0.014), (0, 0.002, -0.042)),
            slab(colour, (0, -0.006, -0.035, 0.012, 0.005), (0, -0.006, -0.027, 0.002, 0.002)),
            slab(colour, (0, 0.01, -0.035, 0.012, 0.005), (0, 0.01, -0.027, 0.002, 0.002))]


def data_chip(colour):
    return [box("polymer_black", (0.008, 0.026, 0.03), (0, 0, -0.05)),
            box(colour, (0.01, 0.014, 0.012), (0, 0, -0.05))]


def red_lantern(colour):
    return [box("brass", (0.014, 0.014, 0.004), (0, 0, -0.036)),
            box(colour, (0.022, 0.022, 0.022), (0, 0, -0.05)),
            box("brass", (0.014, 0.014, 0.004), (0, 0, -0.063))]


def tooth(colour):
    return [slab(colour, (0, 0.004, -0.07, 0.003, 0.003), (0, 0, -0.036, 0.012, 0.016))]


def tiny_av(colour):
    return [box(colour, (0.016, 0.034, 0.012), (0, 0, -0.048)),
            box("polymer_black", (0.018, 0.012, 0.008), (0, 0.01, -0.044)),
            box("dark_steel", (0.034, 0.008, 0.005), (0, -0.01, -0.048))]


CHARMS = {'charm_neon_cat': 'neon_magenta', 'charm_aerie_cat': 'neon_cyan', 'charm_frost_cat': 'white_hot', 'charm_storm_cat': 'spark_yellow', 'charm_drain_cat': 'fluid_cyan', 'charm_glass_cat': 'air_mint', 'charm_data_chip': 'air_mint', 'charm_red_lantern': 'sign_red', 'charm_tooth': 'bone', 'charm_tiny_av': 'sodium_amber'}
SHAPES = {"charm_data_chip": data_chip, "charm_red_lantern": red_lantern,
          "charm_tooth": tooth, "charm_tiny_av": tiny_av}

if __name__ == "__main__":
    import bpy

    for name, colour in CHARMS.items():
        mesh_utils.reset_scene()
        parts = chain() + SHAPES.get(name, cat)(colour)
        bpy.ops.object.select_all(action="DESELECT")
        for part in parts:
            part.select_set(True)
        bpy.context.view_layer.objects.active = parts[0]
        bpy.ops.object.join()
        parts[0].name = "Charm"
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        export.export_glb("charm", name[len("charm_"):], [parts[0]], "charm")
