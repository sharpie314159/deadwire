"""Writes the four later maps with the Lantern Row kit.

Edit the tables and run `python tools/maps/build_expansion_maps.py`; do not edit the scenes.
Every map has the same bones as Lantern Row (an open start room, four rooms behind doors,
windows with yards) in its own shape, colours, hazards and secrets.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import build_lantern_row as kit  # noqa: E402
from build_lantern_row import NORTH, SOUTH, EAST, WEST  # noqa: E402

CLINIC_ORDER = ["backup_heart", "subdermal_plating", "servo_hands", "rapid_pulse",
                "spring_legs", "holster_frame"]
CACHE_POOL = ["breaker", "hornet", "longhaul", "meridian", "grinder", "hammerfall", "flux"]


def clinics(spots):
    return [(x, z, n, CLINIC_ORDER[i]) for i, (x, z, n) in enumerate(spots)]


def collect(prefix, model, spots, prompt, vanishes=True):
    return [(f"{prefix}_{i + 1}", model, x, z, n, prompt, vanishes)
            for i, (x, z, n) in enumerate(spots)]


def cats(prefix, spots):
    return [(f"{prefix}_cat_{i + 1}", "neon_cat", x, y, z) for i, (x, y, z) in enumerate(spots)]


MAPS = {
    "cold_aisle": dict(
        NAME="ColdAisle",
        ROOMS={"": (-8, -6, 8, 8), "racks": (-24, -14, -8, 8), "coolant": (8, -6, 24, 8),
               "control": (-8, -22, 8, -6), "vault": (-8, -38, 8, -22)},
        DOORS=[(-8, 1, "z", "racks", 750), (8, 1, "z", "coolant", 1000),
               (0, -6, "x", "control", 1250), (0, -22, "x", "vault", 1500)],
        WINDOWS=[(-4, 8, NORTH, ""), (4, 8, NORTH, ""), (-16, 8, NORTH, "racks"),
                 (-24, -3, EAST, "racks"), (-17, -14, SOUTH, "racks"), (24, 1, WEST, "coolant"),
                 (16, 8, NORTH, "coolant"), (16, -6, SOUTH, "coolant"), (8, -14, WEST, "control"),
                 (-8, -18, EAST, "control"), (8, -30, WEST, "vault"), (-8, -30, EAST, "vault"),
                 (0, -38, SOUTH, "vault")],
        LEDGES=[(18.5, 4.5, 5, 4, (NORTH, WEST))],
        COUNTERS=[(0, 2, 3, 1), (13, 1, 1, 3), (0, -14, 4, 1)],
        # Server racks: x, z, width, depth, height
        BLOCKS=[(-20, -3, 1, 8, 2.6), (-16, -3, 1, 8, 2.6), (-12, -3, 1, 8, 2.6),
                (-4, -30, 1, 5, 2.6), (4, -30, 1, 5, 2.6)],
        WALL_BUYS=[(-8, -3, EAST, "tally9", 500), (8, -3, WEST, "breaker", 750),
                   (-21, 8, NORTH, "hornet", 1000), (20, 8, NORTH, "meridian", 1200),
                   (-4, -22, SOUTH, "longhaul", 1250), (-8, -35, EAST, "grinder", 2000)],
        POWER_SWITCH=(21, -6, SOUTH), WORKBENCH=(8, 5, WEST), TUNE_UP=(-8, 5, EAST),
        BENCH=(8, -35, WEST),
        CLINICS=clinics([(-5, -6, SOUTH), (-24, 4, EAST), (24, -3, WEST), (8, -10, WEST),
                         (-11, -14, SOUTH), (24, 5, WEST)]),
        CACHE_SPOTS=[(-11, 8, NORTH), (11, -6, SOUTH), (4, -38, SOUTH)],
        HAZARDS=[(12, 4, 0, "coolant", None), (19, -2, 0, "coolant", None),
                 (-18, 4, 0, "coolant", None), (24, 4.8, 0, "wind", WEST),
                 (-24, -8, 0, "wind", EAST), (-8, -10.5, 0, "busbar", EAST),
                 (3, -26, 0, "busbar", None)],
        PLAYER_SPAWN=(0, 5),
        QUESTS=["last_backup", "defrag", "cold_cats"],
        TRIGGERS=collect("drive", "data_shard", [(-22, -11, None), (21, -3, None),
                                                  (6, -20, None)], "take the backup drive")
        + [("restore_console", "log_terminal", 0, -35, None, "restore the backup", False)]
        + collect("frag", "log_terminal", [(-24, 1, EAST), (24, 5.8, WEST), (-8, -12, EAST)],
                  "copy the fragment", False),
        SHOOTABLES=cats("cold", [(-20, 2.75, -3), (22.5, 3.2, -4.5), (-6, 2.4, -36)]),
        NOTES=[(8, -18, WEST, "'Backup runs at three. Nobody has been down to check since.'"),
               (-24, -11, EAST, "Coolant advisory: do not stand in it. It is not water any more."),
               (-8, -26, EAST, "'The Archivist keeps everything. Everyone it meets, it keeps.'")],
        JUKEBOX=(8, -34, WEST),
        THEME=dict(sky="0.02, 0.07, 0.12", ambient="0.6, 0.8, 0.95", fog="0.05, 0.12, 0.2",
                   density=0.018, floor="0.14, 0.2, 0.26", wall="0.3, 0.38, 0.46", rain=False),
    ),
    "helipad_9": dict(
        NAME="Helipad9",
        ROOMS={"": (-11, -8, 11, 8), "gantry": (-29, -4, -11, 4), "hangar": (11, -12, 29, 8),
               "forest": (-11, -30, 11, -8), "tower": (-7, -44, 7, -30)},
        DOORS=[(-11, 0, "z", "gantry", 750), (11, 0, "z", "hangar", 1250),
               (0, -8, "x", "forest", 1000), (0, -30, "x", "tower", 1750)],
        WINDOWS=[(-5, 8, NORTH, ""), (5, 8, NORTH, ""), (-22, 4, NORTH, "gantry"),
                 (-22, -4, SOUTH, "gantry"), (-29, 0, EAST, "gantry"), (29, -2, WEST, "hangar"),
                 (20, 8, NORTH, "hangar"), (20, -12, SOUTH, "hangar"), (-11, -19, EAST, "forest"),
                 (11, -24, WEST, "forest"), (7, -37, WEST, "tower"), (-7, -37, EAST, "tower"),
                 (0, -44, SOUTH, "tower")],
        LEDGES=[(23, 3.5, 5, 4, (NORTH, WEST)), (6, -12, 4, 3, (SOUTH, WEST))],
        COUNTERS=[(-6, -1, 1, 3), (6, 1, 1, 3), (-17, 0, 1, 2)],
        BLOCKS=[(-6, -15, 0.8, 0.8, 3.5), (5, -19, 0.8, 0.8, 3.5), (-3, -23, 0.8, 0.8, 3.5),
                (7, -27, 0.8, 0.8, 3.5), (-7, -26, 0.8, 0.8, 3.5), (18, -4, 5, 2.5, 2.0),
                (22, -8, 3, 2, 2.0)],
        WALL_BUYS=[(-11, -5, EAST, "tally9", 500), (11, 5, WEST, "breaker", 750),
                   (-16, 4, NORTH, "hornet", 1000), (29, 4, WEST, "longhaul", 1250),
                   (-11, -26, EAST, "meridian", 1200), (-7, -41, EAST, "hammerfall", 2500)],
        POWER_SWITCH=(25, -12, SOUTH), WORKBENCH=(11, 6, WEST), TUNE_UP=(-11, 5, EAST),
        BENCH=(7, -41, WEST),
        CLINICS=clinics([(-8, -8, SOUTH), (-26, 4, NORTH), (15, -12, SOUTH), (11, -15, WEST),
                         (-26, -4, SOUTH), (29, -8, WEST)]),
        CACHE_SPOTS=[(8, -8, SOUTH), (25, 8, NORTH), (-4, -44, SOUTH)],
        HAZARDS=[(-11, 2.6, 0, "wind", EAST), (-29, -2.6, 0, "wind", EAST),
                 (11, -18, 0, "wind", WEST), (0, -17, 0, "lightning_rod", None),
                 (-5, -28, 0, "lightning_rod", None), (3, -34, 0, "lightning_rod", None),
                 (24, -12, 0, "fuel_drum", SOUTH), (29, 1.5, 0, "fuel_drum", WEST),
                 (15, 8, 0, "fuel_drum", NORTH)],
        PLAYER_SPAWN=(0, 4),
        QUESTS=["homecoming", "black_box", "storm_cats"],
        TRIGGERS=collect("av_part", "lance_part", [(-27, 1, None), (27, -10, None),
                                                    (-9, -28, None)], "take the AV part")
        + [("av_console", "log_terminal", 0, -41, None, "call the AV home", False)]
        + collect("box", "data_shard", [(-24, -2, None), (15, 5, None), (8, -28, None)],
                  "take the recorder"),
        SHOOTABLES=cats("storm", [(-27, 2.5, -3), (22, 2.25, -8), (-3, 3.55, -23)]),
        NOTES=[(11, -4, WEST, "Flight log: the AV left without its pilot. It did not leave empty."),
               (-11, -12, EAST, "'The mast hums when the wind drops. The wind never drops.'"),
               (-7, -33, EAST, "Hazard notice: stand clear of the rods during a storm.")],
        JUKEBOX=(29, -6, WEST),
        THEME=dict(sky="0.07, 0.06, 0.1", ambient="0.6, 0.6, 0.7", fog="0.1, 0.09, 0.13",
                   density=0.016, floor="0.18, 0.18, 0.2", wall="0.36, 0.32, 0.3", rain=True),
    ),
    "undertow": dict(
        NAME="Undertow",
        ROOMS={"": (-9, -9, 9, 9), "locks": (9, -5, 29, 5), "market": (-31, -9, -9, 9),
               "cistern": (-12, -31, 12, -9), "sink": (-6, -49, 6, -31)},
        DOORS=[(9, 0, "z", "locks", 1000), (-9, 0, "z", "market", 750),
               (0, -9, "x", "cistern", 1250), (0, -31, "x", "sink", 1750)],
        WINDOWS=[(-4, 9, NORTH, ""), (4, 9, NORTH, ""), (29, 0, WEST, "locks"),
                 (19, -5, SOUTH, "locks"), (19, 5, NORTH, "locks"), (-31, 0, EAST, "market"),
                 (-22, -9, SOUTH, "market"), (-22, 9, NORTH, "market"), (-12, -20, EAST, "cistern"),
                 (12, -20, WEST, "cistern"), (-9.5, -31, SOUTH, "cistern"),
                 (9.5, -31, SOUTH, "cistern"), (6, -41, WEST, "sink"), (-6, -41, EAST, "sink"),
                 (0, -49, SOUTH, "sink")],
        LEDGES=[(-6, -6, 4, 4, (SOUTH, EAST)), (-9, -26, 4, 4, (SOUTH, EAST)),
                (9, -13, 4, 4, (SOUTH, WEST)), (-27, 5.5, 4, 4, (NORTH, EAST))],
        COUNTERS=[(2, 1, 3, 1), (-19, 0, 1, 4), (-24, -3, 3, 1), (16, 0, 1, 3)],
        BLOCKS=[(0, -20, 4, 4, 2.6)],
        WALL_BUYS=[(-9, 5, EAST, "tally9", 500), (9, 6, WEST, "breaker", 750),
                   (-17, 9, NORTH, "hornet", 1000), (24, -5, SOUTH, "meridian", 1200),
                   (-12, -14, EAST, "grinder", 2000), (-6, -35, EAST, "hammerfall", 2500)],
        POWER_SWITCH=(-28, -9, SOUTH), WORKBENCH=(9, -6, WEST), TUNE_UP=(-9, -5, EAST),
        BENCH=(6, -46, WEST),
        CLINICS=clinics([(5, -9, SOUTH), (-31, -5, EAST), (13, 5, NORTH), (12, -27, WEST),
                         (-31, 5, EAST), (25, 5, NORTH)]),
        CACHE_SPOTS=[(-14, -9, SOUTH), (26, -5, SOUTH), (4, -49, SOUTH)],
        HAZARDS=[(-15, 4, 0, "puddle", None), (-26, -5, 0, "puddle", None), (3, -14, 0, "puddle", None),
                 (13, -2, 0, "busbar", None), (-6, -16, 0, "busbar", None), (3, -45, 0, "busbar", None),
                 (29, -3, 0, "gas_pocket", WEST), (-12, -25, 0, "gas_pocket", EAST),
                 (-14, 9, 0, "gas_pocket", NORTH)],
        PLAYER_SPAWN=(0, 5),
        QUESTS=["drain_cistern", "toll_keepers", "drain_cats"],
        TRIGGERS=collect("valve", "uplink_dish", [(-28, -6, None), (26, 2, None), (-9, -26, None)],
                         "turn the valve", False)
        + [("sluice_console", "log_terminal", 0, -46, None, "open the sluice", False)]
        + collect("toll", "data_shard", [(-24, 6, None), (21, -3, None), (9, -28, None)],
                  "take the toll chit"),
        SHOOTABLES=cats("drain", [(-19, 1.0, 1), (0, 2.6, -20), (-4.5, 2.4, -47)]),
        NOTES=[(9, -3, WEST, "Pump rota: nobody signs for the night shift any more."),
               (-31, -7, EAST, "'Water finds everyone. So does what is in it.'"),
               (12, -16, WEST, "Cistern warning: the level rises with every cycle.")],
        JUKEBOX=(-9, 6.5, WEST),
        THEME=dict(sky="0.02, 0.08, 0.08", ambient="0.5, 0.75, 0.7", fog="0.03, 0.14, 0.13",
                   density=0.022, floor="0.12, 0.17, 0.17", wall="0.24, 0.34, 0.32", rain=False),
        FLOOD=[(9, -5, 20, 10), (-12, -31, 24, 22), (-6, -49, 12, 18)],
    ),
    "glasshouse": dict(
        NAME="Glasshouse",
        ROOMS={"": (-12, -10, 12, 10), "labs": (-28, -10, -12, 6), "wing": (12, -10, 28, 6),
               "board": (-8, -26, 8, -10), "vault": (-12, -46, 12, -26)},
        DOORS=[(-12, 0, "z", "labs", 1000), (12, 0, "z", "wing", 1000),
               (0, -10, "x", "board", 1500), (0, -26, "x", "vault", 2000)],
        WINDOWS=[(-6, 10, NORTH, ""), (6, 10, NORTH, ""), (-28, -2, EAST, "labs"),
                 (-20, -10, SOUTH, "labs"), (-20, 6, NORTH, "labs"), (28, -2, WEST, "wing"),
                 (20, -10, SOUTH, "wing"), (20, 6, NORTH, "wing"), (-8, -18, EAST, "board"),
                 (8, -18, WEST, "board"), (-12, -36, EAST, "vault"), (12, -36, WEST, "vault"),
                 (-5, -46, SOUTH, "vault"), (5, -46, SOUTH, "vault")],
        LEDGES=[(-8, -6, 5, 4, (SOUTH, EAST)), (8, 4, 4, 3, (NORTH, WEST))],
        # Planters in the atrium, benches in the labs, the boardroom table
        COUNTERS=[(-5, 3, 3, 1), (5, -3, 3, 1), (-20, -2, 4, 1), (20, -2, 4, 1), (0, -18, 2, 7)],
        BLOCKS=[(-5, -33, 1.5, 1.5, 3.0), (5, -33, 1.5, 1.5, 3.0), (-5, -39, 1.5, 1.5, 3.0),
                (5, -39, 1.5, 1.5, 3.0)],
        WALL_BUYS=[(-12, -4, EAST, "tally9", 500), (12, -4, WEST, "breaker", 750),
                   (-24, 6, NORTH, "meridian", 1200), (24, 6, NORTH, "longhaul", 1250),
                   (-8, -23, EAST, "grinder", 2000), (-12, -30, EAST, "flux", 3000)],
        POWER_SWITCH=(-24, -10, SOUTH), WORKBENCH=(12, 7, WEST), TUNE_UP=(-12, 7, EAST),
        BENCH=(12, -43, WEST),
        CLINICS=clinics([(-8, -10, SOUTH), (-28, 3, EAST), (28, 3, WEST), (8, -23, WEST),
                         (-28, -7, EAST), (28, -7, WEST)]),
        CACHE_SPOTS=[(8, -10, SOUTH), (16, 6, NORTH), (0, -46, SOUTH)],
        HAZARDS=[(-4, -4, 0, "sprinkler", None), (6, 6, 0, "sprinkler", None),
                 (-18, -6, 0, "laser", None), (18, 2, 0, "laser", None), (0, -30, 0, "laser", None),
                 (-28, 1.8, 0, "wind", EAST), (28, -5, 0, "wind", WEST),
                 (-8, -14, 0, "busbar", EAST)],
        PLAYER_SPAWN=(0, 6),
        QUESTS=["purge", "board_minutes", "glass_cats"],
        TRIGGERS=collect("sample", "data_shard", [(-26, -8, None), (26, -8, None),
                                                   (0, -23, None)], "take the sample")
        + [("origin_console", "log_terminal", 0, -43, None, "start the purge", False),
           ("ending_burn", "uplink_dish", -3, -29, None, "burn the vault", False),
           ("ending_keep", "data_shard", 3, -29, None, "keep a sample", True)]
        + collect("minutes", "log_terminal", [(-12, -7.5, EAST), (12, 4, WEST), (8, -13, WEST)],
                  "copy the minutes", False),
        SHOOTABLES=cats("glass", [(-5, 1.0, 3), (24, 2.4, 4.5), (-5, 3.05, -39)]),
        NOTES=[(12, -7.5, WEST, "'Strain G is stable. Sign here to say you were never told.'"),
               (-28, -5.5, EAST, "Lab notice: specimens are not to be spoken to."),
               (-8, -13, EAST, "'He volunteered first. He is still volunteering.'")],
        JUKEBOX=(8, -21, WEST),
        THEME=dict(sky="0.06, 0.1, 0.08", ambient="0.75, 0.9, 0.8", fog="0.07, 0.14, 0.1",
                   density=0.01, floor="0.18, 0.22, 0.2", wall="0.55, 0.6, 0.58", rain=False),
    ),
}


def build(map_id, tables):
    for key, value in tables.items():
        setattr(kit, key, value)
    kit.CACHE_POOL = CACHE_POOL
    kit.FLOOD = tables.get("FLOOD", [])
    kit.EXTRA_ENEMIES, kit.BOSS = EXTRAS[map_id]
    kit.OUT = kit.ROOT / "scenes" / "maps" / map_id / f"{map_id}.tscn"
    kit.build()


# map: (kinds it adds to its mode's, boss)
EXTRAS = {
    "cold_aisle": (["frostbound", "spitter", "leaper"], "archivist"),
    "helipad_9": (["gnats", "screamer", "shieldbearer"], "windlass"),
    "undertow": (["hauler", "mender", "spitter"], "siphon"),
    "glasshouse": (["jammer", "frostbound", "spitter", "leaper", "gnats", "screamer",
                    "shieldbearer", "hauler", "mender"], "patient_zero"),
}


if __name__ == "__main__":
    for name, tables in MAPS.items():
        build(name, tables)
