"""Writes scenes/maps/aerie/aerie.tscn: the hub. Edit the tables, never the scene."""
from build_lantern_row import NORTH, SOUTH, ROOT, Scene, at, body, facing

OUT = ROOT / "scenes" / "maps" / "aerie" / "aerie.tscn"
HALF_X, NORTH_Z, SOUTH_Z = 20, -16, 16
PLAYER_SPAWN = (0, 8)
CONSOLE = (0, -4.5)
# name, x, z, service, prompt, sign
PORTALS = [
    ("Gunsmith", -14, -3, "gunsmith", "open the Gunsmith", "HARDLINE ARMS"),
    ("Range", -17, -8, "range", "use the firing range", "RANGE"),
    ("Clinic", -14, 5, "cyberware", "see Doc Kessel", "DOC KESSEL"),
    ("HackVendor", 14, 5, "hacks", "browse hacks", "THE BROKER"),
    ("Skills", 6, 1, "skills", "use the skill terminal", "SKILLS"),
    ("Contracts", 14, -3, "contracts", "read the contracts", "CONTRACTS"),
    ("FoodCourt", 10, 11, "meal", "order a dish", "NOODLES"),
    ("Arcade", 16, 11, "arcade", "play SIGNAL DODGE", "ARCADE"),
    ("Stash", -12, 12, "stash", "open your stash", "STASH"),
    ("Trophies", -17, 12, "trophies", "look over your trophies", "TROPHIES"),
    ("Settings", -5, 12, "settings", "change settings", "SETTINGS"),
    ("FastTravel", 3, 11, "av", "go to the AV", "TO THE AV"),
]
# name, x, z, speaker, lines, impressed line
TALKERS = [
    ("Dealer", -12.5, -1.5, "Rook", [
        "Parts cost budget. Nothing here is free of a catch.",
        "Use a gun and it opens up for you. Levels, kid.",
        "Elemental rounds. Match the weakness or waste them."], "Fifteen rounds out there? Take better care of my guns."),
    ("Doc", -12.5, 6.5, "Doc Kessel", [
        "Load is how much chrome your body forgives.",
        "Too much and you will hear the Static. I charge to quiet it.",
        "Actives sit on Z, X and C."], ""),
    ("Broker", 12.5, 6.5, "The Broker", [
        "Programs go in your Cortex. Three slots, choose well.",
        "Arc Jolt makes a Capacitor very unhappy."], ""),
    ("Pilot", 4, -7, "Vesh", [
        "Console picks the job. I just fly.",
        "Lantern Row first. Find the power switch before anything."], "They are saying your name on the Row."),
    ("Cook", 9, 12.5, "Mother Oda", [
        "Eat. One dish, one flight.", "The cats up here like being petted."], ""),
]
CATS = [("roof", 17.5, 1.45, -13), ("stall", -17.5, 0, 14), ("pad", -3.5, 0, -15)]
# Rooftop loop checkpoints; the first starts it.
COURSE = [(8, 0, -10), (11, 1.4, -11), (17, 1.4, -12), (17, 0, -6), (11, 0, -7), (8, 0, -10.5)]
# x, z, width, depth of the climbable roof blocks
BLOCKS = [(11, -12, 3, 3), (17, -12.5, 4, 4)]
# x, z, kind of civilian loop: two ends
CROWD = [(-8, 3, -8, -6), (8, -2, 8, 6), (-3, 14, 7, 14), (2, -12, -9, -12), (-6, 0, 2, 3),
         (11, 2, 18, 2), (-17, 1, -10, 10), (4, 6, -4, 5)]


def prop(scene, model):
    return scene.ext("PackedScene", f"res://assets/models/props/prop_{model}.glb")


def station(scene, name, x, z, script, props):
    scene.node(name, "Node3D", ".", [at(x, 0, z),
               f'script = {scene.ext("Script", f"res://scripts/systems/{script}.gd")}', *props])


def sign(scene, parent, text, height=2.5):
    scene.node("Sign", "Label3D", parent, [
        at(0, height, 0), "billboard = 1", "pixel_size = 0.006", "font_size = 64",
        "outline_size = 12", "modulate = Color(0.4, 0.95, 1, 1)", f'text = "{text}"'])


