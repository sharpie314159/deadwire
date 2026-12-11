"""Hornet SMG kit. Origin at the grip, barrel pointing +Y (forward in Godot).

Military 2088 look, traced from the SM-20 panel of the weapon concept sheet: flat grey
panels, folding frame stock, box magazine under the front, amber status lights.

Default barrel, magazine, stock and iron sights are separate objects with their origin on the
matching socket, so a replacement part can be snapped to the same place. Everything is
parented to "Hornet". The bolt, trigger and chambered round are separate so they can be
animated.

Animations (30 FPS, weapon only until the first-person arms rig exists):
fire, reload, reload_empty, draw, holster, inspect.
"""
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import bmesh  # noqa: E402
import bpy  # noqa: E402
from mathutils import Matrix, Vector  # noqa: E402

from lib import export, mesh_utils, palette, preview  # noqa: E402

TRIANGLE_BUDGET = 1800  # whole base weapon, docs/ART_PIPELINE.md 8.1
RAIL_WIDTH = 0.022

SIGHT_LINE_PX = 114  # top of the front post and rear ears
# Concept sheet pixels (SM-20 panel at 4x) to metres.
PIXEL = 0.00037
ORIGIN_PX = (690, 405)


def at(px, py):
    return ((px - ORIGIN_PX[0]) * PIXEL, (ORIGIN_PX[1] - py) * PIXEL)


SOCKETS = {
    "socket_optic": (0.0, *at(900, 148)),
    "socket_muzzle": (0.0, *at(1520, 240)),
    "socket_barrel": (0.0, *at(1385, 240)),
    "socket_underbarrel": (0.0, *at(1245, 330)),
    "socket_mag": (0.0, *at(985, 415)),
    "socket_stock": (0.0, *at(525, 240)),
}


def _finish(name, bm, swatch):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    mesh_utils.flat_shade(obj)
    palette.assign_swatch(obj, swatch)
    return obj


def box(swatch, size, centre):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=size, verts=bm.verts)
    bmesh.ops.translate(bm, vec=centre, verts=bm.verts)
    return _finish("part", bm, swatch)


def prism(swatch, profile, width, x=0.0, bevel=0.0):
    """Side profile of (y, z) points, extruded along X."""
    bm = bmesh.new()
    face = bm.faces.new([bm.verts.new((x - width / 2.0, y, z)) for y, z in profile])
    extruded = bmesh.ops.extrude_face_region(bm, geom=[face])
    moved = [v for v in extruded["geom"] if isinstance(v, bmesh.types.BMVert)]
    bmesh.ops.translate(bm, vec=(width, 0.0, 0.0), verts=moved)
    if bevel:
        # One segment on the long silhouette edges only, to catch the light.
        edges = [e for e in bm.edges if abs(e.verts[0].co.x - e.verts[1].co.x) < 1e-6]
        bmesh.ops.bevel(bm, geom=edges, offset=bevel, segments=1, affect="EDGES")
    return _finish("part", bm, swatch)


def rod(swatch, start, end, radius, sides=8, end_radius=None):
    """Capped low-sided cylinder between two points."""
    start, end = Vector(start), Vector(end)
    axis = end - start
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, segments=sides, radius1=radius,
                          radius2=radius if end_radius is None else end_radius,
                          depth=axis.length)
    bmesh.ops.rotate(bm, verts=bm.verts, matrix=axis.to_track_quat("Z", "Y").to_matrix())
    bmesh.ops.translate(bm, vec=(start + end) / 2.0, verts=bm.verts)
    return _finish("part", bm, swatch)


def side(swatch, outline, width, x=0.0, bevel=0.0):
    """Prism from an outline traced on the concept sheet."""
    return prism(swatch, [at(*point) for point in outline], width, x, bevel)


def both_sides(swatch, outline, half_width, thickness=0.0012):
    """Thin inlay on each flank: panels, lights and markings."""
    return [side(swatch, outline, thickness, flank * half_width) for flank in (-1.0, 1.0)]


