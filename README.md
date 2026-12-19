# BirdBrain

Chocobo digging and chocobo raising in one addon: **BirdUp 5.4** (auto-dig, dig tracking, prices,
history, zone stats, rewards, digging gear) and **CarrotTime 4.1** (the raising panel, care, food,
stats, stories, conditions, the raising guide), with all four windows drawn with
[nui](https://github.com/jintawk/nui) as the game's own windows: the frame in the window style you
picked in the game's config menu, the game's chat font, and the game's gauge for the fatigue bar.

**Author:** Valdimar @ Phoenix  **Version:** 0.44  **Commands:** `//brain` or `//birdbrain`

> Status: a preview, untested in game. The Lua was run headless against a stand-in for Windower and
> nui (digging, the four windows, the buttons, dragging, the low-greens flash, the raising commands,
> both data copies, Nexus), and the DLL was built here with MinGW, but nothing has been on a live
> client yet. If the windows look wrong, `//brain ui` says what nui is doing; `//brain ui text` goes
> back to the plain text overlays.

On GitHub: [github.com/Valdimar/BirdBrain](https://github.com/Valdimar/BirdBrain) (since 0.43). A few
seconds after you log in, BirdBrain checks GitHub and says in chat whether it's up to date or a
newer version is out. Called BirdUpNui in 0.1 (never loaded in game).

Every feature, setting and command of the two halves is documented in their own READMEs, included
in `docs/`: [`docs/BirdUp-README.md`](docs/BirdUp-README.md) (digging) and
[`docs/CarrotTime-README.md`](docs/CarrotTime-README.md) (raising), with the commands changed to
BirdBrain's. This file covers what's different.

## Install

1. Unzip `BirdBrain-v0.44.zip` into `Windower4/addons/`. You get `addons/BirdBrain/`. The first
   time, also unzip `BirdBrain-DLL-0.1.zip` there (it adds `libs/_birdbrain.dll`, already built).
   Updates don't include the DLL, so they paste over a loaded BirdBrain without "access denied"
   (the game locks a loaded DLL); a new DLL comes as its own zip, only when `plugin/` changes.
2. In game: `//lua unload birdup`, `//lua unload carrottime`, then `//lua load BirdBrain`. **Don't
   run BirdBrain with either of them:** they'd both count every dig and every care action. In
   `Windower4/scripts/init.txt`, replace `lua load birdup` and `lua load carrottime` with
   `lua load BirdBrain`.

**Your data comes along**, copied once on the first load (chat says how many files each time):

- `addons/birdup/data/` (settings, lifetime and daily history, zone stats, prices, sharing id,
  imported players) into `addons/BirdBrain/data/`. Marker: `data/imported_from_birdup.txt`.
- `addons/CarrotTime/data/` (one file per character, history CSVs) into
  `addons/BirdBrain/data/raising/`. Marker: `data/raising/imported_from_carrottime.txt`.

BirdUp's and CarrotTime's own files aren't changed, and from then on BirdBrain keeps its own copy.
Delete a marker (for BirdUp also `data/settings.xml`) to copy that half again.

## The window

BirdBrain is **one window** (BirdBrain on its frame) that shows what you're doing, by itself:

| You are | It shows |
| --- | --- |
| On a chocobo that can dig | **Digging**: BirdUp's panel (fatigue gauge, START / STOP, the rows, items found), with **Zone Stats** and **Rewards** beside it from its ZONES / REWARDS buttons |
| Talking to your raising NPC (Hantileon, Zopago, Pulonono) | **Raising**: CarrotTime's panel |
| At the Chocobo Circuit | **Racing**: the next race, Free Runs, last races, official races (see below) |

These don't overlap in play. If two ever apply at once (say the raising view is set to always show
with `//brain mode always`), racing comes first, then raising, then digging.

- **One spot:** all three show in the same place. Drag the window in any view (the digging panel
  by an empty spot, raising and racing anywhere on them) and that's where every view appears.
  `//brain lock on` stops the digging panel being dragged.
- **When each can show** is still each view's own setting: digging while on a digging chocobo
  (`//brain set autohide off`: always), raising while talking to the trainer (`//brain mode always`:
  always), racing at the Circuit (`//brain racing on`: always, `off`: never).
- The digging view has the same rows, buttons and click areas as BirdUp's panel; the top band
  flashes amber for low greens or bag space. Its buttons only answer while it's showing.
- Columns still line up: the game's font isn't fixed-width like the overlays' Consolas, so each
  column is placed at its character position. CarrotTime's dashed dividers are drawn as thin rules.
- The digging view hides during cutscenes. Raising and racing don't: to the game, talking to the
  trainer or the race clerk is the same kind of event as a cutscene.
- **Text overlays** (no nui): the three are still separate boxes, each where you put it.

## Commands

Every command is `//brain <command>`, digging's (BirdUp's) and raising's (CarrotTime's) alike:
`//brain start`, `//brain food Carrot Paste`, `//brain watch`, `//brain mode always`.
`//brain help` lists the digging commands, `//brain help choco` the raising ones.

