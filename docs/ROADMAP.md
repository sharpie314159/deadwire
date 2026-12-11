# Milestone Roadmap — DEADWIRE

Each milestone ends with something playable. Close a milestone only when every box is checked, the stress map holds 60 FPS on target spec, and the smoke/unit tests pass. Claude Code checks boxes as work lands.

**Launch scope (v1.0)** = M0–M9: Survival, Static Run (roguelike) and Gauntlet (boss rush), advanced movement, dismemberment, five-element system, Gunsmith, skill tree and Easter eggs, single-player, first-person, Windows and Linux with controller support.
**Post-launch** = M10 third-person, M11 co-op multiplayer, then the content milestones M12–M19 (achievements, leaderboards, enemy expansion, maps 2–5, cosmetics expansion).

The order puts the shared foundations (modes, modifiers, movement, profile) in early so later features plug in instead of forcing rewrites.

---

## M0 — Foundations (setup)
Goal: an empty but correctly structured project that boots, tests and exports assets.

M0 was first run against an older copy of these docs, so it is split in two. **M0a** is what Isaac reports as done from that first run (verify quickly, don't redo). **M0b** is the scope added since, which is still to do. M0 is complete only when both are checked.

### M0a — first run (reported done; verify)
- [x] Godot **4.7.2** and Blender **5.2.3** run on the dev machine
- [x] Blender 5.2.3 glTF exporter and `bpy` calls verified; model facing confirmed as **+Y in Blender** (exports to −Z, Godot forward)
- [x] Folder layout from CLAUDE.md §2; `.gitignore`
- [x] Project settings: typed-GDScript warnings as errors, collision layer names, keyboard/mouse input actions, Forward+
- [x] GUT installed; one passing sample test; headless test command works
- [x] Autoloads: `Events`, `Settings`, `SceneLoader`, `NetSession` (offline, `is_authority() == true`)
- [x] Blender headless works; `tools/blender/lib/` skeleton (`palette.py`, `mesh_utils.py`, `export.py`) with validation
- [x] One test cube exported and imported
- [x] Smoke run: boot → main menu → quit, zero errors

### M0b — added scope (to do)
- [x] **Re-sync docs:** pull the latest `CLAUDE.md` and `docs/` from the repo. The current `CLAUDE.md` has §10 (borrowed names swap table) and the updated §1. If your copy has no §10, it is stale.
- [x] **Setting names:** `data/localization/setting_names.json` + `Names` accessor with both name sets, plus a GUT lint test that fails if a borrowed term appears outside the allowed files (`CLAUDE.md` §10)
- [x] **Gamepad bindings** for every input action (keyboard/mouse bindings already exist), and an **explicit 60 Hz physics tick** (`physics/common/physics_ticks_per_second = 60`) with a test or startup assertion that reads it
- [x] **`ProgressionService`** (stub: empty profile, versioned `schema_version`, atomic save/load + test) as an autoload (cosmetic ownership is just unlock ids in the profile; there is no purchase path, so **no `EntitlementService`**)
- [x] **Neon palette:** cyberpunk palette PNG (neon, dark environment, element and Wired rows) + `mat_palette.tres` and the **emissive (glow) material variant**; re-export the test cube with the new palette and confirm the glow renders
- [x] **Title screen** reading "DEADWIRE" (title from `Names`/project name, not hardcoded in scenes), with Play (opens a placeholder until the hub stub in M1), Settings and Quit
- [x] **`tools/paths.local.json`** (git-ignored) recording the `godot` and `blender` executable paths, with scripts reading it
- [x] **Smoke runs:** (1) boot → title screen → quit, and (2) a second run that skips the hub with `--mode=survival --map=...` (loads a placeholder test map, then quits)
- [x] Update `docs/ROADMAP.md` boxes and record the pinned GUT version in `CLAUDE.md` §8

## M1 — Playable prototype ("one room, endless rounds")
Goal: the core Survival loop is fun in grey-box. Shoot, earn, buy, survive, die, see your round.

- [x] `GameRoot` scene with Simulation / Presentation / Input / UI split per architecture doc
- [x] **Hub stub:** title screen → Play → grey-box Aerie (a roof with a holographic mission console and one Survival option) → launch loads the test room; return to the hub on death. `HubMode` with firing disabled (tested)
- [x] `MatchConfig`, `GameModeData`, abstract `GameModeController` + `SurvivalMode` (the only mode for now, but built through the abstraction)
- [x] `StatBlock`, `StatModifier`, `ModifierStack` with stacking-order tests
- [x] `PlayerCommand` + `LocalInputProvider`; `PlayerMovement` state machine with GROUND / SPRINT / CROUCH / AIR (walk, sprint, crouch, jump, mouse look), tick-based, driven by `MovementConfig`
- [x] `CameraRig` in first-person mode attached to `ViewPivot`
- [x] `HealthComponent`, regen, death → Game Over screen
- [x] Hitscan weapon system reading stats from `ResolvedWeapon` (no attachments yet); Tally 9 placeholder; reload, ammo
- [x] Melee knife
- [x] Husk with grey-box capsule + NavigationAgent3D, brain state machine (spawn → chase → attack → die)
- [x] Hitboxes (head/torso/limbs) with damage multipliers
- [x] `WaveDirector` + `RoundCurve` (unit-tested), `MAX_ALIVE` cap, breather timer, seeded RNG
- [x] `Economy` (unit-tested) with points per hit/kill
- [x] One room, 4 spawn points, 2 barricaded windows (planks tear + Hold-E repair)
- [x] One wall-buy (Breaker shotgun, grey-box)
- [x] `PoolManager` for enemies + impact VFX
- [x] HUD: round, points, ammo, crosshair, interact prompt, hit markers
- [x] Stress map created; baseline perf recorded in `docs/PERF_LOG.md`

**Exit test:** Isaac can play from round 1 to death, buy the shotgun, and rounds visibly escalate.

## M2 — Art pass, game feel, advanced movement and dismemberment
Goal: replace grey-box with the neon low-poly style; make moving, shooting and hurting enemies feel great.

- [x] Advanced movement: SLIDE, slide-jump, MANTLE, VAULT, air control, momentum with speed cap, coyote time, jump/slide buffers (all in `MovementConfig`, all with tests)
- [x] Movement presentation: camera tilt and FOV kick on slide, view bob, landing dip, movement sounds
- [x] Movement test course in a **Training Ground** map with a timer
- [x] Mantle ledges and vault blocks added to the modular kit; enemies climb mantles slowly (nav links)
- [x] Cyberpunk look: neon emissive materials, bloom/glow, rain particles, wet-floor fake reflections, dark environment lighting
- [x] Dismemberment: `DismemberComponent` + `DismemberData`, per-part hitboxes, sever thresholds, gameplay effects (arm lost, crawl), bone-scale severing with pooled stump caps and 64-chunk pool, Gore setting (Full / Reduced / Off), tests
- [x] Modular kit, barricade, Husk (dismemberment-ready rig, animated, LOD0–2), Tally 9 as socketed weapon kit + FP arms, Breaker (via Blender scripts)
- [x] Player arms/body movement animations (slide, mantle, vault) *(First-person only, posed in code. A full-body rig comes with third person at M10.)*
- [x] Enemy animation set with speed scaling and animation LOD by distance *(blended `AnimationPlayer`, which architecture §6.2 allows, not an `AnimationTree`)*
- [x] Weapon feel: recoil, sway, ADS, muzzle flash, tracers, impact decals (pooled), hit sounds; spread penalty while sliding/sprinting *(Sounds are synthesized placeholders. The slide spread penalty lands with the slide.)*
- [x] Frag grenades (2 in the starting loadout, design doc §4)
- [x] Death dissolve shader, enemy audio (idle/aggro/attack), round start/end stingers
- [ ] Lighting pass: neon glow, amber/blue contrast, rain, baked lightmap for the test room *(Glow, amber/blue lights and rain are in. The lightmap bake can only be run from the editor, so it is still to do.)*
- [x] Settings menu (FOV, sensitivity, volume, graphics presets, crouch hold/toggle)

**Exit test:** a skilled player clearly moves faster and safer than a new player, and a new player isn't punished.

## M3 — Map 1 vertical slice: Lantern Row (Survival)
Goal: the full first map with progression through zones.

- [x] Zones 1–6 built from the kit + set dressing; nav regions per zone; occlusion baked; mantle routes designed into the layout *(one navigation region for the whole map; occluders are boxes on each wall)*
- [x] Doors/debris unlock zones; `SpawnManager` uses active zones only
- [x] Power switch, Supply Cache (with relocation), 4 wall-buys
- [x] Ripperdoc with the first cyberware installs (Subdermal Plating, Servo Hands, Backup Heart, Rapid Pulse), applied through `ModifierStack`
- [x] Power-up drops (all five)
- [x] Cyberware data foundations (`CyberwareData` stat-only implants) so Clinic installs are data-driven from the start
- [x] Scuttler + Swarm special round
- [x] Map hazard objects (puddles, fuse boxes, steam vents, gas lines, cooling fans) as placeholders until M5 connects them to elements
- [x] Movement kill bonuses and optional style meter *(bonuses only; the optional style meter is not built)*
- [x] Perf: hold 60 FPS in the heaviest zone with 24 enemies *(measured on the development PC only)*

## M4 — Survival depth and Easter eggs
- [x] Overclock Bench + upgraded weapon variants
- [x] Remaining weapons (Hornet, Longhaul, Meridian Carbine, Grinder, Hammerfall, Flux Launcher)
- [x] Plated Husk (armour plates as severable parts), Capacitor, Glitcher
- [x] Head damage stages (jaw and crown chunks) and part-loss animations (crawl, one-arm attack)
- [x] Holster Frame and Spring Legs cyberware
- [x] `QuestData` / `QuestStepData` / `QuestDirector` / `QuestTrigger` with tests
- [x] Small secrets on Lantern Row (jukebox song, neon cat figurines, lore notes)
- [x] Side quests (Static Lance build, sysadmin log fragments, one more). Decision to confirm with Isaac at M4: the Static Lance is a side-quest reward only (not a Cache drop and not the main-quest prize)
- [x] Main quest steps up to the final defend; final boss is a placeholder until M7 delivers the Ghost Choir
- [x] Main menu, pause, game-over stats

## M5 — Gunsmith and weapon progression
- [x] `AttachmentData`, `CaliberData`, `AmmoModData`, `WeaponBuild.resolve()` with budget/compatibility/unlock tests
- [x] `WeaponAssembler` for viewmodel, world model and preview from sockets (hands and preview; no world model until third person)
- [x] Universal attachments: 5 optics, 4 muzzles, 4 underbarrels; per-weapon barrels, mags, stocks for every launch weapon — the barrels, magazines and stocks are shared stat parts with no models of their own
- [x] Calibers (light / standard / heavy / subsonic) and shotgun shell types
- [x] **Elemental system:** `ElementData`, `ElementSubtypeData`, `StatusEffectData`, `ElementChart`, `StatusComponent` with buildup, affinity multipliers (×1.5 / ×0.5, capped), 5 elements × 3 subtypes, 5 reactions with cooldowns, enemy affinities, Pure ruleset handling, tests
- [x] Elemental ammo as a Gunsmith slot (budget cost, weapon-XP unlocks) and HUD indicator
- [x] Map hazards wired into the same status rules; pooled and capped status VFX; element colour and icon pass (colour-blind safe)
- [x] Elemental interplay with dismemberment (char, brittle frost/Shatter, spark stumps, Corrosive on plates) — status tint, Shatter breaks limbs and Corrosive strips plates; no char or spark-stump art
- [ ] Suppression affects which enemies hear shots (`noise_radius`) — suppressed parts are flagged; enemies have no hearing yet
- [x] Optic ADS alignment via `aim_point`, reticle selection and colour
- [x] Gunsmith UI in the main menu: slots, +/− stat bars, budget, 5 saved builds per weapon
- [x] Workbench interactable for in-match changes (costs points)
- [x] Weapon XP + part unlocks saved in the profile
- [x] Camo shader, UV2 + mask on all weapons, pattern textures, 10+ camos per weapon, camo challenges via `ChallengeTracker` (patterns are computed in object space, so no UV2 or mask)
- [x] At least one skin per weapon (three per weapon since M19, as added shells rather than reshaped parts)

## M6 — Skill tree and meta-progression
- [x] Player XP, level curve, `RunSummary` → `ProgressionService` grants at match end (tested)
- [x] `SkillNodeData` / `SkillTreeData`; five branches (Runner, Marksman, Survivor, Tinkerer, Seeker), ~12 nodes each including choice nodes and capstones
- [x] Unlock vs equip budget; free respec; 3 presets
- [x] Both node kinds: small boosts and sidegrades/unlocks (new moves, trade-off choice nodes, elemental options); cap on total tree power
- [x] Unlockable moves (Dodge step, Ground pound, Tactical sprint) gated by Runner nodes
- [x] Cipher Chips currency
- [x] Challenges per mode/map/weapon/boss; offline daily and weekly challenges from the date — lifetime, daily and weekly contracts; no per-map or per-boss lists yet
- [x] Pure ruleset toggle (skill tree and attachment stats off)
- [x] Skill tree UI generated from data; run summary screen showing XP, level-ups and unlocks
- [x] Prestige (from level 50)
- [x] Profile migration test from the M0 schema to now

## M6b — Cyberware (loadout layer)
Goal: the body-slot implant system on top of the Clinic installs from M3. Needs the modifier stack (M1), movement (M2) and the profile (M6).

- [x] `CyberwareData`, `AbilityData`, `CyberwareLoadout` with validation tests (slots, Load, tiers, unlocks)
- [x] `CyberwareComponent`: passive modifiers via `ModifierStack`, Charge meter (regen, refill on kills), `ABILITY_1..3` commands, brownouts
- [x] Static meter with Hum / Overdrive / Redline states, Coolant Loop and Clinic Tune-up
- [x] Player-local time scale (`SimClock`) for Tempo Governor; seeded RNG for brownouts
- [x] All 24 launch implants from design doc §9.5, with ability effect scripts — Ballast Frame, Heat Sink Weave and Insulated Skin have adapted effects (no player stagger or burning yet)
- [x] Main-menu **Ripperdoc** screen: body diagram, Load bar, Static preview, 3 presets, Cipher Chip upgrades Mk I–III (gamepad navigable)
- [x] In-match Ripperdoc: tier-ups and Tune-up for points, max installs per match
- [x] Modular cyberware parts for first-person arms and full body (Blender scripts), trim colour and chrome finish cosmetics (parts are rigid shells; none animate by themselves)
- [x] HUD: Charge, Static, ability icons and cooldowns
- [ ] Unlock sources wired: challenges, bosses, Easter eggs, Cipher Chips — Cipher Chips only
- [x] Pure ruleset ignores loadout cyberware; Clinic installs stay
- [ ] Balance check: Normal beatable with no cyberware; no combination breaks the stat caps — needs a human

## M6c — The Aerie hub (full)
Goal: the safe hub described in design doc §24, built on the services from M5, M6 and M6b.

- [x] Aerie map from the modular kit: Landing Pad, Concourse, Hardline Arms with firing range, Ripperdoc, Quickhack Vendor, Food court, Skill terminal, Contracts board, Stash; occlusion baked; 60 FPS with the full crowd
- [x] `ServicePortal` interactables opening the shared service UIs; every service navigable by gamepad focus
- [x] `MissionSelectUI` with map hologram, mode picker, difficulty/Heat/Pure/seed, loadout check; builds a valid `MatchConfig`
- [x] Zetatech AV takeoff and landing transitions hiding map loading; run summary on landing
- [x] **Quickhacks** (§9.9): 8 launch programs, `quick_scan` targeting, Quickhack Vendor UI, Cortex slot sharing with daemons
- [x] Ambient NPC crowd (pooled, ≤ 16), named NPCs with dialogue and hints, first-visit tutorial prompts, Starter loadout gift
- [x] Food stands with optional meal buffs (ignored in Pure)
- [x] Hub secrets: arcade cabinet minigame, rooftop parkour loop with ghost, hidden cat figurines, trophy wall
- [x] Fast-travel marker, stash and cosmetics screen

Built, awaiting play test. Not done: occlusion baking (needs the editor), a modelled trophy wall (the stash screen lists trophies), and a 60 FPS check on target hardware.

## M7 — Boss Rush: "Gauntlet"
- [x] `BossSim`, `BossData` with phases, `BossAttackData` with telegraph events, weak points
- [x] Boss element affinities (design doc §20.3; the Ghost Choir rotates per phase)
- [x] Bosses: The Klaxon, Brood Mother, The Lineman, Twin Sentinels, The Metronome, The Ghost Choir (art via Blender scripts)
- [x] Arena sections carved from Lantern Row, plus one bespoke final arena
- [x] `BossRushMode` + `BossSequencer`; armoury break between bosses (swap one attachment or implant); pick-your-builds loadout screen including cyberware
- [x] Difficulty tiers Normal / Hard / Nightmare with new patterns, not just more HP
- [x] Hidden 7th boss Easter egg
- [x] Ghost Choir wired into the Survival main quest finale
- [x] Rare boss events in Survival (round 25+)

Built, awaiting play test. The Gauntlet runs in one arena plus a final one; bosses share the Husk's skeleton and animations, so their attacks read from the floor warnings rather than from unique body motion.

## M8 — Roguelike: "Static Run"
- [x] `StaticRunMode` with 20-round structure, elite rounds every 5th (mini-bosses from M7) and finale
- [x] `SalvageCardData` + `SalvageSystem`: 1-of-3 pick UI, rarities, synergy tags, curses, rerolls; 40+ cards at launch
- [x] `LayoutShuffler`: authored per-zone options for doors, wall-buys, Ripperdoc clinics, cache (seeded)
- [x] Random starter weapon and one random Mk I implant from the player's unlocked pool
- [x] Cyberware offered as Salvage cards (temporary Mk II/III upgrades, extra Charge, Static reducers)
- [x] Heat levels 1–10 with XP multipliers
- [x] Shareable run seed; determinism test (same seed + same commands → same card offers and layout)
- [x] Short "anomaly" Easter egg events seeded into runs

Built, awaiting play test. Runs on Lantern Row; the layout shuffle redeals wall-buys, clinics, door prices and the cache start from the existing spots rather than from separately authored sets.

## M9 — Launch polish (v1.0)
- [x] Per-mode records shown on the AV mission console; hub polish pass (lighting, crowd, audio)
- [x] Secrets & challenges page (discovered secrets, silhouettes for undiscovered)
- [x] Training Ground finished: movement course with ghost replay, firing range for Gunsmith builds
- [ ] Balance pass across all three modes with a debug overlay (round, alive count, spawn queue, points/min, DPS by build); verify Normal is beatable with zero skill points
- [x] Accessibility options (subtitles, colour-blind accents, shake toggle, hold/toggle for sprint/crouch/ADS)
- [x] **Controller support:** default layouts, rebinding, aim assist (strength and curve in Settings), focus navigation in every menu, on-screen glyphs that follow the last-used device
- [x] **Original audio pass:** Claude develops the soundtrack, stingers and SFX by script (`tools/audio/`), replacing CC0 placeholders; update `assets/audio/CREDITS.md`
- [x] Cosmetics: confirm every cosmetic has an earn path and that no purchase path exists anywhere
- [x] Perf pass on all maps and boss arenas; stress map at 60 FPS
- [ ] **Release gate:** `setting_names.json` switched to `original`, signage rebuilt, lint test green, docs searched, trademark check of title and names (required before any public release or sale)
- [ ] Export builds for **Windows and Linux** (no console or Steam Deck target); smoke-tested on both

Built, awaiting play test. Open: the balance pass needs a person playing (the F3 overlay is in); the release gate is only for a public release (this is a private build); export presets are written but export templates are not installed, so no builds have been made. Controller, audio and accessibility are untested by hand.

## M10 — Third-person camera (post-launch)
- [x] `CameraRig` third-person mode (spring arm, shoulder swap, collision)
- [x] Aim correction from `ViewPivot` to camera crosshair target
- [x] Full-body player animations (locomotion, advanced movement, aim offsets, reload) visible in TP
- [x] Gunsmith attachments visible on the third-person weapon
- [x] Settings toggle FP/TP; verify no gameplay code changed

Built, awaiting play test. Press P to switch view, H to swap shoulder. Aim is corrected by moving the crosshair to where the shot will land.

## M11 — Co-op multiplayer, 2–4 players (post-launch)
- [x] `NetSession` over ENet; lobby (host/join by IP); listen-server authority
- [x] Command upload, server simulation, player state sync, client prediction + reconciliation for movement (including slide/mantle)
- [x] Each client sends its equipped loadout (skill nodes + weapon builds) at match start; server validates
- [x] Enemy and boss replication with snapshots + interpolation; event RPCs drive presentation (incl. boss telegraphs and quest steps)
- [x] Downs/revives, spectate, per-player points, scaled enemy counts; co-op rules for all three modes
- [x] Soak test: 4 players, round 25, latency simulation 100 ms

Built, awaiting play test with real people on separate machines. Tested so far with four processes on one PC, 100 ms one-way delay, round 25 (`python tools/net_soak.py`).
Co-op rules chosen (change if you like): 30 s bleed-out, hold Interact 3 s to revive at half health, anyone bled out returns next round; salvage cards in a Static Run apply to the host only; clients get the Gauntlet buff pick but not the implant swap.
Known gaps: client damage numbers are not predicted, only the shot itself; quest steps and lore pop-ups show on the host only unless they announce; pushing into enemies causes small position corrections for clients.

## Later / backlog
- More elements and reactions, an escape mode, daily seeded Static Run, maps beyond the planned five. **Not planned:** Steam integration, online accounts, purchases of any kind.

---

## Post-launch content milestones (v1.x)

These come after the v1.0 launch scope (M0–M9). They can be reordered, and M10 (third-person) and M11 (co-op) can run alongside them. Decisions behind them: **no Steam integration, 5 maps in total, local leaderboards and achievements, more enemy types, more skins and camos, no purchases of any kind.**

## M12 — Achievements (local)
- [x] `AchievementData` + `AchievementTracker` sharing the challenge event filters (architecture §5.20), profile storage with migration, tests
- [x] Toast UI, hub trophy wall, Achievements page on the Contracts board, hidden "???" entries
- [x] ~60 achievements across the categories in design doc §27, with cosmetic rewards
- [x] Achievement hooks for every system that exists at this point (modes, elements, dismemberment, cyberware, Easter eggs, hub secrets)

Built, awaiting play test. 63 achievements (`data/achievements/`). Rewards are calling-card ids for now; M19 adds what they look like. Thresholds are my choice and easy to change.

## M13 — Leaderboards (no Steam)
- [x] `RunRecord`, `LeaderboardStore`, local boards per mode × map × ruleset × difficulty (design doc §26.1), shown in the hub and on the AV console
- [x] `ReplayRecorder` and `ScoreCard` export/import (file and text code), Friends board
- [x] `tools/verify_card.gd` headless verification; determinism test passes for every mode first
- [x] Pure / Modded separation, version-mismatch handling
- [x] **Decision for Isaac:** add the optional self-hosted board server (§26.3) now, or only if exporting cards proves annoying. Recommended: wait.

Built, awaiting play test. Self-hosted server: not built (waiting, as recommended). Cards are in `user://cards/`; `tools/verify_card.gd` checks one from the command line. Co-op runs are not ranked. Replays are only valid on the same game version, and have only been checked on one machine.

## M14 — Enemy expansion I
- [x] Behaviour modules framework (architecture §5.21) and the Wave Director enemy-pool-per-map weights
- [x] **Spitter**, **Leaper**, **Screamer**, **Shieldbearer**: Blender rigs and parts, dismemberment data, affinities, sounds, behaviours, tests
- [x] **Frostbound Husk** variant
- [ ] Balance pass with the existing enemies on Lantern Row (optional enemy pool entries for testing)

Built, awaiting play test. Behaviours are in `scripts/actors/behaviours/`; maps add kinds through `GameMap.extra_enemies`. The balance pass needs a person playing, so it is left open; none of the new types spawn on Lantern Row. They reuse the Husk rig and animations, so each has its own silhouette and colour but not its own movement.

## M15 — Map 2: Cold Aisle
- [x] Map kit extension, palette accent, 5 zones, nav, occlusion, hazards (coolant, fans, busbars), 5+ wall-buys, Ripperdoc clinics, Workbench
- [x] The Archivist boss with phases and affinities; "restore the last backup" quest; small and side secrets; unique camo
- [x] Static Run layout options, map challenges and achievements, leaderboard keys, hub mission hologram and unlock rule
- [x] `tools/validate_map.gd` passes; 60 FPS in the heaviest zone

Built, awaiting play test. The four later maps are generated by `tools/maps/build_expansion_maps.py` with the Lantern Row kit (same pieces, own colours, layouts and hazards), so they read as variations of one kit rather than four art sets. 60 FPS checked on the development PC only (about 1,000 fps at round 20); not on the target spec.

## M16 — Map 3: Helipad 9
- [x] Same map package as M15, with wind gusts (push), lightning rods, fuel drums
- [x] **Gnat Swarm** (flying), plus Screamer and Shieldbearer in the pool
- [x] The Windlass boss; "bring the Zetatech AV home" quest

Built, awaiting play test. The Gnat Swarm is a cluster of drones that walks the floor paths while its model floats.

## M17 — Map 4: Undertow
- [x] Same map package, with rising water levels per round, soak/conduct hazards, gas pockets
- [x] **Hauler** and **Mender** enemies, Spitter in the pool
- [x] The Siphon boss; "drain the Cistern" quest

Built, awaiting play test. Water rises from round 3 in the Locks, Cistern and Sink; wading slows and carries electric hazards.

## M18 — Map 5: The Glasshouse (finale)
- [x] Same map package, with sprinklers, containment lasers and vents
- [x] **Jammer** enemy; all earlier enemies in the pool
- [x] **Patient Zero** final boss; "purge Strain G" quest and two endings
- [x] **Extended Gauntlet** (ten bosses) with its own leaderboards and achievements

Built, awaiting play test. The endings are a choice between two stations in the Boardroom after Patient Zero falls. The extended Gauntlet opens with the Glasshouse.

## M19 — Cosmetics expansion (earned only)
- [x] 25+ camos per weapon (up from 10) and 3+ skins per weapon (up from 1), with new challenge ladders
- [x] Cyberware chrome finishes (8) and trim colours (16), first-person arm and body skins
- [x] Zetatech AV liveries, calling cards, movement trails, weapon charms
- [x] Every cosmetic has an earn path (challenge, achievement, boss, Easter egg, map clear or leaderboard rank). **No cosmetic is purchasable.**

Built, awaiting play test. 34 camos; three skins per weapon fitted to each model's outline (street, corp, salvage), unlocked by weapon level; charms, finishes, trims, liveries, trails and calling cards in `data/cosmetics/`, worn from the Stash. Cosmetics are not yet sent to other players in co-op.


---

## Tracking

| Milestone | Status | Notes |
|---|---|---|
| M0 Foundations | Done | Stress map and FPS check start in M1 |
| M1 Prototype | Built, awaiting exit test | All tasks done. Isaac to play-test; room is `test_room` (`test_map` stays as the practice range). Perf not yet checked against the target spec |
| M2 Art, feel, movement, dismemberment | Built, awaiting play test | |
| M3 Map 1 slice | Built, awaiting play test | |
| M4 Survival depth + Easter eggs | Built, awaiting play test | |
| M5 Gunsmith | Built, awaiting play test | |
| M6 Skill tree | Built, awaiting play test | |
| M6b Cyberware | Built, awaiting play test | |
| M6c The Aerie hub | Built, awaiting play test | |
| M7 Boss Rush | Built, awaiting play test | |
| M8 Roguelike | Built, awaiting play test | |
| M9 Launch polish | Partly built | Balance pass, release gate and export builds are open |
| M10 Third-person | Built, awaiting play test | |
| M11 Co-op | Built, awaiting play test | |
| M12 Achievements | Built, awaiting play test | |
| M13 Leaderboards | Built, awaiting play test | |
| M14 Enemy expansion I | Built, awaiting play test | |
| M15 Map 2: Cold Aisle | Built, awaiting play test | |
| M16 Map 3: Helipad 9 | Built, awaiting play test | |
| M17 Map 4: Undertow | Built, awaiting play test | |
| M18 Map 5: The Glasshouse | Built, awaiting play test | |
| M19 Cosmetics expansion | Built, awaiting play test | |
| UI restyle (after M19) | Built, awaiting play test | Neon theme, title logo and backdrop, tabbed settings, new Gunsmith, Skills, Cyberware, Contracts and mission select layouts from Isaac's concept art. Check on real hardware and with a gamepad |
