"""Writes scenes/maps/lantern_row/lantern_row.tscn from the layout below.

Edit the tables and run `python tools/maps/build_lantern_row.py`; do not edit the scene.
Axes are Godot's: +X east, +Z south. Each wall item is placed by the wall it hangs on and
the direction `n` that points from that wall into its room.
"""
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "scenes" / "maps" / "lantern_row" / "lantern_row.tscn"

WALL = 0.5
HEIGHT = 3.5
DOOR_WIDTH = 2.4
WINDOW_WIDTH = 1.8
YARD_WIDTH, YARD_DEPTH = 6.5, 5.0
NORTH, SOUTH, EAST, WEST = (0, -1), (0, 1), (1, 0), (-1, 0)

# zone: (x0, z0, x1, z1). The zone "" is open from the start.
ROOMS = {
    "": (-9, -7, 9, 7),                  # Turnstile Plaza
    "substation": (-23, -7, -9, 7),
    "drainworks": (9, -7, 23, 7),
    "atrium": (-13, -29, 13, -7),        # Noodle Atrium
    "skybridge": (-3, -55, 3, -29),
    "spire": (-10, -71, 10, -55),        # Antenna Spire Base
}
# x, z, the wall runs along ("x" or "z"), zone opened, cost
DOORS = [
    (-9, 0, "z", "substation", 750), (9, 0, "z", "drainworks", 1250), (0, -7, "x", "atrium", 1000),
    (0, -29, "x", "skybridge", 1000), (0, -55, "x", "spire", 1500),
]
# x, z, n (into the room), zone
WINDOWS = [
    (-5, 7, NORTH, ""), (5, 7, NORTH, ""),
    (-18, -7, SOUTH, "substation"), (-23, 0, EAST, "substation"),
    (23, 0, WEST, "drainworks"), (16, 7, NORTH, "drainworks"),
    (-13, -18, EAST, "atrium"), (13, -18, WEST, "atrium"),
    (-9, -29, SOUTH, "atrium"), (9, -29, SOUTH, "atrium"),
    (-3, -39, EAST, "skybridge"), (3, -49, WEST, "skybridge"),
    (-10, -63, EAST, "spire"), (10, -63, WEST, "spire"), (0, -71, SOUTH, "spire"),
]
# x, z, width, depth: climbable, with navigation links on the sides listed
LEDGES = [
    (-8, -22, 5, 4, (SOUTH, EAST)), (8, -13, 4, 3, (NORTH, WEST)), (5, -62, 5, 3, (SOUTH, WEST)),
]
# x, z, width, depth: waist-high counters to vault
COUNTERS = [(1.5, -1, 3, 1), (0, -18, 4, 1), (-1.2, -43, 3, 1), (16, 0, 1, 3), (-16, 1, 3, 1)]
# x, z, n, weapon, cost
WALL_BUYS = [
    (-9, -4, EAST, "breaker", 750), (-9, 4, EAST, "tally9", 500),
    (-13, 7, NORTH, "hornet", 1000), (-13, -11, EAST, "meridian", 1200),
    (3, -35, WEST, "longhaul", 1250),
]
POWER_SWITCH = (-12, -7, SOUTH)
# Workbench: x, z, n
WORKBENCH = (12, 4, WEST)
# Tune-up chair: x, z, n
TUNE_UP = (-12, 2, EAST)
# Overclock Bench: x, z, n
BENCH = (-10, -69, EAST)
# x, z, n, implant
CLINICS = [
    (9, -4.5, WEST, "backup_heart"), (18, -7, SOUTH, "subdermal_plating"),
    (-8, -7, NORTH, "servo_hands"), (-6, -55, NORTH, "rapid_pulse"),
    (-23, 4, EAST, "spring_legs"), (23, 4.5, WEST, "holster_frame"),
]
CACHE_SPOTS = [(13, -11, WEST), (11.8, 7, NORTH), (6, -71, SOUTH)]
CACHE_POOL = ["breaker", "hornet", "longhaul", "meridian", "grinder", "hammerfall", "flux"]
# What each hazard does: element subtype, Hazard.Mode (pool, pulse, shot), damage, interval
HAZARD_RULES = {
    "puddle": ("soak", 0, 0, 1), "fan": ("gale", 1, 5, 5), "steam_vent": ("incendiary", 1, 25, 7),
    "fuse_box": ("shock", 2, 120, 20), "gas_line": ("incendiary", 2, 200, 25),
    "coolant": ("soak", 0, 3, 1), "busbar": ("shock", 1, 40, 8), "wind": ("gale", 1, 0, 9),
    "lightning_rod": ("shock", 1, 60, 11), "fuel_drum": ("incendiary", 2, 220, 30),
    "gas_pocket": ("incendiary", 2, 180, 25), "sprinkler": ("soak", 1, 0, 6),
    "laser": ("incendiary", 1, 30, 6),
}
# Weapons whose model has a longer name
MODELS = {"flux": "flux_launcher"}
# Metres a second that a gust carries a player
PUSH = {"wind": 3.5}
# x, z, element (unused), model, n or None for the open floor
HAZARDS = [
    (13, 3, 0, "puddle", None), (19.5, -3.5, 0, "puddle", None), (12, -4, 0, "puddle", None),
    (-23, -4, 1, "fuse_box", EAST), (5, -24, 2, "steam_vent", None),
    (10, -68, 2, "gas_line", WEST), (1.8, -46, 3, "fan", None),
]
PLAYER_SPAWN = (0, 4)
NAME = "LanternRow"
# What a later map changes: colours, cover, flood water and who lives there
THEME = dict(sky="0.04, 0.05, 0.1", ambient="0.55, 0.62, 0.75", fog="0.08, 0.07, 0.16",
             density=0.012, floor="0.16, 0.18, 0.22", wall="0.29, 0.32, 0.38", rain=True)