def body():
    parts = [
        # Upper receiver, one large panel
        side("worn_steel", [(522, 188), (548, 160), (768, 160), (780, 180), (1370, 176),
                       (1388, 196), (1388, 246), (1018, 246), (978, 314), (522, 314)],
             0.05, bevel=0.003),
        side("steel", [(528, 314), (978, 314), (962, 346), (540, 346)], 0.046),
        # Recess and forward housing with the status light
        side("polymer_black", [(978, 314), (1018, 246), (1115, 246), (1115, 326),
                               (975, 326)], 0.04),
        side("steel", [(1112, 246), (1388, 246), (1388, 316), (1372, 332),
                          (1112, 332)], 0.052, bevel=0.002),
        # Magazine well
        side("steel", [(884, 314), (1048, 314), (1080, 405), (890, 426)], 0.044,
             bevel=0.003),
        # Grip and trigger guard
        side("gunmetal", [(608, 344), (758, 344), (750, 436), (722, 456), (668, 632),
                          (532, 584), (630, 394)], 0.034, bevel=0.004),
        side("worn_steel", [(538, 566), (674, 614), (668, 636), (530, 588)], 0.037),
        side("gunmetal", [(726, 436), (892, 424), (892, 450), (718, 458)], 0.014),
        # Flat top rail and low sights
        side("polymer_black", [(570, 160), (575, 148), (1380, 150), (1388, 178),
                               (780, 182), (768, 162)], RAIL_WIDTH),
        # Barrel collar
        side("polymer_black", [(1386, 206), (1404, 206), (1404, 274), (1386, 274)], 0.03),
    ]
    # Cooling slots near the front
    for px in (1200, 1252, 1304):
        parts += both_sides("polymer_black", [(px, 184), (px + 26, 184), (px + 20, 194),
                                              (px - 6, 194)], 0.025)
    parts += both_sides("sodium_amber_lamp", [(1204, 282), (1308, 282), (1308, 302),
                                              (1204, 302)], 0.0262)
    # Unit marking: two slashes
    for px in (900, 944):
        parts += both_sides("retro_cream", [(px, 304), (px + 22, 304), (px + 50, 262),
                                            (px + 28, 262)], 0.025)
    # Ejection port, right side only
    parts.append(side("polymer_black", [(556, 188), (924, 188), (924, 242), (556, 242)],
                      0.003, 0.0245))
    # Small ammo status display facing the player
    parts.append(box("sodium_amber_lamp", (0.018, 0.002, 0.004),
                     (0.0, at(522, 0)[0] - 0.0005, at(0, 208)[1])))
    return parts


def bolt():
    """Slides back along -Y in the ejection port, uncovering the chambered round."""
    parts = [
        # Solid carrier: hides the round completely while closed
        box("worn_steel", (0.005, 0.0405, 0.0164), (0.028, 0.05475, 0.072)),
        box("steel", (0.001, 0.026, 0.003), (0.0308, 0.058, 0.072)),
        # Charging handle at the rear
        box("gunmetal", (0.011, 0.007, 0.009), (0.0355, 0.0385, 0.072)),
    ]
    return parts


def chambered_round():
    return [
        rod("brass", (0.0255, 0.047, 0.072), (0.0255, 0.0625, 0.072), 0.0043, 6),
        rod("wire_copper", (0.0255, 0.0625, 0.072), (0.0255, 0.0705, 0.072), 0.0041, 6, 0.0012),
    ]


def trigger():
    return [side("polymer_black", [(772, 346), (802, 346), (796, 392), (818, 420),
                                   (800, 424), (768, 390)], 0.008)]


def barrel():
    z = SOCKETS["socket_muzzle"][2]
    return [
        rod("gunmetal", (0.0, at(1400, 0)[0], z), (0.0, at(1432, 0)[0], z), 0.0085, 8),
        rod("gunmetal", (0.0, at(1428, 0)[0], z), (0.0, at(1520, 0)[0], z), 0.0105, 8),
        rod("polymer_black", (0.0, at(1518, 0)[0], z), (0.0, at(1522, 0)[0], z), 0.005, 8),
        box("polymer_black", (0.022, 0.004, 0.007), (0.0, at(1465, 0)[0], z)),
    ]


