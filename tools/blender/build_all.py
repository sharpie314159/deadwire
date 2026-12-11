"""Runs every build_*.py under tools/blender."""
import runpy
from pathlib import Path

HERE = Path(__file__).resolve().parent

for script in sorted(HERE.glob("*/build_*.py")):
    print(f"== {script.relative_to(HERE)}")
    runpy.run_path(str(script), run_name="__main__")