# x, z, width, depth, height: cover too tall to climb
BLOCKS = []
FLOOD = []
EXTRA_ENEMIES = []
BOSS = ""
QUESTS = ["counter_signal", "static_lance", "sysadmin_logs", "lanterns", "neon_cats"]
# Trigger id, prop model, x, z, n (None stands in the open), prompt, vanishes
TRIGGERS = [
    ("shard_atrium", "data_shard", -5.5, -25, None, "take the data shard", True),
    ("shard_drains", "data_shard", 21, 4, None, "take the data shard", True),
    ("shard_spire", "data_shard", -7, -58, None, "take the data shard", True),
    ("uplink_dish", "uplink_dish", 0, -66, None, "re-aim the dish", False),
    ("uplink_console", "log_terminal", 3, -71, SOUTH, "start the broadcast", False),
    ("lance_coil", "lance_part", -20, 5, None, "take the coil", True),
    ("lance_emitter", "lance_part", 20, -4.5, None, "take the emitter", True),
    ("lance_grip", "lance_part", 1.8, -53, None, "take the grip", True),
    ("lance_bench", "lance_part", -20, -5.5, None, "assemble the lance", False),
    ("log_1", "log_terminal", -23, -2.5, EAST, "copy the log", False),
    ("log_2", "log_terminal", 23, -2.5, WEST, "copy the log", False),
    ("log_3", "log_terminal", -13, -26, EAST, "copy the log", False),
    ("log_4", "log_terminal", -10, -58, EAST, "copy the log", False),
]
# Trigger id, prop model, x, y, z
SHOOTABLES = [
    ("lantern_1", "red_lantern", -8, 2.4, 6), ("lantern_2", "red_lantern", 12, 2.4, -9),
    ("lantern_3", "red_lantern", -2.4, 2.4, -31), ("lantern_4", "red_lantern", 9, 2.4, -69),
    ("cat_1", "neon_cat", 1.5, 1.0, -1), ("cat_2", "neon_cat", -22.5, 3.55, 6.5),
    ("cat_3", "neon_cat", 22.4, 3.55, -6.4), ("cat_4", "neon_cat", 8, 1.4, -13),
    ("cat_5", "neon_cat", -1.2, 1.0, -43),
]
# x, z, n, text
NOTES = [
    (-9, -2.5, EAST, "Courier notice: the district clinics are OFFERING FREE TUNE-UPS this week."),
    (13, -26, WEST, "'My screen keeps whispering. I unplugged it. It is still whispering.'"),
    (-3, -33, EAST, "Shutter order 88: nobody leaves Lantern Row until the signal is contained."),
    (10, -66, WEST, "'The choir is not on any frequency I can find. It is on all of them.'"),
]
JUKEBOX = (13, -23, WEST)


