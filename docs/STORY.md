# Story Draft — DEADWIRE

> **Status: first draft for Isaac to review (2026-12-11).** Built on what `GAME_DESIGN.md` (§2, §11, §15, §18, §24, §25) and `ROADMAP.md` already fix. Anything those docs do not say is marked **(assumption)** and is free to change. The docs use the borrowed setting names for readability (`CLAUDE.md` §10); in-game strings use the `{key}` placeholders from `data/localization/setting_names.json`, as in the samples in §9.

## 1. What is already canon (not changed here)

- **2088. Night City**, a mile-high corporate tower-city, the last bright place on a flooded coast.
- **Biotechnica** sells neural-tissue treatments to implant owners and leaked **Strain G**, a neural virus that spreads through networked implants and public screens.
- The infected are **the Wired**. Their transmission is the **Ghost Signal**, a whispering static they hear and broadcast. Heavy chrome makes it louder in your head (the Static meter, §9.4).
- Infected districts are sealed behind shutters.
- **The Blackwall** (added 2026-12-11, borrowed name, key `wall`): the network quarantine around the sealed districts. Its role in DEADWIRE is defined in §3.
- The player is a **Courier**, a freelance runner working out of **the Aerie** at the top of **Spire One**, flying out on the **Zetatech AV**.
- Named hub NPCs: a gruff gun dealer (Hardline Arms), **Doc Kessel** (the Ripperdoc), a hooded data broker (Quickhack Vendor), the AV pilot, food vendors.
- Five maps in order (Lantern Row, Cold Aisle, Helipad 9, Undertow, The Glasshouse), each revealing more of Biotechnica's cover-up. The Glasshouse is the origin, with **Patient Zero** and **two endings**.
- Lantern Row main quest: three data shards → re-aim the uplink dish → broadcast a counter-signal → defend the antenna → **the Ghost Choir** → an ending. Side quests include the **Static Lance**, a robot dog statue and the sysadmin's log fragments.
- Dialogue is short, skippable text with voice-style bleeps. Tone: neon-noir, lonely, dark humour, pulpy.

## 2. Premise (one paragraph)

Biotechnica built Strain G to stop implant rejection: a living tissue graft that tunes a patient's nerves to their chrome, kept up to date over the network like any other firmware. To tune everyone the same way, it copied one healthy reference brain. When the update went wrong, it stopped tuning nerves to chrome and started tuning people to the reference. The update spread through every networked implant and every public screen showing Biotechnica's ads. People who caught it became the Wired, all humming the same pattern: the Ghost Signal. Biotechnica sealed the districts, called it a "grid fault", and moved its executives out. Nobody is coming. But data, salvage and people are still worth something behind the shutters, and Couriers go where nobody else will. You are one of them. **(assumption: the mechanism and the "reference brain")**

## 3. Backstory of the outbreak (assumption)

| When | What happened |
|---|---|
| 2084 | Biotechnica launches **Graftline**, a subscription tissue therapy that ends implant rejection. Huge hit; most of Night City's chrome owners sign up. |
| 2086 | To push the therapy further, the research division maps one volunteer's whole nervous system as a "reference pattern". The volunteer is **Ada Quill**, a terminally ill Biotechnica neurologist. The project is called **Strain G** (G for *graft*). |
| 2087 | Ada dies. Her pattern lives on in the servers. Strain G is quietly pushed to Graftline users as a routine update. |
| Early 2088 | The update starts copying Ada's pattern into its hosts, not just their nerves. Hosts go quiet, then violent, then start to *hum*. The pattern rides out through implants and through the ad screens, which Biotechnica had used for update handshakes. |
| The Shutter Night | Biotechnica triggers the **Shutter Protocol**: blast shutters seal off whole districts. Official story: a power grid failure. Executives fly out from Helipad 9. |
| The same night | Biotechnica raises **the Blackwall**: a quarantine firewall that cuts every sealed district off from the city network so the Ghost Signal can't travel by wire. Nothing digital crosses it, in or out. |
| Now | The city survives district by district. Spire One runs on its own grid and kept its shutters open at the top, so the Aerie became a refuge and a staging post for Couriers. |

