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
- [ ] **Re-sync docs:** pull the latest `CLAUDE.md` and `docs/` from the repo. The current `CLAUDE.md` has §10 (borrowed names swap table) and the updated §1. If your copy has no §10, it is stale.
- [ ] **Setting names:** `data/localization/setting_names.json` + `Names` accessor with both name sets, plus a GUT lint test that fails if a borrowed term appears outside the allowed files (`CLAUDE.md` §10)
- [ ] **Gamepad bindings** for every input action (keyboard/mouse bindings already exist), and an **explicit 60 Hz physics tick** (`physics/common/physics_ticks_per_second = 60`) with a test or startup assertion that reads it
- [ ] **`ProgressionService`** (stub: empty profile, versioned `schema_version`, atomic save/load + test) as an autoload (cosmetic ownership is just unlock ids in the profile; there is no purchase path, so **no `EntitlementService`**)
- [ ] **Neon palette:** cyberpunk palette PNG (neon, dark environment, element and Wired rows) + `mat_palette.tres` and the **emissive (glow) material variant**; re-export the test cube with the new palette and confirm the glow renders
- [ ] **Title screen** reading "DEADWIRE" (title from `Names`/project name, not hardcoded in scenes), with Play (opens a placeholder until the hub stub in M1), Settings and Quit
- [ ] **`tools/paths.local.json`** (git-ignored) recording the `godot` and `blender` executable paths, with scripts reading it
- [ ] **Smoke runs:** (1) boot → title screen → quit, and (2) a second run that skips the hub with `--mode=survival --map=...` (loads a placeholder test map, then quits)
- [ ] Update `docs/ROADMAP.md` boxes and record the pinned GUT version in `CLAUDE.md` §8

## M1 — Playable prototype ("one room, endless rounds")
Goal: the core Survival loop is fun in grey-box. Shoot, earn, buy, survive, die, see your round.

- [ ] `GameRoot` scene with Simulation / Presentation / Input / UI split per architecture doc
- [ ] **Hub stub:** title screen → Play → grey-box Aerie (a roof with a holographic mission console and one Survival option) → launch loads the test map; return to the hub on death. `HubMode` with firing disabled (tested)
- [ ] `MatchConfig`, `GameModeData`, abstract `GameModeController` + `SurvivalMode` (the only mode for now, but built through the abstraction)
- [ ] `StatBlock`, `StatModifier`, `ModifierStack` with stacking-order tests
- [ ] `PlayerCommand` + `LocalInputProvider`; `PlayerMovement` state machine with GROUND / SPRINT / CROUCH / AIR (walk, sprint, crouch, jump, mouse look), tick-based, driven by `MovementConfig`
- [ ] `CameraRig` in first-person mode attached to `ViewPivot`
- [ ] `HealthComponent`, regen, death → Game Over screen
- [ ] Hitscan weapon system reading stats from `ResolvedWeapon` (no attachments yet); Tally 9 placeholder; reload, ammo
- [ ] Melee knife
- [ ] Husk with grey-box capsule + NavigationAgent3D, brain state machine (spawn → chase → attack → die)
- [ ] Hitboxes (head/torso/limbs) with damage multipliers
- [ ] `WaveDirector` + `RoundCurve` (unit-tested), `MAX_ALIVE` cap, breather timer, seeded RNG
- [ ] `Economy` (unit-tested) with points per hit/kill
- [ ] One room, 4 spawn points, 2 barricaded windows (planks tear + Hold-E repair)
- [ ] One wall-buy (Breaker shotgun, grey-box)
- [ ] `PoolManager` for enemies + impact VFX
- [ ] HUD: round, points, ammo, crosshair, interact prompt, hit markers
- [ ] Stress map created; baseline perf recorded in `docs/PERF_LOG.md`

**Exit test:** Isaac can play from round 1 to death, buy the shotgun, and rounds visibly escalate.

## M2 — Art pass, game feel, advanced movement and dismemberment
Goal: replace grey-box with the neon low-poly style; make moving, shooting and hurting enemies feel great.