class Scene:
    def __init__(self):
        self.external = {}
        self.sub = {}
        self.nodes = []

    def ext(self, kind, path):
        if path not in self.external:
            self.external[path] = (str(len(self.external) + 1), kind)
        return f'ExtResource("{self.external[path][0]}")'

    def resource(self, kind, key, body):
        name = f"{kind}_{key}".replace(".", "p").replace("-", "m")
        self.sub.setdefault(name, f'[sub_resource type="{kind}" id="{name}"]\n{body}\n')
        return f'SubResource("{name}")'

    def box_shape(self, size):
        return self.resource("BoxShape3D", "_".join(f"{v:g}" for v in size),
                             f"size = Vector3({vec(size)})")

    def box_mesh(self, size, material="grey"):
        key = "_".join(f"{v:g}" for v in size) + material
        colour = {"grey": THEME["wall"], "floor": THEME["floor"],
                  "yard": "0.1, 0.11, 0.15", "plank": "0.5, 0.34, 0.2"}.get(material)
        if material == "lamp":
            body = ('albedo_color = Color(1, 0.65, 0.19, 1)\nemission_enabled = true\n'
                    'emission = Color(1, 0.65, 0.19, 1)\nemission_energy_multiplier = 2.0')
        elif material == "board":
            body = ('albedo_color = Color(0.05, 0.2, 0.28, 1)\nemission_enabled = true\n'
                    'emission = Color(0.05, 0.4, 0.5, 1)')
        else:
            body = f"albedo_color = Color({colour}, 1)\nroughness = 1.0"
        mat = self.resource("StandardMaterial3D", material, body)
        return self.resource("BoxMesh", key, f"material = {mat}\nsize = Vector3({vec(size)})")

    def node(self, name, kind, parent, props=(), paths=(), instance=None):
        head = f'[node name="{name}"'
        if kind:
            head += f' type="{kind}"'
        if parent is not None:
            head += f' parent="{parent}"'
        if paths:
            head += f' node_paths=PackedStringArray({", ".join(f"{chr(34)}{p}{chr(34)}" for p in paths)})'
        if instance:
            head += f" instance={instance}"
        self.nodes.append(head + "]\n" + "".join(f"{line}\n" for line in props))

    def write(self, path):
        text = f"[gd_scene load_steps={len(self.external) + len(self.sub) + 1} format=3]\n\n"
        for resource_path, (ident, kind) in self.external.items():
            text += f'[ext_resource type="{kind}" path="{resource_path}" id="{ident}"]\n'
        text += "\n" + "\n".join(self.sub.values()) + "\n" + "\n".join(self.nodes)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8", newline="\n")


def vec(values):
    return ", ".join(f"{v:g}" for v in values)


def at(x, y, z):
    return f"transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, {vec((x, y, z))})"


def facing(n, x, y, z):
    """Local +Z points along n."""
    nx, nz = n
    return f"transform = Transform3D({vec((nz, 0, nx, 0, 1, 0, -nx, 0, nz))}, {vec((x, y, z))})"


def sideways(n, x, y, z):
    """Local +X points along n, as wall-buys expect."""
    nx, nz = n
    return f"transform = Transform3D({vec((nx, 0, -nz, 0, 1, 0, nz, 0, nx))}, {vec((x, y, z))})"


def body(scene, name, size, centre, material="grey", parent="Navigation"):
    scene.node(name, "StaticBody3D", parent, [at(*centre), "collision_mask = 0"])
    scene.node("Collision", "CollisionShape3D", f"{parent}/{name}",
               [f"shape = {scene.box_shape(size)}"])
    scene.node("Mesh", "MeshInstance3D", f"{parent}/{name}",
               [f"mesh = {scene.box_mesh(size, material)}"])


def merged(intervals):
    out = []
    for start, end in sorted(intervals):
        if out and start <= out[-1][1] + 0.01:
            out[-1][1] = max(out[-1][1], end)
        else:
            out.append([start, end])
    return out


def cut(intervals, holes):
    for low, high in holes:
        kept = []
        for start, end in intervals:
            if high <= start or low >= end:
                kept.append((start, end))
                continue
            if low > start:
                kept.append((start, low))
            if high < end:
                kept.append((high, end))
        intervals = kept
    return intervals


