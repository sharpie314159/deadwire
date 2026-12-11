"""The shared palette: one dict of swatches drives the PNGs and every UV."""
import struct
import zlib
from pathlib import Path

import bpy

ROOT = Path(__file__).resolve().parents[3]
PALETTE_PNG = ROOT / "assets" / "materials" / "palette.png"
EMISSIVE_PNG = ROOT / "assets" / "materials" / "palette_emissive.png"
MATERIAL_NAME = "mat_palette"
EMISSIVE_NAME = "mat_palette_emissive"
SIZE = 256
CELLS = 16  # 16x16 grid of 16px swatches, one row per purpose
MAX_ENERGY = 4.0  # must match emission_energy_multiplier in mat_palette_emissive.tres

# name: hex, or (hex, emissive energy). Values from docs/CONCEPT_ART_PROMPTS.md section 18.
ROWS = [
    # Environment dark
    {"near_black_blue": "0a0d1a", "wet_asphalt": "1b1f2b", "steel": "4a5262",
     "concrete": "6b6f78", "rust": "7a4a32"},
    # Environment warm
    {"sodium_amber": "ffa630", "lamp_yellow": "ffd966", "brick": "8a4b3c",
     "paper_cream": "e8dcc0", "sodium_amber_lamp": ("ffa630", 1.5),
     "lamp_yellow_lamp": ("ffd966", 2.0)},
    # Neon
    {"neon_magenta": ("ff2bd6", 3.0), "neon_cyan": ("18e6ff", 3.0),
     "neon_violet": ("8a4dff", 2.5), "sign_red": ("ff2d3f", 2.5),
     "white_hot": ("f4fbff", 4.0)},
    # The Wired
    {"pale_skin": "c9c2b8", "bruised_skin": "7c6a80", "sickly_skin": "7e8f7a",
     "cloth_grey": "4b4f57", "cloth_brown": "5b4636", "bone": "d8d2be",
     "vein_cyan": ("18e6ff", 2.5), "fluid_cyan": ("18e6ff", 2.0),
     "fluid_magenta": ("ff2bd6", 2.0)},
    # Exposed cyber parts
    {"chrome": "c8d2dc", "dark_steel": "2e3440", "wire_copper": "c46a2b",
     "spark_yellow": ("fff27a", 3.5)},
    # Elements
    {"fire_orange": ("ff7a1a", 3.0), "water_blue": ("2f8cff", 2.5),
     "earth_ochre": ("c9902b", 2.0), "electric_white": ("fff7b0", 4.0),
     "air_mint": ("7dffc8", 2.5)},
    # Weapons
    {"gunmetal": "3a4048", "worn_steel": "8a929c", "polymer_black": "14161b",
     "brass": "b88a3a", "retro_cream": "d9cfb4"},
    # UI and markers
    {"white": "ffffff", "warning_red": ("ff3b30", 2.0), "interact_cyan": ("18e6ff", 2.5)},
]

SWATCHES = {}
for _row, _swatches in enumerate(ROWS):
    for _col, (_name, _value) in enumerate(_swatches.items()):
        _hex, _energy = _value if isinstance(_value, tuple) else (_value, 0.0)
        SWATCHES[_name] = (_col, _row, _hex, _energy)


def swatch_uv(name):
    """Centre of a swatch in Blender UV space (origin bottom-left)."""
    col, row = SWATCHES[name][:2]
    return ((col + 0.5) / CELLS, 1.0 - (row + 0.5) / CELLS)


def _scaled(hex_rgb, factor):
    """Scales an sRGB colour in linear light, which is how the engine reads emission."""
    out = bytearray()
    for value in bytes.fromhex(hex_rgb):
        c = value / 255.0
        linear = c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4
        linear *= factor
        c = linear * 12.92 if linear <= 0.0031308 else 1.055 * linear ** (1 / 2.4) - 0.055
        out.append(round(c * 255))
    return bytes(out)


def _write(path, colours):
    """Writes raw sRGB bytes directly, so Blender colour management cannot shift them."""
    cell = SIZE // CELLS
    raw = bytearray()
    for y in range(SIZE):
        raw.append(0)  # PNG filter type: none
        for x in range(SIZE):
            raw += colours.get((x // cell, y // cell), b"\x00\x00\x00")

    def chunk(tag, data):
        body = tag + data
        return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body))

    png = (b"\x89PNG\r\n\x1a\n"
           + chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 2, 0, 0, 0))
           + chunk(b"IDAT", zlib.compress(bytes(raw), 9))
           + chunk(b"IEND", b""))
    path.parent.mkdir(parents=True, exist_ok=True)
    if not path.exists() or path.read_bytes() != png:
        path.write_bytes(png)


def write_png():
    """The colour palette, plus the glow map (black wherever a swatch does not emit)."""
    _write(PALETTE_PNG, {(c, r): bytes.fromhex(h) for c, r, h, _ in SWATCHES.values()})
    _write(EMISSIVE_PNG, {(c, r): _scaled(h, e / MAX_ENERGY)
                          for c, r, h, e in SWATCHES.values() if e})


def get_material(emissive=False):
    name = EMISSIVE_NAME if emissive else MATERIAL_NAME
    material = bpy.data.materials.get(name)
    if material:
        return material
    write_png()
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    nodes = material.node_tree.nodes
    shader = nodes["Principled BSDF"]
    shader.inputs["Roughness"].default_value = 0.9
    texture = nodes.new("ShaderNodeTexImage")
    texture.image = bpy.data.images.load(str(PALETTE_PNG), check_existing=True)
    texture.interpolation = "Closest"
    material.node_tree.links.new(texture.outputs["Color"], shader.inputs["Base Color"])
    nodes.active = texture
    return material


def assign_swatch(obj, name, faces=None):
    """Collapses the UVs of the given polygons (default: all) onto one swatch.

    An object with any glowing face moves wholly to the emissive material, so it stays
    one surface and one draw call; its other faces are black in the glow map.
    """
    mesh = obj.data
    glows = SWATCHES[name][3] > 0
    if not mesh.materials:
        mesh.materials.append(get_material(glows))
    elif glows:
        mesh.materials[0] = get_material(True)
    layer = mesh.uv_layers.active or mesh.uv_layers.new(name="UVMap")
    uv = swatch_uv(name)
    for polygon in (mesh.polygons if faces is None else faces):
        for loop_index in polygon.loop_indices:
            layer.data[loop_index].uv = uv
