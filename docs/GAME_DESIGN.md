# Game Design Document — DEADWIRE

> Items marked **(editable assumption)** are drafts Isaac has not locked yet (mostly names). Confirmed decisions are listed in §23 and in `CLAUDE.md`. Update this doc whenever something changes.

## 1. Pitch

Hold out against endless, escalating rounds of the Wired, people turned by a rogue neural signal, inside a sealed-off corporate arcology. Earn points by fighting, spend them to open the map, buy weapons, unlock power and upgrades, and see how far you can push before you fall. Shoot an arm off, burn them, shock them, freeze them: every hit changes the fight. Short to learn, endless to master.

**Pillars**
1. **Escalation you can feel.** Every round is a little faster, denser and meaner. The tension curve is the game.
2. **Spend or survive.** Points are the single currency; every purchase is a trade-off between power now and map access later.
3. **Readable chaos.** Low-poly, high-contrast neon visuals keep hordes legible: silhouettes, colour-coded threats, clear audio tells.
4. **Hits have consequences.** Enemies visibly lose limbs and chunks, and the five elements (fire, water, earth, electric, air) change how a fight plays out, including bonus damage against enemies that are weak to them.
5. **A map with secrets.** Each map hides Easter eggs, from small jokes to a full quest chain that rewards exploration.
6. **Mastery pays.** Advanced movement and gun-building give skilled players a high ceiling without punishing newcomers.
7. **One more run.** Several game modes, a gunsmith and a persistent skill tree give every session a reason to start the next one.

**Genre references (mechanics only):** round-based wave survival, horde shooters. Everything named below is original.

## 2. Setting and art direction

**Look:** cyberpunk with a retro-futuristic twist, kept minimalist and low-poly. Think neon-noir rain, chunky 1980s "cassette-futurism" hardware (CRT screens, segmented LED displays, analog dials, thick cables, angular chrome) mixed with implants and megacorp grime. Flat-shaded shapes, deep dark backgrounds and glowing emissive neon do the work that textures normally would.

**World (editable assumption):** It is **2088**. **Night City**, a mile-high corporate tower-city, is the last bright place on a flooded coast. **Biotechnica**, a megacorp that sells neural-tissue treatments to implant owners, leaked **Strain G**, a neural virus that spreads through networked implants and public screens and turns people into **the Wired**. Its transmission is the **Ghost Signal**, the whispering static the Wired hear and broadcast. Districts were sealed behind shutters. The player is a **Courier**, a freelance runner who takes contracts into sealed districts from a safe hub at the top of the city (§24).

- Tone: neon-noir, rainy, lonely, dark humour. Pulpy rather than realistic; low-poly abstraction and stylised glowing fluid keep the gore comic-book.
- Palette: near-black blues, wet asphalt, steel; neon **magenta** and **cyan** as the key accents, **amber** for warm interiors and signage; the Wired glow with cold cyan circuit veins. Element colours are in §20.6 and the art doc.
- Weather and light: rain, bloom on neon, wet-floor reflections (cheap fake by default, screen-space reflections as a High option). No volumetric fog by default.
- Map 1 is **Lantern Row**, a multi-level night market. Later maps (ideas only): **Cold Aisle** (a server farm), **Helipad 9** (rooftop), **Drainworks** (undercity), **Corporate Core** (the executive floors).

**Borrowed names:** five setting terms (Night City, Biotechnica, Ripperdoc, Quickhacks, Zetatech AV) are borrowed from Cyberpunk 2077 for Isaac's private build, with original replacements ready (`CLAUDE.md` §10). Everything else in this doc is original.

**Title: DEADWIRE** (confirmed by Isaac); the in-world year is **2088** and the title screen can read "DEADWIRE 2088". Before any public release, check the name for trademark clashes. Renaming remains a find-and-replace in the docs and the project name.

## 3. Core loop

```
Round starts → enemies spawn at entry points → player fights & repairs barricades (earns points)
   → round clears → short breather (spend points: doors, weapons, upgrades) → next round, harder
```

Between matches the player is in the safe **Aerie hub** (§24), where they shop, build and pick the next mission. This is the loop for **Survival**, the base mode. Roguelike and Boss Rush reuse the same building blocks with different rules (§15). In every mode, the run ends on player death (single-player) and awards meta-progression XP for the skill tree (§19).

## 4. Player

| Stat | Default |
|---|---|
| Health | 100, regenerates to full after 4 s without damage |
| Downs | Single-player: death on 0 HP unless carrying the **Backup Heart** cyberware (self-revive once) |
| Move | Walk 5 m/s, sprint 7.5 m/s (stamina 4 s), crouch 2.5 m/s. Slide, mantle, air control and momentum: see §16 |
| Jump | ~1.0 m, with coyote time and jump buffering |
| Melee | Quick knife, 1-hit kill through round 3 |
| Starting loadout | Sidearm with 2 spare mags, 2 frag grenades |
| Weapon slots | 2 (3 with the **Holster Frame** cyberware) |

**Controls (default, rebindable):** WASD move, mouse look, LMB fire, RMB aim, R reload, E interact (hold to repair/buy), Q/scroll swap, G grenade, V melee, Shift sprint, Ctrl crouch (slide when sprinting), Space jump (mantle when facing a ledge), Tab run info, Z / X / C cyberware abilities 1–3.

**View:** first-person now. Third-person planned: all animation sets (player body, weapon in hand) must exist as full-body rigs so a third-person camera can be added without new gameplay code.

## 5. Economy

All values are tunables in `data/economy.tres`.

| Action | Points |
|---|---|
| Hit an enemy (non-lethal) | +10 |
| Kill (body) | +60 |
| Kill (head) | +100 |
| Kill (melee) | +130 |
| Repair one barricade plank | +10 (cap 50/round) |
| Start | 500 |

**Spending**
- Doors/debris: 750–1500
- Wall weapons: 500–1500 (ammo refill: half price)
- **Supply Cache** (random weapon box): 950, moves to a new location after a random number of uses
- **Ripperdoc installs** (cyberware, §9): 1500–4000, ×1.5 for Mk II, ×2 for Mk III
- **Overclock Bench** (weapon upgrade): 5000, requires power

## 6. Rounds and enemy scaling

Initial curve; tune in playtesting. All formulas live in `data/round_curve.tres` and are unit-tested.

- **Enemies per round:** `count = floor(6 + round * 2.2 + 0.09 * round²)` (single-player). Multiplayer later: multiply by `1 + 0.5 * (players - 1)`.
- **Max alive at once:** 24 (hard cap for performance; extra spawns queue).
- **Enemy health:** `150` for rounds 1–9; from round 10, `+10%` per round compounding.
- **Move speed:** rounds 1–3 mostly shuffle, 4–7 mix in joggers, 8+ mostly runners, 15+ some sprinters.
- **Spawn interval:** starts 2.0 s, down to a floor of 0.35 s.
- **Breather between rounds:** 10 s.
- **Special rounds:** every 5–7 rounds, a **Swarm round** of fast, weak "Scuttlers" (see below) that drops a guaranteed ammo refill on its last kill.