def walls(scene):
    lines = {}
    for x0, z0, x1, z1 in ROOMS.values():
        for z in (z0, z1):
            lines.setdefault(("x", z), []).append((x0 - WALL / 2, x1 + WALL / 2))
        for x in (x0, x1):
            lines.setdefault(("z", x), []).append((z0, z1))
    count = 0
    for (axis, line), spans in sorted(lines.items()):
        holes = [((x if axis == "x" else z), DOOR_WIDTH) for x, z, runs, _, _ in DOORS
                 if runs == axis and (z if axis == "x" else x) == line]
        holes += [((x if axis == "x" else z), WINDOW_WIDTH) for x, z, n, _ in WINDOWS
                  if ("x" if n[0] == 0 else "z") == axis and (z if axis == "x" else x) == line]
        gaps = [(centre - width / 2, centre + width / 2) for centre, width in holes]
        for start, end in cut(merged(spans), gaps):
            length, middle = end - start, (start + end) / 2
            count += 1
            if axis == "x":
                body(scene, f"Wall{count}", (length, HEIGHT, WALL), (middle, HEIGHT / 2, line))
            else:
                body(scene, f"Wall{count}", (WALL, HEIGHT, length), (line, HEIGHT / 2, middle))


def window(scene, index, x, z, n, zone):
    nx, nz = n
    along_x = nx == 0
    size = lambda width, height, depth: (width, height, depth) if along_x else (depth, height, width)
    body(scene, f"Lintel{index}", size(WINDOW_WIDTH, 0.9, WALL), (x, 3.05, z))
    body(scene, f"Sill{index}", size(WINDOW_WIDTH, 0.9, WALL), (x, 0.45, z))

    # The yard outside, where the Wired gather.
    ox, oz = -nx, -nz
    side = (1, 0) if along_x else (0, 1)
    middle = (x + ox * (WALL / 2 + YARD_DEPTH / 2), z + oz * (WALL / 2 + YARD_DEPTH / 2))
    x0, x1 = middle[0] - (YARD_WIDTH if along_x else YARD_DEPTH) / 2, middle[0] + (YARD_WIDTH if along_x else YARD_DEPTH) / 2
    z0, z1 = middle[1] - (YARD_DEPTH if along_x else YARD_WIDTH) / 2, middle[1] + (YARD_DEPTH if along_x else YARD_WIDTH) / 2
    for name, (rx0, rz0, rx1, rz1) in ROOMS.items():
        if x0 < rx1 - 0.3 and x1 > rx0 + 0.3 and z0 < rz1 - 0.3 and z1 > rz0 + 0.3:
            raise SystemExit(f"The yard at {x}, {z} overlaps room '{name}'")
    body(scene, f"YardFloor{index}", size(YARD_WIDTH, 0.5, YARD_DEPTH), (middle[0], -0.25, middle[1]), "yard")
    back = (x + ox * (WALL / 2 + YARD_DEPTH), z + oz * (WALL / 2 + YARD_DEPTH))
    body(scene, f"YardBack{index}", size(YARD_WIDTH, HEIGHT, WALL), (back[0], HEIGHT / 2, back[1]), "yard")
    for flank in (-1, 1):
        px = middle[0] + side[0] * flank * YARD_WIDTH / 2
        pz = middle[1] + side[1] * flank * YARD_WIDTH / 2
        body(scene, f"YardSide{index}{'LR'[flank > 0]}", size(WALL, HEIGHT, YARD_DEPTH),
             (px, HEIGHT / 2, pz), "yard")

    name = f"Window{index}"
    scene.node(name, "Node3D", ".", [
        facing(n, x + nx * WALL / 2, 0, z + nz * WALL / 2),
        f'script = {scene.ext("Script", "res://scripts/systems/barricade.gd")}',
        'outside_point = NodePath("Outside")', 'inside_point = NodePath("Inside")',
    ], ("outside_point", "inside_point"))
    scene.node("Outside", "Marker3D", name, [at(0, 0, -1.3)])
    scene.node("Inside", "Marker3D", name, [at(0, 0, 0.8)])
    scene.node("Block", "StaticBody3D", name,
               [at(0, 1.3, -0.1), "collision_mask = 0", "collision_layer = 128"])
    scene.node("Collision", "CollisionShape3D", f"{name}/Block",
               [f"shape = {scene.box_shape((1.8, 2.6, 0.2))}"])
    scene.node("Planks", "Node3D", name, [
        f'script = {scene.ext("Script", "res://scripts/presentation/barricade_view.gd")}',
        'barricade = NodePath("..")'], ("barricade",))
    plank = scene.box_mesh((2, 0.17, 0.07), "plank")
    for i in range(5):
        scene.node(f"Plank{i + 1}", "MeshInstance3D", f"{name}/Planks",
                   [at(0, round(1.15 + 0.3 * i, 2), 0.04), f"mesh = {plank}"])
    for flank, label in ((-1, "A"), (1, "B")):
        sx = x + ox * 3.8 + side[0] * flank * 2
        sz = z + oz * 3.8 + side[1] * flank * 2
        scene.node(f"Spawn{index}{label}", "Marker3D", ".", [
            at(sx, 0, sz), f'script = {scene.ext("Script", "res://scripts/core/spawn_point.gd")}',
            f'barricade = NodePath("../{name}")', f'zone = &"{zone}"'], ("barricade",))
    scene.node(f"Lamp{index}", "MeshInstance3D", ".", [
        facing(n, x + nx * (WALL / 2 + 0.05), 2.75, z + nz * (WALL / 2 + 0.05)),
        f'mesh = {scene.box_mesh((1.4, 0.08, 0.08), "lamp")}'])