def build():
    scene = Scene()
    environment = scene.resource("Environment", "night", "\n".join([
        "background_mode = 1", "background_color = Color(0.03, 0.03, 0.08, 1)",
        "ambient_light_source = 2", "ambient_light_color = Color(0.35, 0.4, 0.6, 1)",
        "ambient_light_energy = 0.8", "glow_enabled = true", "fog_enabled = true",
        "fog_light_color = Color(0.1, 0.07, 0.2, 1)", "fog_density = 0.012"]))
    scene.node("Aerie", "Node3D", None, [
        f'script = {scene.ext("Script", "res://scripts/core/game_map.gd")}',
        'player_spawn = NodePath("PlayerSpawn")', 'navigation = NodePath("Navigation")'],
        ("player_spawn", "navigation"))
    scene.node("WorldEnvironment", "WorldEnvironment", ".", [f"environment = {environment}"])
    scene.node("Moon", "DirectionalLight3D", ".", [
        "transform = Transform3D(0.8, -0.36, 0.48, 0, 0.8, 0.6, -0.6, -0.48, 0.64, 0, 10, 0)",
        "light_color = Color(0.6, 0.65, 1, 1)", "light_energy = 0.4"])
    scene.node("PlayerSpawn", "Marker3D", ".", [at(PLAYER_SPAWN[0], 0.1, PLAYER_SPAWN[1])])
    navmesh = scene.resource("NavigationMesh", "nav", "agent_radius = 0.5")
    scene.node("Navigation", "NavigationRegion3D", ".", [f"navigation_mesh = {navmesh}"])

    depth = SOUTH_Z - NORTH_Z
    body(scene, "Floor", (HALF_X * 2, 0.5, depth), (0, -0.25, (NORTH_Z + SOUTH_Z) / 2), "floor")
    # Parapets: the roof is open to the sky, with a taller back wall behind the shops
    for name, size, centre in (
            ("ParapetNorth", (HALF_X * 2, 1.2, 0.5), (0, 0.6, NORTH_Z - 0.25)),
            ("ParapetSouth", (HALF_X * 2, 3.5, 0.5), (0, 1.75, SOUTH_Z + 0.25)),
            ("ParapetWest", (0.5, 3.5, depth), (-HALF_X - 0.25, 1.75, 0)),
            ("ParapetEast", (0.5, 1.2, depth), (HALF_X + 0.25, 0.6, 0))):
        body(scene, name, size, centre)
    for i, (x, z, width, deep) in enumerate(BLOCKS):
        body(scene, f"Ledge{i}", (width, 1.4, deep), (x, 0.7, z))
    # The pad's markings and the AV
    scene.node("Pad", "MeshInstance3D", ".", [
        at(0, 0.02, -10), f'mesh = {scene.box_mesh((9, 0.04, 8), "yard")}'])
    scene.node("AV", None, ".", [at(0, 0, -11.5)], instance=prop(scene, "av"))
    scene.node("Livery", "Node", ".", [
        f'script = {scene.ext("Script", "res://scripts/presentation/av_livery.gd")}',
        'av = NodePath("../AV")'], ("av",))

    station(scene, "MissionConsole", CONSOLE[0], CONSOLE[1], "mission_console", [])
    scene.node("Holograms", "Node3D", ".", [
        at(CONSOLE[0], 2.7, CONSOLE[1]),
        f'script = {scene.ext("Script", "res://scripts/presentation/map_holograms.gd")}'])
    scene.node("Model", None, "MissionConsole", instance=prop(scene, "console"))
    sign(scene, "MissionConsole", "MISSIONS", 2.1)

    for name, x, z, service, prompt, text in PORTALS:
        station(scene, name, x, z, "service_portal",
                [f'service = &"{service}"', f'prompt_text = "{prompt}"'])
        model = {"arcade": "arcade", "settings": "kiosk", "av": "kiosk",
                 "skills": "console", "contracts": "console",
                 "trophies": "kiosk"}.get(service, "stall")
        scene.node("Model", None, name, instance=prop(scene, model))
        sign(scene, name, text)

    for name, x, z, speaker, lines, impressed in TALKERS:
        quoted = ", ".join(f'"{line}"' for line in lines)
        station(scene, name, x, z, "hub_talker", [
            f'speaker = "{speaker}"', f"lines = PackedStringArray({quoted})",
            f'impressed_line = "{impressed}"'])
        scene.node("Model", None, name, instance=prop(scene, "civilian_b"))

    for name, x, y, z in CATS:
        scene.node(f"Cat_{name}", "Node3D", ".", [
            at(x, y, z), f'script = {scene.ext("Script", "res://scripts/systems/hidden_figurine.gd")}',
            f'figurine_id = "{name}"'])
        scene.node("Model", None, f"Cat_{name}", instance=prop(scene, "neon_cat"))

    scene.node("ParkourCourse", "Node3D", ".", [
        f'script = {scene.ext("Script", "res://scripts/systems/parkour_course.gd")}'])
    for i, (x, y, z) in enumerate(COURSE):
        scene.node(f"Point{i}", "Marker3D", "ParkourCourse", [at(x, y, z)])

    for i, (x0, z0, x1, z1) in enumerate(CROWD):
        scene.node(f"Walker{i}", "Node3D", ".", [
            at(x0, 0, z0), f'script = {scene.ext("Script", "res://scripts/presentation/hub_walker.gd")}',
            f"target = Vector3({x1}, 0, {z1})"])
        scene.node("Model", None, f"Walker{i}",
                   instance=prop(scene, f"civilian_{'abc'[i % 3]}"))

    for i, (x, z, colour) in enumerate((
            (-14, 0, "1, 0.17, 0.84"), (14, 0, "0.16, 0.89, 0.95"), (0, -10, "1, 0.65, 0.19"),
            (0, 10, "0.6, 0.35, 1"), (12, 11, "1, 0.65, 0.19"), (-12, 11, "0.16, 0.89, 0.95"))):
        scene.node(f"Glow{i}", "OmniLight3D", ".", [
            at(x, 3.2, z), f"light_color = Color({colour}, 1)", "light_energy = 1.6",
            "omni_range = 11.0"])
    scene.node("Dressing", "Node3D", ".", [
        f'script = {scene.ext("Script", "res://scripts/presentation/map_dressing.gd")}',
        'map = NodePath("..")', 'environment = NodePath("../WorldEnvironment")'],
        ("map", "environment"))
    scene.write(OUT)
    print(f"Wrote {OUT.relative_to(ROOT)}: {len(scene.nodes)} nodes")


if __name__ == "__main__":
    build()
