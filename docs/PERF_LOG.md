# Performance log

Command: `godot --path . --resolution 1920x1080 -s tools/godot/perf_stress.gd`
(stress map, 24 Husks at round 40, constant fire, vsync off, 60 s warm-up, 30 s measured).

## 2026-12-10 — Milestone 1 baseline

Dev PC: Ryzen 7 7800X3D, RTX 4080 Super, Forward+, 1080p.

| Measure | Result |
|---|---|
| Average frame rate | 1723 fps |
| 99th percentile frame | 1.50 ms |
| Worst frame | 2.42 ms |
| Worst physics step | 1.66 ms |
| Draw calls | 30 |
| Triangles drawn | 5,322 |

**Not yet verified against the target spec.** This PC is far faster than the target, and no
render-scale or quality preset that emulates the target GPU exists yet (that comes with the
settings menu in M2). The models are unanimated grey-box, so these numbers will rise.

## 2026-12-10 — M2 weapon feel (flash, tracers, bullet marks, sound)

Same PC and command, three runs.

| Measure | Result |
|---|---|
| Average frame rate | 1386–1461 fps |
| 99th percentile frame | 1.93–2.11 ms |
| Worst frame | 3.45 and 4.33 ms; one run had a single 26.72 ms frame that did not recur |
| Worst physics step | 1.96–2.36 ms |
| Draw calls | 31 |

## 2026-12-10: rigged, dismemberable Husk

Stress map, 1920x1080, vsync off, RTX 4080 Super: 24 alive, 993 fps average, 99th percentile 2.23 ms, worst 4.30 ms, 64 draw calls, 23,580 primitives. Still not measured on the target spec.

## 2026-12-10: weapon kits, modular kit, rain

Same PC and command: 965 fps average, 99th percentile 2.22 ms, worst 4.21 ms, 78 draw calls, 25,366 primitives. The stress map is not dressed with the kit, so it does not measure rain or the wet floor.

## 2026-12-10: Lantern Row

Noodle Atrium, round 20, 24 alive, 1920x1080, vsync off, RTX 4080 Super: 869 fps average, 99th percentile 2.24 ms, worst 5.06 ms, worst physics step 2.06 ms, 116 draw calls, 121,986 primitives. Run with `-s tools/godot/perf_stress.gd -- lantern_row`. Not measured on the target spec.