def stations(scene):
    for index, (x, z, runs, zone, cost) in enumerate(DOORS):
        name = f"Door{index}"
        n = SOUTH if runs == "x" else EAST
        scene.node(name, "Node3D", ".", [
            facing(n, x, 0, z), f'script = {scene.ext("Script", "res://scripts/systems/door.gd")}',
            f"cost = {cost}", f'zone = &"{zone}"', 'blocker = NodePath("Blocker")'], ("blocker",))
        scene.node("Blocker", "StaticBody3D", name, ["collision_mask = 0"])
        scene.node("Collision", "CollisionShape3D", f"{name}/Blocker",
                   [at(0, HEIGHT / 2, 0), f"shape = {scene.box_shape((DOOR_WIDTH, HEIGHT, 0.3))}"])

    inside = lambda x, z, n, depth: (x + n[0] * (WALL / 2 + depth), 0, z + n[1] * (WALL / 2 + depth))
    x, z, n = POWER_SWITCH
    scene.node("PowerSwitch", "Node3D", ".", [
        facing(n, *inside(x, z, n, 0.0)),
        f'script = {scene.ext("Script", "res://scripts/systems/power_switch.gd")}'])
    x, z, n = WORKBENCH
    scene.node("Workbench", "Node3D", ".", [
        facing(n, *inside(x, z, n, 0.0)),
        f'script = {scene.ext("Script", "res://scripts/systems/workbench.gd")}'])
    x, z, n = TUNE_UP
    scene.node("TuneUp", "Node3D", ".", [
        facing(n, *inside(x, z, n, 0.0)),
        f'script = {scene.ext("Script", "res://scripts/systems/tune_up.gd")}'])
    x, z, n = BENCH
    scene.node("OverclockBench", "Node3D", ".", [
        facing(n, *inside(x, z, n, 0.0)),
        f'script = {scene.ext("Script", "res://scripts/systems/overclock_bench.gd")}'])
    for x, z, n, implant in CLINICS:
        scene.node(f"Clinic_{implant}", "Node3D", ".", [
            facing(n, *inside(x, z, n, 0.0)),
            f'script = {scene.ext("Script", "res://scripts/systems/clinic.gd")}',
            f'implant = {scene.ext("Resource", f"res://data/cyberware/{implant}.tres")}'])
    for index, (x, z, n) in enumerate(CACHE_SPOTS):
        scene.node(f"CacheSpot{index}", "Marker3D", ".", [facing(n, *inside(x, z, n, 0.45))])
    pool = ", ".join(scene.ext("Resource", f"res://data/weapons/weapon_{w}.tres") for w in CACHE_POOL)
    spots = ", ".join(f'NodePath("../CacheSpot{i}")' for i in range(len(CACHE_SPOTS)))
    scene.node("SupplyCache", "Node3D", ".", [
        f'script = {scene.ext("Script", "res://scripts/systems/supply_cache.gd")}',
        f'pool = Array[{scene.ext("Script", "res://scripts/core/weapon_data.gd")}]([{pool}])',
        f"locations = [{spots}]"], ("locations",))

    for x, z, n, weapon, cost in WALL_BUYS:
        name = f"WallBuy_{weapon}"
        scene.node(name, "Node3D", ".", [
            sideways(n, *inside(x, z, n, 0.0)),
            f'script = {scene.ext("Script", "res://scripts/systems/wall_buy.gd")}',
            f'weapon = {scene.ext("Resource", f"res://data/weapons/weapon_{weapon}.tres")}',
            f"cost = {cost}"])
        scene.node("Board", "MeshInstance3D", name,
                   [at(0.03, 1.35, 0), f'mesh = {scene.box_mesh((0.05, 0.7, 1.4), "board")}'])
        size = 2.5 if weapon == "tally9" else 1.25
        scene.node("Gun", None, name, [
            f"transform = Transform3D({-size}, 0, 0, 0, {size}, 0, 0, 0, {-size}, 0.13, 1.35, 0)"],
            instance=scene.ext("PackedScene", f"res://assets/models/weapons/weapon_{MODELS.get(weapon, weapon)}_base.glb"))

    for index, (x, z, element, model, n) in enumerate(HAZARDS):
        name = f"Hazard{index}"
        place = at(x, 0, z) if n is None else facing(n, *inside(x, z, n, 0.0))
        subtype, mode, damage, interval = HAZARD_RULES[model]
        scene.node(name, "Node3D", ".", [
            place, f'script = {scene.ext("Script", "res://scripts/systems/hazard.gd")}',
            f'subtype = {scene.ext("Resource", f"res://data/elements/subtype_{subtype}.tres")}',
            f"mode = {mode}", f"damage = {float(damage)}", f"interval = {float(interval)}",
            f"push = {PUSH.get(model, 0.0)}"])
        scene.node("Model", None, name,
                   instance=scene.ext("PackedScene", f"res://assets/models/props/prop_hazard_{model}.glb"))