def magazine():
    """Curved box magazine feeding from below."""
    return [
        side("gunmetal", [(914, 405), (1058, 398), (1070, 470), (1126, 690), (986, 724),
                          (934, 520)], 0.03, bevel=0.003),
        side("worn_steel", [(978, 702), (1124, 668), (1136, 704), (986, 738)], 0.034,
             bevel=0.002),
        *both_sides("polymer_black", [(950, 440), (1036, 436), (1094, 664), (1008, 686)],
                    0.015),
    ]


def stock():
    """Folding frame stock."""
    return [
        side("steel", [(120, 184), (466, 188), (466, 232), (120, 232)], 0.022,
             bevel=0.002),
        side("steel", [(122, 398), (288, 278), (324, 302), (146, 446)], 0.022,
             bevel=0.002),
        side("steel", [(288, 278), (306, 266), (466, 264), (466, 302), (324, 302)],
             0.022, bevel=0.002),
        side("worn_steel", [(62, 186), (78, 166), (134, 170), (124, 456), (72, 456),
                       (60, 440)], 0.036, bevel=0.003),
        side("polymer_black", [(52, 196), (62, 190), (60, 436), (52, 428)], 0.032),
        side("polymer_black", [(462, 190), (524, 188), (524, 306), (462, 298)], 0.04,
             bevel=0.002),
    ]


def sights():
    """Notch and post iron sights. A separate part, so an optic can replace it."""
    rear, front = (580, 626), (1330, 1378)
    parts = [
        side("gunmetal", [(rear[0], 150), (rear[0] + 6, 136), (rear[1] - 4, 136),
                          (rear[1], 150)], 0.02),
        side("gunmetal", [(front[0], 152), (front[0] + 6, 138), (front[1] - 4, 138),
                          (front[1], 152)], 0.02),
        # Front post with an amber aiming dot facing the player
        side("polymer_black", [(1346, 138), (1348, SIGHT_LINE_PX), (1362, SIGHT_LINE_PX),
                               (1368, 138)], 0.0035),
        box("sodium_amber_lamp", (0.003, 0.001, 0.003),
            (0.0, at(1346, 0)[0], at(0, SIGHT_LINE_PX)[1] - 0.0016)),
    ]
    for flank in (-1.0, 1.0):
        # Rear notch: two ears with their tops on the sight line
        parts.append(side("gunmetal", [(586, 136), (594, SIGHT_LINE_PX),
                                       (614, SIGHT_LINE_PX), (618, 136)],
                          0.005, 0.0065 * flank))
        # Front guards
        parts.append(side("gunmetal", [(1336, 138), (1348, 120), (1362, 120),
                                       (1374, 138)], 0.0025, 0.0085 * flank))
    return parts


def assemble(name, parts, origin):
    obj = mesh_utils.join(name, parts)
    obj.data.transform(Matrix.Translation(-Vector(origin)))
    obj.location = origin
    obj.data.name = name
    return obj


def socket(name, location):
    empty = bpy.data.objects.new(name, None)
    empty.empty_display_size = 0.02
    empty.location = location
    bpy.context.scene.collection.objects.link(empty)
    return empty


# Poses are offsets from rest: (frame, (x, y, z) metres, (pitch, roll, yaw) degrees).
# +pitch lifts the muzzle, +roll turns the left side up, +yaw swings the muzzle left.
REST = ((0.0, 0.0, 0.0), (0.0, 0.0, 0.0))


def _still(length):
    return [(0, *REST), (length, *REST)]


def _slide(*keys):
    """Bolt keys as (frame, metres pulled back)."""
    return [(frame, (0.0, -back, 0.0), (0.0, 0.0, 0.0)) for frame, back in keys]


