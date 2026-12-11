"""Project checks. Usage: python tools/run.py [assets|icons|import|test|smoke|all]"""
import subprocess
import sys

import paths


def run(tool, arguments, expect=None, strict=False):
    result = subprocess.run([paths.find(tool), *arguments], cwd=paths.ROOT, text=True,
                            encoding="utf-8", errors="replace",
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=600)
    print(result.stdout)
    failed = result.returncode != 0
    failed = failed or (expect is not None and expect not in result.stdout)
    failed = failed or (strict and ("ERROR" in result.stdout or "WARNING" in result.stdout))
    # A script that fails to load is skipped by Godot and GUT, not counted as a failure.
    failed = failed or "SCRIPT ERROR" in result.stdout
    if failed:
        raise SystemExit(f"FAILED (exit {result.returncode}): {tool} {' '.join(arguments)}")


def assets():
    subprocess.run([sys.executable, "tools/audio/build_sfx.py"], cwd=paths.ROOT, check=True)
    run("blender", ["--background", "--factory-startup", "--python-exit-code", "1",
                    "--python", "tools/blender/build_all.py"])


def icons():
    # Draws with the GPU, so it needs a display (not --headless). Run it after adding an
    # implant or skill node, then "import".
    run("godot", ["--path", ".", "res://tools/icons/build_icons.tscn"], expect="ICONS OK")


def import_project():
    run("godot", ["--headless", "--path", ".", "--import"])


def test():
    run("godot", ["--headless", "--path", ".", "-s", "addons/gut/gut_cmdln.gd", "-gexit"],
        expect="All tests passed")


def smoke():
    base = ["--headless", "--path", ".", "--quit-after", "600", "--", "--smoke"]
    run("godot", base, expect="SMOKE OK: title screen", strict=True)
    run("godot", [*base, "--mode=survival", "--map=test_map"],
        expect="SMOKE OK: map loaded", strict=True)


STEPS = {"assets": [assets], "icons": [icons], "import": [import_project], "test": [test],
         "smoke": [smoke],
         "all": [assets, import_project, test, smoke]}

if __name__ == "__main__":
    name = sys.argv[1] if len(sys.argv) > 1 else "all"
    if name not in STEPS:
        raise SystemExit(__doc__)
    for step in STEPS[name]:
        step()
    print(f"OK: {name}")
