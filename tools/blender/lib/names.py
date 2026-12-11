"""Setting names for signage, from the same JSON the game reads."""
import json
from pathlib import Path

PATH = Path(__file__).resolve().parents[3] / "data" / "localization" / "setting_names.json"


def lookup(key):
    data = json.loads(PATH.read_text(encoding="utf-8"))
    return data[data["active"]][key]