def _pull(*keys):
    """Trigger keys as (frame, degrees pulled)."""
    return [(frame, (0.0, 0.0, 0.0), (-angle, 0.0, 0.0)) for frame, angle in keys]


def _round(*keys):
    """Chambered round keys as (frame, loaded). Unloaded tucks it inside the receiver."""
    return [(frame, (0.0 if loaded else -0.009, 0.0, 0.0), (0.0, 0.0, 0.0))
            for frame, loaded in keys]


def _mag(*keys):
    return [(frame, move, (tilt, 0.0, 0.0)) for frame, move, tilt in keys]


MAG_SWAP = _mag(
    (0, (0, 0, 0), 0), (11, (0, 0, 0), 0), (14, (0, 0.003, -0.012), 0),
    (20, (0, 0.022, -0.1), 8), (26, (0, 0.03, -0.42), 35),
    (31, (0, -0.02, -0.42), -25), (39, (0, 0.028, -0.12), -6),
    (44, (0, 0.01, -0.045), 0), (47, (0, 0.01, -0.047), 0), (49, (0, -0.001, 0.004), 0),
    (51, (0, 0, 0), 0))

GUN_SWAP = [
    (0, *REST),
    (8, (-0.01, -0.01, 0.015), (10, 28, 6)),
    (14, (-0.01, -0.012, 0.018), (12, 33, 7)),
    (17, (0.0, -0.01, 0.01), (9, 27, 5)),
    (30, (-0.01, -0.01, 0.015), (13, 31, 7)),
    (45, (-0.008, -0.01, 0.012), (11, 29, 6)),
    (49, (0.012, -0.01, 0.022), (14, 22, 4)),  # the magazine seats with a knock
    (53, (-0.006, -0.008, 0.01), (9, 30, 6)),
]

# name: (length in frames, {object: keys}). Objects left out hold their rest pose.
ANIMATIONS = {
    "draw": (20, {
        "Hornet": [(0, (0.04, -0.06, -0.24), (-55, -35, 18)), (9, (0.0, 0.0, 0.012), (9, 6, -3)),
                   (14, (0.0, 0.0, -0.004), (-3, -2, 1)), (20, *REST)],
        "HornetBolt": _slide((0, 0), (9, 0), (13, 0.037), (16, 0), (20, 0)),
    }),
    "holster": (14, {
        "Hornet": [(0, *REST), (3, (0.0, 0.0, 0.01), (6, -4, 0)),
                   (14, (0.05, -0.07, -0.26), (-58, -30, 16))],
    }),
    "reload": (60, {
        "Hornet": GUN_SWAP + [(60, *REST)],
        "HornetMag": MAG_SWAP + _mag((60, (0, 0, 0), 0)),
    }),
    "reload_empty": (78, {
        "Hornet": GUN_SWAP + [
            (60, (0.01, -0.005, 0.012), (7, -24, -5)),  # roll right to reach the bolt
            (66, (0.01, -0.025, 0.012), (9, -28, -6)),
            (70, (0.006, 0.012, 0.006), (2, -20, -4)),
            (78, *REST)],
        "HornetMag": MAG_SWAP + _mag((78, (0, 0, 0), 0)),
        "HornetBolt": _slide((0, 0.037), (61, 0.037), (66, 0.04), (68, 0), (70, 0.004),
                             (72, 0), (78, 0)),
        "HornetRound": _round((0, False), (66, False), (68, True), (78, True)),
    }),
    "fire": (5, {
        "Hornet": [(0, *REST), (1, (0.0, -0.016, 0.003), (3.5, 1.2, -0.5)),
                   (3, (0.0, -0.005, 0.001), (1.2, -0.5, 0.2)), (5, *REST)],
        "HornetBolt": _slide((0, 0), (1, 0.037), (3, 0.008), (4, 0), (5, 0)),
        "HornetTrigger": _pull((0, 0), (1, 18), (3, 18), (5, 0)),
        "HornetStock": [(0, *REST), (1, (0.0, 0.004, 0.0), (0, 0, 0)), (5, *REST)],
    }),
    "inspect": (110, {
        "Hornet": [(0, *REST),
                   (18, (-0.03, 0.0, 0.03), (8, 62, 22)),    # left side: gauge and charge bar
                   (42, (-0.028, 0.0, 0.034), (12, 70, 26)),
                   (60, (0.03, -0.01, 0.025), (10, -58, -24)),  # right side: bolt check
                   (82, (0.028, -0.01, 0.028), (14, -64, -27)),
                   (96, (0.0, -0.02, 0.02), (24, -6, 0)),
                   (110, *REST)],
        "HornetBolt": _slide((0, 0), (64, 0), (70, 0.034), (76, 0.034), (79, 0), (110, 0)),
        "HornetMag": _mag((0, (0, 0, 0), 0), (26, (0, 0, 0), 0), (31, (0, 0.005, -0.024), 3),
                          (37, (0, 0.005, -0.024), 3), (40, (0, -0.001, 0.003), 0),
                          (42, (0, 0, 0), 0), (110, (0, 0, 0), 0)),
    }),
}
# Exported rest pose is taken from the last tracks, so the list ends with ones starting at rest.
ANIMATED = ("Hornet", "HornetBolt", "HornetTrigger", "HornetMag", "HornetStock", "HornetRound")