- [ ] Advanced movement: SLIDE, slide-jump, MANTLE, VAULT, air control, momentum with speed cap, coyote time, jump/slide buffers (all in `MovementConfig`, all with tests)
- [ ] Movement presentation: camera tilt and FOV kick on slide, view bob, landing dip, movement sounds
- [ ] Movement test course in a **Training Ground** map with a timer
- [ ] Mantle ledges and vault blocks added to the modular kit; enemies climb mantles slowly (nav links)
- [ ] Cyberpunk look: neon emissive materials, bloom/glow, rain particles, wet-floor fake reflections, dark environment lighting
- [ ] Dismemberment: `DismemberComponent` + `DismemberData`, per-part hitboxes, sever thresholds, gameplay effects (arm lost, crawl), bone-scale severing with pooled stump caps and 64-chunk pool, Gore setting (Full / Reduced / Off), tests
- [ ] Modular kit, barricade, Husk (dismemberment-ready rig, animated, LOD0–2), Tally 9 as socketed weapon kit + FP arms, Breaker (via Blender scripts)
- [ ] Player arms/body movement animations (slide, mantle, vault)
- [ ] Enemy animation set wired to `AnimationTree` with speed scaling; animation LOD by distance
- [ ] Weapon feel: recoil, sway, ADS, muzzle flash, tracers, impact decals (pooled), hit sounds; spread penalty while sliding/sprinting
- [ ] Death dissolve shader, enemy audio (idle/aggro/attack), round start/end stingers
- [ ] Lighting pass: neon glow, amber/blue contrast, rain, baked lightmap for the test room
- [ ] Settings menu (FOV, sensitivity, volume, graphics presets, crouch hold/toggle)

**Exit test:** a skilled player clearly moves faster and safer than a new player, and a new player isn't punished.

## M3 — Map 1 vertical slice: Lantern Row (Survival)
Goal: the full first map with progression through zones.

- [ ] Zones 1–6 built from the kit + set dressing; nav regions per zone; occlusion baked; mantle routes designed into the layout
- [ ] Doors/debris unlock zones; `SpawnManager` uses active zones only
- [ ] Power switch, Supply Cache (with relocation), 4 wall-buys
- [ ] Ripperdoc with the first cyberware installs (Subdermal Plating, Servo Hands, Backup Heart, Rapid Pulse), applied through `ModifierStack`
- [ ] Power-up drops (all five)
- [ ] Cyberware data foundations (`CyberwareData` stat-only implants) so Clinic installs are data-driven from the start
- [ ] Scuttler + Swarm special round
- [ ] Map hazard objects (puddles, fuse boxes, steam vents, gas lines, cooling fans) as placeholders until M5 connects them to elements
- [ ] Movement kill bonuses and optional style meter
- [ ] Perf: hold 60 FPS in the heaviest zone with 24 enemies

## M4 — Survival depth and Easter eggs
- [ ] Overclock Bench + upgraded weapon variants
- [ ] Remaining weapons (Hornet, Longhaul, Meridian Carbine, Grinder, Hammerfall, Flux Launcher)
- [ ] Plated Husk (armour plates as severable parts), Capacitor, Glitcher
- [ ] Head damage stages (jaw and crown chunks) and part-loss animations (crawl, one-arm attack)
- [ ] Holster Frame and Spring Legs cyberware
- [ ] `QuestData` / `QuestStepData` / `QuestDirector` / `QuestTrigger` with tests
- [ ] Small secrets on Lantern Row (jukebox song, neon cat figurines, lore notes)
- [ ] Side quests (Static Lance build, sysadmin log fragments, one more). Decision to confirm with Isaac at M4: the Static Lance is a side-quest reward only (not a Cache drop and not the main-quest prize)
- [ ] Main quest steps up to the final defend; final boss is a placeholder until M7 delivers the Ghost Choir
- [ ] Main menu, pause, game-over stats

