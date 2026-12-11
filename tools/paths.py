"""Finds the Godot and Blender executables: environment variable, paths.local.json, then PATH."""
import json
import os
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LOCAL = ROOT / "tools" / "paths.local.json"


def find(tool):
    local = json.loads(LOCAL.read_text(encoding="utf-8")) if LOCAL.exists() else {}
    path = os.environ.get(tool.upper()) or local.get(tool) or shutil.which(tool)
    if not path:
        raise SystemExit(f"{tool} not found: set {tool.upper()} or add it to {LOCAL}")
    return path
