# Concept Art Prompt Pack — DEADWIRE

Ready-to-paste prompts for any image-generation AI. They are plain descriptive text so they work in most tools. Tool-specific syntax appears only in the clearly marked **optional** notes.

Source of truth: `docs/GAME_DESIGN.md` and `docs/ART_PIPELINE.md`. If a name or design changes there, update this file too.

---

## 0. How to use this pack

1. Copy the **Style prefix** (§1) and paste it at the start of every prompt. It is the single biggest factor in keeping images consistent.
2. Paste the **subject prompt** from §4–§12 after it.
3. Put the **Negative prompt** (§2) in your tool's negative or "avoid" field. If your tool has no such field, add the short version to the end of the prompt.
4. Use the suggested aspect ratio. If your tool doesn't take ratios, ask for the size in words ("wide 16:9 landscape image").
5. Generate 4 or more, keep the best, and reuse it as a **reference image** for the next ones if your tool supports image references (§3).

### Prompt anatomy

```
[STYLE PREFIX] + [SUBJECT PROMPT] + [optional: camera / mood tweak]
Negative: [NEGATIVE PROMPT]
Aspect ratio: [from the prompt card]
```

### A note on names and text

- **Do not put the five borrowed setting names in prompts** (the city, the corp, the clinic, the hacks, the AV; see `CLAUDE.md` §10). They can pull the image model towards another franchise's look, which is the opposite of what DEADWIRE wants. The prompts below describe things instead ("the cyberware clinic", "the rooftop aerial vehicle").
- **Image models mangle text.** Prompts ask for *blank* or *abstract glyph* signs. Real sign text is generated later from `setting_names.json` by the Blender signage scripts, so concept art doesn't need it. The one exception is the logo prompt (§12), which is still best finished by hand.
- **No living artists and no game titles** in prompts. The style prefix describes the look directly.

---

## 1. Style prefix (paste first, every time)

**Full version (environments, key art, scenes):**

```
Low-poly 3D game concept art, minimalist flat-shaded polygons, chunky readable silhouettes, visible hard facets, no textures, solid colour blocks from a limited palette. Cyberpunk neon-noir with retro-futuristic 1980s hardware: chunky CRT monitors, segmented LED readouts, analog dials, thick cables, angular chrome. Year 2088. Night, steady rain, wet reflective floors, glowing emissive neon in magenta and cyan, warm sodium-amber interior light, deep near-black blue shadows, soft bloom on lights, light depth haze. Stylised diorama look, clean and readable, video game environment render.
```

**Short version (characters, props, weapons, icons; less scene lighting so the subject reads):**

```
Low-poly 3D game asset concept, minimalist flat-shaded polygons, chunky silhouette, hard facets, no textures, solid colour blocks, limited palette, glowing emissive neon accents in magenta and cyan, retro-futuristic 1980s cyberpunk hardware details, dark background, clean studio render.
```

### Palette words (add when colours drift)

```
Palette: near-black blue, wet asphalt grey, steel, concrete, rust; sodium amber, lamp yellow, brick, paper cream; neon magenta, neon cyan, violet, sign red, white-hot; gunmetal, polymer black, brass, retro cream plastic.
```

---

## 2. Negative prompt (paste into the negative / avoid field)

**Full version:**

```
photorealistic, realistic skin, high-poly, smooth subdivision surfaces, detailed painted textures, PBR texture detail, film grain, noise, blurry, soft focus, depth-of-field blur, painterly brush strokes, watercolor, anime, cel-shaded outlines, pixel art, voxel, cartoon mascot style, daylight, sunny, blue sky, pastel colors, washed out, overexposed, cluttered composition, text, letters, words, readable signage, watermark, signature, logo, UI overlay, frame, border, extra limbs, deformed hands, duplicate subjects, cropped subject, realistic gore, realistic blood, red blood
```

**Short version (for tools without a negative field, add to the end of the prompt):**

```
Avoid: photorealism, high-poly smoothness, painted textures, daylight, text and lettering, watermarks, realistic blood.
```

> Why "red blood" is negative: the Wired bleed dark fluid with a cyan or magenta glow (design doc §21.3). Keeping gore stylised and non-red is part of the look.

---

## 3. Keeping the low-poly look consistent

1. **Always use the style prefix.** Don't paraphrase it between images.
2. **Lock a seed** (if your tool shows one) for a series, such as all six hub shops, and change only the subject text.
3. **Anchor with a reference image.** Once you have one hub image you love, use it as a style reference for every later environment, and one Husk image for every later enemy.
4. **Repeat the three key phrases** when an image drifts towards realism: *"flat-shaded low-poly", "hard facets", "no textures".* Moving them to the very start of the prompt helps.
5. **Keep the palette tight.** If an image goes rainbow, add the palette words (§1) and "limited palette, mostly dark with magenta and cyan accents".
6. **Isolate assets on dark grey.** For characters, weapons and props, ask for "on a plain dark grey background, three-quarter view". This makes them easy to compare and to hand to the Blender scripts as reference.
7. **Polygon feel:** "around 1,500 triangles" or "PS1/PS2-era polygon count but modern lighting" pushes many models towards chunkier shapes. Use it if facets get too fine.
8. **Upscale, don't regenerate,** when you want a bigger version of an image you like; regenerating changes the design.
9. **Turnarounds:** for anything that becomes a 3D model, follow the hero shot with the turnaround prompt in §13 so the Blender scripts have front, side and back views.
10. **Batch by category.** Do all enemies in one session with the same seed and reference, then all weapons, and so on.

### Aspect ratios

| Use | Ratio |
|---|---|
| Environments, key art, wallpapers | 16:9 (or 21:9 for cinematic) |
| Characters, enemies, bosses (full body) | 2:3 or 3:4 |
| Turnaround / model sheets | 3:1 or 16:9 |
| Weapons (side profile) | 3:2 or 16:9 |
| Props, implants, icons | 1:1 |
| UI and HUD mockups | 16:9 |
| Posters, title-screen vertical art | 2:3 |