def secrets(scene):
    inside = lambda x, z, n, depth: (x + n[0] * (WALL / 2 + depth), 0, z + n[1] * (WALL / 2 + depth))
    prop = lambda model: scene.ext("PackedScene", f"res://assets/models/props/prop_{model}.glb")
    for trigger, model, x, z, n, prompt, vanishes in TRIGGERS:
        name = f"Trigger_{trigger}"
        scene.node(name, "Node3D", ".", [
            at(x, 0, z) if n is None else facing(n, *inside(x, z, n, 0.28)),
            f'script = {scene.ext("Script", "res://scripts/systems/quest_trigger.gd")}',
            f'trigger_id = &"{trigger}"', f'prompt_text = "{prompt}"',
            f"vanishes = {str(vanishes).lower()}"])
        scene.node("Model", None, name, instance=prop(model))
    for trigger, model, x, y, z in SHOOTABLES:
        name = f"Target_{trigger}"
        scene.node(name, "Area3D", ".", [
            at(x, y, z), f'script = {scene.ext("Script", "res://scripts/systems/shoot_target.gd")}',
            f'trigger_id = &"{trigger}"'])
        scene.node("Collision", "CollisionShape3D", name,
                   [at(0, 0.18, 0), f"shape = {scene.box_shape((0.34, 0.38, 0.34))}"])
        scene.node("Model", None, name, instance=prop(model))
    for index, (x, z, n, text) in enumerate(NOTES):
        name = f"Note{index}"
        scene.node(name, "Node3D", ".", [
            facing(n, *inside(x, z, n, 0.04)),
            f'script = {scene.ext("Script", "res://scripts/systems/lore_note.gd")}',
            f'text = "{text}"'])
        scene.node("Model", None, name, instance=prop("lore_note"))
    x, z, n = JUKEBOX
    scene.node("Jukebox", "Node3D", ".", [
        facing(n, *inside(x, z, n, 0.0)),
        f'script = {scene.ext("Script", "res://scripts/systems/jukebox.gd")}'])
    scene.node("Model", None, "Jukebox", instance=prop("jukebox"))
    scene.node("Music", "AudioStreamPlayer3D", "Jukebox", [
        at(0, 1, 0.2), f'stream = {scene.ext("AudioStream", "res://assets/audio/jukebox.wav")}',
        "unit_size = 8.0", 'bus = &"Music"'])