## M5 — Gunsmith and weapon progression
- [ ] `AttachmentData`, `CaliberData`, `AmmoModData`, `WeaponBuild.resolve()` with budget/compatibility/unlock tests
- [ ] `WeaponAssembler` for viewmodel, world model and preview from sockets
- [ ] Universal attachments: 5 optics, 4 muzzles, 4 underbarrels; per-weapon barrels, mags, stocks for every launch weapon
- [ ] Calibers (light / standard / heavy / subsonic) and shotgun shell types
- [ ] **Elemental system:** `ElementData`, `ElementSubtypeData`, `StatusEffectData`, `ElementChart`, `StatusComponent` with buildup, affinity multipliers (×1.5 / ×0.5, capped), 5 elements × 3 subtypes, 5 reactions with cooldowns, enemy affinities, Pure ruleset handling, tests
- [ ] Elemental ammo as a Gunsmith slot (budget cost, weapon-XP unlocks) and HUD indicator
- [ ] Map hazards wired into the same status rules; pooled and capped status VFX; element colour and icon pass (colour-blind safe)
- [ ] Elemental interplay with dismemberment (char, brittle frost/Shatter, spark stumps, Corrosive on plates)
- [ ] Suppression affects which enemies hear shots (`noise_radius`)
- [ ] Optic ADS alignment via `aim_point`, reticle selection and colour
- [ ] Gunsmith UI in the main menu: slots, +/− stat bars, budget, 5 saved builds per weapon
- [ ] Workbench interactable for in-match changes (costs points)
- [ ] Weapon XP + part unlocks saved in the profile
- [ ] Camo shader, UV2 + mask on all weapons, pattern textures, 10+ camos per weapon, camo challenges via `ChallengeTracker`
- [ ] At least one skin per weapon

## M6 — Skill tree and meta-progression
- [ ] Player XP, level curve, `RunSummary` → `ProgressionService` grants at match end (tested)
- [ ] `SkillNodeData` / `SkillTreeData`; five branches (Runner, Marksman, Survivor, Tinkerer, Seeker), ~12 nodes each including choice nodes and capstones
- [ ] Unlock vs equip budget; free respec; 3 presets
- [ ] Both node kinds: small boosts and sidegrades/unlocks (new moves, trade-off choice nodes, elemental options); cap on total tree power
- [ ] Unlockable moves (Dodge step, Ground pound, Tactical sprint) gated by Runner nodes
- [ ] Cipher Chips currency
- [ ] Challenges per mode/map/weapon/boss; offline daily and weekly challenges from the date
- [ ] Pure ruleset toggle (skill tree and attachment stats off)
- [ ] Skill tree UI generated from data; run summary screen showing XP, level-ups and unlocks
- [ ] Prestige (from level 50)
- [ ] Profile migration test from the M0 schema to now

## M6b — Cyberware (loadout layer)
Goal: the body-slot implant system on top of the Clinic installs from M3. Needs the modifier stack (M1), movement (M2) and the profile (M6).

- [ ] `CyberwareData`, `AbilityData`, `CyberwareLoadout` with validation tests (slots, Load, tiers, unlocks)
- [ ] `CyberwareComponent`: passive modifiers via `ModifierStack`, Charge meter (regen, refill on kills), `ABILITY_1..3` commands, brownouts
- [ ] Static meter with Hum / Overdrive / Redline states, Coolant Loop and Clinic Tune-up
- [ ] Player-local time scale (`SimClock`) for Tempo Governor; seeded RNG for brownouts
- [ ] All 24 launch implants from design doc §9.5, with ability effect scripts
- [ ] Main-menu **Ripperdoc** screen: body diagram, Load bar, Static preview, 3 presets, Cipher Chip upgrades Mk I–III (gamepad navigable)
- [ ] In-match Ripperdoc: tier-ups and Tune-up for points, max installs per match
- [ ] Modular cyberware parts for first-person arms and full body (Blender scripts), animated parts, trim colour and chrome finish cosmetics
- [ ] HUD: Charge, Static, ability icons and cooldowns
- [ ] Unlock sources wired: challenges, bosses, Easter eggs, Cipher Chips
- [ ] Pure ruleset ignores loadout cyberware; Clinic installs stay
- [ ] Balance check: Normal beatable with no cyberware; no combination breaks the stat caps