**The Blackwall and why Couriers exist (assumption):** the shutters stop bodies; the Blackwall stops data. Every file, log and bank record inside a sealed district is cut off, so the only way to move data out is to carry it by hand on air-gapped chrome. That is the Courier trade. The Blackwall also leaks: the Ghost Signal seeps through it as noise, and it is getting louder every month. Whoever controls the Blackwall controls what the city is allowed to know, which is what the endings (§7) are about. Only the name is borrowed; this role is original to DEADWIRE.

**Why the Courier doesn't turn (assumption, ties into the title):** Couriers run *dead-wired* chrome: implants on a closed, air-gapped bus with no network port. Strain G can't get in, it can only leak in as noise. That noise is the Static meter. Heavier chrome means more surface for the leak, which is why Static rises with installed load. In-match Ripperdoc installs are dead-wired too: the clinics flash them offline before fitting.

**How it spreads to people without implants (assumption):** a bite or the Wired's glowing fluid carries the graft tissue, and the tissue grows its own receiver. That is why Husks are ordinary people, not just the chromed.

## 4. The protagonist

- **The Courier**: silent, no fixed name, gender or face in first-person. NPCs call them "Courier" or use the player name from the profile. Personality comes through what they *do* (which contracts, which ending). **(assumption)**
- Their trail marks, **chalk code** (scratched glyphs Couriers leave for each other), are the in-world form of the Easter egg hint glyphs (§18 "every step has an in-world hint") and what the **Sniffer Daemon** and the Seeker branch make glow. **(assumption)**
- Every flatline ends the run, not the career: the pilot winches the Courier out by their harness line, and Doc Kessel puts them back together. It's a running joke, not a plot point ("That's the ninth time. I'm naming the next one."). **(assumption)**

## 5. Characters

All names except Doc Kessel are proposals. **(assumption)**

| Character | Where | Who they are | Secret or arc |
|---|---|---|---|
| **Doc Kessel** | The Ripperdoc | Thin, tired, magnifying eye implants, stained coat. Fits your chrome and talks to it like it's a patient. | Ran a Graftline clinic for Biotechnica. Installed the update in hundreds of people. Admits it in Act II and asks you to finish what he can't. |
| **Otto Brask** | Hardline Arms | Gruff gun dealer with one heavy cyber arm. Thinks every problem is a calibre problem. | Lost his shop and his brother when Lantern Row sealed. Softens over the acts; his last line after the ending is the warmest in the game. |
| **Moth** | Quickhack Vendor | Hooded data broker, face hidden except glowing optics. Sells hacks, buys secrets. Never answers a question with a statement. | Wants the Biotechnica data for leverage, not justice. Pushes for the "Clean Room" ending (§7). |
| **Juno Raye** | Landing Pad | AV pilot in a padded jacket and headset. Dry, fast talker, keeps the AV flying with tape. Gives the mission briefings. | Her old AV went down on Helipad 9 the night the execs left; her co-pilot didn't come back. Act III is her story. |
| **Sunny Okoro** and **Pip** | Food court | Noodle cook and the pastry vendor. Comic relief, rumours, food-buff flavour. | Sunny keeps a wall of photos of regulars who never came back. One of them is a sysadmin. |
| **Teodora "Teddy" Vance** | Lantern Row (logs) | Substation sysadmin who stayed behind when the shutters fell. | Wrote the counter-signal and designed the Static Lance before she turned. Her log fragments are the side quest. |
| **Wick** | Everywhere (chalk code) | The Courier who ran Lantern Row before you. Never came back. | Turned. Wick is the hidden seventh Gauntlet boss (§8). |
| **Ada Quill** | Every map (fragments) | The reference brain. Heard only as fragments inside the Ghost Signal. | Patient Zero. Not a villain: she never agreed to be copied, and some fragments sound like she wants it to stop. |
| **Biotechnica** | Off-screen | The corporation. Seen through memos, ads, recorded board calls and a recorded spokesperson. | No on-screen executive villain; the horror is a committee making reasonable-sounding choices. It runs the Blackwall from the Glasshouse. |

