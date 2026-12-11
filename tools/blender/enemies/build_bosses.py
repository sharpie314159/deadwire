"""The Gauntlet's bosses: the Husk's skeleton and animations under their own silhouettes.
The game scales them up (BossData.body_scale), so these are built at man height.
Also the Brood Mother's egg sac."""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parents[0]))

import build_husk as husk  # noqa: E402
from lib import export, mesh_utils, preview, rig_utils  # noqa: E402
from lib.shapes import box, slab  # noqa: E402

SIDES = husk.SIDES


def klaxon():
    """A walking siren: a horn in the chest and speaker stacks for shoulders."""
    out = [("chest", slab("rust", (0, 0.2, 1.18, 0.22, 0.12), (0, 0.34, 1.34, 0.42, 0.06), 0.03)),
           ("chest", box("sodium_amber_lamp", (0.2, 0.02, 0.18), (0, 0.38, 1.33))),
           ("chest", box("dark_steel", (0.78, 0.34, 0.18), (0, -0.02, 1.5))),
           ("head", box("rust", (0.34, 0.3, 0.12), (0, 0.0, 1.8)))]
    for _, x in SIDES:
        out.append(("chest", box("gunmetal", (0.22, 0.26, 0.3), (x * 0.4, 0, 1.62))))
        out.append(("chest", box("sign_red", (0.12, 0.012, 0.12), (x * 0.4, 0.135, 1.62))))
    return out


def brood():
    """Swollen egg clusters on the back and a crown of antennae."""
    out = [("spine", slab("sickly_skin", (0, -0.22, 0.98, 0.42, 0.3), (0, -0.3, 1.4, 0.5, 0.36), 0.1))]
    for x, y, z in ((-0.18, -0.46, 1.1), (0.16, -0.5, 1.28), (-0.05, -0.48, 1.45)):
        out.append(("chest", box("fluid_magenta", (0.13, 0.1, 0.13), (x, y, z))))
    for x in (-0.12, 0.0, 0.12):
        out.append(("head", box("bone", (0.025, 0.025, 0.3), (x, -0.04, 1.96))))
        out.append(("head", box("fluid_magenta", (0.05, 0.05, 0.05), (x, -0.04, 2.13))))
    return out


def lineman():
    """Climbing spikes, a cable drum and live coils."""
    out = [("chest", box("sodium_amber", (0.5, 0.05, 0.12), (0, 0.15, 1.36))),
           ("chest", box("dark_steel", (0.34, 0.2, 0.34), (0, -0.26, 1.28))),
           ("chest", box("wire_copper", (0.38, 0.1, 0.2), (0, -0.32, 1.28))),
           ("head", box("sodium_amber", (0.36, 0.34, 0.1), (0, 0, 1.82))),
           ("head", box("electric_white", (0.22, 0.02, 0.05), (0, 0.19, 1.66)))]
    for side, x in SIDES:
        out.append((f"forearm.{side}", box("electric_white", (0.05, 0.05, 0.3), (x * 0.4, 0, 0.96))))
        out.append((f"shin.{side}", box("chrome", (0.04, 0.22, 0.04), (x * 0.18, 0.08, 0.2))))
    return out


def sentinel(glow):
    def build_parts():
        out = [("chest", slab("steel", (0, 0.1, 1.12, 0.42, 0.14), (0, 0.1, 1.46, 0.56, 0.16), 0.03)),
               ("chest", box(glow, (0.14, 0.02, 0.14), (0, 0.19, 1.3))),
               ("head", box("worn_steel", (0.36, 0.36, 0.2), (0, 0, 1.76))),
               ("head", box(glow, (0.26, 0.02, 0.05), (0, 0.19, 1.74)))]
        for side, x in SIDES:
            out.append(("chest", box("steel", (0.22, 0.28, 0.14), (x * 0.38, 0, 1.52))))
            out.append(("chest", box(glow, (0.16, 0.2, 0.04), (x * 0.38, 0, 1.61))))
            out.append((f"forearm.{side}", box("gunmetal", (0.17, 0.2, 0.26), (x * 0.32, 0, 0.98))))
        return out
    return build_parts