## M6c — The Aerie hub (full)
Goal: the safe hub described in design doc §24, built on the services from M5, M6 and M6b.

- [ ] Aerie map from the modular kit: Landing Pad, Concourse, Hardline Arms with firing range, Ripperdoc, Quickhack Vendor, Food court, Skill terminal, Contracts board, Stash; occlusion baked; 60 FPS with the full crowd
- [ ] `ServicePortal` interactables opening the shared service UIs; every service navigable by gamepad focus
- [ ] `MissionSelectUI` with map hologram, mode picker, difficulty/Heat/Pure/seed, loadout check; builds a valid `MatchConfig`
- [ ] Zetatech AV takeoff and landing transitions hiding map loading; run summary on landing
- [ ] **Quickhacks** (§9.9): 8 launch programs, `quick_scan` targeting, Quickhack Vendor UI, Cortex slot sharing with daemons
- [ ] Ambient NPC crowd (pooled, ≤ 16), named NPCs with dialogue and hints, first-visit tutorial prompts, Starter loadout gift
- [ ] Food stands with optional meal buffs (ignored in Pure)
- [ ] Hub secrets: arcade cabinet minigame, rooftop parkour loop with ghost, hidden cat figurines, trophy wall
- [ ] Fast-travel marker, stash and cosmetics screen

## M7 — Boss Rush: "Gauntlet"
- [ ] `BossSim`, `BossData` with phases, `BossAttackData` with telegraph events, weak points
- [ ] Boss element affinities (design doc §20.3; the Ghost Choir rotates per phase)
- [ ] Bosses: The Klaxon, Brood Mother, The Lineman, Twin Sentinels, The Metronome, The Ghost Choir (art via Blender scripts)
- [ ] Arena sections carved from Lantern Row, plus one bespoke final arena
- [ ] `BossRushMode` + `BossSequencer`; armoury break between bosses (swap one attachment or implant); pick-your-builds loadout screen including cyberware
- [ ] Difficulty tiers Normal / Hard / Nightmare with new patterns, not just more HP
- [ ] Hidden 7th boss Easter egg
- [ ] Ghost Choir wired into the Survival main quest finale
- [ ] Rare boss events in Survival (round 25+)

## M8 — Roguelike: "Static Run"
- [ ] `StaticRunMode` with 20-round structure, elite rounds every 5th (mini-bosses from M7) and finale
- [ ] `SalvageCardData` + `SalvageSystem`: 1-of-3 pick UI, rarities, synergy tags, curses, rerolls; 40+ cards at launch
- [ ] `LayoutShuffler`: authored per-zone options for doors, wall-buys, Ripperdoc clinics, cache (seeded)
- [ ] Random starter weapon and one random Mk I implant from the player's unlocked pool
- [ ] Cyberware offered as Salvage cards (temporary Mk II/III upgrades, extra Charge, Static reducers)
- [ ] Heat levels 1–10 with XP multipliers
- [ ] Shareable run seed; determinism test (same seed + same commands → same card offers and layout)
- [ ] Short "anomaly" Easter egg events seeded into runs