**Optional tool syntax** (only if your tool uses it): many Discord-style tools take `--ar 16:9` for ratio and `--no text, watermark` for negatives; Stable Diffusion front-ends accept emphasis like `(flat-shaded low-poly:1.3)`. Leave these out if you're not sure.

---

## 4. Key art

**4.1 Main key art — "Last light in the arcology"** · 16:9 · Full prefix
```
A lone courier in a long rain-soaked coat with visible chrome cyberware arms stands on a wet neon-lit market walkway, holding a chunky retro-futuristic pistol, seen from behind and slightly low. Ahead, a horde of pale low-poly zombies with glowing cyan circuit veins under their skin shambles out of the rain and haze. Magenta and cyan neon signs with abstract glyphs, dangling cables, CRT screens showing static. A mile-high tower city rises into the dark behind them. Tense, lonely, cinematic, strong silhouette of the courier against the glow.
```

**4.2 Title screen background** · 21:9 or 16:9 · Full prefix
```
Wide cinematic vista of a mile-high corporate tower-city at night on a flooded coast, rain falling, thousands of tiny emissive windows, neon magenta and cyan billboards, flying traffic lights streaking between towers. Several districts below are sealed behind giant glowing shutters with faint cyan static leaking out. Large empty dark area in the upper third for the game title. Calm, ominous, beautiful.
```

**4.3 Vertical poster** · 2:3 · Full prefix
```
Vertical poster composition: a zombie's head in profile filling the lower half, low-poly flat-shaded, pale skin cracked open to reveal glowing cyan circuitry and copper wires, one eye replaced by a dead CRT-style optic. Above it, a dark rainy sky over neon towers, with an empty band at the top for a title. Magenta rim light, cyan glow, high contrast.
```

**4.4 The Ghost Signal** · 16:9 · Full prefix
```
A rooftop antenna spire broadcasting a visible signal: rings of glitching cyan and magenta static ripple out across a rainy neon city at night. Public screens on every building show the same distorted static face. Tiny silhouettes of people below stop and tilt their heads. Eerie, quiet, low-poly diorama.
```

---

## 5. The Aerie (hub)

The safe hub on the top floors of Spire One. Shops are warm amber; the roof is cool blue with magenta and cyan signage. Always night and rain.

**5.1 Concourse overview** · 16:9 · Full prefix
```
Interior of a cosy upper-floor concourse at the top of a megabuilding at night, a safe hub for mercenaries. Central glass atrium with rain streaming down the glass, seating areas, an observation deck overlooking a neon city, small low-poly civilians walking. Shop fronts around the edges glowing warm amber: a gun shop, a back-alley cyberware clinic, a hacker's stall, food stands. Glowing terminal in the middle. Wet floor strips reflecting neon. Welcoming, calm, lived-in.
```

**5.2 Landing pad and the rooftop aerial vehicle** · 16:9 · Full prefix
```
Rooftop landing pad on top of a megabuilding at night in heavy rain. A chunky retro-futuristic VTOL aerial vehicle with four ducted thrusters, angular armoured panels, a cockpit with green CRT displays, and its side door open, hovers just above the pad. Railing with lamps, a holographic mission console glowing cyan, puddles reflecting magenta and cyan signage, the city skyline far below. Cool blue mood, sense of height.
```

**5.3 Aerial vehicle, asset view** · 16:9 · Short prefix
```
Retro-futuristic VTOL aerial vehicle, side three-quarter view on a plain dark grey background. Boxy angular hull like 1980s concept cars, four tilting ducted thrusters, thick exposed cables, chunky landing skids, cockpit glass with a CRT dashboard glow, magenta and cyan running lights. Unbranded, no markings.
```

**5.4 Mission select hologram** · 16:9 · Full prefix
```
Close view of a holographic mission console on a rainy rooftop: a rotating translucent cyan wireframe model of a multi-level night market floats above a chunky retro terminal with analog dials and segmented LED readouts. Beside it, dim silhouettes of locked maps (a server farm, a rooftop helipad, a flooded undercity, executive floors). Rain drops passing through the hologram.
```

**5.5 Hardline Arms (gun shop)** · 16:9 · Full prefix
```
Interior of a cramped retro-futuristic gun shop at night. Pegboard walls of chunky low-poly weapons, a scratched steel counter with a gun on a rotating stand, a CRT terminal showing a wireframe gun schematic, ammo crates, warm amber work lamps, one magenta neon sign with abstract glyphs. In the back, a firing range lane with cyan targets. A gruff heavyset dealer with a cybernetic arm leans on the counter.
```

**5.6 The cyberware clinic** · 16:9 · Full prefix
```
A back-alley cyberware clinic inside a megabuilding: a padded reclining install chair under a multi-jointed robotic tool arm, trays of chrome implants, a wall-mounted CRT showing a human body diagram with glowing slot outlines, hanging cables, a sterile cyan-white surgical light against a dark room, a single magenta neon cross-shaped sign. A thin doctor in a stained coat with magnifying ocular implants.
```

**5.7 The hack vendor's stall** · 16:9 · Full prefix
```
A tiny cluttered street stall run by a hooded data broker whose face is hidden except for glowing optics. Stacks of CRT monitors scrolling green and cyan code, cassette-like data cartridges in bins, tangled cables, a beaded curtain, violet and cyan neon light, rain dripping off a tarp roof.
```

**5.8 Food court stands** · 16:9 · Full prefix
```
A row of four small food stands in a rainy rooftop-level concourse: a steaming noodle counter with stools, a skewer grill with orange glow and smoke, a synth-brew coffee cart with chrome tanks, and a pastry bar with glowing pixel-art style display cases. Steam rising into neon light, paper lanterns, warm amber and magenta, a few low-poly customers.
```