## 7. Enemies (editable assumption)

All enemies are built from separable body parts so they can lose limbs and chunks (§21). Each has an elemental affinity (§20.3).

| Enemy | Role | Notes |
|---|---|---|
| **Husk** | Basic horde body | Walk → jog → run tiers by round; tears planks off barricades. Neutral to all elements |
| **Scuttler** | Special-round swarm | Low, fast, cyber-limbed quadruped; low HP; comes in packs |
| **Plated Husk** | Armoured threat (round 8+) | Wears armour plates (arms, chest, helmet) that must be shot off before flesh takes full damage |
| **Capacitor** | Mid-game threat (round 12+) | Slow, tanky, swollen with stored charge; bursts into an arc cloud on death (area denial) |
| **Glitcher** | Rare elite (round 20+) | Flickers in neon static, blinks short distances, drops extra points |

Readability rules: each type has a unique silhouette, a unique idle sound, and a colour accent. Weaknesses show through a subtle coloured glow on the affected body part once the player has hit that enemy type with the matching element.

## 8. Weapons (editable assumption)

Grounded firearm archetypes in a retro-futuristic cyberpunk skin (chunky 1980s sci-fi silhouettes, CRT ammo counters, exposed cabling). All names are original; no licensed or real-brand designs. Weapons fire kinetic rounds by default; elements come from Gunsmith ammo (§17, §20).

| Weapon | Archetype | Where | Notes |
|---|---|---|---|
| **Tally 9** | Semi-auto pistol | Start | Reliable, weak late game |
| **Breaker** | Pump shotgun | Wall, 750 | Spread, devastating close |
| **Hornet** | SMG | Wall, 1000 | High ROF, high ammo |
| **Longhaul** | Bolt-action rifle | Wall, 1250 | High headshot multiplier |
| **Meridian Carbine** | Burst rifle | Wall, 1200 | All-rounder |
| **Grinder** | LMG | Cache only | Big mag, slow reload |
| **Hammerfall** | Revolver | Cache only | Big damage, slow |
| **Flux Launcher** | Explosive | Cache only | Splash; self-damage |
| **Static Lance** | Wonder weapon | **Side quest** (build it from salvaged substation parts, §18); not in the Supply Cache | Chain-lightning arc; signature map weapon |

Weapon stats are `WeaponData` resources: damage, head/limb multipliers, fire mode, ROF, mag size, reserve, reload time, spread, range falloff, penetration, upgrade variant.

**Overclock Bench upgrade:** doubles damage, adds +50% mag & reserve, changes the weapon name (e.g. "Hornet" → "Hornet Mk II: Swarmcaller") and applies a neon emissive material.

Every weapon can be customised in the **Gunsmith** (§17): attachments, caliber, optics, magazines, skins and camos. The stats above are each weapon's *base* build.

## 9. Cyberware (editable assumption)

The player is a Courier with a body full of chrome. Cyberware is implants installed into **body slots**, each giving passive bonuses, an active ability, or both. It is inspired in spirit by body-slot implant systems in the genre, but every name, item and number here is original (Claude Code must not reuse item names from any existing game).

There are two layers:

1. **Loadout cyberware (persistent).** Before a match, equip implants you have unlocked into your body slots, within your **Load** capacity. Unlocked and upgraded through play and Cipher Chips (§19). Off in the **Pure** ruleset.
2. **Ripperdoc installs (in-match).** Ripperdoc clinics on the map (neon back-alley booths, powered by the substation) sell installs for **points**: fill an empty slot, or raise an installed item by one tier, for the rest of the match. Max 4 installs bought per match. Available in every ruleset.

### 9.1 Body slots

| Slot | Count | What goes here |
|---|---|---|
| **Optics** (eyes) | 1 | Vision and targeting |
| **Neural** (nervous system) | 1 | Reflexes, fire rate, time control |
| **Hands** | 1 | Reload, handling, palm tech |
| **Arms** | 1 | Melee and heavy-impact tools |
| **Legs** | 1 | Movement boosts |
| **Frame** (skeleton) | 1 | Carry capacity, stability |
| **Skin** (integumentary) | 1 | Armour and elemental protection |
| **Core** (circulatory) | 1 | Healing, revives, power systems |
| **Cortex** (operating system) | 3 | Passive "daemons" (small utility and economy perks) and active **quickhacks** (hack programs, §9.9) |

### 9.2 Load, tiers and installs
- **Load:** each implant costs Load (2–6 depending on tier). You can only equip implants whose total Load fits your capacity. Starting capacity 10; grows with player level and Tinkerer skill nodes, soft-capped at ~24.
- **Tiers:** **Mk I, Mk II, Mk III**. Higher tiers raise effects and Load cost. Upgrade permanently with **Cipher Chips** (at the Ripperdoc in the Aerie hub, §24), or temporarily at a Ripperdoc with points.
- **Clinic prices:** Mk I installs cost 1500–4000 points (see the table). Mk II is ×1.5 and Mk III ×2 of the Mk I price.
- **Presets:** 3 saved loadouts.

### 9.3 Active abilities and Charge
- Active implants use a shared **Charge** meter (0–100). Charge regenerates slowly out of combat and refills a little on kills (more on headshots, slide kills and mantle kills, so skilled play recharges faster).
- Up to three active implants are bound to **Ability 1, 2 and 3** (default Z, X, C; gamepad shoulder buttons and face buttons).
- Each active has a Charge cost, a duration or effect, and a cooldown. Using one with too little Charge fizzles with a clear cue.

### 9.4 Static (risk and reward)
Heavy chrome makes the Ghost Signal louder in your head. **Static** is a meter that rises with total installed **Static load** and with ability use, and decays slowly out of combat.

| Static | State | Effect |
|---|---|---|
| 0–39% | Clean | No effect |
| 40–69% | **Hum** | Mild HUD glitch, +5% damage |
| 70–99% | **Overdrive** | +15% damage and faster Charge regen, but random **brownouts** (one random active implant disables for 3 s) and whispers/visual glitches |
| 100% | **Redline** | Stagger, lose all Charge, Static resets to 40% |

Cooling cyberware, the Ripperdoc **Tune-up** (costs points, resets Static), and certain skill nodes reduce Static. The goal is a choice between safe builds and spicy high-output builds, not a punishment.

### 9.5 Launch implants (editable assumption)