Eight words mean something different in each half. On their own they're digging's; put
**`choco`** after the word for the raising one:

| Digging | Raising |
| --- | --- |
| `//brain status`: this dig session | `//brain status choco`: the chocobo's summary |
| `//brain history`: daily dig log | `//brain history choco`: recent days and rank changes |
| `//brain finds`: items dug up | `//brain finds choco`: items found on walks |
| `//brain export`: zone drop report | `//brain export choco`: daily history CSV |
| `//brain compact`: smaller digging panel | `//brain compact choco`: smaller raising panel |
| `//brain debug on\|off`: **one log** of everything (digging, raising, racing) in `data/debug/` | `//brain debug choco [on\|off]`: raising and racing alone |
| `//brain reset`: this dig session's stats | `//brain reset choco confirm`: wipes the chocobo's data |
| `//brain help`: digging commands | `//brain help choco`: raising commands |

`//brain reload` saves both halves and reloads.

## Racing

The **racing view** shows your chocobo's racing:

- **Free:** Free Runs today, the next entry fee, and when it resets (Japan midnight). Per BG-Wiki
  the fee goes 100, 150, 200, 300, 400, 600, 800, 1,000, 1,500, 2,000 gil, then 500 more a run
  (seen in game) up to 10,000, then 1,000 more a run up to 100,000 (BG-Wiki; learned as you pay).
- **Bucks:** your chocobuck balance (out of the 1,000 you can hold), read each time you open the
  race clerk's menu, and when it was last seen. So far only the Bastok branch's clerk (Jazgeh) is
  known; the others' menus would need a debug log.
- **Next race:** the race the race clerk showed you last (its name, and how long ago), with every
  entry in order: you as "You", then each opponent's STR/END/DSC/RCP ranks, orders (Pace, Spurt,
  Sprint) and abilities. An opponent's rank is **orange where it beats yours** and **green where
  yours is better**. Click the header's `[-]` / `[+]` to fold it, or `//brain racing next on|off`.
- **Last races:** the last 5: date, race, place / field size, weather.
- **Official races:** all 14 (Novice I to Dream Race) with the place needed, entry fee and prize,
  ticked off as you clear them. **Click the OFFICIAL RACES header** to fold the list away (`[+]`)
  or bring it back (`[-]`); `//brain racing official on|off` does the same. It stays as you left it.
  The `[+]` / `[-]` lights up while the mouse is on it, like Nexus's buttons (game windows only).

**Results are kept per chocobo** (by name, in `data/raising/racing_<Character>.lua`), so a chocobo
you raise later starts its own record. Each result also keeps the race, the weather and the field
(every entry's name, from the race's cards). The raising panel's Races line shows the same record.

How things are counted:

- **A Free Run** is counted when your gil drops by exactly the next fee at the Chocobo Circuit. If
  one is missed, `//brain freerun <n>` sets today's count.
- **A result** is read from chat at the Chocobo Circuit: a line naming your chocobo with a place
  ("3rd", "third place"). **This wording is a guess until I've seen a race finish in a log:** if a
  race isn't recorded, `//brain race 4/8` records it, and a `//brain debug on` log of a race
  to the finish lets me read it properly.
- **An official race** is ticked when you record a result in it good enough for its objective
  (3rd or better, or 1st), or by hand with `//brain cleared <race>`.

| Command | Does |
| --- | --- |
| `//brain racing [on\|off\|auto]` | The racing view: always, never, or at the Chocobo Circuit (default); alone it switches |
| `//brain racing next [on\|off]` | Show or fold the next race list (same as clicking its header) |
| `//brain fold <section>` / `fold all` / `unfold` | Fold or show the raising view's sections (stats, care, plan, racing), same as clicking their `[-]` / `[+]` |
| `//brain racing official [on\|off]` | Show or fold the official races list (same as clicking its header) |
| `//brain race [<race>] <place>/<of>` | Record a result by hand: `//brain race 4/8` (the race the clerk showed last), `//brain race free1 4/8` (today's 1st Free Run), `//brain race novice2 1/8`. `place` and `4 of 8` work too; `//brain race win` = 1st |
| `//brain record [chocobo]` | Your chocobo's record in chat: races, 1st / 2nd / 3rd / other, win %, average place, then each race's runs, wins, best and average place, and official races cleared (also `//brain race record`) |
| `//brain race history [chocobo]` | Your chocobo's results (or another of yours, by name) |
| `//brain race undo` | Remove the last result |
| `//brain race clear confirm` | Clear this chocobo's results and checklist |
| `//brain freerun [n]` | Free Runs today and the next fee; with a number, set today's count |
| `//brain bucks` | Your chocobucks, where to spend them, and the Chocobuck Exchange's list (from BG-Wiki) with what you can buy now marked `*` (also `//brain shop`) |
| `//brain cleared <race> [off]` | Tick an official race (or untick it): `//brain cleared novice ii` |

## Racer database

At the Chocobo Circuit the race clerk shows a card for every chocobo in a race (Entry No. 1 to 8).
Just looking at a race's entries is enough: BirdBrain saves each card, except your own, to `data/raising/racers.lua`, shared by all your
characters: affiliation, gender, orders, the four stats, weather likes and dislikes, abilities,
which race it was in, and how many times and when it was last seen. If a racer's card changes
later, chat says what changed.

| Command | Does |
| --- | --- |
| `//brain racers` | Open or close the **Racers** window (same as the `[Racers]` button in the racing window's header) |
| `//brain racers export` | Every saved racer to `data/export/racers_<date>_<time>.csv` (one row each: ranks as letters and words, orders, weather, abilities) |
| `//brain racers next\|prev\|<page>` | Page through the Racers window (same as its `[<]` / `[>]`) |
| `//brain racers <name>` | One racer's full card (part of a name works: `//brain racers invinc`) |

Your chocobo's stats are only read **while you're talking to one of your raising NPCs** (Hantileon,
Zopago, Pulonono, or any you add with `//brain npc add`), from the trainer's check-up. Cards at the
Chocobo Circuit never change them, yours or anyone else's.

Added by BirdBrain:

| Command | Does |
| --- | --- |
| `//brain ui` | How the windows are drawn now, and nui's status |
| `//brain ui nui \| text` | Game windows (nui) or the text overlays (saves and reloads) |
| `//brain scale ui \| one \| <n>` | Game windows at the game's UI size (default), 1:1 screen pixels, or a number 0.5-4 (reloads) |
| `//brain mouse ui \| window` | If clicks land in the wrong place: reads mouse positions as window pixels instead of UI pixels |

The **text overlays** are used when the DLL is missing, when nui can't hook the game (a client
update it doesn't know yet; chat says why), after `//brain ui text`, and for the moment at login
before the game has drawn a frame.

## Nexus

BirdBrain carries `nexus_client.lua` (Nexus 0.9's copy, unchanged), so when **Nexus** is loaded it
reports in by itself with all four windows: Nexus orders them with the other nui windows, and its
panel can show, hide, lock and unlock BirdBrain. Those buttons run BirdBrain's own commands:

| Nexus button | Runs |
| --- | --- |
| Show / Hide | `//birdbrain hud on` / `hud off` (the digging panel) |
| Lock / Unlock | `//birdbrain lock on` / `lock off` |

Show turns the panel setting on; with `autohide` on (the default) it still only appears while
you're on a chocobo. The raising panel keeps CarrotTime's own rules (`//brain mode`,
`//brain show` / `hide`). Nothing is sent anywhere while Nexus isn't loaded, or while BirdBrain
is drawing with the text overlays.

## Rebuilding the DLL

Only needed if `plugin/` changes. The source is `plugin/BirdBrainModule.cpp` plus `plugin/nui/`, an
unchanged copy of nui 1.3.1 (`plugin/NUI-VERSION`). The DLL has its own number (0.1, in the .cpp).
Unload the addon first (the game locks a loaded DLL), then either double-click `plugin/build.bat`
(MSYS2 MINGW32, `pacman -S mingw-w64-i686-gcc` once) or run `sh plugin/build.sh` on Linux/WSL
(`apt install g++-mingw-w64-i686`). It prints `built libs/_birdbrain.dll`.

## Files

| File | What's in it |
| --- | --- |
| `BirdBrain.lua` | BirdUp's `birdup.lua`, with the nui and Nexus hooks and the command routing |
| `carrottime.lua` | CarrotTime 4.1's `CarrotTime.lua`, as a module (its panel drawn by nui, its data in `data/raising/`) |
| `nui_view.lua` | The nui drawing, dragging the raising panel, the commands' status text, the one-time data copies |
| `racing.lua` | The racing view, results per chocobo, the Free Run counter, the official race checklist |
| `racers.lua` | Racer cards at the Chocobo Circuit: whose card a line is, and the racer database |
| `nexus_client.lua` | Nexus's client file (protocol 1), copied unchanged from Nexus 0.9 |
| `birdup_zones.lua`, `birdup_roe.lua`, `birdup_rewards.lua`, `birdup_gear.lua` | BirdUp's modules (Rewards gets the nui hook) |
| `docs/` | BirdUp's and CarrotTime's READMEs, with BirdBrain's commands |
| `libs/_birdbrain.dll` | nui, built for this addon |
| `plugin/` | the DLL's source and build scripts |

Data: `data/` holds the digging half's files as BirdUp named them (`settings.xml` also has
BirdBrain's `ui`, `nui_scale` and `nui_mouse`), and `data/raising/` the raising half's
(`<Character>.lua`, `<Character>_history.csv`, `racing_<Character>.lua`, `racers.lua`). Debug logs
are all in `data/debug/` (before 0.20, raising's were in `data/raising/debug/`). 0.4-0.6 kept the raising
half's in `data/carrottime/`; 0.7 moves that folder to `data/raising/` the first time it loads.

## Changes

- **0.44** - On GitHub the addon's files are at the top of the repo (no `BirdBrain/` folder), and the
  update check reads `BirdBrain.lua` from there. (0.43's check looks in the old folder, so it
  says it couldn't check until you update.)
- **0.43** - On GitHub (github.com/Valdimar/BirdBrain), with the update check BirdUp and CarrotTime
  have (`update_check.lua`): a few seconds after login, chat says whether a newer version is out.
- **0.42** - **Pop-out sections** (Valdimar's ask): buttons at the top of the raising view,
  `[Stats]  [Care]  [Plan]  [Racing]`, open that section in a game window of its own (green while
  it's out, like PREMAforge's header buttons), so the main window gets shorter; `[x]` on its top
  line puts it back. They open in a column left of the main window the first time; drag them and
  each keeps its spot. `//brain pop stats|care|plan|racing|all|none` does the same from chat.
  **The RACING section** (Valdimar's design) compares a **Registered** row (the ranks the Circuit
  has on file, from the race clerk's Chocobo Confirmation) with a **New form** row (what a CRA
  racing form would carry now: an untraded form's ranks, else today's check-up, with numbers from
  a card read today), each rank green where it's better than the registered one and red where it's
  worse, and a verdict: "Better (DSC D): make a form and re-register", "Worse (END A): keep the
  registered form", or both. Fix: TODAY'S CARE said "not done" on a day of stories (the hint
  already counted them).
- **0.41** - The affection guard waits for a reason: a care plan change takes a day or two to
  start (Valdimar), so Basic Care is asked for only at 1/8, or at 2/8 when it's holding or falling
  since the last check-up. A 2/8 that's rising on stories and watches keeps the phase's plan (with
  greens, stories and watches asked for). The guard goes off at 4/8, or as soon as it's rising and
  at 3/8, since going back takes a day or two as well.
- **0.40** - Phases 2-3: stories, not walks, are the day's care (Valdimar: walks train STR/END,
  which phase 2 trades away; stories train DSC/RCP and raise affection, for less energy). The plan's
  Daily line reads "Stories, then watches until no energy" (walk only if it's lonely), the
  next-step line asks for a story instead of a walk, and a story counts as today's care done.
- **0.39** - Affection is tracked and planned around (Valdimar's ask: too little for too long and
  the chocobo runs away for days, and nothing can be raised meanwhile). The check-up's "Regarding
  affection, it seems to ..." line is read as a level 1-8 (not care about you at all, endure your
  company, slightly enjoy, like being around you, like you pretty well, like you a lot, want to be
  with you all the time, regard you as its parent); chat says it with the change since the last
  check-up, and the raising view has an **Affect** line (red at 1-2, amber at 3-4). At **2/8 or
  less** (0.41: and not recovering) the plan switches to **Basic Care** (the one stat plan that doesn't cost affection) with
  greens, stories and watches every day, until affection is back to **4/8**; then the phase's own
  plan comes back. At 4/8 or less the next-step line asks for greens first, and stories / watches
  with the energy that's left.
- **0.38** - The racers .csv is just the cards: no last race or times seen either.
- **0.37** - The racers .csv no longer has the first / last seen dates.
- **0.36** - `//brain racers export` writes every saved racer to a .csv in `data/export/`.
- **0.35** - The Free Run fees past the 10th are known: +500 gil a run (2,500 for the 11th ... 5,000
  for the 16th, seen in game) up to 10,000 (the 26th), then +1,000 a run up to 100,000 per BG-Wiki
  (not seen yet: a fee paid there replaces it). The window and `//brain freerun` show the real next
  fee instead of "not known yet".
- **0.34** - Fix: Free Runs past the 10th weren't counted (the count stayed at 10). Past BG-Wiki's 10
  fees, a payment at the Circuit while talking to the race clerk, of at least the last fee (up to
  100,000), counts as the next run and is kept as that run's fee for the next days.
- **0.33** - The Racers window shows 8 racers a page, with `[<]` / `[>]` in its header to page
  through them (they go round, like PREMAforge's RoE window), each lighting up on its own under the
  mouse. `//brain racers next|prev|<page>` from chat.
- **0.32** - A **[Racers]** button in the racing window's header opens the **Racers** window, a
  game window of its own (like PREMAforge's Atma / Procs / Lights): every racer saved at the Circuit,
  most recently seen first, ranks coloured against yours, orders and abilities. The button is green
  while it's open; `[x]` or the button closes it; drag it anywhere (its spot is saved).
  `//brain racers` opens and closes it; `//brain racers <name>` still prints one racer's card.
- **0.31** - The race clerk's Chocobo Confirmation (your own card at the Circuit) is read as the
  stats the Circuit has on file, so the re-register warning compares against those. That card never
  changes the raising stats (they're newer).
- **0.30** - Racing registration: making a CRA racing form at the trainer and registering it with
  the race clerk are both noticed. The raising view's RACING section shows `Entry  registered 12-17`,
  and `Re-register (up: DSC D)` once a rank has gone up since the form was made (the Circuit races
  the stats on the form). The plan's "Register for racing first" changes to "Registered ...; now
  trade".
  `//brain registered` marks it registered today by hand (`off` clears it).
- **0.29** - Telling a story is counted (it was "unknown care action"): chat says it happened and
  the energy it used (14 on 2026-12-17), and today's care shows `Story 1 (-14 energy)` with the
  chocobo's reaction ("seems interested"). A story also counts toward Depressed's cure (affection).
  `//brain undo story` takes one back.
- **0.28** - `//brain bucks` (or `shop`): your chocobuck balance, the exchange NPC for your branch
  (Gavoroi in Bastok Mines for Bastok), and everything the Chocobuck Exchange sells, with what you
  can afford marked.
- **0.27** - Depressed's cure is spelled out (Sharug or Azouph Greens, watches, walks) and counts
  as given once you've done any of them today: the window lists what you gave ("Cure given:
  Sharug Greens, 4 watches, 2 walks"), and the next-step hint moves on. It still clears only at a
  later check-up.
- **0.26** - The raising view's columns line up: a label followed by one space (Status, Until,
  Daily, Energy, Abilities, Nature) now puts its value in the same column as the indented lines
  under it, so Injured sits over its Cure line and PLAN's Now / Until / Set / Daily / Next all
  start in one place.
- **0.25** - An injury is caught when the trainer says the leg "seems to be slightly wounded"
  (before, only the word "injured" counted, and that line comes before the check-up), so the
  window shows Injured with its cure, Gausebit Wildgrass.
- **0.24** - Every fold button lights up like Nexus's buttons as soon as the mouse is anywhere on
  its header line (before, only right on the `[-]`): the raising view's sections, the racing
  view's NEXT RACE and OFFICIAL RACES, and now the digging panel's ITEMS FOUND too (its `[+]` /
  `[-]` is light blue like the others).
- **0.23** - The raising view's sections fold: each header (STATS, TODAY'S CARE, PLAN, RACING)
  has a `[-]` / `[+]` that lights up under the mouse; click it, or `//brain fold stats|care|plan|racing`,
  `//brain fold all`, `//brain unfold`. Folded sections stay folded (per character). Folding PLAN
  also folds the abilities, stories and friends lines under it.
- **0.22** - Scolding at the trainer is counted by itself (it used to be "unknown care action"):
  chat says it happened and the energy it used, and today's care on the raising panel shows
  `Scold 1 (-16 energy)`. A scold also counts as the cure when the chocobo needed scolding.
- **0.21** - Chocobucks in the racing view, read from the race clerk's menu (Bastok's, so far).
- **0.20** - One debug log: `//brain debug on` writes digging, raising and racing into one file in
  `data/debug/`, and says so in one chat line. While you're talking to an NPC it also records
  every packet that arrives (the race clerk's menus come in ones it didn't list).
- **0.19** - Fixes for paging through a race's racers: each racer's stats show as soon as its card
  is shown (they used to wait for the next racer, so the last one stayed ?), and paging back
  through them no longer empties the list (it starts over only for a different lineup).
- **0.18** - One window: digging, raising and racing show in the same BirdBrain window, which
  switches by itself (Circuit: racing; your raising NPC: raising; on a chocobo: digging) and keeps
  one spot wherever you drag it.
- **0.17** - The racing window's Record line is gone; `//brain record` shows the record in chat
  instead, with a line per race (runs, wins, best and average place).
- **0.16** - `//brain race 4/8`, and the race can be named: `free1` (today's 1st Free Run), `free`,
  or an official race (`novice2`, `intl1`, `challenge2`, `cra`, `dueler`, `dream`... or its full
  name). Free Runs show their number (Free Run 2) in the window and `//brain race history`.
- **0.15** - The racing window's NEXT RACE section: the entries the race clerk showed last, with
  each opponent's ranks coloured against yours, orders and abilities. Folds like the official
  races list (both headers' buttons light up under the mouse).
- **0.14** - Fix: Free Runs weren't counted in game (the next fee stayed at 100). A gil drop of
  exactly the next fee at the Chocobo Circuit now counts, without waiting for the clerk's Free Run
  title.
- **0.13** - Fix: racers' cards still changed your chocobo's stats (0.7's fix didn't work in game).
  The clerk sends each card as a few messages of several lines, which 0.7 read as one long line,
  so it never saw a card start. Lines are now read one by one, so racers are saved properly too.
  And stats are only read while you're talking to one of your raising NPCs.
- **0.12** - The official races `[+]` / `[-]` lights up under the mouse, as Nexus's buttons do.
- **0.11** - The official races list folds away: click its header, or `//brain racing official on|off`.
- **0.10** - The racing window: results kept per chocobo, Free Runs today and the next fee, the
  official race checklist. `//brain race`, `//brain freerun`, `//brain cleared`, `//brain racing`.
  Results recorded with the old `//brain race win|place` come over to your current chocobo.
- **0.9** - Zone Stats and Rewards have their own names on their frames again (only the digging
  and raising panels say BirdBrain).
- **0.8** - Every window's frame says BirdBrain (the raising panel said Chocobo; Zone Stats and
  Rewards had their own names).
- **0.7** - Fix: looking at a race's entries at the Chocobo Circuit overwrote your chocobo's stats
  with each racer's. Stats now come only from your own chocobo's card. New: every other racer's
  card is saved (`//brain racers`). Chat lines, debug logs and exports all say BirdBrain now (no
  more "CarrotTime:" / "BirdUp"); the raising data folder is `data/raising/` (moved by itself).
  `//brain debug on|off` starts and stops both logs. Zone drop exports are
  `birdbrain_drops_*.csv` (BirdUp can still import them, and BirdBrain imports BirdUp's).
- **0.6** - No more `crt`: raising commands are plain `//brain <command>`. The eight words both
  halves use take `choco` after them for the raising one (`//brain status choco`). The `//crt` and
  `//carrottime` aliases are gone (old CarrotTime macros need `//brain`).
- **0.5** - Fix: the raising panel never showed while talking to the raising NPC. The game puts
  you in the same state for a conversation as for a cutscene, and 0.4 hid every window in it.
  Now only the digging windows hide then.
- **0.4** - CarrotTime 4.1 built in: its panel is the raising panel (drawn by nui, dragged
  anywhere on it), its commands are `//brain crt <command>` (or `//crt`, or a word digging doesn't
  use), its data is copied once into `data/raising/`. Nexus gets all four windows. BirdUp's and
  CarrotTime's READMEs are in `docs/`.
- **0.3** - Works with Nexus (`nexus_client.lua`): registers, reports its windows, and takes
  Nexus's Show / Hide / Lock / Unlock.
- **0.2** - Renamed BirdBrain (folder, `//brain` and `//birdbrain`, `libs/_birdbrain.dll`); the
  panel's frame title reads BirdBrain and the panel is wide enough for it.
- **0.1** - First version, as BirdUpNui: BirdUp 5.4's windows drawn with nui.

## Credits

- BirdUp and CarrotTime: Valdimar @ Phoenix; auto-dig based on
  [Velner/chocodig](https://github.com/Velner/chocodig).
- Drawing: [nui](https://github.com/jintawk/nui) by jintawk (BSD 3-Clause, `plugin/NUI-LICENSE`).
  The art it draws is read from your own game install; none of it ships with the addon.