def build():
    scene = Scene()
    environment = scene.resource("Environment", "night", f"""background_mode = 1
background_color = Color({THEME["sky"]}, 1)
ambient_light_source = 2
ambient_light_color = Color({THEME["ambient"]}, 1)
ambient_light_energy = 0.55
tonemap_mode = 2
glow_enabled = true
glow_intensity = 0.9
glow_bloom = 0.08
fog_enabled = true
fog_light_color = Color({THEME["fog"]}, 1)
fog_density = {THEME["density"]}""")
    navmesh = scene.resource("NavigationMesh", "lantern", """geometry_parsed_geometry_type = 1
geometry_collision_mask = 1
agent_height = 1.75
agent_radius = 0.5
agent_max_climb = 0.25""")
    extras = []
    if EXTRA_ENEMIES:
        kind = scene.ext("Script", "res://scripts/core/enemy_data.gd")
        listed = ", ".join(scene.ext("Resource", f"res://data/enemies/enemy_{e}.tres")
                           for e in EXTRA_ENEMIES)
        extras.append(f"extra_enemies = Array[{kind}]([{listed}])")
    if BOSS:
        extras.append(f'boss = {scene.ext("Resource", f"res://data/bosses/boss_{BOSS}.tres")}')
    scene.node(NAME, "Node3D", None, [*extras,
        f'script = {scene.ext("Script", "res://scripts/core/game_map.gd")}',
        'player_spawn = NodePath("PlayerSpawn")', 'navigation = NodePath("Navigation")',
        "powered = false",
        f'quests = Array[{scene.ext("Script", "res://scripts/core/quest_data.gd")}]([' + ", ".join(
            scene.ext("Resource", f"res://data/quests/{q}.tres") for q in QUESTS) + "])"], ("player_spawn", "navigation"))
    scene.node("WorldEnvironment", "WorldEnvironment", ".", [f"environment = {environment}"])
    scene.node("Moon", "DirectionalLight3D", ".", [
        "transform = Transform3D(-0.866025, -0.353553, 0.353553, 0, 0.707107, 0.707107, -0.5, "
        "0.612372, -0.612372, 0, 6, 0)", "light_color = Color(0.7, 0.78, 1, 1)",
        "light_energy = 0.8", "shadow_enabled = true"])
    scene.node("PlayerSpawn", "Marker3D", ".", [at(PLAYER_SPAWN[0], 0, PLAYER_SPAWN[1])])
    scene.node("Navigation", "NavigationRegion3D", ".", [f"navigation_mesh = {navmesh}"])

    for zone, (x0, z0, x1, z1) in ROOMS.items():
        body(scene, f"Floor_{zone or 'plaza'}", (x1 - x0, 0.5, z1 - z0),
             ((x0 + x1) / 2, -0.25, (z0 + z1) / 2), "floor")
    walls(scene)
    for index, (x, z, n, zone) in enumerate(WINDOWS):
        window(scene, index, x, z, n, zone)

    for index, (x, z, width, depth, sides) in enumerate(LEDGES):
        body(scene, f"Ledge{index}", (width, 1.4, depth), (x, 0.7, z))
        for i, (nx, nz) in enumerate(sides):
            edge = width / 2 if nx else depth / 2
            scene.node(f"Link{index}_{i}", "NavigationLink3D", ".", [
                f"start_position = Vector3({vec((x + nx * (edge + 0.9), 0, z + nz * (edge + 0.9)))})",
                f"end_position = Vector3({vec((x + nx * (edge - 0.7), 1.4, z + nz * (edge - 0.7)))})"])
    for index, (x, z, width, depth) in enumerate(COUNTERS):
        body(scene, f"Counter{index}", (width, 1.0, depth), (x, 0.5, z))
    for index, (x, z, width, depth, height) in enumerate(BLOCKS):
        body(scene, f"Block{index}", (width, height, depth), (x, height / 2, z))
    if FLOOD:
        areas = ", ".join(f"Rect2({vec(area)})" for area in FLOOD)
        scene.node("Flood", "Node3D", ".", [
            f'script = {scene.ext("Script", "res://scripts/systems/flood.gd")}',
            f"areas = Array[Rect2]([{areas}])"])

    stations(scene)
    secrets(scene)
    scene.node("Dressing", "Node3D", ".", [
        f'script = {scene.ext("Script", "res://scripts/presentation/map_dressing.gd")}',
        'map = NodePath("..")', 'environment = NodePath("../WorldEnvironment")',
        f'rainy = {str(THEME["rain"]).lower()}'],
        ("map", "environment"))
    scene.write(OUT)
    print(f"Wrote {OUT.relative_to(ROOT)}: {len(scene.nodes)} nodes")


if __name__ == "__main__":
    build()
