--[[
    CarrotTime
    Windower 4 Chocobo Raising Assistant
    Author: Valdimar @ Phoenix
    Version: 4.1

    Changelog
      v4.1  Watches: a watch refused for energy records the limit (refused at
            3 on 2026-12-09, so a watch needs 4+). Watches left shows 0 below
            that, or once today's watch was refused; //brain energy shows the
            watch limit.
      v4.0  "<name> is so full of energy today! Now's your chance to get in
            some rigorous physical training!" is caught: chat alerts once
            (in a different colour), the panel shows "Today  Full of energy:
            focus on physical care", and the walk hint says it's a physical
            training day ("Full of energy: walk it today").
      v3.9  Cures: feeding the food that cures a condition from today's
            check-up (e.g. a Celerity Salad for In Love) is noted - chat says
            the cure was given, the panel shows "Cure given: Celerity Salad"
            instead of the cure to do, and the bottom line stops asking for
            it. Feeding the same cure food again that day gets a warning.
            Competing (Bored and Restless) and scolding (Spoiled) count as
            given the same way, and a later check-up that day says the cure
            was already given instead of asking for it again.
      v3.8  From Valdimar's 2026-12-05 log:
            - Long walks (menu choice 11506, action 0x2C, ~47 energy) are
              counted from their result, with their own cost and limits.
            - Energy: an adult's day starts at the same energy whatever the
              time (87 twice with Carry Packages), so it seems to refill at
              the daily reset minus the care plan's cost. The first reading
              of each day is learned per care plan and used as the estimate
              for a new day (it no longer climbs towards 100 by the hour).
              //brain energy lists the learned starts.
            - Adolescent / adult: the bottom line no longer says to walk when
              there isn't enough energy for one.
            - The bottom line wraps instead of being cut off.
      v3.7  From Valdimar's 2026-11-28 logs:
            - Care actions are read from the menu choice itself: 0xF2 plus the
              action (0x2A short walk, 0x2B regular walk, 0x30 watch, 0x34
              Compete against others). Competing was being counted as a walk
              (its choice had been learned as one); that choice is removed on
              load, and competitions are counted on their own.
            - Regular walks (~31 energy) keep their own cost and limits, apart
              from short walks (~23-24). //brain energy shows both, and the cost
              of competing (~27).
            - "And the winner is...<name>!" records a competition win or loss;
              the panel shows "Compete 1 (won 1)". //brain compete / undo compete.
            - Stories need DSC A bit deficient (D, 64+), not Average: the
              guide's phase 2 now ends at DSC D, and phase 3 keeps it there.
      v3.6  Care plans, from the game's care plan table: Basic Care gives a
            small gain to all four stats (it was said to give none - the hint
            and panel note are fixed). //brain careplans lists what every plan
            does to STR/END/DSC/RCP, affection and energy, and which cost
            gil; //brain careplans <plan> shows one. The plan read from a
            check-up or set with //brain careplan shows its effects. Phase 2
            mentions Dig for Treasure (DSC+++, only END--) as the faster way.
      v3.5  //brain food <name> says what a food does for the chocobo (stats,
            affection, energy, cures, notes, and where it fits the raising
            plan). //brain food lists every food; //brain food inv lists the ones
            you're carrying. Lethe Potage and Lethe Consomme (they remove
            learned abilities) are now known foods.
      v3.4  Feedings: greens, pastes and wildgrass are counted (the game names
            them "a bunch of gysahl greens", "a ball of herb paste", "a clump
            of Tokopekko wildgrass"). If a food is traded to the trainer and
            the conversation ends with no feeding line for it (e.g. a cure
            for a sick chick), the feeding is counted from the trade.
      v3.3  The update check always says its result in chat when the addon
            loads: up to date, UPDATE AVAILABLE (in a different colour),
            newer than GitHub (not released yet), or couldn't check.
      v3.2  Update check (update_check.lua): a few seconds after login it
            checks GitHub for a newer version.
      v3.1  Care plans: the plan in use is read from the check-up
            ("Plan: Basic Care", right after the status report), so the
            panel's Set line fills in by itself. From the chick stage on, a
            plan that doesn't match the guide comes before the carrot reminder
            in the next step - plans raise stats every day without food.
            Basic Care is flagged as giving no stats (except in phase 3,
            where the guide uses it on purpose).
      v3.0  Energy, from the trainer's event data (found in Valdimar's logs):
            - The panel shows energy (0-100) with how many walks and watches
              are left; between visits it's estimated from the recovery rate
              (energy does not refill at the daily reset: ~1.4 an hour).
            - Walks and watches are counted from the game's own result data
              (action, energy before / after, refused), at any trainer. The
              older chat / menu-choice detection stays as a fallback.
            - The walk threshold is learned (seeded from the logs: refused at
              27, worked at 47); the care section and next step know when a
              walk isn't possible without waiting for a refusal.
            - Energy at the start / end of each day in the history and CSV.
            - Only story text (not linkshell or party chat) counts as a
              watch reaction. Debug records the chocobo's target-bar %.
      v2.9  Comments throughout: a file map at the top, a header for every
            section, a comment on every function, event handler, saved
            setting, data table and command. No change to how it works.
      v2.8  Fix: phantom walks. The menu-navigation choice 243 (sent every time
            the trainer's main menu opens) could be learned as a walk, so a
            walk was counted each time the menu came up - even with no energy.
            Only action choices (256 and up, like walk 10994 / watch 12530)
            can be learned now, and a wrongly learned choice is removed on
            load. A walk that goes through after "out of energy" (e.g. after
            a Chocolixir) clears the out-of-energy mark. //brain undo walk <n>
            takes back several at once.
      v2.7  Fix: "function at line 2975 has more than 60 upvalues" on load.
            The command handler is split into parts (Lua 5.1 / LuaJIT, which
            Windower uses, allows a function only 60 outside variables).
            Now checked with LuaJIT itself before release.
      v2.6  - Days follow the game's reset (Japanese midnight, 10 AM Eastern)
              instead of local midnight; today's counts were moved over.
            - Old commands from the original addon removed (care tasks
              feed/exercise/outing/story, capture, type, focus).
            - Walk menu choices are learned: at a new trainer, the first walk
              refused for energy teaches the addon that trainer's walk choice.
            - "Completely full" check-up: the plan says to skip the carrots
              today, and feeding while full warns about a stomachache.
            - Care plan tracking: //brain careplan <plan> [days]; the panel shows
              the plan you set, its day, and whether it matches the guide.
            - Stat changes: a ^ / v marks a stat that changed rank in the last
              2 days; //brain history raise lists the days and every rank change.
            - Walk finds ("found this on one of your walks") and walk friends
              ("getting along well with Chaos", 3 meetings = a story) are
              tracked; //brain finds choco, //brain friends.
            - Visit reminder: entering your trainer's town (or logging in) with
              today's care unfinished gives a chat reminder
              (chat only since 1.28). //brain reminder on|off.
            - README.md (install, panel, commands, guide, debug logs).
      v2.5  Lost chocobo chick tracker (owner lists from BG-Wiki): the
            trainer's clues (first letter, race / gender, job) are read
            as you get them on short walks, and the panel narrows down who
            the owner can be, with map positions. //brain chick.
      v2.4  Stories and conditions, from Valdimar's lists:
            - Story key items are recorded when obtained; the panel lists
              them with the ability each teaches (Burrow / Bore marked skip).
              //brain stories shows all six and how to get them in your nation.
            - The guide's phase 3 says which story to tell or still get:
              Treasure Finder plus a second ability (Canter by default;
              //brain guide ability canter|gallop|auto-regen).
            - Abilities are read from the check-up ("Last of all, ...").
            - Conditions (Injured, Stomachache, Happiness, Spoiled, ...) are
              read from the check-up and shown with their cure; a cure
              comes first in the next-step hint. //brain conditions lists all.
      v2.3  From the first debug log:
            - Walks are counted automatically (the walk menu choice, unless
              the NPC says the chocobo "needs more energy").
            - "Needs more energy" is tracked: the chick's daily care is now
              walks until it can't walk, then watches until it can't.
            - Feeding is counted from "<you> gives the chocobo a <food>."
              (the trade packet was sent twice per carrot, double counting).
            - "Your chocobo seems to be a male!" is no longer read as food.
      v2.2  Debug mode records everything to a file in data/debug/: every
            chat line (with its chat mode and hidden bytes), NPC conversation
            starts and ends, menu choices, trades, status changes and zoning,
            plus what the addon counted. Nothing extra is shown in chat.
      v2.1  Feeding: every food the raising NPCs take (greens, carrots,
            pastes, wildgrass, worms, Chocolixirs, salads, Potion) is counted
            when you trade it. The food line shows how many you've fed today,
            the plan counts your Vomp Carrots (x/3), and the history / CSV
            records what was fed. //brain feed shows or adds feedings.
      v2.0  Load message on two lines: author and version first, then the
            character profile and panel mode.
      v1.9  Load message styled like BirdUp / InfoGear: "[CarrotTime] ..." in
            the same light blue (chat colour 207; //brain chatcolor <n> to change).
      v1.8  Author is Valdimar @ Phoenix; the load message names the author.
      v1.7  Daily history of the chocobo's stats (and day, food, care,
            phase), exported with //brain export choco to a .csv file.
            Racing section: reads the VCS registration / chococard in your
            inventory for exact stat values (0-255), abilities, personality
            and weather, and works out riding speed and time. //brain card
            links a card; //brain paddock shows the chocobo you're viewing in
            the Chocobo Circuit paddocks. Card layout and riding formulas
            from Ivaar's chococard addon.
      v1.6  New raising guide in 4 phases: build STR/END to Outstanding
            (3 Vomp Carrots + a walk daily) -> racing stables, trade STR/END
            for DSC/RCP until DSC is Average (96+) -> learn Treasure Finder
            and one other ability (not Burrow/Bore) -> let DSC drop and raise
            END/RCP. The phase moves on by itself; targets follow the phase.
      v1.5  Built-in raising guide: a digger with racing stats raised first
            (//brain guide). The panel shows today's plan and what's next, and
            the default targets are STR SS, END C, DSC SS, RCP D.
            Watches and scolds are shown only when they happened and no
            longer count as care; walks are the daily care.
            Stage days corrected from the guides: Chick to day 19,
            Adolescent 19-28, Adult 29+, retires on day 129.
      v1.4  Panel height follows the content again; the width stays fixed.
            Long lines (abilities, food, NPC text) wrap or are shortened so
            nothing ever widens the panel.
      v1.3  Today's care for the chick on two rows: "Watch # Scold #", then
            "Walk #/#". Panel height is now 21 lines to fit it.
      v1.2  The panel is always the same size: fixed width (fits the
            longest stat, "Better than average | B") and a fixed number of
            lines, with the next step kept at the bottom.
      v1.1  Stats show the game's word and the letter, e.g. "Poor | F",
            on the panel, in //brain status choco and in the update message.
      v1.0  Short walks are limited to 3 a day: the panel shows walk 0/3 and
            the next-step hint counts the walks left. New //brain reload
            (saves this character's data first, then reloads the addon).
      v0.9  Reads the chocobo check-up: name ("Let's see how <name> is
            doing today"), food level, liked day type, and the four stats
            (Poor..First-Class -> F..SS). Food and liked days shown on the
            panel. Leisurely and brisk walks are now one "walk". Ranks go
            F..SS (SSS removed: the game tops out at First-Class).
      v0.8  Chick-stage care: watching, scolding and leisurely / brisk walks
            are counted per day and shown on the panel. Watches are still
            counted automatically. New: //brain scold, //brain walk leisurely|brisk.
            Debug now shows every line of a raising-NPC conversation.
      v0.7  Watching the egg again soon after counts again (it used to be
            ignored for 2 minutes after a counted watch).
      v0.6  Day is read from the NPC's "Chocobo Status Report: Day #"
            line and keeps counting up daily from there.
      v0.5  First versioned release.
            - Panel shows only while talking to a raising NPC
              (Hantileon, Zopago, Pulonono); //brain mode always keeps it up.
            - Egg watches counted automatically from the egg's reaction
              after the NPC confirms the watch; "watched today" on the panel.
            - Coloured panel with stat bars (now vs target), stage countdown,
              care checklist, abilities, races and a next-step hint.
            - Compact view, per-character save files, draggable panel,
              debug mode and chat capture for troubleshooting.

    Each update adds 0.1 to the version and gets a line above.

    File layout (search for the section names):
      Defaults ................ everything saved per character
      Constants / State ....... stats, ranks, runtime variables
      Chat helpers, Table helpers and persistence, Utilities
                                save / load, the game day (Japanese midnight), age, stage
      Derived info for the panel care counts, energy, food, stat changes
      Stories and conditions .. story and condition lists from Valdimar
      Lost chocobo chick ...... owners per nation, clue reading
      Raising guide ........... the 4 phases, today's plan
      Chocobo cards ........... card decoding, riding speed / time, paddock
      Daily history and CSV ... snapshot per day, //brain export choco, next-step advice
      UI ...................... panel layout and drawing
      Commands ................ command helper functions
      Chat-detection state, NPC conversations, Debug log
      Feeding, walk and watch detection
      Chat parsing ............ every chat line is read here
      Help and the command handler (split in parts for Lua 5.1)
      Character loading ....... load / login / logout / every-frame refresh
      Visit reminder

    Commands (//brain or //carrottime):
      //brain help choco                      List commands
      //brain reload                    Save, then reload the addon (your data
                                      is kept per character)
      //brain mode npc | always         npc (default): the panel only appears while
                                      you talk to a chocobo raising NPC.
                                      always: the panel stays on screen.
      //brain show | hide | toggle      Show / hide the panel (in npc mode, show
                                      opens it until you hide it)
      //brain npc [add|remove <name>]   List / change the NPCs that open the panel
      //brain debug choco [on|off]            Record everything (chat lines, NPC
                                      menus, choices, trades) to a file in
                                      data/debug/ to send for troubleshooting
      //brain compact choco                   Toggle a smaller panel (stats + next step)
      //brain pos <x> <y>               Move the panel (or just drag it)
      //brain name <name>               Chocobo's name
      //brain stat <stat> <rank>        Record a current stat (F..SS, or the
                                      game's word: poor, average, ...)
      //brain target <stat> <rank>      Set a target rank for a stat
      //brain hatch <YYYY-MM-DD>        Hatch date (age is worked out from it)
      //brain age <days>                Set age by hand (clears hatch date)
      //brain watch                     Add one egg-phase watch (also counted
                                      automatically when you watch the egg)
      //brain watches <number>          Set the egg-phase watch count
      //brain stories                   All stories: ability, how to get, owned
      //brain story <name> [off]        Record a story key item by hand
      //brain conditions                All conditions, their effects and cures
      //brain chick                     Lost chick quest: clues and possible owners
      //brain chick <letter|race|job>   Add a clue by hand (e.g. chick merchant)
      //brain chick reset | done        Start over after a wrong owner / finish
      //brain feed                      Today's feedings (counted from trades)
      //brain feed <food> [n]           Add a feeding by hand (e.g. feed vomp 3)
      //brain unfeed <food> [n]         Take one back
      //brain food [name|inv|window]    What a food does (vomp, zegham, celerity,
                                      ...); inv = the foods you're carrying
      //brain scold                     Log a scold (Chick stage)
      //brain walk                      Log a short walk (Chick stage, 3 a day)
      //brain undo watch|scold|walk|compete [n]  Take one (or n) back off today
      //brain compete [n]               Log a Compete against others by hand
      //brain ability <name> [off]      Record a learned ability (or remove it)
      //brain care                      Today's care so far and time to reset
      //brain careplan [plan] [days]     Record the care plan you set at the trainer
      //brain careplans [plan]          What each care plan does to stats,
                                      affection and energy
      //brain history raise                   Last days and every stat rank change
      //brain finds choco | friends           Walk finds / walk friends (3 = a story)
      //brain reminder on|off           Visit reminder when care isn't done
      //brain note <text>               Add a note
      //brain notes [clear]             List / clear notes
      //brain race win | loss | place <n>
      //brain race history              Last 10 races and totals
      //brain status choco                    Summary in chat
      //brain guide [on|off]            Show the raising plan / show or hide it
                                      on the panel
      //brain guide phase <1-4>         Jump to a phase of the plan
      //brain guide ability <name>      Second ability: canter, gallop, auto-regen
      //brain energy                    Energy, walks / watches left, recovery rate
      //brain chatcolor <n>             Chat colour of the load message (207)
      //brain export choco                    Save the daily history to
                                      data/<Character>_history.csv
      //brain card [n]                  Read chocobo cards in your inventory /
                                      link card n to this chocobo
      //brain form                      Read the CRA Racing Form in your inventory
                                      into the Racing section (New form)
      //brain paddock                   Show the chocobo you're viewing in the
                                      Chocobo Circuit paddocks
      //brain newchoco confirm          Start a new chocobo by hand (stories, walk
                                      friends, abilities start over; old ones kept)
      //brain reset choco confirm             Wipe this character's chocobo data

    Stats: strength (str), endurance (end), discernment (dsc), receptivity (rcp)
    Care tasks: feed, exercise, outing, care, story

    This addon is a manual tracker and advisor. It does not read
    chocobo status directly from the game client.

    Data is saved per character in addons/BirdBrain/data/raising/<Character>.lua

    Credits: the chocobo card / paddock data layout and the riding speed
    and time formulas come from Ivaar's chococard addon
    (github.com/Ivaar/Windower-addons/tree/master/chococard).
]]