All Mk I values; Load / Static in brackets. "Active" costs Charge.

| Slot | Implant | Effect | Install |
|---|---|---|---|
| Optics | **Threat Overlay** | Active: for 6 s, outline enemies through walls and show which are weak or resistant to your element (Charge 20) | [3 / 2] 2000 |
| Optics | **Scope Lens** | Passive: built-in 2× zoom on aim toggle, hip-fire unaffected | [2 / 1] 1500 |
| Neural | **Rapid Pulse** | Passive: +33% fire rate | [4 / 3] 2000 |
| Neural | **Tempo Governor** | Active: time slows to 40% for 4 s, you move at 80% speed (Charge 50) | [5 / 4] 3500 |
| Hands | **Servo Hands** | Passive: reload 50% faster | [3 / 2] 3000 |
| Hands | **Arc Knuckles** | Passive: melee deals Electric damage. Active: shock-palm blast that chains (Charge 25) | [4 / 3] 3000 |
| Hands | **Palm Launcher** | Active: fires a small impact grenade (Charge 20) | [4 / 2] 2500 |
| Arms | **Razor Rails** | Active: extend forearm blades for 8 s; melee kills are instant, sliding through enemies cuts them (Charge 35) | [5 / 3] 3500 |
| Arms | **Piston Arms** | Passive: melee is a heavy knockback hit that breaks armour plates | [5 / 3] 3000 |
| Legs | **Spring Legs** | Passive: sprint lasts longer, jump higher, faster ADS | [3 / 1] 2000 |
| Legs | **Gyro Stabilisers** | Passive: more control while sliding and in the air, less spread while sliding | [3 / 2] 2500 |
| Legs | **Shock Boots** | Active: ground-pound shockwave in a radius (Charge 30). Also unlocks ground-pound for players who haven't taken the skill node | [4 / 3] 3000 |
| Frame | **Holster Frame** | Passive: third weapon slot | [4 / 1] 4000 |
| Frame | **Ballast Frame** | Passive: ignore small-hit stagger, +knockback resistance | [4 / 2] 2500 |
| Skin | **Subdermal Plating** | Passive: max HP 100 → 150 (Mk II 200, Mk III 250) | [5 / 1] 2500 |
| Skin | **Heat Sink Weave** | Passive: fire resistance, shorter burning | [3 / 1] 2000 |
| Skin | **Insulated Skin** | Passive: immune to Conduct and Shock stun | [3 / 1] 2000 |
| Core | **Backup Heart** | Passive: self-revive once per match (single-player) | [5 / 2] 1500 |
| Core | **Adrenal Pump** | Active: instant heal-over-time burst (Charge 40) | [4 / 3] 3000 |
| Core | **Coolant Loop** | Passive: Static decays faster, Charge regenerates faster | [3 / −2] 3000 |
| Cortex | **Ballistics Daemon** | Passive: +15% headshot damage | [2 / 1] 2000 |
| Cortex | **Barter Daemon** | Passive: Clinic prices −10% | [2 / 0] 1500 |
| Cortex | **Scavenger Daemon** | Passive: more ammo from drops, pickups drift to you | [2 / 1] 2000 |
| Cortex | **Sniffer Daemon** | Passive: Easter egg hint glyphs glow from afar | [2 / 0] 1500 |