def metronome():
    """A pendulum through the chest and a tall wedge for a head."""
    out = [("head", slab("brass", (0, 0, 1.76, 0.3, 0.2), (0, 0, 2.2, 0.06, 0.06), 0.02)),
           ("head", box("white_hot", (0.04, 0.012, 0.3), (0, 0.12, 1.95))),
           ("chest", box("brass", (0.05, 0.04, 0.62), (0, 0.19, 1.25))),
           ("chest", box("neon_violet", (0.16, 0.06, 0.16), (0, 0.2, 0.98)))]
    for _, x in SIDES:
        out.append(("chest", box("brass", (0.12, 0.2, 0.34), (x * 0.34, 0, 1.46))))
    return out


def choir():
    """Many mouths: a halo of screens around a crowned head."""
    out = [("head", box("white_hot", (0.2, 0.02, 0.04), (0, 0.19, 1.66))),
           ("chest", box("neon_violet", (0.1, 0.02, 0.4), (0, 0.17, 1.28)))]
    for i, (x, z) in enumerate(((-0.5, 1.5), (-0.4, 1.95), (0, 2.12), (0.4, 1.95), (0.5, 1.5))):
        out.append(("chest", box("dark_steel", (0.2, 0.05, 0.16), (x, -0.16, z))))
        out.append(("chest", box(("neon_cyan", "neon_magenta")[i % 2], (0.15, 0.02, 0.11), (x, -0.12, z))))
    for _, x in SIDES:
        out.append(("hips", slab("cloth_grey", (x * 0.2, -0.1, 0.3, 0.16, 0.06), (x * 0.14, -0.14, 0.95, 0.2, 0.08), 0.02)))
    return out


def operator():
    """A headset, a dead switchboard on the chest and trailing leads."""
    out = [("head", box("polymer_black", (0.36, 0.06, 0.05), (0, 0, 1.78))),
           ("head", box("sign_red", (0.22, 0.02, 0.03), (0, 0.19, 1.66))),
           ("chest", box("gunmetal", (0.4, 0.06, 0.3), (0, 0.16, 1.28)))]
    for i, x in enumerate((-0.12, 0.0, 0.12)):
        out.append(("chest", box("sign_red", (0.05, 0.012, 0.05), (x, 0.2, 1.34))))
        out.append(("spine", box("wire_copper", (0.025, 0.025, 0.5), (x, 0.17, 0.96 - 0.04 * i))))
    for _, x in SIDES:
        out.append(("head", box("gunmetal", (0.06, 0.14, 0.14), (x * 0.19, 0, 1.66))))
    return out


def archivist():
    """A walking cabinet: drawers of drives down the front and reels for ears."""
    out = [("chest", box("dark_steel", (0.62, 0.4, 0.66), (0, -0.06, 1.3))),
           ("head", box("retro_cream", (0.38, 0.34, 0.28), (0, 0, 1.76))),
           ("head", box("interact_cyan", (0.28, 0.012, 0.12), (0, 0.178, 1.77)))]
    for z in (1.1, 1.3, 1.5):
        out.append(("chest", box("steel", (0.46, 0.012, 0.15), (0, 0.15, z))))
        out.append(("chest", box("interact_cyan", (0.1, 0.012, 0.03), (0.12, 0.162, z))))
    for _, x in SIDES:
        out.append(("head", box("polymer_black", (0.07, 0.22, 0.22), (x * 0.24, 0, 1.78))))
    return out


def windlass():
    """A winch on its back, cable arms and a rotor for a crown."""
    out = [("chest", box("rust", (0.7, 0.28, 0.3), (0, -0.28, 1.42))),
           ("chest", box("wire_copper", (0.5, 0.3, 0.2), (0, -0.28, 1.42))),
           ("head", box("sodium_amber", (0.3, 0.3, 0.1), (0, 0, 1.8))),
           ("head", box("chrome", (1.1, 0.1, 0.025), (0, 0, 1.95))),
           ("head", box("chrome", (0.1, 1.1, 0.025), (0, 0, 1.95)))]
    for side, x in SIDES:
        out.append((f"forearm.{side}", box("dark_steel", (0.2, 0.2, 0.24), (x * 0.31, 0.45, 1.36))))
        out.append(("chest", box("sodium_amber_lamp", (0.1, 0.012, 0.1), (x * 0.22, 0.17, 1.38))))
    return out