## M9 — Launch polish (v1.0)
- [ ] Per-mode records shown on the AV mission console; hub polish pass (lighting, crowd, audio)
- [ ] Secrets & challenges page (discovered secrets, silhouettes for undiscovered)
- [ ] Training Ground finished: movement course with ghost replay, firing range for Gunsmith builds
- [ ] Balance pass across all three modes with a debug overlay (round, alive count, spawn queue, points/min, DPS by build); verify Normal is beatable with zero skill points
- [ ] Accessibility options (subtitles, colour-blind accents, shake toggle, hold/toggle for sprint/crouch/ADS)
- [ ] **Controller support:** default layouts, rebinding, aim assist (strength and curve in Settings), focus navigation in every menu, on-screen glyphs that follow the last-used device
- [ ] **Original audio pass:** Claude develops the soundtrack, stingers and SFX by script (`tools/audio/`), replacing CC0 placeholders; update `assets/audio/CREDITS.md`
- [ ] Cosmetics: confirm every cosmetic has an earn path and that no purchase path exists anywhere
- [ ] Perf pass on all maps and boss arenas; stress map at 60 FPS
- [ ] **Release gate:** `setting_names.json` switched to `original`, signage rebuilt, lint test green, docs searched, trademark check of title and names (required before any public release or sale)
- [ ] Export builds for **Windows and Linux** (no console or Steam Deck target); smoke-tested on both

## M10 — Third-person camera (post-launch)
- [ ] `CameraRig` third-person mode (spring arm, shoulder swap, collision)
- [ ] Aim correction from `ViewPivot` to camera crosshair target
- [ ] Full-body player animations (locomotion, advanced movement, aim offsets, reload) visible in TP
- [ ] Gunsmith attachments visible on the third-person weapon
- [ ] Settings toggle FP/TP; verify no gameplay code changed

## M11 — Co-op multiplayer, 2–4 players (post-launch)
- [ ] `NetSession` over ENet; lobby (host/join by IP); listen-server authority
- [ ] Command upload, server simulation, player state sync, client prediction + reconciliation for movement (including slide/mantle)
- [ ] Each client sends its equipped loadout (skill nodes + weapon builds) at match start; server validates
- [ ] Enemy and boss replication with snapshots + interpolation; event RPCs drive presentation (incl. boss telegraphs and quest steps)
- [ ] Downs/revives, spectate, per-player points, scaled enemy counts; co-op rules for all three modes
- [ ] Soak test: 4 players, round 25, latency simulation 100 ms

## Later / backlog
- More elements and reactions, an escape mode, daily seeded Static Run, maps beyond the planned five. **Not planned:** Steam integration, online accounts, purchases of any kind.

---

## Post-launch content milestones (v1.x)

These come after the v1.0 launch scope (M0–M9). They can be reordered, and M10 (third-person) and M11 (co-op) can run alongside them. Decisions behind them: **no Steam integration, 5 maps in total, local leaderboards and achievements, more enemy types, more skins and camos, no purchases of any kind.**

## M12 — Achievements (local)
- [ ] `AchievementData` + `AchievementTracker` sharing the challenge event filters (architecture §5.20), profile storage with migration, tests
- [ ] Toast UI, hub trophy wall, Achievements page on the Contracts board, hidden "???" entries
- [ ] ~60 achievements across the categories in design doc §27, with cosmetic rewards
- [ ] Achievement hooks for every system that exists at this point (modes, elements, dismemberment, cyberware, Easter eggs, hub secrets)

## M13 — Leaderboards (no Steam)
- [ ] `RunRecord`, `LeaderboardStore`, local boards per mode × map × ruleset × difficulty (design doc §26.1), shown in the hub and on the AV console
- [ ] `ReplayRecorder` and `ScoreCard` export/import (file and text code), Friends board
- [ ] `tools/verify_card.gd` headless verification; determinism test passes for every mode first
- [ ] Pure / Modded separation, version-mismatch handling
- [ ] **Decision for Isaac:** add the optional self-hosted board server (§26.3) now, or only if exporting cards proves annoying. Recommended: wait.

## M14 — Enemy expansion I
- [ ] Behaviour modules framework (architecture §5.21) and the Wave Director enemy-pool-per-map weights
- [ ] **Spitter**, **Leaper**, **Screamer**, **Shieldbearer**: Blender rigs and parts, dismemberment data, affinities, sounds, behaviours, tests
- [ ] **Frostbound Husk** variant
- [ ] Balance pass with the existing enemies on Lantern Row (optional enemy pool entries for testing)