-- BirdBrain: CarrotTime 4.1, built in as BirdBrain's chocobo raising half.
-- Loaded by BirdBrain.lua with require('carrottime'); its commands come
-- through BirdBrain's //brain <command> (see the end of this file). Its data lives in
-- BirdBrain/data/raising/. Its panel is drawn by nui like BirdBrain's
-- (see nui_view.lua), with this text box as the fallback.
-- (No new top-level locals here: this file is at Lua's limit of 200.)

-- Windower libraries: texts draws the panel, packets reads NPC menu / trade packets.
local texts = require('texts')
local packets = require('packets')

------------------------------------------------------------------------
-- Defaults
------------------------------------------------------------------------

-- Everything saved per character, with its starting value. A save file from an older
-- version gets any missing keys filled in from here when it loads.
local defaults = {
    chocobo_name = 'My Chocobo',

    hatch_date = '',
    age_days = 0,

    egg_watches = 0,
    last_watch_date = '',

    racing_targets = {          -- follow the raising guide's phase (GUIDE_PHASES)
        strength = 'S',
        endurance = 'S',
        discernment = 'F',
        receptivity = 'F',
    },

    stats = {
        strength = 'F',
        endurance = 'F',
        discernment = 'F',
        receptivity = 'F',
    },

    abilities = {},
    care_log = {},

    -- From the NPC check-up
    food_level = '',
    food_date = '',
    likes = '',        -- [YYYY-MM-DD] = {watch = n, scold = n, ...}
    race_history = {},
    notes = {},

    -- NPCs that open the panel in "npc" mode (the VCS raising NPCs).
    raising_npcs = {'Hantileon', 'Zopago', 'Pulonono'},

    ui = {
        x = 200,
        y = 200,
        visible = true,     -- used in "always" mode
        compact = false,
        load_color = 207,   -- chat colour of the load message (matches BirdUp / InfoGear)
        mode = 'npc',       -- 'npc' or 'always'
        reminder = true,    -- remind when entering the trainer's town with care left
        guide = true,       -- show the raising plan on the panel
    },
    guide_phase = 1,        -- current phase of the raising guide (1-4)
    second_ability = 'Canter',  -- the guide's second ability next to Treasure Finder
    stories = {},           -- [story name] = date obtained
    nation = '',            -- where it's raised (from the raising NPC)
    conditions = {},        -- condition names from the last check-up
    conditions_date = '',
    lost_chick = {active = false, done = false, initial = '', race = '', gender = '', job = ''},
    care_plan = {name = '', start = '', days = 0},   -- the plan set at the trainer
    stat_changes = {},      -- [stat] = {from, to, date, day}: last rank change
    walk_finds = {},        -- [item] = times found on walks
    competitions = {won = 0, lost = 0},   -- Compete against others, all time
    energy = false,         -- last energy reading {value = 0-100, time = os.time()}
    energy_stats = {        -- learned from results; seeded from Valdimar's logs
        walk_ok_min = 47,       -- lowest energy a walk has gone through at
        walk_refused_max = 27,  -- highest energy a walk has been refused at
        walk_cost = 23.5,       -- average energy a walk uses
        watch_cost = 3.2,       -- average energy a watch uses
        rate = 1.37,            -- energy recovered per hour (measured between visits)
    },
    friends = {},           -- [name] = meetings on walks (3 = a story)
    friend_walk = {},       -- 1.8: [name] = 'short' | 'regular' | 'long', the walk it was met on
    learned_walk_options = {},  -- walk menu choices learned at other trainers
    history = {},           -- [YYYY-MM-DD] = snapshot of the day (see snapshot_today)
    card = false,           -- last read of this chocobo's card (see read_card)
    card_fingerprint = '',  -- which inventory card belongs to this chocobo
}

------------------------------------------------------------------------
-- Constants
------------------------------------------------------------------------

-- The four chocobo stats, in panel order.
local STAT_NAMES = {'strength', 'endurance', 'discernment', 'receptivity'}

-- Display names for the stats.
local STAT_LABELS = {
    strength = 'Strength',
    endurance = 'Endurance',
    discernment = 'Discernment',
    receptivity = 'Receptivity',
}

-- Short names accepted in commands (//brain stat str average).
local STAT_ALIASES = {
    str = 'strength', strength = 'strength',
    ['end'] = 'endurance', endurance = 'endurance',
    dsc = 'discernment', dis = 'discernment', discernment = 'discernment',
    rcp = 'receptivity', rec = 'receptivity', receptivity = 'receptivity',
}

-- Stat ranks, lowest to highest (each is 32 points of 0-255).
local RANKS = {'F', 'E', 'D', 'C', 'B', 'A', 'S', 'SS'}

-- The game's words for each rank (shown when checking on the chocobo).
local RANK_WORD = {
    F = 'Poor', E = 'Substandard', D = 'A bit deficient', C = 'Average',
    B = 'Better than average', A = 'Impressive', S = 'Outstanding', SS = 'First-Class',
}
-- Reverse lookup: the game's word (lower case) -> rank letter.
local WORD_RANK = {}
for rank, word in pairs(RANK_WORD) do
    WORD_RANK[word:lower()] = rank
end
WORD_RANK['oustanding'] = 'S'       -- common misspelling

-- "Poor | F": the game's word, then the letter.
local function rank_text(rank)
    return (RANK_WORD[rank] or '?') .. ' | ' .. tostring(rank)
end
WORD_RANK['first class'] = 'SS'
-- Rank letter -> 1..8, for comparing ranks.
local RANK_VALUE = {}
for i, rank in ipairs(RANKS) do
    RANK_VALUE[rank] = i
end

------------------------------------------------------------------------
-- State
------------------------------------------------------------------------

local settings          -- current character's data
local char_name         -- nil until logged in
local ui                -- texts object
local talking = false   -- currently in a conversation with a raising NPC
local talking_since = 0  -- os.time() talking last started / stopped
local peek = false      -- panel opened by hand while in npc mode
local peek_until = 0    -- os.clock() until which a reminder shows the panel
local debug = false     -- //brain debug choco: record everything to data/debug/<time>.txt
local debug_path = nil  -- the current debug log file
local event_npc = nil   -- name of the NPC the current conversation started with

------------------------------------------------------------------------
-- Chat helpers
------------------------------------------------------------------------

-- 1.30 (Valdimar): BirdBrain's lines during a check-up are held and given together once the
-- check-up is over (the next menu choice, the end of the conversation, or 90 s), so they're
-- the newest lines in the chat log. Global CT_HOLD (the 200-local limit).
CT_HOLD = {on = false, lines = {}, at = 0}
function CT_HOLD.start()
    CT_HOLD.on, CT_HOLD.at = true, os.clock()
end
function CT_HOLD.flush()
    CT_HOLD.on = false
    local lines = CT_HOLD.lines
    CT_HOLD.lines = {}
    for _, l in ipairs(lines) do windower.add_to_chat(l[1], l[2]) end
end
-- Only lines written while reading the trainer's chat (CT_HOLD.text, set around the
-- incoming text handlers) or the affection line after it (CT_HOLD.force) are held, so
-- replies to commands you type still come straight away.
function CT_HOLD.chat(colour, text)
    if CT_HOLD.on and (CT_HOLD.text or CT_HOLD.force) then
        CT_HOLD.lines[#CT_HOLD.lines + 1] = {colour, text}
        return
    end
    windower.add_to_chat(colour, text)
end
windower.register_event('incoming text', function() CT_HOLD.text = true end)
windower.register_event('outgoing chunk', function(id)
    -- a menu choice after the check-up began: it's over
    if id == 0x05B and CT_HOLD.on and os.clock() - CT_HOLD.at > 0.5 then CT_HOLD.flush() end
end)
windower.register_event('prerender', function()
    if not CT_HOLD.on then return end
    local p = windower.ffxi.get_player()
    if (p and p.status ~= 4) or os.clock() - CT_HOLD.at > 90 then CT_HOLD.flush() end
end)

-- Chat helpers: say() for normal messages (colour 200), err() for problems (colour 123).
local function say(msg)
    CT_HOLD.chat(200, '[BirdBrain] ' .. msg)
end

-- Error / warning message in chat (red-ish colour 123).
local function err(msg)
    CT_HOLD.chat(123, '[BirdBrain] ' .. msg)
end

-- BirdBrain: racer cards at the Chocobo Circuit (racers.lua) and their database
RACERS.setup({path = windower.addon_path .. 'data/raising/racers.lua', say = say,
               rank = function(word) return WORD_RANK[word] end})

------------------------------------------------------------------------
-- Table helpers and persistence
------------------------------------------------------------------------

-- Copy a table and everything inside it (so defaults are never shared or changed).
local function deep_copy(t)
    if type(t) ~= 'table' then
        return t
    end
    local r = {}
    for k, v in pairs(t) do
        r[k] = deep_copy(v)
    end
    return r
end

-- Fill missing keys in `t` from `def`, recursively (keeps user values).
local function fill_defaults(t, def)
    for k, v in pairs(def) do
        if t[k] == nil then
            t[k] = deep_copy(v)
        elseif type(v) == 'table' and type(t[k]) == 'table' then
            fill_defaults(t[k], v)
        end
    end
    return t
end

-- Turn a Lua value into Lua source text, used to write data/<Character>.lua.
-- Arrays first (in order), then the other keys sorted, so the file is stable between saves.
local function serialize(value, indent)
    indent = indent or ''
    local kind = type(value)

    if kind == 'string' then
        return string.format('%q', value)
    elseif kind == 'number' or kind == 'boolean' then
        return tostring(value)
    elseif kind ~= 'table' then
        return 'nil'
    end

    local inner = indent .. '    '
    local lines = {'{'}

    -- Array part first, in order.
    local n = #value
    for i = 1, n do
        lines[#lines + 1] = inner .. serialize(value[i], inner) .. ','
    end

    -- Then the remaining keys, sorted so the file is stable.
    local keys = {}
    for k in pairs(value) do
        if not (type(k) == 'number' and k >= 1 and k <= n and k == math.floor(k)) then
            keys[#keys + 1] = k
        end
    end
    table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)

    for _, k in ipairs(keys) do
        local key
        if type(k) == 'string' and k:match('^[%a_][%w_]*$') then
            key = k
        else
            key = '[' .. serialize(k) .. ']'
        end
        lines[#lines + 1] = inner .. key .. ' = ' .. serialize(value[k], inner) .. ','
    end

    lines[#lines + 1] = indent .. '}'
    return table.concat(lines, '\n')
end

-- Path of this character's save file: addons/BirdBrain/data/raising/<Character>.lua.
local function data_path(name)
    return windower.addon_path .. 'data/raising/' .. name .. '.lua'
end

local history_hook      -- set later: records today's snapshot before saving
local debug_log_hook    -- set later: writes a line to the debug file

-- Write this character's data to disk. Records today's history snapshot first
-- (history_hook) so the daily history is always up to date.
local function save()
    if not char_name or not settings then
        return
    end
    if history_hook then
        history_hook()
    end

    local dir = windower.addon_path .. 'data/raising/'
    if not windower.dir_exists(dir) then
        windower.create_dir(dir)
    end

    local f, e = io.open(data_path(char_name), 'w')
    if not f then
        err('could not save data (' .. tostring(e) .. ').')
        return
    end
    f:write('-- BirdBrain chocobo raising data for ' .. char_name .. '\n')
    f:write('return ' .. serialize(settings) .. '\n')
    f:close()
end

-- Read a character's save file. A missing or damaged file starts fresh; any setting
-- added in a newer version is filled in from `defaults`.
local function load_data(name)
    local path = data_path(name)
    local loaded

    if windower.file_exists(path) then
        local chunk, e = loadfile(path)
        if chunk then
            local ok, result = pcall(chunk)
            if ok and type(result) == 'table' then
                loaded = result
            else
                err('data file for ' .. name .. ' is damaged; starting fresh.')
            end
        else
            err('could not read data file (' .. tostring(e) .. '); starting fresh.')
        end
    end

    return fill_defaults(loaded or {}, defaults)
end

------------------------------------------------------------------------
-- Utilities
------------------------------------------------------------------------

-- Lower-case any value as a string (nil -> '').
local function lower(value)
    return tostring(value or ''):lower()
end

-- A whole number 0 or above, or nil (for commands that take a count).
local function valid_number(value)
    local number = tonumber(value)
    if number and number >= 0 and number == math.floor(number) then
        return number
    end
    return nil
end

-- The game's day: it resets at Japanese midnight (15:00 UTC, 10 AM Eastern
-- standard time), so "today" is the date in Japan.
local function today()
    return os.date('!%Y-%m-%d', os.time() + 9 * 3600)
end

-- Seconds until the next reset.
local function seconds_to_reset()
    local t = os.time() + 9 * 3600
    local h, m, sec = tonumber(os.date('!%H', t)), tonumber(os.date('!%M', t)), tonumber(os.date('!%S', t))
    return 86400 - (h * 3600 + m * 60 + sec)
end

-- 'YYYY-MM-DD' -> os.time at noon that day (noon avoids daylight-saving edge cases).
local function date_to_time(date_string)
    if type(date_string) ~= 'string' then
        return nil
    end

    local year, month, day = date_string:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)$')
    if not year then
        return nil
    end

    year, month, day = tonumber(year), tonumber(month), tonumber(day)
    if month < 1 or month > 12 or day < 1 or day > 31 then
        return nil
    end

    return os.time({year = year, month = month, day = day, hour = 12, min = 0, sec = 0})
end

-- The chocobo's age in days: worked out from the hatch date (which the status report
-- sets), or the age typed with //brain age when there's no hatch date.
local function current_age()
    local hatch_time = date_to_time(settings.hatch_date)
    if hatch_time then
        local now = date_to_time(today())
        return math.max(0, math.floor((now - hatch_time) / 86400 + 0.5))
    end
    return tonumber(settings.age_days) or 0
end

-- Growth stage from the age: Egg (0-3), Chick (4-18), Adolescent (19-28), Adult (29-128),
-- Retired (129+).
local function current_stage()
    local age = current_age()

    if age < 4 then
        return 'Egg'
    elseif age < 19 then
        return 'Chick'
    elseif age < 29 then
        return 'Adolescent'
    elseif age < 129 then
        return 'Adult'
    end
    return 'Retired'
end

-- Accepts a letter (F..SS, SSS is treated as SS) or the game's word ('Poor', 'Average')
-- and returns the letter, or nil.
local function normalize_rank(rank)
    local word = tostring(rank or ''):lower():gsub('^%s+', ''):gsub('[%s%.!]+$', '')
    if WORD_RANK[word] then
        return WORD_RANK[word]
    end
    rank = tostring(rank or ''):upper()
    if rank == 'SSS' then
        return 'SS'
    end
    if RANK_VALUE[rank] then
        return rank
    end
    return nil
end

-- 'str', 'end', 'dsc', 'rcp' or the full name -> the full stat name.
local function normalize_stat(stat)
    return STAT_ALIASES[lower(stat)]
end

-- Rank -> 1 (F) .. 8 (SS), for comparing ranks.
local function rank_value(rank)
    return RANK_VALUE[normalize_rank(rank) or 'F'] or 1
end

-- 'a, b, c', or 'None recorded' for an empty list.
local function format_list(items)
    if not items or #items == 0 then
        return 'None recorded'
    end
    return table.concat(items, ', ')
end

-- 'treasure finder' -> 'Treasure Finder'.
local function title_case(s)
    return (tostring(s):gsub('(%a)([%w\']*)', function(a, b)
        return a:upper() .. b:lower()
    end))
end

------------------------------------------------------------------------
-- Derived info for the panel
------------------------------------------------------------------------

-- Learned abilities, sorted, as a list.
local function active_abilities()
    local result = {}
    for ability, learned in pairs(settings.abilities) do
        if learned then
            result[#result + 1] = ability
        end
    end
    table.sort(result)
    return result
end

-- Care you give at the raising NPC, counted per day.
local CARE_ACTIONS = {'watch', 'scold', 'walk'}
-- How each care action is named in chat.
local CARE_LABEL = {watch = 'watch', scold = 'scold', walk = 'walk', compete = 'competition', story = 'story'}
local CARE_LIMIT = {}                -- no fixed limits: energy decides (see energy_out)

-- Daily limit for an action at the current stage (nil = no known limit).
local function care_limit(action)
    if current_stage() == 'Chick' then
        return CARE_LIMIT[action]
    end
    return nil
end

-- The NPC said "needs more energy" for this action today.
local function energy_out(action)
    local t = settings.care_log[today()]
    return t and t[action .. '_out'] == true or false
end

-- Today's entry in the care log ({walk = n, watch = n, scold = n, fed = {...}, ...}).
local function care_today()
    return settings.care_log[today()] or {}
end

-- How many times an action (walk / watch / scold) was done today.
local function care_count(action)
    return tonumber(care_today()[action]) or 0
end

-- Egg stage: has the egg been watched today?
local function watched_today()
    return care_count('watch') > 0 or settings.last_watch_date == today()
end

-- Foods a raising NPC accepts (in-game item names).
local FOODS = {
    'Gysahl Greens', 'Sharug Greens', 'Azouph Greens',                 -- affection
    'Vomp Carrot', 'Zegham Carrot', "San d'Orian Carrot",              -- stats
    'Carrot Paste', 'Herb Paste', 'Vegetable Paste', 'Worm Paste',     -- chick food
    'Gausebit Wildgrass', 'Tokopekko Wildgrass', 'Garidav Wildgrass',  -- medicine
    'Cupid Worm', 'Gregarious Worm', 'Parasite Worm',                  -- worms
    'Chocolixir', 'Hi-Chocolixir', 'Celerity Salad', 'Tornado Salad',  -- energy / cures
    'Potion', 'Chocotonic', 'Lethe Potage', 'Lethe Consomme',
}
-- Lower-case food name -> proper name, for matching chat text and commands.
local FOOD_BY_LOWER = {}
for _, f in ipairs(FOODS) do
    FOOD_BY_LOWER[f:lower()] = f
end

-- Food names, longest first, so "hi-chocolixir" is found before "chocolixir".
local FOODS_LONGEST = {}
for _, f in ipairs(FOODS) do
    FOODS_LONGEST[#FOODS_LONGEST + 1] = f
end
table.sort(FOODS_LONGEST, function(a, b) return #a > #b end)

-- Find a food named anywhere in chat text. The game uses item log names, which
-- can have a measure word in front ("a bunch of gysahl greens", "a ball of herb
-- paste", "a clump of Tokopekko wildgrass") or be plural ("3 Vomp carrots").
-- Returns the food and how many (a leading number, else 1).
function FOOD_BY_LOWER.find_in(text)
    local low = tostring(text or ''):lower()
    for _, f in ipairs(FOODS_LONGEST) do
        if low:find(f:lower(), 1, true) then
            return f, tonumber(low:match('^%s*(%d+)%s')) or 1
        end
    end
    return nil
end

-- What each food does for a chocobo (//brain food <name>). 0.50: every food has its
-- own stats / aff (affection) / energy / hunger lines, '-' where it does nothing, and
-- `seen` for what players measured. Sources: BG-Wiki's Chocobo Raising page, Ninian's
-- raising guide v2 (FFXIAH, with FFXIclopedia's notes) and the FFXIAH "Demystifying
-- Chocobo Raising Plans and Food" thread (2025-26). Food stat changes are small at best:
-- in that thread most feeds changed no stat at all. `fills` = how many fill a starving
-- chocobo. `plan` ties it to the raising guide.
local FOOD_INFO = {
    ['Gysahl Greens'] = {kind = 'Greens', effect = 'Fills (moderate), small boost to affection.',
        stats = '-', aff = 'up, small', energy = '-', hunger = 'moderate; 3 fill a starving chocobo',
        note = 'Each chocobo has a favourite green it eats in one gulp. Two greens in a day can make it sick the next day.'},
    ['Sharug Greens'] = {kind = 'Greens', effect = 'Fills (moderate), big boost to affection, slight STR/END.',
        stats = 'STR/END up slightly (Ninian)', aff = 'up, large', energy = '-', hunger = 'moderate; 4 fill a starving chocobo',
        note = 'Two greens in a day can make it sick the next day.',
        plan = 'Keep affection high: care plans work better with high affection.'},
    ['Azouph Greens'] = {kind = 'Greens', effect = 'Fills the most, big boost to affection, slight DSC/RCP.',
        stats = 'DSC/RCP up slightly (Ninian)', aff = 'up, large', energy = '-', hunger = 'most filling; 2 fill a starving chocobo',
        note = 'A good filler when you run short of carrots; 300 cruor in Abyssea. Two greens in a day can make it sick the next day.',
        plan = 'Keep affection high: care plans work better with high affection.'},
    ['Vomp Carrot'] = {kind = 'Carrot', effect = 'Fills, small boost to Strength and Endurance.',
        stats = 'STR/END up, small (about +0.5 a carrot, Ninian)', aff = '-', energy = '-', hunger = '3 fill a starving chocobo',
        seen = 'one tester +2 STR from 1 carrot, then nothing from 4 more; another +2 STR over 3; a red feed once raised STR and lowered RCP.',
        plan = 'Phase 1 (build STR/END): 3 a day. Not useful for DSC/RCP.'},
    ['Zegham Carrot'] = {kind = 'Carrot', effect = 'Fills, small boost to Discernment and Receptivity.',
        stats = 'DSC/RCP up, small (about +0.5 a carrot, Ninian)', aff = '-', energy = '-', hunger = '3 fill a starving chocobo',
        seen = '3 carrots changed nothing; four birds fed them 1-2 weeks never moved a rank (maybe needs a DSC/RCP care plan).',
        plan = 'Phases 2-3 (trade STR/END for DSC/RCP). Skip it in phase 1.'},
    ["San d'Orian Carrot"] = {kind = 'Carrot', effect = 'Fills; sources disagree on stats.',
        stats = 'BG-Wiki / JP wiki: all four up, small; FFXIclopedia: END +1, STR -1', aff = '-', energy = '-',
        hunger = '3 fill a starving chocobo', note = 'Unclear: Ninian suggests caution.'},
    ['Carrot Paste'] = {kind = 'Paste (chick food)', effect = 'Fills fast, boost to Strength and Endurance, lowers DSC.',
        stats = 'STR/END up, DSC down (Ninian)', aff = 'down if not a chick', energy = '-', hunger = 'fills fast as a chick, less as it grows',
        plan = 'Phase 1 as a chick (STR/END).'},
    ['Herb Paste'] = {kind = 'Paste (chick food)', effect = 'Fills, helps cure illness.',
        stats = '-', aff = 'down if not a chick', energy = '-', hunger = 'fills well as a chick, less as it grows'},
    ['Vegetable Paste'] = {kind = 'Paste (chick food)', effect = 'Fills, boost to Discernment and Receptivity.',
        stats = 'DSC/RCP up (BG-Wiki; Ninian lists affection instead)', aff = 'up (Ninian); down if not a chick', energy = '-',
        hunger = 'fills well as a chick, less as it grows', plan = 'DSC/RCP as a chick; not in phase 1.'},
    ['Worm Paste'] = {kind = 'Paste (chick food)', effect = 'Fills, raises energy and affection a lot, lowers stats.',
        stats = 'down', aff = 'up, large (down if not a chick)', energy = 'up', hunger = 'fills well as a chick, less as it grows',
        note = 'Also heals it slightly.'},
    ['Gausebit Wildgrass'] = {kind = 'Medicine', effect = 'Heals wounds (cures Injured).',
        stats = '-', aff = '-', energy = '-', hunger = '-',
        note = 'Chocobos don\'t like medicine. Given to a full chocobo it does nothing and is lost. Shows up the next day.'},
    ['Tokopekko Wildgrass'] = {kind = 'Medicine', effect = 'Cures illness (Minor and Serious Illness).',
        stats = '-', aff = '-', energy = '-', hunger = '-',
        note = 'Chocobos don\'t like medicine. Given to a full chocobo it does nothing and is lost. Shows up the next day.'},
    ['Garidav Wildgrass'] = {kind = 'Medicine', effect = 'Cures a stomachache.',
        stats = '-', aff = '-', energy = '-', hunger = '-',
        note = 'Rarely needed if you don\'t overfeed. Given to a full chocobo it does nothing and is lost.'},
    ['Cupid Worm'] = {kind = 'Worm', effect = 'Raises affection a lot (about 3 levels), lowers one stat a lot.',
        stats = 'one stat down a lot (one of the highest, Ninian)', aff = 'up, about 3 levels', energy = '-', hunger = '-',
        note = 'No effect if the chocobo is perky or in high spirits. Only for a neglected bird.',
        plan = 'Avoid unless it may run away: it costs your best stat.'},
    ['Gregarious Worm'] = {kind = 'Worm', effect = 'Restores about 25% energy.',
        stats = '-', aff = '-', energy = 'up, about 25%', hunger = 'fills it completely',
        note = 'A Chocolixir does more.'},
    ['Parasite Worm'] = {kind = 'Worm', effect = 'Makes it hungrier and lowers one stat slightly.',
        stats = 'one random stat down slightly', aff = '-', energy = '-', hunger = 'hungrier: it can eat more',
        note = 'Changes one colour (DNA) value at random.'},
    ['Chocolixir'] = {kind = 'Energy', effect = 'Refills energy to full.',
        stats = '-', aff = '-', energy = 'refills to full', hunger = '2 fill a starving chocobo; none if completely full',
        note = 'Ninian: also cures status ailments. One, spend the energy, another = extra care in a day.'},
    ['Hi-Chocolixir'] = {kind = 'Energy', effect = 'A high-grade Chocolixir: refills energy.',
        stats = '-', aff = '-', energy = 'refills (not documented beyond the Chocolixir)', hunger = 'not documented',
        note = 'No wiki or player data. 75 chocobucks.'},
    ['Chocotonic'] = {kind = 'Stimulant', effect = 'Wakes a sleeping chocobo and restores stamina, lowers affection slightly.',
        stats = '-', aff = 'down, slight', energy = 'stamina restored on use', hunger = '-',
        note = 'Works at once (other foods show up the next day).'},
    ['Celerity Salad'] = {kind = 'Salad', effect = 'Cures many conditions (In Love too), slight DSC, raises affection.',
        stats = 'DSC up slightly (wikis; FFXIclopedia +4); players saw little or none', aff = 'up (players)', energy = '-', hunger = '-',
        seen = 'with Tornado Salads: no stat change, affection up a level (to regards you as a parent); cured bored, sick and hurt.',
        note = 'Also restores some HP. 50 chocobucks.'},
    ['Tornado Salad'] = {kind = 'Salad', effect = 'Raises affection, cures conditions (players; the wiki has no effect).',
        stats = 'none seen', aff = 'up (players)', energy = '-', hunger = '-',
        seen = '2 Tornado + 1 Celerity: no stat change, affection up a level; cured bored, sick, hurt, maybe spoiled.',
        note = 'Doesn\'t restore the chocobo\'s HP. 75 chocobucks.'},
    ['Potion'] = {kind = 'Other', effect = 'No known raising benefit.',
        stats = '-', aff = '-', energy = '-', hunger = '-',
        note = 'Force-feeding food, potions or other items does nothing useful and can give it a stomachache.'},
    ['Lethe Potage'] = {kind = 'Soup', effect = 'Erases learned abilities.',
        stats = '-', aff = '-', energy = '-', hunger = '-',
        note = '1-6 needed, works at once. An erased ability can\'t be learned again from its story unless born with it.',
        plan = 'Never in phases 3-4: it wipes the abilities you\'re learning.'},
    ['Lethe Consomme'] = {kind = 'Soup', effect = 'Erases learned abilities.',
        stats = '-', aff = '-', energy = '-', hunger = '-',
        note = '1-6 needed, works at once. An erased ability can\'t be learned again from its story unless born with it.',
        plan = 'Never in phases 3-4: it wipes the abilities you\'re learning.'},
}

-- Match typed text ("vomp", "azouph greens") to a food name.
local function find_food(text)
    text = tostring(text or ''):lower():gsub('^%s+', ''):gsub('%s+$', '')
    if text == '' then
        return nil
    end
    if type(FOOD_BY_LOWER[text]) == 'string' then
        return FOOD_BY_LOWER[text]
    end
    for _, f in ipairs(FOODS) do
        if f:lower():sub(1, #text) == text then
            return f
        end
    end
    -- Any word of the name ("celerity", "potage", "salad" -> the first salad).
    for _, f in ipairs(FOODS) do
        if f:lower():find(text, 1, true) then
            return f
        end
    end
    return nil
end

-- Today's feedings: {['Vomp Carrot'] = 3, ...}.
local function fed_today()
    return care_today().fed or {}
end

-- Feedings today: of one food, or of everything when `name` is nil.
local function fed_count(name)
    local t = fed_today()
    if name then
        return tonumber(t[name]) or 0
    end
    local n = 0
    for _, v in pairs(t) do
        n = n + (tonumber(v) or 0)
    end
    return n
end

-- "Vomp Carrot x3, Azouph Greens x1"
-- The last check-up said "completely full": more food today is force-feeding.
local function full_today()
    return settings.food_date == today() and settings.food_level:lower():find('completely full', 1, true) ~= nil
end

------------------------------------------------------------------------
-- Energy (0-100). The trainer's menu data carries the exact value; walks
-- cost ~23-24 (regular ~31, long ~47) and watches ~3-4.
-- v3.8: an adult's energy starts each game day at the same value whatever
-- the time (87 on 2026-11-28 and 2026-12-05, both with Carry Packages): it
-- seems to refill at the daily reset, minus the care plan's energy cost. So
-- the first menu reading of a day is learned per care plan (energy_stats.start)
-- and used as the estimate for a new day. Within a day it doesn't recover.
-- Without a learned start (a chick, a new plan), the old hourly recovery
-- estimate is used.
------------------------------------------------------------------------

-- Energy now: the last reading, or an estimate if it's older than a few minutes.
-- Returns value, estimated (or nil).
local function energy_now()
    local e = settings.energy
    if not e then
        return nil
    end
    local hours = (os.time() - e.time) / 3600
    if hours < 0.05 then
        return e.value, false
    end
    local st = settings.energy_stats
    local read_day = e.day or os.date('!%Y-%m-%d', e.time + 9 * 3600)
    if read_day == today() then
        return e.value, true                -- no recovery within a game day
    end
    local plan = settings.care_plan and settings.care_plan.name or ''
    local start = type(st.start) == 'table' and tonumber(st.start[plan ~= '' and plan or 'none'])
    if start then
        return start, true
    end
    local rate = tonumber(st.rate) or 0
    return math.min(100, math.floor(e.value + rate * hours)), true
end

-- Can it walk at this energy? 'yes', 'no', or 'maybe' (between the learned limits).
local function walk_status(e)
    local st = settings.energy_stats
    if e >= st.walk_ok_min then
        return 'yes'
    elseif e <= st.walk_refused_max then
        return 'no'
    end
    return 'maybe'
end

-- Walks possible from this energy (each walk uses walk_cost).
local function walks_left(e)
    local st = settings.energy_stats
    if walk_status(e) ~= 'yes' then
        return 0
    end
    return 1 + math.floor((e - st.walk_ok_min) / st.walk_cost)
end

-- The least energy a watch needs: one more than the highest energy a watch was
-- refused at (v4.1; refused at 3 on 2026-12-09, worked at 4 on 2026-12-05), at
-- least 3 before any refusal is seen.
local function watch_min()
    return math.max(3, (tonumber(settings.energy_stats.watch_refused_max) or 2) + 1)
end

-- Watches possible from this energy (each uses watch_cost); 0 once today's
-- watch was refused for energy.
local function watches_left(e)
    local min = watch_min()
    if energy_out('watch') or e < min then
        return 0
    end
    return math.floor((e - min) / settings.energy_stats.watch_cost) + 1
end

-- No more walks today: refused for energy, or too little energy for one.
local function walks_blocked()
    if energy_out('walk') then
        return true
    end
    local e = energy_now()
    return e ~= nil and walk_status(e) == 'no'
end

-- No more watches today: refused, or too little energy for one.
local function watches_blocked()
    if energy_out('watch') then
        return true
    end
    local e = energy_now()
    return e ~= nil and watches_left(e) == 0
end

-- Remember a stat's rank change for the panel marker and //brain history raise.
local function note_stat_change(stat, old, new)
    if old and new and old ~= new then
        settings.stat_changes[stat] = {from = old, to = new, date = today(), day = current_age()}
    end
end

-- '^' / 'v' when a stat changed rank in the last 2 game days.
local function stat_marker(stat)
    local ch = settings.stat_changes[stat]
    if not ch or not ch.date then
        return nil
    end
    local age = (date_to_time(today()) - date_to_time(ch.date)) / 86400
    if age > 1.5 then
        return nil
    end
    return rank_value(ch.to) > rank_value(ch.from) and '^' or 'v'
end

-- Feedings as text: 'Vomp Carrot x3, Azouph Greens x1'.
local function fed_text(t)
    t = t or fed_today()
    local names = {}
    for name in pairs(t) do
        names[#names + 1] = name
    end
    table.sort(names)
    local parts = {}
    for _, name in ipairs(names) do
        parts[#parts + 1] = name .. ' x' .. t[name]
    end
    return table.concat(parts, ', ')
end

------------------------------------------------------------------------
-- Stories (key items that teach abilities) and conditions.
-- From Valdimar's choco_stories / choco_conditions lists.
------------------------------------------------------------------------

-- Which nation each raising NPC is in (decides story walk types and owner lists).
local NPC_NATION = {zopago = 'Bastok', hantileon = "San d'Oria", pulonono = 'Windurst'}

-- The six stories: the ability each teaches, who tells it, and how to get it in each
-- nation ('all' = same everywhere).
local STORIES = {
    {key = 'happy', name = 'Story of a happy chocobo', ability = 'Auto-Regen', teller = 'Bashraf',
        how = {all = 'Win "Compete Against Others" 3 times'}},
    {key = 'youthful', name = 'Story of a youthful chocobo', ability = 'Bore', teller = 'Pulonono',
        how = {Bastok = 'Long walk', ["San d'Oria"] = 'Regular walk', Windurst = 'Short walk'}},
    {key = 'worrisome', name = 'Story of a worrisome chocobo', ability = 'Burrow', teller = 'Zopago',
        how = {Bastok = 'Short walk', ["San d'Oria"] = 'Regular walk', Windurst = 'Long walk'}},
    {key = 'curious', name = 'Story of a curious chocobo', ability = 'Canter', teller = 'Brutus',
        how = {all = 'Long walk'}},
    {key = 'impatient', name = 'Story of an impatient chocobo', ability = 'Gallop', teller = 'Hantileon',
        how = {Bastok = 'Regular walk', ["San d'Oria"] = 'Short walk', Windurst = 'Regular walk'}},
    {key = 'diligent', name = 'Story of a diligent chocobo', ability = 'Treasure Finder',
        teller = 'Owner of Lost Chick', how = {all = 'Lost chick quest'}},
}
-- An ability the plan won't teach: one that isn't among the two picked (0.45; before,
-- Burrow and Bore were always skipped as "junk", but Bore adds crystals, logs and ores).
local SKIP_ABILITY = setmetatable({}, {__index = function(_, ability) return CT_PICK.skip(ability) end})
-- Every ability a raised chocobo can learn (for reading the check-up).
local ABILITY_NAMES = {'Treasure Finder', 'Auto-Regen', 'Gallop', 'Canter', 'Burrow', 'Bore'}

-- The story that teaches an ability ('Canter' -> Story of a curious chocobo).
local function story_for_ability(ability)
    for _, st in ipairs(STORIES) do
        if st.ability:lower() == tostring(ability):lower() then
            return st
        end
    end
end

-- "worrisome", "story of a worrisome chocobo", "burrow" -> the story
local function find_story(text)
    text = tostring(text or ''):lower():gsub('^%s+', ''):gsub('[%s%.!]+$', '')
    if text == '' then
        return nil
    end
    for _, st in ipairs(STORIES) do
        if st.key == text or st.name:lower() == text or st.ability:lower() == text
            or st.key:sub(1, #text) == text then
            return st
        end
    end
end

-- Does the player hold this story key item?
local function has_story(st)
    return settings.stories[st.name] ~= nil
end

-- How to get a story where you're raising (the nation comes from the raising NPC).
local function story_how(st)
    if st.how.all then
        return st.how.all
    end
    local nation = settings.nation ~= '' and settings.nation or nil
    if nation and st.how[nation] then
        return st.how[nation] .. ' (' .. nation .. ')'
    end
    local parts = {}
    for _, n in ipairs({'Bastok', "San d'Oria", 'Windurst'}) do
        parts[#parts + 1] = n .. ': ' .. st.how[n]
    end
    return table.concat(parts, '; ')
end

-- Every condition: kind, effect, cure, and the words that show it in the check-up
-- (`match`). Good conditions have good = true and no cure.
local CONDITIONS = {
    {name = 'Injured', kind = 'Physical', effect = 'Physical care plans less effective',
        cure = 'Feed Gausebit Wildgrass', match = {'injur', 'wound'}},
    {name = 'Stomachache', kind = 'Physical', effect = 'Physical care plans less effective',
        cure = 'Feed Garidav Wildgrass', match = {'stomach'}},
    {name = 'Minor Illness', kind = 'Physical', effect = 'Physical care plans less effective',
        cure = 'Feed Tokopekko Wildgrass or Celerity Salad', short = 'Feed Tokopekko Wildgrass',
        match = {'minor illness', 'slightly ill', 'a little sick', 'a bit sick'}},
    {name = 'Serious Illness', kind = 'Physical', effect = 'Physical care plans less effective',
        cure = 'Feed Tokopekko Wildgrass or Celerity Salad', short = 'Feed Tokopekko Wildgrass',
        match = {'serious illness', 'seriously ill', 'very sick'}},
    {name = 'Bursting with Vitality', kind = 'Physical', good = true,
        effect = 'Physical plans more effective; better chance to learn from "Tell a Story"',
        match = {'bursting with vitality'}},
    {name = 'Depressed', kind = 'Emotional', effect = 'Care plans less effective',
        cure = 'Raise affection: Sharug or Azouph Greens, watches, walks',
        short = 'Raise affection: feed Sharug Greens, watch over it', match = {'depress'}},
    {name = 'Happiness', kind = 'Emotional', good = true,
        effect = 'Care plans more effective; Vitality / Intelligence more likely',
        match = {'extremely happy', 'happiness'}},
    {name = 'Bored and Restless', kind = 'Mental', effect = 'Mental care plans less effective',
        cure = 'Compete against others', match = {'bored', 'restless'}},
    {name = 'Spoiled', kind = 'Mental', effect = 'Mental care plans less effective',
        cure = 'Scold it', match = {'spoiled'}},
    {name = 'In Love', kind = 'Mental', effect = 'Mental care plans sometimes less (or more) effective',
        cure = 'Feed Celerity Salad', match = {'in love'}},
    {name = 'Sparkling with Intelligence', kind = 'Mental', good = true,
        effect = 'Mental plans more effective; better chance to learn from "Tell a Story"',
        match = {'sparkling with intelligence'}},
    {name = 'Crying at Night', kind = 'Other', effect = 'Not harmful: part of the Chocobo Whistle quest',
        cure = 'Carry the White Handkerchief, then return it to the trainer', short = 'Carry the White Handkerchief',
        match = {'crying at night', 'cries at night'}},
    {name = 'Asleep', kind = 'Stops development', effect = 'Care plans cannot be used',
        cure = 'Feed Chocotonic', match = {'asleep', 'fast sleep'}},
    {name = 'Run Away', kind = 'Stops development', effect = 'Care plans cannot be used',
        cure = 'Wait for its return', match = {'run away', 'ran away', 'runaway'}},
}
-- Condition name -> its entry.
local CONDITION_BY_NAME = {}
for _, c in ipairs(CONDITIONS) do
    CONDITION_BY_NAME[c.name] = c
end

------------------------------------------------------------------------
-- Lost chocobo chick mini-quest (owner lists from BG-Wiki). A short walk
-- turns up a lost chick; take it home, then later short walks give clues
-- from the trainer: the owner's first letter, race and gender, and job.
-- Ask the matching NPC: the right owner gives Story of a diligent chocobo
-- (Treasure Finder). A wrong guess means starting over at the trainer.
------------------------------------------------------------------------

-- Possible owners per nation: name, first letter, race, gender, job, map position.
local CHICK_OWNERS = {
    Bastok = {
        {'Abd-al-Raziq', 'A', 'hume', 'male', 'guild worker', 'J-7'},
        {'Azima', 'A', 'hume', 'female', 'guild worker', 'J-7'},
        {'Deegis', 'D', 'galka', 'male', 'merchant', 'H-6'},
        {'Drangord', 'D', 'galka', 'male', 'miner', 'D-7'},
        {'Galdeo', 'G', 'galka', 'male', 'merchant', 'E-6'},
        {'Gray Wolf', 'G', 'galka', 'male', 'watchman', 'H-7'},
        {'Gerbaum', 'G', 'galka', 'male', 'miner', 'F-8'},
        {'Griselda', 'G', 'hume', 'female', 'merchant', 'H-5'},
    },
    ["San d'Oria"] = {
        {'Carautia', 'C', 'elvaan', 'female', 'merchant', 'K-8'},
        {'Cletae', 'C', 'elvaan', 'female', 'merchant', 'D-8'},
        {'Coderiant', 'C', 'elvaan', 'male', 'information guide', 'F-8'},
        {'Cahaurme', 'C', 'elvaan', 'male', 'watchman', 'J-9'},
        {'Corua', 'C', 'elvaan', 'female', 'merchant', 'G-9'},   -- old Elvaan woman
        {'Luthiaque', 'L', 'elvaan', 'male', 'town information guide', 'G-9'},
        {'Lanqueron', 'L', 'elvaan', 'male', 'package deliverer', 'I-9'},
        {'Violitte', 'V', 'elvaan', 'female', 'merchant', 'G-10'},
        {'Valderotaux', 'V', 'elvaan', 'male', 'merchant', 'K-6'},
    },
    Windurst = {
        {'Gioh Ajihri', 'G', 'mithra', 'female', 'hunter', 'K-5'},
        {'Gottah Maporushanoh', 'G', 'mithra', 'female', 'adventurer', 'H-10'},
        {'Kyaa Taali', 'K', 'mithra', 'female', 'guild worker', 'H-13'},
        {'Kapeh Myohrye', 'K', 'mithra', 'female', 'hunter', 'K-7'},
        {'Kopuro-Popuro', 'K', 'tarutaru', 'male', 'ministry worker', 'H-10'},
        {'Kororo', 'K', 'tarutaru', 'female', 'ministry worker', 'H-9'},
        {'Ponono', 'P', 'tarutaru', 'female', 'guild worker', 'G-12'},
        {'Peshi Yohnts', 'P', 'mithra', 'female', 'guild worker', 'H-13'},
    },
}
-- Jobs the trainer's job clue can name (longest first so 'town information guide'
-- matches before 'information guide').
local CHICK_JOBS = {'town information guide', 'information guide', 'package deliverer', 'guild worker',
    'ministry worker', 'merchant', 'miner', 'watchman', 'hunter', 'adventurer'}
-- Races the race clue can name.
local CHICK_RACES = {'hume', 'elvaan', 'galka', 'mithra', 'tarutaru'}

-- Which nation's owner list to use: where the chocobo is raised (Bastok if unknown).
local function chick_nation()
    return (settings.nation ~= '' and CHICK_OWNERS[settings.nation]) and settings.nation or 'Bastok'
end

-- Owners that fit every clue so far.
local function chick_candidates()
    local c = settings.lost_chick
    local out = {}
    for _, o in ipairs(CHICK_OWNERS[chick_nation()]) do
        local name, initial, race, gender, job = o[1], o[2], o[3], o[4], o[5]
        if (c.initial == '' or c.initial == initial)
            and (c.race == '' or c.race == race)
            and (c.gender == '' or c.gender == gender)
            and (c.job == '' or job:find(c.job, 1, true) or c.job:find(job, 1, true)) then
            out[#out + 1] = o
        end
    end
    return out
end

-- The clues so far as text: 'name G..., female hume, merchant'.
local function chick_clue_text()
    local c = settings.lost_chick
    local parts = {}
    if c.initial ~= '' then parts[#parts + 1] = 'name ' .. c.initial .. '...' end
    if c.race ~= '' or c.gender ~= '' then
        parts[#parts + 1] = (c.gender ~= '' and (c.gender .. ' ') or '') .. (c.race ~= '' and c.race or '')
    end
    if c.job ~= '' then parts[#parts + 1] = c.job end
    return #parts > 0 and table.concat(parts, ', ') or 'no clues yet'
end

-- Read clues from one line of text. Returns true if anything was learned.
local function chick_read_clue(low)
    local c = settings.lost_chick
    local learned = false
    -- First letter: "begins with 'G'", "starts with G", "first letter ... is G".
    local initial = low:match('begins? with [\'"]?(%a)[\'"]?') or low:match('starts? with [\'"]?(%a)[\'"]?')
        or low:match('first letter[^%a]+%a*[^%a]*is [\'"]?(%a)[\'"]?')
    if initial and c.initial ~= initial:upper() then
        c.initial = initial:upper()
        learned = true
    end
    -- Race: any race name in the line.
    for _, r in ipairs(CHICK_RACES) do
        if low:find(r, 1, true) and c.race ~= r then
            c.race = r
            learned = true
        end
    end
    -- Gender: 'female' / 'woman' first, since 'female' contains 'male'.
    local gender = (low:find('female', 1, true) or low:find('woman', 1, true)) and 'female'
        or ((low:find('male', 1, true) or low:find(' man', 1, true)) and 'male') or nil
    if gender and c.gender ~= gender then
        c.gender = gender
        learned = true
    end
    -- Job: the first (longest) job name found.
    for _, j in ipairs(CHICK_JOBS) do
        if low:find(j, 1, true) then
            if c.job ~= j then
                c.job = j
                learned = true
            end
            break
        end
    end
    return learned
end

-- Conditions from the last check-up that need a cure (good ones are left out).
local function bad_conditions()
    local out = {}
    for _, name in ipairs(settings.conditions or {}) do
        local c = CONDITION_BY_NAME[name]
        if c and not c.good and c.cure then
            out[#out + 1] = c
        end
    end
    return out
end

-- 0.52 (Valdimar): sick = Minor or Serious Illness at today's check-up. Two greens in a
-- day can make a chocobo sick, so while it's sick nothing suggests greens: the cure is
-- Tokopekko Wildgrass, and affection comes from stories and watches instead.
function CONDITIONS.sick()
    if not settings or settings.conditions_date ~= today() then return false end
    for _, c in ipairs(bad_conditions()) do
        if c.name == 'Minor Illness' or c.name == 'Serious Illness' then return true end
    end
    return false
end
function CONDITIONS.greens(name)
    return name == 'Gysahl Greens' or name == 'Sharug Greens' or name == 'Azouph Greens'
end
-- A condition's cure as shown: Depressed loses its greens while the chocobo is sick
function CONDITIONS.cure_text(c, short)
    if c.name == 'Depressed' and CONDITIONS.sick() then
        return short and 'Raise affection: stories, watch over it (no greens: sick)'
            or 'Raise affection: stories, watches, walks (no greens while sick)'
    end
    return short and (c.short or c.cure) or c.cure
end

-- Has today's cure for condition c been given? Returns what was given (a food
-- name, 'competed', 'scolded') or nil. A food cure counts once any food its cure
-- names was fed today; the condition itself only clears at a later check-up.
-- (A field of CONDITIONS, not a new local: the main chunk is at the 200-local limit.)
function CONDITIONS.cure_given(c)
    if not c or c.good or not c.cure then
        return nil
    end
    local fed = (care_today().fed) or {}
    local cure = c.cure:lower()
    -- affection (Depressed): every bit given today counts, listed together
    if cure:find('affection', 1, true) then
        local got = {}
        for _, f in ipairs(FOODS) do
            if (tonumber(fed[f]) or 0) > 0 and f:find('Greens', 1, true) then got[#got + 1] = f end
        end
        local n = care_count('watch')
        if n > 0 then got[#got + 1] = n .. (n == 1 and ' watch' or ' watches') end
        n = care_count('story')
        if n > 0 then got[#got + 1] = n .. (n == 1 and ' story' or ' stories') end
        n = care_count('walk')
        if n > 0 then got[#got + 1] = n .. (n == 1 and ' walk' or ' walks') end
        return #got > 0 and table.concat(got, ', ') or nil
    end
    for _, f in ipairs(FOODS) do
        if (tonumber(fed[f]) or 0) > 0 and cure:find(f:lower(), 1, true) then
            return f
        end
    end
    if cure:find('compete', 1, true) and care_count('compete') > 0 then
        return 'competed against others'
    end
    if cure:find('scold', 1, true) and care_count('scold') > 0 then
        return 'scolded it'
    end
    return nil
end

-- Care plans the trainer offers (set at the trainer; recorded by hand).
local CARE_PLANS = {'Basic Care', 'Rest', 'Take a Walk', 'Listen to Music', 'Exercise Alone',
    'Exercise in a Group', 'Play with Children', 'Play with Chocobos', 'Carry Packages',
    'Exhibit to the Public', 'Deliver Messages', 'Dig for Treasure', 'Act in a Play'}

-- What each care plan does per day, from the game's care plan table (supplied by
-- Valdimar). 1 = minor, 2 = moderate, 3 = major; negative = down; 0 = no change.
-- Order: STR, END, DSC, RCP, affection, energy. paid = the plan costs gil.
local PLAN_EFFECTS = {
    ['Basic Care']            = {1, 1, 1, 1, -1, -1},
    ['Rest']                  = {0, 0, 0, 0, 0, 1},
    ['Take a Walk']           = {1, 1, -1, -1, -1, -1},
    ['Listen to Music']       = {-1, -1, 1, 1, -1, -1},
    ['Exercise Alone']        = {1, 0, -1, -1, -1, -1},
    ['Exercise in a Group']   = {0, 1, -1, -1, -1, -1},
    ['Play with Children']    = {-1, -1, 1, 0, -1, -1},
    ['Play with Chocobos']    = {-1, -1, 0, 1, -1, -1},
    ['Carry Packages']        = {2, 2, -2, -2, -3, -2, paid = true},
    ['Exhibit to the Public'] = {-2, -2, 2, 2, -3, -2, paid = true},
    ['Deliver Messages']      = {3, 0, 0, -2, -3, -2, paid = true},
    ['Dig for Treasure']      = {0, -2, 3, 0, -3, -2, paid = true},
    ['Act in a Play']         = {-2, 0, 0, 3, -3, -2, paid = true},
}

-- A plan's effects as text: 'STR+ END+ DSC+ RCP+ | affection- energy-'
-- (+ minor, ++ moderate, +++ major; stats it doesn't change are left out).
local function plan_effect_text(plan)
    local e = PLAN_EFFECTS[plan]
    if not e then
        return '?'
    end
    local function mark(v)
        return v > 0 and ('+'):rep(v) or ('-'):rep(-v)
    end
    local stats, other = {}, {}
    for i, name in ipairs({'STR', 'END', 'DSC', 'RCP'}) do
        if e[i] ~= 0 then
            stats[#stats + 1] = name .. mark(e[i])
        end
    end
    for i, name in ipairs({'affection', 'energy'}) do
        if e[i + 4] ~= 0 then
            other[#other + 1] = name .. mark(e[i + 4])
        end
    end
    return (#stats > 0 and table.concat(stats, ' ') or 'no stat change') .. ' | '
        .. table.concat(other, ' ') .. (e.paid and ' | costs gil' or '')
end

-- Match typed text ('carry', 'dig') to a care plan name.
local function find_care_plan(text)
    text = tostring(text or ''):lower():gsub('^%s+', ''):gsub('%s+$', '')
    if text == '' then
        return nil
    end
    for _, pl in ipairs(CARE_PLANS) do
        if pl:lower() == text then
            return pl
        end
    end
    for _, pl in ipairs(CARE_PLANS) do
        if pl:lower():sub(1, #text) == text or pl:lower():find(text, 1, true) then
            return pl
        end
    end
    -- The game's wording may differ ('Taking a walk', 'Listening to music'):
    -- match on a key word. 'play' comes last (after play with children / chocobos).
    local words = {
        {'basic', 'Basic Care'}, {'rest', 'Rest'}, {'walk', 'Take a Walk'}, {'music', 'Listen to Music'},
        {'alone', 'Exercise Alone'}, {'group', 'Exercise in a Group'}, {'children', 'Play with Children'},
        {'chocobos', 'Play with Chocobos'}, {'package', 'Carry Packages'}, {'exhibit', 'Exhibit to the Public'},
        {'public', 'Exhibit to the Public'}, {'message', 'Deliver Messages'}, {'treasure', 'Dig for Treasure'},
        {'dig', 'Dig for Treasure'}, {'play', 'Act in a Play'},
    }
    for _, w in ipairs(words) do
        if text:find('%f[%a]' .. w[1]) then
            return w[2]
        end
    end
end

-- {name, day (1-based), days, ended} for the recorded plan, or nil.
local function care_plan_state()
    local cp = settings.care_plan
    if not cp or cp.name == '' then
        return nil
    end
    local day = 1
    if date_to_time(cp.start) then
        day = math.floor((date_to_time(today()) - date_to_time(cp.start)) / 86400 + 0.5) + 1
    end
    local days = tonumber(cp.days) or 0
    return {name = cp.name, day = day, days = days, ended = days > 0 and day > days}
end

-- Advice when nothing else is due: the stat furthest below its target.
local function stat_advice()
    local deficits = {}

    for _, stat in ipairs(STAT_NAMES) do
        local gap = rank_value(settings.racing_targets[stat]) - rank_value(settings.stats[stat])
        if gap > 0 then
            deficits[#deficits + 1] = {stat = stat, gap = gap}
        end
    end

    if #deficits == 0 then
        return 'All stats meet your targets'
    end

    table.sort(deficits, function(a, b) return a.gap > b.gap end)
    local s = deficits[1].stat
    return 'Raise ' .. STAT_LABELS[s] .. ' ('
        .. settings.stats[s] .. ' -> ' .. settings.racing_targets[s] .. ')'
end

------------------------------------------------------------------------
-- Raising guide: a digger built off a racing-stat base, in 4 phases.
--
--  1. Build STR/END. Physical plans, 3 Vomp Carrots and a walk every day,
--     until STR and END are Outstanding (S, 192+; aim for ~200).
--  2. Put it in the racing stables, then trade STR/END for DSC/RCP until
--     DSC is A bit deficient (D, 64+) - the least it needs to learn stories.
--  3. Hold DSC there and teach Treasure Finder plus one other ability.
--     Not Burrow / Bore: they only add junk to the dig pool.
--  4. Let DSC drop again and raise END/RCP.
--
-- The phase moves on by itself when its goal is reached (or with
-- //brain guide phase <n>). What each care plan does: PLAN_EFFECTS (and
-- //brain careplans). Basic Care gives a small gain to all four stats.
------------------------------------------------------------------------

-- The four phases: name and the stat targets shown on the stat bars.
local GUIDE_PHASES = {
    {name = 'Build STR/END',
        targets = {strength = 'S', endurance = 'S', discernment = 'F', receptivity = 'F'}},
    {name = 'Trade STR/END for DSC/RCP',
        targets = {strength = 'F', endurance = 'F', discernment = 'D', receptivity = 'D'}},
    {name = 'Learn abilities',
        targets = {strength = 'F', endurance = 'F', discernment = 'D', receptivity = 'F'}},
    {name = 'Raise END/RCP',
        targets = {strength = 'F', endurance = 'SS', discernment = 'F', receptivity = 'SS'}},
}

-- Is a stat at or above a rank?
local function at_least(stat, rank)
    return rank_value(settings.stats[stat]) >= rank_value(rank)
end

-- The raising guide's current phase, kept between 1 and 4.
local function guide_phase()
    local p = tonumber(settings.guide_phase) or 1
    return math.max(1, math.min(#GUIDE_PHASES, p))
end

-- Set the stat targets (the arrows on the stat bars) to the current phase's targets.
local function apply_guide_targets()
    for k, v in pairs(GUIDE_PHASES[guide_phase()].targets) do
        settings.racing_targets[k] = v
    end
end

-- Move to the next phase when the current one's goal is met.
-- Returns true if the phase changed.
local function guide_advance()
    local p = guide_phase()
    local nextp = p
    local plan = settings.guide_plan or 'combo'
    -- 0.47: each plan has its own goals (CT_PLAN); combo is the original plan
    if plan == 'racer' then
        if p == 1 and at_least('strength', 'A') and at_least('endurance', 'A') then
            nextp = 2
        elseif p == 2 and at_least('discernment', 'D') then
            nextp = 3
        elseif p == 3 and #active_abilities() >= 2 then
            nextp = 4
        end
    elseif plan == 'racer2' then
        -- 1.4: DSC first, then the abilities, then STR/END
        if p == 1 and at_least('discernment', 'D') then
            nextp = 2
        elseif p == 2 and #active_abilities() >= 2 then
            nextp = 3
        elseif p == 3 and at_least('strength', 'S') and at_least('endurance', 'S') then
            nextp = 4
        end
    elseif plan == 'digger' then
        if p == 1 and at_least('endurance', 'S') then
            nextp = 2
        elseif p == 2 and at_least('discernment', 'D') then
            nextp = 3
        elseif p == 3 and #active_abilities() >= 2 then
            nextp = 4
        end
    elseif p == 1 and at_least('strength', 'S') and at_least('endurance', 'S') then
        nextp = 2
    elseif p == 2 and at_least('discernment', 'D') then
        nextp = 3
    elseif p == 3 and #active_abilities() >= 2 then
        nextp = 4
    end
    if nextp ~= p then
        settings.guide_phase = nextp
        apply_guide_targets()
        return true
    end
    return false
end

-- Today's plan: {plan, why, until_, daily, next}
local function guide_step()
    local stage = current_stage()
    local p = guide_phase()
    if stage == 'Egg' then
        return {plan = 'Basic Care', why = 'Watch over the egg every day',
            daily = 'Watch over the egg', next = 'Phase 1: build STR/END'}
    elseif stage == 'Retired' then
        return {plan = 'Retired', why = 'Raising is finished'}
    end
    -- Chicks have their own plans (Take a Walk, Listen to Music).
    local young = (stage == 'Chick')
    -- Affection first (0.39): too low for too long and the chocobo runs away for
    -- days, when nothing can be raised. At 2/8 or less: Basic Care (the only stat
    -- plan that doesn't cost affection) and affection care, until it's back to 4/8.
    local guard = CT_AFF.guard()
    if guard then
        -- 1.10: rising says so, and a rising affection lets go at 3/8 (CT_AFF.guard)
        local af = settings.affection or {}
        local up = CT_AFF.rising(af)
        return {plan = 'Basic Care', why = 'Affection ' .. guard .. '/8, ' .. (up and 'recovering: keep at it' or 'not recovering'),
            until_ = up and 'affection is 3/8 (rising) or 4/8' or 'affection is 4/8',
            daily = CONDITIONS.sick() and 'Tokopekko Wildgrass, stories, watches' or 'Greens, then stories and watches',
            daily2 = 'until no energy; scold only if Spoiled',
            next = 'Back to phase ' .. p}
    end
    -- 0.47: the racer and digger plans (CT_PLAN.step); combo carries on below
    if settings.guide_plan == 'racer' or settings.guide_plan == 'racer2' or settings.guide_plan == 'digger' then
        return CT_PLAN.step(p, stage, young)
    end

    -- Phase 1: STR + END. Carry Packages raises both; once one is at S, a plan for the other.
    if p == 1 then
        local str_done, end_done = at_least('strength', 'S'), at_least('endurance', 'S')
        local plan
        if young then
            plan = 'Take a Walk'
        elseif not str_done and not end_done then
            plan = 'Carry Packages'
        elseif not str_done then
            plan = (stage == 'Adult') and 'Deliver Messages' or 'Exercise Alone'
        else
            plan = 'Exercise in a Group'
        end
        return {plan = plan, why = 'STR + END first, everything else waits',
            until_ = 'STR + END are S',
            daily = full_today() and '3 Vomp Carrots: full today - skip'
                or young and ('3 Vomp Carrots (' .. math.min(3, fed_count('Vomp Carrot')) .. '/3)')
                or ('3 Vomp Carrots (' .. math.min(3, fed_count('Vomp Carrot')) .. '/3) + a walk'),
            daily2 = young and 'Walks, then watches, until no energy' or nil,
            next = 'Racing stables, then DSC/RCP'}
    -- Phase 2: trade STR/END for DSC/RCP until DSC is A bit deficient (D, 64+),
    -- the least it needs for stories to be learned (Valdimar).
    elseif p == 2 then
        return {plan = young and 'Listen to Music' or 'Exhibit to the Public',
            why = (settings.race_reg and settings.race_reg.date) and ('Registered for racing ' .. CT_MD(settings.race_reg) .. '; now trade')
                or 'Register for racing first, then trade', until_ = 'DSC is D (64+)',
            daily = 'Stories, then watches until no energy',
            daily2 = 'Tell only: ' .. table.concat(CT_PICK.get(), ', '),
            daily3 = not young and 'Walk only if lonely. Faster DSC: Dig for Treasure' or 'Walk only if lonely',
            next = 'Learn abilities'}
    -- Phase 3: Basic Care (small gains to every stat, so DSC stays at 64+) while
    -- the two abilities are taught by story.
    elseif p == 3 then
        -- Treasure Finder first, then the chosen second ability.
        local lines = {}
        for _, ability in ipairs(CT_PICK.get()) do
            local st = story_for_ability(ability)
            if st and not settings.abilities[ability] then
                if has_story(st) then
                    lines[#lines + 1] = 'Tell ' .. st.key .. ' story (' .. ability .. ')'
                else
                    lines[#lines + 1] = 'Get ' .. ability .. ': ' .. CT_FRIEND.progress(st)
                end
            end
        end
        return {plan = 'Basic Care', why = 'Small gains to all stats; DSC stays 64+',
            until_ = '2 abilities learned', daily = lines[1] or table.concat(CT_PICK.get(), ' + '),
            daily2 = lines[2], next = 'Let DSC drop, raise END/RCP'}
    end
    -- Phase 4: raise whichever of END / RCP is lower; DSC may drop.
    local plan = (rank_value(settings.stats.endurance) <= rank_value(settings.stats.receptivity))
        and 'Exercise in a Group' or 'Act in a Play'
    return {plan = plan, why = 'DSC can drop; raise lower of END/RCP',
        daily = 'A walk; Chocobucks help too', next = nil}
end

-- //brain guide's full text.
local GUIDE_TEXT = {
    'Goal: a digger built off a racing-stat base. Abilities: the two',
    'you picked (//brain abilities opens the picker; a chocobo keeps two).',
    'From the chick stage on, always have a stat care plan set at the',
    'trainer: plans change stats every day without food (Basic Care',
    'gives a small gain to all four). The plan in use is read from the',
    'check-up ("Plan: ..."). //brain careplans shows what each plan does.',
    ' Phase 1  Build STR/END to Outstanding (S, 192+ - aim for ~200).',
    '          3 Vomp Carrots and a walk every day (3 short walks as a',
    '          chick). Plans: Take a Walk (chick), Carry Packages, then',
    '          Exercise Alone / Deliver Messages or Exercise in a Group',
    '          for whichever of STR/END is behind.',
    ' Phase 2  Put it in the racing stables. Then trade STR/END for',
    '          DSC/RCP (Exhibit to the Public; Listen to Music as a chick)',
    '          until DSC is A bit deficient (D, 64+) - the least it needs',
    '          for stories (abilities) to be learned.',
    '          Faster: Dig for Treasure (DSC+++, costs only END--, but',
    '          more affection and gil).',
    ' Phase 3  Basic Care: small gains to all stats, so DSC stays 64+.',
    '          Tell the stories of your two picked abilities, and only',
    '          those: whatever is learned first fills a slot for good.',
    '          (Treasure Finder: diligent story, lost chick quest -',
    '          //brain chick tracks the clues.)',
    '          Bursting with Vitality / Sparkling with Intelligence days',
    '          give a better chance to learn. //brain stories lists them.',
    ' Phase 4  Let DSC drop. Raise END/RCP: Exercise in a Group (END),',
    '          Act in a Play (RCP). Chocobucks can raise them too.',
    'Phases move on by themselves; //brain guide phase <n> jumps to one.',
    'Note: care plans are said to stop changing stats around day 65.',
}

-- The three raising plans (0.47, Valdimar's ask): combo (the original: a digger built off
-- a racing-stat base), racer, digger. GUIDE_PHASES and GUIDE_TEXT hold the chosen plan's
-- phases and text (CT_PLAN.apply fills them in place: carrottime.lua is at Lua's 200-local
-- limit, so the plans live in the global CT_PLAN).
CT_PLAN = {NAMES = {'combo', 'racer', 'racer2', 'digger'},
    LABEL = {combo = 'combo plan', racer = 'racer #1 plan', racer2 = 'racer #2 plan', digger = 'digger #1 plan'},
    -- 1.4 (Valdimar): more than one plan for a style; //brain guide <style> [n]
    STYLES = {racer = {'racer', 'racer2'}, digger = {'digger'}, combo = {'combo'}},
    ABOUT = {combo = 'a digger built off a racing-stat base (the original plan)',
        racer = 'STR/END first, then DSC for the stories, abilities, STR/END back to S',
        racer2 = 'DSC to D first (stories need it), abilities, then STR/END to S before day 64',
        digger = 'END first, DSC for the stories, abilities, then RCP/DSC'},
    PICKS = {racer = {'Gallop', 'Canter'}, racer2 = {'Gallop', 'Canter'}, digger = {'Treasure Finder', 'Bore'}},
    PHASES = {
        racer2 = {
            {name = 'DSC to D first',
                targets = {strength = 'F', endurance = 'F', discernment = 'D', receptivity = 'F'}},
            {name = 'Learn abilities',
                targets = {strength = 'F', endurance = 'F', discernment = 'D', receptivity = 'F'}},
            {name = 'STR/END to S before day 64',
                targets = {strength = 'S', endurance = 'S', discernment = 'D', receptivity = 'F'}},
            {name = 'Race',
                targets = {strength = 'S', endurance = 'S', discernment = 'D', receptivity = 'F'}},
        },
        racer = {
            {name = 'Build STR/END',
                targets = {strength = 'A', endurance = 'A', discernment = 'F', receptivity = 'F'}},
            {name = 'DSC/RCP to learn and race',
                targets = {strength = 'A', endurance = 'A', discernment = 'D', receptivity = 'D'}},
            {name = 'Learn abilities',
                targets = {strength = 'A', endurance = 'A', discernment = 'D', receptivity = 'F'}},
            {name = 'Race: STR/END back to S',
                targets = {strength = 'S', endurance = 'S', discernment = 'D', receptivity = 'F'}},
        },
        digger = {
            {name = 'Build END (dig count)',
                targets = {strength = 'F', endurance = 'S', discernment = 'F', receptivity = 'F'}},
            {name = 'DSC to learn',
                targets = {strength = 'F', endurance = 'A', discernment = 'D', receptivity = 'F'}},
            {name = 'Learn abilities',
                targets = {strength = 'F', endurance = 'A', discernment = 'D', receptivity = 'F'}},
            {name = 'RCP/DSC for better digs',
                targets = {strength = 'F', endurance = 'S', discernment = 'B', receptivity = 'A'}},
        },
    },
    TEXT = {
        racer2 = {
            'Goal: a racer, in the order that keeps the abilities in reach (what',
            'TonnerreBeak taught: stories need DSC D, and care plans stop on day 64).',
            'Abilities: your two picks (suggested Gallop + Canter).',
            ' Phase 1  DSC to D (64+): Listen to Music as a chick, Exhibit to the',
            '          Public as an adult (about +3 DSC/+5 RCP a day, measured). Meet',
            '          the walk friends for your picks\' stories meanwhile.',
            '          Keep affection 4/8+: greens, stories, watches every day.',
            ' Phase 2  Basic Care; tell only your picks\' stories until both learned.',
            ' Phase 3  STR/END to S: Carry Packages (about +6 a day each, measured),',
            '          then Deliver Messages (STR) / Exercise in a Group (END).',
            '          Finish before day 64: plans stop raising stats then.',
            ' Phase 4  Register, race for chocobucks; re-register when Racing says',
            '          Better. Training tokens after day 64.',
        },
        racer = {
            'Goal: a racer. STR = top speed, END = starting stamina, DSC = stamina',
            'drain + item timing, RCP = fewer accidents. Abilities: your two picks',
            '(suggested Gallop + Canter: STR / END count one rank higher).',
            ' Phase 1  STR/END to A (Carry Packages; then Deliver Messages for STR',
            '          or Exercise in a Group for END). Vomp Carrots, a walk.',
            ' Phase 2  Register at the racing stables. DSC and RCP to D (Exhibit to',
            '          the Public): DSC D lets it learn stories. Stories + watches.',
            ' Phase 3  Basic Care; tell only your picks\' stories until both learned.',
            ' Phase 4  STR/END back to S (Carry Packages), then Basic Care. Race',
            '          (Free Runs, official races) for chocobucks; make a new racing',
            '          form and re-register when the Racing section says Better.',
            '          After day 64 plans stop: chocobuck training tokens instead.',
        },
        digger = {
            'Goal: a digger. END = max digs (200 at ~200 END), DSC = fewer greens,',
            'RCP = rarer items, STR = only Beastmen cache rewards. Abilities: your',
            'two picks (suggested Treasure Finder + Bore).',
            ' Phase 1  END to S (Carry Packages, then Exercise in a Group).',
            ' Phase 2  DSC to D (Exhibit to the Public) so it can learn stories.',
            ' Phase 3  Basic Care; tell only your picks\' stories until both learned.',
            ' Phase 4  RCP to A (Act in a Play), DSC to B (Dig for Treasure), END',
            '          kept at S (Exercise in a Group). Zegham Carrots.',
            '          Digging stats update only when you re-register the chocobo',
            '          for riding at the trainer: do that after a rank goes up.',
        },
    }}
CT_PLAN.PHASES.combo, CT_PLAN.TEXT.combo = {}, {}
for i, ph in ipairs(GUIDE_PHASES) do CT_PLAN.PHASES.combo[i] = ph end
for i, l in ipairs(GUIDE_TEXT) do CT_PLAN.TEXT.combo[i] = l end

function CT_PLAN.name()
    local n = settings and settings.guide_plan
    return CT_PLAN.LABEL[n or ''] and n or 'combo'
end
function CT_PLAN.label() return CT_PLAN.LABEL[CT_PLAN.name()] end
-- put the chosen plan's phases and text in GUIDE_PHASES / GUIDE_TEXT
function CT_PLAN.apply()
    local n = CT_PLAN.name()
    for i = 1, 4 do GUIDE_PHASES[i] = CT_PLAN.PHASES[n][i] end
    for i = #GUIDE_TEXT, 1, -1 do GUIDE_TEXT[i] = nil end
    for i, l in ipairs(CT_PLAN.TEXT[n]) do GUIDE_TEXT[i] = l end
end
-- switch plans: the phase is worked out again from the stats and abilities
function CT_PLAN.set(n)
    settings.guide_plan = n
    CT_PLAN.apply()
    settings.guide_phase = 1
    for _ = 1, 3 do guide_advance() end
    apply_guide_targets()
    save()
    say('raising plan: ' .. n .. ' - phase ' .. guide_phase() .. '/4: ' .. GUIDE_PHASES[guide_phase()].name .. '.')
    -- abilities aren't changed behind your back: the picker opens with the plan's pair
    -- suggested when it isn't what's picked and a slot is still free
    local sug = CT_PLAN.PICKS[n]
    if sug and #active_abilities() < 2 and not CT_PICK.from_setup then
        local cur = CT_PICK.get()
        if not ((cur[1] == sug[1] and cur[2] == sug[2]) or (cur[1] == sug[2] and cur[2] == sug[1])) then
            CT_PICK.show(sug)
            return
        end
    end
    CT_PLAN.refresh()   -- update_ui, set further down
end

-- Walk friends (1.8, Valdimar): a story comes from meeting the same friend 3 times on one
-- kind of walk, and which walk gives which story depends on the nation (STORIES.how). So
-- each friend is tagged with the walk it was met on, and a story shows its own friends.
CT_FRIEND = {}
function CT_FRIEND.met(name)
    local w = CT_FRIEND.walk
    if w and os.time() - w.t <= 300 then
        settings.friend_walk = settings.friend_walk or {}
        settings.friend_walk[name] = w.kind
    else
        CT_FRIEND.pending = {name = name, t = os.time()}   -- the walk's result comes after
    end
end
-- 'Regular walk' -> 'regular' for a story in this nation (nil: not from walks)
function CT_FRIEND.kind(st)
    local how = st.how.all or st.how[settings.nation]
    return how and how:lower():match('^(%a+) walk$')
end
-- 1.9 (Valdimar): each story comes from one named friend (STORIES teller: Hantileon for
-- Gallop, Brutus for Canter...), met on the nation's walk; 3 meetings = the story.
function CT_FRIEND.count(name)
    for n, v in pairs(settings.friends or {}) do
        if n:lower() == tostring(name):lower() then return tonumber(v) or 0 end
    end
    return 0
end
-- the story a friend gives (nil for a friend no story is known for)
function CT_FRIEND.story(name)
    for _, st in ipairs(STORIES) do
        if st.teller:lower() == tostring(name):lower() then return st end
    end
end
-- ' (curious story, Canter)' for the chat line, '' for a friend no story is known for
function CT_FRIEND.note(name)
    local st = CT_FRIEND.story(name)
    return st and (' (' .. st.key .. ' story, ' .. st.ability .. ')') or ''
end
-- a story's progress: 'long walks, Brutus 1/3'
function CT_FRIEND.progress(st)
    local how = st.how.all or st.how[settings.nation] or 'see //brain stories'
    if st.key == 'diligent' then return how end
    local k = CT_FRIEND.kind(st)
    return (k and (k .. ' walks') or how) .. ', ' .. st.teller .. ' ' .. CT_FRIEND.count(st.teller) .. '/3'
end

-- the picks still to learn, as daily lines: tell the story, or where to get it
function CT_PLAN.pick_lines()
    local lines = {}
    for _, ability in ipairs(CT_PICK.get()) do
        local st = story_for_ability(ability)
        if st and not settings.abilities[ability] then
            if has_story(st) then
                lines[#lines + 1] = 'Tell ' .. st.key .. ' story (' .. ability .. ')'
            else
                lines[#lines + 1] = 'Get ' .. ability .. ': ' .. CT_FRIEND.progress(st)
            end
        end
    end
    return lines
end

-- today's step for the racer and digger plans (combo: guide_step itself)
function CT_PLAN.step(p, stage, young)
    local n = CT_PLAN.name()
    local tell = 'Tell only: ' .. table.concat(CT_PICK.get(), ', ')
    local vomp = full_today() and '3 Vomp Carrots: full today - skip'
        or ('3 Vomp Carrots (' .. math.min(3, fed_count('Vomp Carrot')) .. '/3)' .. (young and '' or ' + a walk'))
    if n == 'racer2' then
        -- days left before care plans stop (day 64), and what a goal needs a day
        local left = 64 - (tonumber(current_age()) or 0)
        local cv = settings.card and settings.card.values
        local function per_day(stat, goal)
            local v = cv and tonumber(cv[stat])
            if not v or left <= 0 or v >= goal then return nil end
            return math.ceil((goal - v) / left)
        end
        if p == 1 then
            local need = per_day('discernment', 64)
            local lines = CT_PLAN.pick_lines()
            return {plan = young and 'Listen to Music' or 'Exhibit to the Public',
                why = 'Stories need DSC D' .. (need and (': ' .. need .. '/day for ' .. left .. 'd') or ''),
                until_ = 'DSC is D (64+)', daily = 'Greens, stories, watches every day',
                daily2 = lines[1], daily3 = (need and need > 4) and ('Behind: DSC needs ' .. need .. '/day; Dig for Treasure is faster')
                    or lines[2], next = 'Learn abilities'}
        elseif p == 2 then
            local lines = CT_PLAN.pick_lines()
            return {plan = 'Basic Care', why = 'Small gains to all stats; DSC stays 64+',
                until_ = '2 abilities learned', daily = lines[1] or table.concat(CT_PICK.get(), ' + '),
                daily2 = lines[2], daily3 = left > 0 and (left .. ' days of care plans left for STR/END') or nil,
                next = 'STR/END to S'}
        elseif p == 3 then
            local ns, ne = per_day('strength', 192), per_day('endurance', 192)
            local str_ok, end_ok = at_least('strength', 'S'), at_least('endurance', 'S')
            local plan = young and 'Take a Walk' or ((not str_ok and not end_ok) and 'Carry Packages'
                or (not str_ok and 'Deliver Messages' or 'Exercise in a Group'))
            return {plan = plan, why = 'Speed and stamina' .. ((ns or ne) and (': ' .. math.max(ns or 0, ne or 0) .. '/day for ' .. left .. 'd') or ''),
                until_ = 'STR + END are S', daily = vomp, daily2 = 'Greens, stories, watches every day',
                daily3 = left <= 0 and 'Day 64 passed: training tokens instead' or nil, next = 'Race'}
        end
        return {plan = 'Basic Care', why = 'Racing stats set; keep them',
            daily = 'Free Runs / official races for chocobucks',
            daily2 = 'Re-register when Racing says Better; tokens after day 64'}
    end
    if n == 'racer' then
        if p == 1 then
            local str_ok, end_ok = at_least('strength', 'A'), at_least('endurance', 'A')
            local plan = young and 'Take a Walk' or ((not str_ok and not end_ok) and 'Carry Packages'
                or (not str_ok and ((stage == 'Adult') and 'Deliver Messages' or 'Exercise Alone') or 'Exercise in a Group'))
            return {plan = plan, why = 'Speed and stamina first', until_ = 'STR + END are A',
                daily = vomp, daily2 = young and 'Walks, then watches, until no energy' or nil,
                next = 'DSC/RCP to D'}
        elseif p == 2 then
            return {plan = young and 'Listen to Music' or 'Exhibit to the Public',
                why = (settings.race_reg and settings.race_reg.date) and ('Registered ' .. CT_MD(settings.race_reg) .. '; DSC D to learn')
                    or 'Register for racing, then DSC/RCP', until_ = 'DSC is D (64+)',
                daily = 'Stories, then watches until no energy', daily2 = tell,
                daily3 = 'Walk only if lonely', next = 'Learn abilities'}
        elseif p == 3 then
            local lines = CT_PLAN.pick_lines()
            return {plan = 'Basic Care', why = 'Small gains to all stats; DSC stays 64+',
                until_ = '2 abilities learned', daily = lines[1] or table.concat(CT_PICK.get(), ' + '),
                daily2 = lines[2], next = 'STR/END back to S, race'}
        end
        local need = not (at_least('strength', 'S') and at_least('endurance', 'S'))
        return {plan = need and 'Carry Packages' or 'Basic Care',
            why = need and 'STR/END back to S for racing' or 'Racing stats set; keep them',
            daily = vomp, daily2 = 'Free Runs / official races for chocobucks',
            daily3 = 'Re-register when Racing says Better; tokens after day 64'}
    end
    -- digger
    if p == 1 then
        local end_a = at_least('endurance', 'A')
        return {plan = young and 'Take a Walk' or (end_a and 'Exercise in a Group' or 'Carry Packages'),
            why = 'END sets the dig count (200 at ~200 END)', until_ = 'END is S',
            daily = vomp, daily2 = young and 'Walks, then watches, until no energy' or nil,
            next = 'DSC to D'}
    elseif p == 2 then
        return {plan = young and 'Listen to Music' or 'Exhibit to the Public',
            why = 'DSC D lets it learn stories', until_ = 'DSC is D (64+)',
            daily = 'Stories, then watches until no energy', daily2 = tell,
            daily3 = 'Walk only if lonely', next = 'Learn abilities'}
    elseif p == 3 then
        local lines = CT_PLAN.pick_lines()
        return {plan = 'Basic Care', why = 'Small gains to all stats; DSC stays 64+',
            until_ = '2 abilities learned', daily = lines[1] or table.concat(CT_PICK.get(), ' + '),
            daily2 = lines[2], next = 'RCP/DSC for better digs'}
    end
    local plan, why
    if not at_least('endurance', 'S') then
        plan, why = 'Exercise in a Group', 'END back to S (dig count)'
    elseif not at_least('receptivity', 'A') then
        plan, why = 'Act in a Play', 'RCP to A: rarer items'
    elseif not at_least('discernment', 'B') then
        plan, why = 'Dig for Treasure', 'DSC to B: fewer greens'
    else
        plan, why = 'Basic Care', 'Digging stats set; keep them'
    end
    return {plan = plan, why = why,
        daily = full_today() and 'Zegham Carrots: full today - skip' or 'Zegham Carrots, stories, watches',
        daily2 = 'Re-register for riding after a rank goes up'}
end

-- //brain guide: the whole plan in chat, plus what to do right now.
local function show_guide()
    local step = guide_step()
    say('raising guide - phase ' .. guide_phase() .. '/4: ' .. GUIDE_PHASES[guide_phase()].name
        .. ' (day ' .. current_age() .. ', ' .. current_stage() .. ')')
    for _, l in ipairs(GUIDE_TEXT) do
        windower.add_to_chat(207, '  ' .. l)
    end
    windower.add_to_chat(200, '  Now: ' .. step.plan .. ' - ' .. step.why
        .. (step.until_ and (' (until ' .. step.until_ .. ')') or ''))
end

------------------------------------------------------------------------
-- Chocobo cards (VCS registration, CRA racing forms, chococards).
-- Data layout and riding formulas from Ivaar's chococard addon; this is
-- an independent implementation of that layout.
--   bytes 0-3  STR, END, DSC, RCP values (0-255; rank = value / 32)
--   byte 4+    DNA: three 3-bit colour genes
--   byte 5     bit 1: two 4-bit ability ids
--   byte 6     bit 1: temperament (3 bits), bit 4: weather (4 bits)
--   byte 7     bit 0: gender, bit 1: colour (3), bit 4: jockey size (3)
------------------------------------------------------------------------

-- Card codes and item ids, in one table (Lua 5.1's 200-local limit).
local CARD = {}
-- Item ids of cards that carry chocobo data in their extdata: VCS registration card,
-- chococards, CRA racing forms.
CARD.ITEMS = {[2313] = true, [2339] = true, [2342] = true, [2402] = true}
-- Card codes -> names (abilities, personality, colour, gender, weather like / dislike).
CARD.ABILITY = {[0] = 'None', 'Gallop', 'Canter', 'Burrow', 'Bore', 'Auto-Regen', 'Treasure Finder'}
CARD.TEMPERAMENT = {[0] = 'Very easygoing', 'Rather ill-tempered', 'Very patient',
    'Quite sensitive', 'Rather enigmatic'}
CARD.COLOR = {[0] = 'Yellow', 'Black', 'Blue', 'Red', 'Green'}
CARD.GENDER = {[0] = 'Male', 'Female'}
CARD.WEATHER = {
    [0] = {'Clear days', 'None'}, {'Hot, sunny days', 'Rainy days'},
    {'Rainy days', 'Thunderstorms'}, {'Sandstorms', 'Windy days'},
    {'Windy days', 'Snowy days'}, {'Snowy days', 'Hot, sunny days'},
    {'Thunderstorms', 'Sandstorms'}, {'Auroras', 'Dark days'},
    {'Dark days', 'Auroras'}, {'None', 'None'}, {'Cloudy days', 'None'},
}

-- Read `count` bits starting at byte `byte0` (0-based), bit `bit0`, LSB first.
local function read_bits(str, byte0, bit0, count)
    local v = 0
    for i = 0, count - 1 do
        local pos = byte0 * 8 + bit0 + i
        local b = str:byte(math.floor(pos / 8) + 1) or 0
        if math.floor(b / 2 ^ (pos % 8)) % 2 == 1 then
            v = v + 2 ^ i
        end
    end
    return v
end

-- Little-endian 16-bit number at a 0-based byte offset (for packet data).
local function read_u16(str, offset0)
    return (str:byte(offset0 + 1) or 0) + (str:byte(offset0 + 2) or 0) * 256
end

-- Card value 0-255 -> rank letter (32 points per rank: 0-31 F ... 224-255 SS).
local function value_rank(v)
    return RANKS[math.min(#RANKS, math.floor(v / 32) + 1)]
end

-- Decode a card's extdata (layout above) into values, abilities, personality, weather,
-- gender, colour and DNA.
local function decode_card(str)
    local c = {values = {}, abilities = {}}
    for i, stat in ipairs(STAT_NAMES) do
        c.values[stat] = str:byte(i) or 0
    end
    c.dna = {}
    for g = 0, 2 do
        c.dna[#c.dna + 1] = CARD.COLOR[read_bits(str, 4, g * 3, 3)] or '?'
    end
    for a = 0, 1 do
        local name = CARD.ABILITY[read_bits(str, 5, 1 + a * 4, 4)]
        if name and name ~= 'None' then
            c.abilities[#c.abilities + 1] = name
        end
    end
    c.temperament = CARD.TEMPERAMENT[read_bits(str, 6, 1, 3)] or '?'
    local w = CARD.WEATHER[read_bits(str, 6, 4, 4)] or {'?', '?'}
    c.prefers, c.dislikes = w[1], w[2]
    c.gender = CARD.GENDER[read_bits(str, 7, 0, 1)] or '?'
    c.color = CARD.COLOR[read_bits(str, 7, 1, 3)] or '?'
    c.jockey = read_bits(str, 7, 4, 3)
    -- 0.55: the name, bytes 12-23 packed 6 bits a character, high bit first (Windower's
    -- extdata tools.sig.decode): 1-10 digits, 11-36 A-Z, 37-62 a-z, 0 ends it
    if #str >= 24 then
        local bits, name = {}, ''
        for i = 13, 24 do
            local b = str:byte(i)
            for k = 7, 0, -1 do bits[#bits + 1] = math.floor(b / 2 ^ k) % 2 end
        end
        for i = 1, #bits - 5, 6 do
            local v = 0
            for k = 0, 5 do v = v * 2 + bits[i + k] end
            if v == 0 or v == 63 then break end
            name = name .. (v <= 10 and string.char(47 + v) or v <= 36 and string.char(54 + v) or string.char(60 + v))
        end
        if name ~= '' then c.name = name end
    end
    return c
end

-- Traits that don't change while raising: used to recognise the same card.
local function card_fingerprint(c)
    return table.concat(c.dna, '/') .. ':' .. c.gender .. ':' .. c.color .. ':' .. c.jockey
end

-- Riding speed (%) and time (minutes), with and without race silks.
local function ride_stats(c)
    local speed_mod = math.floor(c.values.strength / 32)
    local time_mod = math.floor(c.values.endurance / 32)
    for _, a in ipairs(c.abilities) do
        if a == 'Gallop' then
            speed_mod = speed_mod + 1
        elseif a == 'Canter' then
            time_mod = time_mod + 1
        end
    end
    -- Riding speed %: 80% plus 2.5% per speed step, up to 8 steps (100%).
    local function speed(gear) return math.min(speed_mod + gear, 8) / 8 * 20 + 80 end
    -- Riding time in minutes: (4 + END steps, max 11, + gear) x 4 + 1.
    local function time(gear) return (math.min(time_mod + 4, 11) + gear) * 4 + 1 end
    return {speed = speed(0), speed_silks = speed(1), time = time(0), time_silks = time(1)}
end

-- Item name from Windower's resources (falls back to 'item <id>').
local function item_name(id)
    local ok, res = pcall(require, 'resources')
    if ok and res and res.items and res.items[id] then
        return res.items[id].en or res.items[id].name or ('item ' .. id)
    end
    return 'item ' .. id
end

-- All chocobo cards in the inventory: { {id, name, card}, ... }
local function inventory_cards()
    local found = {}
    local bag = windower.ffxi.get_items and windower.ffxi.get_items(0)
    if type(bag) ~= 'table' then
        return found
    end
    for _, it in ipairs(bag) do
        if type(it) == 'table' and CARD.ITEMS[it.id] and type(it.extdata) == 'string' and #it.extdata >= 8 then
            found[#found + 1] = {id = it.id, name = item_name(it.id), card = decode_card(it.extdata)}
        end
    end
    return found
end

-- Store a card read on this chocobo. Ranks and abilities are only taken
-- from the card when its contents are new (or it was linked by hand), so a
-- card that isn't updated in-game never overwrites newer check-up stats.
local function apply_card(c, update)
    if update and settings.card then
        for _, a in ipairs(settings.card.abilities or {}) do
            settings.abilities[a] = nil      -- the previous card's abilities
        end
    end
    settings.card = {
        date = today(), at = os.time(), values = c.values, abilities = c.abilities,
        temperament = c.temperament, prefers = c.prefers, dislikes = c.dislikes,
        gender = c.gender, color = c.color, dna = c.dna,
    }
    settings.card_fingerprint = card_fingerprint(c)
    if update then
        for _, stat in ipairs(STAT_NAMES) do
            note_stat_change(stat, settings.stats[stat], value_rank(c.values[stat]))
            settings.stats[stat] = value_rank(c.values[stat])
        end
        for _, a in ipairs(c.abilities) do
            settings.abilities[a] = true
        end
    end
end

-- Find this chocobo's card in the inventory and read it. With no card linked
-- yet, a single card is linked automatically. Returns true if one was read.
local function read_card(quiet)
    local cards = inventory_cards()
    local pick
    for _, f in ipairs(cards) do
        if settings.card_fingerprint ~= '' and card_fingerprint(f.card) == settings.card_fingerprint then
            pick = f
        end
    end
    if not pick and settings.card_fingerprint == '' and #cards == 1 then
        pick = cards[1]
    end
    if not pick then
        return false, cards, false
    end
    local before = settings.card and serialize(settings.card.values) .. table.concat(settings.card.abilities, ',')
    local after = serialize(pick.card.values) .. table.concat(pick.card.abilities, ',')
    apply_card(pick.card, before ~= after)
    if not quiet and before ~= after then
        local v = settings.card.values
        say(string.format('card read: STR %d, END %d, DSC %d, RCP %d.',
            v.strength, v.endurance, v.discernment, v.receptivity))
    end
    return true, cards, before ~= after
end

-- Print one card's details in chat (used by //brain card and //brain paddock).
local function print_card(title, c, name)
    -- 0.55 (Valdimar): short - name | gender, the four stats, abilities, personality
    local v = c.values
    local SH = {strength = 'STR', endurance = 'END', discernment = 'DSC', receptivity = 'RCP'}
    if title and title ~= '' then windower.add_to_chat(207, title) end
    windower.add_to_chat(207, (c.name or name or settings.chocobo_name or 'Chocobo') .. ' | ' .. c.gender)
    for _, stat in ipairs(STAT_NAMES) do
        local r = value_rank(v[stat])
        windower.add_to_chat(207, string.format('%s: %3d %s (%s) %d/32', SH[stat], v[stat], RANK_WORD[r] or '?', r, v[stat] % 32))
    end
    windower.add_to_chat(207, 'Abilities: ' .. (#c.abilities > 0 and table.concat(c.abilities, ' & ') or 'None'))
    windower.add_to_chat(207, 'Personality: ' .. c.temperament)
end

-- //brain paddock: the chocobo being viewed at the Chocobo Circuit paddocks
-- (packet offsets per Ivaar's chococard).
local function show_paddock()
    local P = windower.packets
    if not P or not P.last_outgoing then
        err('packet access is not available.')
        return
    end
    -- The last menu choice (0x05B) must be in zone 70 (Chocobo Circuit); the menu it
    -- answered (0x033 or 0x034) says which kind of paddock screen it was.
    local o5b = P.last_outgoing(0x05B) or ''
    local i33 = P.last_incoming(0x033) or ''
    local i34 = P.last_incoming(0x034) or ''
    if #o5b < 0x14 or read_u16(o5b, 0x10) ~= 70 then
        err('open a paddock at the Chocobo Circuit first, then try again.')
        return
    end
    local option, menu = read_u16(o5b, 0x08), read_u16(o5b, 0x12)
    local i5c, i5d = P.last_incoming(0x05C) or '', P.last_incoming(0x05D) or ''
    local data, name
    -- Paddock options 6-8: card data in 0x05C, the name in 0x033 or 0x05D.
    -- Crystal stakes (option a multiple of 8): card data and name further along.
    if #i33 >= 0x0E and menu == read_u16(i33, 0x0C) and option > 5 and option < 9 then
        data = i5c:sub(0x04 + 1, 0x0B + 1)
        name = option > 6 and i5d:sub(0x38 + 1, 0x47 + 1) or i33:sub(0x10 + 1, 0x1F + 1)
    elseif #i34 >= 0x2E and menu == read_u16(i34, 0x2C) and option % 8 == 0 then
        data = i5c:sub(0x14 + 1, 0x1B + 1)
        name = i5d:sub(0x28 + 1, 0x37 + 1)
    end
    if not data or #data < 8 then
        err('no paddock chocobo found - view one in the paddock menu first.')
        return
    end
    -- Names are padded with zero bytes.
    name = (name or ''):gsub('%z.*$', '')
    print_card('Paddock', decode_card(data), name ~= '' and name or 'Chocobo')
end

------------------------------------------------------------------------
-- Daily history and CSV export
------------------------------------------------------------------------

-- Today's row of the daily history: day, stage, phase, stats (and card values if read
-- today), food, likes, conditions, care counts, feedings, abilities, stories.
-- Called before every save, so the newest values for the day always win.
local function snapshot_today()
    if not settings or current_age == nil then
        return
    end
    settings.history = settings.history or {}
    local d = today()
    local t = care_today()
    local h = {
        day = current_age(), stage = current_stage(), phase = guide_phase(),
        food = settings.food_level ~= '' and settings.food_date == d and settings.food_level or '',
        likes = settings.likes,
        walks = tonumber(t.walk) or 0, watches = tonumber(t.watch) or 0, scolds = tonumber(t.scold) or 0,
        fed_count = fed_count(), fed_items = fed_text(),
        conditions = settings.conditions_date == d and table.concat(settings.conditions, ' & ') or '',
        care_plan = care_plan_state() and care_plan_state().name or '',
        finds = fed_text(t.finds or {}),
        stories = (function()
            local t = {}
            for _, st in ipairs(STORIES) do
                if has_story(st) then t[#t + 1] = st.ability end
            end
            return table.concat(t, ' & ')
        end)(),
        energy_start = t.energy_start or '', energy_end = t.energy_end or '',
        out_of_energy = (energy_out('walk') and 'walk' or '') .. ((energy_out('walk') and energy_out('watch')) and '+' or '')
            .. (energy_out('watch') and 'watch' or ''),
        abilities = table.concat(active_abilities(), ' & '),
    }
    for _, stat in ipairs(STAT_NAMES) do
        h[stat] = settings.stats[stat]
    end
    if settings.card and settings.card.date == d then
        h.values = {}
        for k, v in pairs(settings.card.values) do
            h.values[k] = v
        end
    end
    settings.history[d] = h
end
history_hook = snapshot_today

-- Quote a value for CSV if it contains a comma, quote or line break.
local function csv(v)
    v = tostring(v == nil and '' or v)
    if v:find('[,"\r\n]') then
        v = '"' .. v:gsub('"', '""') .. '"'
    end
    return v
end

-- //brain export choco: write the daily history to data/<Character>_history.csv, one row per day.
local function export_csv()
    snapshot_today()
    local dates = {}
    for d in pairs(settings.history) do
        dates[#dates + 1] = d
    end
    table.sort(dates)
    if #dates == 0 then
        say('no history yet.')
        return
    end

    local cols = {'date', 'chocobo', 'day', 'stage', 'guide_phase'}
    for _, stat in ipairs(STAT_NAMES) do
        cols[#cols + 1] = stat .. '_rank'
        cols[#cols + 1] = stat .. '_word'
        cols[#cols + 1] = stat .. '_value'
    end
    for _, c in ipairs({'care_plan', 'food', 'likes', 'conditions', 'walks', 'watches', 'scolds', 'out_of_energy', 'energy_start', 'energy_end', 'fed_count', 'fed_items', 'finds', 'abilities', 'stories'}) do
        cols[#cols + 1] = c
    end

    local lines = {table.concat(cols, ',')}
    for _, d in ipairs(dates) do
        local h = settings.history[d]
        local row = {d, settings.chocobo_name, h.day, h.stage, h.phase}
        for _, stat in ipairs(STAT_NAMES) do
            row[#row + 1] = h[stat] or ''
            row[#row + 1] = RANK_WORD[h[stat]] or ''
            row[#row + 1] = h.values and h.values[stat] or ''
        end
        for _, c in ipairs({'care_plan', 'food', 'likes', 'conditions', 'walks', 'watches', 'scolds', 'out_of_energy', 'energy_start', 'energy_end', 'fed_count', 'fed_items', 'finds', 'abilities', 'stories'}) do
            row[#row + 1] = h[c]
        end
        for i, v in ipairs(row) do
            row[i] = csv(v)
        end
        lines[#lines + 1] = table.concat(row, ',')
    end

    local dir = windower.addon_path .. 'data/raising/'
    if not windower.dir_exists(dir) then
        windower.create_dir(dir)
    end
    local name = char_name .. '_history.csv'
    local f, e = io.open(dir .. name, 'w')
    if not f then
        err('could not write ' .. name .. ' (' .. tostring(e) .. ').')
        return
    end
    f:write(table.concat(lines, '\n') .. '\n')
    f:close()
    say('exported ' .. #dates .. (#dates == 1 and ' day' or ' days') .. ' to addons/BirdBrain/data/raising/' .. name)
end

-- The '>' line at the bottom of the panel: the single most useful thing to do next.
-- Order: egg watch -> a cure -> lost chick owner -> walks -> watches -> handkerchief
-- event -> carrots (unless full) -> the guide's care plan.
-- 1.14 (Valdimar): what to feed today. Global CT_FEED (carrottime.lua is at the 200-local
-- limit). Hunger is counted in "carrots": a starving chocobo takes about 3 to fill
-- (FOOD_INFO `hunger`); the check-up's phrase gives how many it can take, minus what was
-- fed after that check-up. Order: a medicine it needs, then one greens for affection
-- (never two in a day, none while sick), then carrots for the stats the plan still needs
-- (Zegham for DSC/RCP, Vomp for STR/END; San d'Orian is left out, sources disagree).
-- Foods you carry come first; a food you don't carry says so.
CT_FEED = {
    FILL = {['Gysahl Greens'] = 1, ['Sharug Greens'] = 0.75, ['Azouph Greens'] = 1.5,
        ['Vomp Carrot'] = 1, ['Zegham Carrot'] = 1, ["San d'Orian Carrot"] = 1,
        ['Chocolixir'] = 1.5, ['Gregarious Worm'] = 3},
    GREENS = {'Sharug Greens', 'Azouph Greens', 'Gysahl Greens'},
}
-- How many carrots' worth it can take, from the check-up phrase (nil = phrase not known).
function CT_FEED.room(phrase)
    local f = tostring(phrase or ''):lower()
    if f == '' then return nil end
    if f:find('completely full', 1, true) or f:find('stuffed', 1, true) then return 0 end
    if f:find('starv', 1, true) or f:find('famish', 1, true) or f:find('empty', 1, true)
        or f:find('very hungry', 1, true) then return 3 end
    if f:find('neither', 1, true) then return 1 end
    if f:find('slightly hungry', 1, true) or f:find('little hungry', 1, true) or f:find('bit hungry', 1, true) then return 1.5 end
    if f:find('hungry', 1, true) then return 2 end
    -- 1.23 (Valdimar: "almost full" still takes another feeding): any other "full" phrase
    -- leaves room for one more; only "completely full" is done
    if f:find('full', 1, true) or f:find('satisf', 1, true) then return 1 end
    return nil
end
-- Carrots' worth fed today.
function CT_FEED.units()
    local n = 0
    for food, c in pairs(fed_today()) do
        n = n + (tonumber(c) or 0) * (CT_FEED.FILL[food] or (FOOD_INFO[food] and FOOD_INFO[food].kind == 'Medicine' and 0) or 1)
    end
    return n
end
-- The check-up's food line was read: remember how much had been fed by then.
function CT_FEED.level_read()
    if settings then settings.food_seen = {date = today(), units = CT_FEED.units()} end
end
-- Room left now (nil = no check-up today).
function CT_FEED.left()
    if settings.food_date ~= today() then return nil end
    local room = CT_FEED.room(settings.food_level)
    if not room then return nil end
    local seen = settings.food_seen
    local before = (seen and seen.date == today()) and seen.units or 0
    return math.max(0, room - math.max(0, CT_FEED.units() - before))
end
-- Foods in the inventory, by name (cached 5 s). 1.22: also the satchel, sack and case;
-- CT_FEED.where[food] = the first bag that has it ('inventory' when you can trade it now).
CT_FEED.BAGS = {{0, 'inventory'}, {5, 'satchel'}, {6, 'sack'}, {7, 'case'}}
function CT_FEED.bag()
    local now = os.clock()
    if CT_FEED.bag_at and now - CT_FEED.bag_at < 5 then return CT_FEED.bag_cache end
    local counts, where = {}, {}
    local res_ok, res = pcall(require, 'resources')
    for _, b in ipairs(CT_FEED.BAGS) do
        local items = windower.ffxi.get_items and windower.ffxi.get_items(b[1])
        for _, it in ipairs(type(items) == 'table' and items or {}) do
            if type(it) == 'table' and it.id and it.id > 0 then
                local log_name = res_ok and res and res.items and res.items[it.id] and res.items[it.id].enl
                local f = FOOD_BY_LOWER.find_in(item_name(it.id)) or FOOD_BY_LOWER.find_in(log_name)
                if f then
                    counts[f] = (counts[f] or 0) + (tonumber(it.count) or 1)
                    where[f] = where[f] or b[2]
                end
            end
        end
    end
    CT_FEED.bag_at, CT_FEED.bag_cache, CT_FEED.where = now, counts, where
    return counts
end
-- Which stats the plan still wants: 'mental' (DSC/RCP below target), 'physical', or nil.
function CT_FEED.want()
    local t = settings.racing_targets or {}
    local function short(stat) return rank_value(settings.stats[stat] or 'F') < rank_value(t[stat] or 'F') end
    if short('Discernment') or short('Receptivity') then return 'mental' end
    if short('Strength') or short('Endurance') then return 'physical' end
    return nil
end
-- The plan: list of {food, n, why}, plus a note.
function CT_FEED.plan()
    local stage = current_stage()
    if stage == 'Egg' or stage == 'Retired' then return nil end
    local out, bag = {}, CT_FEED.bag()
    local left = CT_FEED.left()
    local sick = CONDITIONS.sick()
    -- a medicine (or salad) a condition today asks for, not given yet
    if settings.conditions_date == today() then
        for _, c in ipairs(bad_conditions()) do
            local food = c.cure and c.cure:match('^Feed (.-) or ') or (c.cure and c.cure:match('^Feed (.+)$'))
            if food and FOOD_INFO[food] and not CONDITIONS.cure_given(c) then
                out[#out + 1] = {food, 1, 'cures ' .. c.name}
                left = left and math.max(0, left - (CT_FEED.FILL[food] or 0))
            end
        end
    end
    if left == 0 then
        if #out > 0 then
            return out, 'it\'s completely full: give the medicine first thing tomorrow (a full chocobo wastes it)', true
        end
        return {}, 'nothing more today: it\'s full (more food gives it a stomachache)'
    end
    local want = CT_FEED.want()
    -- one greens for affection
    local greens_fed = 0
    for _, g in ipairs(CT_FEED.GREENS) do greens_fed = greens_fed + fed_count(g) end
    local af = (settings.affection or {}).level
    CT_FEED.fallback = nil
    if not sick and greens_fed == 0 and (not af or af <= 6) then
        -- 1.22 (Valdimar: "why am I being suggested Gysahl Greens?"): the greens that fit
        -- the plan, then the other good one; Gysahl (the weakest for affection) only as a
        -- note when neither is anywhere in your bags.
        local pick = want == 'mental' and 'Azouph Greens' or 'Sharug Greens'
        local other = want == 'mental' and 'Sharug Greens' or 'Azouph Greens'
        if not bag[pick] and bag[other] then pick = other end
        out[#out + 1] = {pick, 1, 'affection' .. (af and (' ' .. af .. '/8') or '')}
        if not bag[pick] and bag['Gysahl Greens'] then
            CT_FEED.fallback = 'no Azouph or Sharug Greens on you: Gysahl will do (smaller affection boost)'
        else
            CT_FEED.fallback = nil
        end
        left = left and math.max(0, left - (CT_FEED.FILL[pick] or 1))
    end
    -- carrots for the rest
    local carrot = want == 'physical' and 'Vomp Carrot' or 'Zegham Carrot'
    if not want and not bag[carrot] and bag['Vomp Carrot'] then carrot = 'Vomp Carrot' end
    local n = left and math.floor(left + 0.25) or nil
    -- 1.23: room left, however little, fits one more food (but not a greens AND a carrot)
    if n == 0 and left > 0 and out[#out] and not out[#out][1]:find('Greens', 1, true) then n = 1 end
    if n == 0 and left > 0 and #out == 0 then n = 1 end
    if n == nil or n > 0 then
        out[#out + 1] = {carrot, n, want == 'mental' and 'DSC/RCP' or (want == 'physical' and 'STR/END') or 'filler'}
    end
    local note = sick and 'sick: no greens today (two greens can make it sick)'
        or (greens_fed > 0 and 'greens done today: no second one')
        or CT_FEED.fallback
        or (left == nil and 'check up on it first to see how hungry it is') or nil
    return out, note
end
-- "1 Azouph Greens, 2 Zegham Carrots"; foods not carried marked "(none carried)".
function CT_FEED.text(plain)
    local list, note = CT_FEED.plan()
    if not list then return nil end
    local bag, parts = CT_FEED.bag(), {}
    for _, e in ipairs(list) do
        local n = e[2]
        parts[#parts + 1] = (n and (n .. ' ') or '') .. e[1] .. ((n or 2) ~= 1 and not e[1]:find('Greens') and 's' or '')
            .. ((not bag[e[1]] and ' (none carried)')
                or (CT_FEED.where and CT_FEED.where[e[1]] ~= 'inventory' and (' (in ' .. CT_FEED.where[e[1]] .. ')')) or '')
    end
    if #parts == 0 then return note or 'nothing more today', nil end
    return table.concat(parts, ', '), note
end

local function next_advice()
    local stage = current_stage()
    if stage == 'Egg' then
        if watched_today() then
            return 'Watched today - back tomorrow'
        end
        return 'Watch the egg today'
    end
    if stage == 'Retired' then
        return 'Retired - raising is finished'
    end
    local lc = settings.lost_chick
    if lc.active and not lc.done then
        local cands = chick_candidates()
        if #cands == 1 and (lc.initial ~= '' or lc.job ~= '' or lc.race ~= '') then
            return 'Lost chick: ask ' .. cands[1][1] .. (cands[1][6] and (' (' .. cands[1][6] .. ')') or '')
        end
    end
    if settings.conditions_date == today() then
        for _, c in ipairs(bad_conditions()) do
            if not CONDITIONS.cure_given(c) then   -- v3.9: a cure given today isn't asked for again
                return 'Cure ' .. c.name .. ': ' .. CONDITIONS.cure_text(c, true)
            end
        end
    end
    -- Low affection (0.39): greens first, then the usual walk, then stories / watches
    local af_lv = (settings.affection or {}).level
    if af_lv and af_lv <= 4 and not full_today() and not CONDITIONS.sick()
        and fed_count('Sharug Greens') + fed_count('Azouph Greens') + fed_count('Gysahl Greens') == 0 then
        return 'Affection ' .. af_lv .. '/8: feed ' .. (CT_FEED.want() == 'mental' and 'Azouph' or 'Sharug') .. ' Greens'
    end
    local age = current_age()
    if stage == 'Chick' then
        -- Daily care: walk until it can't, then watch over it until it can't.
        local e = energy_now()
        if not walks_blocked() then
            if e and walk_status(e) == 'yes' then
                return 'Walk it: ' .. walks_left(e) .. ' walk' .. (walks_left(e) == 1 and '' or 's')
                    .. ' left (energy ' .. e .. ')'
            end
            return 'Walk until out of energy (' .. care_count('walk') .. ' so far)'
        end
        if not watches_blocked() then
            if e then
                return 'Now watch over it: ~' .. watches_left(e) .. ' watches left'
            end
            return 'Now watch over it until out of energy (' .. care_count('watch') .. ')'
        end
        if age == 7 then
            return 'Day 7: White Handkerchief event tonight'
        end
    elseif (guide_phase() == 2 or guide_phase() == 3) and care_count('story') == 0 and care_count('walk') == 0 then
        -- 0.40 (Valdimar): walks train STR/END, which phase 2 trades away; stories
        -- train DSC/RCP and raise affection, for less energy
        return 'Tell it a story today (DSC/RCP + affection)'
    elseif (guide_phase() == 2 or guide_phase() == 3) then
        -- stories done: on to watches below
    elseif care_count('walk') == 0 and walks_blocked() then
        -- Not enough energy for a walk today (v3.8: was always "take a walk").
        if not watches_blocked() then
            return 'No energy for a walk today: watch over it'
        end
    elseif care_count('walk') == 0 then
        if care_today().energetic then
            return 'Full of energy: walk it today'
        end
        return 'Take your chocobo for a walk today'
    end
    -- Care plans raise stats every day without food, so from the chick stage on
    -- a plan that doesn't match the guide comes before the carrots.
    local step = guide_step()
    local cp = care_plan_state()
    if stage ~= 'Egg' and cp and (cp.ended or cp.name ~= step.plan) and step.plan ~= 'Retired' then
        if cp.ended then
            return 'Care plan ended: set ' .. step.plan
        elseif cp.name == 'Basic Care' then
            return 'Slow Basic Care: set ' .. step.plan
        end
        return 'Change care plan to ' .. step.plan
    end
    if af_lv and af_lv <= 4 and not watches_blocked() then
        return 'Affection ' .. af_lv .. '/8: stories, then watch until out of energy'
    end
    if guide_phase() == 1 then
        local left = 3 - fed_count('Vomp Carrot')
        if left > 0 and full_today() then
            return 'Completely full - skip the carrots today'
        elseif left > 0 then
            return 'Feed ' .. left .. ' more Vomp Carrot' .. (left == 1 and '' or 's') .. ' today'
        end
        if CT_SETUP.kamp_due() then
            return 'Kamp Kweh today (a small boost to one stat)'
        end
        return 'Plan: ' .. step.plan
    end
    return 'Plan: ' .. step.plan
end

-- Is today's care finished? (Egg: watched. Chick: walks and watches both
-- out of energy. Older: at least one walk.)
local function care_done_today()
    local stage = current_stage()
    if stage == 'Egg' then
        return watched_today()
    elseif stage == 'Chick' then
        return walks_blocked() and watches_blocked()
    elseif stage == 'Retired' then
        return true
    end
    -- 0.40: in phases 2-3 stories are the day's care (DSC/RCP + affection), not walks
    return care_count('walk') > 0 or care_count('story') > 0
end

-- Time left until the game's daily reset, as '5h 12m'.
local function reset_text()
    local sec = seconds_to_reset()
    return string.format('%dh %02dm', math.floor(sec / 3600), math.floor(sec % 3600 / 60))
end

-- Race record: wins and other placings.
local function race_totals()
    local wins, losses = 0, 0
    for _, r in ipairs(settings.race_history) do
        if r.place == 1 then
            wins = wins + 1
        else
            losses = losses + 1
        end
    end
    return wins, losses
end

------------------------------------------------------------------------
-- UI
------------------------------------------------------------------------

-- Fixed panel size, so it never grows or shrinks with the text.
local STAT_TEXT_WIDTH = 23      -- #"Better than average | B", the longest stat text
local PANEL_WIDTH = 5 + STAT_TEXT_WIDTH + 2 + 8 + 7   -- STR, text, bar, "-> SS" = 45

-- Colours (r, g, b)
local C = {
    title  = {255, 205,  95},   -- chocobo gold
    text   = {235, 232, 222},
    label  = {140, 150, 165},
    dim    = { 85,  90, 100},
    good   = {125, 215, 125},
    warn   = {255, 185,  80},
    gap    = {170, 120,  55},   -- rank still to gain
    accent = {125, 190, 255},
    bad    = {240, 105,  95},   -- danger (low affection)
    good_dim = { 80, 135,  85},   -- 1.19: held, but not one of your picks
    bad_dim  = {150,  80,  75},   -- 1.19: not held, not one of your picks
}

-- Wrap text in a colour code (Windower texts: \cs(r,g,b) ... \cr).
local function col(c, s)
    s = tostring(s)
    if s == '' then
        return ''
    end
    return string.format('\\cs(%d,%d,%d)%s\\cr', c[1], c[2], c[3], s)
end

-- 1.15 (Valdimar): the day's steps at the trainer, in order: the status report, asking
-- about its condition (the check-up), food, then care. The bottom line shows them all
-- (done ones green, the next one orange) and what to do for the next one.
CT_TODO = {STEPS = {'Report', 'Condition', 'Food', 'Care'}}
function CT_TODO.report_seen()
    if settings and settings.report_date ~= today() then settings.report_date = today(); save() end
end
-- Each step done today? Returns a table of booleans, by step name.
function CT_TODO.state()
    local st = {}
    st.Condition = settings.conditions_date == today() or settings.food_date == today()
        or ((settings.affection or {}).date == today())
    -- 1.21: the trainer gives the status report before you can ask about its condition,
    -- so a check-up today means the report was heard (even if BirdBrain missed its line)
    st.Report = settings.report_date == today() or st.Condition
    local list = CT_FEED.plan()
    local left = CT_FEED.left()
    st.Food = st.Condition and (left == 0 or (list ~= nil and #list == 0)) or false
    st.Care = care_done_today()
    return st
end
-- The steps line and what to do next.
function CT_TODO.lines()
    local stage = current_stage()
    if stage == 'Egg' or stage == 'Retired' then return nil, next_advice() end
    local st, parts, nxt = CT_TODO.state(), {}, nil
    for _, name in ipairs(CT_TODO.STEPS) do
        local colour = st[name] and C.good or (not nxt and C.warn) or C.dim
        if not st[name] and not nxt then nxt = name end
        parts[#parts + 1] = col(colour, name)
    end
    local detail
    if nxt == 'Report' then
        detail = 'Talk to the trainer: hear today\'s status report'
    elseif nxt == 'Condition' then
        detail = 'Ask about its condition (the check-up)'
    elseif nxt == 'Food' then
        local t = CT_FEED.text()
        detail = 'Feed ' .. (t or 'it')
    else
        detail = next_advice()
    end
    -- 1.24 (Valdimar): only the next thing to do; 1.20's "Care: <daily>" lines are gone
    return table.concat(parts, col(C.dim, ' > ')), detail, {}
end

-- Pad text with spaces to a width (used for lining up columns).
local function pad(s, n)
    s = tostring(s)
    if #s >= n then
        return s
    end
    return s .. string.rep(' ', n - #s)
end

-- Separator between items on one panel line.
local SEP = ' | '

-- A full-width line of dashes (also keeps the panel at its fixed width).
local function rule()
    return col(C.dim, string.rep('-', PANEL_WIDTH))
end

-- A section title in capitals, with optional text right-aligned on the same line.
-- BirdBrain: each section header ends in a [-] / [+] that folds the section
-- (clicked in the game window, or //brain fold <section>). CT_FOLD is a global:
-- this file is at Lua's 200-local limit. headers: header line -> section name.
CT_FOLD = {headers = {}, lines = {}}
-- 0.42: sections that pop out into windows of their own: {button, section, window title}
-- 0.45: the two abilities the player picked (the ability picker window). A chocobo
-- learns 2 at most and keeps them, so this decides which stories the plan tells.
-- What each does (BG-Wiki Chocobo Digging / Chocobo Racing, Huovos's notes):
CT_PICK = {ORDER = {'Treasure Finder', 'Bore', 'Burrow', 'Gallop', 'Canter', 'Auto-Regen'},
    INFO = {
        ['Treasure Finder'] = {'Digging', 'fewer digs that find nothing'},
        ['Bore']            = {'Digging', 'adds crystals, logs, shells, scales, ores'},
        ['Burrow']          = {'Digging', 'adds seeds, beastcoins, feathers, greens'},
        ['Gallop']          = {'Racing',  'STR counts one rank higher (top speed)'},
        ['Canter']          = {'Racing',  'END counts one rank higher (stamina)'},
        ['Auto-Regen']      = {'Racing',  'regains stamina during a race'},
    }, lines = {}}
-- 1.5 (Valdimar): the setup window - pick the chocobo type and plan, say whether
-- Kamp Kweh is possible, then the ability picker. Shown on the first load, and again
-- for the next chocobo once this one is fully raised (retired) or a new one is named.
CT_SETUP = {lines = {}, KAMP_NPCS = {Fonteloube = "San d'Oria", Gerahja = 'Bastok', ['Shaty-Monty'] = 'Windurst'},
    STYLE_ABOUT = {
        racer  = {'Racer', 'speed and stamina for races and chocobucks'},
        digger = {'Digger', 'more digs, fewer greens, rarer items'},
        combo  = {'Combo', 'a digger built on racing stats (the original plan)'},
    }}
CT_FOODW = {lines = {}, CATS = {
    {'Greens', {'Gysahl Greens', 'Sharug Greens', 'Azouph Greens'}, 'Staple food; greens raise affection.'},
    {'Carrots', {'Vomp Carrot', 'Zegham Carrot', "San d'Orian Carrot"}, 'Small stat boosts (often none seen).'},
    {'Pastes', {'Carrot Paste', 'Herb Paste', 'Vegetable Paste', 'Worm Paste'}, 'Chick food: fills less as it grows.'},
    {'Medicine', {'Gausebit Wildgrass', 'Tokopekko Wildgrass', 'Garidav Wildgrass'}, 'Cures; lost if fed to a full chocobo.'},
    {'Worms', {'Cupid Worm', 'Gregarious Worm', 'Parasite Worm'}, 'Fast affection / energy, at a cost.'},
    {'Energy', {'Chocolixir', 'Hi-Chocolixir', 'Chocotonic'}, 'Energy and waking it up.'},
    {'Salads', {'Celerity Salad', 'Tornado Salad'}, 'Cures and affection (chocobucks, Goblin Box).'},
    {'Other', {'Lethe Potage', 'Lethe Consomme', 'Potion'}, 'Ability erasers, and what does nothing.'},
}}
-- 1.25 (Valdimar): no [Plan] button; the plan stays in the main window.
CT_POP = {text = {}, BUTTONS = {{'Stats', 'stats', 'Stats'}, {'Care', "today's care", "Today's care"},
    {'Racing', 'racing', 'Racing'}}}
local function section(name, right)
    local folded = settings and settings.ui and settings.ui.folded and settings.ui.folded[name:lower()]
    local btn = col({200, 220, 255}, folded and ' [+]' or ' [-]')
    local left = col(C.label, name:upper())
    local plain_right = (right or ''):gsub('\\cs%(%d+,%d+,%d+%)', ''):gsub('\\cr', '')
    local space = math.max(1, PANEL_WIDTH - #name - #plain_right - 4)
    local l = left .. string.rep(' ', space) .. (right or '') .. btn
    CT_FOLD.headers[l] = name:lower()
    return l
end

-- Stage -> {day the next stage starts, its name}, for the 'Adolescent in 13d' countdown.
local NEXT_STAGE = {
    Egg = {4, 'Chick'},
    Chick = {19, 'Adolescent'},
    Adolescent = {29, 'Adult'},
    Adult = {129, 'Retired'},
}

-- 9-slot bar: '#' = current rank, '-' = still to gain for the target,
-- '.' = beyond the target.
local function rank_bar(cur, tgt)
    local c, t = rank_value(cur), rank_value(tgt)
    local met = c >= t
    return col(met and C.good or C.warn, string.rep('#', c))
        .. col(C.gap, string.rep('-', math.max(0, t - c)))
        .. col(C.dim, string.rep('.', #RANKS - math.max(c, t)))
end


-- One stat row: 'STR  Poor | F ^  #---....  -> S' (rank, change marker, bar, target).
local function stat_row(short, stat, width)
    local cur = settings.stats[stat] or 'F'
    local tgt = settings.racing_targets[stat] or 'F'
    local met = rank_value(cur) >= rank_value(tgt)
    local status = met and col(C.good, 'ok')
        or (col(C.label, '-> ') .. col(C.warn, tgt))
    local base = rank_text(cur)
    local mark = stat_marker(stat)
    local shown_txt = col(met and C.good or C.text, base)
    local used = #base
    if mark and #base + 2 <= width then
        shown_txt = shown_txt .. col(mark == '^' and C.good or C.warn, ' ' .. mark)
        used = used + 2
    end
    return col(C.label, short) .. '  ' .. shown_txt .. string.rep(' ', width + 2 - used)
        .. rank_bar(cur, tgt) .. '  ' .. status
end

-- Shorten a line to `width` visible characters, ignoring colour codes.
local function clip(line, width)
    local out, shown, i, open = {}, 0, 1, false
    while i <= #line do
        local code = line:match('^\\cs%(%d+,%d+,%d+%)', i)
        if code then
            out[#out + 1] = code
            open = true
            i = i + #code
        elseif line:sub(i, i + 2) == '\\cr' then
            out[#out + 1] = '\\cr'
            open = false
            i = i + 3
        else
            if shown == width - 1 and #line:sub(i):gsub('\\cs%(%d+,%d+,%d+%)', ''):gsub('\\cr', '') > 1 then
                out[#out + 1] = '~'
                break
            end
            out[#out + 1] = line:sub(i, i)
            shown = shown + 1
            i = i + 1
        end
    end
    if open then
        out[#out + 1] = '\\cr'
    end
    return table.concat(out)
end

-- Build the whole panel text from the current data, section by section, top to bottom.
-- Every line is clipped to PANEL_WIDTH at the end, so nothing can widen the panel.
local function build_panel()
    local lines = {}
    -- Add one line to the panel.
    local function add(l) lines[#lines + 1] = l end

    -- "Label  text...", wrapping the text by words under the label.
    local function add_wrapped(label, text, colour, label_w)
        local room = PANEL_WIDTH - label_w
        local row, first = '', true
        -- Write out the current wrapped row under the label (the label only on the first row).
        local function flush()
            add(col(C.label, pad(first and label or '', label_w)) .. col(colour, row))
            row, first = '', false
        end
        for word in tostring(text):gmatch('%S+') do
            if row ~= '' and #row + 1 + #word > room then
                flush()
            end
            row = row == '' and word or (row .. ' ' .. word)
        end
        flush()
    end

    local stat_w = STAT_TEXT_WIDTH

    local stage = current_stage()
    local age = current_age()
    local compact = settings.ui.compact

    -- Header: name, path / focus
    local ver = 'v' .. _addon.version
    local gap = math.max(2, PANEL_WIDTH - #settings.chocobo_name - #ver)
    add(col(C.title, settings.chocobo_name) .. string.rep(' ', gap) .. col(C.dim, ver))
    add(col(C.text, settings.nation ~= '' and (settings.nation .. ' stables') or 'Chocobo raising')
        .. col(C.dim, SEP) .. col(C.label, CT_PLAN.label()))
    -- 0.42: pop-out buttons (like PREMAforge's header buttons): each opens its section
    -- in a window of its own (green while it's out), so the main window stays small
    if CT_POP.ui then
        local popped = settings.ui.popped or {}
        popped.plan = nil
    popped.plan = nil     -- 1.25: the plan can't be popped out any more
        local row = {}
        for _, b in ipairs(CT_POP.BUTTONS) do
            row[#row + 1] = col(popped[b[2]] and C.good or {200, 220, 255}, '[' .. b[1] .. ']')
        end
        -- 0.51: the food window (every raising food and what it does)
        row[#row + 1] = col(CT_FOODW.open and C.good or {200, 220, 255}, '[Food]')
        add(table.concat(row, '  '))
        CT_POP.row = row[1]
    end
    add(rule())

    -- Age and stage
    -- Stage line: 'Chick | day 6 | Adolescent in 13d'.
    local nxt = NEXT_STAGE[stage]
    local stage_line = col(C.accent, stage) .. col(C.dim, SEP) .. col(C.text, 'day ' .. age)
    if nxt then
        local left = nxt[1] - age
        stage_line = stage_line .. col(C.dim, SEP)
            .. col(C.label, nxt[2] .. ' in ' .. left .. 'd')
    end
    add(stage_line)
    -- 1.26 (Valdimar): days left until care plans stop raising stats (day 64)
    if stage ~= 'Egg' and stage ~= 'Retired' and age then
        if age < 64 then
            local left = 64 - age
            add(col(C.label, pad('Stats', 8)) .. col(left <= 7 and C.warn or C.text, 'stop in ' .. left .. 'd')
                .. col(C.dim, ' (day 64: care plans end)'))
        else
            add(col(C.label, pad('Stats', 8)) .. col(C.dim, 'set since day 64 (tokens only)'))
        end
    end

    -- Energy (1.11, Valdimar): an HP-style bar. nui draws the '#'/'.' run as the game's
    -- gauge (nui_view's gauge_line) with the value at the right; the text overlay shows
    -- the cells. '~' = estimated.
    local e, est = energy_now()
    if e then
        local cells = 25   -- 4 energy a cell
        local filled = math.max(0, math.min(cells, math.floor(e * cells / 100 + 0.5)))
        local ws = walk_status(e)
        local bar_col = (ws == 'yes' and C.good) or (ws == 'maybe' and C.text) or C.warn
        add(col(C.label, pad('Energy', 8)) .. col(bar_col, string.rep('#', filled)) .. col(C.dim, string.rep('.', cells - filled))
            .. '  ' .. col(est and C.dim or C.text, (est and '~' or '') .. e .. '/100'))
    end

    -- Food line: level from the check-up (green full, orange hungry, grey if not checked
    -- today) and feedings today; wraps onto two lines if it's too long.
    local fed = fed_count()
    if stage ~= 'Egg' and (settings.food_level ~= '' or settings.likes ~= '' or fed > 0) then
        local fed_txt = 'fed ' .. fed .. ' today'
        local fed_col = fed > 0 and C.good or C.dim
        if settings.food_level ~= '' then
            local fresh = settings.food_date == today()
            local f = settings.food_level:lower()
            local fc = not fresh and C.dim
                or ((f:find('full', 1, true) or f:find('satisf', 1, true)) and C.good)
                or ((f:find('hungry', 1, true) or f:find('starv', 1, true) or f:find('empty', 1, true)) and C.warn)
                or C.text
            if 7 + #settings.food_level + #SEP + #fed_txt <= PANEL_WIDTH then
                add(col(C.label, pad('Food', 8)) .. col(fc, settings.food_level)
                    .. col(C.dim, SEP) .. col(fed_col, fed_txt))
            else
                add_wrapped('Food', settings.food_level, fc, 8)
                add(string.rep(' ', 7) .. col(fed_col, fed_txt))
            end
            if not fresh then
                add(string.rep(' ', 7) .. col(C.dim, '(not checked today)'))
            end
        else
            add(col(C.label, pad('Food', 8)) .. col(fed_col, fed_txt))
        end
        -- 1.14: what to feed today
        local ftxt, fnote = CT_FEED.text()
        if ftxt then
            add_wrapped('Feed', ftxt, (ftxt:find('nothing more', 1, true) and C.dim) or C.text, 8)
            if fnote and fnote ~= ftxt then add_wrapped('', fnote, C.dim, 8) end
        end
        if settings.likes ~= '' then
            add_wrapped('Likes', settings.likes, C.text, 8)
        end
    end
    -- Affection (0.39): the check-up's level, 1-8, with the change since the last day
    local af = settings.affection
    if stage ~= 'Egg' and af and af.level then
        local lv = af.level
        local base, same_day = CT_AFF.base(af)
        local trend = (base and lv > base) and (' +' .. (lv - base))
            or ((base and lv < base) and (' -' .. (base - lv)) or '')
        if trend ~= '' and same_day then trend = trend .. ' today (was ' .. base .. ')' end
        add(col(C.label, pad('Affect', 8)) .. col(lv <= 2 and C.bad or (lv <= 4 and C.warn or C.good), lv .. '/8 '
            .. CT_AFF.SHORT[lv]) .. col(lv < (base or lv) and C.bad or C.good, trend)
            .. (af.date ~= today() and col(C.dim, ' (' .. af.date:sub(6) .. ')') or ''))
    end
    if stage ~= 'Egg' and settings.conditions_date ~= '' then
        local fresh = settings.conditions_date == today()
        if #settings.conditions == 0 then
            add(col(C.label, pad('Status', 8)) .. col(C.dim, 'nothing unusual'
                .. (fresh and '' or ' (old check-up)')))
        else
            for i, name in ipairs(settings.conditions) do
                local c = CONDITION_BY_NAME[name] or {}
                add_wrapped(i == 1 and 'Status' or '', name, not fresh and C.dim or (c.good and C.good or C.warn), 8)
                if c.cure and not c.good and fresh then
                    local given = CONDITIONS.cure_given(c)
                    if given then
                        add_wrapped('', 'Cure given: ' .. given .. ' (clears by a later check-up)', C.good, 8)
                    else
                        add_wrapped('', 'Cure: ' .. CONDITIONS.cure_text(c), C.text, 8)
                    end
                end
            end
        end
    end

    if stage ~= 'Egg' and care_today().energetic then
        add_wrapped('Today', 'Full of energy: focus on physical care', C.good, 8)
    end

    if stage == 'Egg' then
        local watched = watched_today()
        add(col(C.label, 'Watches ') .. col(C.text, settings.egg_watches or 0)
            .. col(C.dim, SEP)
            .. (watched and col(C.good, 'watched today') or col(C.warn, 'not watched today')))
    end

    -- Stats (not shown for an egg; there's nothing to raise yet)
    if stage ~= 'Egg' then
        add('')
        add(section('Stats', col(C.label, 'now') .. col(C.dim, ' / ') .. col(C.label, 'target')))
        add(stat_row('STR', 'strength', stat_w))
        add(stat_row('END', 'endurance', stat_w))
        add(stat_row('DSC', 'discernment', stat_w))
        add(stat_row('RCP', 'receptivity', stat_w))

        if not compact then
            -- Today's care: walks. Watches and scolds are shown only when
            -- they happened, and don't count as care.
            local function n(action, label)
                local c = care_count(action)
                local limit = care_limit(action)
                if limit then
                    local colour = (c >= limit and C.good) or (c > 0 and C.text) or C.dim
                    return col(colour, label .. ' ' .. c .. '/' .. limit)
                end
                return col(c > 0 and C.good or C.dim, label .. ' ' .. c)
            end
            local walks = care_count('walk')
            if stage == 'Chick' then
                -- Chick: walks until out of energy, then watches until out of energy.
                local function row(action, label)
                    local c = care_count(action)
                    local out = (action == 'walk') and walks_blocked() or watches_blocked()
                    return col(out and C.good or (c > 0 and C.text or C.dim), pad(label .. ' ' .. c, 10))
                        .. (out and col(C.dim, 'out of energy') or col(C.dim, 'keep going'))
                end
                local walk_out, watch_out = walks_blocked(), watches_blocked()
                local status = (walk_out and watch_out) and col(C.good, 'done')
                    or (walk_out and col(C.text, 'now watches')) or col(C.text, 'walks first')
                add('')
                add(section("Today's care", status))
                add(row('walk', 'Walk'))
                add(row('watch', 'Watch'))
                if care_count('scold') > 0 then
                    local se = tonumber(care_today().scold_energy)
                    add(col(C.text, 'Scold ' .. care_count('scold') .. (se and (' (-' .. se .. ' energy)') or '')))
                end
            else
            local done = care_done_today()   -- 0.42: stories count in phases 2-3, as the hint says
            add('')
            add(section("Today's care", col(done and C.good or C.text, done and 'done' or 'not done')))
            local seen = {}
            if care_count('watch') > 0 then
                seen[#seen + 1] = col(C.text, 'Watch ' .. care_count('watch'))
            end
            if care_count('scold') > 0 then
                local se = tonumber(care_today().scold_energy)
                seen[#seen + 1] = col(C.text, 'Scold ' .. care_count('scold') .. (se and (' (-' .. se .. ' energy)') or ''))
            end
            if care_count('compete') > 0 then
                local won = tonumber(care_today().compete_won) or 0
                seen[#seen + 1] = col(C.text, 'Compete ' .. care_count('compete')
                    .. (won > 0 and (' (won ' .. won .. ')') or ''))
            end
            if #seen > 0 then
                add(table.concat(seen, '    '))
            end
            if care_count('story') > 0 then
                -- its own line: with the reaction it's too long to share one
                local se = tonumber(care_today().story_energy)
                local re = care_today().story_react
                add(col(C.text, 'Story ' .. care_count('story') .. (se and (' (-' .. se .. ' energy)') or ''))
                    .. (re and col(C.dim, '  ' .. re) or ''))
            end
            add(n('walk', 'Walk'))
            end
            local kl = CT_SETUP.kamp_line()   -- 1.5: Kamp Kweh reminder
            if kl then add(kl) end
        end

        if not compact and settings.ui.guide then
            -- Raising guide: today's plan and what comes next
            local step = guide_step()
            local p = guide_phase()
            add('')
            add(section('Plan', col(C.dim, 'phase ' .. p .. '/4: ') .. col(C.text, GUIDE_PHASES[p].name)))
            add(col(C.label, pad('Now', 8)) .. col(C.accent, step.plan))
            add_wrapped('', step.why, C.dim, 8)
            if step.until_ then
                add(col(C.label, pad('Until', 8)) .. col(C.text, step.until_))
            end
            local cp = care_plan_state()
            if cp then
                local match = cp.name == step.plan
                local when = cp.ended and ' (ended)' or (cp.days > 0 and (', day ' .. cp.day .. '/' .. cp.days)
                    or (', day ' .. cp.day))
                local note = (cp.name == 'Basic Care' and not match) and ' - small gains only' or ''
                add_wrapped('Set', cp.name .. when .. note, (match and not cp.ended) and C.good or C.warn, 8)
            else
                add(col(C.label, pad('Set', 8)) .. col(C.dim, 'read at the next check-up'))
            end
            -- 1.20 (Valdimar): the Daily lines moved to the bottom, under the Care step
            if step.next then
                add(col(C.label, pad('Next', 8)) .. col(C.dim, step.next))
            end
        end

        if not compact then
            -- Abilities and races
            add('')
            local abil = active_abilities()
            if #abil == 0 then
                add(col(C.label, pad('Learned', 8)) .. col(C.dim, 'none yet'))
            else
                -- wrap the list so it never runs past the panel width
                local row, first = '', true
                for i, a in ipairs(abil) do
                    local piece = a .. (i < #abil and ',' or '')
                    if row ~= '' and 8 + #row + 1 + #piece > PANEL_WIDTH then
                        add(col(C.label, pad(first and 'Learned' or '', 8)) .. col(C.text, row))
                        row, first = '', false
                    end
                    row = row == '' and piece or (row .. ' ' .. piece)
                end
                add(col(C.label, pad(first and 'Learned' or '', 8)) .. col(C.text, row))
            end
            -- 1.18 (Valdimar): one story a line, story -> the ability it teaches, picks first
            -- (bright, "pick"), the rest dim. Columns after 2+ spaces line up on nui's grid.
            -- 1.19 (Valdimar): every story, held or not: the story green when you hold its key
            -- item, red when you don't (bright for your picks, muted for the others), then the
            -- ability, then learned / have / need for picks and skip for the rest.
            local owned = {}
            for _, st in ipairs(STORIES) do
                owned[#owned + 1] = st
            end
            table.sort(owned, function(a, b)
                local pa, pb = not SKIP_ABILITY[a.ability], not SKIP_ABILITY[b.ability]
                if pa ~= pb then return pa end
                return (a.name:match('[Ss]tory of an? (%S+)') or a.name) < (b.name:match('[Ss]tory of an? (%S+)') or b.name)
            end)
            -- 1.8: stories for your picks still to get: their walk and friends
            local need = {}
            for _, ability in ipairs(CT_PICK.get()) do
                local st = story_for_ability(ability)
                if st and not settings.abilities[ability] and not has_story(st) then
                    need[#need + 1] = ability .. ': ' .. CT_FRIEND.progress(st)
                end
            end
            for i, l in ipairs(need) do
                add_wrapped(i == 1 and 'Walks' or '', l, C.text, 8)
            end
            for i, st in ipairs(owned) do
                local word = st.name:match('[Ss]tory of an? (%S+)') or st.name
                local picked = not SKIP_ABILITY[st.ability]
                local learned = settings.abilities[st.ability]
                local held = has_story(st)
                local wc = held and (picked and C.good or C.good_dim) or (picked and C.bad or C.bad_dim)
                local status = (learned and col(C.accent, 'learned'))
                    or (picked and (held and col(C.good, 'have') or col(C.bad, 'need')))
                    or col(C.dim, 'skip')
                add(col(C.label, pad(i == 1 and 'Stories' or '', 8))
                    .. col(wc, pad(word, 11))
                    .. col(picked and C.text or C.dim, pad(st.ability, 17))
                    .. status)
            end
            -- 1.7 (Valdimar): no Friends line; walk friends are still counted (//brain friends)

            -- Lost chick quest in progress: clues and who it could be. Holding the diligent
            -- story (its reward) or knowing Treasure Finder means it's over (0.46).
            local lc = settings.lost_chick
            local dil = story_for_ability('Treasure Finder')
            if lc.active and not lc.done and ((dil and has_story(dil)) or settings.abilities['Treasure Finder']) then
                lc.done, lc.active = true, false
            end
            if lc.active and not lc.done then
                add('')
                add(section('Lost chick', col(C.dim, chick_nation())))
                add_wrapped('Clues', chick_clue_text(), C.text, 8)
                local names = {}
                for _, o in ipairs(chick_candidates()) do
                    names[#names + 1] = o[1] .. (o[6] and (' ' .. o[6]) or '')
                end
                add_wrapped('Owner', #names > 0 and table.concat(names, ', ') or 'no match - check clues',
                    #names == 1 and C.good or C.text, 7)
            end

            -- Racing: exact values from the chocobo's card, riding, race record
            local card = settings.card
            if card or #settings.race_history > 0 then
                add('')
                add(section('Racing', card and col(C.dim, 'card read ' .. CARD.md(card))
                    or col(C.dim, 'no card read')))
                -- 1.17 (Valdimar): the registered chocobo on top with its stats, the latest form
                -- under it, both laid out the same: a title line, the STR/END/DSC/RCP heads and a
                -- row of `value rank` cells, values right-aligned so the rank letters line up.
                -- The latest form's ranks are green where better than the registration, red where
                -- worse, then the verdict (CARD.verdict). No untraded form: today's stats instead.
                local reg = settings.race_reg
                local form = settings.race_form
                -- nui_view puts a run that follows 2+ spaces on the digit grid, so each value
                -- (right-aligned in 3 digits) and each rank letter is its own run: the letters
                -- line up whether or not a row has values.
                local IND = 2
                local function cells(ranks, against, values)
                    local out = ''
                    for i, st in ipairs(STAT_NAMES) do
                        local v = rank_value(ranks[st])
                        local a = against and rank_value(against[st])
                        local c = (not a or a == 0 or v == 0 or v == a) and C.text or (v > a and C.good or C.bad)
                        local num = values and tonumber(values[st]) and tostring(values[st]) or ''
                        local cell = string.rep(' ', 3 - #num) .. num .. '  ' .. (v > 0 and RANKS[v] or '?')
                        out = out .. col(c, i < 4 and pad(cell, 10) or cell)
                    end
                    return out
                end
                local function heads()
                    add(pad('', IND) .. col(C.dim, pad('STR', 10) .. pad('END', 10) .. pad('DSC', 10) .. 'RCP'))
                end
                local function title(label, note)
                    add(col(C.label, pad(label, 13)) .. col(C.dim, note or ''))
                end
                -- Registered
                if reg and reg.date then
                    title('Registered', (settings.chocobo_name or '') .. ', ' .. CARD.md(reg))
                    heads()
                    add(pad('', IND) .. cells(reg.ranks or {}, nil, reg.values))
                else
                    title('Registered', 'not yet')
                end
                -- Latest form (or today's stats)
                local new_ranks, new_values, new_title, new_note
                if form and form.date and (not reg or (reg.date or '') <= form.date) and form.ranks then
                    new_ranks, new_values = form.ranks, form.values
                    new_title = 'Latest form'
                    new_note = (form.read and CARD.md(form, 'read_at', 'read') or CARD.md(form)) .. ', not traded'
                else
                    new_ranks = settings.stats
                    new_values = (card and card.date == today()) and card.values or nil
                    new_title = 'Now'
                    new_note = new_values and 'today\'s card' or 'today\'s check-up'
                end
                add('')
                title(new_title, new_note)
                heads()
                add(pad('', IND) .. cells(new_ranks, reg and reg.ranks, new_values))
                if reg and reg.ranks then
                    local kind, vtext = CARD.verdict(new_ranks, reg.ranks)
                    if kind == 'same' then
                        add(pad('', IND) .. col(C.dim, vtext))
                    else
                        add_wrapped('', vtext, (kind == 'better' and C.good) or (kind == 'worse' and C.warn) or C.text, IND)
                    end
                end
                -- Riding and nature come from the latest card
                if card then
                    add('')
                    local r = ride_stats(card)
                    add(col(C.label, pad('Ride', 8)) .. col(C.text,
                        string.format('%.1f%% speed, %d min', r.speed, r.time)))
                    add(col(C.label, pad('', 8)) .. col(C.dim,
                        string.format('silks: %.1f%%, %d min', r.speed_silks, r.time_silks)))
                    add_wrapped('Nature', card.temperament, C.text, 8)
                end
                local wins, losses = race_totals()
                if #settings.race_history == 0 then
                    add(col(C.label, pad('Races', 8)) .. col(C.dim, 'none yet'))
                else
                    add(col(C.label, pad('Races', 8)) .. col(C.good, wins .. (wins == 1 and ' win' or ' wins'))
                        .. '  ' .. col(C.text, losses .. ' other'))
                end
            end
        end
    end

    -- Next step
    add(rule())
    -- 1.15: the day's steps, then what to do for the next one
    local steps, detail, extra = CT_TODO.lines()
    if steps then add(col(C.label, pad('Today', 8)) .. steps) end
    add_wrapped('> ', detail, C.text, 2)     -- wraps instead of being cut off
    for _, e in ipairs(extra or {}) do add_wrapped('', e[1], e[2], 2) end

    -- Folded sections: keep the header, drop its lines up to the next header or
    -- the closing rule (blank lines between sections stay). CT_FOLD.lines: the
    -- header lines' numbers, for the window's buttons.
    local folded = settings.ui.folded or {}
    local popped = settings.ui.popped or {}
    popped.plan = nil     -- 1.25: the plan can't be popped out any more
    local shown, skipping = {}, false
    local out          -- the popped section being collected (0.42)
    CT_FOLD.lines = {}
    CT_POP.text = {}
    for _, l in ipairs(lines) do
        local name = CT_FOLD.headers[l]
        local plain = l:gsub('\\cs%(%d+,%d+,%d+%)', ''):gsub('\\cr', '')
        if name then
            out = nil
            if popped[name] and CT_POP.ui and CT_POP.ui[name] then
                -- out of the main window, into its own: header with [x], never folded
                out = {(l:gsub('%[[%-%+]%]', '[x]'))}
                CT_POP.text[name] = out
                if shown[#shown] and shown[#shown]:gsub('\\cs%(%d+,%d+,%d+%)', ''):gsub('\\cr', '') == '' then
                    shown[#shown] = nil        -- the blank line before it goes too
                end
                skipping = true
            else
                skipping = folded[name] and true or false
                shown[#shown + 1] = l
                CT_FOLD.lines[#shown] = name
            end
        elseif plain:match('^%-%-%-+$') then
            skipping, out = false, nil
            shown[#shown + 1] = l
        elseif out and plain ~= '' then
            out[#out + 1] = l
        elseif not skipping or plain == '' then
            shown[#shown + 1] = l
        end
        if CT_POP.row and l == CT_POP.row or (CT_POP.row and l:sub(1, #CT_POP.row) == CT_POP.row) then
            CT_FOLD.lines[#shown] = '__pop'
        end
    end
    CT_FOLD.headers = {}
    for i, l in ipairs(shown) do
        shown[i] = clip(l, PANEL_WIDTH)
    end
    return table.concat(shown, '\n')
end

-- (CT_FOLD.toggle is set below, once update_ui exists)
-- Redraw the panel and decide whether it's shown: in npc mode only while talking to a
-- raising NPC (or peeked open); in always mode when visible is on. Also moves the guide
-- to its next phase when the current goal is met.
local function update_ui()
    if not ui then
        return
    end

    if not settings or not char_name then
        ui:hide()
        return
    end

    if settings.ui.guide and guide_advance() then
        save()
        say('raising guide: phase ' .. guide_phase() .. '/4 - ' .. GUIDE_PHASES[guide_phase()].name
            .. '. Targets updated.')
    end

    ui:text(build_panel())
    ui:pos(settings.ui.x, settings.ui.y)

    local shown
    if settings.ui.mode == 'always' then
        shown = settings.ui.visible
    else
        shown = talking or peek or os.clock() < peek_until
    end

    -- the setup window (1.5): first load, and for the next chocobo. 1.6 (Valdimar): while
    -- it's up it's the only raising window; the others show once it's done or closed.
    CT_SETUP.check_bird()
    if CT_SETUP.ui then
        if shown and not CT_SETUP.open and not CT_SETUP.dismissed and CT_SETUP.needed() then
            CT_SETUP.start()
            return
        end
        if shown and CT_SETUP.open then
            CT_SETUP.ui:text(CT_SETUP.text())
            if not CT_SETUP.placed then
                local ax, ay = NV.anchor_pos()   -- where the raising window would be
                CT_SETUP.ui:pos(ax or 700, ay or 200)
                CT_SETUP.placed = true
            end
            CT_SETUP.ui:show()
            ui:hide()
            if CT_PICK.ui then CT_PICK.ui:hide() end
            if CT_FOODW.ui then CT_FOODW.ui:hide() end
            for _, w in pairs(CT_POP.ui or {}) do w:hide() end
            return
        end
        CT_SETUP.ui:hide()
    end
    if shown then
        ui:show()
    else
        ui:hide()
    end
    -- the ability picker (0.45): asked for by itself once, when no picks are saved
    if CT_PICK.ui then
        if shown and not settings.ability_pick and not CT_PICK.open and not CT_PICK.dismissed
            and not CT_SETUP.open and current_stage() ~= 'Egg' then
            CT_PICK.show()
            return
        end
        if CT_PICK.migrated then
            CT_PICK.migrated = nil
            say('abilities: Treasure Finder + Auto-Regen are your picks (//brain abilities to change).')
        end
        if shown and CT_PICK.open then
            CT_PICK.ui:text(CT_PICK.text())
            if not CT_PICK.placed then
                local ax, ay = NV.anchor_pos()
                CT_PICK.ui:pos(math.max(0, (ax or 700) - 400), ay or 200)
                CT_PICK.placed = true
            end
            CT_PICK.ui:show()
        else
            CT_PICK.ui:hide()
        end
    end
    -- the food window (0.51): shown with the main window while it's open
    if CT_FOODW.ui then
        if shown and CT_FOODW.open then
            CT_FOODW.ui:text(CT_FOODW.text())
            if CT_FOODW.placed ~= char_name then
                local fp = settings.ui.food_pos
                local ax, ay = NV.anchor_pos()
                CT_FOODW.ui:pos(fp and fp.x or math.max(0, (ax or 700) - 420), fp and fp.y or ay or 200)
                CT_FOODW.placed = char_name
            end
            CT_FOODW.ui:show()
        else
            CT_FOODW.ui:hide()
        end
    end
    -- the pop-out windows: shown with the main window, while their section is out
    for name, w in pairs(CT_POP.ui or {}) do
        local t = shown and (settings.ui.popped or {})[name] and CT_POP.text[name]
        if t then
            for i, l in ipairs(t) do t[i] = clip(l, PANEL_WIDTH) end
            w:text(table.concat(t, '\n'))
            local pp = (settings.ui.pop_pos or {})[name]
            if not pp and CT_POP.placed[name] ~= char_name then
                -- first time out: in a column left of the main window, under the others
                -- that are out (about 16 px a line plus the frame); dragging saves a spot
                local ax, ay = NV.anchor_pos()
                local y = ay or 200
                for _, b in ipairs(CT_POP.BUTTONS) do
                    if b[2] == name then break end
                    local ot = (settings.ui.popped or {})[b[2]] and CT_POP.text[b[2]]
                    if ot then y = y + #ot * 16 + 50 end
                end
                pp = {x = math.max(0, (ax or 700) - 360), y = y}
            end
            if pp and CT_POP.placed[name] ~= char_name then w:pos(pp.x, pp.y); CT_POP.placed[name] = char_name end
            w:show()
        else
            w:hide()
        end
    end
end

-- fold / unfold a section of the panel (its name in lower case: 'stats', "today's care"...)
function CT_FOLD.toggle(name, value)
    settings.ui.folded = settings.ui.folded or {}
    if value == nil then value = not settings.ui.folded[name] end
    settings.ui.folded[name] = value or nil
    save()
    update_ui()
end

CT_PLAN.refresh = function() update_ui() end

-- The ability picks (0.45). Learned abilities always count as picked.
function CT_PICK.get()
    local p = settings and settings.ability_pick
    if type(p) == 'table' and p[1] then
        return p
    end
    return {'Treasure Finder', settings and settings.second_ability or 'Canter'}
end
function CT_PICK.picked(ability)
    for _, a in ipairs(CT_PICK.get()) do
        if a == ability then return true end
    end
    return false
end
function CT_PICK.skip(ability)
    if settings and settings.abilities and settings.abilities[ability] then
        return false
    end
    return not CT_PICK.picked(ability)
end

-- The picker window: open it with the current picks (learned ones can't be changed)
function CT_PICK.show(suggest)
    if not settings then return end
    local d = {}
    for _, a in ipairs(CT_PICK.ORDER) do
        if settings.abilities[a] then d[#d + 1] = a end
    end
    -- suggest (0.47): a new plan's pair, ticked but not saved
    for _, a in ipairs(suggest or settings.ability_pick or {}) do
        if #d < 2 and not settings.abilities[a] then d[#d + 1] = a end
    end
    CT_PICK.draft, CT_PICK.open = d, true
    CT_PICK.note = suggest and ('suggested for the ' .. CT_PLAN.name() .. ' plan') or nil
    update_ui()
end
function CT_PICK.close()
    CT_PICK.open, CT_PICK.dismissed = false, true
    update_ui()
end
function CT_PICK.toggle(ability)
    local d = CT_PICK.draft
    if settings.abilities[ability] then
        CT_PICK.note = ability .. ' is learned already'
    else
        local at
        for i, a in ipairs(d) do if a == ability then at = i end end
        if at then
            table.remove(d, at)
            CT_PICK.note = nil
        elseif #d < 2 then
            d[#d + 1] = ability
            CT_PICK.note = nil
        else
            -- two picked: the newest one that isn't learned makes way
            for i = #d, 1, -1 do
                if not settings.abilities[d[i]] then
                    CT_PICK.note = d[i] .. ' swapped for ' .. ability
                    d[i] = ability
                    break
                end
            end
        end
    end
    update_ui()
end
function CT_PICK.save()
    local d = CT_PICK.draft or {}
    if #d < 2 then
        CT_PICK.note = 'pick two first'
        return update_ui()
    end
    settings.ability_pick = {d[1], d[2]}
    settings.second_ability = d[1] == 'Treasure Finder' and d[2] or d[1]
    CT_PICK.open, CT_PICK.dismissed = false, true
    save()
    say('abilities picked: ' .. d[1] .. ' + ' .. d[2] .. '. The plan teaches these (//brain abilities to change).')
    update_ui()
end
-- The window's text; CT_PICK.lines maps a line to its ability or button
function CT_PICK.text()
    local d = CT_PICK.draft or {}
    local L = {}
    CT_PICK.lines = {}
    local btn = {200, 220, 255}
    local function add(l, what) L[#L + 1] = l; CT_PICK.lines[#L] = what end
    add(col(C.label, pad('CHOOSE TWO ABILITIES', 34)) .. col(btn, '[x]'), '__close')
    add(col(C.dim, 'A chocobo learns 2 at most and keeps them.'))
    add(col(C.dim, 'Click to pick; learning needs DSC D (64+).'))
    for _, a in ipairs(CT_PICK.ORDER) do
        local info = CT_PICK.INFO[a]
        local on = false
        for _, x in ipairs(d) do if x == a then on = true end end
        local st = story_for_ability(a)
        local where = settings.abilities[a] and col(C.good, 'learned')
            or (st and has_story(st) and col(C.text, 'story: have it'))
            or col(C.dim, 'story: ' .. (st and story_how(st) or '?'))
        add('')
        add(col(on and C.good or C.text, pad(a, 17)) .. col(info[1] == 'Racing' and C.accent or C.warn, pad(info[1], 17))
            .. col(on and C.good or btn, on and '[x]' or '[ ]'), a)
        add('  ' .. col(C.dim, info[2]))
        add('  ' .. where)
    end
    add('')
    add(col(C.text, 'Picked: ' .. (#d > 0 and table.concat(d, ' + ') or 'none')))
    add(col(CT_PICK.note and C.warn or C.dim, pad(CT_PICK.note or (#d == 2 and 'Save to keep them' or 'pick ' .. (2 - #d) .. ' more'), 34))
        .. col(btn, '[Save]'), '__save')
    return table.concat(L, '\n')
end

-- CRA Racing Form (0.54, Valdimar's ask, from Ivaar's chococard addon): the form
-- (item 2402) carries the chocobo's exact stat values in its extdata, like a chococard
-- (decode_card). Read it from the inventory into settings.race_form, so the Racing
-- section's New form row shows what trading it in would register. A form for another
-- chocobo (different fingerprint) is left alone. Returns the form read, or nil.
-- 0.56 (Valdimar): card / form / registration dates show the player's own date (MM-DD);
-- records from before 0.56 have only the game day (Japan's) and show that
-- 1.16 (Valdimar): one verdict for a new form against the registration, used by the
-- racing window and the chat line after a form is read. Ups and downs by rank; when both,
-- a racer plan keeps the registration if STR or END would drop (top speed and stamina
-- matter most in a race), otherwise it's the player's call.
-- Returns kind ('better' | 'worse' | 'mixed' | 'same'), text, up list, down list.
function CARD.verdict(new_ranks, reg_ranks)
    local SHORT = {strength = 'STR', endurance = 'END', discernment = 'DSC', receptivity = 'RCP'}
    local up, down, phys_down = {}, {}, false
    for _, st in ipairs(STAT_NAMES) do
        local v, a = rank_value(new_ranks[st]), rank_value(reg_ranks[st])
        if v > 0 and a > 0 and v > a then up[#up + 1] = SHORT[st] .. ' ' .. RANKS[v] end
        if v > 0 and a > 0 and v < a then
            down[#down + 1] = SHORT[st] .. ' ' .. RANKS[v]
            if st == 'strength' or st == 'endurance' then phys_down = true end
        end
    end
    local racer = settings.guide_plan == 'racer' or settings.guide_plan == 'racer2'
    if #up > 0 and #down == 0 then
        return 'better', 'Better (' .. table.concat(up, ', ') .. '): make a form and re-register', up, down
    elseif #down > 0 and #up == 0 then
        return 'worse', 'Worse (' .. table.concat(down, ', ') .. '): keep the registered form', up, down
    elseif #up > 0 then
        local t = 'Up ' .. table.concat(up, ', ') .. ', down ' .. table.concat(down, ', ')
        if racer and phys_down then
            return 'worse', t .. ': keep the registered form (STR/END matter most in a race)', up, down
        end
        return 'mixed', t .. ': your call', up, down
    end
    return 'same', 'same as registered', up, down
end
function CARD.md(rec, at_key, date_key)
    if not rec then return '' end
    local at = rec[at_key or 'at']
    if at then return os.date('%m-%d', at) end
    local d = rec[date_key or 'date']
    return d and d:sub(6) or '?'
end
CT_MD = CARD.md      -- for the guide code above CARD's declaration
function CARD.form_import(quiet, title)
    if not settings then return nil end
    local forms, pick = {}, nil
    for _, f in ipairs(inventory_cards()) do
        if f.id == 2402 then forms[#forms + 1] = f end
    end
    for _, f in ipairs(forms) do
        if settings.card_fingerprint ~= '' and card_fingerprint(f.card) == settings.card_fingerprint then pick = f end
    end
    if not pick and (settings.card_fingerprint or '') == '' and #forms == 1 then pick = forms[1] end
    if not pick then
        if not quiet then
            say(#forms == 0 and 'no CRA Racing Form in your inventory (get one: trainer -> Request documentation -> Racing form).'
                or ('the CRA Racing Form' .. (#forms > 1 and 's' or '') .. ' in your inventory '
                    .. (#forms > 1 and 'are' or 'is') .. ' for another chocobo.'))
        end
        return nil
    end
    local c = pick.card
    local ranks = {}
    for _, st in ipairs(STAT_NAMES) do ranks[st] = value_rank(c.values[st]) end
    local old = settings.race_form
    settings.race_form = {date = (old and old.date) or today(), at = old and old.at, read = today(), read_at = os.time(), ranks = ranks,
        values = c.values, abilities = c.abilities}
    save()
    update_ui()
    if not quiet then
        print_card('[BirdBrain] ' .. (title or 'CRA Racing Form'), c)
        local reg = settings.race_reg
        if reg and reg.ranks then
            local kind, vtext = CARD.verdict(ranks, reg.ranks)
            say(kind == 'better' and (vtext:gsub(': make a form and re%-register', '') .. ' than registered: trade it to the race clerk.')
                or (kind == 'same' and 'no rank better than the registration.')
                or ('vs registered: ' .. vtext .. '.'))
        end
    end
    return c
end
-- read the form a moment after "Obtained: CRA racing form." (the item lands after the line)
windower.register_event('prerender', function()
    if CARD.form_at and os.clock() >= CARD.form_at then
        CARD.form_at = nil
        CARD.form_import(false, 'New CRA form detected')
    end
    -- 0.55: a new chococard: read it (it updates the stats when it's this chocobo's)
    if CARD.card_at and os.clock() >= CARD.card_at then
        CARD.card_at = nil
        read_card(true)
        local pick
        for _, f in ipairs(inventory_cards()) do
            if f.id == 2339 or f.id == 2342 then
                if not pick or card_fingerprint(f.card) == settings.card_fingerprint then pick = f end
            end
        end
        if pick then
            print_card('[BirdBrain] New Chococard detected', pick.card)
            save()
            update_ui()
        end
    end
end)

-- The setup window (1.5). settings.setup = {done, chocobo, style, plan, kamp, at}.
function CT_SETUP.needed()
    if not settings then return false end
    local su = settings.setup
    if not su or not su.done then return true end
    local name = settings.chocobo_name or ''
    if su.chocobo ~= name then
        -- set up before the chocobo had its name, or for the next chocobo: adopt it
        if su.chocobo == 'My Chocobo' or su.chocobo == '__next' or name == 'My Chocobo' then
            su.chocobo = name
            save()
            return false
        end
        return true                      -- another chocobo than the one set up
    end
    -- this one is fully raised: set up the next one
    return current_stage() == 'Retired'
end
-- 1.12: a new chocobo. Stories (key items), walk friends, abilities and the bird's own
-- readings belong to the old one: keep them in settings.past_chocobos, start the new one clean.
CT_SETUP.PER_BIRD = {'stories', 'friends', 'friend_walk', 'abilities', 'stats', 'stat_changes',
    'conditions', 'conditions_date', 'lost_chick', 'care_plan', 'energy', 'card', 'card_fingerprint',
    'hatch_date', 'age_days', 'egg_watches', 'last_watch_date', 'guide_phase', 'food_level', 'food_date'}
CT_SETUP.PER_BIRD_NIL = {'affection', 'race_form', 'race_reg', 'ability_pick', 'kamp_done'}
-- settings.bird = the chocobo whose stories / friends / abilities are loaded. A new name
-- (a new chocobo after retiring, or another one) moves the old data to past_chocobos.
function CT_SETUP.check_bird()
    if not settings then return end
    local name = settings.chocobo_name or ''
    if name == '' or name == 'My Chocobo' or name == settings.bird then return end
    if settings.bird and settings.bird ~= '' and settings.bird ~= 'My Chocobo' then
        CT_SETUP.new_bird(settings.bird, name)
    end
    settings.bird = name
    save()
end
function CT_SETUP.new_bird(old_name, new_name)
    local past = {name = old_name or '?', at = os.time(), date = today()}
    local any = false
    for _, k in ipairs(CT_SETUP.PER_BIRD) do
        past[k] = settings[k]
        if type(settings[k]) == 'table' and next(settings[k]) then any = true end
        settings[k] = deep_copy(defaults[k])
    end
    for _, k in ipairs(CT_SETUP.PER_BIRD_NIL) do
        past[k] = settings[k]
        settings[k] = nil
    end
    settings.second_ability = defaults.second_ability
    settings.past_chocobos = settings.past_chocobos or {}
    table.insert(settings.past_chocobos, 1, past)
    while #settings.past_chocobos > 10 do table.remove(settings.past_chocobos) end
    CT_PICK.dismissed = nil
    -- the name of a chocobo kept before (a misread name, or switched back): bring its data back
    for i, b in ipairs(settings.past_chocobos) do
        if i > 1 and new_name and b.name == new_name then
            for _, k in ipairs(CT_SETUP.PER_BIRD) do if b[k] ~= nil then settings[k] = b[k] end end
            for _, k in ipairs(CT_SETUP.PER_BIRD_NIL) do settings[k] = b[k] end
            table.remove(settings.past_chocobos, i)
            say(new_name .. "'s stories, walk friends and abilities are back.")
            return
        end
    end
    if any then
        say('new chocobo' .. (new_name and (' ' .. new_name) or '') .. ': stories, walk friends and abilities start over'
            .. (old_name and old_name ~= '__next' and (' (' .. old_name .. "'s are kept in past chocobos)") or '') .. '.')
    end
end
function CT_SETUP.start()
    local su = settings.setup or {}
    local style = 'racer'
    for st, list in pairs(CT_PLAN.STYLES) do
        for _, n in ipairs(list) do if n == CT_PLAN.name() then style = st end end
    end
    CT_SETUP.draft = {step = 1, style = style, plan = CT_PLAN.name(),
        kamp = su.kamp or settings.kamp_kweh or false}
    CT_SETUP.open, CT_SETUP.dismissed = true, false
    update_ui()
end
function CT_SETUP.close()
    CT_SETUP.open, CT_SETUP.dismissed = false, true
    say('setup closed - //brain setup opens it again.')
    update_ui()
end
-- a click: step through, back, choose
function CT_SETUP.click(what)
    local d = CT_SETUP.draft
    if not d then return end
    if what == '__close' then return CT_SETUP.close() end
    if what == '__back' then
        d.step = math.max(1, d.step - 1)
        if d.step == 2 and #CT_PLAN.STYLES[d.style] < 2 then d.step = 1 end
        d.note = nil
    elseif what:sub(1, 6) == 'style:' then
        d.style = what:sub(7)
        d.plan = CT_PLAN.STYLES[d.style][1]
        d.step = #CT_PLAN.STYLES[d.style] > 1 and 2 or 3
    elseif what:sub(1, 5) == 'plan:' then
        d.plan, d.step = what:sub(6), 3
    elseif what == 'kamp:yes' or what == 'kamp:no' then
        d.kamp, d.step = what == 'kamp:yes', 4
        -- 1.7: the abilities step: learned ones, then the saved picks or the plan's pair
        if not d.picks then
            d.picks = {}
            for _, a in ipairs(CT_PICK.ORDER) do
                if settings.abilities[a] then d.picks[#d.picks + 1] = a end
            end
            for _, a in ipairs(settings.ability_pick or CT_PLAN.PICKS[d.plan] or {}) do
                local have = false
                for _, x in ipairs(d.picks) do if x == a then have = true end end
                if #d.picks < 2 and not have then d.picks[#d.picks + 1] = a end
            end
        end
    elseif what:sub(1, 5) == 'pick:' then
        local ab, p = what:sub(6), d.picks
        if settings.abilities[ab] then
            d.note = ab .. ' is learned already'
        else
            local at
            for i, a in ipairs(p) do if a == ab then at = i end end
            if at then table.remove(p, at); d.note = nil
            elseif #p < 2 then p[#p + 1] = ab; d.note = nil
            else
                for i = #p, 1, -1 do
                    if not settings.abilities[p[i]] then d.note = p[i] .. ' swapped for ' .. ab; p[i] = ab; break end
                end
            end
        end
    elseif what == '__picks' then
        if #(d.picks or {}) < 2 then d.note = 'pick two first' else d.step, d.note = 5, nil end
    elseif what == '__finish' then
        return CT_SETUP.finish()
    end
    update_ui()
end
function CT_SETUP.finish()
    local d = CT_SETUP.draft
    local retired = current_stage() == 'Retired'
    settings.setup = {done = true, chocobo = retired and '__next' or settings.chocobo_name,
        style = d.style, plan = d.plan, kamp = d.kamp, at = os.time()}
    settings.kamp_kweh = d.kamp
    -- 1.7: the abilities come from the setup's own step
    if d.picks and #d.picks >= 2 then
        settings.ability_pick = {d.picks[1], d.picks[2]}
        settings.second_ability = d.picks[1] == 'Treasure Finder' and d.picks[2] or d.picks[1]
    end
    CT_SETUP.open, CT_SETUP.draft = false, nil
    CT_PICK.dismissed = true      -- picked here: the picker doesn't open by itself
    save()
    say('setup done: ' .. CT_PLAN.LABEL[d.plan] .. (d.picks and (', ' .. table.concat(d.picks, ' + ')) or '')
        .. (d.kamp and ', Kamp Kweh daily' or '') .. (retired and ' (for your next chocobo)' or '')
        .. '. //brain setup to change it.')
    CT_PICK.from_setup = true     -- CT_PLAN.set: don't open the picker over it
    CT_PLAN.set(d.plan)
    CT_PICK.from_setup = nil
    update_ui()
end
function CT_SETUP.text()
    local d = CT_SETUP.draft or {step = 1}
    local L, btn = {}, {200, 220, 255}
    CT_SETUP.lines = {}
    local function add(l, what) L[#L + 1] = l; CT_SETUP.lines[#L] = what end
    add(col(C.label, pad('CHOCOBO SETUP  ' .. d.step .. '/5', 40))
        .. col(btn, d.step > 1 and '[<]  [x]' or '    [x]'), '__close')
    add('')
    if d.step == 1 then
        add(col(C.text, 'What kind of chocobo are you raising?'))
        for _, st in ipairs({'racer', 'digger', 'combo'}) do
            local a = CT_SETUP.STYLE_ABOUT[st]
            add('')
            add(col(st == d.style and C.good or btn, '[' .. a[1] .. ']'), 'style:' .. st)
            add('  ' .. col(C.dim, a[2]))
        end
    elseif d.step == 2 then
        add(col(C.text, 'Which ' .. d.style .. ' plan?'))
        for i, n in ipairs(CT_PLAN.STYLES[d.style]) do
            add('')
            add(col(n == d.plan and C.good or btn, '[' .. CT_PLAN.LABEL[n]:gsub(' plan$', '') .. ']'), 'plan:' .. n)
            add('  ' .. col(C.dim, CT_PLAN.ABOUT[n]))
        end
    elseif d.step == 3 then
        add(col(C.text, 'Can you do Kamp Kweh?'))
        add(col(C.dim, 'Another of your characters raising a hatched, named'))
        add(col(C.dim, 'chocobo, in the same zone: talk to Gerahja (Bastok),'))
        add(col(C.dim, 'Fonteloube (San d\'Oria) or Shaty-Monty (Windurst).'))
        add(col(C.dim, 'A small boost to one stat, once a day.'))
        add('')
        add(col(d.kamp and C.good or btn, '[Yes]') .. '   ' .. col(d.kamp == false and C.good or btn, '[No]'), '__kamp')
    elseif d.step == 4 then
        add(col(C.text, 'Choose two abilities'))
        add(col(C.dim, 'A chocobo learns 2 at most and keeps them;'))
        add(col(C.dim, 'learning a story needs DSC D (64+).'))
        local sug = CT_PLAN.PICKS[d.plan]
        if sug then add(col(C.dim, 'Suggested for this plan: ' .. table.concat(sug, ' + '))) end
        for _, a in ipairs(CT_PICK.ORDER) do
            local info = CT_PICK.INFO[a]
            local on = false
            for _, x in ipairs(d.picks or {}) do if x == a then on = true end end
            local st = story_for_ability(a)
            add('')
            add(col(on and C.good or C.text, pad(a, 17)) .. col(info[1] == 'Racing' and C.accent or C.warn, pad(info[1], 17))
                .. col(on and C.good or btn, on and '[x]' or '[ ]'), 'pick:' .. a)
            add('  ' .. col(C.dim, info[2]))
            add('  ' .. (settings.abilities[a] and col(C.good, 'learned')
                or col(C.dim, 'story: ' .. (st and story_how(st) or '?'))))
        end
        add('')
        add(col(C.text, 'Picked: ' .. (#(d.picks or {}) > 0 and table.concat(d.picks, ' + ') or 'none')))
        add(col(d.note and C.warn or C.dim, pad(d.note or (#(d.picks or {}) == 2 and '' or 'pick ' .. (2 - #(d.picks or {})) .. ' more'), 34))
            .. col(btn, '[Next]'), '__picks')
    else
        add(col(C.text, 'Ready:'))
        -- one value column (after 2+ spaces, so nui puts it on the grid)
        add('  ' .. col(C.text, pad('Plan', 12)) .. col(C.accent, CT_PLAN.LABEL[d.plan]))
        add('  ' .. col(C.text, pad('', 12)) .. col(C.dim, CT_PLAN.ABOUT[d.plan]))
        add('  ' .. col(C.text, pad('Abilities', 12)) .. col(C.good, table.concat(d.picks or {}, ' + ')))
        add('  ' .. col(C.text, pad('Kamp Kweh', 12)) .. col(d.kamp and C.good or C.dim, d.kamp and 'yes, reminded daily' or 'no'))
        add('')
        add(col(C.dim, pad('', 34)) .. col(btn, '[Finish]'), '__finish')
    end
    return table.concat(L, '\n')
end
-- Kamp Kweh (1.5): done today? (marked when you talk to a Kamp NPC, or //brain kamp done)
function CT_SETUP.kamp_due()
    return settings and settings.kamp_kweh and settings.kamp_done ~= today()
        and current_stage() ~= 'Egg' and current_stage() ~= 'Retired'
end
function CT_SETUP.kamp_line()
    if not (settings and settings.kamp_kweh) or current_stage() == 'Egg' or current_stage() == 'Retired' then return nil end
    local done = settings.kamp_done == today()
    local who = settings.nation == 'Bastok' and 'Gerahja' or settings.nation == "San d'Oria" and 'Fonteloube'
        or settings.nation == 'Windurst' and 'Shaty-Monty' or 'the Kamp NPC'
    return col(C.text, 'Kamp ') .. col(done and C.good or C.warn, done and 'done today' or ('not yet - ' .. who))
end
windower.register_event('prerender', function()
    if not (settings and settings.kamp_kweh) or settings.kamp_done == today() then return end
    local now = os.clock()
    if now < (CT_SETUP.kamp_t or 0) then return end
    CT_SETUP.kamp_t = now + 1
    local me = windower.ffxi.get_player()
    if not me or me.status ~= 4 then return end
    local t = windower.ffxi.get_mob_by_target('t')
    if t and CT_SETUP.KAMP_NPCS[t.name] then
        settings.kamp_done = today()
        save()
        say('Kamp Kweh noted for today (' .. t.name .. '). //brain kamp undo if you didn\'t play.')
        update_ui()
    end
end)

-- The food window (0.51, Valdimar's ask): every raising food and what it does, a tab
-- per kind of food. Its data is FOOD_INFO (//brain food <name> prints the same).
function CT_FOODW.toggle(value)
    if value == nil then value = not CT_FOODW.open end
    CT_FOODW.open = value and true or false
    update_ui()
end
-- step the tab by d (wrapping round), or go to tab `to`
function CT_FOODW.page(d, to)
    local n = #CT_FOODW.CATS
    CT_FOODW.tab = to or ((((CT_FOODW.tab or 1) - 1 + d) % n) + 1)
    CT_FOODW.open = true
    update_ui()
end
function CT_FOODW.text()
    local W = 50
    local L = {}
    CT_FOODW.lines = {}
    local btn = {200, 220, 255}
    local function add(l, what) L[#L + 1] = l; CT_FOODW.lines[#L] = what end
    -- a labelled value, wrapped to the window (later lines indented under the value)
    local function row(label, v, c)
        local none = v == nil or v == '-'
        local words, line, first = {}, '', true
        for w in tostring(none and 'none' or v):gmatch('%S+') do words[#words + 1] = w end
        for i, w in ipairs(words) do
            if #line + #w + 1 > W - 12 and line ~= '' then
                add((first and ('  ' .. col(C.label, pad(label, 10))) or string.rep(' ', 12)) .. col(none and C.dim or c or C.text, line))
                first, line = false, w
            else
                line = line == '' and w or (line .. ' ' .. w)
            end
        end
        add((first and ('  ' .. col(C.label, pad(label, 10))) or string.rep(' ', 12)) .. col(none and C.dim or c or C.text, line))
    end
    local tab = CT_FOODW.tab or 1
    local cat = CT_FOODW.CATS[tab]
    add(col(C.label, pad('RAISING FOOD', W - 13)) .. col(btn, '[<]  [>]  [x]'), '__close')
    local tabs = {}
    for i, c in ipairs(CT_FOODW.CATS) do
        tabs[#tabs + 1] = col(i == tab and C.good or btn, '[' .. c[1] .. ']')
        if i == 4 then add(table.concat(tabs, ' '), '__tabs'); tabs = {} end
    end
    if #tabs > 0 then add(table.concat(tabs, ' '), '__tabs') end
    add(col(C.dim, cat[3]))
    local full = full_today()
    for _, f in ipairs(cat[2]) do
        local fi = FOOD_INFO[f] or {}
        local n = fed_count(f)
        add('')
        add(col(C.accent, pad(f, 22)) .. col(C.dim, pad(fi.kind or '', 20))
            .. col(n > 0 and C.good or C.dim, n > 0 and ('fed ' .. n) or ''))
        row('Does', fi.effect)
        row('Stats', fi.stats)
        row('Affect', fi.aff, (fi.aff or ''):find('^up') and C.good or ((fi.aff or ''):find('^down') and C.warn))
        row('Energy', fi.energy)
        row('Hunger', fi.hunger)
        local cures = {}
        for _, c in ipairs(CONDITIONS) do
            if not c.good and c.cure and c.cure:lower():find(f:lower(), 1, true) then cures[#cures + 1] = c.name end
        end
        if #cures > 0 then row('Cures', table.concat(cures, ', '), C.good) end
        if fi.seen then row('Seen', fi.seen) end
        if fi.note then row('Note', fi.note) end
    end
    add('')
    add(col(full and C.warn or C.dim, full and 'Completely full today: more food is force-feeding.'
        or ('Fed today: ' .. fed_count() .. '. //brain food <name> prints one in chat.')))
    return table.concat(L, '\n')
end

-- pop a section out into its own window, or back (0.42); name in lower case
function CT_POP.toggle(name, value)
    settings.ui.popped = settings.ui.popped or {}
    if value == nil then value = not settings.ui.popped[name] end
    settings.ui.popped[name] = value or nil
    if CT_POP.placed then CT_POP.placed[name] = nil end   -- placed again when it next opens
    save()
    update_ui()
end

-- Create the panel's text object (Windower texts library): dark background, Consolas.
local function create_ui()
    ui = NV.wrap(texts.new('', {
        pos = {x = defaults.ui.x, y = defaults.ui.y},
        bg = {visible = true, alpha = 210, red = 18, green = 20, blue = 28},
        text = {
            font = 'Consolas', size = 10, alpha = 255,
            red = C.text[1], green = C.text[2], blue = C.text[3],
            stroke = {width = 1, alpha = 160, red = 0, green = 0, blue = 0},
        },
        flags = {draggable = true, bold = false, italic = false},
        padding = 8,
    }), 'text', {x = defaults.ui.x, y = defaults.ui.y})
    -- BirdBrain: drawn by nui as a game window titled BirdBrain (drag it anywhere on it);
    -- it stays during events (status 4), which is what talking to the trainer is
    NV.group({view = 'raise', main = true, anchored = true, block = ui, title = 'BirdBrain', in_events = true, -- shown while talking to the trainer
        button_lines = function()
            local t = {}
            for n in pairs(CT_FOLD.lines) do t[#t + 1] = n end
            return t
        end,
        on_click = function(line, label)
            local f = CT_FOLD.lines[line]
            if f == '__pop' then
                for _, b in ipairs(CT_POP.BUTTONS) do
                    if label == '[' .. b[1] .. ']' then CT_POP.toggle(b[2]) end
                end
                if label == '[Food]' then CT_FOODW.toggle() end
            elseif f then
                CT_FOLD.toggle(f)
            end
        end})
    -- 0.45: the ability picker window
    CT_PICK.ui = NV.wrap(texts.new('', {
        pos = {x = 500, y = 200},
        bg = {visible = true, alpha = 220, red = 18, green = 20, blue = 28},
        text = {font = 'Consolas', size = 10, alpha = 255, red = C.text[1], green = C.text[2], blue = C.text[3],
            stroke = {width = 1, alpha = 160, red = 0, green = 0, blue = 0}},
        flags = {draggable = true, bold = false, italic = false},
        padding = 8,
    }), 'text', {x = 500, y = 200})
    NV.group({view = 'raise', block = CT_PICK.ui, title = 'Abilities', in_events = true,
        button_lines = function()
            local t = {}
            for n, what in pairs(CT_PICK.lines) do t[#t + 1] = n end
            return t
        end,
        on_click = function(line)
            local what = CT_PICK.lines[line]
            if what == '__close' then CT_PICK.close()
            elseif what == '__save' then CT_PICK.save()
            elseif what then CT_PICK.toggle(what) end
        end})
    -- 1.5: the setup window
    CT_SETUP.ui = NV.wrap(texts.new('', {
        pos = {x = 500, y = 200},
        bg = {visible = true, alpha = 220, red = 18, green = 20, blue = 28},
        text = {font = 'Consolas', size = 10, alpha = 255, red = C.text[1], green = C.text[2], blue = C.text[3],
            stroke = {width = 1, alpha = 160, red = 0, green = 0, blue = 0}},
        flags = {draggable = true, bold = false, italic = false},
        padding = 8,
    }), 'text', {x = 500, y = 200})
    NV.group({view = 'raise', main = true, block = CT_SETUP.ui, title = 'Setup', in_events = true,   -- main: keeps the raising view up while it's the only window
        button_lines = function()
            local t = {}
            for n in pairs(CT_SETUP.lines) do t[#t + 1] = n end
            return t
        end,
        on_click = function(line, label)
            local what = CT_SETUP.lines[line]
            if what == '__close' then
                CT_SETUP.click(label == '[<]' and '__back' or '__close')
            elseif what == '__kamp' then
                if label == '[Yes]' then CT_SETUP.click('kamp:yes') elseif label == '[No]' then CT_SETUP.click('kamp:no') end
            elseif what then
                CT_SETUP.click(what)
            end
        end})
    -- 0.51: the food window
    CT_FOODW.ui = NV.wrap(texts.new('', {
        pos = {x = 500, y = 200},
        bg = {visible = true, alpha = 220, red = 18, green = 20, blue = 28},
        text = {font = 'Consolas', size = 10, alpha = 255, red = C.text[1], green = C.text[2], blue = C.text[3],
            stroke = {width = 1, alpha = 160, red = 0, green = 0, blue = 0}},
        flags = {draggable = true, bold = false, italic = false},
        padding = 8,
    }), 'text', {x = 500, y = 200})
    NV.group({view = 'raise', block = CT_FOODW.ui, title = 'Food', in_events = true,
        on_moved = function(x, y)
            settings.ui.food_pos = {x = x, y = y}
            save()
        end,
        button_lines = function()
            local t = {}
            for n in pairs(CT_FOODW.lines) do t[#t + 1] = n end
            return t
        end,
        on_click = function(line, label)
            local what = CT_FOODW.lines[line]
            if what == '__close' and label == '[x]' then CT_FOODW.toggle(false)
            elseif what == '__close' and label == '[<]' then CT_FOODW.page(-1)
            elseif what == '__close' and label == '[>]' then CT_FOODW.page(1)
            elseif what == '__tabs' and label then
                for i, c in ipairs(CT_FOODW.CATS) do
                    if label == '[' .. c[1] .. ']' then CT_FOODW.page(0, i) end
                end
            end
        end})
    -- 0.42: a window per section that can pop out, each with its own spot
    CT_POP.ui, CT_POP.placed = {}, {}
    for i, b in ipairs(CT_POP.BUTTONS) do
        local name = b[2]
        local w = NV.wrap(texts.new('', {
            pos = {x = 860, y = 120 + (i - 1) * 40},
            bg = {visible = true, alpha = 210, red = 18, green = 20, blue = 28},
            text = {font = 'Consolas', size = 10, alpha = 255, red = C.text[1], green = C.text[2], blue = C.text[3],
                stroke = {width = 1, alpha = 160, red = 0, green = 0, blue = 0}},
            flags = {draggable = true, bold = false, italic = false},
            padding = 8,
        }), 'text', {x = 860, y = 120 + (i - 1) * 40})
        CT_POP.ui[name] = w
        NV.group({view = 'raise', block = w, title = b[3], in_events = true,
            on_moved = function(x, y)
                settings.ui.pop_pos = settings.ui.pop_pos or {}
                settings.ui.pop_pos[name] = {x = x, y = y}
                save()
            end,
            button_lines = function() return {1} end,
            on_click = function(line) if line == 1 then CT_POP.toggle(name, false) end end})
    end
end

------------------------------------------------------------------------
-- Commands
------------------------------------------------------------------------

-- //brain name <name>
local function set_name(name)
    if name == '' then
        err('usage: //brain name <name>')
        return
    end
    settings.chocobo_name = name
    save()
    update_ui()
    say('name set to ' .. name .. '.')
end

-- //brain stat / //brain target: record a current rank, or set a target rank.
local function set_rank(which, stat, rank)
    local s = normalize_stat(stat)
    local r = normalize_rank(rank)

    if not s then
        err('stat must be strength, endurance, discernment or receptivity (or str/end/dsc/rcp).')
        return
    end
    if not r then
        err('rank must be one of ' .. table.concat(RANKS, ', ') .. '.')
        return
    end

    if which == 'target' then
        settings.racing_targets[s] = r
        say(STAT_LABELS[s] .. ' target set to ' .. r .. '.')
    else
        note_stat_change(s, settings.stats[s], r)
        settings.stats[s] = r
        say(STAT_LABELS[s] .. ' recorded as ' .. rank_text(r) .. '.')
    end
    save()
    update_ui()
end

-- //brain hatch <YYYY-MM-DD>: the age is worked out from the hatch date from then on.
local function set_hatch_date(date)
    if not date_to_time(date) then
        err('hatch date must be YYYY-MM-DD.')
        return
    end
    settings.hatch_date = date
    settings.age_days = current_age()
    save()
    update_ui()
    say('hatch date set to ' .. date .. ' (age ' .. current_age() .. ' days).')
end

-- //brain age <days>: set the age by hand (clears the hatch date).
local function set_age(days)
    days = valid_number(days)
    if not days then
        err('age must be a non-negative whole number.')
        return
    end
    settings.age_days = days
    settings.hatch_date = ''
    save()
    update_ui()
    say('age set to ' .. days .. ' days.')
end

-- Add (n = 1) or take back (n = -1) one care action for today.
local function record_care(action, n)
    if debug_log_hook then
        debug_log_hook('counted ' .. action .. ' ' .. (n > 0 and '+' or '') .. n)
    end
    local d = today()
    settings.care_log[d] = settings.care_log[d] or {}
    local t = settings.care_log[d]
    local before = tonumber(t[action]) or 0
    if n > 0 and care_limit(action) and before >= care_limit(action) then
        return nil      -- already at the daily limit
    end
    t[action] = math.max(0, before + n)

    if action == 'watch' then
        if current_stage() == 'Egg' and t.watch ~= before then
            settings.egg_watches = math.max(0, (tonumber(settings.egg_watches) or 0) + n)
        end
        settings.last_watch_date = t.watch > 0 and d or ''
    end

    -- keep 30 days of history
    local cutoff = os.date('%Y-%m-%d', os.time() - 30 * 86400)
    for day in pairs(settings.care_log) do
        if day < cutoff then
            settings.care_log[day] = nil
        end
    end

    save()
    update_ui()
    return t[action]
end

-- The chat line after logging care: 'walk logged - 2 today.' (egg: total watches).
local function care_message(action)
    if action == 'watch' and current_stage() == 'Egg' then
        local w = tonumber(settings.egg_watches) or 0
        return 'egg watched - ' .. w .. (w == 1 and ' watch' or ' watches') .. ' so far.'
    end
    local c = care_count(action)
    local limit = care_limit(action)
    return CARE_LABEL[action] .. ' logged - ' .. c .. (limit and ('/' .. limit) or '') .. ' today.'
end

-- //brain watch (add one) / //brain watches <n> (set the egg's total).
local function set_watches(count)
    -- No number (or "+"): log one watch for today (egg or chick).
    if count == nil or count == '' or count == '+' then
        local stage = current_stage()
        if stage ~= 'Egg' and stage ~= 'Chick' then
            err('watching is tracked for the Egg and Chick stages. Current stage: ' .. stage .. '.')
            return
        end
        record_care('watch', 1)
        say(care_message('watch'))
        return
    end
    count = valid_number(count)
    if not count then
        err('watches must be a non-negative whole number.')
        return
    end
    if current_stage() ~= 'Egg' then
        err('watch count is for the egg phase. Current stage: ' .. current_stage() .. '.')
        return
    end
    settings.egg_watches = count
    save()
    update_ui()
    say('egg-phase watches recorded as ' .. count .. '.')
end

-- //brain ability <name> [off]: record or remove a learned ability.
local function set_ability(words)
    if #words == 0 then
        say('abilities: ' .. format_list(active_abilities()))
        return
    end

    local remove = false
    if lower(words[#words]) == 'off' or lower(words[#words]) == 'remove' then
        remove = true
        table.remove(words)
    end

    local name = title_case(table.concat(words, ' '))
    if name == '' then
        err('usage: //brain ability <name> [off]')
        return
    end

    if remove then
        settings.abilities[name] = nil
        say(name .. ' removed.')
    else
        settings.abilities[name] = true
        say(name .. ' recorded as learned.')
    end
    save()
    update_ui()
end

-- //brain care: today's care so far and the time to the reset.
local function show_care()
    if current_stage() == 'Chick' or current_stage() == 'Egg' then
        local parts = {}
        for _, a in ipairs(CARE_ACTIONS) do
            parts[#parts + 1] = CARE_LABEL[a] .. ' ' .. care_count(a)
        end
        say('today (' .. today() .. ', reset in ' .. reset_text() .. '): ' .. table.concat(parts, ', '))
        return
    end
    say('today (' .. today() .. ', reset in ' .. reset_text() .. '): walks ' .. care_count('walk')
        .. ', watches ' .. care_count('watch') .. ', scolds ' .. care_count('scold') .. ', fed ' .. fed_count())
end

-- Care actions that can be logged by hand: watch, scold, walk.
local function care_action(task)
    if task == 'watch' or task == 'scold' or task == 'walk' or task == 'compete' or task == 'story' then
        return task
    end
    if task == 'competition' or task == 'race' then
        return 'compete'
    end
    return nil
end

-- //brain care / undo / walk / scold: log or take back care. `sub` can be a count
-- (//brain undo walk 3).
local function log_care(task, undo, sub)
    task = lower(task)
    if task == '' then
        show_care()
        return
    end

    local action = care_action(task)
    local times = tonumber(sub)
    if action and times and times > 1 and times == math.floor(times) then
        for _ = 1, times - 1 do
            record_care(action, undo and -1 or 1)
        end
    end
    if action then
        if record_care(action, undo and -1 or 1) == nil then
            say('already at ' .. care_limit(action) .. ' ' .. CARE_LABEL[action]
                .. 's today (the daily limit) - not counted.')
            return
        end
        if undo then
            say(CARE_LABEL[action] .. ' taken back - ' .. care_count(action) .. ' today.')
        else
            say(care_message(action))
        end
        return
    end

    err('care task must be watch, scold, walk, compete or story (food: //brain feed).')
end

-- //brain note <text>: a dated note.
local function add_note(text)
    if text == '' then
        err('usage: //brain note <text>')
        return
    end
    settings.notes[#settings.notes + 1] = today() .. ' ' .. text
    save()
    say('note added (' .. #settings.notes .. ' total).')
end

-- //brain notes [clear]: list or clear the notes.
local function list_notes(arg)
    if lower(arg) == 'clear' then
        settings.notes = {}
        save()
        say('notes cleared.')
        return
    end
    if #settings.notes == 0 then
        say('no notes.')
        return
    end
    for i, n in ipairs(settings.notes) do
        windower.add_to_chat(207, string.format('  %d. %s', i, n))
    end
end

-- Record a race result (place 1 = win, 0 = loss).
local function add_race(place)
    settings.race_history[#settings.race_history + 1] = {date = today(), place = place}
    save()
    update_ui()
    local wins, losses = race_totals()
    say('race recorded (' .. (place == 1 and 'win' or ('place ' .. place)) .. '). Total: '
        .. wins .. ' won / ' .. losses .. ' other.')
end

-- //brain race win | loss | place <n> | history | clear
local function race_command(sub, arg)
    sub = lower(sub)
    if sub == 'win' then
        add_race(1)
    elseif sub == 'loss' or sub == 'lose' then
        add_race(0)
    elseif sub == 'place' then
        local p = valid_number(arg)
        if not p or p < 1 then
            err('usage: //brain race place <number>')
            return
        end
        add_race(p)
    elseif sub == 'history' or sub == '' then
        local h = settings.race_history
        if #h == 0 then
            say('no races recorded.')
            return
        end
        local wins, losses = race_totals()
        say(#h .. ' races: ' .. wins .. ' won / ' .. losses .. ' other. Last 10:')
        for i = math.max(1, #h - 9), #h do
            local r = h[i]
            local result = r.place == 1 and 'win' or (r.place == 0 and 'loss' or ('place ' .. r.place))
            windower.add_to_chat(207, string.format('  %s  %s', r.date or '?', result))
        end
    elseif sub == 'clear' then
        settings.race_history = {}
        save()
        update_ui()
        say('race history cleared.')
    else
        err('usage: //brain race win | loss | place <n> | history | clear')
    end
end

-- //brain status choco: a summary of the chocobo in chat.
local function status()
    say(settings.chocobo_name .. ' - ' .. (settings.nation ~= '' and settings.nation or 'raising') .. ', age '
        .. current_age() .. ' days (' .. current_stage() .. ')')
    for _, s in ipairs(STAT_NAMES) do
        windower.add_to_chat(207, string.format('  %-12s %-25s (target %s)',
            STAT_LABELS[s], rank_text(settings.stats[s]),
            rank_text(settings.racing_targets[s])))
    end
    if settings.food_level ~= '' then
        windower.add_to_chat(207, '  Food: ' .. settings.food_level
            .. (settings.food_date == today() and '' or ' (as of ' .. settings.food_date .. ')'))
    end
    if settings.likes ~= '' then
        windower.add_to_chat(207, '  Likes: ' .. settings.likes)
    end
    windower.add_to_chat(207, '  Abilities: ' .. format_list(active_abilities()))
    windower.add_to_chat(207, '  Next: ' .. next_advice())
end

------------------------------------------------------------------------
-- Chat-detection state
------------------------------------------------------------------------

local last_watch_time = 0        -- os.time() of the last auto-counted watch
local last_watch_line = ''       -- the egg line that was counted (to skip its copy)
local last_feed_line, last_feed_time = '', 0      -- last feeding line counted (to skip its copies)
local pending_trade = nil       -- {foods = {[food] = n}, time}: food traded to the trainer, waiting for its feeding line
local checkup_start = 0          -- os.time() the last check-up began
local walk_find_time = 0         -- os.time() the trainer said the chocobo found something
local last_find_line, last_find_time = '', 0      -- last walk find counted (to skip its copies)
local coincidence_time = 0       -- "Well, what a coincidence." (a walk meeting)
local last_friend, last_friend_line, last_friend_time = nil, '', 0  -- last walk friend meeting counted
local DUPLICATE_SECONDS = 5      -- same line again this soon = the game's copy
local watch_prompt_time = 0      -- os.time() Zopago & co. last confirmed a watch
local WATCH_WINDOW = 120         -- seconds after that line in which an egg line counts

------------------------------------------------------------------------
-- NPC conversations: open the panel while talking to a raising NPC
------------------------------------------------------------------------

-- Is this NPC one of the raising NPCs (Hantileon, Zopago, Pulonono, or ones added with
-- //brain npc add)?
local function is_raising_npc(name)
    if not name or not settings then
        return false
    end
    name = lower(name)
    for _, n in ipairs(settings.raising_npcs) do
        if lower(n) == name then
            return true
        end
    end
    return false
end

-- Start / end 'talking to a raising NPC' (this is what opens and closes the panel).
local function set_talking(state)
    if talking ~= state then
        talking = state
        talking_since = os.time()
        update_ui()
    end
end

------------------------------------------------------------------------
-- Debug log (//brain debug choco)
------------------------------------------------------------------------

-- Debug log: one file per session in data/debug/, nothing in chat.
local function dbg(msg)
    if not debug or not debug_path then
        return
    end
    local f = io.open(debug_path, 'a')
    if f then
        f:write('[' .. os.date('%H:%M:%S') .. '] ' .. tostring(msg) .. '\n')
        f:close()
    end
end

-- Show hidden bytes (line breaks, colour codes) as <07> etc.
local function show_bytes(s)
    return (tostring(s or ''):gsub('[%z\1-\31\127]', function(c)
        return string.format('<%02X>', c:byte())
    end))
end

-- Debug-only packet helpers and logging, in a block so they don't count toward
-- Lua 5.1's 200 top-level locals.
do
-- Bytes as hex ('5B 0A 9D ...'), cut off after `max` bytes, for the debug log.
local function hex(data, max)
    data = tostring(data or '')
    local n = math.min(#data, max or 64)
    local out = {}
    for i = 1, n do
        out[i] = string.format('%02X', data:byte(i))
    end
    return table.concat(out, ' ') .. (#data > n and ' ...' or '')
end


-- Selected fields of a parsed packet as 'Name=value, ...' for the debug log.
local function packet_fields(dir, data, keys)
    local ok, p = pcall(packets.parse, dir, data)
    if not ok or type(p) ~= 'table' then
        return ''
    end
    local parts = {}
    for _, k in ipairs(keys) do
        if p[k] ~= nil then
            local v = p[k]
            if type(v) == 'string' then
                v = hex(v, 32)
            end
            parts[#parts + 1] = k .. '=' .. tostring(v)
        end
    end
    return table.concat(parts, ', ')
end

-- NPC name from a mob index ('?' if unknown).
local function mob_name_by_index(i)
    local m = i and windower.ffxi.get_mob_by_index(i)
    return m and m.name or '?'
end

-- Packets the debug log records, with a readable name (incoming / outgoing).
local DEBUG_IN = {
    [0x032] = 'event start', [0x034] = 'event start (params)', [0x052] = 'release',
    [0x05C] = 'event data', [0x05D] = 'event data 2', [0x00A] = 'zone in', [0x00B] = 'zone out',
    [0x02A] = 'message (id)', [0x036] = 'NPC message (id)', [0x027] = 'message', [0x053] = 'system message',
}
local DEBUG_OUT = {
    [0x05B] = 'menu choice', [0x036] = 'trade', [0x01A] = 'action (talk)', [0x05C] = 'event update',
}

-- Debug: log the incoming packets that matter for raising (event starts, releases,
-- messages, zoning) with their raw bytes.
-- packets that arrive all the time, left out of the log even in a conversation
DEBUG_IN.busy = {[0x00D] = true, [0x00E] = true, [0x017] = true, [0x01F] = true, [0x020] = true,
    [0x028] = true, [0x029] = true, [0x037] = true, [0x044] = true, [0x061] = true, [0x062] = true,
    [0x063] = true, [0x067] = true, [0x068] = true, [0x076] = true, [0x0DD] = true, [0x0DF] = true,
    [0x0E2] = true, [0x0C8] = true, [0x0F5] = true, [0x0F6] = true}

windower.register_event('incoming chunk', function(id, data)
    if not debug then
        return
    end
    if not DEBUG_IN[id] then
        -- in a conversation (status 4), every other packet too: an NPC's menus may
        -- come in packets not listed above (the race clerk's do)
        local p = windower.ffxi.get_player()
        if p and p.status == 4 and not DEBUG_IN.busy[id] then
            dbg(string.format('IN  0x%03X (in a conversation) | %s', id, hex(data)))
        end
        return
    end
    local extra = ''
    if id == 0x032 or id == 0x034 then
        local ok, p = pcall(packets.parse, 'incoming', data)
        local npc = ok and p and mob_name_by_index(p['NPC Index']) or '?'
        extra = 'NPC ' .. npc .. ', ' .. packet_fields('incoming', data, {'Menu ID', 'Zone', 'Menu Parameters'})
    elseif id == 0x02A or id == 0x036 then
        extra = packet_fields('incoming', data, {'Message ID', 'Param 1', 'Param 2', 'Param 3', 'Param 4'})
    elseif id == 0x052 then
        extra = packet_fields('incoming', data, {'Type'})
    end
    dbg(string.format('IN  0x%03X %s %s | %s', id, DEBUG_IN[id], extra, hex(data)))
end)

-- Debug: log the outgoing packets that matter (menu choices, trades, talking to an NPC).
windower.register_event('outgoing chunk', function(id, data)
    if not debug or not DEBUG_OUT[id] then
        return
    end
    local extra = ''
    if id == 0x05B then
        local ok, p = pcall(packets.parse, 'outgoing', data)
        extra = 'NPC ' .. (ok and p and mob_name_by_index(p['Target Index']) or '?') .. ', '
            .. packet_fields('outgoing', data, {'Option Index', 'Menu ID', 'Automated Message', 'Zone'})
    elseif id == 0x01A then
        local ok, p = pcall(packets.parse, 'outgoing', data)
        extra = 'target ' .. (ok and p and mob_name_by_index(p['Target Index']) or '?') .. ', '
            .. packet_fields('outgoing', data, {'Category', 'Param'})
    elseif id == 0x036 then
        local ok, p = pcall(packets.parse, 'outgoing', data)
        extra = 'to ' .. (ok and p and mob_name_by_index(p['Target Index']) or '?')
    end
    dbg(string.format('OUT 0x%03X %s %s | %s', id, DEBUG_OUT[id], extra, hex(data)))
end)

debug_log_hook = function(msg) dbg(msg) end
end

-- //brain debug choco on: start a new log file in data/debug/ with a header describing the chocobo.
-- path: the file to add to (//brain debug on shares one with the digging half);
-- without one, a new file in data/debug/ (all of BirdBrain's logs go there)
local function start_debug(path)
    local dir = windower.addon_path .. 'data/debug/'
    windower.create_dir(windower.addon_path .. 'data/')
    if not windower.dir_exists(dir) then
        windower.create_dir(dir)
    end
    debug_path = path or (dir .. 'debug_' .. os.date('%Y%m%d_%H%M%S') .. '_raising.txt')
    debug = true
    dbg('==== raising and racing (lines in [brackets]), ' .. os.date('%Y-%m-%d') .. ' ====')
    dbg('character ' .. tostring(char_name) .. ', chocobo ' .. settings.chocobo_name
        .. ', day ' .. current_age() .. ' (' .. current_stage() .. '), guide phase ' .. guide_phase())
    dbg('raising NPCs: ' .. table.concat(settings.raising_npcs, ', '))
end

------------------------------------------------------------------------
-- Feeding, walk and watch detection (trades, menu choices, conversation status)
------------------------------------------------------------------------

-- Add (n > 0) or take back (n < 0) feedings for today.
local function record_food(name, n)
    dbg('counted food ' .. name .. ' ' .. (n > 0 and '+' or '') .. n)
    local d = today()
    settings.care_log[d] = settings.care_log[d] or {}
    local day = settings.care_log[d]
    day.fed = day.fed or {}
    local before = tonumber(day.fed[name]) or 0
    local v = math.max(0, before + n)
    day.fed[name] = v > 0 and v or nil
    -- v3.9: a food that cures a condition from today's check-up is noted as the
    -- cure; feeding it again the same day gets a warning (one is enough).
    -- 0.52: greens while sick, or a second greens today (that can make it sick)
    if n > 0 and CONDITIONS.greens(name) then
        local g = 0
        for f, k in pairs(day.fed) do if CONDITIONS.greens(f) then g = g + (tonumber(k) or 0) end end
        if CONDITIONS.sick() then
            err('careful: it\'s sick - greens won\'t help; feed Tokopekko Wildgrass (two greens a day can make it sick).')
        elseif g >= 2 then
            err('careful: ' .. g .. ' greens today - two greens in a day can make it sick tomorrow.')
        end
    end
    if n > 0 and settings.conditions_date == d then
        for _, c in ipairs(bad_conditions()) do
            if CONDITIONS.cure_text(c):lower():find(name:lower(), 1, true) then
                if before == 0 then
                    say('cure for ' .. c.name .. ' given (' .. name .. '). It should clear by a later check-up.')
                else
                    say(name .. ' was already fed today for ' .. c.name .. ': one is enough, no need for more.')
                end
            end
        end
    end
    save()
    update_ui()
end

-- Trading items to a raising NPC (outgoing 0x036): count the foods.
windower.register_event('outgoing chunk', function(id, data)
    if id ~= 0x036 or not settings then
        return
    end
    local ok, p = pcall(packets.parse, 'outgoing', data)
    if not ok or not p then
        return
    end
    local npc = p['Target Index'] and windower.ffxi.get_mob_by_index(p['Target Index'])
    if not npc or not is_raising_npc(npc.name) then
        return
    end
    local given = {}
    for i = 1, 9 do
        local idx, cnt = p['Item Index ' .. i], p['Item Count ' .. i]
        if idx and idx > 0 and cnt and cnt > 0 then
            local item = windower.ffxi.get_items(0, idx)
            local name = item and item.id and item.id > 0 and item_name(item.id) or ''
            local res_ok, res = pcall(require, 'resources')
            local log_name = res_ok and res and res.items and res.items[item.id] and res.items[item.id].enl
            local food = FOOD_BY_LOWER.find_in(name) or FOOD_BY_LOWER.find_in(log_name)
            dbg('trade to ' .. npc.name .. ': ' .. cnt .. 'x ' .. name .. (food and ' (food)' or ''))
            -- Not counted straight away: the game can send this packet twice
            -- per item, and the "gives the chocobo" line (about 15 seconds
            -- later, after the trainer's dialogue) is the usual count. If the
            -- conversation ends with no feeding line for it (a sick chick's
            -- cure, say), it's counted from the trade (count_pending_trade).
            if food then
                pending_trade = pending_trade or {foods = {}}
                pending_trade.foods[food] = cnt     -- a repeated packet overwrites, not adds
                pending_trade.time = os.time()
            end
        end
    end
end)

-- Walks: the menu choice that starts a walk (seen in the debug log as option
-- 10994 at Zopago). It's counted a few seconds later unless the NPC says the
-- chocobo "needs more energy".
local WALK_OPTIONS = {[10994] = true, [11250] = true}
local walk_prompt_time = 0      -- os.time() the trainer last described a walk
local walk_candidate = nil      -- {option, time}: an unknown choice made after that
-- Menu choice that confirms a watch (option 12530 at Zopago).
local WATCH_OPTIONS = {[12530] = true}
local pending_walk = nil        -- os.clock() of a walk waiting to be confirmed
local last_care_try = nil       -- 'walk' or 'watch': what the NPC is answering

-- Care actions by menu choice: the choice is 0xF2 plus the action in the high
-- byte (Valdimar's logs): 0x2A = short walk (10994), 0x2B = regular walk (11250),
-- 0x2C = long walk (11506), 0x30 = watch (12530), 0x34 = compete against others
-- (13554), 0x33 = scold (13298; Valdimar's log 2026-12-14, 16 energy, "hangs its
-- head in shame"). The same action byte comes back in the result (incoming 0x05C byte 4).
local ACTIONS = {[0x2A] = 'walk', [0x2B] = 'walk', [0x2C] = 'walk', [0x30] = 'watch', [0x34] = 'compete',
                 [0x33] = 'scold', [0x32] = 'story'}
-- 0x32 = tell a story (13042; Valdimar's log 2026-12-17, 14 energy: 68 -> 54, then
-- "<name> seems interested in your story.")
-- (Kept in ACTIONS, not new locals: the main chunk is at Lua 5.1's 200-local limit.)
ACTIONS.kinds = {[0x2A] = 'short', [0x2B] = 'regular', [0x2C] = 'long'}
-- Energy-stat prefix per walk kind (short walks use the plain walk_ fields).
ACTIONS.prefix = {regular = 'walk2_', long = 'walk3_'}
ACTIONS.plural = {watch = 'watches', scold = 'scolds', walk = 'walks', compete = 'competitions', story = 'stories'}

-- The care action a menu choice starts, or nil (navigation choices are < 256).
function ACTIONS.of_option(option)
    if not option or option < 256 then
        return nil
    end
    return ACTIONS[math.floor(option / 256) % 256]
end

-- Menu choices made while talking to a raising NPC: a known walk choice starts a
-- 'pending' walk (counted 3 seconds later unless the NPC refuses for energy); a known
-- watch choice marks that the NPC's next answer is about a watch. Unknown action choices
-- (256+) made just after the walk description are remembered so a refusal can teach
-- the addon this trainer's walk choice.
windower.register_event('outgoing chunk', function(id, data)
    if id ~= 0x05B or not settings or not talking then
        return
    end
    local ok, p = pcall(packets.parse, 'outgoing', data)
    if not ok or not p then
        return
    end
    local option = tonumber(p['Option Index'])
    -- Competing and scolding aren't walks (a wrongly learned choice could say they are).
    local act = ACTIONS.of_option(option)
    if act == 'compete' or act == 'scold' or act == 'story' then
        walk_candidate, pending_walk = nil, nil
        last_care_try = act
        dbg(((act == 'scold' and 'scold') or (act == 'story' and 'tell a story') or 'compete against others') .. ' chosen (option ' .. option .. ')')
        return
    end
    -- Menu navigation (back, next page, open the main menu...) is always
    -- below 256; actions like walk 10994 / watch 12530 carry a high byte.
    if WALK_OPTIONS[option] or WATCH_OPTIONS[option] then
        walk_candidate = nil
    elseif option and option >= 256 and os.time() - walk_prompt_time <= 30 then
        walk_candidate = {option = option, time = os.time()}
    end
    if WALK_OPTIONS[option] then
        pending_walk = os.clock()
        last_care_try = 'walk'
        dbg('walk chosen (option ' .. option .. '); waiting for an energy refusal')
    elseif WATCH_OPTIONS[option] then
        last_care_try = 'watch'
    end
end)

-- Count a pending walk once 3 seconds pass with no 'needs more energy' reply.
local function confirm_pending_walk()
    if pending_walk and os.clock() - pending_walk >= 3 then
        pending_walk = nil
        local t = settings.care_log[today()]
        if t and t.walk_out then
            t.walk_out = nil        -- it walked after all (energy restored)
        end
        record_care('walk', 1)
        say(care_message('walk'))
    end
end

-- The trainer's event data (incoming 0x05C) while talking to a raising NPC:
--   menu opens:   bytes 4-7 = a menu mask ending in 7F, byte 8 = energy
--   action result: byte 4 = action (ACTIONS: 0x2A / 0x2B walk, 0x30 watch,
--                  0x34 compete), byte 5 = 2,
--                  byte 8 = energy before, byte 9 = after,
--                  byte 11 has 0x80 set if refused ("needs more energy")
-- A short walk uses ~23-24 energy, a regular walk ~31, a long walk ~47, competing
-- ~27, a watch ~3.
local last_packet_watch = 0     -- os.time() a watch was counted from a result

-- Store an energy reading and keep today's first / last reading for the
-- history. The first menu reading of a game day (before any care) is learned
-- as the day's starting energy for the care plan in use.
local function set_energy(v, from_menu)
    local st, old = settings.energy_stats, settings.energy
    local d = today()
    local old_day = old and (old.day or os.date('!%Y-%m-%d', old.time + 9 * 3600))
    if from_menu and old and old_day ~= d then
        local log = settings.care_log[d]
        local cared = log and ((tonumber(log.walk) or 0) + (tonumber(log.watch) or 0) + (tonumber(log.compete) or 0)) > 0
        if not cared then
            local plan = settings.care_plan and settings.care_plan.name or ''
            plan = plan ~= '' and plan or 'none'
            st.start = type(st.start) == 'table' and st.start or {}
            st.start[plan] = v
            dbg('energy at the start of the day: ' .. v .. ' (care plan ' .. plan .. ')')
        end
    elseif old and old_day ~= d and v > old.value and v < 100 and os.time() - old.time > 3600 then
        local rate = (v - old.value) / ((os.time() - old.time) / 3600)
        st.rate = math.floor(((tonumber(st.rate) or rate) + rate) / 2 * 100 + 0.5) / 100
    end
    settings.energy = {value = v, time = os.time(), day = d}
    settings.care_log[d] = settings.care_log[d] or {}
    local day = settings.care_log[d]
    day.energy_start = day.energy_start or v
    day.energy_end = v
end

-- Average a new cost into a running average (weights the new one by 1/5).
local function blend(avg, cost)
    return math.floor(((tonumber(avg) or cost) * 4 + cost) / 5 * 10 + 0.5) / 10
end

windower.register_event('incoming chunk', function(id, data)
    if id ~= 0x05C or not settings or not talking or #data < 12 then
        return
    end
    local function b(i) return data:byte(i + 1) or 0 end
    if b(7) == 0x7F then
        set_energy(b(8), true)
        dbg('energy (menu): ' .. b(8))
        save()
        update_ui()
        return
    end
    local action = ACTIONS[b(4)]
    if not action or b(5) ~= 0x02 or b(6) ~= 0 or b(7) ~= 0 then
        if b(5) == 0x02 and b(6) == 0 and b(7) == 0 and b(4) >= 0x20 and b(4) < 0x40 then
            dbg('unknown care action 0x' .. string.format('%02X', b(4)) .. ' (energy ' .. b(8) .. ' -> ' .. b(9) .. ')')
        end
        return
    end
    -- Regular and long walks cost more than short ones: their limits are kept apart.
    local kind = ACTIONS.kinds[b(4)]
    local pre = ACTIONS.prefix[kind or '']
    -- 1.8: walk friends are tagged with the walk they were met on (story per nation)
    if action == 'walk' and kind and b(11) < 0x80 then
        CT_FRIEND.walk = {kind = kind, t = os.time()}
        local pf = CT_FRIEND.pending
        if pf and os.time() - pf.t <= 120 then
            settings.friend_walk = settings.friend_walk or {}
            settings.friend_walk[pf.name] = kind
            CT_FRIEND.pending = nil
        end
    end
    local kind_word = (kind and kind ~= 'short') and (kind .. ' ') or ''
    local st = settings.energy_stats
    local d = today()
    settings.care_log[d] = settings.care_log[d] or {}
    if b(11) >= 0x80 then
        -- Refused for energy.
        local e = energy_now()
        if action == 'walk' then
            pending_walk = nil
            if e and pre then
                st[pre .. 'refused_max'] = math.max(tonumber(st[pre .. 'refused_max']) or 0, e)
            elseif e then
                st.walk_refused_max = math.max(st.walk_refused_max, e)
            end
        elseif action == 'watch' and e then
            st.watch_refused_max = math.max(tonumber(st.watch_refused_max) or 0, e)
        end
        dbg('energy: ' .. kind_word .. action .. ' refused at ' .. tostring(e))
        if not settings.care_log[d][action .. '_out'] then
            settings.care_log[d][action .. '_out'] = true
            say('out of energy for ' .. ACTIONS.plural[action] .. ' today ('
                .. care_count(action) .. ' done).')
        end
        save()
        update_ui()
        return
    end
    local before, after = b(8), b(9)
    set_energy(after)
    dbg('energy: ' .. kind_word .. action .. ' ' .. before .. ' -> ' .. after)
    if action == 'walk' then
        pending_walk = nil          -- counted here, not by the timer
        if pre then
            st[pre .. 'ok_min'] = math.min(tonumber(st[pre .. 'ok_min']) or 100, before)
            st[pre .. 'cost'] = blend(st[pre .. 'cost'], before - after)
        else
            st.walk_ok_min = math.min(st.walk_ok_min, before)
            st.walk_cost = blend(st.walk_cost, before - after)
        end
        settings.care_log[d].walk_out = nil
        record_care('walk', 1)
    elseif action == 'compete' then
        st.compete_cost = blend(st.compete_cost, before - after)
        record_care('compete', 1)
    elseif action == 'scold' then
        -- a scold: counted, and the energy it used kept for the day (shown on the panel)
        st.scold_cost = blend(st.scold_cost, before - after)
        settings.care_log[d].scold_energy = (tonumber(settings.care_log[d].scold_energy) or 0) + (before - after)
        record_care('scold', 1)
        say('scolded ' .. tostring(settings.chocobo_name) .. ' - ' .. care_count('scold') .. ' today, used '
            .. (before - after) .. ' energy. Energy ' .. after .. '.')
        return
    elseif action == 'story' then
        -- a story: counted like a scold, with the energy it used
        st.story_cost = blend(st.story_cost, before - after)
        settings.care_log[d].story_energy = (tonumber(settings.care_log[d].story_energy) or 0) + (before - after)
        record_care('story', 1)
        say('told ' .. tostring(settings.chocobo_name) .. ' a story - ' .. care_count('story') .. ' today, used '
            .. (before - after) .. ' energy. Energy ' .. after .. '.')
        return
    else
        last_packet_watch = os.time()
        watch_prompt_time = 0
        st.watch_cost = blend(st.watch_cost, before - after)
        record_care('watch', 1)
    end
    say(care_message(action) .. ' Energy ' .. after .. '.')
end)

-- Racing entry (Valdimar's log 2026-12-17): the trainer's Request documentation ->
-- Racing form gives "Obtained: CRA racing form."; trading it to the race clerk
-- (Jazgeh) and saying yes gives "Excellent! <name> has been successfully registered."
-- The ranks at the time of the form are kept, so a rank gained later says re-register.
windower.register_event('incoming text', function(original)
    if not settings then
        return
    end
    local text = original:gsub('\30.', ''):gsub('\31.', ''):gsub('\127.', ''):gsub('\7', ' ')
    if talking and text:find('Obtained: CRA racing form', 1, true) then
        local ranks = {}
        for _, st in ipairs(STAT_NAMES) do ranks[st] = settings.stats[st] end
        local cv = settings.card and settings.card.date == today() and settings.card.values or nil
        settings.race_form = {date = today(), at = os.time(), ranks = ranks, values = cv}
        CARD.form_at = os.clock() + 2      -- 0.54: then read the form's real values
        dbg('racing form made')
        save()
        update_ui()
        return
    end
    if text:lower():find('obtained: chococard', 1, true) then
        CARD.card_at = os.clock() + 2      -- 0.55: read it once it's in the inventory
        return
    end
    local name = tostring(settings.chocobo_name or '')
    if name ~= '' and text:find(name .. ' has been successfully registered', 1, true) then
        local f = settings.race_form
        local ranks = f and f.ranks
        if not ranks then
            ranks = {}
            for _, st in ipairs(STAT_NAMES) do ranks[st] = settings.stats[st] end
        end
        settings.race_reg = {date = today(), at = os.time(), ranks = ranks, values = f and f.values}
        settings.race_form = nil
        say(name .. ' registered for racing.')
        save()
        update_ui()
    end
end)

-- Chocobo Confirmation at the race clerk (Valdimar's log 2026-12-17): your own
-- card, "~ <name> ~ Owner: <you> ...", then "Strength: Outstanding  Endurance: ...".
-- Those are the stats the Circuit has on file (the registered form's), so they
-- become the registration's ranks. Never the raising stats: they're older.
windower.register_event('incoming text', function(original)
    if not settings or (windower.ffxi.get_info() or {}).zone ~= 70 then
        return
    end
    local text = original:gsub('\30.', ''):gsub('\31.', ''):gsub('\127.', ''):gsub('\7', '  ')
    local me = (windower.ffxi.get_player() or {}).name
    local name = tostring(settings.chocobo_name or '')
    if me and name ~= '' and text:find(name, 1, true) and text:find('Owner: ' .. me, 1, true) then
        ACTIONS.conf_t = os.clock()
        return
    end
    if not ACTIONS.conf_t or os.clock() - ACTIONS.conf_t > 5 or not text:find('Strength:', 1, true) then
        return
    end
    ACTIONS.conf_t = nil
    local ranks, n = {}, 0
    for _, st in ipairs(STAT_NAMES) do
        local w = text:match(st:sub(1, 1):upper() .. st:sub(2) .. ':%s*([%a%s]-)%s%s') or text:match(st:sub(1, 1):upper() .. st:sub(2) .. ':%s*([%a ]+)$')
        if w and normalize_rank(w) then ranks[st] = w:gsub('%s+$', ''); n = n + 1 end
    end
    if n < 4 then
        return
    end
    local reg = settings.race_reg or {date = today(), at = os.time()}
    reg.ranks, reg.seen = ranks, today()
    settings.race_reg = reg
    dbg('registered stats (Chocobo Circuit card): ' .. ranks.strength .. ' / ' .. ranks.endurance .. ' / ' .. ranks.discernment .. ' / ' .. ranks.receptivity)
    save()
    update_ui()
end)

CT_AFF = {}   -- a global: carrottime.lua is at Lua's 200-local limit
-- Affection (0.39): the check-up says "Regarding affection, it seems to <phrase>."
-- Eight levels, 32 points each like stats (Dreams in Vanadiel's tests; the phrases
-- are the game's own list). Kept with the day it was read and the level before.
CT_AFF.LEVELS = {'not care about you at all', 'be able to endure your company', 'slightly enjoy your company',
    'like being around you', 'like you pretty well', 'like you a lot', 'want to be with you all the time',
    'regard you as its parent'}
CT_AFF.SHORT = {"doesn't care", 'endures you', 'slightly enjoys', 'likes being near',
    'likes you pretty well', 'likes you a lot', 'wants you always', 'parent'}
-- The guard (0.40): Basic Care only when affection is low and not recovering. A care
-- plan change takes a day or two to start (Valdimar), so a 2/8 that's already rising on
-- stories and watches keeps the phase's plan; 1/8, or 2/8 holding or falling, switches.
-- Off at 4/8, or once it's rising and at 3/8 (going back takes a day or two as well).
-- 1.13 (Valdimar): what a reading is compared with. A later check-up the same day is
-- compared with that morning's (care plans can drop it overnight, care brings it back
-- the same day); the first reading of a day with the day before.
function CT_AFF.base(af)
    if af.date == today() and af.first and af.first ~= af.level then return af.first, true end
    return af.prev, false
end
function CT_AFF.rising(af)
    local b = CT_AFF.base(af)
    return b and af.level and af.level > b or false
end
function CT_AFF.guard()
    local af = settings and settings.affection
    if not af or not af.level then return nil end
    local lv, prev = af.level, CT_AFF.base(af)
    local rising = prev and lv > prev
    if lv <= 1 or (lv == 2 and prev and not rising) then
        af.guard = true
    elseif lv >= 4 or (rising and lv >= 3) then
        af.guard = nil
    end
    return af.guard and lv or nil
end
windower.register_event('incoming text', function(original)
    if not settings or not talking then
        return
    end
    local text = original:gsub('\30.', ''):gsub('\31.', ''):gsub('\127.', ''):gsub('\7', ' ')
    local phrase = text:match('Regarding affection, it seems to (.-)%.')
    if not phrase then
        return
    end
    local lv
    for i, p in ipairs(CT_AFF.LEVELS) do
        if phrase:lower() == p then lv = i end
    end
    if not lv then
        dbg('affection phrase not known: ' .. phrase)
        return
    end
    local af = settings.affection or {}
    if af.date ~= today() then
        af.prev = af.level      -- the level before today
        af.first = lv           -- 1.13: today's first reading (the morning check-up)
    end
    af.level, af.date = lv, today()
    settings.affection = af
    local d = settings.care_log[today()]
    if d then d.affection = lv end
    -- 0.53 (Valdimar): said once, after the check-up. The game prints the line more
    -- than once, and the illness line comes after it, so the advice waits ~3 s.
    local key = today() .. ':' .. lv
    if CT_AFF.said ~= key then
        CT_AFF.said = key
        CT_AFF.pending = {at = os.clock() + 3, lv = lv, was = CT_AFF.base(af)}
    end
    save()
    update_ui()
end)
-- 0.53: the affection line, once the check-up is over (see above)
windower.register_event('prerender', function()
    local pd = CT_AFF.pending
    if not pd or os.clock() < pd.at then return end
    CT_AFF.pending = nil
    local lv, was = pd.lv, pd.was
    local sick = CONDITIONS.sick()
    CT_HOLD.force = true
    say('affection ' .. lv .. '/8 (' .. CT_AFF.LEVELS[lv] .. ')' .. (was and lv ~= was and (lv > was and ', up ' or ', DOWN ')
        .. math.abs(lv - was) .. ' since last check' or '')
        .. (lv <= 2 and (CT_AFF.guard() and (((was and lv > was) and ' - low but recovering: stay on Basic Care, '
                or ' - low and not recovering: set Basic Care (it takes a day or two), ')
                .. (sick and 'Tokopekko Wildgrass (sick: no greens), stories and watches.' or 'greens, stories and watches.'))
            or (sick and ' - low: stories and watches (sick: Tokopekko Wildgrass, no greens).'
                or ' - low: greens, stories and watches every day.')) or '.'))
    CT_HOLD.force = false
end)

-- A story's reaction: "<name> seems interested in your story." (kept for the panel:
-- it may show how close the chocobo is to learning it). Own handler, like the next one.
windower.register_event('incoming text', function(original)
    if not settings or not talking then
        return
    end
    local text = original:gsub('\30.', ''):gsub('\31.', ''):gsub('\127.', ''):gsub('\7', ' ')
    local name = tostring(settings.chocobo_name or '')
    if name == '' or not text:find('your story', 1, true) or text:find('Telling your chocobo', 1, true) then
        return
    end
    local at = text:find(name, 1, true)
    if not at then
        return
    end
    local react = text:sub(at + #name):gsub('^%s+', ''):gsub(' in your story', ''):gsub('[%.!%s]+$', '')
    local t = settings.care_log[today()]
    if t and t.story_react ~= react then
        t.story_react = react
        dbg('story reaction: ' .. react)
        save()
        update_ui()
    end
end)

-- Compete against others: the trainer announces "And the winner is...<name>!"
-- (its own handler: the main chat handler is at Lua 5.1's 60-upvalue limit).
-- The game sends each line 2-3 times; ACTIONS.last_winner skips the copies.
windower.register_event('incoming text', function(original)
    if not settings or not talking then
        return
    end
    local text = original:gsub('\30.', ''):gsub('\31.', ''):gsub('\127.', ''):gsub('\7', ' ')
    local winner = text:match('[Tt]he winner is%.*%s*(.-)[%s!%.]*$')
    if not winner or winner == '' then
        return
    end
    local now = os.time()
    if ACTIONS.last_winner == winner and now - (ACTIONS.last_winner_time or 0) <= DUPLICATE_SECONDS then
        return
    end
    ACTIONS.last_winner, ACTIONS.last_winner_time = winner, now
    local won = winner:lower() == tostring(settings.chocobo_name):lower()
    local d = today()
    settings.care_log[d] = settings.care_log[d] or {}
    local day = settings.care_log[d]
    local key = won and 'compete_won' or 'compete_lost'
    day[key] = (tonumber(day[key]) or 0) + 1
    local c = settings.competitions
    if type(c) ~= 'table' then
        c = {won = 0, lost = 0}
        settings.competitions = c
    end
    c.won, c.lost = tonumber(c.won) or 0, tonumber(c.lost) or 0
    if won then c.won = c.won + 1 else c.lost = c.lost + 1 end
    save()
    update_ui()
    say('competition ' .. (won and 'won!' or ('lost (' .. winner .. ' won)')) .. ' - '
        .. c.won .. ' won, ' .. c.lost .. ' lost in all.')
end)

-- "<name> is so full of energy today! Now's your chance to get in some rigorous
-- physical training!" (trainer, Valdimar 2026-12-09): a day to focus on physical
-- care. Noted once per day (the line comes in the report and again at the check-up).
windower.register_event('incoming text', function(original)
    if not settings or not talking then
        return
    end
    local low = original:lower()
    if not (low:find('so full of energy today', 1, true) or low:find('rigorous physical training', 1, true)) then
        return
    end
    local d = today()
    settings.care_log[d] = settings.care_log[d] or {}
    if settings.care_log[d].energetic then
        return
    end
    settings.care_log[d].energetic = true
    save()
    update_ui()
    windower.add_to_chat(167, '[BirdBrain] Full of energy today - focus on physical care: walks, competing and physical training.')
end)

-- When a conversation (event) starts, remember which NPC it is with.
windower.register_event('incoming chunk', function(id, data)
    if not settings then
        return
    end
    if id == 0x032 or id == 0x034 then
        local ok, p = pcall(packets.parse, 'incoming', data)
        local mob
        if ok and p then
            mob = (p['NPC Index'] and windower.ffxi.get_mob_by_index(p['NPC Index']))
                or (p['NPC'] and windower.ffxi.get_mob_by_id(p['NPC']))
        end
        event_npc = mob and mob.name or nil
        dbg(string.format('conversation started (0x%03X) with %s', id, tostring(event_npc)))
    elseif id == 0x00A then
        event_npc = nil
        set_talking(false)
    end
end)

-- Conversation polling. Status 4 = "Event": the game has you in a conversation or
-- cutscene.
local last_poll = 0             -- os.clock() of the last check (checked 4 times a second)
local last_status = nil         -- player status at the last check (for the debug log)
local last_target_hpp = nil     -- debug: the chocobo's target-bar % last logged
local reported_event = false    -- debug: already logged "not a raising NPC" for this event
-- Foods traded to the trainer that never got a "gives the chocobo" line: once the
-- conversation is over (and at least 5 seconds after the trade, so it has had time
-- to start), count them from the trade.
local function count_pending_trade()
    if not pending_trade or os.time() - pending_trade.time < 5 then
        return
    end
    local foods = pending_trade.foods
    pending_trade = nil
    for food, n in pairs(foods) do
        record_food(food, n)
        say('fed ' .. n .. 'x ' .. food .. ' (from the trade) - ' .. fed_count()
            .. ' today. If it didn\'t eat it: //brain unfeed ' .. food:lower() .. ' ' .. n)
    end
end

-- Called every frame (a few times a second at most): opens the panel when you're in a
-- conversation (status 4) with a raising NPC, closes it when the conversation ends,
-- and confirms pending walks.
local function poll_conversation()
    confirm_pending_walk()
    local now = os.clock()
    if now - last_poll < 0.25 then
        return
    end
    last_poll = now

    -- Status 4 = in a conversation / cutscene.
    local player = windower.ffxi.get_player()
    local in_event = player and player.status == 4
    if debug and player and player.status ~= last_status then
        dbg('status ' .. tostring(last_status) .. ' -> ' .. tostring(player.status)
            .. ' (target: ' .. tostring((windower.ffxi.get_mob_by_target('t') or {}).name) .. ')')
    end
    last_status = player and player.status

    -- Debug: the chocobo's target bar (to compare with the energy readings).
    if debug then
        local t = windower.ffxi.get_mob_by_target('t')
        if t and settings.chocobo_name and t.name == settings.chocobo_name and t.hpp ~= last_target_hpp then
            last_target_hpp = t.hpp
            local e = energy_now()
            dbg('target ' .. t.name .. ' bar ' .. tostring(t.hpp) .. '% (energy ' .. tostring(e) .. ')')
        end
    end

    -- Conversation over: close the panel.
    if not in_event then
        if talking then
            dbg('conversation ended')
        end
        event_npc = nil
        reported_event = false
        set_talking(false)
        count_pending_trade()
        return
    end

    if talking then
        return
    end

    -- In a conversation: is it with a raising NPC? (the NPC from the event packet, or
    -- whoever is targeted). Remember the nation for story walks and owner lists.
    local target = windower.ffxi.get_mob_by_target('t')
    local target_name = target and target.name or nil
    if is_raising_npc(event_npc) or is_raising_npc(target_name) then
        dbg('raising NPC conversation: ' .. tostring(event_npc or target_name))
        local nation = NPC_NATION[lower(event_npc or target_name)]
        if nation and settings.nation ~= nation then
            settings.nation = nation
            save()
        end
        set_talking(true)
    elseif debug and not reported_event then
        dbg('in a conversation, but not with a raising NPC (NPC: '
            .. tostring(event_npc) .. ', target: ' .. tostring(target_name) .. ')')
    end
    reported_event = true
end

------------------------------------------------------------------------
-- Chat parsing: everything read from chat lines
------------------------------------------------------------------------

-- Every chat line goes through here. In order:
--   - our own messages are skipped (add_to_chat output comes back through this event)
--   - the line is cleaned (colour codes removed, line-break bytes turned into spaces)
--   - debug logging
--   - feedings ('gives the chocobo a ...'), energy refusals ('needs more energy')
--   - lost chick clues, stories, abilities, conditions, name, food, likes, stats
--   - the status report day, walk finds and friends
--   - watches (the reaction after 'If you watch over ...')
windower.register_event('incoming text', function(original, modified, mode)
    -- add_to_chat output comes back through this event; ignore our own lines
    -- (this is what made the debug messages repeat themselves).
    local head = tostring(original or ''):sub(1, 40)
    if head:find('[BirdBrain]', 1, true) then
        return
    end

    -- Strip FFXI colour/auto-translate codes. NPC dialogue uses byte 7 as a
    -- line break, so control bytes become spaces (not nothing) to keep the
    -- words apart, then runs of spaces are collapsed.
    local clean = tostring(original or '')
        :gsub('\30.', ''):gsub('\31.', ''):gsub('\127.', '')
        :gsub('[%z\1-\31]', ' ')
        :gsub('%s+', ' ')
    local low = clean:lower()

    if debug then
        local player = windower.ffxi.get_player()
        dbg(string.format('TEXT mode %s%s status %s | %s', tostring(mode),
            talking and ' [raising NPC]' or '', tostring(player and player.status),
            show_bytes(original)))
    end

    -- Chocobo check-up lines from the raising NPC.
    local checkup_line = false
    if settings then
        local changed = false
        -- racer cards (Chocobo Circuit): whose card this line belongs to, if any
        -- (the player's name comes from the game: this function is at Lua's 60-upvalue limit)
        local card = RACERS.line(original, settings.chocobo_name, (windower.ffxi.get_player() or {}).name)
        if RACING then RACING.line(clean) end -- your placing in a race

        -- Lost chick quest: start, clues from the trainer, and the end.
        local lc = settings.lost_chick
        if not lc.done then
            local about_chick = low:find('lost chick', 1, true) or low:find('lost chocobo', 1, true)
                or low:find("chick's owner", 1, true)
            -- 0.46: only the trainer starts it (any chat line used to: a linkshell or another
            -- player saying "lost chick" opened the section), and the line is kept for //brain chick
            if about_chick and talking and not lc.active and not low:find('picked it up', 1, true) then
                lc.active = true
                lc.started_by, lc.started = clean:sub(1, 160), today()
                changed = true
                say('lost chick quest started - clues come from the trainer on later short walks.')
            end
            if lc.active and talking and low:find('owner', 1, true) and not low:find('picked it up', 1, true)
                and chick_read_clue(low) then
                changed = true
                local cands = chick_candidates()
                local names = {}
                for _, o in ipairs(cands) do
                    names[#names + 1] = o[1] .. (o[6] and (' (' .. o[6] .. ')') or '')
                end
                say('lost chick clue: ' .. chick_clue_text() .. ' -> ' .. (#names > 0 and table.concat(names, ', ') or 'no match - //brain chick'))
            end
        end
        if low:find("chick's owner came and picked it up", 1, true)
            or (clean:match('[Oo]btained key item: .*[Dd]iligent chocobo')) then
            if not lc.done then
                lc.done, lc.active = true, false
                changed = true
            end
        end

        -- "Obtained key item: Story of a worrisome chocobo."
        local key_item = clean:match('[Oo]btained key item: (.-)[%s%.!]*$')
        local st = key_item and find_story(key_item)
        if st and not has_story(st) then
            settings.stories[st.name] = today()
            changed = true
            say('story obtained: ' .. st.name .. ' (teaches ' .. st.ability .. ')'
                .. (SKIP_ABILITY[st.ability] and (' - not one of your two picks (' .. table.concat(CT_PICK.get(), ' + ') .. ')') or '') .. '.')
        end

        -- "Last of all, your animal does not seem to know any abilities." / knows ...
        local names_ability = false
        for _, ab in ipairs(ABILITY_NAMES) do
            if low:find(ab:lower(), 1, true) then names_ability = true end
        end
        if low:find('last of all', 1, true) and (low:find('abilit', 1, true) or names_ability) then
            checkup_line = true
            local known = {}
            if not low:find('not seem to know any', 1, true) then
                for _, a in ipairs(ABILITY_NAMES) do
                    if low:find(a:lower(), 1, true) then
                        known[a] = true
                    end
                end
            end
            local before = table.concat(active_abilities(), ',')
            settings.abilities = known
            if table.concat(active_abilities(), ',') ~= before then
                changed = true
            end
        end

        -- Conditions, during the check-up only (it starts with "Let's see how").
        if talking and os.time() - checkup_start <= 60 and not clean:match('^%s*[%(<%[]') then
            for _, c in ipairs(CONDITIONS) do
                for _, m in ipairs(c.match) do
                    if low:find(m, 1, true) then
                        local known = false
                        for _, n in ipairs(settings.conditions) do
                            if n == c.name then known = true end
                        end
                        if not known then
                            table.insert(settings.conditions, c.name)
                            changed = true
                            local given = CONDITIONS.cure_given(c)
                            say('condition: ' .. c.name .. (c.good and ' (good)'
                                or (given and (' - cure already given today (' .. given .. ')'))
                                or (c.cure and (' - cure: ' .. CONDITIONS.cure_text(c)) or '')) .. '.')
                        end
                        break
                    end
                end
            end
        end

        -- "Let's see how <name> is doing today."
        local name = clean:match("[Ll]et's see how (.-) is doing today")
        if name then
            checkup_line = true
            if os.time() - checkup_start > 60 then
                checkup_start = os.time()
                CT_HOLD.start()
                settings.conditions = {}
                settings.conditions_date = today()
                changed = true
            end
            name = name:gsub('^%s+', ''):gsub('%s+$', '')
            if name ~= '' and name ~= settings.chocobo_name then
                settings.chocobo_name = name
                changed = true
                say('chocobo name: ' .. name .. '.')
            end
        end

        -- "Hmmm... Your chocobo seems to be completely full."
        local food = clean:match('[Hh]mm+%.*%s*[Yy]our chocobo seems to be (.-)[%s%.!]*$')
        if food and food ~= '' then
            checkup_line = true
            CT_FEED.level_read()
            if food ~= settings.food_level or settings.food_date ~= today() then
                settings.food_level = food
                settings.food_date = today()
                changed = true
            end
        end

        -- "Your chocobo likes clear days."
        local likes = clean:match('[Yy]our chocobo likes (.-)[%s%.!]*$')
        if likes and likes ~= '' then
            checkup_line = true
            if likes ~= settings.likes then
                settings.likes = likes
                changed = true
            end
        end

        -- "Strength: Poor" etc. (one per line, or all on one joined line).
        -- Only while talking to one of your raising NPCs (the trainer's
        -- check-up), and never from another chocobo's card: the race clerk
        -- shows a card for every racer, with the same wording.
        local updated = {}
        for _, stat in ipairs((talking and card ~= 'other' and (windower.ffxi.get_info() or {}).zone ~= 70) and STAT_NAMES or {}) do
            local _, e = low:find(stat .. '%s*:%s*')
            if e then
                local rest = low:sub(e + 1)
                local stop = rest:find('%a+%s*:')
                local word = (stop and rest:sub(1, stop - 1) or rest)
                local rank = WORD_RANK[word:gsub('^%s+', ''):gsub('[%s%.!]+$', '')]
                if rank then
                    checkup_line = true
                    if settings.stats[stat] ~= rank then
                        note_stat_change(stat, settings.stats[stat], rank)
                        settings.stats[stat] = rank
                        changed = true
                        updated[#updated + 1] = STAT_LABELS[stat] .. ' ' .. rank_text(rank)
                    end
                end
            end
        end
        if #updated > 0 then
            say('stats updated: ' .. table.concat(updated, ', ') .. '.')
        end

        if changed then
            save()
            update_ui()
        end
    end

    -- "Valdimar gives the chocobo a Vomp carrot." - count one feeding.
    -- (The game prints the line more than once; copies are skipped.)
    if settings then
        -- Log names can have a measure word ("a bunch of gysahl greens",
        -- "a ball of herb paste", "a clump of Tokopekko wildgrass").
        local given = clean:match('gives the chocobo (.-)[%s%.!]*$')
            or clean:match('gives (.-) to the chocobo')
        if given then
            local food, n = FOOD_BY_LOWER.find_in(given)
            local now = os.time()
            if food and not (low == last_feed_line and now - last_feed_time <= DUPLICATE_SECONDS) then
                last_feed_line, last_feed_time = low, now
                if pending_trade then   -- the trade's backup count isn't needed for this food
                    pending_trade.foods[food] = nil
                end
                local was_full = full_today()
                record_food(food, n)
                say('fed ' .. n .. 'x ' .. food .. ' - ' .. fed_count() .. ' today.')
                if was_full then
                    err('careful: it was completely full - force-feeding can give it a stomachache.')
                end
            end
        end

        -- "<name> needs more energy before you can take care of it."
        if low:find('needs more energy', 1, true) then
            -- A refused walk proves which menu choice starts a walk here.
            if walk_candidate and os.time() - walk_candidate.time <= 5 and last_care_try == 'walk'
                and walk_candidate.option >= 256 and not WATCH_OPTIONS[walk_candidate.option]
                and math.floor(walk_candidate.option / 256) % 256 ~= 0x34 then   -- 0x34: competing
                local opt = walk_candidate.option
                WALK_OPTIONS[opt] = true
                settings.learned_walk_options[tostring(opt)] = true
                walk_candidate = nil
                save()
                say('learned this trainer\'s walk menu choice (' .. opt .. ') - walks here count from now on.')
            end
            local what = last_care_try
            if pending_walk then
                what = 'walk'
                pending_walk = nil
            end
            watch_prompt_time = 0
            if what and not energy_out(what) then
                local d = today()
                settings.care_log[d] = settings.care_log[d] or {}
                settings.care_log[d][what .. '_out'] = true
                save()
                update_ui()
                say('out of energy for ' .. (({walk = 'walks', watch = 'watches', compete = 'competitions'})[what] or what) .. ' today ('
                    .. care_count(what) .. ' done).')
            end
            dbg('needs more energy (after ' .. tostring(what) .. ')')
        end
    end

    -- Walk finds: "Looks like your chocobo found this on one of your walks."
    -- then "Obtained: Quadav backplate!"   Walk friends: "Your chocobo seems to
    -- be getting along well with Chaos." (3 meetings with a friend = a story,
    -- announced with "Let me teach you a story").
    if settings then
        local now = os.time()
        -- Walk finds: the trainer says the chocobo found something, then 'Obtained: <item>'
        -- within 20 seconds is the find.
        if low:find('found this on one of your walks', 1, true) then
            walk_find_time = now
        end
        local item = clean:match('^%s*Obtained: (.-)[%s%.!]*$')
        if item and now - walk_find_time <= 20 and not (low == last_find_line and now - last_find_time <= DUPLICATE_SECONDS) then
            last_find_line, last_find_time = low, now
            walk_find_time = 0
            local d = today()
            settings.care_log[d] = settings.care_log[d] or {}
            local day = settings.care_log[d]
            day.finds = day.finds or {}
            day.finds[item] = (tonumber(day.finds[item]) or 0) + 1
            settings.walk_finds[item] = (tonumber(settings.walk_finds[item]) or 0) + 1
            save()
            say('walk find: ' .. item .. ' (found ' .. settings.walk_finds[item] .. 'x in all).')
        end
        if low:find('what a coincidence', 1, true) then
            coincidence_time = now
        end
        local friend = clean:match('getting along well with (.-)[%s%.!]') or clean:match('getting along well with (.-)$')
        if friend and friend ~= '' and not (low == last_friend_line and now - last_friend_time <= DUPLICATE_SECONDS) then
            last_friend_line, last_friend_time = low, now
            last_friend = friend
            settings.friends[friend] = math.min(3, (tonumber(settings.friends[friend]) or 0) + 1)
            CT_FRIEND.met(friend)          -- 1.8: which walk it was met on
            save()
            update_ui()
            say('walk friend: ' .. friend .. ' ' .. settings.friends[friend] .. '/3' .. CT_FRIEND.note(friend) .. '.')
        end
        if low:find('teach you a story', 1, true) and not (low == last_friend_line and now - last_friend_time <= DUPLICATE_SECONDS) then
            last_friend_line, last_friend_time = low, now
            local who = (last_friend and now - last_friend_time <= 60 and last_friend)
                or (now - coincidence_time <= 30 and (event_npc or 'your trainer')) or nil
            if who then
                settings.friends[who] = 3
                save()
                update_ui()
            end
        end
    end

    -- "Plan: Basic Care" (right after the status report): the care plan in use.
    if settings then
        local shown = clean:match('^%s*Plan:%s*(.-)[%s%.!]*$')
        local plan = shown and find_care_plan(shown)
        if plan then
            local cp = settings.care_plan
            if cp.name ~= plan then
                settings.care_plan = {name = plan, start = today(), days = 0}
                save()
                update_ui()
                say('care plan in use: ' .. plan .. ' (' .. plan_effect_text(plan) .. ').')
            end
            dbg('care plan from the check-up: ' .. shown .. ' -> ' .. plan)
        elseif shown then
            dbg('care plan line not recognised: ' .. shown)
        end
    end

    -- "--Chocobo Status Report: Day #12--": set the chocobo's day. Stored as
    -- a hatch date so the day keeps counting up until the next report.
    if settings then
        local day = tonumber(low:match('chocobo status report:%s*day%s*#?%s*(%d+)'))
        if day then
            CT_TODO.report_seen()
            local hatch = os.date('%Y-%m-%d', date_to_time(today()) - day * 86400)
            if hatch ~= settings.hatch_date then
                settings.hatch_date = hatch
                settings.age_days = day
                save()
                update_ui()
                say('status report: day ' .. day .. ' (' .. current_stage() .. ').')
            end
        end
    end

    -- Egg watch. The raising NPC first says "If you watch over <name>, it will
    -- gradually return your affection." The egg's reaction comes next and
    -- changes from day to day ("Your egg feels the tender warmth of your
    -- gaze", "The chick inside the egg seems to want out...", ...), so the
    -- first egg line after that confirmation counts as one watch. The game
    -- often prints each line twice (two chat modes); it's only counted once.
    if settings then
        local now = os.time()
        local npc_speech = clean:match('^%s*[%a][%a%-\' ]* : ') ~= nil

        if low:find('take your chocobo on a walk', 1, true) then
            walk_prompt_time = now
            last_care_try = 'walk'
        end
        if low:find('if you watch over', 1, true) then
            watch_prompt_time = now
            last_care_try = 'watch'
            dbg('watch confirmed by NPC; waiting for the reaction')
        else
            -- The reaction: the first narration line after the confirmation.
            -- For an egg it mentions the egg; for a chick, any narration line
            -- (not NPC speech, chat, or the status report) within 30 seconds.
            local stage = current_stage()
            local window = (stage == 'Egg') and WATCH_WINDOW or 30
            local reaction = not npc_speech
                and (mode == 151 or mode == 190)
                and now - watch_prompt_time <= window
                and now - last_packet_watch > 20
                and not clean:match('^%s*[%(<%[{]')
                and not low:find('>>', 1, true)
                and not low:find('status report', 1, true)
                and not checkup_line
                and not low:find('gives the chocobo', 1, true)
                and not low:find('munches', 1, true)
                and not low:find('needs more energy', 1, true)
                and not low:find('obtained', 1, true)
                and (stage ~= 'Egg' or low:find('egg', 1, true))
                and not (low == last_watch_line and now - last_watch_time <= DUPLICATE_SECONDS)
            if reaction and (stage == 'Egg' or stage == 'Chick') then
                last_watch_time = now
                last_watch_line = low
                watch_prompt_time = 0
                record_care('watch', 1)
                say(care_message('watch'))
            end
        end
    end

end)

------------------------------------------------------------------------
-- Help and the command handler
------------------------------------------------------------------------

-- //brain help choco: the command list in chat.
local function show_help()
    local lines = {
        'Chocobo raising commands (//brain <command>). Words digging also uses take "choco":',
        '  help choco | status choco | compact choco | history raise | finds choco | export choco',
        '  debug choco [on|off] | reset choco confirm.  reload saves and reloads both halves.',
        '  guide | guide on|off | guide phase <1-4> | guide racer [1|2]|digger|combo | guide plans   (raising plan)',
        '  setup (choose the chocobo type, plan, Kamp Kweh)  |  kamp on|off|done|undo',
        '  mode npc|always | show | hide | toggle | compact choco | pos <x> <y> | status choco',
        '  npc | npc add <name> | npc remove <name>   (NPCs that open the panel)',
        '  debug choco [on|off]   (record everything to data/raising/debug/ for troubleshooting)',
        '  name <name>',
        '  stat <stat> <rank> | target <stat> <rank>   (str/end/dsc/rcp, F..SS)',
        '  hatch <YYYY-MM-DD> | age <days> | watch (adds 1) | watches <n>',
        '  scold | walk | compete | undo watch|scold|walk|compete',
        '  feed | feed <food> [n] | unfeed <food> [n]   (feedings)  |  energy',
        '  food [name|inv|window] (what a food does; window = the food window)',
        '  stories | story <name> [off] | conditions | guide ability <name>',
        '  chick | chick <clue> | chick reset|done   (lost chick quest)',
        '  careplan [plan] [days] | careplans [plan] | history raise | finds choco | friends | reminder on|off',
        '  ability <name> [off]',
        '  care | care <task> | done <task> | undo <task>   (feed exercise outing care story all)',
        '  note <text> | notes [clear]',
        '  Racing: racing [on|off|auto] (window) | race place <n> [of <m>] | race win | race history',
        '    race undo | freerun [n] | cleared <race> [off] | racers [name]   (see //brain help)',
        '  export choco   (daily history to data/raising/<Character>_history.csv)',
        '  card | card <n>   (read / link a chocobo card)  |  form (read the CRA Racing Form)  |  paddock',
        '  newchoco confirm   (a new chocobo: stories, walk friends, abilities start over)',
        '  reset choco confirm   (wipes this character\'s chocobo data)',
    }
    for _, l in ipairs(lines) do
        windower.add_to_chat(207, l)
    end
end

-- The command handler parts, tried in order (a list rather than separate variables:
-- Lua 5.1 allows a file only 200 top-level locals).
local COMMAND_PARTS = {}

-- Commands, part 1 (split up: Lua 5.1 allows a function only 60 outside variables)
COMMAND_PARTS[#COMMAND_PARTS + 1] = function(command, args, rest)
    -- //brain help choco (or //brain alone): list the commands
    if command == 'help' or command == '' then
        show_help()
    -- //brain show: open the panel (npc mode: until //brain hide)
    elseif command == 'show' then
        if settings.ui.mode == 'always' then
            settings.ui.visible = true
            save()
        else
            peek = true
        end
        update_ui()
    -- //brain hide: close the panel
    elseif command == 'hide' then
        peek = false
        if settings.ui.mode == 'always' then
            settings.ui.visible = false
            save()
        end
        update_ui()
    -- //brain reload: save, then reload the addon
    elseif command == 'reload' or command == 'r' then
        save()
        say('saved ' .. char_name .. '\'s data; reloading...')
        windower.send_command('lua reload ' .. _addon.name)
    -- //brain debug choco [on|off]: record everything to a file in data/debug/
    elseif command == 'debug' then
        local a = lower(args[1])
        local turn_on = (a == 'on') or (a == '' and not debug)
        -- //brain debug on passes its own file: one log for the whole addon
        local shared = args[2] and args[2]:find('/') and args[2] or nil
        if turn_on then
            if not debug then
                start_debug(shared)
            end
            if shared then return true end -- //brain debug on says so itself
            say('debug on - recording everything to addons/BirdBrain/data/debug/'
                .. debug_path:match('[^/]+$') .. '. Do the things that aren\'t being counted, then //brain debug off.')
        else
            if debug then
                dbg('==== debug off ====')
            end
            debug = false
            if lower(args[2]) == 'quiet' then return true end
            say('debug off. Send me addons/BirdBrain/data/debug/'
                .. (debug_path and debug_path:match('[^/]+$') or '<newest file>') .. '.')
        end
    -- //brain mode npc|always: panel only while talking to a raising NPC, or always
    elseif command == 'mode' then
        local m = lower(args[1])
        if m ~= 'npc' and m ~= 'always' then
            say('mode is ' .. settings.ui.mode .. '. Use //brain mode npc or //brain mode always.')
            return true
        end
        settings.ui.mode = m
        peek = false
        if m == 'always' then
            settings.ui.visible = true
        end
        save()
        update_ui()
        if m == 'npc' then
            say('the panel now appears only while you talk to '
                .. table.concat(settings.raising_npcs, ', ') .. '.')
        else
            say('the panel now stays on screen.')
        end
    -- //brain npc [add|remove <name>]: the NPCs that open the panel
    elseif command == 'npc' or command == 'npcs' then
        local sub = lower(args[1])
        local name = title_case(table.concat(args, ' ', 2))
        if sub == 'add' and name ~= '' then
            for _, n in ipairs(settings.raising_npcs) do
                if lower(n) == lower(name) then
                    say(name .. ' is already on the list.')
                    return true
                end
            end
            table.insert(settings.raising_npcs, name)
            save()
            say(name .. ' added.')
        elseif sub == 'remove' and name ~= '' then
            for i, n in ipairs(settings.raising_npcs) do
                if lower(n) == lower(name) then
                    table.remove(settings.raising_npcs, i)
                    save()
                    say(name .. ' removed.')
                    return true
                end
            end
            err(name .. ' is not on the list.')
        elseif sub == '' then
            say('panel opens for: ' .. format_list(settings.raising_npcs))
        else
            err('usage: //brain npc | npc add <name> | npc remove <name>')
        end
    else
        return false
    end
    return true
end

-- Commands, part 2 (split up: Lua 5.1 allows a function only 60 outside variables)
COMMAND_PARTS[#COMMAND_PARTS + 1] = function(command, args, rest)
    -- //brain compact choco: smaller panel (stats and next step)
    if command == 'compact' then
        settings.ui.compact = not settings.ui.compact
        save()
        update_ui()
        say('compact view ' .. (settings.ui.compact and 'on' or 'off') .. '.')
    -- //brain toggle: show / hide the panel
    elseif command == 'toggle' then
        if settings.ui.mode == 'always' then
            settings.ui.visible = not settings.ui.visible
            save()
        else
            peek = not peek
        end
        update_ui()
    -- //brain pos <x> <y>: move the panel
    elseif command == 'pos' then
        local x, y = tonumber(args[1]), tonumber(args[2])
        if not x or not y then
            err('usage: //brain pos <x> <y>')
            return true
        end
        settings.ui.x, settings.ui.y = x, y
        save()
        update_ui()
    -- //brain name <name>: the chocobo's name
    elseif command == 'name' then
        set_name(rest)
    -- //brain stat <stat> <rank>: record a current rank
    elseif command == 'stat' then
        set_rank('stat', args[1], args[2])
    -- //brain target <stat> <rank> while the guide is on: set it, but warn the guide resets it
    elseif command == 'target' and settings.ui.guide then
        set_rank('target', args[1], args[2])
        say('note: the raising guide resets targets when its phase changes (//brain guide off to keep your own).')
    -- //brain target <stat> <rank>: set a target rank
    elseif command == 'target' then
        set_rank('target', args[1], args[2])
    else
        return false
    end
    return true
end

-- Commands, part 3 (split up: Lua 5.1 allows a function only 60 outside variables)
COMMAND_PARTS[#COMMAND_PARTS + 1] = function(command, args, rest)
    -- //brain hatch <YYYY-MM-DD>: hatch date (age is worked out from it)
    if command == 'hatch' then
        set_hatch_date(args[1])
    -- //brain age <days>: set the age by hand
    elseif command == 'age' then
        set_age(args[1])
    -- //brain watch (add one) / //brain watches <n> (egg total)
    elseif command == 'watches' or command == 'watch' then
        set_watches(args[1])
    -- //brain ability <name> [off]: record or remove a learned ability
    elseif command == 'ability' or command == 'abilities' then
        if #args == 0 then
            CT_PICK.show()          -- 0.45: the ability picker window
        else
            set_ability(args)
        end
    -- //brain care [watch|scold|walk [n]]: show today's care, or log some
    elseif command == 'care' or command == 'done' then
        log_care(args[1] or '', false, args[2])
    -- //brain undo watch|scold|walk [n]: take care back off today
    elseif command == 'undo' then
        log_care(args[1] or '', true, args[2])
    -- //brain careplan [plan] [days]: the care plan set at the trainer
    elseif command == 'careplan' or command == 'plan2' then
        local a = lower(args[1])
        if a == '' then
            local cp = care_plan_state()
            say(cp and ('care plan: ' .. cp.name .. ', day ' .. cp.day .. (cp.days > 0 and ('/' .. cp.days) or '')
                .. (cp.ended and ' (ended)' or '')) or 'no care plan recorded. //brain careplan <plan> [days]')
            if cp then
                windower.add_to_chat(207, '  ' .. cp.name .. ': ' .. plan_effect_text(cp.name))
            end
            local g = guide_step().plan
            say('the guide says: ' .. g .. (PLAN_EFFECTS[g] and (' (' .. plan_effect_text(g) .. ')') or '')
                .. '. //brain careplans shows every plan.')
            return true
        elseif a == 'clear' or a == 'off' then
            settings.care_plan = {name = '', start = '', days = 0}
            save()
            update_ui()
            say('care plan cleared.')
            return true
        end
        local days = tonumber(args[#args])
        local words = {}
        for i = 1, (days and #args - 1 or #args) do
            words[#words + 1] = args[i]
        end
        local plan = find_care_plan(table.concat(words, ' '))
        if not plan then
            err('unknown care plan. Plans: ' .. table.concat(CARE_PLANS, ', '))
            return true
        end
        settings.care_plan = {name = plan, start = today(), days = days or 0}
        save()
        update_ui()
        local g = guide_step().plan
        say('care plan: ' .. plan .. (days and (' for ' .. days .. ' days') or '') .. ' from today'
            .. (plan == g and ' - matches the guide.' or (' - the guide says ' .. g .. '.')))
        windower.add_to_chat(207, '  ' .. plan .. ': ' .. plan_effect_text(plan))
    -- //brain careplans [plan]: what each care plan does (or one plan)
    elseif command == 'careplans' or command == 'plans' then
        if rest ~= '' then
            local plan = find_care_plan(rest)
            if not plan then
                err('unknown care plan. Plans: ' .. table.concat(CARE_PLANS, ', '))
                return true
            end
            say(plan .. ': ' .. plan_effect_text(plan))
            return true
        end
        local cur = care_plan_state()
        local g = guide_step().plan
        say('care plans, per day (+ minor, ++ moderate, +++ major):')
        for _, pl in ipairs(CARE_PLANS) do
            local tag = (pl == g and ' <- guide' or '') .. (cur and cur.name == pl and ' <- set' or '')
            windower.add_to_chat(207, string.format('  %-22s %s%s', pl, plan_effect_text(pl), tag))
        end
    else
        return false
    end
    return true
end

-- Commands, part 4 (split up: Lua 5.1 allows a function only 60 outside variables)
COMMAND_PARTS[#COMMAND_PARTS + 1] = function(command, args, rest)
    -- //brain history raise: recent days and every stat rank change
    if command == 'history' then
        local dates = {}
        for d in pairs(settings.history) do
            dates[#dates + 1] = d
        end
        table.sort(dates)
        if #dates == 0 then
            say('no history yet.')
            return true
        end
        say('last days (STR/END/DSC/RCP; numbers on days a card or form was read, + change since the last one):')
        local last
        for i = math.max(1, #dates - 9), #dates do
            local h = settings.history[dates[i]]
            local st
            if h.values and h.values.strength then
                -- 1.2: the card's exact values, with the change since the last card day
                local parts = {}
                for _, k in ipairs(STAT_NAMES) do
                    local v = tonumber(h.values[k]) or 0
                    local dv = last and (v - (tonumber(last[k]) or v)) or 0
                    parts[#parts + 1] = v .. (dv ~= 0 and string.format('(%+d)', dv) or '')
                end
                st = table.concat(parts, '/')
                last = h.values
            else
                st = string.format('%s/%s/%s/%s', h.strength or '?', h.endurance or '?', h.discernment or '?', h.receptivity or '?')
            end
            windower.add_to_chat(207, string.format('  %s day %-3s %-26s %s  walks %s watches %s fed %s%s',
                dates[i]:sub(6), tostring(h.day or '?'), st, h.care_plan and h.care_plan ~= '' and h.care_plan or '',
                tostring(h.walks or 0), tostring(h.watches or 0),
                tostring(h.fed_count or 0), (h.conditions and h.conditions ~= '') and ('  ' .. h.conditions) or ''))
        end
        local changes = {}
        local prev = {}
        for _, d in ipairs(dates) do
            local h = settings.history[d]
            for _, stat in ipairs(STAT_NAMES) do
                if prev[stat] and h[stat] and h[stat] ~= prev[stat] then
                    changes[#changes + 1] = string.format('  day %s (%s): %s %s -> %s', tostring(h.day or '?'),
                        d:sub(6), STAT_LABELS[stat], rank_text(prev[stat]), rank_text(h[stat]))
                end
                prev[stat] = h[stat] or prev[stat]
            end
        end
        say(#changes > 0 and 'rank changes:' or 'no rank changes yet.')
        for _, l in ipairs(changes) do
            windower.add_to_chat(207, l)
        end
    -- //brain finds choco: items found on walks
    elseif command == 'finds' then
        local items = {}
        for item, n in pairs(settings.walk_finds) do
            items[#items + 1] = item .. ' x' .. n
        end
        table.sort(items)
        local today_finds = fed_text(care_today().finds or {})
        say('walk finds: ' .. (#items > 0 and table.concat(items, ', ') or 'none yet')
            .. (today_finds ~= '' and (' | today: ' .. today_finds) or ''))
    -- //brain friends: walk friends met (3 meetings = a story)
    elseif command == 'friends' then
        local fr = {}
        for name, n in pairs(settings.friends) do
            local st = CT_FRIEND.story(name)
            fr[#fr + 1] = name .. ' ' .. n .. '/3' .. (st and (' (' .. st.key .. ' story, ' .. st.ability .. ')') or '')
                .. (n >= 3 and ' - got it' or '')
        end
        table.sort(fr)
        say('walk friends: ' .. (#fr > 0 and table.concat(fr, ', ') or 'none met yet')
            .. '. Meeting a friend 3 times gives its story.')
    -- //brain reminder on|off: visit reminder when today's care isn't done
    elseif command == 'reminder' then
        local a = lower(args[1])
        if a == 'on' or a == 'off' then
            settings.ui.reminder = (a == 'on')
            save()
        end
        say('visit reminder ' .. (settings.ui.reminder and 'on' or 'off') .. '.')
    -- //brain chick [clue | reset | done | start]: lost chick quest
    elseif command == 'chick' then
        local lc = settings.lost_chick
        local a = lower(args[1])
        if a == 'reset' then
            settings.lost_chick = {active = true, done = false, initial = '', race = '', gender = '', job = ''}
            save()
            update_ui()
            say('lost chick clues cleared - get new clues from the trainer on short walks.')
            return true
        elseif a == 'done' then
            lc.done, lc.active = true, false
            save()
            update_ui()
            say('lost chick quest marked done.')
            return true
        elseif a == 'start' then
            lc.active, lc.done = true, false
            save()
            update_ui()
        elseif a ~= '' then
            local text = lower(table.concat(args, ' '))
            local before = chick_clue_text()
            if #text == 1 and text:match('%a') then
                lc.initial = text:upper()
            else
                chick_read_clue(' owner ' .. text)
            end
            lc.active = true
            save()
            update_ui()
            if chick_clue_text() == before then
                err('clue not understood. Use a letter, a race (hume, galka...), male/female, or a job (merchant, miner...).')
                return true
            end
        end
        local status_txt = lc.done and 'done' or (lc.active and 'in progress' or 'not started')
        say('lost chick (' .. chick_nation() .. ', ' .. status_txt .. '): ' .. chick_clue_text())
        if lc.active and not lc.done then
            windower.add_to_chat(207, '  started ' .. (lc.started or '(before 0.46: not recorded)')
                .. (lc.started_by and (' by: ' .. lc.started_by) or '') .. '  (//brain chick done hides it)')
        end
        for _, o in ipairs(chick_candidates()) do
            windower.add_to_chat(207, string.format('  %-20s %-2s %-6s %-7s %-22s %s',
                o[1], o[2], o[4], o[3], o[5], o[6] or ''))
        end
    -- //brain stories: all six stories, the ability each teaches, how to get it
    elseif command == 'stories' then
        say('stories (the ability each teaches, and how to get it' .. (settings.nation ~= '' and (' in ' .. settings.nation) or '') .. '):')
        for _, st in ipairs(STORIES) do
            local mark = settings.abilities[st.ability] and 'learned' or (has_story(st) and 'have it' or 'missing')
            local advice = SKIP_ABILITY[st.ability] and ' - not picked'
                or (CT_PICK.picked(st.ability) and ' - plan: tell this' or '')
            windower.add_to_chat(207, string.format('  %-16s %-8s %s%s', st.ability, mark, st.name, advice))
            windower.add_to_chat(207, '                            get: ' .. story_how(st))
        end
    -- //brain story <name> [off]: record a story key item by hand
    elseif command == 'story' then
        local off = lower(args[#args]) == 'off'
        local st = find_story(table.concat(args, ' ', 1, off and #args - 1 or #args))
        if not st then
            err('usage: //brain story <name> [off], e.g. //brain story worrisome. //brain stories lists them.')
            return true
        end
        settings.stories[st.name] = (not off) and today() or nil
        save()
        update_ui()
        say(st.name .. (off and ' removed.' or (' recorded (teaches ' .. st.ability .. ').')))
    else
        return false
    end
    return true
end

-- Commands, part 6: //brain food - what a food does for the chocobo.
--   //brain food            every food, one line each
--   //brain food <name>     one food in detail (vomp, zegham, celerity, ...)
--   //brain food inv        the chocobo foods you're carrying, with what they do
COMMAND_PARTS[#COMMAND_PARTS + 1] = function(command, args, rest)
    if command ~= 'food' and command ~= 'foods' and command ~= 'item' then
        return false
    end
    local q = rest:lower()
    if q == '' then
        say('what each food does - //brain food <name> for details, //brain food inv for what you carry:')
        for _, f in ipairs(FOODS) do
            local fi = FOOD_INFO[f]
            windower.add_to_chat(207, string.format('  %-20s %s', f, fi and fi.effect or '?'))
        end
        return true
    end
    if q == 'window' or q == 'win' or q == 'show' then
        CT_FOODW.toggle()
        return true
    end
    if q == 'inv' or q == 'inventory' or q == 'bag' then
        local bag = windower.ffxi.get_items and windower.ffxi.get_items(0)
        local counts, order = {}, {}
        local res_ok, res = pcall(require, 'resources')
        for _, it in ipairs(type(bag) == 'table' and bag or {}) do
            if type(it) == 'table' and it.id and it.id > 0 then
                local log_name = res_ok and res and res.items and res.items[it.id] and res.items[it.id].enl
                local f = FOOD_BY_LOWER.find_in(item_name(it.id)) or FOOD_BY_LOWER.find_in(log_name)
                if f then
                    if not counts[f] then
                        order[#order + 1] = f
                    end
                    counts[f] = (counts[f] or 0) + (tonumber(it.count) or 1)
                end
            end
        end
        if #order == 0 then
            say('no chocobo food in your inventory.')
            return true
        end
        say('chocobo food you\'re carrying:')
        for _, f in ipairs(order) do
            windower.add_to_chat(207, string.format('  %-20s x%-3d %s', f, counts[f], FOOD_INFO[f] and FOOD_INFO[f].effect or '?'))
        end
        return true
    end
    local food = find_food(q) or FOOD_BY_LOWER.find_in(q)
    if not food then
        err('no chocobo food called "' .. rest .. '". //brain food lists them all.')
        return true
    end
    local fi = FOOD_INFO[food] or {kind = '?', effect = 'Not documented.'}
    say(food .. ' (' .. fi.kind .. '): ' .. fi.effect)
    -- Conditions whose cure names this food (from the conditions list).
    local cures = {}
    for _, c in ipairs(CONDITIONS) do
        if not c.good and c.cure and c.cure:lower():find(food:lower(), 1, true) then
            cures[#cures + 1] = c.name
        end
    end
    if #cures > 0 then
        windower.add_to_chat(207, '  Cures: ' .. table.concat(cures, ', '))
    end
    for _, row in ipairs({{'Stats', 'stats'}, {'Affection', 'aff'}, {'Energy', 'energy'}, {'Hunger', 'hunger'},
            {'Seen in play', 'seen'}}) do
        if fi[row[2]] then
            windower.add_to_chat(207, '  ' .. row[1] .. ': ' .. fi[row[2]])
        end
    end
    if fi.note then
        windower.add_to_chat(207, '  Note: ' .. fi.note)
    end
    if fi.plan then
        windower.add_to_chat(207, '  Your plan (now phase ' .. guide_phase() .. '): ' .. fi.plan)
    end
    local n = fed_count(food)
    windower.add_to_chat(207, '  Fed today: ' .. n .. (fed_count() > n and (' (' .. fed_count() .. ' foods in all)') or ''))
    if full_today() and fi.kind ~= 'Medicine' then
        windower.add_to_chat(207, '  It\'s completely full today: force-feeding can give it a stomachache.')
    end
    return true
end

-- Commands, part 5 (split up: Lua 5.1 allows a function only 60 outside variables)
COMMAND_PARTS[#COMMAND_PARTS + 1] = function(command, args, rest)
    -- //brain conditions: every condition, its effect and cure
    if command == 'conditions' or command == 'condition' then
        local cur = #settings.conditions > 0 and table.concat(settings.conditions, ', ') or 'nothing unusual'
        say('conditions - now: ' .. cur .. (settings.conditions_date ~= '' and (' (check-up ' .. settings.conditions_date .. ')') or ' (no check-up yet)'))
        for _, c in ipairs(CONDITIONS) do
            windower.add_to_chat(207, string.format('  %-28s %-17s %s', c.name, c.kind, c.effect))
            windower.add_to_chat(207, '      ' .. (c.good and 'Good - no cure needed' or ('Cure: ' .. CONDITIONS.cure_text(c))))
        end
    -- //brain feed / feed <food> [n] / unfeed <food> [n]: feedings
    elseif command == 'feed' or command == 'unfeed' then
        if #args == 0 then
            local n = fed_count()
            say('fed today: ' .. (n > 0 and (fed_text() .. ' (' .. n .. ' in all)') or 'nothing yet') .. '.')
            -- 1.14: and what to feed next
            local list, note = CT_FEED.plan()
            if list then
                for _, e in ipairs(list) do
                    windower.add_to_chat(207, '  feed ' .. (e[2] and (e[2] .. 'x ') or '') .. e[1] .. '  (' .. e[3] .. ')'
                        .. ((not CT_FEED.bag()[e[1]] and ' - none carried')
                            or (CT_FEED.where and CT_FEED.where[e[1]] ~= 'inventory' and (' - in your ' .. CT_FEED.where[e[1]])) or ''))
                end
                if note then windower.add_to_chat(207, '  ' .. note) end
            end
            return true
        end
        local n = tonumber(args[#args])
        local words = {}
        for i = 1, (n and #args - 1 or #args) do
            words[#words + 1] = args[i]
        end
        n = n or 1
        local food = find_food(table.concat(words, ' '))
        if not food or n < 1 or n ~= math.floor(n) then
            err('usage: //brain ' .. command .. ' <food> [count], e.g. //brain feed vomp 3. Foods: '
                .. table.concat(FOODS, ', '))
            return true
        end
        record_food(food, command == 'feed' and n or -n)
        say((command == 'feed' and 'fed ' or 'took back ') .. n .. 'x ' .. food .. ' - '
            .. fed_count() .. ' today.')
    -- //brain registered [off]: mark the chocobo as registered for racing today
    -- (with today's ranks), when it was done before BirdBrain could see it
    elseif command == 'registered' then
        if lower(args[1] or '') == 'off' then
            settings.race_reg = nil
            say('racing registration cleared.')
        else
            local ranks = {}
            for _, st in ipairs(STAT_NAMES) do ranks[st] = settings.stats[st] end
            settings.race_reg = {date = today(), at = os.time(), ranks = ranks}
            say(tostring(settings.chocobo_name) .. ' marked as registered for racing today.')
        end
        save()
        update_ui()
    -- //brain scold: log a scold
    elseif command == 'scold' then
        log_care('scold', false)
    -- //brain walk [n]: log a walk
    elseif command == 'walk' then
        log_care('walk', false, args[1])
    -- //brain compete [n]: log a Compete against others by hand
    elseif command == 'compete' then
        log_care('compete', false, args[1])
    -- //brain note <text>: add a note
    elseif command == 'note' then
        add_note(rest)
    -- //brain notes [clear]: list or clear notes
    elseif command == 'notes' then
        list_notes(args[1])
    -- //brain race win|loss|place <n>|history|clear: race record
    elseif command == 'race' then
        race_command(args[1] or '', args[2])
    else
        return false
    end
    return true
end

-- Commands, part 6 (split up: Lua 5.1 allows a function only 60 outside variables)
COMMAND_PARTS[#COMMAND_PARTS + 1] = function(command, args, rest)
    -- //brain status choco: summary in chat
    if command == 'status' then
        status()
    -- //brain guide [on|off | phase <n> | ability <name>]: the raising guide
    elseif command == 'guide' or command == 'plan' then
        local a = lower(args[1])
        if CT_PLAN.STYLES[a] or CT_PLAN.LABEL[a] then
            -- 1.4: //brain guide racer [1|2], digger [1], combo, or racer2
            local list = CT_PLAN.STYLES[a]
            local n = tonumber(args[2])
            local pick = list and list[n or 1] or a
            if list and n and not list[n] then
                err(a .. ' has ' .. #list .. ' plan' .. (#list > 1 and 's' or '') .. ': //brain guide plans lists them.')
                return true
            end
            CT_PLAN.set(pick)     -- 0.47: switch raising plans
            return true
        elseif a == 'plans' then
            say('raising plans (now: ' .. CT_PLAN.label() .. '):')
            for _, style in ipairs({'racer', 'digger', 'combo'}) do
                for i, n in ipairs(CT_PLAN.STYLES[style]) do
                    windower.add_to_chat(207, string.format('  //brain guide %-9s %s', style .. (#CT_PLAN.STYLES[style] > 1 and (' ' .. i) or ''),
                        CT_PLAN.ABOUT[n]))
                end
            end
            return true
        elseif a == 'ability' then
            local want = lower(table.concat(args, ' ', 2))
            local pick
            for _, ab in ipairs({'Canter', 'Gallop', 'Auto-Regen'}) do
                if ab:lower() == want or ab:lower():sub(1, #want) == want and want ~= '' then
                    pick = ab
                end
            end
            if not pick then
                err('usage: //brain guide ability canter|gallop|auto-regen  (now ' .. settings.second_ability .. ')')
                return true
            end
            settings.second_ability = pick
            local cur = CT_PICK.get()
            settings.ability_pick = {cur[1] ~= pick and cur[1] or 'Treasure Finder', pick}
            save()
            update_ui()
            local st = story_for_ability(pick)
            say('second ability: ' .. pick .. ' (' .. st.name .. ' - ' .. story_how(st) .. ').')
        elseif a == 'phase' then
            local n = tonumber(args[2])
            if not n or n < 1 or n > #GUIDE_PHASES or n ~= math.floor(n) then
                err('usage: //brain guide phase <1-4>')
                return true
            end
            settings.guide_phase = n
            apply_guide_targets()
            save()
            update_ui()
            say('raising guide set to phase ' .. n .. '/4: ' .. GUIDE_PHASES[n].name .. '.')
        elseif a == 'on' or a == 'off' then
            settings.ui.guide = (a == 'on')
            save()
            update_ui()
            say('raising plan ' .. (settings.ui.guide and 'shown' or 'hidden') .. ' on the panel.')
        else
            show_guide()
        end
    -- //brain chatcolor <n>: colour of the load message
    elseif command == 'chatcolor' or command == 'chatcolour' then
        local n = tonumber(args[1])
        if not n or n < 0 or n > 255 or n ~= math.floor(n) then
            err('usage: //brain chatcolor <0-255>  (now ' .. tostring(settings.ui.load_color) .. ')')
            return true
        end
        settings.ui.load_color = n
        save()
        windower.add_to_chat(n, '[BirdBrain] load message colour set to ' .. n .. '.')
    -- //brain export choco: daily history to a .csv file
    elseif command == 'export' or command == 'csv' then
        export_csv()
    -- //brain card [n]: read chocobo cards in the inventory / link one
    elseif command == 'card' or command == 'cards' then
        local n = tonumber(args[1])
        local ok, cards = read_card(false)
        if n then
            local f = cards[n]
            if not f then
                err('no card ' .. n .. '. Type //brain card to list them.')
                return true
            end
            apply_card(f.card, true)
            save()
            update_ui()
            say('card ' .. n .. ' (' .. f.name .. ') linked to ' .. settings.chocobo_name .. '.')
            return true
        end
        if #cards == 0 then
            say('no chocobo card in your inventory (VCS registration, racing form or chococard).')
            return true
        end
        for i, f in ipairs(cards) do
            local mark = (settings.card_fingerprint == card_fingerprint(f.card)) and ' (linked)' or ''
            print_card(i .. '. ' .. f.name .. mark, f.card)
        end
        if ok then
            save()
            update_ui()
        else
            say('type //brain card <number> to link one to ' .. settings.chocobo_name .. '.')
        end
        CARD.form_import(true)          -- 0.54: a CRA Racing Form among them fills New form
    -- //brain paddock: the chocobo being viewed in the Chocobo Circuit paddocks
    elseif command == 'paddock' or command == 'padock' then
        show_paddock()
    -- //brain capture: old command, points to //brain debug choco
    elseif command == 'capture' then
        say('capture was replaced by //brain debug choco on, which records everything.')
    else
        return false
    end
    return true
end

-- //brain setup (1.5): the setup window; //brain kamp on|off|done|undo
COMMAND_PARTS[#COMMAND_PARTS + 1] = function(command, args, rest)
    if command == 'setup' then
        CT_SETUP.start()
        return true
    end
    -- 1.12: //brain newchoco confirm: start a new chocobo by hand (same name, or an egg not named yet)
    if command == 'newchoco' or command == 'newchocobo' then
        if lower(args[1] or '') ~= 'confirm' then
            err('this starts a new chocobo: stories, walk friends, abilities and readings start over (the old ones are kept). Type //brain newchoco confirm.')
            return true
        end
        CT_SETUP.new_bird(settings.chocobo_name, nil)
        say('new chocobo started.')
        save()
        CT_SETUP.start()
        return true
    end
    if command ~= 'kamp' and command ~= 'kampkweh' then
        return false
    end
    local a = lower(args[1] or '')
    if a == 'on' or a == 'off' then
        settings.kamp_kweh = a == 'on'
        if settings.setup then settings.setup.kamp = settings.kamp_kweh end
        say('Kamp Kweh reminder ' .. a .. '.')
    elseif a == 'done' then
        settings.kamp_done = today()
        say('Kamp Kweh marked done for today.')
    elseif a == 'undo' then
        settings.kamp_done = nil
        say('Kamp Kweh not done today.')
    else
        say('Kamp Kweh: ' .. (settings.kamp_kweh and ((settings.kamp_done == today()) and 'done today' or 'not done today') or 'off')
            .. '.  //brain kamp on|off|done|undo')
        return true
    end
    save()
    update_ui()
    return true
end

-- //brain form (0.54): read the CRA Racing Form in your inventory
COMMAND_PARTS[#COMMAND_PARTS + 1] = function(command, args, rest)
    if command ~= 'form' and command ~= 'raceform' then
        return false
    end
    CARD.form_import(false)
    return true
end

-- Commands, part 7 (split up: Lua 5.1 allows a function only 60 outside variables)
COMMAND_PARTS[#COMMAND_PARTS + 1] = function(command, args, rest)
    -- //brain reset choco confirm: wipe this character's chocobo data
    if command == 'reset' then
        if lower(args[1]) ~= 'confirm' then
            err('this wipes all chocobo data for ' .. char_name .. '. Type //brain reset choco confirm to do it.')
            return true
        end
        local keep = deep_copy(settings.ui)
        settings = deep_copy(defaults)
        settings.ui = keep
        save()
        update_ui()
        say('data reset.')
    else
        return false
    end
    return true
end

-- Commands, energy part: //brain energy
COMMAND_PARTS[#COMMAND_PARTS + 1] = function(command, args, rest)
    if command ~= 'energy' then
        return false
    end
    local e, est = energy_now()
    local st = settings.energy_stats
    if not e then
        say('no energy reading yet - open the trainer\'s menu once.')
        return true
    end
    local ws = walk_status(e)
    say('energy ' .. (est and '~' or '') .. e .. '/100' .. (est and ' (estimated from the last reading)' or '')
        .. ': ' .. (ws == 'maybe' and 'a walk may or may not go through' or (walks_left(e) .. ' walk(s)'))
        .. ', ~' .. watches_left(e) .. ' watch(es) left.')
    windower.add_to_chat(207, string.format('  short walk: works at %d+, refused at %d or less; uses ~%.1f.',
        st.walk_ok_min, st.walk_refused_max, st.walk_cost))
    windower.add_to_chat(207, string.format('  watch: needs %d+%s; uses ~%.1f.', watch_min(),
        st.watch_refused_max and (', refused at ' .. st.watch_refused_max .. ' or less') or ' (no refusal seen yet)',
        st.watch_cost))
    for _, k in ipairs({{'regular', 'walk2_'}, {'long', 'walk3_'}}) do
        local name, pre = k[1], k[2]
        if st[pre .. 'cost'] or st[pre .. 'refused_max'] then
            windower.add_to_chat(207, '  ' .. name .. ' walk:'
                .. (st[pre .. 'ok_min'] and (' works at ' .. st[pre .. 'ok_min'] .. '+,') or '')
                .. (st[pre .. 'refused_max'] and (' refused at ' .. st[pre .. 'refused_max'] .. ' or less,') or '')
                .. (st[pre .. 'cost'] and string.format(' uses ~%.1f.', st[pre .. 'cost']) or ''))
        end
    end
    local starts = {}
    for plan, v in pairs(type(st.start) == 'table' and st.start or {}) do
        starts[#starts + 1] = plan .. ' ' .. v
    end
    table.sort(starts)
    if #starts > 0 then
        windower.add_to_chat(207, '  day starts at (by care plan): ' .. table.concat(starts, ', '))
    end
    if st.compete_cost then
        windower.add_to_chat(207, string.format('  competing: uses ~%.1f.', st.compete_cost))
    end
    -- v3.8: a new day starts at the energy learned for the care plan in use.
    local plan = settings.care_plan and settings.care_plan.name or ''
    local start = type(st.start) == 'table' and tonumber(st.start[plan ~= '' and plan or 'none'])
    local hours = seconds_to_reset() / 3600
    if start then
        windower.add_to_chat(207, string.format('  the next day starts at ~%d (%s), in %.0f hours; it doesn\'t recover before then.',
            start, plan ~= '' and plan or 'no care plan', hours))
    else
        local rate = tonumber(st.rate) or 0
        windower.add_to_chat(207, string.format('  no day start learned for this care plan yet (the first menu reading of a day teaches it); old estimate: ~%.2f an hour.', rate))
        if ws ~= 'yes' and rate > 0 then
            windower.add_to_chat(207, string.format('  enough for a walk (%d) in about %.0f hours.',
                st.walk_ok_min, (st.walk_ok_min - e) / rate))
        end
    end
    return true
end


-- //brain <command>: checks a character is loaded, then hands the command to each
-- commands_N part in turn until one handles it.
-- (kept on COMMAND_PARTS, not a new local: this file is at Lua's 200-local limit)
function COMMAND_PARTS.run(command, ...)
    local args = {...}
    command = lower(command or 'help')

    if not char_name or not settings then
        err('log in to a character first.')
        return
    end

    local rest = table.concat(args, ' ')

    for _, part in ipairs(COMMAND_PARTS) do
        if part(command, args, rest) then
            return
        end
    end
    err('unknown command "' .. command .. '". Try //brain help (digging) or //brain help choco (raising)')
end

------------------------------------------------------------------------
-- Character loading, dragging and day rollover
------------------------------------------------------------------------

-- Load the logged-in character's data and apply one-time upgrades from older versions
-- (day key, learned walk choices, guide targets, walk / rank migrations), then show the
-- load message.
local function load_character()
    local player = windower.ffxi.get_player()
    if not player or not player.name then
        return
    end
    char_name = player.name
    settings = load_data(char_name)
    CT_PLAN.apply()   -- 0.47: the chosen raising plan's phases and text
    -- 0.45, once: a chocobo raised before the ability picker gets Treasure Finder +
    -- Auto-Regen as its picks (Valdimar's choice for TonnerreBeak, 2026-12-20). A
    -- chocobo started later is asked, in the picker window.
    if not settings.ability_pick and not settings.pick_v45 then
        local old = false
        for d in pairs(settings.care_log or {}) do
            if d < '2026-12-20' then old = true end
        end
        if old then
            settings.ability_pick = {'Treasure Finder', 'Auto-Regen'}
            settings.second_ability = 'Auto-Regen'
            CT_PICK.migrated = true
        end
        settings.pick_v45 = true
    end

    -- v0.9: one "walk" (leisurely / brisk were the same), ranks top out at SS
    for _, day in pairs(settings.care_log) do
        local w = (tonumber(day.walk) or 0) + (tonumber(day.walk_leisurely) or 0)
            + (tonumber(day.walk_brisk) or 0)
        day.walk_leisurely, day.walk_brisk = nil, nil
        day.walk = w > 0 and w or nil
    end
    -- v2.6: days follow the Japanese reset. Move today's entries from the
    -- local date to the game date, and keep the chocobo's age the same.
    -- v2.6, once: days used to start at local midnight; move today's care, history and
    -- dates over to the game day (Japanese midnight).
    if not settings.day_key_v26 then
        local local_day, game_day = os.date('%Y-%m-%d'), today()
        if local_day ~= game_day then
            if settings.care_log[local_day] and not settings.care_log[game_day] then
                settings.care_log[game_day], settings.care_log[local_day] = settings.care_log[local_day], nil
            end
            if settings.history[local_day] and not settings.history[game_day] then
                settings.history[game_day], settings.history[local_day] = settings.history[local_day], nil
            end
            for _, k in ipairs({'food_date', 'last_watch_date', 'conditions_date'}) do
                if settings[k] == local_day then
                    settings[k] = game_day
                end
            end
            if settings.card and settings.card.date == local_day then
                settings.card.date = game_day
            end
            local shift = (date_to_time(game_day) - date_to_time(local_day)) / 86400
            local hatch = date_to_time(settings.hatch_date)
            if hatch then
                settings.hatch_date = os.date('%Y-%m-%d', hatch + math.floor(shift + 0.5) * 86400)
            end
        end
        settings.day_key_v26 = true
    end
    for opt in pairs(settings.learned_walk_options) do
        local n = tonumber(opt)
        if n and n >= 256 and not WATCH_OPTIONS[n] and (ACTIONS.of_option(n) or 'walk') == 'walk' then
            WALK_OPTIONS[n] = true
        else
            settings.learned_walk_options[opt] = nil   -- v2.8: navigation choices aren't walks; v3.7: nor competing
            say('removed a wrongly learned walk menu choice (' .. tostring(opt) .. ')'
                .. (ACTIONS.of_option(n) == 'compete' and ': it was Compete against others' or '') .. '.')
        end
    end
    -- v1.6: targets follow the raising guide's phase
    if settings.ui.guide and not settings.guide_targets_v16 then
        apply_guide_targets()
        settings.guide_targets_v16 = true
    end
    for _, t in ipairs({settings.stats, settings.racing_targets}) do
        for k, v in pairs(t) do
            if v == 'SSS' then
                t[k] = 'SS'
            end
        end
    end
    pcall(read_card, true)
    save()  -- writes the file the first time, and fills in any new defaults
    update_ui()
    local load_color = tonumber(settings.ui.load_color) or 207
    windower.add_to_chat(load_color, '[BirdBrain] Chocobo raising profile loaded for ' .. char_name
        .. ' (' .. settings.ui.mode .. ' mode).')
    if settings.ui.reminder and not care_done_today() then
        windower.add_to_chat(load_color, '[BirdBrain] Today: ' .. next_advice()
            .. ' (reset in ' .. reset_text() .. ').')
    end
end

------------------------------------------------------------------------
-- Visit reminder
------------------------------------------------------------------------

-- Towns with the raising NPCs: Southern San d'Oria, Bastok Mines, Windurst Woods.
local STABLE_ZONES = {[230] = "San d'Oria", [234] = 'Bastok', [241] = 'Windurst'}

-- Visit reminder: if today's care isn't finished, say what's next in chat.
local function remind(where)
    if not settings or not settings.ui.reminder or care_done_today() then
        return
    end
    local load_color = tonumber(settings.ui.load_color) or 207
    windower.add_to_chat(load_color, '[BirdBrain] ' .. where .. ': ' .. next_advice()
        .. ' (reset in ' .. reset_text() .. ').')
    -- 1.28 (Valdimar): chat only; the window no longer pops up for 20 s on entering town
end

-- Entering the town of your raising NPC: remind 5 seconds later (after zoning settles).
windower.register_event('zone change', function(new_id)
    if not settings then
        return
    end
    local town = STABLE_ZONES[new_id]
    if town and (settings.nation == '' or settings.nation == town) then
        coroutine.schedule(function() remind(settings.chocobo_name .. ' needs care') end, 5)
    end
end)

-- Save and forget the character (logout): the panel hides until the next login.
local function unload_character()
    save()
    talking, peek = false, false
    char_name = nil
    settings = nil
    update_ui()
end

-- Addon loaded: create the panel and, if already logged in, load the character.
windower.register_event('load', function()
    create_ui()
    if windower.ffxi.get_info().logged_in then
        load_character()
    end
end)

-- Logged in: load the character after 2 seconds (player data isn't ready right away).
windower.register_event('login', function()
    -- Player data isn't always ready the instant login fires.
    coroutine.schedule(load_character, 2)
end)

-- Logged out: save and clear the character.
windower.register_event('logout', unload_character)

-- Addon unloaded (or reloaded): save and remove the panel.
windower.register_event('unload', function()
    save()
    if ui then
        ui:destroy()
    end
end)

-- Save the position after the panel is dragged (left button released).
windower.register_event('mouse', function(type)
    if type ~= 2 or not ui or not settings then
        return
    end
    local x, y = ui:pos()
    if x ~= settings.ui.x or y ~= settings.ui.y then
        settings.ui.x, settings.ui.y = x, y
        save()
    end
end)

-- Refresh every 30 s so age and today's care roll over at midnight.
local last_refresh = 0
-- Every frame: watch for raising-NPC conversations, and every 30 seconds refresh the
-- panel (day / reset rollover) and re-read the chocobo card.
windower.register_event('prerender', function()
    if settings then
        poll_conversation()
        if peek_until > 0 and os.clock() >= peek_until then
            peek_until = 0
            update_ui()
        end
    end
    local now = os.clock()
    if now - last_refresh >= 30 then
        last_refresh = now
        if settings then
            local ok, _, _, changed = pcall(read_card, false)
            if ok and changed then
                save()
            end
            update_ui()
        end
    end
end)

-- BirdBrain: what BirdBrain.lua needs from this half

-- 1.30: after every other incoming text handler (registered last): no longer reading
-- the trainer's chat, so BirdBrain's lines aren't held.
windower.register_event('incoming text', function() CT_HOLD.text = false end)

return {
    command = COMMAND_PARTS.run,    -- raising words BirdBrain doesn't use, and <shared word> choco ...
    help = show_help,
    -- //brain fold <section> | fold all | unfold all
    fold = function(args)
        if not settings then return end
        local want = table.concat(args, ' '):lower()
        local names = {'stats', "today's care", 'plan', 'racing', 'lost chick'}
        if want == 'all' or want == 'none' then
            for _, n in ipairs(names) do CT_FOLD.toggle(n, want == 'all') end
            return say(want == 'all' and 'all sections folded.' or 'all sections shown.')
        end
        for _, n in ipairs(names) do
            if want ~= '' and n:find(want, 1, true) == 1 or (want == 'care' and n == "today's care") then
                CT_FOLD.toggle(n)
                return say(n .. ' ' .. (settings.ui.folded and settings.ui.folded[n] and 'folded.' or 'shown.'))
            end
        end
        say('usage: //brain fold stats | care | plan | racing | all | none  (or click a section\'s [-] / [+])')
    end,
    -- //brain pop <section> | pop all | pop none (0.42): a section in its own window
    pop = function(args)
        if not settings then return end
        local want = table.concat(args, ' '):lower()
        if want == 'all' or want == 'none' then
            for _, b in ipairs(CT_POP.BUTTONS) do CT_POP.toggle(b[2], want == 'all') end
            return say(want == 'all' and 'every section in its own window.' or 'every section back in the main window.')
        end
        for _, b in ipairs(CT_POP.BUTTONS) do
            if want ~= '' and (b[2]:find(want, 1, true) == 1 or b[1]:lower():find(want, 1, true) == 1) then
                CT_POP.toggle(b[2])
                return say(b[3] .. ((settings.ui.popped or {})[b[2]] and ' in its own window.' or ' back in the main window.'))
            end
        end
        say('usage: //brain pop stats | care | racing | all | none  (or click its button at the top)')
    end,
    -- for racing.lua: the chocobo's name, and the raising panel's race list (date, place)
    chocobo = function() return settings and settings.chocobo_name end,
    races_get = function() return settings and settings.race_history or {} end,
    races_set = function(list)
        if not settings then return end
        settings.race_history = list
        save()
        update_ui()
    end,
}