**5.9 Skill terminal, contracts board, stash** · 16:9 · Full prefix
```
Three set pieces in a megabuilding hub: a glowing pillar terminal with a branching tree diagram on its CRT screen; a large holographic job board of floating cyan cards; a row of battered steel lockers next to an apartment door with a trophy shelf. Arcade cabinet in the corner with a bright screen. Warm and cool light mixed.
```

**5.10 Named NPC lineup** · 16:9 · Short prefix
```
Character lineup of six original low-poly NPCs standing side by side on a plain dark grey background, each with a unique silhouette: a gruff gun dealer with one heavy cyber arm and an apron; a thin clinic doctor with magnifying eye implants and a stained coat; a hooded data broker with glowing optics; an aerial vehicle pilot in a padded flight jacket and headset; a noodle cook with a towel and steam; a cheerful pastry vendor with a visor. Chunky proportions, about 1,200 triangles each.
```

**5.11 Hub secret: neon cat figurine** · 1:1 · Short prefix
```
Small collectible figurine of a sitting cat made of a few chunky polygons, glowing neon magenta outline, perched on a wet ledge, rain around it. Cute, findable, softly glowing.
```

---

## 6. Map 1: Lantern Row

A multi-level neon night market in a sealed district. Six zones.

**6.1 Lantern Row overview** · 16:9 or 21:9 · Full prefix
```
A sealed-off multi-level neon night market inside a corporate arcology, seen from above at an angle. Stacked walkways, shuttered stalls, paper lanterns, hanging cables, CRT signs, a rain-slick skybridge between two towers, a big food-court atrium, a substation with fuse boxes, an antenna spire, and a dark flooded drain level at the bottom. Barricaded windows with wooden planks. Abandoned, dangerous, beautiful.
```

**6.2 Turnstile Plaza (start zone)** · 16:9 · Full prefix
```
Small plaza at the entrance of an abandoned night market, chunky turnstiles, two shuttered stalls with windows barricaded by wooden planks, a weapon outline glowing on a wall as a holographic chalk drawing, puddles, flickering magenta sign, a sealed blast shutter with yellow warning stripes.
```

**6.3 Substation** · 16:9 · Full prefix
```
Cramped electrical substation room in a night market: big chunky breaker panels, a large lever power switch, thick copper cables, transformer boxes, sparks, warning lights unlit and dark. A single cyan emergency light. Feeling that turning on the power will change everything.
```

**6.4 Noodle Atrium** · 16:9 · Full prefix
```
A huge abandoned food-court atrium, multiple floors of balconies, overturned stools and noodle counters, a giant dead CRT video wall, rain falling through a broken glass roof into the middle, a glowing mysterious supply crate on a table in the centre with a cyan beam. Amber lanterns still lit.
```

**6.5 Skybridge** · 16:9 · Full prefix
```
Outdoor rain-slick walkway bridge between two towers high above the city at night, long sightline, glowing handrail strips, billboards with abstract glyphs, strong wind and slanted rain, distant zombie silhouettes approaching from the far end.
```

**6.6 Antenna Spire Base** · 16:9 · Full prefix
```
Base of a tall antenna spire on a rooftop: a big uplink dish, maintenance gantries, an upgrade machine with glowing magenta coils and a chunky CRT readout, cables running up the spire into the clouds, red aircraft warning lights.
```

**6.7 Drainworks** · 16:9 · Full prefix
```
Flooded undercity tunnels below the market: knee-deep standing water reflecting cyan emergency lights, pipes, steam vents, sparking fuse boxes over the water, narrow catwalks, graffiti made of abstract glyphs, tight and claustrophobic, something moving in the dark.
```

**6.8 Hazards sheet** · 16:9 · Short prefix
```
Sheet of five environmental hazard props on a dark grey background: a reflective puddle, a sparking electrical fuse box, a hissing steam vent, a cracked gas line with a small flame, a big industrial cooling fan. Each labelled only by colour glow: water blue, electric yellow-white, orange-and-blue steam, fire orange, mint air.
```

**6.9 Interactables sheet** · 16:9 · Short prefix
```
Sheet of game interactable props on a dark grey background: a window barricade frame with five wooden planks; a glowing supply crate with a cyan light beam; a cyberware clinic booth with neon sign, screen and chair; a big lever power switch; a weapon upgrade machine with magenta coils; a weapon workbench with tools and a CRT; a pile of debris blocking a door with a price light.
```

---

## 7. The Wired (zombies)

Pale or bruised skin, sickly grey-green, cloth greys and browns, cyan circuit veins glowing under the skin, exposed chrome and copper cyber parts, glowing cyan or magenta fluid. Slightly large heads for headshot readability. Each type has a unique silhouette and colour accent.

**7.1 Husk (basic)** · 2:3 · Short prefix
```
A shambling zombie civilian infected by a neural virus, low-poly flat-shaded, slightly oversized head, pale bruised grey-green skin with glowing cyan circuit veins, torn office clothes in greys and browns, a cheap neck implant sparking, empty glowing eyes, arms reaching forward. Full body, three-quarter view, plain dark grey background.
```

**7.2 Husk variants sheet** · 16:9 · Short prefix
```
Lineup of five zombie civilian variants on a dark grey background, same body type, different clothes: a food vendor apron, a security guard vest, a business suit, a hoodie with headphones, a maintenance jumpsuit. All with pale skin, cyan circuit veins and small visible implants. Walking, jogging and running poses.
```

**7.3 Scuttler** · 3:2 · Short prefix
```
A low, fast quadruped zombie: a human torso carried on four spindly chrome cyber limbs like a spider, head low to the ground, exposed copper wiring, glowing cyan joints, magenta optic. Pack hunter, small and twitchy. Plain dark grey background, three-quarter view.
```

**7.4 Plated Husk** · 2:3 · Short prefix
```
An armoured zombie wearing improvised armour plates bolted to its body: a dented helmet, a chest plate and arm plates made of scrap riot-gear panels, warm amber warning stripes, pale skin and cyan veins visible between the plates. Heavier, slower stance. Full body, dark grey background.
```