## 6. Act structure (one act per map)

The story is the **optional** layer. Maps unlock by play (§25.2), not by story. Each act is told through hub dialogue that changes after a map unlocks, lore notes and terminals on the map, and the map's main quest. A player who ignores all of it still has the full game.

| Act | Map | Contract (why you go) | What you learn | Main quest and boss | End beat |
|---|---|---|---|---|---|
| **Prologue** | The Aerie | First-time flow (§24.7): arrival on the roof, Kessel's gift implant, Juno flies you out. | The city, the shutters, the Wired. | — | "Bring something back worth the fuel." |
| **I. Something on the Wire** | Lantern Row | Salvage contract in a sealed night market. Teddy's substation still pings the Aerie every night, a signal that somehow slips through the Blackwall. | The Wired *broadcast*. The signal has a structure, it can be answered. | Three data shards → re-aim the uplink dish → Teddy's counter-signal → defend the antenna → **the Ghost Choir**. | The Choir breaks. For one night Lantern Row goes quiet, and inside the dying static one clear voice says a name: "Ada." |
| **II. Cold Storage** | Cold Aisle | Moth wants Biotechnica's off-site Graftline records from a freezing server farm. | Graftline, Strain G, the reference pattern. Kessel's clinic is in the patient logs. | "Restore the last backup" → **The Archivist** (a records custodian fused into the racks, still filing). | Kessel's confession in the hub. |
| **III. Last Flight Out** | Helipad 9 | Juno asks you to find her old AV and its flight recorder. | The executive evacuation on Shutter Night, and the order to leave the districts sealed. | "Bring the Zetatech AV home" → **The Windlass** (a cargo-winch operator dragging cables through the storm). | Juno's old AV flies again; she hangs her co-pilot's headset in the cockpit. |
| **IV. Low Tide** | Undertow | Sunny's regulars are down there. Moth wants the relay maps. | Biotechnica flushed infected patients and tissue stock into the undercity. The signal routes through a buried relay that feeds every public screen, and the Blackwall has a hole there that Biotechnica left open on purpose. | "Drain the Cistern" → **The Siphon** (a pump-station Wired that drinks the floodwater and the signal). | The relay map points up: to the Glasshouse. |
| **V. Origin** | The Glasshouse | Everyone's contract at once: Kessel wants it ended, Moth wants the data, Juno wants the people who left her. | Ada Quill, the Origin Vault, the full truth. | "Purge Strain G" → **Patient Zero** (Ada's pattern given a body). | The choice (§7). |

Every map also keeps the §25.3 rule: logs, tapes and terminals reveal more of the cover-up in order, so a later map can reference an earlier one but never needs it.

## 7. The two endings (assumption)

The "purge Strain G" quest ends in the Origin Vault with Ada's pattern and two ways to kill it. Both purge Strain G and both end the outbreak. They differ in **who tells the story**.

| | **Dead Air** | **Clean Room** |
|---|---|---|
| What you do | Drop the Blackwall and broadcast the purge on every screen in Night City, along with every log you found. | Hand the purge key to Biotechnica's board through Moth, in exchange for evacuations and a quiet cure. The Blackwall stays up. |
| Result | Strain G dies, and the Wired drop where they stand. Every networked implant in the city crashes for a night, the lights go out, and the truth is everywhere. | Strain G is patched out quietly. The lights stay on. Biotechnica survives, rebrands and calls it a heroic recovery. |
| Ada | Her last fragment thanks you for letting everyone hear her. | Her pattern is archived, not deleted. A hidden line hints she is still in there. |
| Hub after | A night without neon: candles and lanterns on the Concourse, Brask's warm last line. | A new sponsor sign over the Concourse, cleaner hub, Moth smiling. |
| Reward | Its own calling card and camo | Its own calling card and camo |

