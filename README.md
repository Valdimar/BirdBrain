# BirdBrain

Chocobo digging and chocobo raising in one addon: **BirdUp 5.4** (auto-dig, dig tracking, prices,
history, zone stats, rewards, digging gear) and **CarrotTime 4.1** (the raising panel, care, food,
stats, stories, conditions, the raising guide), with all four windows drawn with
[nui](https://github.com/jintawk/nui) as the game's own windows: the frame in the window style you
picked in the game's config menu, the game's chat font, and the game's gauge for the fatigue bar.

**Author:** Valdimar @ Phoenix  **Version:** 1.33  **Commands:** `//brain` or `//birdbrain`

On GitHub: [github.com/Valdimar/BirdBrain](https://github.com/Valdimar/BirdBrain) (since 0.43). A few
seconds after you log in, BirdBrain checks GitHub and says in chat whether it's up to date or a
newer version is out. Called BirdUpNui in 0.1 (never loaded in game).

Every feature, setting and command of the two halves is documented in their own READMEs, included
in `docs/`: [`docs/BirdUp-README.md`](docs/BirdUp-README.md) (digging) and
[`docs/CarrotTime-README.md`](docs/CarrotTime-README.md) (raising), with the commands changed to
BirdBrain's. This file covers what's different.

## Install

1. Unzip `BirdBrain-v1.33.zip` into `Windower4/addons/`. You get `addons/BirdBrain/`. The first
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
| `//brain history dig`: daily dig log | `//brain history raise`: recent days, the card's numbers and rank changes |
| `//brain finds`: items dug up | `//brain finds choco`: items found on walks |
| `//brain export`: zone drop report | `//brain export choco`: daily history CSV |
| `//brain compact`: smaller digging panel | `//brain compact choco`: smaller raising panel |
| `//brain debug on\|off`: **one log** of everything (digging, raising, racing) in `data/debug/` | `//brain debug choco [on\|off]`: raising and racing alone |
| `//brain reset`: this dig session's stats | `//brain reset choco confirm`: wipes the chocobo's data; `//brain newchoco confirm`: a new chocobo |
| `//brain help`: digging commands | `//brain help choco`: raising commands |

`//brain reload` saves both halves and reloads.

## Setup

The first time BirdBrain loads, a **Setup** window comes up on its own, where the raising window
will be (the raising window and the others show once it's done or closed). It asks five things,
one at a time:

1. What kind of chocobo you're raising: **Racer**, **Digger** or **Combo**.
2. Which plan for that kind, when there's more than one (racer #1 or racer #2).
3. Whether you can do **Kamp Kweh**: another of your characters raising a hatched, named chocobo,
   in the same zone (Gerahja in Bastok, Fonteloube in San d'Oria, Shaty-Monty in Windurst), for a
   small boost to one stat once a day.
4. **Two abilities**: all six with what they do and how to get their story, the plan's suggested
   pair ticked; click to change, then **Next**.
5. **Finish**: the plan and abilities are saved.

It's saved, so it doesn't come back for this chocobo. It opens again by itself for the next one:
once this chocobo is fully raised (retired), or when a different chocobo is named. `//brain setup`
opens it any time, and `[<]` goes back a step.

**A new chocobo starts from scratch.** Stories are key items of the chocobo you're raising, so a
new one has to relearn every story and meet its walk friends again. When the trainer greets a
chocobo by a different name, BirdBrain moves the old one's stories, walk friends, abilities,
stats, card, affection and racing form to a "past chocobos" list (the last 10 are kept) and starts
the new one clean. Your daily history, racing results and Kamp Kweh setting stay. If the old name
comes back, for example because a name was misread, its data comes back too. `//brain newchoco confirm`
starts a new chocobo by hand, for one with the same name or an egg that isn't named yet.

**Kamp Kweh:** with it on, Today's care shows a **Kamp** line ("not yet - Gerahja" or "done
today") and the suggestion line at the bottom reminds you. It's marked done when you talk to the
Kamp NPC; `//brain kamp done` / `undo` fixes it by hand, `//brain kamp on|off` switches the
reminder. The boost's size isn't known, so the plans' "a day" numbers don't count it.

## Raising plans

The raising guide has a plan or more for each style (racer, digger, combo); the raising view's
second line says which one is on. `//brain guide racer` (or `racer 1`), `//brain guide racer 2`,
`//brain guide digger` or `//brain guide combo` switches, and the phase is worked out again from the
chocobo's stats and abilities. `//brain guide plans` lists them all; `//brain guide` prints the
whole plan.

| Plan | Goal | Phases |
| --- | --- | --- |
| **combo** | A digger built off a racing-stat base (the original plan) | STR/END to S; trade them for DSC D; learn the picks; END/RCP up |
| **racer** (#1) | A racer: STR = top speed, END = starting stamina, DSC = stamina drain and item timing, RCP = fewer accidents | STR/END to A; register, DSC/RCP to D; learn the picks; STR/END back to S and race for chocobucks (training tokens after day 64) |
| **racer #2** | The same racer, in the order that keeps the abilities in reach: stories need DSC D, and care plans stop raising stats on day 64 | DSC to D first (Listen to Music as a chick, Exhibit to the Public as an adult) while meeting the walk friends; learn the picks; STR/END to S before day 64 (Carry Packages, then Deliver Messages / Exercise in a Group); race. Phases 1 and 3 say how much a day the goal needs before day 64, from the latest card, and phase 1 warns when DSC is behind |
| **digger** | A digger: END = max digs (200 at about 200 END), DSC = fewer greens, RCP = rarer items | END to S; DSC to D; learn the picks; RCP to A and DSC to B with END kept at S (re-register for riding after a rank goes up: digging stats only update then) |

Switching plans never changes your ability picks by itself: if the new plan's suggested pair
(racer Gallop + Canter, digger Treasure Finder + Bore) isn't what's picked and a slot is still
free, the Abilities window opens with that pair ticked, for you to Save or change.

## Abilities

A chocobo learns two abilities at most and keeps them, so BirdBrain asks which two you want, as
step 4 of Setup (`//brain abilities` opens the **Abilities** window to change them later): each of
the six with what it does and where its story comes from, ticked `[x]` when picked.

| Ability | For | Does |
| --- | --- | --- |
| Treasure Finder | Digging | Fewer digs that find nothing |
| Bore | Digging | Adds crystals, logs, shells, scales and ores (some ores need it) |
| Burrow | Digging | Adds seeds, beastcoins, feathers, mushrooms, greens |
| Gallop | Racing | STR counts one rank higher (top speed) |
| Canter | Racing | END counts one rank higher (stamina); no extra digs |
| Auto-Regen | Racing | Regains stamina during a race |

The plan then teaches only those two: the Stories line marks the others "not picked", and the plan
says which stories to tell. Learning needs DSC at D (64+), and whatever is learned first fills a
slot for good, so tell only your picks. A chocobo raised before 0.45 starts with Treasure Finder +
Auto-Regen picked.

**Walks:** each story comes from one walk friend: meet it 3 times and it gives you its story
(Hantileon gives the impatient story, Gallop; Brutus the curious story, Canter; Pulonono the
youthful story, Bore; Zopago the worrisome story, Burrow). You meet it on one kind of walk, which
depends on the nation you raise in (Gallop's is regular walks in Bastok and Windurst, short walks
in San d'Oria). The raising view's **Walks** line shows, for each pick whose story you don't hold
yet, its walk and that friend: `Canter: long walks, Brutus 1/3`. `//brain friends` lists every
friend met, with the story it gives.

## Racing

The **racing view** shows your chocobo's racing:

- **Free Races:** Free Runs today and the next entry fee (the count resets at Japan midnight;
  `//brain freerun` says when). Per BG-Wiki
  the fee goes 100, 150, 200, 300, 400, 600, 800, 1,000, 1,500, 2,000 gil, then 500 more a run
  (seen in game) up to 10,000, then 1,000 more a run up to 100,000 (BG-Wiki; learned as you pay).
- **Chocobucks Held:** your chocobuck balance (out of the 1,000 you can hold), read each time you
  open the race clerk's menu; it stays put until a new number is read (`//brain bucks` says when it
  was last seen). So far only the Bastok branch's clerk (Jazgeh) is
  known; the others' menus would need a debug log.
- **Next race:** the race the race clerk showed you last (its name, and how long ago), with every
  entry in order: you as "You", then each opponent's STR/END/DSC/RCP ranks, orders (Pace, Spurt,
  Sprint) and abilities. An opponent's rank is **orange where it beats yours** and **green where
  yours is better**. Click the header's `[-]` / `[+]` to fold it, or `//brain racing next on|off`.
- **Official races:** all 14 (Novice I to Dream Race) with the place needed, entry fee and prize,
  ticked off as you clear them. **Click the OFFICIAL RACES header** to fold the list away (`[+]`)
  or bring it back (`[-]`); `//brain racing official on|off` does the same. It stays as you left it.
  The `[+]` / `[-]` lights up while the mouse is on it, like Nexus's buttons (game windows only).

**Racing form:** the raising window's Racing section shows the **Registered** chocobo on top (what
the Circuit has on file, read from the race clerk's Chocobo Confirmation: name, date and its four
stats), and under it the **Latest form** (the newest untraded CRA Racing Form: what trading it would
register), laid out the same way so each stat sits under the other, with the latest form's ranks
green where better and red where worse. With no untraded form, the second part is **Now** (today's
card or check-up). A CRA Racing Form holds the chocobo's exact stat values, like a chococard, so
BirdBrain reads it from your inventory a moment after "Obtained: CRA racing form.", says **New CRA
form detected** with a short card (name | gender, STR/END/DSC/RCP value, rank and points into the
rank out of 32, abilities, personality) and fills Latest form with those values. A new chococard
("Obtained: Chococard") gets the same: **New Chococard detected** and its card, and updates the
stats when it's this chocobo's. `//brain form` reads it again at any time; `//brain card` reads it too.
After a form is read, chat gives the same verdict as the Racing section: **Better** (only ranks up:
trade it to the race clerk), **Worse** (only ranks down: keep the registered form), or, when some go
up and others down, **your call**. On a racer plan a form that would lower STR or END says to keep the
registered form, since top speed and stamina matter most in a race. Before a form is read, Now shows the ranks from
your latest check-up. The reading follows Ivaar's chococard addon.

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

## Credits

- BirdUp and CarrotTime: Valdimar @ Phoenix; auto-dig based on
  [Velner/chocodig](https://github.com/Velner/chocodig).
- Drawing: [nui](https://github.com/jintawk/nui) by jintawk (BSD 3-Clause, `plugin/NUI-LICENSE`).
  The art it draws is read from your own game install; none of it ships with the addon.