def animate(objects):
    """One NLA track per animation on every moving part; the exporter merges them by name."""
    rest = {name: objects[name].location.copy() for name in ANIMATED}
    for animation, (length, tracks) in ANIMATIONS.items():
        for name in ANIMATED:
            obj = objects[name]
            data = obj.animation_data or obj.animation_data_create()
            action = bpy.data.actions.new(f"{name}_{animation}")
            data.action = action
            for frame, move, turn in tracks.get(name, _still(length)):
                pitch, roll, yaw = (math.radians(a) for a in turn)
                obj.location = rest[name] + Vector(move)
                obj.rotation_euler = (pitch, roll, yaw)
                obj.keyframe_insert("location", frame=frame)
                obj.keyframe_insert("rotation_euler", frame=frame)
            slot = data.action_slot
            data.action = None
            track = data.nla_tracks.new()
            track.name = animation
            strip = track.strips.new(animation, 0, action)
            strip.action_slot = slot
            obj.location = rest[name]
            obj.rotation_euler = (0.0, 0.0, 0.0)
    scene = bpy.context.scene
    scene.render.fps = 30
    scene.frame_set(0)


def build():
    mesh_utils.reset_scene()
    meshes = [
        assemble("Hornet", body(), (0.0, 0.0, 0.0)),
        assemble("HornetBarrel", barrel(), SOCKETS["socket_barrel"]),
        assemble("HornetMag", magazine(), SOCKETS["socket_mag"]),
        assemble("HornetStock", stock(), SOCKETS["socket_stock"]),
        assemble("HornetBolt", bolt(), (0.028, 0.054, 0.072)),
        assemble("HornetTrigger", trigger(), (0.0, *at(787, 346))),
        assemble("HornetSights", sights(), SOCKETS["socket_optic"]),
        assemble("HornetRound", chambered_round(), (0.0255, 0.055, 0.072)),
    ]
    total = sum(mesh_utils.triangle_count(obj) for obj in meshes)
    if total > TRIANGLE_BUDGET:
        raise ValueError(f"Hornet is {total} tris, over the {TRIANGLE_BUDGET} budget")
    print(f"Hornet: {total} tris")
    sockets = [socket(name, location) for name, location in SOCKETS.items()]
    objects = {obj.name: obj for obj in meshes + sockets}
    for obj in meshes[1:] + sockets:
        obj.parent = meshes[0]  # the root sits at the origin, so local space is unchanged
    animate(objects)
    export.export_glb("weapon", "hornet_base", meshes + sockets, "weapon_view",
                      animation_mode="NLA_TRACKS")
    preview.render_preview("weapon_hornet_base", target=(-0.02, 0.01, 0.02), distance=1.05)


build()