(Name check: none of these may match an existing game's implant names. Rename if they do.)

### 9.6 Interplay with other systems
- **Movement (§16):** legs and neural ware add options but never replace the movement set; Normal difficulty is beatable with none.
- **Elements (§20):** Arc Knuckles are Electric; Heat Sink Weave and Insulated Skin counter fire and electric hazards; Threat Overlay reveals enemy affinities.
- **Dismemberment (§21):** Piston Arms and Razor Rails sever and break parts easily; Wired enemies also carry visible cyber parts that spark when exposed.
- **Gunsmith (§17):** separate systems with separate budgets (Load vs gun budget).
- **Modes (§15):** Survival uses loadout plus Clinics. Static Run starts with a random Mk I implant and offers implants as Salvage cards. Gauntlet lets you set your loadout up front (and swap one implant in each armoury break).
- **Skill tree (§19):** Tinkerer nodes raise Load, cheapen Clinic installs and reduce Static.

### 9.7 Look
Implants are visible: first-person arms and hands change shape with installed ware (rails, pistons, knuckle coils), and the Courier's body parts show it in third-person. Chrome finishes and neon trim colours are **cosmetic** options (earned).

### 9.8 Unlocks
Implants unlock by challenges, bosses, Easter eggs, and **Cipher Chips** at **the Ripperdoc in the Aerie hub (§24)** (body diagram, Load bar, Static preview, stat comparison, presets). Quickhacks unlock at the Quickhack Vendor, next door.

### 9.9 Quickhacks (active hacks)
**Quickhacks** are small hack programs that run on your Cortex. They are sold by the **Quickhack Vendor** in the Aerie (§24), unlocked permanently with Cipher Chips, and loaded into **Cortex** slots, where they compete with passive daemons for the three slots and for Load. Each uses **Charge** (§9.3) and goes on Ability 1–3 like other actives.

Targeting: aim at an enemy or device and activate; the quickhack locks the nearest valid target in a small cone ("quick-scan") and fires. If there is none, it fizzles without spending Charge. Quickhacks respect the element system, so many of them are element sources (§20).

| Quickhack | Effect | Charge | Load / Static |
|---|---|---|---|
| **Ghost Ping** | Tag all enemies within 25 m (outline, shows weaknesses) for 8 s | 15 | 2 / 1 |
| **Arc Jolt** | Applies Electric buildup to the target; forces a Capacitor to detonate early | 20 | 3 / 2 |
| **Cold Boot** | Applies Frost buildup; the target's limbs seize | 20 | 3 / 2 |
| **Flashburn** | Applies Fire buildup; a Plated Husk's plates glow and weaken | 25 | 3 / 2 |
| **Feedback Spike** | Damage and short stun, bonus damage to cyber enemies (Glitcher, Capacitor) | 30 | 4 / 3 |
| **Decoy Beacon** | Drops a beacon that lures Husks for 6 s | 30 | 3 / 2 |
| **Lockdown** | Instantly repairs and reinforces a barricade for the round | 25 | 3 / 1 |
| **Pulse Wipe** | Short-range pulse that staggers every enemy within 8 m | 50 | 5 / 3 |

Quickhacks also have Mk I–III tiers (longer duration, bigger radius, lower cost). Names are drafts and must not match any existing game's hack names.

## 10. Power-ups (drops)

Random drop on kill (chance ~2%, max 4 per round, pity timer).

| Drop | Effect |
|---|---|
| **Full Load** | Refill all ammo |
| **Purge** | Kill every enemy on screen, +400 points |
| **Iron Will** | 30 s invulnerability |
| **Windfall** | 2× points for 30 s |
| **Free Labour** | Repair all barricades, +200 points |

## 11. Map structure: Lantern Row (editable assumption)

A multi-level neon night market, hub-and-spoke, about 6 zones, each a set of barricaded windows and shutters plus spawn points:

1. **Turnstile Plaza** (start): two shuttered stalls to defend, sidearm, Breaker wall-buy.
2. **Substation**: power switch (turns on Ripperdoc clinics and Overclock Bench).
3. **Noodle Atrium**: big open food-court hall, Supply Cache first spot.
4. **Skybridge**: outdoor rain-slick walkway between towers, long sightlines, Longhaul.
5. **Antenna Spire Base**: Overclock Bench.
6. **Drainworks**: flooded, tight and dangerous; Easter egg quest start. Standing water makes the Soak and Conduct reactions easy to trigger (§20.4).

Map hazards use the elemental system: puddles (water), fuse boxes (electric), steam vents (fire plus water), gas lines (fire), cooling fans (air).

**Main Easter egg (outline):** collect three data shards, re-aim the uplink dish, broadcast a counter-signal → unlocks the Ghost Choir finale, an ending and a unique camo. (The Static Lance is a separate side-quest reward, §18.) Full Easter egg design in §18.

## 12. Interactables

Barricades (5 planks, enemies tear one at a time, player hold-E to repair), doors/debris, wall-buys (glowing holographic outlines of the weapon), Supply Cache, Ripperdoc clinics, Overclock Bench, Workbench (Gunsmith on the map, §17), power switch, Easter egg triggers (§18), ammo crates (multiplayer later).

## 13. UI / UX

- HUD: round number (bottom-left, segmented LED-style digits), points (bottom-right), ammo, cyberware icons, minimal crosshair. No minimap.
- Interaction prompt: "Hold [E] to buy Breaker — 750".
- Hit markers, damage direction indicator, low-health vignette.
- Menus: Main, Mode select (§15), Gunsmith (§17), Skill tree (§19), Secrets & challenges, Settings (graphics, audio, controls, FOV 70–110, sensitivity), Pause, Game Over / Run summary (rounds, kills, headshots, points, XP earned, unlocks).
- Accessibility: subtitles for audio tells, colour-blind safe threat accents, screen shake toggle.

## 14. Audio direction

- **Style target:** dark synthwave-leaning score, detuned CRT hum, rain and distant neon buzz. Round start/end stingers use a recurring Ghost Signal motif.
- Each enemy type: unique idle/aggro vocal. Dismemberment, elemental statuses and reactions each have distinct sounds.
- Positional audio for all enemies; spatial cues matter more than visuals at high round.
- **Now:** placeholder SFX and music from CC0 sources; track sources in `assets/audio/CREDITS.md`.
- **Later (milestone M9):** Claude develops the original soundtrack and SFX with scripts (synthesis and sequencing under `tools/audio/`, rendered to `.ogg`/`.wav`), so audio is reproducible like the 3D assets.

## 15. Game modes

All three modes ship at launch and run on the same maps, enemies, weapons and systems. A mode is a set of rules plugged into the game, not a separate game (see architecture doc §5.7). Mode names are **(editable assumption)**.

| | **Survival** | **Roguelike: "Static Run"** | **Boss Rush: "Gauntlet"** |
|---|---|---|---|
| Fantasy | Classic endless hold-out | Build a broken run, die, try a new build | Back-to-back boss fights, pure skill test |
| Length | Endless | ~30–45 min, 20 rounds + finale | ~15–25 min, 6 bosses |
| Map | Full map, unlock with points | Same map, layout shuffled per run | Dedicated boss arenas (sections of the map) |
| Economy | Points: doors, wall-buys, cache, Clinic installs | Points + **Salvage** run upgrades | No points; loadout chosen up front |
| Loadout | Sidearm start | Random starter from your unlocked pool | Pick your Gunsmith builds before the run |
| Win | None (score = round reached) | Beat the Round 20 finale | Kill the final boss |
| Leaderboard key | Highest round, then time | Fastest clear, highest heat | Fastest clear, fewest hits taken |

### 15.1 Survival
Sections 3–14 describe it. It is the reference mode and the first one built.

### 15.2 Roguelike: "Static Run"
- **Run structure:** 20 rounds. After every round, choose **1 of 3 Salvage cards** (run-only upgrades). Every 5th round is an **elite round** with a mini-boss and a rarer card pick.
- **Salvage cards** (examples): *Chain Reaction* (kills have 10% chance to explode), *Ricochet Rounds* (bullets bounce once), *Second Skin* (gain armour on slide), *Hot Hands* (reload faster after a melee kill), *Scrap Magnet* (pickups drift to you), *Overpressure* (+25% damage, −20% mag size). Cards have rarities and synergy tags (Fire, Shock, Mobility, Melee, Crit) so builds emerge.
- **Curses:** some cards offer power with a drawback; optional.
- **Layout shuffle:** which doors are open, where wall-buys and Ripperdoc clinics are, and where the Supply Cache starts all change per run, from a set of authored options per zone (seeded).
- **Heat levels:** after a first clear, unlock Heat 1–10 modifiers (faster enemies, fewer drops, no regen...) that raise meta-XP rewards.
- **Seeded:** every run has a shareable seed. A future "daily run" uses a fixed daily seed.

### 15.3 Boss Rush: "Gauntlet"
- Six bosses in sequence, with a short armoury break between each (refill ammo, swap one attachment, pick 1 of 2 buffs).
- Difficulty tiers: Normal, Hard, Nightmare (bosses gain new attack patterns, not only more HP).
- Bosses (editable assumption), each built to test a different skill:

| Boss | Tests | Concept |
|---|---|---|
| **The Klaxon** | Tracking, weak points | Huge brute; its chest horn is the weak spot; shockwave roars you must jump or slide under |
| **Brood Mother** | Target priority | Spawns Scuttler broods; kill egg sacs before they hatch |
| **The Lineman** | Movement | Fast, electrified; leaves shock trails on the floor, so ground movement is dangerous; mantling and air control matter |
| **Twin Sentinels** | Positioning | Two bosses sharing one health pool; separate them or they shield each other |
| **The Metronome** | Rhythm, timing | Attacks on a beat telegraphed by beat pulses; perfect-timed dodges give damage buffs |
| **The Ghost Choir** | Everything | Final boss: phases that remix earlier bosses' mechanics |

- Bosses also appear in other modes: elite rounds in Static Run and rare events in Survival (round 25+).

## 16. Advanced movement

Goal: anyone can play with walk/sprint/jump. Skilled players chain advanced moves to stay faster, safer and more stylish. Movement tech is **rewarded, never required** to beat Normal difficulty.

### 16.1 Move set

| Move | Input | Behaviour |
|---|---|---|
| **Sprint** | Shift | 7.5 m/s, stamina 4 s, regenerates after 1 s |
| **Slide** | Crouch while sprinting | Burst to ~10 m/s that decays over 0.8 s. Gains speed on downhill slopes. Can fire from the hip while sliding. 0.6 s cooldown |
| **Slide-jump** | Jump during slide | Keeps slide speed into the air; the core momentum tool |
| **Mantle** | Jump (or hold forward) at a ledge ≤ 2 m | Climb up in 0.35 s; can't shoot while mantling |
| **Vault** | Sprint at a low obstacle ≤ 1 m | Hop over without losing speed (barricade windows excluded) |
| **Air control** | Strafe + mouse in the air | Limited acceleration lets you curve jumps; enough to dodge, not to fly |
| **Momentum** | Chaining moves | Speed above sprint decays slowly on the ground and is preserved through slide-jump chains. Hard cap ~13 m/s |
| **Dodge step** (unlockable via skill tree) | Double-tap direction or bind | Short 3 m dash, 2 charges, i-frames only on perfect timing in Boss Rush |
| **Ground pound** (unlockable) | Crouch in the air | Slam down, small knockback around you; useful vs Scuttlers |
| **Tactical sprint** (unlockable) | Double-tap sprint | 9 m/s for 2 s, weapon lowered |

Quality-of-life rules: 120 ms coyote time, 150 ms jump buffer, slide buffered from crouch input up to 100 ms before sprint ends, crouch-hold vs toggle setting.

### 16.2 Skill ceiling and rewards
- **Style meter (optional HUD):** chaining slides, slide-kills, mantle-kills and near misses builds a small multiplier on points (Survival) or Salvage rarity (Static Run). Resets on taking damage.
- **Movement kills** award bonus points: slide kill +20, mid-air kill +20, mantle kill +30.
- **Enemy design respects movement:** zombies can't follow mantles instantly (they climb slowly), so good routing creates space. Bosses have attacks dodgeable only by jumping or sliding.
- **Balance guard:** sprinting and sliding give a small spread penalty; ADS is slower out of a slide. Movement should create space, not replace aim.
- **Training ground:** a small map with a movement course, timers and ghost replays. Doubles as an Easter egg hunting ground (§18).

### 16.3 Tuning
All numbers live in `data/movement_config.tres`. Skill tree nodes and cyberware modify them through the stat-modifier system, never by editing the config.

## 17. Gunsmith

Every weapon is built from a **base weapon** plus parts in **slots**. Customise at **Hardline Arms in the Aerie hub** (§24; for Boss Rush loadouts and cosmetic setup) and, in Survival/Static Run, at a **Workbench** interactable on the map (costs points, needs power).

### 17.1 Slots

| Slot | Examples (original names) | Typical effect |
|---|---|---|
| **Optic** | Iron sights, Pinhole reflex, Lantern holo, 2.5× Fieldscope, 6× Hexglass | Zoom, ADS speed, sight picture |
| **Muzzle** | Flash hider, Compensator, Suppressor ("Hush can"), Choke (shotguns) | Recoil, sound (suppressed shots draw fewer enemies), spread |
| **Barrel** | Short, Standard, Long, Heavy | Range, ADS speed, damage falloff |
| **Underbarrel** | Angled grip, Vertical grip, Bipod, Flashlight | Recoil, stability, visibility in dark zones |
| **Magazine** | Fast mag, Extended, Drum, Dual-taped | Size, reload speed, move speed |
| **Stock** | No stock, Light, Heavy | ADS speed, sway, move speed |
| **Caliber** | See 17.2 | Damage profile, penetration, ammo reserve |
| **Elemental ammo** | Fire, Water, Earth, Electric, Air, each with subtypes (§20) | Elemental damage, status effects, bonus damage against enemies weak to that element |
| **Cosmetic** | Skin, camo, charm, reticle colour | No stats |

Each weapon lists which slots and parts it accepts. Not every weapon has every slot.

### 17.2 Caliber changes
A weapon can be rechambered into a small set of compatible calibers, each with trade-offs (all names original or generic):
- **Light** (e.g. "9 Short"): high mag size and fire rate, low penetration.
- **Standard** (e.g. "Vector .40"): baseline.
- **Heavy** (e.g. "11 Mag"): high damage and penetration, more recoil, smaller mag.
- **Subsonic** variant: pairs with the suppressor for quieter shots and less range.
- Shotguns choose **shell types** instead: buckshot, slug, flechette. Elements apply on top of any caliber or shell type.

### 17.3 Rules
- **Point budget:** each weapon has a budget (e.g. 10). Parts cost 1–4 points; an elemental subtype costs 2–3. Stops "every best part" builds and forces choices.
- **No strictly better parts.** Every stat part has a downside. Tradeoffs are shown as clear +/− bars in the UI.
- **Weapon levels:** using a weapon earns weapon XP that unlocks its parts (meta-progression, persists).
- **Build slots:** save up to 5 named builds per weapon.
- **Overclock Bench interaction:** an Overclocked weapon keeps its build and adds the upgrade on top.

### 17.4 Skins and camos
- **Skins** replace parts of the model (e.g. a "Rust-chrome" Hornet with different stock and handguard shapes). Cosmetic only.
- **Camos** recolour the weapon. Low-poly friendly: palette swaps and simple procedural patterns (stripes, tiger, digital, hex, circuit-trace), plus animated "signal" camos (pulsing emissive) at the top.
- **Camo challenges:** per weapon, a ladder of challenges (e.g. 100 headshots, 50 slide kills, 25 kills while Overclocked). Clearing all base camos on a weapon unlocks its prestige camo. Clearing prestige on every weapon in a class unlocks the class's top camo. Easter egg completions unlock secret camos.
- **No in-game purchases, ever, except cosmetics, and only in the future.** v1.0 has none; every cosmetic is earned. If cosmetic purchases are added later they must never affect gameplay, and the code keeps cosmetic ownership behind an `EntitlementService` so the store can be added without touching game rules (architecture §5.6).

## 18. Easter eggs

Three tiers, on every map.

| Tier | What | Example on Lantern Row |
|---|---|---|
| **Small secrets** | Jokes, lore notes, hidden objects | Insert a coin in a broken jukebox to hear an original synth track; shoot 5 hidden neon cat figurines for a music track |
| **Side quests** | Short, solo-friendly, small reward | Build the Static Lance from salvaged substation parts; feed a robot dog statue to get a free cyberware install; find the sysadmin's log fragments for lore and a camo |
| **Main quest** | Long multi-step chain, boss fight, ending | Data shards → re-aim the uplink dish → defend the antenna → fight the Ghost Choir → ending and a unique camo/calling card |

Design rules:
- **Discoverable without a guide**, but not obvious: every step has an in-world hint (audio log, scratched note, symbol).
- **Solo-completable.** Steps never require multiple players (co-op variants may add optional extra steps later).
- **Mode-aware:** the main quest runs in Survival. Static Run has short "anomaly" events seeded into runs. Boss Rush has a hidden 7th boss unlocked by a secret condition.
- **Rewards are mostly cosmetic or sidegrades** (camos, calling cards, a skill tree node, a lore entry, a movement trail), so they're worth doing but don't gate power.
- **Data-driven:** quests are step lists with conditions and triggers, so Claude can author new ones without new code (architecture §5.12).
- **Elemental puzzles:** some steps use the elemental system (soak a fuse box, then shock it; freeze a coolant pipe, then shatter it).
- **Tracking:** a "Secrets" page in the menu shows discovered secrets, with undiscovered ones as silhouettes.

## 19. Skill tree and meta-progression

Persistent progression across all modes that encourages replaying. Everything saved to the player profile.

### 19.1 Currencies
- **Player XP → levels.** Every level gives **1 Skill Point**. Earned in all modes; Heat levels, Hard/Nightmare and Easter eggs give bonuses.
- **Weapon XP** per weapon: unlocks Gunsmith parts (§17.3).
- **Cipher Chips** (rare currency): from bosses, elite rounds and challenges. Used for capstone nodes and some cosmetics.

### 19.2 Tree structure
Five branches (editable assumption). Each has ~12 nodes: small passives, a few **choice nodes** (pick A or B, respec allowed), and one **capstone**.

| Branch | Theme | Example nodes |
|---|---|---|
| **Runner** | Movement | Longer slide; unlock Dodge step; unlock Tactical sprint; capstone *Wake Turbulence*: slide-jumps knock back enemies |
| **Marksman** | Aim and weapons | +headshot damage; faster ADS; capstone *Dead Centre*: headshot kills refund 1 bullet |
| **Survivor** | Defence and sustain | Faster regen start; one extra plank on barricades; capstone *Last Breath*: once per game, survive a killing blow at 1 HP |
| **Tinkerer** | Economy, gunsmith, cyberware | Cheaper wall-buy ammo; +1 Gunsmith budget point; +4 Load capacity (capstone) |
| **Seeker** | Easter eggs and roguelike | See secret hint symbols glow; +1 Salvage reroll per run; start Static Run with a rare card (capstone) |

- **Loadout of nodes:** you can unlock everything eventually, but only equip up to **N points** at once (grows with level, max ~40). This keeps builds meaningful and gives a reason to experiment.
- **Free respec** at any time outside a match. Save up to 3 skill presets.
- **Prestige** (optional, from level 50): reset levels for a prestige badge, a cosmetic, and a Cipher Chip bonus. Skill unlocks are kept.

### 19.3 Replayability hooks
- Challenges per mode, per map, per weapon, per boss.
- Daily and weekly challenges (offline-generated from the date; no server needed).
- Unlockable starter options in Static Run (starting card pools, starting weapons) through the tree.
- Calling cards, titles and movement trails as cosmetic rewards.

### 19.4 Balance guardrails
- The tree has **both** kinds of node: small permanent boosts (+5–10% each) and sidegrades or unlocks (new moves, new options, trade-off choice nodes). Total tree power is capped so a max-level player is stronger, not invincible. Skill and builds matter more than level.
- **Pure ruleset** toggle per mode: skill tree, loadout cyberware and Gunsmith stat parts off (cosmetics on; Ripperdoc installs stay). Leaderboards (future) are split Pure / Modded.
- Difficulty is tuned assuming **zero** skill points on Normal.

## 20. Elemental system

Five elements, each with subtypes. Elements add a second layer to every fight: pick the right element for the enemy and take bonus damage-out; pick wrong and you do less. Elements are **data-driven** (`ElementData`, `ElementSubtypeData`, `ElementChart`) so more can be added later.

### 20.1 Elements and subtypes (editable assumption)

| Element | Identity | Subtypes |
|---|---|---|
| **Fire** | Damage over time, area denial | **Incendiary** (burn damage over time), **Thermite** (leaves burning ground patches), **Plasma** (armour-piercing heat that ignores elemental resistance) |
| **Water** | Control and setup | **Frost** (slows, then freezes), **Soak** (wets targets: boosts Electric, extinguishes Fire), **Corrosive** (brine that strips armour plates) |
| **Earth** | Impact and armour breaking | **Shrapnel** (bleed damage, shreds plates), **Seismic** (shockwave stagger; shatters Frozen enemies), **Ferrous** (magnetises metal parts, pulls cyber-enemies together, bonus vs Plated Husks) |
| **Electric** | Chaining and disabling | **Arc** (chains to nearby enemies), **Shock** (short stun), **EMP** (disables cyber systems: stops Glitcher blinks, detonates Capacitor charge early) |
| **Air** | Force and crowd control | **Gale** (knockback), **Vacuum** (pulls enemies into a cluster), **Sonic** (stagger that passes through cover, hits groups) |

Each subtype has stat modifiers, a status effect, a Gunsmith budget cost, and a weapon-XP unlock.

### 20.2 Damage rules
- A hit is a **damage packet**: a physical part plus an elemental part (for example 80% kinetic, 20% elemental; the elemental share comes from the ammo and its subtype).
- **Status buildup:** every elemental hit adds buildup to the target for that element. At 100 the status triggers (burning, frozen, wet, shocked, knocked back...); buildup decays over time.
- **Affinity multiplier** on elemental damage: **×1.5** if the enemy is weak to the element, **×0.5** if it resists. Nothing is ever fully immune, and the multiplier is capped so elements cannot be stacked into one-shot kills.
- One primary status per target at a time, plus reactions (§20.4).

### 20.3 Enemy affinities (starting values, tune in playtesting)

| Enemy | Weak to (×1.5) | Resists (×0.5) | Notes |
|---|---|---|---|
| Husk | none | none | Neutral; elements still apply their status |
| Scuttler | Fire, Air | Earth | Gale throws whole packs back |
| Plated Husk | Earth (Shrapnel, Seismic), Water (Corrosive) | Fire | Plasma ignores the Fire resistance |
| Capacitor | Water (Soak shorts it out) | Electric | Electric rounds feed it: bigger death blast |
| Glitcher | Electric (EMP, Shock) | Air | EMP and Shock lock its blink |

Bosses (§15.3) also have affinities, and some change per phase:

| Boss | Weak to | Resists |
|---|---|---|
| The Klaxon | Earth | Air (Sonic) |
| Brood Mother | Fire | Water |
| The Lineman | Water | Electric |
| Twin Sentinels | One is weak to Fire, the other to Water | Each resists the other's weakness |
| The Metronome | Electric (EMP breaks its rhythm) | Earth |
| The Ghost Choir | Rotates every phase | Rotates every phase |

### 20.4 Reactions
When a second element lands on a target that already has a status, a reaction can fire. Each target has a short reaction cooldown so reactions cannot be spammed.

| Combination | Reaction | Effect |
|---|---|---|
| Wet (Soak) + Electric | **Conduct** | Chain radius +50% and +30% damage |
| Wet (Soak) + Fire | **Steam** | A blinding cloud; enemies inside lose track of the player |
| Frozen + Seismic | **Shatter** | Burst of bonus damage; frozen limbs break off (§21) |
| Burning + Gale | **Firestorm** | Fire spreads to nearby enemies |
| Ferrous + Arc | **Magnet storm** | Pulls the cluster together, then chains lightning through it |

### 20.5 Sources of elements
- **Gunsmith elemental ammo:** one element plus subtype per weapon, within the weapon's budget (§17).
- **Salvage cards** in Static Run (for example "Pyromaniac": Fire kills ignite neighbours; "Storm Surge": Conduct chains further).
- **Skill tree nodes** (Tinkerer): cheaper subtypes, longer status duration, a bonus reaction.
- **Weapons and the Overclock Bench:** the Static Lance is natively Electric; an Overclocked weapon can gain a second subtype.
- **Map hazards:** puddles, fuse boxes, steam vents, gas lines and cooling fans use the same status and reaction rules, so the environment can be turned into a weapon.

### 20.6 Readability
- Element colours: Fire orange, Water blue, Earth ochre, Electric yellow-white, Air mint. Each element also has its own icon and its own VFX silhouette so colour is never the only cue (colour-blind safe).
- Status VFX are pooled and capped: only the nearest enemies show full effects, the rest show a cheap tint.
- The HUD shows the current element and subtype next to the ammo count.

### 20.7 Pure ruleset
Pure (§19.4) turns off Gunsmith elemental ammo and elemental skill nodes (and loadout cyberware, §9). Elements still exist through map hazards, the Static Lance and in-match pickups.

## 21. Dismemberment and damage states

Zombies show the damage you do. Shoot an arm and it can blow off; blast a head and chunks of it fly away.

### 21.1 Parts and effects
Every enemy has parts: head (with jaw and crown sub-parts), torso, two arms (upper and lower) and two legs (upper and lower). Plated Husks also have armour plates. Each part has its own part health, mapped to the hit zones from the weapon system.

A part is **severed** when its part health reaches zero from a hit with enough force (heavy damage, shotgun blasts, explosions, Seismic or Plasma). Lighter hits only wound it.

| Part lost | Effect on gameplay |
|---|---|
| One arm | Weaker attacks (−25% damage), slower barricade tearing |
| Both arms | Bites only: very short reach, cannot tear barricades |
| One lower leg | Limping: slower |
| Both legs, or an upper leg | **Crawling:** slow, low to the ground, but still dangerous |
| Jaw or crown (partial head) | Visual only: head shows 3 damage stages (intact, cracked, chunked). Full head destruction kills (headshot kill) |
| Armour plate | Plate must break before the flesh underneath takes full damage |

Severed parts are cosmetic debris; they do not affect gameplay after they land. Each enemy type has a `DismemberData` resource with its parts, thresholds and which weapon classes can sever which parts.

### 21.2 Elements and wounds
- Fire chars exposed flesh (darker tint) and cooks off limbs of weakened parts.
- Frost makes parts brittle (Shatter reaction can snap limbs off).
- Electric sparks from stumps and exposed cyber parts; EMP makes cyber parts spasm.
- Water and Soak add a wet shine; Corrosive eats plates away.

### 21.3 Look
Stylised, not realistic: the Wired bleed dark fluid with a neon-tinted glow (cyan or magenta), and exposed insides are flat colour blocks with sparking wires, in the same minimalist low-poly style. A **Gore setting** offers Full (chunks and fluid), Reduced (fewer, smaller chunks) and Off (clean dissolve, no severing visuals; the gameplay effects still happen).

### 21.4 Performance budget
- A pool of 64 chunks; the oldest is recycled first. Chunks live about 6 seconds, then dissolve.
- Chunks are cheap ballistic arcs with one bounce, not physics bodies.
- At most 8 severs per frame; far-away enemies skip chunk spawning but keep their state.
- Enemies keep a single skinned mesh each, so dismemberment costs no extra draw calls (architecture §5.15).

### 21.5 Single-player today, multiplayer later
Part health and a severed-parts bitmask live in the simulation (authoritative); presentation reacts to a `part_severed` event. The bitmask replicates trivially in co-op.


## 22. Future features (design must not block)

- **Third-person camera** (over-shoulder) with the same controls.
- **Co-op multiplayer, 2–4 players:** downs/revives, shared doors, per-player points, enemy count scaling, spectate while dead.
- More maps, more enemy types, more modes (e.g. a fixed-length "escape" mode, daily seeded roguelike runs).
- Online leaderboards for Pure-ruleset runs (§19.4).
- **Cosmetic-only purchases** (never gameplay-affecting), behind `EntitlementService`.

## 23. Decisions and remaining questions

### Confirmed by Isaac (2026-12-10)
| # | Decision |
|---|---|
| 1 | Cyberpunk vibe and aesthetic; names are drafts Isaac can approve or change |
| 2 | Retro-futuristic cyberpunk arsenal |
| 3 | Gore: dismemberment and chunks. Zombie models reflect damage (arms blow off, chunks of heads) |
| 4 | Platforms: Windows and Linux. Controller support planned (no Steam Deck or console target) |
| 5 | First-person at launch, third-person after |
| 6 | Roguelike: one map, shuffled layout |
| 7 | Boss Rush: six bosses plus a hidden seventh |
| 8 | Skill tree: both small boosts and sidegrades/unlocks |
| 9 | Special ammo: full elemental system. Elements: fire, water, earth, electric, air, each with subtypes, with bonus damage against enemy types weak to them |
| 10 | No in-game purchases, except possibly cosmetics in the future |
| 11 | Audio: placeholders now, Claude develops original audio later |
| 12 | Test framework: GUT. Godot version pinned in M0 |
| 13 | Title: **DEADWIRE** |
| 14 | Add a body-slot **Cyberware** system (§9), original names and items |
| 15 | Year **2088**; a corporate virus leak starts the outbreak (Biotechnica, Strain G) |
| 16 | Safe **hub map** the player loads into on Play (§24): top floors of a megabuilding with gun shop, cyberware clinic, hack-program vendor, food stands, and a rooftop AV for mission and mode select |
| 17 | Hack programs: an active-ability category (Quickhacks, §9.9) sold by a vendor in the hub |
| 18 | Setting names (Night City, Biotechnica, Ripperdoc, Quickhacks, Zetatech AV) borrowed from Cyberpunk 2077 for the private build only; swap table in `CLAUDE.md` §10; replace before any public release |

### Still open (drafts Isaac may want to approve)
- Names of the world, map, enemies, bosses, weapons, cyberware and modes are drafts. Rename freely.
- Elemental balance: the affinity multipliers and subtype list are a starting point; tune in playtesting.
- Gore: how graphic should the Full setting get, and do you want the Off/Reduced options?
- Controller: aim assist strength and default layout, decided at M9.

## 24. The Aerie (hub map)

When the player presses **Play** on the title screen they load into **the Aerie**, a safe, friendly hub at the top floors of **Spire One**, a megabuilding in Night City, in the rainy neon night of 2088. Everything the player does between missions happens here, and the rooftop **Zetatech AV** (aerial vehicle) is how they pick a mission and a game mode and fly out.

Names in this section are drafts **(editable assumption)**. The layout and services are the design.

### 24.1 Rules of the hub
- **Safe:** no enemies, no damage, no Static build-up. Weapons are holstered (firing is disabled) except at the firing range.
- **Full movement:** the player moves with the complete movement set (§16), so the hub doubles as a relaxed place to practise. A rooftop parkour loop with a timer is a hub secret (§24.5).
- **First-person or third-person** (when third-person ships) and **gamepad-friendly**: every service is reachable with focus navigation.
- Always night and rain, with a skyline vista, neon signage and ambient crowds. Calm synth music with a muffled rain mix; the mix shifts when you step onto the roof.
- **Fast:** a short walk from the start point to every service (≤ 60 s end to end); a **fast travel marker** on the map lets you jump to the AV.

### 24.2 Spaces and services

| Space | What it is | Service |
|---|---|---|
| **Landing Pad** (roof) | The **Zetatech AV** AV waits here, with a pilot and a holographic mission console. Stairs and a lift from the concourse | **Mission select** (§24.3) |
| **Hardline Arms** | Gun shop run by a gruff dealer | **Gunsmith** (§17): build, save and preview weapons, camos and skins; weapon unlock list; firing range in the back |
| **The Ripperdoc** | Back-alley clinic with an install chair and a doctor ("Doc Kessel") | **Cyberware** loadout screen (§9): equip implants, upgrade tiers with Cipher Chips, Tune-up |
| **Quickhack Vendor** | A stall run by a hooded data broker | Buy and load **quickhacks** (§9.9), small hack programs for Cortex slots |
| **Food court** (3–4 stands) | Noodle counter, skewer grill, synth-brew cart, pastry pixel-bar | Flavour and a small optional **pre-mission meal** (§24.4) |
| **Skill terminal** | A glowing terminal in the central atrium | **Skill tree** (§19): spend points, presets, respec |
| **Contracts board** | A holographic job board | **Challenges**: daily/weekly, per mode/weapon/boss, and the **Secrets** page |
| **Stash and locker room** | Your apartment door and a locker | Cosmetics: chrome finishes, trim colours, calling cards, movement trails, trophies |
| **Settings kiosk** | A vending-style kiosk | Settings, controls, credits (also available from the pause menu) |

The central **Concourse** connects everything, with a few seating areas, an observation deck over the city, and ambient NPCs.

### 24.3 The Zetatech AV and mission select
The AV's holographic console is the single place to start a match:

1. **Mission (map):** a rotating hologram of available maps. Lantern Row at launch; locked maps are shown as silhouettes with their unlock hints.
2. **Game mode:** Survival, Static Run, Gauntlet (§15), each with a one-paragraph description and the player's records.
3. **Difficulty, Heat and options:** difficulty tier, Heat level for Static Run, **Pure ruleset** toggle (§19.4), seed entry for Static Run.
4. **Loadout check:** a one-screen summary of the equipped weapon builds, cyberware, quickhacks and skill preset, with warnings (empty slot, over Load) and quick links back to the shops.
5. **Launch:** the AV takes off. The flight cutscene hides the map loading; players ride in their seat with the rain streaking past the windows.

In co-op later, the console shows the party, a ready check and the party leader's picks.

After a run ends, the AV flies back and lands on the pad; a **run summary** (XP, unlocks, challenge progress, new implants) is shown before the player steps out into the hub.

### 24.4 Food stands (small, optional)
Food stands are flavour first. Each stand offers a few dishes. Picking one gives a tiny **"Well fed"** buff for the next mission only (for example +5% sprint stamina, +5% reload speed, faster Charge regen at the start). The buffs are sidegrades, free, and **disabled in the Pure ruleset**. Eating also unlocks small lore snippets and rare dishes as part of Easter eggs.

### 24.5 Hub secrets (Easter eggs)
- A retro arcade cabinet with a tiny original minigame (high score saved in the profile).
- A rooftop parkour loop with a ghost replay.
- Hidden neon cat figurines (also count for a camo, §18).
- NPCs that react to your achievements (completed bosses, Easter egg quests) and give hints.
- A trophy wall in the stash that fills as you complete the main Easter egg on each map.

### 24.6 NPCs and atmosphere
- **Ambient NPCs** (civilians, shop customers, a couple of guards) are non-hostile low-poly characters on short path loops; 12–16 on screen at most; they use the standard humanoid rig and enemy-style LOD.
- **Named NPCs** (gun dealer, Doc Kessel, the Broker, the AV pilot, food vendors) give short, skippable lines and tutorial tips. Dialogue is brief text with voice-style bleeps (no full voice acting in v1).
- The hub teaches the game: first visit shows light tutorial prompts at each shop.

### 24.7 First-time flow
Title screen → **Play** → short intro (arrival on the roof) → the player spawns on the Concourse with a **Starter loadout** (sidearm and one Mk I implant given as a gift) → tutorial prompts guide them to the AV (first mission is Survival on Lantern Row). Later launches spawn them where they left the hub, or at the AV after a run.

### 24.7b Many maps (planned)
Only one map ships for testing and launch, but many more are planned, so maps are data. A `MapData` resource (id, display name, scene path, supported modes, unlock rule, preview image, record keys, spawn/zone metadata, Easter egg quest id) lists each map; the mission console builds its hologram carousel from `data/maps/`. Adding a map must not require changing the hub, mission select, profile or any mode code.

### 24.8 Future
Third-person and multiplayer (shared hub, party up at the AV), more maps appearing as mission holograms, seasonal decorations (cosmetic).