**7.5 Capacitor** · 2:3 · Short prefix
```
A slow, swollen, tanky zombie bloated with stored electricity: glowing electric yellow-white coils and battery cells bulging through its skin, small arcs crackling between them, heavy lumbering pose, cyan veins, sparks dripping like sweat. Looks ready to burst. Full body, dark grey background.
```

**7.6 Glitcher** · 2:3 · Short prefix
```
A rare elite zombie that flickers in neon static: its body breaks into displaced slices and afterimages in magenta and cyan, like a corrupted video signal, mid-blink, sharp angular pose, glowing optics, chrome skull plate. Full body, dark grey background.
```

**7.7 Horde scene** · 16:9 · Full prefix
```
First-person view down a rainy neon market alley as a horde of low-poly zombies rushes forward: shambling civilians with cyan circuit veins, a spider-limbed quadruped scuttling along the wall, an armoured zombie with scrap plates, a swollen electrified one crackling at the back. A barricaded window with planks being torn off in the foreground.
```

### 7.8 Dismemberment and damage states (stylised)

Keep these stylised: flat colour blocks, glowing cyan or magenta fluid, sparking wires. Not realistic.

**7.8a Damage-state sheet** · 16:9 · Short prefix
```
Game design damage-state sheet of one low-poly zombie on a dark grey background, five versions side by side: intact; missing one forearm with a flat stump cap showing chrome bone and sparking copper wires; missing both arms; crawling with legs gone, dragging itself; head with the crown chunk missing revealing glowing cyan circuitry. Stylised, flat colour blocks, glowing cyan fluid instead of blood, comic-book not realistic.
```

**7.8b Head damage stages** · 16:9 · Short prefix
```
Three stages of a low-poly zombie head on a dark grey background: intact; cracked with glowing cyan seams; chunked with the jaw missing and crown broken open showing chrome and circuitry. Stylised flat colours, glowing fluid, not realistic.
```

**7.8c Elemental wound looks** · 16:9 · Short prefix
```
Five versions of the same low-poly zombie on a dark grey background showing elemental effects: charred dark with orange embers (fire); frosted with ice shards and brittle cracks (frost); glossy wet shine with dripping water (soak); sparking electric arcs from exposed cyber parts (electric); armour plates eaten by bubbling green corrosion (corrosive). Stylised and readable.
```

**7.8d Gore chunk library** · 16:9 · Short prefix
```
Game asset sheet of stylised low-poly severed zombie parts on a dark grey background: arm, forearm, leg, foot, three head chunks, torso chunk, armour plate, small shards. Each one shown twice: a flesh-coloured version and a chrome version. Very few polygons, flat colours, glowing cyan edges, clean and readable, not gory.
```

---

## 8. Bosses

Big, readable silhouettes with obvious glowing weak points and big wind-up poses.

**8.1 The Klaxon** · 2:3 · Short prefix
```
Huge brute zombie boss, three times human height, hunched and massive, with a giant industrial siren horn grown into its chest glowing red as a weak point, scrap plating on its shoulders, cyan veins, mid-roar with a visible shockwave ring. Plain dark grey background, low angle.
```

**8.2 Brood Mother** · 3:4 · Short prefix
```
Grotesque boss: a bloated zombie on many chrome spider limbs carrying clusters of glowing cyan egg sacs on its back and sides, small spider-like zombies hatching from them, magenta optic cluster, cables trailing. Weak points: the glowing egg sacs. Dark grey background.
```

**8.3 The Lineman** · 2:3 · Short prefix
```
Lean, fast electrified zombie boss in a ragged utility lineman's outfit, climbing spikes on its boots, coils of live cable wrapped around its arms, leaving glowing electric yellow-white shock trails on the floor behind it, crouched sprinting pose, crackling arcs. Dark grey background.
```

**8.4 Twin Sentinels** · 16:9 · Short prefix
```
Two tall matching security-robot-like zombie bosses in ex-corporate guard armour, one with cyan accents and one with magenta, linked by a shared glowing energy beam between them that forms a shield, mirrored poses, angular retro helmets with CRT visors. Dark grey background.
```

**8.5 The Metronome** · 2:3 · Short prefix
```
Tall, thin, unsettling boss with a giant swinging pendulum blade on its back like a metronome arm, a chest of glowing segmented LED bars pulsing to a beat, precise mechanical poses, concentric beat-pulse rings on the floor around it. Dark grey background.
```

**8.6 The Ghost Choir (final boss)** · 16:9 · Full prefix
```
Final boss in a dark broadcast chamber: a towering mass of fused zombies whose faces are all singing, wrapped in cables and CRT screens, a halo of glitching cyan and magenta static, fragments of earlier bosses (a siren horn, egg sacs, live cables, a pendulum) woven into its body. Epic, eerie, low-poly diorama.
```

**8.7 Boss arena** · 16:9 · Full prefix
```
Circular boss arena on a rooftop at night in heavy rain, a scarred floor, ring of dead billboards, glowing cyan floor lines, a giant shadowy silhouette emerging from steam at the far side. The player's view is in the foreground with a pistol raised.
```

---

## 9. Weapons and attachments

Grounded firearm archetypes with chunky 1980s sci-fi silhouettes, CRT ammo counters and exposed cabling. Original designs only: no real brands or licensed guns. Use side profile on dark grey so they can feed the Blender weapon kits.

**Weapon template** · 3:2 · Short prefix
```
Side profile of a [WEAPON] on a plain dark grey background, chunky retro-futuristic 1980s sci-fi design, angular polymer and gunmetal body with a retro cream plastic accent panel, a small CRT ammo counter glowing cyan, an exposed cable loop, a rail on top for optics. Original design, unbranded, no text.
```

Replace `[WEAPON]` with one of these:

| Weapon | Fill-in |
|---|---|
| Tally 9 | `compact semi-automatic pistol, boxy slide, chunky grip` |
| Breaker | `pump-action shotgun, thick barrel shroud, oversized pump grip` |
| Hornet | `compact submachine gun, high-capacity side magazine, yellow-and-black stripe accents` |
| Longhaul | `bolt-action sniper rifle, long fluted barrel, big bolt handle, skeleton stock` |
| Meridian Carbine | `three-round burst carbine, sleek angular handguard` |
| Grinder | `light machine gun with a big box magazine, carry handle, heat-sink fins` |
| Hammerfall | `heavy revolver, oversized cylinder, long barrel with vents` |
| Flux Launcher | `chunky single-shot explosive launcher, wide tube, glowing magenta warning lights` |

**9.1 Static Lance (wonder weapon)** · 3:2 · Short prefix
```
Side profile of an improvised chain-lightning weapon built from salvaged substation parts: a ceramic insulator stack, copper coils, a cracked CRT gauge, taped cables and a transformer core, with electric yellow-white arcs jumping between prongs at the front. Hand-made, dangerous, glowing. Dark grey background.
```

**9.2 Overclocked version** · 3:2 · Short prefix
```
Side profile of a compact submachine gun after an overclock upgrade: neon magenta emissive trim along every edge, glowing vents, upgraded heat sinks, faint energy haze. Same chunky retro-futuristic design. Dark grey background.
```

**9.3 Attachments sheet** · 16:9 · Short prefix
```
Game asset sheet of universal gun attachments on a dark grey background, arranged in rows: optics (iron sights, small pinhole reflex sight, holographic sight with a lantern-shaped frame, 2.5x scope, 6x scope with hexagonal lens); muzzles (flash hider, compensator, long suppressor, shotgun choke); grips (angled, vertical), bipod, flashlight; magazines (fast, extended, drum, two magazines taped together); stocks (none, light, heavy). Chunky retro-futuristic style, gunmetal and polymer.
```

**9.4 Camo swatches** · 16:9 · Short prefix
```
Six low-poly pistols on a dark grey background, each with a different flat procedural camo pattern: stripes, tiger, digital blocks, hexagon grid, circuit traces, topographic contour lines. The circuit camo glows cyan. Clean, readable patterns on flat-shaded surfaces.
```

**9.5 First-person view** · 16:9 · Full prefix
```
First-person shooter view: chrome cyberware hands holding a chunky retro-futuristic pistol with a glowing CRT ammo counter, aiming down a rainy neon market walkway, zombies in the distance. Hands show knuckle coils and visible implant seams.
```

---

## 10. Cyberware

Implants are visible: arms and hands change shape, chrome finishes, a recolourable neon trim.

**10.1 Courier, the player character** · 2:3 · Short prefix
```
Original player character: a freelance courier in a long weatherproof coat with a high collar, visible chrome cyberware on both forearms and hands, glowing optic implants, a utility harness, a small backpack with an antenna, standing ready with a pistol. Full body, three-quarter view, dark grey background. Practical, lonely, determined.
```

**10.2 Body slots diagram** · 3:4 · Short prefix
```
Front-facing human body silhouette diagram for an implant menu, cyan wireframe on dark background, nine glowing hotspot circles at the eyes, brain, hands, arms, legs, skeleton, skin, heart, and three on the back of the head. Retro CRT scanlines, segmented LED bars. No text.
```

**10.3 Arm and hand implants sheet** · 16:9 · Short prefix
```
Game asset sheet of first-person cyberware arm and hand parts on a dark grey background: forearm blades that extend from slots in the arm; heavy hydraulic piston forearms; knuckle-mounted electric coils with arcs; fast servo-motor finger joints; a palm-mounted small grenade launcher port. Chrome with a recolourable neon trim line.
```

**10.4 Leg, frame and skin implants sheet** · 16:9 · Short prefix
```
Game asset sheet of cyberware body parts on a dark grey background: spring-loaded leg struts; gyroscopic stabiliser rings at the knees; heavy boots with shockwave emitters; a spine frame with an extra weapon holster; a weighted ballast frame; subdermal armour plating panels; heat-sink fins on the shoulders; insulated rubbery skin patches. Chrome, matte black and neon trim.
```

**10.5 Implant icons** · 1:1 · Short prefix
```
Grid of 12 square game icons for cyberware implants, each a single low-poly object rendered orthographic on a dark rounded tile with a cyan rim: optic lens, scope eye, brain chip, hourglass chip, servo hand, electric knuckle, forearm blade, piston arm, spring leg, shock boot, armour plate, mechanical heart. Consistent lighting, no text.
```

**10.6 Hack programs icons** · 1:1 · Short prefix
```
Grid of 8 square icons for hacking programs, flat glowing pictograms on dark tiles with retro CRT scanlines: radar ping, lightning bolt, snowflake, flame, feedback spike, decoy beacon, padlock on a barricade, radial pulse. Cyan, violet and magenta. No text.
```

**10.7 Static meter states** · 16:9 · Full prefix
```
Four first-person screen moments side by side showing a cyber-implant overload getting worse: clean and calm; light HUD glitch with faint scanlines; heavy magenta and cyan static, ghostly whispering shapes at the screen edges; full red-out stagger with the screen tearing. Same rainy market view in each.
```

---

## 11. UI and HUD

Mockups for mood only; the real UI is built in Godot. Ask for "no readable text" and add text later.

**11.1 In-game HUD** · 16:9 · Full prefix
```
First-person shooter HUD mockup over a rainy neon market scene: bottom-left a big segmented red LED round counter, bottom-right a glowing points counter and ammo counter, three small cyberware ability icons with a charge bar, a thin static meter, a minimal dot crosshair, a hit marker. Retro CRT style, clean and sparse, no readable words.
```

**11.2 Gunsmith screen** · 16:9 · Short prefix
```
Weapon customisation menu mockup: a low-poly pistol on a rotating stand in the middle, attachment slots arranged around it with thin cyan lines, plus and minus stat bars, a budget meter, CRT scanlines and a gunmetal frame. No readable text.
```