## M15 — Map 2: Cold Aisle
- [ ] Map kit extension, palette accent, 5 zones, nav, occlusion, hazards (coolant, fans, busbars), 5+ wall-buys, Ripperdoc clinics, Workbench
- [ ] The Archivist boss with phases and affinities; "restore the last backup" quest; small and side secrets; unique camo
- [ ] Static Run layout options, map challenges and achievements, leaderboard keys, hub mission hologram and unlock rule
- [ ] `tools/validate_map.gd` passes; 60 FPS in the heaviest zone

## M16 — Map 3: Helipad 9
- [ ] Same map package as M15, with wind gusts (push), lightning rods, fuel drums
- [ ] **Gnat Swarm** (flying), plus Screamer and Shieldbearer in the pool
- [ ] The Windlass boss; "bring the Zetatech AV home" quest

## M17 — Map 4: Undertow
- [ ] Same map package, with rising water levels per round, soak/conduct hazards, gas pockets
- [ ] **Hauler** and **Mender** enemies, Spitter in the pool
- [ ] The Siphon boss; "drain the Cistern" quest

## M18 — Map 5: The Glasshouse (finale)
- [ ] Same map package, with sprinklers, containment lasers and vents
- [ ] **Jammer** enemy; all earlier enemies in the pool
- [ ] **Patient Zero** final boss; "purge Strain G" quest and two endings
- [ ] **Extended Gauntlet** (ten bosses) with its own leaderboards and achievements

## M19 — Cosmetics expansion (earned only)
- [ ] 25+ camos per weapon (up from 10) and 3+ skins per weapon (up from 1), with new challenge ladders
- [ ] Cyberware chrome finishes (8) and trim colours (16), first-person arm and body skins
- [ ] Zetatech AV liveries, calling cards, movement trails, weapon charms
- [ ] Every cosmetic has an earn path (challenge, achievement, boss, Easter egg, map clear or leaderboard rank). **No cosmetic is purchasable.**

## M20 — The Blackwall branch (post-game)
- [ ] Boss-kill tracking (`counts_for_quarantine_unlock` on `BossData`), Signal Core drops, profile fields with migration and test
- [ ] `quarantine` element: Isolate, Purge, Firebreak subtypes; Severed status; Lockout and Hard Reset reactions; affinities; tests (design doc §19.5.3)
- [ ] Sixth skill branch with ~12 nodes, two choice nodes and the Zero Day capstone; gate on all ten bosses (§19.5.1–19.5.2)
- [ ] Five {wall} implants that use Static as a resource and four {wall} quickhacks (§19.5.4–19.5.5); Blender parts for the implants
- [ ] Hub hooks: locked branch with boss silhouettes, Kessel's shelf, the Broker's tab; Pure ruleset off-switches; Modded boards only

---

## Tracking

| Milestone | Status | Notes |
|---|---|---|
| M0 Foundations | Not started | |
| M1 Prototype | Not started | |
| M2 Art, feel, movement, dismemberment | Not started | |
| M3 Map 1 slice | Not started | |
| M4 Survival depth + Easter eggs | Not started | |
| M5 Gunsmith | Not started | |
| M6 Skill tree | Not started | |
| M6b Cyberware | Not started | |
| M6c The Aerie hub | Not started | |
| M7 Boss Rush | Not started | |
| M8 Roguelike | Not started | |
| M9 Launch polish | Not started | |
| M10 Third-person | Not started | |
| M11 Co-op | Not started | |
| M12 Achievements | Not started | |
| M13 Leaderboards | Not started | Self-hosted server decision |
| M14 Enemy expansion I | Not started | |
| M15 Map 2: Cold Aisle | Not started | |
| M16 Map 3: Helipad 9 | Not started | |
| M17 Map 4: Undertow | Not started | |
| M18 Map 5: The Glasshouse | Not started | |
| M19 Cosmetics expansion | Not started | |
| M20 Blackwall branch | Not started | Needs all ten bosses (after M18) |
