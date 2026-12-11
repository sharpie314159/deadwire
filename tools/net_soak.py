"""Runs a networked soak: one host and several clients as separate headless processes.

    python tools/net_soak.py [--players 4] [--seconds 90] [--latency 100] [--round 25]
"""
import argparse
import subprocess
import sys
import tempfile
import time
from pathlib import Path

import paths


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--players", type=int, default=4)
    parser.add_argument("--seconds", type=int, default=90)
    parser.add_argument("--latency", type=int, default=100)
    parser.add_argument("--round", type=int, default=25)
    args = parser.parse_args()
    shared = [f"--players={args.players}", f"--seconds={args.seconds}",
              f"--latency={args.latency}", f"--round={args.round}"]
    peers = []
    with tempfile.TemporaryDirectory() as folder:
        for index in range(args.players):
            role = "host" if index == 0 else "client"
            log = Path(folder) / f"peer{index}.log"
            handle = log.open("w", encoding="utf-8")
            peers.append((subprocess.Popen(
                [paths.find("godot"), "--headless", "--path", str(paths.ROOT), "-s", "res://tools/net_soak.gd",
                 "--", f"--role={role}", *shared], stdout=handle, stderr=subprocess.STDOUT), handle, log))
            time.sleep(2.0 if index == 0 else 0.3)
        failed = False
        for process, handle, log in peers:
            try:
                process.wait(timeout=args.seconds + 150)
            except subprocess.TimeoutExpired:
                process.kill()
                failed = True
            handle.close()
            text = log.read_text(encoding="utf-8", errors="replace")
            report = [line for line in text.splitlines() if line.startswith("SOAK")]
            errors = [line for line in text.splitlines() if "ERROR" in line]
            print("\n".join(report) or f"{log.name}: no report")
            if errors:
                print(f"  {len(errors)} error lines, first: {errors[:3]}")
            failed = failed or not report or any("SCRIPT ERROR" in line for line in errors)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