**11.3 Cyberware clinic screen** · 16:9 · Short prefix
```
Implant loadout menu mockup: a glowing cyan body silhouette with slot hotspots, a capacity bar, a static risk meter in magenta, implant cards with icons, retro-futuristic CRT panels with segmented LED readouts. No readable text.
```

**11.4 Skill tree** · 16:9 · Short prefix
```
Skill tree menu mockup: glowing nodes connected by circuit-trace lines across several branches on a dark CRT screen, some nodes lit cyan, some dim, a few magenta keystone nodes. No readable text.
```

**11.5 Main menu** · 16:9 · Full prefix
```
Main menu mockup: a rainy rooftop view of the hub with the aerial vehicle waiting on the pad, a vertical list of chunky menu buttons on the left drawn as glowing CRT panels, big empty space at the top for the title. No readable text.
```

**11.6 Calling cards** · 3:1 · Short prefix
```
Three wide calling-card banners in a low-poly neon style: a zombie silhouette in a crosshair, a broken siren horn glowing red, a neon cat on a ledge in the rain. Dark backgrounds, strong composition, no text.
```

---

## 12. Logo and title treatment (optional)

Image AIs are weak at lettering. Use these for *direction*, then finish the type by hand or in a vector tool.

**12.1 Title treatment** · 16:9
```
Game title logo concept reading "DEADWIRE", chunky angular retro 1980s sci-fi lettering, chrome with a neon cyan inner glow, a frayed electric cable cutting through the letters with a spark, smaller "2088" underneath in segmented LED digits, on a black background. Clean, centred.
```

**12.2 Icon mark** · 1:1
```
Simple game icon mark: a cut electrical cable whose two ends spark in cyan and magenta, forming a stylised letter D, flat low-poly facets, on black. Bold and readable at small size.
```

---

## 13. Turnaround and model-sheet add-on

Paste after any character, enemy, boss, weapon or prop prompt once you like its design. Use 3:1 or 16:9.

```
Character turnaround model sheet: the same design shown in front view, side view, back view and three-quarter view, in a neutral standing pose, evenly spaced on a plain dark grey background, orthographic camera, even lighting, consistent proportions, no text.
```

For weapons:

```
Weapon model sheet: the same design in left side, right side, top and front views, evenly spaced on a plain dark grey background, orthographic, even lighting, no text.
```

---

## 14. Quick checklist

- [ ] Style prefix pasted first
- [ ] Negative prompt in place
- [ ] Aspect ratio set
- [ ] No borrowed setting names, game titles or living artists in the prompt
- [ ] Signs asked for as blank or abstract glyphs
- [ ] Best result saved as the style reference for the next prompt in that category

---

# Part 2: Technical asset specification

How concept art turns into Blender-built, Godot-ready assets. Everything marked **(from docs)** is taken from `docs/ART_PIPELINE.md` or `docs/TECHNICAL_ARCHITECTURE.md`, which win if they disagree with this file. Everything marked **(proposed)** is a starting value this pack suggests because the docs don't set one yet; confirm or change it before the Blender scripts rely on it.

## 15. Polygon budgets by asset category (from docs)

| Asset | LOD0 | LOD1 | LOD2 |
|---|---|---|---|
| Enemy (Husk, Scuttler, Plated Husk, Capacitor, Glitcher) | ≤ 1,500 tris | ≤ 600 | ≤ 200 |
| Boss | ≤ 6,000 | ≤ 2,000 | none |
| Player full body | ≤ 2,500 | ≤ 1,000 | none |
| First-person arms | ≤ 2,000 (≤ 3,000 fully kitted with cyberware) | none | none |
| Weapon viewmodel, base | ≤ 1,800 (≤ 3,500 fully kitted) | none | none |
| Weapon world/wall model | ≤ 600 | none | none |
| Weapon attachment | ≤ 400 (optics ≤ 600) | none | none |
| Cyberware part (arms/hands) | ≤ 300 each | none | none |
| Large prop (machine, generator) | ≤ 1,200 | ≤ 400 | none |
| Small prop | ≤ 300 | none | none |
| Modular wall/floor piece | ≤ 200 | none | none |
| Hub NPC (civilian or shopkeeper) | ≤ 1,200 | enemy-style LODs | |
| Rooftop aerial vehicle | ≤ 5,000 | none | none |
| Gore chunk | ≤ 150 each | none | none |

**Concept-art tie-in:** when you ask the image AI for an asset, add the budget in words ("around 1,500 triangles, PS2-era polygon count") so the design doesn't depend on detail the model can't carry.

## 16. Standard proportions and real-world dimensions

Scale rule **(from docs)**: 1 Blender unit = 1 metre, characters about 1.8 m tall, Godot is Y-up and models face −Z (forward). In Blender, models face +Y, which exports to −Z.

| Subject | Height / size | Notes |
|---|---|---|
| Courier (player) and adult civilians | 1.8 m (proposed range 1.6–1.9 m for variety) | Chunky hands, slightly large head |
| Husk and Plated Husk | 1.7–1.8 m; hunched stance reads shorter | Head about 1/5 of height for headshot readability **(from docs: large heads on enemies)** |
| Scuttler | about 0.7 m tall, about 1.4 m long **(proposed)** | Low quadruped |
| Capacitor | about 2.1 m, wide **(proposed)** | Swollen torso |
| Glitcher | 1.8 m | |
| Bosses | 3–4 m for brutes; Twin Sentinels about 2.8 m each **(proposed)** | Keep weak points large and visible |
| Door | 1.0 m wide by 2.2 m high **(proposed; fits the 2 m grid as a 2 m opening with frame)** | |
| Barricaded window opening | 2 m wide by 1.2 m high, sill at 0.9 m **(proposed)** | Needs room for 5 planks |
| Mantle ledge / vault block | low 0.9 m, high 1.6 m **(proposed)** | Tune with `MovementConfig` |
| Weapon length | pistol about 0.2 m, SMG about 0.5 m, shotgun/carbine about 0.9 m, bolt rifle about 1.2 m, LMG about 1.0 m **(proposed)** | Chunky retro silhouette, slightly oversized for readability |

