"""Writes scenes/maps/gauntlet/gauntlet.tscn: the boss arenas. Edit the tables, never
the scene."""
from build_lantern_row import ROOT, Scene, at, body

OUT = ROOT / "scenes" / "maps" / "gauntlet" / "gauntlet.tscn"
# The final arena sits apart; the player is moved there for the last fights.
FINAL = 80
# x, z, width, depth, height
COVER = [(-9, -6, 3, 3, 1.4), (9, -6, 3, 3, 1.4), (-9, 8, 3, 3, 1.4), (9, 8, 3, 3, 1.4),
         (0, -2, 4, 1, 1.0), (-14, 0, 1, 4, 1.0), (14, 0, 1, 4, 1.0), (0, 10, 4, 1, 1.0)]
FINAL_COVER = [(-8, -8, 4, 4, 1.4), (8, -8, 4, 4, 1.4), (-8, 8, 4, 4, 1.4), (8, 8, 4, 4, 1.4)]
# id, x, y, z: shoot all three and something else turns up
OMENS = [("omen_1", -19.4, 2.8, -15), ("omen_2", 19.4, 2.8, 4), ("omen_3", 3, 3.0, 19.4)]


def arena(scene, name, offset, half, cover):
    body(scene, f"{name}Floor", (half * 2, 0.5, half * 2), (offset, -0.25, 0), "floor")
    for side, size, centre in (("N", (half * 2, 4, 0.5), (offset, 2, -half - 0.25)),
                               ("S", (half * 2, 4, 0.5), (offset, 2, half + 0.25)),
                               ("W", (0.5, 4, half * 2), (offset - half - 0.25, 2, 0)),
                               ("E", (0.5, 4, half * 2), (offset + half + 0.25, 2, 0))):
        body(scene, f"{name}Wall{side}", size, centre)
    for i, (x, z, width, depth, height) in enumerate(cover):
        body(scene, f"{name}Cover{i}", (width, height, depth), (offset + x, height / 2, z))
    for i, (x, z, colour) in enumerate(((-10, -10, "1, 0.17, 0.84"), (10, -10, "0.16, 0.89, 0.95"),
                                        (-10, 10, "1, 0.65, 0.19"), (10, 10, "0.6, 0.35, 1"))):
        scene.node(f"{name}Light{i}", "OmniLight3D", ".", [
            at(offset + x, 3.6, z), f"light_color = Color({colour}, 1)", "light_energy = 2.0",
            "omni_range = 16.0"])


def build():
    scene = Scene()
    environment = scene.resource("Environment", "night", "\\n".join([
        "background_mode = 1", "background_color = Color(0.03, 0.02, 0.06, 1)",
        "ambient_light_source = 2", "ambient_light_color = Color(0.4, 0.4, 0.6, 1)",
        "ambient_light_energy = 0.9", "glow_enabled = true", "fog_enabled = true",
        "fog_light_color = Color(0.15, 0.05, 0.2, 1)", "fog_density = 0.012"]))
    scene.node("Gauntlet", "Node3D", None, [
        f'script = {scene.ext("Script", "res://scripts/core/game_map.gd")}',
        'player_spawn = NodePath("PlayerSpawn")', 'navigation = NodePath("Navigation")'],
        ("player_spawn", "navigation"))
    scene.node("WorldEnvironment", "WorldEnvironment", ".", [f"environment = {environment}"])
    scene.node("Moon", "DirectionalLight3D", ".", [
        "transform = Transform3D(0.8, -0.36, 0.48, 0, 0.8, 0.6, -0.6, -0.48, 0.64, 0, 10, 0)",
        "light_color = Color(0.6, 0.65, 1, 1)", "light_energy = 0.5"])
    scene.node("PlayerSpawn", "Marker3D", ".", [at(0, 0.1, 14)])
    scene.node("BossSpawn", "Marker3D", ".", [at(-4, 0.1, -13)])
    scene.node("FinalPlayer", "Marker3D", ".", [at(FINAL, 0.1, 14)])
    scene.node("FinalSpawn", "Marker3D", ".", [at(FINAL, 0.1, -10)])
    navmesh = scene.resource("NavigationMesh", "nav", "agent_radius = 0.5")
    scene.node("Navigation", "NavigationRegion3D", ".", [f"navigation_mesh = {navmesh}"])
    arena(scene, "Plaza", 0, 20, COVER)
    arena(scene, "Final", FINAL, 18, FINAL_COVER)
    lantern = scene.ext("PackedScene", "res://assets/models/props/prop_red_lantern.glb")
    for ident, x, y, z in OMENS:
        name = "Omen_" + ident.split("_")[1]
        scene.node(name, "Area3D", ".", [
            at(x, y, z), f'script = {scene.ext("Script", "res://scripts/systems/shoot_target.gd")}',
            f'trigger_id = &"{ident}"'])
        scene.node("Collision", "CollisionShape3D", name,
                   [at(0, 0.18, 0), f"shape = {scene.box_shape((0.5, 0.6, 0.5))}"])
        scene.node("Model", None, name, instance=lantern)
    scene.node("Dressing", "Node3D", ".", [
        f'script = {scene.ext("Script", "res://scripts/presentation/map_dressing.gd")}',
        'map = NodePath("..")', 'environment = NodePath("../WorldEnvironment")'],
        ("map", "environment"))
    scene.write(OUT)
    print(f"Wrote {OUT.relative_to(ROOT)}: {len(scene.nodes)} nodes")


if __name__ == "__main__":
    build()
