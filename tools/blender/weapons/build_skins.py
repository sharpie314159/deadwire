"""Three skins per weapon: extra shells fitted to each base model's own outline.

Street is tape wraps, Corp is angled side shrouds with a light strip, Salvage is welded
plate and cable. Cosmetic only; the pieces sit just outside the factory surfaces.
"""
import json
import struct
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from lib import export, mesh_utils  # noqa: E402
from lib.shapes import box, slab  # noqa: E402

MODELS = Path(__file__).resolve().parents[3] / "assets" / "models" / "weapons"
# How far below the top of the gun counts as the receiver
UPPER = 0.075


def indices(doc, binary, index):
    accessor = doc["accessors"][index]
    view = doc["bufferViews"][accessor["bufferView"]]
    start = view.get("byteOffset", 0) + accessor.get("byteOffset", 0)
    kind = {5121: "B", 5123: "H", 5125: "I"}[accessor["componentType"]]
    return struct.unpack_from(f"<{accessor['count']}{kind}", binary, start)


def shells(corners, triangles):
    """Splits a mesh into its separate solids, joining corners that share a position."""
    keys = [tuple(round(c, 4) for c in point) for point in corners]
    parent = {key: key for key in keys}

    def find(key):
        while parent[key] != key:
            parent[key] = parent[parent[key]]
            key = parent[key]
        return key

    for i in range(0, len(triangles), 3):
        first = find(keys[triangles[i]])
        for other in triangles[i + 1:i + 3]:
            parent[find(keys[other])] = first
    found = {}
    for key, point in zip(keys, corners):
        found.setdefault(find(key), []).append(point)
    return list(found.values())


def volume(solid):
    size = [max(p[i] for p in solid) - min(p[i] for p in solid) for i in range(3)]
    return size[0] * size[1] * size[2]


def outline(path):
    """Vertices of the base model at rest, in Blender's axes (+Y is forward). Read from the
    file itself: importing it would leave the parts posed by whichever clip came first."""
    data = path.read_bytes()
    length = struct.unpack_from("<I", data, 12)[0]
    doc = json.loads(data[20:20 + length])
    binary = data[28 + length:]
    points = []
    solids = []

    def walk(index, base, found):
        node = doc["nodes"][index]
        at = base + Vector(node.get("translation", (0, 0, 0)))
        for primitive in doc["meshes"][node["mesh"]]["primitives"] if "mesh" in node else []:
            accessor = doc["accessors"][primitive["attributes"]["POSITION"]]
            view = doc["bufferViews"][accessor["bufferView"]]
            start = view.get("byteOffset", 0) + accessor.get("byteOffset", 0)
            stride = view.get("byteStride", 12)
            corners = []
            for i in range(accessor["count"]):
                x, y, z = struct.unpack_from("<3f", binary, start + i * stride)
                point = Vector((at.x + x, -(at.z + z), at.y + y))
                points.append(point)
                corners.append(point)
            if found is not None:
                found.extend(shells(corners, indices(doc, binary, primitive["indices"])))
        for child in node.get("children", []):
            walk(child, at, None)

    for root in doc["scenes"][doc.get("scene", 0)]["nodes"]:
        walk(root, Vector((0, 0, 0)), solids)
    # The biggest solid of the root mesh is the receiver, whatever sits on top of it.
    return points, max(solids, key=volume) if solids else points


def section(points, low, high, top):
    """Half width and centre of the receiver between two stations along the gun."""
    inside = [p for p in points if low <= p.y <= high and p.z >= top - UPPER]
    if len(inside) < 3:
        inside = [p for p in points if p.z >= top - UPPER]
    return (max(p.x for p in inside) - min(p.x for p in inside)) / 2, \
        (max(p.x for p in inside) + min(p.x for p in inside)) / 2


def skin(points, receiver, style):
    back = min(p.y for p in points)
    front = max(p.y for p in points)
    top = max(p.z for p in receiver)
    points = receiver
    length = front - back
    along = lambda share: back + length * share
    parts = []
    if style == "street":
        for i, share in enumerate((0.34, 0.46, 0.7)):
            half, x = section(points, along(share - 0.06), along(share + 0.06), top)
            colour = ("cloth_brown", "cloth_grey", "sodium_amber")[i]
            parts.append(box(colour, (half * 2 + 0.008, length * 0.045, UPPER), (x, along(share), top - UPPER / 2)))
    elif style == "corp":
        half, x = section(points, along(0.45), along(0.75), top)
        for side in (-1, 1):
            edge = x + side * (half + 0.006)
            parts.append(slab("dark_steel", (edge, along(0.6), top - UPPER, 0.01, length * 0.32),
                              (edge, along(0.55), top - 0.008, 0.01, length * 0.24)))
            parts.append(box("neon_cyan", (0.004, length * 0.22, 0.006),
                             (edge + side * 0.006, along(0.57), top - UPPER * 0.55)))
        parts.append(box("chrome", (half * 2 + 0.012, length * 0.05, 0.01), (x, along(0.78), top - 0.004)))
    else:
        half, x = section(points, along(0.3), along(0.6), top)
        parts.append(box("rust", (half * 2 + 0.01, length * 0.2, 0.014), (x, along(0.45), top + 0.002)))
        for share in (0.37, 0.53):
            parts.append(box("brass", (0.012, 0.012, 0.008), (x, along(share), top + 0.012)))
        parts.append(box("steel", (0.008, length * 0.16, UPPER * 0.6),
                         (x + half + 0.005, along(0.4), top - UPPER * 0.5)))
        parts.append(box("wire_copper", (0.008, length * 0.4, 0.008),
                         (x - half - 0.006, along(0.55), top - UPPER * 0.75)))
    return mesh_utils.join("Skin", parts)


if __name__ == "__main__":
    for path in sorted(MODELS.glob("weapon_*_base.glb")):
        stem = path.stem[len("weapon_"):-len("_base")]
        points, receiver = outline(path)
        for style in ("street", "corp", "salvage"):
            mesh_utils.reset_scene()
            export.export_glb("skin", f"{stem}_{style}", [skin(points, receiver, style)], "skin")