Character proportions for turnarounds **(proposed)**: about 6.5 heads tall for civilians and the Courier; about 5.5 heads for enemies, with the head enlarged about 15%; hands about 20% oversized.

Origins **(from docs)**: characters at feet centre, props at base centre, weapons at grip point, modular pieces at a grid corner.

## 17. Modular environment grid

- **Grid: 2 m** for all modular kit pieces **(from docs)**: floor, wall, wall-with-window, doorway, stairs, pillar, ledges, vault blocks.
- Origin at a grid corner; pieces snap edge to edge with no gaps.
- **Proposed sub-sizes:** wall height 4 m (two grid cells) for market floors, 6 m for the Noodle Atrium; floor thickness 0.2 m; stair rise 0.25 m, run 0.3 m; walkway width 2 m minimum, 4 m for main routes; skybridge 4 m wide.
- Hub (the Aerie) uses the same grid so shop interiors and the concourse snap together.
- Large set pieces (aerial vehicle, atrium roof, boss arenas) can break the grid but must have their origin and doorways on grid points.
- Keep collision as simple `-colonly` boxes, not render meshes **(from docs)**.

**Orthographic prompt for kit pieces:**
```
Orthographic front, side and top views of a modular low-poly wall segment for a neon night market, flat-shaded, exactly 2 by 4 metre proportions, with a barricadable window opening, on a plain dark grey background with a faint square grid, even lighting, no text.
```

## 18. Materials and colour values

**Material setup (from docs):** one shared palette texture (256×256 PNG of swatches, no painted textures), one `mat_palette` material for about 90% of assets, roughness 0.8–1.0, metallic 0 except weapon parts, flat shading. Variants: `mat_palette_emissive` (neon, lights, circuit veins), `mat_palette_overclock`, `mat_dissolve`, and the weapon camo shader.

**Colour values (proposed).** The docs name the swatches but give no hex codes, so these are a starting point for `tools/blender/lib/palette.py`. Emissive swatches should be authored as sRGB base colour plus an emissive energy value; the energy numbers are for Godot's `StandardMaterial3D` emission multiplier.

| Row | Swatch | Hex | Emissive energy |
|---|---|---|---|
| Environment dark | Near-black blue | `#0A0D1A` | 0 |
| | Wet asphalt | `#1B1F2B` | 0 |
| | Steel | `#4A5262` | 0 |
| | Concrete | `#6B6F78` | 0 |
| | Rust | `#7A4A32` | 0 |
| Environment warm | Sodium amber | `#FFA630` | 1.5 for lamps, 0 for surfaces |
| | Lamp yellow | `#FFD966` | 2.0 for lamps |
| | Brick | `#8A4B3C` | 0 |
| | Paper cream | `#E8DCC0` | 0 |
| Neon (emissive) | Magenta | `#FF2BD6` | 3.0 |
| | Cyan | `#18E6FF` | 3.0 |
| | Violet | `#8A4DFF` | 2.5 |
| | Sign red | `#FF2D3F` | 2.5 |
| | White-hot | `#F4FBFF` | 4.0 |
| The Wired | Pale skin | `#C9C2B8` | 0 |
| | Bruised skin | `#7C6A80` | 0 |
| | Sickly grey-green | `#7E8F7A` | 0 |
| | Cloth greys / browns | `#4B4F57` / `#5B4636` | 0 |
| | Bone | `#D8D2BE` | 0 |
| | Circuit-vein cyan | `#18E6FF` | 2.5 |
| | Fluid cyan / magenta | `#18E6FF` / `#FF2BD6` | 2.0 |
| Exposed cyber parts | Chrome | `#C8D2DC` | 0 (metallic row) |
| | Dark steel | `#2E3440` | 0 |
| | Wire copper | `#C46A2B` | 0 |
| | Spark yellow | `#FFF27A` | 3.5 |
| Elements (VFX, emissive) | Fire orange | `#FF7A1A` | 3.0 |
| | Water blue | `#2F8CFF` | 2.5 |
| | Earth ochre | `#C9902B` | 2.0 |
| | Electric yellow-white | `#FFF7B0` | 4.0 |
| | Air mint | `#7DFFC8` | 2.5 |
| Weapons | Gunmetal | `#3A4048` | 0 |
| | Worn steel | `#8A929C` | 0 |
| | Polymer black | `#14161B` | 0 |
| | Brass | `#B88A3A` | 0 |
| | Retro cream plastic | `#D9CFB4` | 0 |
| UI / markers | White | `#FFFFFF` | 0 |
| | Warning red | `#FF3B30` | 2.0 |
| | Interact cyan | `#18E6FF` | 2.5 |

**Colour rules (proposed):**
- Keep neon coverage under about 10% of a frame so the dark background lets bloom read.
- Element colours must stay distinct from enemy accent colours at a glance; test in greyscale and with a colour-blind simulator (the design doc requires colour-blind safe threat accents).
- Warm amber for safe interiors and shops; cold blue-black for exteriors; magenta and cyan for signage.

**Prompt tip:** paste the hex codes into a prompt only if your image tool respects them; otherwise use the palette words in §1 and correct colours in an image editor afterwards.

## 19. First-person versus world-model weapon geometry

Two versions of every weapon, built from the same script **(from docs)**.