**After the ending: the Blackwall branch.** Every boss you kill leaves a **Signal Core**, a knot of the Ghost Signal. With all ten cores, Moth can compile something nobody has had before: a key that lets dead-wired chrome run the Blackwall's own code. Kessel fits it, and grumbles that it's the only good thing Biotechnica ever made. Gameplay: a sixth skill branch with its own element, implants and quickhacks (`GAME_DESIGN.md` §19.5). In "Dead Air" you are running the code of a wall you tore down; in "Clean Room" you are running a copy of the wall still standing. Same branch, different flavour lines. **(assumption)**

Both endings can be replayed. The hub shows the most recent one (stored as an unlock id in the profile, cosmetic only). Neither ending removes chrome, progression or modes; the game continues as before.

## 8. How the modes and Easter eggs fit (assumption)

**Modes are contract types** offered at the AV console, so they need no plot gating:

| Mode | In-world framing |
|---|---|
| **Survival** | A **hold contract**: a relay scrapes data while you hold the district. Every round you survive is more data on the wire. It ends when you flatline and Juno winches you out. |
| **Static Run** | A **deep run** for Moth: ride the district while the Shutter Protocol cycles the shutters (the per-run layout shuffle). You carry what you salvage on the way (Salvage cards). The round 20 finale is whatever is waiting at the core. |
| **Gauntlet** | **Bounties** on the named Wired, posted on the Contracts board and paid by Brask. Each boss has a one-line lore card on the bounty. |

**Launch Gauntlet bosses, one line each:**
- **The Klaxon**: the night market's warden, who wired the evacuation siren into his own chest.
- **Brood Mother**: a Biotechnica tissue-farm unit that kept growing after the staff left; the Scuttlers are its batches.
- **The Lineman**: Teddy's substation partner, still walking his route along the live cables.
- **Twin Sentinels**: a pair of Biotechnica guards ordered to hold a door "until relieved". Nobody came.
- **The Metronome**: a pacing tech from the market's music hall who still keeps time for the Choir.
- **The Ghost Choir**: everyone in Lantern Row who heard the signal longest, fused in the broadcast chamber under the antenna.

**Hidden seventh boss: Wick, "The Last Courier"**: the Courier who ran Lantern Row before you. Chalk code across all six arenas leads to the unlock (exact secret condition is a gameplay decision for M7). It mirrors the player: same movement set, uses implants. Reward: Wick's calling card and a Courier trail.

**Static Run anomalies** (§18 "mode-aware"): short seeded events where Ada's memories bleed into the map, for example a stall flickering back to its pre-outbreak state with a ghost crowd, or every screen showing the same hospital window for 20 seconds. Finding all of them fills a lore entry.

**Easter egg tiers on Lantern Row, with story hooks:**
- **Small secrets:** the broken jukebox plays a song Teddy queued the night the shutters fell. The neon cat figurines belong to a cat café whose owner left one note per cat.
- **Side quests:** Teddy's log fragments tell Act I from inside. The Static Lance is built from Teddy's sketches. The robot dog statue, **Biscuit**, is the market's good-luck mascot; feeding it a fuse wakes its old service routine (the free install).
- **Main quest:** Teddy's counter-signal; the Choir; the name "Ada".

The **hub secrets** (§24.5) pick up the story too: NPC reactions to completed quests carry the act beats, and the trophy wall fills one map per act.

## 9. Sample text (in-game strings)

Short, skippable, one or two lines per bleep box. Placeholders are filled from `setting_names.json`.

**Prologue, Landing Pad (Juno Raye):**
> Welcome to the top of {city}. Everything below the cloud line is somebody else's problem. Tonight it's yours.

