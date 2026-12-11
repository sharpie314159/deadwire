# Technical Architecture — DEADWIRE (Godot 4)

## 1. Platform and versions

| Item | Choice |
|---|---|
| Engine | **Godot 4.7.2** (pinned, confirmed by Isaac). Verify engine APIs against this version before use; note any differences here |
| DCC tool | **Blender 5.2.3**, run headless for all asset scripts |
| Language | GDScript, fully statically typed. C# / GDExtension only if profiling proves a hotspot (ask first). |
| Renderer | Forward+ (desktop). Avoid features with no Mobile/Compatibility fallback where cheap to do so. |
| Physics | Jolt (built in since Godot 4.4) as the default 3D physics engine; confirm in 4.7.2 and fall back to Godot Physics only if there is a problem |
| Navigation | `NavigationServer3D` with baked `NavigationRegion3D` per zone; RVO avoidance for crowds |
| Tests | **GUT** (decided) |
| Platforms | **Windows and Linux** (desktop). Mouse and keyboard first; gamepad planned (§5.1). No console or Steam Deck target |
| Dev machine | Windows 11, Ryzen 7 7800X3D, RTX 4080 Super, 32 GB DDR5 (Isaac's PC). This is much faster than the target spec, so **never judge performance by it alone**: test the stress map with a render-scale and quality preset that emulates the target GPU, and keep the budgets in §6 as the rule |
| Target | 60 FPS at 1080p on a mid-range GPU (GTX 1660 / RX 6600 class) with 24 enemies alive + VFX |

## 2. Architectural principles (multiplayer- and camera-ready)

The game ships single-player, first-person. It must grow into co-op multiplayer and a third-person camera **without rewriting gameplay**. Five rules make that possible:

1. **Simulation vs presentation.** Game rules (health, damage, points, round state, AI decisions, purchases) live in the *simulation layer*. Presentation (meshes, animations, cameras, VFX, sounds, HUD) only *reads* simulation state and listens to simulation events. Presentation never changes rules state.
2. **Input → Commands.** Devices are read only in `scripts/input/`. They produce a `PlayerCommand` per physics tick (move vector, look delta, buttons pressed). The player simulation consumes commands, never `Input` directly. Later, a network peer sends the same commands; a bot or replay can too.
3. **Authority.** Every state-changing action goes through a function on an authoritative system (`GameRules`, `Economy`, `WaveDirector`). In single-player, the local machine is the authority. In multiplayer, only the server calls these. Write code as `if not is_authority(): return` from day one (returns true in single-player).
4. **No "the player" singletons.** There is a `PlayerRegistry` that holds `0..N` players keyed by `peer_id`. Systems iterate players; enemies target "nearest valid player", not "the player". Points are per-player.
5. **Identity by ID.** Entities that matter across the network (players, enemies, interactables, pickups) have a stable integer `net_id` assigned by the authority. Events reference IDs, not node paths.

### Autoloads (allowed, kept minimal)

Autoloads are *services*, not state about a specific player.

| Autoload | Purpose |
|---|---|
| `Events` | Global signal bus for cross-system *notifications* (e.g. `round_started(round: int)`, `enemy_killed(enemy_id, killer_id, hit_zone)`). No state. |
| `Settings` | User settings (graphics, audio, input bindings); load/save. |
| `SceneLoader` | Threaded scene loading + transitions. |
| `NetSession` | Wraps `multiplayer` API. Single-player: offline peer, `is_authority() == true`. |
| `ProgressionService` | Loads/saves the local player profile (levels, skill tree, Gunsmith builds, camos, secrets). Never read during a match; see §5.11. |

Game state (`GameState`, `GameModeController`, `WaveDirector`, `Economy`, `PlayerRegistry`, `QuestDirector`, `PoolManager`) lives as children of the **`GameRoot`** scene, not as autoloads, so a match can be torn down and rebuilt cleanly and later instanced on a server.

## 3. Scene and node structure

```
Main (Node)                         scenes/main/main.tscn — boot, menus, owns GameRoot when in a match
└── GameRoot (Node)                 scenes/main/game_root.tscn
    ├── Simulation (Node)
    │   ├── GameModeController      Survival / StaticRun / BossRush subclass; owns match flow (§5.7)
    │   │   └── (mode systems)      SalvageSystem, LayoutShuffler, BossSequencer: added by the mode
    │   ├── GameState               round number, phase (BREATHER/ACTIVE/GAME_OVER), power on/off, seed
    │   ├── PlayerRegistry          peer_id → PlayerSim
    │   ├── Economy                 per-player points, purchase validation
    │   ├── WaveDirector            round curve, spawn queue, special rounds
    │   ├── SpawnManager            spawn points per zone, active zone tracking
    │   ├── EnemyRegistry           live enemies by net_id; spatial buckets for queries
    │   ├── QuestDirector           Easter egg step state (§5.12)
    │   ├── ChallengeTracker        counts challenge progress from Events for the run summary
    │   └── PoolManager             pools for enemies, projectiles, decals, pickups, VFX
    ├── Map (Node3D)                instanced from scenes/maps/<map>/<map>.tscn
    │   ├── Geometry / Lighting / WorldEnvironment
    │   ├── Zones (Node3D)          Zone nodes: spawns, barricades, nav region, unlocked flag
    │   └── Interactables (Node3D)  doors, wall-buys, cache spots, Ripperdoc clinics, benches, workbench, power switch
    │   └── QuestTriggers (Node3D)  generic trigger nodes with trigger_id for Easter eggs
    ├── Actors (Node3D)             runtime parent for players, enemies, pickups
    ├── Presentation (Node)
    │   ├── CameraRig               follows the local player's view target; FP or TP mode
    │   ├── AudioDirector           music state machine, positional SFX pool
    │   └── VFXDirector             impact/muzzle/blood VFX pooled emitters
    ├── Input
    │   └── LocalInputProvider      builds PlayerCommand per tick for the local peer
    └── UI (CanvasLayer)
        └── HUD                     binds to the local player's state via signals
```

### Player scene (`scenes/actors/player/player.tscn`)

```
Player (CharacterBody3D)            script: PlayerSim — consumes PlayerCommand, owns movement
├── Collision (CollisionShape3D)
├── Health (HealthComponent)
├── Movement (PlayerMovement)       movement state machine (§5.9)
├── Modifiers (ModifierStack)       all stat modifiers on this player (§5.8)
├── Cyberware (CyberwareComponent)  loadout, Charge, Static, abilities (§5.16)
├── Inventory (InventoryComponent) ResolvedWeapons, grenades, cyberware
├── Interactor (InteractorComponent) raycast/shape for "Hold E" targets
├── ViewPivot (Node3D)              yaw/pitch; the *aim origin* used by weapons (camera-independent)
│   └── WeaponMount (Node3D)        hitscan/projectile origin
├── Body (Node3D)                   PRESENTATION: full-body rig (hidden for local FP view)
└── FPArms (Node3D)                 PRESENTATION: first-person arms + weapon viewmodel
```

Weapons fire from `ViewPivot`, not from the camera. The `CameraRig` attaches to `ViewPivot` in first-person or to a spring arm behind the player in third-person. Switching modes toggles `Body`/`FPArms` visibility and the camera rig; no gameplay code changes.

### Enemy scene (`scenes/actors/enemies/<type>.tscn`)

```
Enemy (CharacterBody3D)             script: EnemySim (shared) + EnemyData resource
├── Collision (CollisionShape3D)    single capsule for movement
├── Hitboxes (Node3D)               Area3D per part: head, torso, limbs, armour plates (layer: hitbox); disabled when the part is severed
├── Health (HealthComponent)
├── Parts (DismemberComponent)      per-part health + severed bitmask (§5.15)
├── Status (StatusComponent)        elemental buildup, active statuses, reaction cooldown (§5.14)
├── Brain (EnemyBrain)              state machine: SPAWN → PATH_TO_BARRIER → BREACH → CHASE → ATTACK → CRAWL → STUNNED/FROZEN → DEAD
├── NavAgent (NavigationAgent3D)
└── Visual (Node3D)                 PRESENTATION: ONE skinned mesh + AnimationTree, LOD, VisibleOnScreenNotifier3D, StumpCaps (pooled), status VFX anchors
```

### Data resources (`data/`)

`WeaponData`, `AttachmentData`, `CaliberData`, `AmmoModData`, `ElementData`, `ElementSubtypeData`, `StatusEffectData`, `ElementChart`, `DismemberData`, `SkinData`, `CamoData`, `EnemyData`, `BossData`, `RoundCurve`, `EconomyConfig`, `CyberwareData`, `PowerUpData`, `InteractableData`, `MovementConfig`, `GameModeData`, `SalvageCardData`, `SkillNodeData`, `SkillTreeData`, `ChallengeData`, `QuestData`, `AbilityData`. Designers (and Claude) tune by editing `.tres`, not code.

## 4. GDScript conventions

Project settings (`project.godot` → `debug/gdscript/warnings`):
- `untyped_declaration` = Error
- `inferred_declaration` = Warn (prefer explicit types; `:=` allowed where the type is obvious)
- `unsafe_property_access`, `unsafe_method_access`, `unsafe_cast`, `unsafe_call_argument` = Warn
- `return_value_discarded` = Ignore

Example:

```gdscript
class_name HealthComponent
extends Node
## Authoritative hit points for an actor. Emits signals; presentation listens.

signal damaged(amount: float, source_id: int, hit_zone: StringName)
signal died(killer_id: int)

@export var max_health: float = 100.0

var current: float = 0.0


func _ready() -> void:
	current = max_health


func apply_damage(amount: float, source_id: int, hit_zone: StringName) -> void:
	if not NetSession.is_authority() or current <= 0.0:
		return
	current = maxf(current - amount, 0.0)
	damaged.emit(amount, source_id, hit_zone)
	if current == 0.0:
		died.emit(source_id)
```

## 5. Key systems

### 5.1 Input and commands
- `PlayerCommand` (RefCounted, or a packed struct later): `tick: int`, `move: Vector2`, `look_delta: Vector2`, `buttons: int` (bitmask: FIRE, AIM, RELOAD, INTERACT, SPRINT, CROUCH, JUMP, MELEE, GRENADE, SWAP, ABILITY_1, ABILITY_2, ABILITY_3).
- `LocalInputProvider` builds a command from `Input`; `GameRoot` asks for one each physics tick and hands it to the local `PlayerSim`, so tests and bots can replace the source. Physics interpolation is on, so rendering stays smooth above 60 FPS.
- **Gamepad-ready from day one:** every action is a Godot `InputMap` action with keyboard/mouse **and** gamepad bindings defined in M0. Look input is analog (stick) or mouse delta and both end up in `look_delta`; never check for a specific device in gameplay code. All menus and the Gunsmith/skill tree UI must be navigable with focus (D-pad/stick), not only the mouse. Aim assist (strength, curves) is added in M9 as a presentation-side modifier on `look_delta` before the command is built.
- Look is applied to the simulation yaw/pitch; the camera follows. (Later: client-side prediction applies the same command locally while sending it to the server.)

### 5.2 Weapons
- Hitscan via `PhysicsDirectSpaceState3D.intersect_ray` on the `hitbox` layer, with penetration by re-casting from exit point.
- Projectiles (grenades, Flux Launcher) are pooled `RigidBody3D` or kinematic nodes.
- A hit produces a `DamagePacket`: `physical` + `elemental` (element id, subtype id, amount), `source_id`, `hit_part`, `force`, `hit_position`, `hit_normal`. Physical damage = `base * zone_multiplier * falloff(distance) * upgrade_multiplier`, read from the weapon's `ResolvedWeapon` stats (base `WeaponData` + attachments + caliber + modifiers, §5.10). The target applies it through `HealthComponent`, `StatusComponent` and `DismemberComponent`, in that order.
- Fire request → validated by sim (ammo, cooldown) → hit resolution → `HealthComponent.apply_damage` → `Events.weapon_fired` for presentation (muzzle flash, sound, recoil anim).

### 5.3 Wave Director
- Reads `RoundCurve`. On round start, computes enemy count and composition, fills a spawn queue.
- Spawns respect `MAX_ALIVE` (24) and only use spawn points in **active zones** (zones the players have unlocked or are adjacent to).
- Deterministic given a seed (store `RandomNumberGenerator` with seed in `GameState`) — makes testing and later network sync easier.

### 5.4 Enemy AI
- Brain state machine runs at a **reduced tick** based on distance: near (<15 m) every physics frame, mid every 3rd, far every 6th. Stagger by `net_id % N`.
- Path requests are throttled: re-path at most every 0.5 s (near) to 2 s (far) or when target moves > 2 m.
- Barricade breach: enemies path to their window's `BreachPoint`, play tear animations at a fixed interval, then switch to the interior nav region.
- Avoidance: `NavigationAgent3D.avoidance_enabled` for near enemies only; far enemies follow path without RVO.
- Attack: simple distance + cone check; damage on animation event (presentation-agnostic timer in sim, animation is cosmetic).

### 5.5 Economy and interactables
- All purchases call `Economy.try_purchase(player_id, cost, reason) -> bool`. Interactables never subtract points themselves.
- `Interactable` base: `get_prompt(player_id) -> String`, `can_interact(player_id) -> bool`, `interact(player_id) -> void` (authority only).

### 5.6 Saving and player profile
- Settings in `user://settings.cfg` (`ConfigFile`).
- **Player profile** in `user://profile.json`: player level/XP, skill points, unlocked and equipped skill nodes, skill presets, weapon XP and unlocked parts, saved Gunsmith builds, owned cyberware and tiers, 3 cyberware loadout presets, camo challenge progress, unlocked cosmetics, discovered secrets, best results per mode/map, Cipher Chips.
- Profile has a `schema_version: int`; every change to its shape adds a migration function in `scripts/meta/profile_migrations.gd` and a test. Never break old saves.
- Write atomically (write to `profile.json.tmp`, then rename) and keep one rolling backup.
- Cosmetic ownership is a set of unlock ids in the profile (`unlocked_cosmetics`). Every cosmetic is **earned** (challenges, achievements, bosses, Easter eggs, map clears, leaderboard rank); there is no purchase path, no store and no real-money currency.
- No mid-match saves for v1. Static Run may later add "suspend run" (serialise run state + seed).

### 5.7 Game modes
Modes are plug-ins on top of shared systems. Nothing in `WaveDirector`, `Economy`, weapons or AI may check "which mode is this".

- `GameModeData` (Resource, `data/modes/mode_<name>.tres`): display name, map/arena list, rule flags (`economy_enabled`, `wall_buys_enabled`, `cache_enabled`, `regen_enabled`, `pure_ruleset_allowed`), round curve, starting loadout rule, win condition, XP multipliers, leaderboard key.
- `GameModeController` (abstract `Node`, child of `Simulation`): owns the flow of a match. Subclasses: `HubMode` (§5.17), `SurvivalMode`, `StaticRunMode`, `BossRushMode`. Lifecycle hooks:
  ```gdscript
  func setup_match(config: MatchConfig) -> void          # seed, players, mode data, difficulty
  func on_round_started(round: int) -> void
  func on_round_cleared(round: int) -> void              # Static Run: offer Salvage cards
  func on_player_died(player_id: int) -> void
  func check_end_condition() -> MatchResult             # null while running
  func build_run_summary() -> RunSummary                 # feeds meta-progression
  ```
- Mode-specific systems are separate nodes the controller adds: `SalvageSystem` + `LayoutShuffler` (Static Run), `BossSequencer` (Boss Rush). They talk to shared systems through public APIs and `Events`.
- `MatchConfig` is a plain data object (mode id, map id, seed, difficulty, heat, pure ruleset, player loadouts). In multiplayer the host builds it and sends it to clients; everything else follows from it.

### 5.8 Stats and modifiers (shared by cyberware, skill tree, Salvage, attachments, elements)
One system for every "this changes that number" effect, so stacking is predictable and testable.

- `StatBlock`: a dictionary-like typed container of named stats (`&"move.sprint_speed"`, `&"weapon.reload_time"`, `&"player.max_health"`...). Stat names are constants in `scripts/core/stat_ids.gd`, never typed as raw strings elsewhere.
- `StatModifier` (Resource): `stat_id`, `op` (ADD, MULTIPLY, OVERRIDE), `value`, `source_id`, optional condition tag (e.g. `while_sliding`).
- Order of evaluation: base → all ADD → all MULTIPLY (summed percent, then applied) → OVERRIDE. Documented once and unit-tested.
- Each player has a `ModifierStack` component. Sources add/remove modifiers by `source_id` (cyberware installed, skill node equipped at match start, Salvage card taken, attachment fitted).
- Systems read final values via `modifier_stack.get_stat(stat_id, base)`. Cache results and invalidate on change; never recompute every frame.
- **Pure ruleset:** the match ignores modifiers whose source is `SKILL_TREE` or `ATTACHMENT_STAT`.

### 5.9 Movement controller
- `PlayerMovement` (component on `PlayerSim`) is a state machine: `GROUND`, `SPRINT`, `CROUCH`, `SLIDE`, `AIR`, `MANTLE`, `VAULT`, `DODGE`, `GROUND_POUND`.
- Pure function of `(state, PlayerCommand, delta, MovementConfig, ModifierStack)` → new state. No reads of `Input`, cameras or wall-clock time. This is required for multiplayer prediction and replays.
- Runs in `_physics_process` at a fixed tick (60 Hz). Uses `CharacterBody3D.move_and_slide()`; ledge detection for mantle/vault via 2–3 shape casts in front of the player, only while jump/forward is held.
- Momentum: horizontal velocity above sprint speed decays with configurable ground friction; air acceleration is limited (Source-style air strafing is **not** the target, controlled curving is).
- Coyote time, jump buffer and slide buffer are counted in ticks, not seconds, for determinism.
- `MovementConfig` (Resource) holds every number; tests cover slide distance, mantle height limits and speed cap.
- Presentation listens to `movement_state_changed` for camera tilt, FOV kick, view bob, sounds and animation.

### 5.10 Weapons, attachments and the Gunsmith
Data model (all Resources under `data/weapons/`):

```
WeaponData              base weapon: archetype, base StatBlock, fire modes, slot list, part budget,
                        allowed calibers, model scene, socket names, camo mask
AttachmentData          id, slot, cost (budget points), StatModifier list, model scene, socket,
                        compatible weapon ids/archetypes, unlock rule (weapon level N)
CaliberData             id, damage profile, penetration, mag/reserve modifiers, sound set, tracer
AmmoModData             element id + subtype id (see §5.14), elemental share of damage, budget cost, unlock rule
SkinData / CamoData     cosmetic only: mesh overrides per part / shader params + unlock rule
WeaponBuild             the player's choice: weapon id, slot → attachment id, caliber id, ammo mod id,
                        skin id, camo id, reticle; serialisable to/from profile JSON
```

- `WeaponBuild.resolve()` → `ResolvedWeapon` (final `StatBlock` + list of visual parts). Validates slot compatibility, budget, unlocks. Pure and unit-tested.
- The runtime weapon uses only `ResolvedWeapon` stats; it never inspects individual attachments.
- Visuals: the weapon scene has `Marker3D` sockets (`socket_optic`, `socket_muzzle`, `socket_underbarrel`, `socket_mag`, `socket_stock`, `socket_barrel`). A `WeaponAssembler` (presentation) instantiates part meshes on sockets and applies the camo material. The same assembler builds viewmodel, world model and Gunsmith preview.
- Optics: each optic part provides ADS zoom, an `aim_point` marker for camera alignment, and a reticle texture. Magnified scopes use a cheap overlay or a low-res `SubViewport` (performance setting).
- Suppressor/caliber affect an `noise_radius` stat that the AI uses to decide which enemies hear a shot.
- Gunsmith UI scene (`scenes/ui/gunsmith/`) works in the main menu and through the Workbench interactable in a match (Workbench calls `Economy.try_purchase` then applies the new build through the authority).

### 5.11 Skill tree and meta-progression
- `SkillNodeData` (Resource, `data/skills/`): id, branch, position in tree, prerequisites, cost (skill points / Cipher Chips), equip cost, `StatModifier` list and/or `unlock_flags` (e.g. `&"move.dodge"`), choice group (for A/B nodes).
- `SkillTreeData`: the list of nodes + branch metadata. The tree UI is generated from data.
- `ProgressionService` (autoload, *profile* service, not match state): loads/saves the profile, grants XP from a `RunSummary`, validates unlocks and equips. Allowed as an autoload because it is per-machine user data, not per-player match state. In multiplayer each client owns its own profile; the server receives each player's **equipped loadout** (nodes + builds) at match start and validates it against the data (anti-cheat later).
- At match start, the mode applies each player's equipped skill nodes as `StatModifier`s and unlock flags. During a match, nothing reads the profile.
- XP formula, level curve and challenge definitions live in `data/progression/` and are unit-tested.
- Challenges (`ChallengeData`): condition expressed as an event filter (event name + predicates such as `weapon_id`, `hit_zone`, `movement_state`) and a target count. A `ChallengeTracker` subscribes to `Events` during a match and reports progress in the `RunSummary`. This drives camo challenges, daily challenges and some Easter egg steps.

### 5.12 Easter egg / quest system
- `QuestData` (Resource, `data/quests/<map>/`): ordered or parallel `QuestStepData`s. Each step: trigger (interactable used, enemy killed in area, item collected, event fired with predicates), condition (e.g. "power on", "round ≥ 10"), actions (spawn item, open door, start boss, play audio log, grant reward), hint text for the Secrets page.
- `QuestDirector` (simulation, authority-only) tracks step state per match and emits `Events.quest_step_completed`. State is part of match state, so it syncs to clients later.
- Map-specific triggers are generic `QuestTrigger` nodes placed in the map scene with a `trigger_id`; quests refer to IDs, not node paths.
- Rewards go into the `RunSummary` (cosmetics, secret discovered flags) and are granted by `ProgressionService` at match end, or immediately for in-match items like the Static Lance.
- Bosses for quests are the same boss scenes used by Boss Rush.

### 5.13 Bosses
- Boss scenes extend the enemy pattern: `BossSim` + `BossData` with **phases**, each phase a list of attack patterns (`BossAttackData`: telegraph time, hitbox shape/animation, damage, cooldown, weight).
- Telegraphs are simulation events (`boss_attack_telegraphed(boss_id, attack_id, time)`) so presentation and audio cues line up, and so multiplayer clients see them in sync.
- Weak points are extra hitbox zones with their own multipliers and optional "break" health.
- Bosses are pooled singly (one per type) and never exceed one or two alive at once.

### 5.14 Elements and status effects
Data (all Resources under `data/elements/`):

```
ElementData          id (FIRE/WATER/EARTH/ELECTRIC/AIR), colour, icon, VFX set, subtype ids
ElementSubtypeData   id, parent element, StatModifier list, status effect id, budget cost, unlock rule
StatusEffectData     id, duration, tick damage, movement/attack modifiers, buildup threshold, decay rate, VFX id
ElementChart         per-enemy-type affinity multipliers (weak ×1.5 / resist ×0.5, clamped) and the reaction table
```

- `StatusComponent` (on enemies, bosses and hazards) tracks buildup per element, active statuses and a reaction cooldown. It lives in the simulation (authority), is ticked on a **staggered** schedule (not every enemy every frame), and emits `status_applied`, `status_expired` and `reaction_triggered` events for presentation.
- Resolution order for an elemental hit: apply affinity multiplier → add buildup → trigger status at threshold → check reaction table against current statuses → apply reaction effects (area queries use `EnemyRegistry` spatial buckets).
- Reactions are rows in `ElementChart` (`status_a + element_b → reaction id`), implemented as small effect scripts that only use public APIs (damage, status, knockback, spawn area effect). Adding a reaction should not need engine changes.
- **Hazards** (puddles, fuse boxes, steam vents, gas lines, cooling fans) are `Interactable`/`Area3D` nodes that apply the same status and damage packets, so they obey the same rules.
- Status VFX are pooled, capped and level-of-detail aware (full effects on the nearest N enemies, cheap tint for the rest).
- Stats such as `element.fire.status_duration` or `element.electric.chain_radius` go through the `ModifierStack` (§5.8), so skill nodes, Salvage cards and attachments can change them.

### 5.15 Dismemberment
Goal: visible limb and chunk loss with **one draw call per enemy** and no physics bodies.

- **Simulation:** `DismemberComponent` holds per-part health and a `severed_mask: int` (one bit per part). `apply_hit(packet)` reduces part health; when it reaches zero **and** `packet.force` meets the part's `sever_threshold` (from `DismemberData`), the part is severed: the bit is set, the matching hitbox is disabled, gameplay effects are applied (arm lost → attack modifiers, leg lost → CRAWL state, plate lost → armour removed), and `part_severed(enemy_id, part, impulse, hit_position)` is emitted. Plates and head sub-parts follow the same path.
- **Presentation:** each enemy is **one skinned mesh** with rigid weights (each part fully weighted to its own bone). To sever a part the presentation sets that bone's scale to zero, which collapses the part to a point, and shows a **stump cap** (a small pooled mesh attached via `BoneAttachment3D` at the parent joint). A `ChunkSpawner` takes a pooled chunk (a separate tiny mesh: arm, leg, head fragments, shards) from `PoolManager`, launches it along a ballistic arc with one bounce, and dissolves it after ~6 s. Sparks and fluid VFX come from `VFXDirector`.
- LOD0, LOD1 and LOD2 meshes must share the same skeleton and bone names so severing works at every LOD.
- **Head damage stages:** `jaw` and `crown` sub-bones collapse independently to show chunked heads; full head destruction is a kill and plays a fuller burst.
- **Settings:** the Gore setting (Full / Reduced / Off) is read only by the presentation layer. Gameplay effects of lost parts apply in every setting.
- **Budgets:** 64 chunks and 48 stump caps pooled; max 8 severs per frame; chunk spawning skipped for enemies off-screen or beyond LOD2 distance (the severed mask is still applied so they look right when they come into view).
- **Replication (later):** the `severed_mask` is a single integer in enemy state snapshots; clients run the same presentation.


### 5.16 Cyberware
Data (Resources under `data/cyberware/`):

```
CyberwareData     id, slot, tiers[3] each with: load_cost, static_load, StatModifier list, optional
                  AbilityData id, clinic_price; conflicts; unlock rule; FP/TP model parts; icon
AbilityData       id, charge_cost, cooldown, duration, effect script id, targeting, VFX/SFX ids
CyberwareLoadout  slot → (cyberware id, tier); validated against load capacity; serialisable (3 presets in the profile)
```

- `CyberwareComponent` on the player (`PlayerSim` child): holds the equipped loadout, applies passive `StatModifier`s to the `ModifierStack` (source type `CYBERWARE`), tracks the **Charge** and **Static** meters, and handles ability activation. All authoritative (simulation), tick-based.
- **Activation via commands:** `PlayerCommand.buttons` gains `ABILITY_1..3`. The component maps ability slots to equipped actives. Same path for local input, replay, and (later) network.
- **Ability effects** are small scripts (`scripts/systems/abilities/`) that use only public APIs (damage packets, status, knockback, time scale for the player's local simulation, area queries through `EnemyRegistry`). No ability reaches into presentation.
- **Tempo Governor / time dilation:** implemented as a *player-local* time scale applied to enemy and projectile simulation steps via a `SimClock` multiplier owned by `GameState`, not by changing `Engine.time_scale` (so audio, UI and later multiplayer stay sane). In co-op later it affects only enemies in range of the user.
- **Static and Charge** formulas live in `data/config/cyberware_config.tres` and are unit-tested (thresholds, decay, brownout selection with seeded RNG, Redline).
- **Clinic (in-match):** `Clinic` is an `Interactable`; installs and tier-ups go through `Economy.try_purchase` and then `CyberwareComponent.install(id, tier, source=CLINIC)`; match-only installs are not written to the profile. Max installs per match is a config value.
- **Loadout flow:** the main-menu Ripperdoc screen edits the profile loadout (`ProgressionService`). At match start the loadout is copied into `MatchConfig` (and in multiplayer sent to the server, which validates slots, tiers, unlocks and Load against the data). During a match nothing reads the profile.
- **Pure ruleset:** ignores `CYBERWARE` modifiers from the *profile loadout*; Clinic installs remain available.
- **Quickhacks** (design doc §9.9) are Cortex-slot items whose `AbilityData` uses a `quick_scan` targeting mode: a small-cone query through `EnemyRegistry` buckets and the hitbox layer picks the nearest valid target; no target means the ability fizzles without spending Charge. Their effects only apply damage packets, statuses and area effects through public APIs.
- **Presentation:** the FP arms, hands and body use modular parts selected from `CyberwareLoadout` (see art doc §8.8). HUD shows Charge, Static and ability icons from component signals (`charge_changed`, `static_changed`, `ability_used`, `brownout_started`).
- **Tests:** loadout validation (slots, Load, unlocks, tiers), modifier application and removal, Charge spend/regen/refill-on-kill, Static state transitions and Redline, brownout, Clinic purchase authority, Pure ruleset behaviour, profile round-trip and migration.


### 5.18 Setting names (one-file rename)
- `data/localization/setting_names.json` holds every borrowed setting term, in two sets (`borrowed`, `original`) with one `active` switch (`CLAUDE.md` §10).
- `Names` (a small static class, not an autoload with state) loads the file once and exposes `Names.lookup(key: StringName) -> String` (not `get`: that name is taken by `Object.get` and does not compile in 4.7.2). UI scenes, dialogue, quest text, tooltips, loading screens and the title screen request names by key. Strings in `.tres`/`.tscn` use placeholders such as `{city}` and `{clinic}` that `Names.format()` fills in at runtime.
- Class names, file names, node names, signal names and data ids never contain the borrowed words (`ClinicUI`, `HackBrokerUI`, `hub_av.tscn`).
- **Lint test (GUT):** scans `scripts/`, `scenes/`, `data/` (except `data/localization/`) and `tools/` for the borrowed terms and fails the build on any hit. A second test loads both name sets and checks they have identical keys.
- Blender signage: scripts import the JSON with Python's `json` module so signs are regenerated from the same names.

### 5.17 Hub (the Aerie)
The hub is a normal map run by a normal mode, so it uses the same player, input, movement and camera code as a match.

- **`HubMode`** (a `GameModeController` subclass): `combat_enabled = false`, no `WaveDirector`, no enemies, damage and Static disabled, weapons holstered (firing is rejected in the simulation, not just hidden), movement fully enabled. Selected by `MatchConfig` with `mode = hub`.
- **Map scene:** `scenes/maps/aerie/aerie.tscn`, built from the same modular kit as other maps. Zones: Landing Pad, Concourse, Hardline Arms (with firing range), Ripperdoc, Quickhack Vendor, Food court, Skill terminal, Contracts board, Stash. Occlusion baked; target 60 FPS with the full ambient crowd.
- **Services are shared UI scenes**, not hub-only code: `GunsmithUI`, `ClinicUI`, `HackBrokerUI`, `SkillTreeUI`, `ChallengesUI`, `StashUI`, `MissionSelectUI`. A `ServicePortal` interactable in the hub opens the matching scene in a `CanvasLayer`. The pause menu can open the same screens, so there is one implementation of each screen.
- **`MapData`** (Resource under `data/maps/`): id, display name key, scene path, supported mode ids, unlock rule, preview texture, per-map record keys, quest id. `MissionSelectUI`, the profile records and the modes read maps only through `MapData`, so adding a map is a data-and-scene change.
- **`MissionSelectUI`** builds a `MatchConfig` (map, mode, difficulty, Heat, Pure, seed, loadout snapshot) and calls `SceneLoader.launch_match(config)`. A loadout validator runs first (slots, Load, unlocks, empty slots warning).
- **Transition:** the AV takeoff is a short scene that plays while `SceneLoader` loads the match scene on a thread. When the match ends, `SceneLoader.return_to_hub(run_summary)` plays the landing, then shows the run summary on the pad.
- **Ambient NPCs:** `AmbientNPC` actors on authored path loops (no navmesh queries), pooled (max 16 visible), simple animation set, same LOD rules as enemies. Named NPCs use a tiny `DialogueData` resource (lines, conditions, hints) and the same `QuestTrigger` system for Easter egg reactions.
- **Meal buffs:** a `MealData` resource of `StatModifier`s with source type `MEAL`; applied for one match only; ignored in Pure.
- **Boot flow:** title screen → Play → `SceneLoader` loads the hub. Settings and Quit stay on the title screen and in the pause menu. A command-line flag (`--mode=survival --map=lantern_row`) skips the hub for testing, and the smoke test uses it.
- **Multiplayer later:** the hub is an ordinary server-hosted lobby; each client opens its own service UIs (they read and write that client's profile); only mission select is party-leader-owned.
- **Tests:** `MatchConfig` built by `MissionSelectUI` is valid and deterministic; firing is rejected in `HubMode`; meal buffs expire and are ignored in Pure; loadout validator catches over-Load and empty required slots.

### 5.19 Leaderboards and score cards
- `RunRecord` (built from the `RunSummary`): mode id, map id, difficulty, Heat, ruleset (Pure/Modded), seed, result metrics (rounds, time, hits taken, kills), game version, build id, timestamp, player name.
- `LeaderboardStore` (meta layer, not match state): local boards per `(mode, map, ruleset, difficulty)` in `user://leaderboards/*.json`, with rank queries and the per-mode ordering rules from the design doc §26.1. Friends boards are separate files fed by imported cards.
- `ScoreCard`: `RunRecord` + `replay` (command stream, delta-encoded and compressed) + `checksum`. Export as a file (`.dwcard`) and as a short text code (base64 of the compressed bytes). Import validates the schema version, checksum and game version.
- **Verification:** `tools/verify_card.gd` (headless) loads the card, boots a `MatchConfig` from the seed, feeds the recorded commands through the normal simulation, and compares the result. This depends on the deterministic-simulation rules (CLAUDE.md §1.11): fixed ticks, seeded RNG, no wall-clock reads, no presentation influence. A determinism test exists from M1 and is run for every mode before leaderboards ship.
- **Replay recording:** `ReplayRecorder` (simulation-side, optional) stores each tick's `PlayerCommand` only when it differs from the last one. Size limits (for example 30 minutes) and compression keep cards small.
- **Optional server (M13, only if Isaac wants it):** `tools/leaderboard_server/` is one small script with SQLite. The client talks to it through `LeaderboardClient` only when a URL is set in `Settings`, over HTTPS, with no accounts. The server re-verifies replays with the same headless tool.
- **Tests:** ordering per mode, Pure/Modded separation, card round-trip and tamper detection, replay verification of a recorded run, version mismatch handling.

### 5.20 Achievements
- `AchievementData` Resource (`data/achievements/`): id, name/description keys, icon, tier, hidden flag, condition (the same event-filter format as `ChallengeData`), target count, reward (cosmetic id).
- `AchievementTracker` (meta layer) subscribes to the same `Events` stream as `ChallengeTracker` during a match and also evaluates the `RunSummary` at the end. State is stored in the profile (`achievements: {id: {progress, unlocked_at}}`), versioned with migrations.
- UI: toast during play (presentation only), trophy wall and Achievements page in the hub. Rewards are granted by `ProgressionService`.
- No external platform sync. If the game is ever released commercially, platform achievements are a separate project.
- **Tests:** condition matching, hidden achievements, progress persistence, reward granting once, profile migration.

### 5.21 Map content contract and enemy behaviour modules
- A map is complete when its `MapData`, scene, kit, zones, spawn points, hazards, quest, boss, enemy pool, Static Run layout options, challenges, achievements and leaderboard keys all exist (design doc §25.1). A validation script (`tools/validate_map.gd`) checks this list for every `MapData` and fails CI if something is missing.
- Enemy types are data (`EnemyData`) plus a **behaviour module** chosen by id: `melee_chaser` (default), `ranged_lobber` (Spitter; uses the projectile pool), `leaper` (uses nav links and a ballistic jump), `support_buffer` (Screamer; area buff and stagger), `shield_front` (Shieldbearer; directional hit filter on the shield part), `swarm_flyer` (Gnat Swarm; one entity steering N boids, capped, no navmesh), `heavy_slammer` (Hauler), `healer` (Mender; picks wounded allies), `jam_field` (Jammer; area effect on player Charge regeneration and quickhack use). Modules only use public simulation APIs.
- Flying and swarm entities are capped by the same `MAX_ALIVE` budget (a swarm counts as several slots) and use staggered ticks like other enemies.
- **Tests:** each module's core behaviour, wave composition per map and round, jam field effect on Charge, shield filter angles, healer targeting.

### 5.22 UI theme and menu screens
- **One Theme, built in code.** `scripts/presentation/ui/neon_theme.gd` (`NeonTheme`) holds the palette, fonts and every StyleBox (cut corners come from `StyleBoxFlat.corner_detail = 1`). Screens choose looks by `theme_type_variation` (`NeonPanel`, `StripPanel`, `RowButton`, `TileButton`, `ChosenTile`, `TabButton`, `AccentButton`, `TitleMenuButton`, `ScreenTitle`, `SectionLabel`, `ValueLabel` and so on), never by overriding colours one by one.
- **Installed into the default theme.** `main.gd` calls `NeonTheme.install()`, which merges it into `ThemeDB.get_default_theme()`. *Godot 4.7.2 difference:* a Theme set on the root `Window` does not reach Controls under a plain `Node` or `CanvasLayer` (theme propagation stops there), so the root-window approach left most screens unthemed. Tests that build panels without `main` see the stock theme, which is fine.
- **Fonts.** Chakra Petch (SIL OFL 1.1, approved by Isaac 2026-12-11), vendored in `assets/fonts/chakra_petch/` with its licence; credits in `assets/fonts/CREDITS.md`. Regular for body text, SemiBold for buttons and labels, Bold Italic for the wordmark, screen titles and big numbers. Swapping fonts is a change to the three constants at the top of `NeonTheme` only.
- **Shared frame.** `ProgressPanel` draws the top bar (wordmark, screen title, tabs, counters via `set_stats()`), two titled panels and a footer with key hints and Back. Screens with their own layout (Gunsmith, Skills, Cyberware) call `custom_body()` and fill it. Esc or the gamepad cancel button closes any of them.
- **Widgets** in `scripts/presentation/ui/`: `NeonBackdrop`, `SegmentBar` (Load, Static, XP, budget), `StatBar` (Gunsmith stat with the build's change in green or red), `NeonIcon` (lock, plus, tick, chevrons, a glyph per skill branch), `BodyFigure` (cyberware slots on a wireframe body), `SkillTreeView` (nodes laid out from `requires`, so new skill data needs no code), `MapHologramView` (draws `MapData.footprint`).
- **Depth and motion** (added after Isaac's "too basic" note): `NeonBackdrop` lays the city backdrop art under a deep navy wash and drifts faint data motes; `NeonOverlay` (`assets/shaders/ui_crt.gdshader`) adds scanlines, a slow sweep and a vignette on top of each screen; `PanelDecor` draws slashes, a system code, edge ticks and an inner haze on every titled panel through the panel's `draw` signal; `NeonFocus` is a lock-on bracket frame that glides to the focused control; `ProgressPanel.play_intro()` fades and lifts a screen in when it opens. `BodyFigure` and `MapHologramView` animate (scan line, ping, radar sweep) and redraw only while visible. Gunsmith list entries show a side-on thumbnail of each weapon rendered once into a small `SubViewport` (orthographic camera fitted to the mesh bounds) each time the screen opens.
- **Item icons.** `GameIcons.implant(id)` and `GameIcons.skill(id)` load the rendered icons (art pipeline §9) by id and return null when there is none, so screens fall back to text and new data never breaks a menu. Cyberware shows them in filled sockets, on shelf tiles and large on the detail card; Skills shows them as the tree nodes (name under each, brightness by state, the node ring only when unlocked or equipped) and on the node card. Icon textures are mipmapped and drawn with `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`.
- **Brand art** (`assets/ui/brand/`): the logo and backdrop are painted on black; `assets/shaders/ui_key_black.gdshader` turns black into transparency at draw time, so the source images stay untouched.
- **Reviewing UI without playing:** `godot --path . res://tools/ui_screens.tscn --resolution 1920x1080 -- <folder> [--demo]` saves a PNG of every menu (needs a renderer, not `--headless`). `--demo` fills an in-memory profile, never saved, so locked, unlocked and equipped states all show.

## 6. Performance practices for hordes

**Budget:** 24 alive enemies (raise to 32–40 later if profiling allows), 60 FPS, < 4 ms sim/frame, < 150 draw calls in the worst room.

### 6.1 Object pooling (mandatory)
- `PoolManager` pre-instantiates pools at match start: enemies (per type, 32 each), bullet tracers, impact decals (64, ring buffer), fluid/impact VFX (32), gore chunks (64), stump caps (48), status VFX (32), pickups, grenades, audio players (32).
- Pooled nodes implement `reset_for_spawn(data)` and `release()`. Never `queue_free()` a pooled node during a match. Never `instantiate()` in combat code.

### 6.2 LOD
- Use Godot's automatic mesh LOD (generated on import) **and** hand-authored LODs from Blender for enemies: `LOD0` (~1.5k tris), `LOD1` (~600), `LOD2` (~200). Use `GeometryInstance3D.visibility_range_begin/end` with fade for manual LOD switching.
- Animation LOD: far enemies update `AnimationTree` at reduced rate (`advance()` manually every N frames) or switch to a simpler `AnimationPlayer` loop.
- Skeleton: limit bones to ~28 per enemy (includes jaw, crown and armour-plate bones for dismemberment).

### 6.3 Culling
- Occlusion culling: bake `OccluderInstance3D` per map (interior rooms benefit most).
- `VisibleOnScreenNotifier3D` on enemies: when off-screen, disable presentation work (animation, VFX), keep simulation.
- Visibility ranges on props and small details.
- Keep lights few: one directional (with shadows), interior `OmniLight3D`/`SpotLight3D` mostly **without** shadows; bake lighting with `LightmapGI` for static geometry, use `ReflectionProbe`s sparingly.

### 6.4 Rendering
- Shared materials: one palette-texture material for most assets (see art pipeline) → enables batching and fewer state changes.
- Static props: merge in Blender per room where sensible, or use `MultiMeshInstance3D` for repeated props (fence posts, hanging cables, crates).
- No real-time GI for v1 (SDFGI/VoxelGI off by default; offer as an "Ultra" option only if cheap).
- Decals: capped ring buffer.

### 6.5 Physics
- Collision layers (fixed, documented in `project.godot`):
  1 world, 2 player, 3 enemy_body, 4 hitbox, 5 interactable, 6 pickup, 7 projectile, 8 barricade.
- Enemies don't collide with each other's bodies via physics; rely on avoidance.
- Ragdolls: none for v1. Death = animation + dissolve shader, then return to pool. Optional pooled "corpse" limit of 8. Severed chunks are ballistic arcs, not physics bodies (§5.15).

### 6.6 Scripting
- Avoid per-frame `get_node`, string-based `call`, `get_nodes_in_group` and allocating Arrays in hot loops.
- Use `EnemyRegistry` spatial buckets (grid of 8 m cells) for "enemies near point" queries (explosions, Purge, AI separation).
- Profile with Godot's profiler and the **stress map** before closing any milestone.

## 7. Stress test map

`scenes/maps/stress/stress.tscn`: a flat arena with 8 spawn points, forced round 40 values, max alive enemies, continuous fire. Every milestone must hold 60 FPS here on the target spec. Record results in `docs/PERF_LOG.md`.

## 8. Path to multiplayer (later, not now)

Prepared by the rules above. When it is time:
1. Godot high-level multiplayer (`ENetMultiplayerPeer`, direct connect by IP; no Steam integration). Server-authoritative; host can be a listen server.
2. Players send `PlayerCommand`s; server simulates; `MultiplayerSynchronizer` replicates player transforms/state; enemies replicated with low-rate snapshots + client interpolation.
3. Events (`enemy_killed`, `round_started`, `purchase_made`) sent as reliable RPCs to clients, which drive presentation.
4. Client-side prediction for local player movement and weapon fire; server reconciliation.
5. Downs/revives replace single-player death; `Second Wind` changes behaviour by mode.

Things to **avoid now** that would break this: reading `Input` outside `scripts/input/`, movement that depends on frame time instead of ticks, reading the profile during a match, a global `Player` autoload, the HUD querying "the player" via `get_tree()`, randomness without a seeded RNG in sim code, presentation code mutating game state.

## 9. Path to third-person (later)

`CameraRig` gets a `ThirdPersonMode` (spring arm, shoulder offset, collision). Aim ray still originates from `ViewPivot` but is corrected toward the camera's crosshair hit point. The full-body `Body` rig, which exists from milestone 1 for shadows, becomes visible. No changes to `PlayerSim`.

## 10. Testing

- Unit tests: `RoundCurve` values, `Economy` purchases and edge cases, damage calculation, wave composition by round, pool acquire/release, purchase authority checks, modifier stacking order, `WeaponBuild.resolve()` (budget, compatibility, unlocks), movement (slide distance, mantle limits, speed cap), XP/level curve, skill equip validation, profile save/load and migrations, quest step transitions, Salvage card rolls per seed.
- Integration smoke test: headless boot → load test map → simulate N seconds with a scripted bot command stream → assert no errors.
- Determinism test: same seed + same command stream → same round 5 state.
- Element tests: affinity multipliers and caps, status buildup and decay, every reaction and its cooldown, subtype modifiers, Pure ruleset disables Gunsmith elements.
- Dismemberment tests: part health and sever thresholds per weapon class, gameplay effects of each lost part, severed bitmask round-trip, Gore setting Off keeps gameplay effects.