| | First-person viewmodel | World / wall model |
|---|---|---|
| Used for | Player's hands view, Gunsmith preview | Wall-buy outline, dropped weapon, enemies/NPCs, third-person later |
| Budget | ≤ 1,800 base, ≤ 3,500 kitted | ≤ 600 |
| Detail | Full: ammo counter, rail, cables, sockets | Silhouette only; no interior or small cables |
| Sockets | `socket_optic`, `socket_muzzle`, `socket_barrel`, `socket_underbarrel`, `socket_mag`, `socket_stock`, plus `aim_point` on optics | Same names, so the assembler can build either |
| Rig | Weapon bone on the FP arm rig; animations authored with arms | Static, or attached to a hand bone |
| Origin | Grip point | Grip point |
| Camera | Rendered with its own FOV so it doesn't distort at FOV 70–110 **(proposed)** | Normal scene camera |

Rules: standard rail width on every weapon so optics fit anywhere; default parts are separate objects so they can be hidden when replaced; second UV channel for camos with a vertex-colour mask **(from docs)**.

**Prompt: viewmodel vs world model pair**
```
Two views of the same chunky retro-futuristic pistol on a dark grey background: on the left a detailed first-person viewmodel with a glowing CRT ammo counter, exposed cables and a top rail; on the right a simplified small silhouette-only version for display on a wall. Same shape, flat-shaded low-poly, orthographic side view, no text.
```

## 20. Orthographic reference sheets

For every model, make a sheet before building it. Orthographic means no perspective, so the front, side and top views line up and the Blender script can be matched to them.

**Checklist for any sheet:** plain dark grey background, even lighting, neutral pose (A-pose or T-pose for characters, so rigging works), views aligned on shared horizontal lines, no text, no shadows on the ground, same scale across views.

**Character sheet (enemy, NPC, boss)**
```
Orthographic character reference sheet of a low-poly zombie, flat-shaded, four views in a row aligned on the same ground line: front, left side, back, and top-down. A-pose with arms slightly out from the body, feet shoulder-width apart, neutral expression, evenly lit, plain dark grey background, a faint measurement grid in the background, no text.
```

**Dismemberment parts sheet**
```
Orthographic exploded view of a low-poly zombie body split into its separable parts, laid out in a body-shaped arrangement with small gaps: head with jaw and crown pieces, torso, upper arms, forearms, hands, thighs, shins, feet, and small flat stump caps for each joint showing chrome and copper wire ends. Flat colours, plain dark grey background, no text.
```

**Weapon sheet** (see §13) with optional: "show the socket positions as small coloured dots: optic, muzzle, barrel, underbarrel, magazine, stock".

**Prop sheet**
```
Orthographic reference sheet of a retro-futuristic [PROP], low-poly, flat-shaded: front, side, top and back views aligned, chunky 1980s hardware details, plain dark grey background, faint grid, no text.
```

**Environment kit sheet** (see §17).

Use the sheets as image references for the Blender build scripts, and save finished sheets alongside the script (suggested: `tools/blender/reference/<asset>/`).

## 21. Animation and rigging requirements (from docs)

**Rigs**
- **Humanoid rig** shared by Husk, Plated Husk, Capacitor and the player body: about 20 base bones (`root, hips, spine, chest, neck, head, upper_arm.L/R, forearm.L/R, hand.L/R, thigh.L/R, shin.L/R, foot.L/R`) plus dismemberment bones (`jaw`, `crown`, `plate_head`, `plate_chest`, `plate_arm.L/R`), up to about 28 bones. Bone names identical across characters so animations retarget.
- **Quadruped rig** for the Scuttler.
- **Bosses:** up to about 40 bones, weak points as separate mesh parts that can flash or break.
- **First-person arms:** their own rig with a weapon bone and sockets (`socket_forearm_L/R`, `socket_hand_L/R`, `socket_upper_arm_L/R`) for cyberware parts.
- **Enemy skinning:** one skinned mesh per enemy per LOD, rigid weights (each part 100% on its own bone), identical bone hierarchy at every LOD, a stump cap for every severable joint.
- Root motion off; animation speed scaled to simulation velocity.

**Animation names**
- Enemies: `idle`, `walk`, `jog`, `run`, `crawl`, `attack_a`, `attack_b`, `tear_plank`, `hit_react`, `death_a`, `death_b`.
- Weapons: `fire`, `reload`, `reload_empty`, `draw`, `holster`, `inspect`.
- Player and FP arms: `slide_enter`, `slide_loop`, `slide_exit`, `mantle_low`, `mantle_high`, `vault`, `dodge_l/r/f/b`, `ground_pound`, `tac_sprint`.
- Bosses: `telegraph_<attack>` with large, readable wind-ups.
- Cyberware parts: `extend`, `retract`, `pulse`.
- Aerial vehicle: idle hover, takeoff, landing.
- Hub NPCs: idle, walk, sit, talk gestures.

**Settings:** 30 FPS, loops on `idle`, `walk`, `jog`, `run` **(from docs)**. Keep poses strong and snappy; low-poly reads best with clear silhouettes.

**Concept-art tie-in:** ask for the poses the animation list needs, because they are what the model sheets must show.

**Prompt: pose sheet**
```
Pose sheet for a low-poly zombie on a dark grey background, six clear silhouette poses in a row: idle, shambling walk, running lunge, melee attack wind-up, tearing a plank off a window, crawling on the ground. Flat-shaded, strong readable silhouettes, orthographic side view, no text.
```

**Prompt: boss telegraph sheet**
```
Pose sheet for a giant low-poly boss on a dark grey background, three exaggerated wind-up poses before attacks: arms raised high for a slam, torso pulled back for a roar, crouched low for a charge. Weak points glow. Readable at a glance, flat-shaded, orthographic side view, no text.
```

## 22. Export checklist (from docs)

- [ ] Built by a `tools/blender/build_<asset>.py` script
- [ ] Within the poly budget in §15 (the export validates it)
- [ ] Palette swatches only, shared material
- [ ] Correct scale, origin and forward axis (faces +Y in Blender, which exports to −Z in Godot)
- [ ] LODs if required, animation names as in §21
- [ ] Preview PNG rendered and checked against the orthographic sheet