**Doc Kessel, first visit:**
> Sit. This one's dead-wired: no port, no handshake, no update. If you start hearing singing, that's the Static talking, not you. Come back before it gets the chorus right.

**Doc Kessel, after Act II:**
> I ran a Graftline clinic for {corp}. Four hundred and twelve patients. I pushed the update myself. I'd like one thing in this city to go right before I stop counting.

**Otto Brask, Hardline Arms:**
> Shotgun. Whatever your problem is, it's a shotgun problem.

**Moth, {hack_vendor}:**
> You want to know what's in the signal? Everyone does. What will you give me to stop wanting?

**Sunny Okoro, noodle counter:**
> Extra broth. You look like someone who's going to be standing in water later.

**Teddy Vance, log fragment 3 of 7 (Lantern Row, Drainworks):**
> SUBSTN-LR // LOG 0311. Shutters down 41 hours. The screens in the plaza keep playing the {corp} ad with the sound off and I can still hear it. That's not a metaphor. Pattern repeats every 9.6 seconds. If it repeats, it can be answered. Starting the counter-signal tonight.

**{corp} internal memo (Cold Aisle terminal):**
> RE: Reference pattern licensing. Legal confirms the Quill pattern is company IP under the research volunteer agreement (clause 14c). Please stop referring to it as "Ada" in tickets.

**Loading screen, Lantern Row:**
> Nothing crosses the {wall}. Not a call, not a file, not a goodbye. That's why they pay Couriers.

**Juno Raye, after Act IV:**
> Somebody cut a door in the {wall} and forgot to tell the rest of us. Funny how that works.

**Moth, when the tenth Signal Core comes in:**
> Ten cores. Ten songs. Want to hear what happens when I play them backwards? Your chrome is about to learn how to be a wall.

**Loading screen, Helipad 9:**
> On Shutter Night, nineteen aircraft left {city} from Helipad 9. One came back.

**Ghost Signal fragment (whisper subtitle, Overdrive Static):**
> ...it was only supposed to remember me... not become me...

## 10. Consistency checks done

- Nothing here changes a confirmed decision in `CLAUDE.md` §9 or `GAME_DESIGN.md` §23.
- Only the approved borrowed terms (the original five plus the Blackwall, added by Isaac on 2026-12-11) are used, and only through their keys in game text. No other names, characters, factions, places or lines are taken from Cyberpunk 2077 or Call of Duty: Zombies; all new names are original drafts.
- Map order, map quests, bosses, the Lantern Row quest chain, Static Lance as a side-quest reward, and the hub NPC roles all match `GAME_DESIGN.md` §11, §18, §24 and §25.
- Story never gates power or modes: rewards stay cosmetic (§18), and maps still unlock by play (§25.2).
- Story content fits existing data types: lore and logs are `QuestStepData` "play audio log" actions; hub lines are `DialogueData` with conditions (architecture §5.12, §5.17). No new systems are needed.

## 11. Open questions for Isaac

1. **The reference-brain mechanism:** do you like Strain G as a copied mind (Ada Quill), or would you rather it stay a faceless virus?
2. **Dead-wired Couriers:** OK to tie the title to "air-gapped chrome" as the reason the Courier doesn't turn?
3. **Silent, nameless Courier**, or a fixed character with a name and voice-bleep lines?
4. **The two endings:** are "Dead Air" (truth, the city goes dark) and "Clean Room" (quiet fix, the corp survives) the right choice, or do you want a darker or happier pair?
5. **Doc Kessel as ex-{corp}:** keep the twist, or keep Kessel clean?
6. **Hidden seventh boss as Wick, the previous Courier:** keep it, or make the hidden boss something else?
7. **Proposed names** (Otto Brask, Moth, Juno Raye, Sunny Okoro, Pip, Teddy Vance, Wick, Ada Quill, Graftline, Shutter Protocol, Biscuit): rename any you don't like.
8. **Where this lives:** add it to the repo as `docs/STORY.md` (and to the `CLAUDE.md` doc table) once you're happy with it?