def siphon():
    """Pipes and tanks: it drinks through the mouth in its chest."""
    out = [("chest", slab("gunmetal", (0, 0.14, 1.1, 0.4, 0.12), (0, 0.18, 1.44, 0.5, 0.14), 0.03)),
           ("chest", box("fluid_cyan", (0.24, 0.02, 0.2), (0, 0.27, 1.28))),
           ("head", box("steel", (0.34, 0.32, 0.12), (0, 0, 1.82)))]
    for _, x in SIDES:
        out.append(("chest", box("fluid_cyan", (0.2, 0.2, 0.46), (x * 0.2, -0.3, 1.34))))
        out.append(("chest", box("dark_steel", (0.24, 0.24, 0.08), (x * 0.2, -0.3, 1.6))))
        out.append(("chest", box("dark_steel", (0.1, 0.4, 0.1), (x * 0.34, -0.06, 1.62))))
    return out


def patient_zero():
    """The first of them: bare, crowned with growths, Strain G showing through."""
    out = [("head", box("white_hot", (0.2, 0.02, 0.04), (0, 0.19, 1.66))),
           ("chest", box("fluid_magenta", (0.18, 0.03, 0.3), (0, 0.17, 1.28)))]
    for x, y, z, s in ((-0.14, -0.06, 1.9, 0.12), (0.12, 0.02, 1.96, 0.16), (0.0, -0.12, 2.08, 0.1),
                       (-0.34, -0.04, 1.62, 0.16), (0.36, 0.0, 1.58, 0.12), (0.05, -0.22, 1.4, 0.2)):
        out.append(("head" if z > 1.75 else "chest", box("fluid_magenta", (s, s, s), (x, y, z))))
        out.append(("head" if z > 1.75 else "chest", box("sickly_skin", (s * 1.3, s * 0.7, s * 0.7), (x, y, z - s * 0.4))))
    for side, x in SIDES:
        out.append((f"forearm.{side}", box("fluid_magenta", (0.06, 0.06, 0.36), (x * 0.4, 0, 0.98))))
    return out


BOSSES = {
    "boss_klaxon": klaxon, "boss_brood": brood, "boss_lineman": lineman,
    "boss_sentinel_a": sentinel("fire_orange"), "boss_sentinel_b": sentinel("water_blue"),
    "boss_metronome": metronome, "boss_choir": choir, "boss_operator": operator,
    "boss_archivist": archivist, "boss_windlass": windlass, "boss_siphon": siphon,
    "boss_patient_zero": patient_zero,
}


def build_boss(name, extras):
    mesh_utils.reset_scene()
    title = "".join(word.title() for word in name.split("_"))
    armature = rig_utils.build_armature(husk.skeleton())
    meshes = []
    for level, mesh_name in enumerate((title, f"{title}_LOD1", f"{title}_LOD2")):
        # The silhouette only matters up close; far off it is a plain Husk.
        parts = husk.body(level) + (extras() if level == 0 else extras()[:6] if level == 1 else [])
        meshes.append(rig_utils.skin(armature, mesh_name, parts))
    for mesh in meshes:
        print(f"{mesh.name}: {mesh_utils.triangle_count(mesh)} tris")
    rig_utils.animate(armature, husk.animations())
    export.export_glb("enemy", name, [armature, *meshes], "enemy", animation_mode="NLA_TRACKS")
    for hidden in meshes[1:]:
        hidden.hide_render = True
    armature.animation_data_clear()
    rig_utils.pose(armature, *husk.pose(legs=(20, -20), knees=(4, 30)))
    preview.render_preview(f"enemy_{name}", target=(0.0, 0.15, 1.1), distance=4.0)


def egg_sac():
    mesh_utils.reset_scene()
    parts = [slab("sickly_skin", (0, 0, 0.0, 0.5, 0.5), (0, 0, 0.35, 0.7, 0.7), 0.12),
             slab("sickly_skin", (0, 0, 0.35, 0.7, 0.7), (0, 0, 0.82, 0.3, 0.3), 0.1),
             box("fluid_magenta", (0.28, 0.02, 0.22), (0, 0.34, 0.45)),
             box("fluid_magenta", (0.02, 0.24, 0.18), (0.34, 0, 0.4))]
    for part in parts:
        mesh_utils.apply_transforms(part)
    mesh = mesh_utils.join("EggSac", parts)
    export.export_glb("prop", "egg_sac", [mesh], "prop_small")


for boss, parts in BOSSES.items():
    build_boss(boss, parts)
egg_sac()
