--[[
BirdBrain: chocobo racing. The racing window, race results per chocobo, the
Free Run counter and the official race checklist.

Data: data/raising/racing_<Character>.lua, one per character:
  ui       = {x, y, mode}            the window: mode 'auto' (Chocobo Circuit), 'on', 'off'
  freerun  = {day, count, fees}      Free Runs on this Japan day; fees = entry fees seen
  chocobos = {[name] = {results = {...}, cleared = {[race] = date}}}
Results are kept per chocobo (by name), so a chocobo raised later starts its
own record. Each result: date, race, place, of (field size), weather, field
(the entries' names, from the race's cards), how ('auto' or 'manual').

Race results: the game's wording for your placing hasn't been seen in a log
yet, so a line is read as a result when, at the Chocobo Circuit, it names your
chocobo together with a place ("3rd", "third place"). //brain race place <n>
records one by hand. Free Runs: the entry fee is gil, and goes up with each
run on a Japan day (BG-Wiki: 100, 150, 200, 300, 400, 600, 800, 1000, 1500,
2000 ...). A run is counted when your gil drops by exactly the next fee at
the Chocobo Circuit (0.10-0.13 also needed the clerk's Free Run title first,
which didn't work in game); //brain freerun <n> sets the count.
]]

local res = require('resources')
local packets = require('packets')
local texts = require('texts')

local G = {}

-- BG-Wiki, Category:Chocobo_Racing (2026-12-13): name, place needed, opponents, fee, prize
local OFFICIAL = {
    {'Novice I',         3, 4, 'free',  '500 gil'},
    {'Novice II',        3, 6, 'free',  '1000 gil'},
    {'Novice III',       3, 8, 'free',  '1500 gil, 3 CB'},
    {'Challenge I',      1, 2, '3 CB',  '3000 gil'},
    {'International I',  3, 8, '5 CB',  '5000 gil'},
    {'International II', 3, 8, '10 CB', '5500 gil'},
    {'Challenge II',     1, 3, '15 CB', '6000 gil'},
    {'CRA Classic',      1, 8, '20 CB', '6500 gil, 10 CB, Bronze Trophy'},
    {"Dueler's Race",    1, 2, '25 CB', '7000 gil, 15 CB'},
    {'Survival Race',    1, 8, '30 CB', '7500 gil, 15 CB'},
    {'Deadly Race',      1, 8, '35 CB', '8000 gil, 20 CB'},
    {'Mystery Race',     1, 8, '40 CB', '8500 gil, 20 CB'},
    {'Lethal Race',      1, 8, '45 CB', '9000 gil, 30 CB, Pullus Torque'},
    {'Dream Race',       1, 8, '50 CB', '10000 gil, 30 CB, Mythril Trophy'},
}
local FREE_FEES = {100, 150, 200, 300, 400, 600, 800, 1000, 1500, 2000}
local RANK_VALUE = {F = 1, E = 2, D = 3, C = 4, B = 5, A = 6, S = 7, SS = 8}
local STATS = {'strength', 'endurance', 'discernment', 'receptivity'}
local ORD = {first = 1, second = 2, third = 3, fourth = 4, fifth = 5, sixth = 6, seventh = 7, eighth = 8}

local C = {
    title = '\\cs(255,205,95)', text = '\\cs(235,232,222)', label = '\\cs(140,150,165)',
    dim = '\\cs(85,90,100)', good = '\\cs(125,215,125)', warn = '\\cs(255,185,80)',
    accent = '\\cs(125,190,255)', btn = '\\cs(200,220,255)', r = '\\cr',
}
local WIDTH = 60   -- 1.34: the Next Race rows with column heads are 60 wide

local P = {
    char = nil, data = nil, path = nil,
    chocobo = function() return nil end, sync = function() end, say = print,
    ui = nil, last_text = nil, next_tick = 0,
    gil = nil, last_result_t = 0,
}

---------------------------------------------------------------------------
-- Files
---------------------------------------------------------------------------
local function ser(v, ind)
    ind = ind or ''
    if type(v) == 'table' then
        local keys = {}
        for k in pairs(v) do keys[#keys + 1] = k end
        table.sort(keys, function(a, b)
            if type(a) == type(b) then return a < b end
            return type(a) == 'number'
        end)
        local out = {'{'}
        for _, k in ipairs(keys) do
            local ks = type(k) == 'number' and ('[' .. k .. ']') or ('[' .. string.format('%q', k) .. ']')
            out[#out + 1] = ind .. '    ' .. ks .. ' = ' .. ser(v[k], ind .. '    ') .. ','
        end
        out[#out + 1] = ind .. '}'
        return table.concat(out, '\n')
    elseif type(v) == 'string' then
        return string.format('%q', v)
    end
    return tostring(v)
end

local function save()
    if not P.path or not P.data then return end
    local f = io.open(P.path, 'w')
    if f then f:write('-- BirdBrain racing data for ' .. P.char .. '\nreturn ' .. ser(P.data) .. '\n'); f:close() end
end

local function defaults(d)
    d = type(d) == 'table' and d or {}
    d.ui = d.ui or {}
    d.ui.x, d.ui.y, d.ui.mode = d.ui.x or 700, d.ui.y or 200, d.ui.mode or 'auto'
    d.freerun = d.freerun or {}
    d.freerun.day, d.freerun.count, d.freerun.fees = d.freerun.day or '', d.freerun.count or 0, d.freerun.fees or {}
    d.chocobos = d.chocobos or {}
    return d
end

local function load_char(name)
    P.char = name
    P.path = windower.addon_path .. 'data/raising/racing_' .. name .. '.lua'
    local fn = loadfile(P.path)
    local ok, t = false, nil
    if fn then ok, t = pcall(fn) end
    P.data = defaults(ok and t or nil)
    P.last_text = nil
    if P.ui then P.ui:pos(P.data.ui.x, P.data.ui.y) end
end

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------
local function jst_day() return os.date('!%Y%m%d', os.time() + 9 * 3600) end
local function today() return os.date('%Y-%m-%d') end
local function ordinal(n)
    if not n or n < 1 then return '?' end
    local s = (n % 100 >= 11 and n % 100 <= 13) and 'th' or ({'st', 'nd', 'rd'})[n % 10] or 'th'
    return n .. s
end
local function pad(s, n)
    s = tostring(s)
    if #s >= n then return s:sub(1, n) end
    return s .. string.rep(' ', n - #s)
end
local function in_circuit()
    local info = windower.ffxi.get_info()
    local z = info and res.zones[info.zone]
    return z and z.en == 'Chocobo Circuit' or false
end
local function weather_name()
    local ok, w = pcall(function()
        local id = windower.ffxi.get_info().weather
        return res.weather[id] and res.weather[id].en
    end)
    return ok and w or nil
end
local function chocobo_name()
    local n = P.chocobo()
    return (n and n ~= '' and n) or 'Your chocobo'
end
local function record()
    local name = chocobo_name()
    P.data.chocobos[name] = P.data.chocobos[name] or {results = {}, cleared = {}}
    local r = P.data.chocobos[name]
    r.results, r.cleared = r.results or {}, r.cleared or {}
    return r, name
end
local function freerun()
    local fr = P.data.freerun
    if fr.day ~= jst_day() then fr.day, fr.count = jst_day(), 0 end
    return fr
end
-- run k's fee: BG-Wiki's 10, then +500 a run (Valdimar 2026-12-17: 15th 4,500,
-- 16th 5,000) up to 10,000 (the 26th); past that BG-Wiki says +1,000 a run, up to
-- 100,000, which isn't confirmed, so a fee seen there replaces it
local function fee_of(k)
    if FREE_FEES[k] then return FREE_FEES[k], true end
    if k <= 26 then return 2000 + 500 * (k - 10), true end
    local seen = tonumber(P.data.freerun.fees[tostring(k)])
    return seen or math.min(100000, 10000 + 1000 * (k - 26)), false
end
local function next_fee(n)
    return (fee_of(n + 1))
end
local function reset_text()
    local now = os.time()
    local jst = now + 9 * 3600
    local left = 86400 - (jst % 86400)
    return string.format('%dh %02dm', math.floor(left / 3600), math.floor(left % 3600 / 60))
end
local function official(name)
    if not name then return nil end
    for _, o in ipairs(OFFICIAL) do
        if o[1]:lower() == name:lower() then return o end
    end
    return nil
end

-- keep the raising panel's "Races" line in step (it shows this chocobo's results)
local function sync()
    local list = {}
    for _, r in ipairs(record().results) do list[#list + 1] = {date = r.date, place = r.place} end
    P.sync(list)
end

---------------------------------------------------------------------------
-- Results
---------------------------------------------------------------------------
-- run: which Free Run of the day (Free Run 1, 2, ...)
local function add_result(place, of, how, race, run)
    local rec, name = record()
    local cur = RACERS.current()
    local named = race ~= nil
    race = race or (cur.race and os.time() - cur.t < 1800 and cur.race) or nil
    -- the field the clerk showed goes with it, unless another race was named
    local field = (cur.field and os.time() - cur.t < 1800 and (not named or race == cur.race)) and cur.field or nil
    if race == 'Free Run' and not run then run = freerun().count > 0 and freerun().count or nil end
    local e = {date = today(), place = place, of = of or (field and #field) or nil, race = race, run = run,
               weather = weather_name(), how = how}
    if field then e.field = table.concat(field, ', ') end
    rec.results[#rec.results + 1] = e
    local o = official(race)
    local cleared = o and place and place >= 1 and place <= o[2] and not rec.cleared[o[1]]
    if cleared then rec.cleared[o[1]] = today() end
    save()
    sync()
    P.last_text = nil
    P.say(('race recorded for %s: %s%s%s.%s'):format(name, ordinal(place), e.of and (' of ' .. e.of) or '',
        race and (' in ' .. race .. (run and (' ' .. run) or '')) or '', cleared and (' ' .. o[1] .. ' cleared!') or ''))
end

-- a chat line at the Chocobo Circuit: your placing? (wording unconfirmed, see the top)
function G.line(clean)
    if not P.data or not in_circuit() then return end
    local name = P.chocobo()
    if not name or name == '' then return end
    local low = clean:lower()
    if not low:find(name:lower(), 1, true) then return end
    local place = tonumber(low:match('(%d)%a%a place')) or tonumber(low:match('in (%d)%a%a'))
    if not place then
        for w, n in pairs(ORD) do
            if low:find(w .. ' place', 1, true) then place = n end
        end
    end
    if not place or place > 8 then return end
    if os.time() - P.last_result_t < 60 then return end
    P.last_result_t = os.time()
    add_result(place, nil, 'auto')
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local function build()
    local rec, name = record()
    local lines = {}
    local function add(s) lines[#lines + 1] = s end
    local function rule() add(C.dim .. string.rep('-', WIDTH) .. C.r) end
    local function section(left, right)
        right = right or ''
        local plain = right:gsub('\\cs%(%d+,%d+,%d+%)', ''):gsub('\\cr', '')
        add(C.label .. left:upper() .. C.r .. string.rep(' ', math.max(1, WIDTH - #left - #plain)) .. right)
    end

    -- header: the Racers button opens its own window (green while open), like PREMAforge's
    local open = P.data.ui.racers_open
    add(C.title .. pad(name, WIDTH - 16) .. C.r .. C.dim .. 'racing' .. C.r .. '  '
        .. (open and C.good or C.btn) .. '[Racers]' .. C.r)
    P.head_line = #lines
    local n = #rec.results -- (the record itself: //brain race record)
    local fr = freerun()
    local fee = next_fee(fr.count)
    -- 1.32 (Valdimar): "Free Races: # Today | Next # gil" and "Chocobucks Held: # / 1000",
    -- no reset time or "seen" time (//brain freerun and //brain bucks still say them)
    add(C.label .. 'Free Races: ' .. C.r .. C.text .. fr.count .. ' Today' .. C.r .. C.dim .. ' | ' .. C.r
        .. C.text .. 'Next ' .. (fee and (fee .. ' gil') or '?') .. C.r)
    local cb = P.data.chocobucks
    add(C.label .. 'Chocobucks Held: ' .. C.r .. (cb and (C.text .. cb.n .. C.r .. C.dim .. ' / 1000' .. C.r)
        or (C.dim .. 'talk to the race clerk' .. C.r)))

    -- the race the clerk showed last: every entry with its stats, yours as "You";
    -- an opponent's stat is orange where it beats yours, green where yours is better
    rule()
    local cur = RACERS.current()
    local nfold = P.data.ui.next_folded
    local age = cur.field and math.floor((os.time() - (cur.field_t or 0)) / 60)
    section('Next race', (cur.field and (C.dim .. (cur.race or 'race') .. ', '
        .. (age < 1 and 'just now' or (age < 60 and (age .. 'm ago') or (math.floor(age / 60) .. 'h ago'))) .. C.r) or '')
        .. C.btn .. (nfold and ' [+]' or ' [-]') .. C.r)
    P.next_line = #lines
    if not nfold then
        if not cur.field then
            add(C.dim .. 'look at a race\'s entries with the race clerk' .. C.r)
        else
            local me = cur.mine or {}
            -- 1.34: column heads, like the Racing section's STR / END / DSC / RCP
            add(C.dim .. string.rep(' ', 19) .. 'STR  END  DSC  RCP  Orders' .. C.r)
            local mine_letter = {}
            for _, st in ipairs(STATS) do mine_letter[st] = RACERS.letter(me[st]) end
            for _, en in ipairs(cur.entries) do
                local i, nm = en.no, en.name
                local you = nm:lower() == name:lower()
                local r = you and me or RACERS.get(nm) or {}
                local cells = {}
                for _, st in ipairs(STATS) do
                    local l = RACERS.letter(r[st]) or '?'
                    local m = mine_letter[st]
                    local c = C.text
                    if not you and RANK_VALUE[l] and m and RANK_VALUE[m] then
                        c = RANK_VALUE[l] > RANK_VALUE[m] and C.warn or (RANK_VALUE[l] < RANK_VALUE[m] and C.good or C.text)
                    end
                    cells[#cells + 1] = c .. pad(l, 5) .. C.r
                end
                -- short orders and abilities, to keep the window narrow
                local ab = (r.abilities and r.abilities ~= 'None') and r.abilities:gsub('%s*[&,]%s*', '+') or ''
                local o = (r.orders or ''):lower()
                o = o:find('pace') and 'Pace' or (o:find('spurt') and 'Spurt' or (o:find('sprint') and 'Sprint' or ''))
                add(C.label .. pad(i, 2) .. C.r .. (you and C.title or C.text) .. pad(you and 'You' or nm, 17) .. C.r
                    .. table.concat(cells) .. C.dim .. pad(o, 8) .. C.r .. C.accent .. ab .. C.r)
            end
        end
    end

    rule()
    local done = 0
    for _, o in ipairs(OFFICIAL) do if rec.cleared[o[1]] then done = done + 1 end end
    -- the header is clicked to collapse / expand the list (//brain racing official)
    local folded = P.data.ui.official_folded
    section('Official races', C.text .. done .. '/' .. #OFFICIAL .. C.r .. C.btn .. (folded and ' [+]' or ' [-]') .. C.r)
    P.official_line = #lines
    for _, o in ipairs(folded and {} or OFFICIAL) do
        local ok = rec.cleared[o[1]]
        -- each column its own run (2+ spaces before it), so nui puts it on the digit grid;
        -- numbers right-aligned, so the fee's CB and the prize's gil line up row to row
        local fee = o[4]:match('^(%d+) CB$')
        fee = fee and (string.rep(' ', 2 - #fee) .. fee .. ' CB') or o[4]
        local gil, rest = o[5]:match('^(%d+)( gil)')
        local prize = gil and (string.rep(' ', 5 - #gil) .. gil .. rest) or o[5]:match('^[^,]+')
        add((ok and (C.good .. '[x]  ') or (C.dim .. '[ ]  ')) .. C.r
            .. (ok and C.dim or C.text) .. pad(o[1], 18) .. C.r
            .. C.label .. pad(o[2] == 1 and '1st' or (ordinal(o[2]) .. '+'), 6) .. C.r
            .. C.dim .. pad(fee, 7) .. prize .. C.r)
    end
    return table.concat(lines, '\n')
end

local function shown()
    if not P.data then return false end
    local m = P.data.ui.mode
    if m == 'on' then return true end
    if m == 'off' then return false end
    return in_circuit()
end

-- the Racers window's text: every saved racer, ranks coloured against yours
local function build_racers()
    local list = RACERS.all()
    local me = RACERS.current().mine or {}
    local lines = {}
    local function add(s) lines[#lines + 1] = s end
    -- eight to a page, [<] / [>] go round (like PREMAforge's RoE window)
    local per = 8
    local pages = math.max(1, math.ceil(#list / per))
    local pg = math.min(math.max(1, tonumber(P.data.ui.racers_page) or 1), pages)
    P.data.ui.racers_page = pg
    local info = #list .. ' saved' .. (pages > 1 and (', page ' .. pg .. '/' .. pages) or '')
    add(C.label .. 'RACERS' .. C.r .. C.dim .. pad('  ' .. info, 31) .. C.r
        .. (pages > 1 and (C.btn .. '[<]' .. C.r .. '  ' .. C.btn .. '[>]' .. C.r .. '  ') or string.rep(' ', 10))
        .. C.btn .. '[x]' .. C.r)
    if #list == 0 then
        add(C.dim .. 'none yet: page through a race\'s entries' .. C.r)
        add(C.dim .. 'with the race clerk' .. C.r)
    end
    local mine_letter = {}
    for _, st in ipairs(STATS) do mine_letter[st] = RACERS.letter(me[st]) end
    if #list > 0 then add(C.dim .. string.rep(' ', 17) .. 'STR  END  DSC  RCP  Orders' .. C.r) end
    for i = (pg - 1) * per + 1, math.min(#list, pg * per) do
        local r = list[i]
        local cells, plain = {}, 0
        for _, st in ipairs(STATS) do
            local l = RACERS.letter(r[st]) or '?'
            local m = mine_letter[st]
            local c = C.text
            if RANK_VALUE[l] and m and RANK_VALUE[m] then
                c = RANK_VALUE[l] > RANK_VALUE[m] and C.warn or (RANK_VALUE[l] < RANK_VALUE[m] and C.good or C.text)
            end
            cells[#cells + 1] = c .. pad(l, 5) .. C.r -- 1.33: each stat its own column
        end
        local ab = (r.abilities and r.abilities ~= 'None') and r.abilities:gsub('%s*[&,]%s*', '+') or ''
        local o = (r.orders or ''):lower()
        o = o:find('pace') and 'Pace' or (o:find('spurt') and 'Spurt' or (o:find('sprint') and 'Sprint' or ''))
        add(C.text .. pad(r.name or '?', 17) .. C.r .. table.concat(cells) .. C.dim .. pad(o, 8) .. C.r .. C.accent .. ab .. C.r)
    end
    -- a short last page keeps the window's size, so the buttons stay put
    if pages > 1 then
        for _ = #list - (pg - 1) * per + 1, per do add(' ') end
    end
    add(C.dim .. 'orange: better than yours, green: worse' .. C.r)
    return table.concat(lines, '\n')
end

local function refresh(force)
    if not P.ui then return end
    if P.rui then
        if shown() and P.data.ui.racers_open then
            local t = build_racers()
            if force or t ~= P.last_rtext then P.last_rtext = t; P.rui:text(t) end
            if P.data.ui.rx and P.rui_placed ~= P.char then P.rui:pos(P.data.ui.rx, P.data.ui.ry); P.rui_placed = P.char end
            P.rui:show()
        else
            P.rui:hide()
        end
    end
    if not shown() then P.ui:hide() return end
    local t = build()
    if force or t ~= P.last_text then
        P.last_text = t
        P.ui:text(t)
    end
    P.ui:show()
end

---------------------------------------------------------------------------
-- Every second: free runs (gil), the window
---------------------------------------------------------------------------
function G.tick()
    local now = os.clock()
    if now < P.next_tick then return end
    P.next_tick = now + 1
    local player = windower.ffxi.get_player()
    if not player then return end
    if player.name ~= P.char then load_char(player.name); G.adopt_old() end
    -- Free Run entry: gil down by exactly the next fee, at the Chocobo Circuit (or
    -- within 10 minutes of the clerk showing a Free Run). Past the fees BG-Wiki
    -- lists, any payment of at least the last one after a Free Run was shown.
    local items = windower.ffxi.get_items()
    local gil = items and items.gil
    if gil and P.gil and gil < P.gil then
        local cur = RACERS.current()
        local fr = freerun()
        local fee = next_fee(fr.count)
        local paid = P.gil - gil
        local shown_free = cur.race == 'Free Run' and os.time() - cur.t < 600
        -- past BG-Wiki's 10 fees (100 .. 2,000) the fee keeps rising, up to 100,000 gil,
        -- in steps BG-Wiki doesn't pin down: so any payment at the Circuit, while
        -- talking to the clerk, of at least the last fee (and at most 100,000) counts,
        -- and is kept as that run's fee (learned fees are checked the same way, in case
        -- one was off). Before 0.34 this needed the clerk's "Free Run" title, which
        -- doesn't come every time, so the count stopped at 10 (Valdimar, 2026-12-17).
        local fee_k, sure = fee_of(fr.count + 1)
        local known = sure and fee_k or nil
        local last = fr.count > 0 and (fee_of(fr.count)) or 0
        local beyond = not known and (in_circuit() or shown_free) and player.status == 4
            and paid >= last and paid <= 100000
        if (known and paid == known and (in_circuit() or shown_free)) or beyond then
            if not known then fr.fees[tostring(fr.count + 1)] = paid end
            fr.count = fr.count + 1
            save()
            -- 0.48: no chat line (Valdimar); the racing window's Free line shows the count and next fee
        end
    end
    P.gil = gil
    refresh()
end

---------------------------------------------------------------------------
-- Setup and commands
---------------------------------------------------------------------------
-- opts: chocobo() -> your chocobo's name, sync(list) -> the raising panel's race list,
-- races() -> that list now (to bring over the first time), say(msg)
function G.setup(opts)
    P.chocobo = opts.chocobo or P.chocobo
    P.sync = opts.sync or P.sync
    P.say = opts.say or P.say
    P.old_races = opts.races
    P.ui = NV.wrap(texts.new('', {
        pos = {x = 700, y = 200},
        bg = {visible = true, alpha = 210, red = 18, green = 20, blue = 28},
        text = {font = 'Consolas', size = 10, alpha = 255, red = 235, green = 232, blue = 222,
                stroke = {width = 1, alpha = 160, red = 0, green = 0, blue = 0}},
        flags = {draggable = true, bold = false, italic = false},
        padding = 8,
    }), 'text', {x = 700, y = 200})
    NV.group({view = 'race', main = true, anchored = true, block = P.ui, title = 'BirdBrain', in_events = true, on_moved = function(x, y)
        if P.data then P.data.ui.x, P.data.ui.y = x, y; save() end
    end, on_click = function(line) G.click(line) end,
    button_lines = function() return {P.head_line or -1, P.next_line or -1, P.official_line or -1} end})
    -- the Racers window: every racer saved at the Circuit, its own frame and spot
    P.rui = NV.wrap(texts.new('', {
        pos = {x = 300, y = 200},
        bg = {visible = true, alpha = 210, red = 18, green = 20, blue = 28},
        text = {font = 'Consolas', size = 10, alpha = 255, red = 235, green = 232, blue = 222,
                stroke = {width = 1, alpha = 160, red = 0, green = 0, blue = 0}},
        flags = {draggable = true, bold = false, italic = false},
        padding = 8,
    }), 'text', {x = 300, y = 200})
    NV.group({view = 'race', block = P.rui, title = 'Racers', in_events = true, on_moved = function(x, y)
        if P.data then P.data.ui.rx, P.data.ui.ry = x, y; save() end
    end, on_click = function(line, label)
        if line ~= 1 then return end
        if label == '[<]' then G.racers_page(-1) elseif label == '[>]' then G.racers_page(1)
        elseif label == '[x]' or not label then G.racers_window(false) end
    end,
    button_lines = function() return {1} end})
end

-- results the raising half already had (//brain race before 0.10) come over once
function G.adopt_old()
    if not P.data or not P.old_races then return end
    local rec = record()
    if #rec.results > 0 or rec.adopted then return end
    local old = P.old_races() or {}
    for _, r in ipairs(old) do
        rec.results[#rec.results + 1] = {date = r.date, place = r.place ~= 0 and r.place or nil, how = 'manual'}
    end
    rec.adopted = true
    if #old > 0 then save() end
end

-- text overlay: save where it was dragged
local function fold(v)
    if v == nil then v = not P.data.ui.official_folded end
    P.data.ui.official_folded = v
    save()
    P.last_text = nil
    refresh(true)
end

-- a click on a line of the window (nui: from nui_view; text overlay: below)
local function fold_next(v)
    if v == nil then v = not P.data.ui.next_folded end
    P.data.ui.next_folded = v
    save()
    P.last_text = nil
    refresh(true)
end

local function click(line)
    if not P.data then return end
    if line == P.official_line then fold() elseif line == P.next_line then fold_next()
    elseif line == P.head_line then G.racers_window() end
end
G.click = click

-- Chocobucks: when the race clerk's main menu opens (Jazgeh at the Bastok branch:
-- menu 458), the game asks for it (outgoing 0x05B) and the answer (incoming
-- 0x05C) starts with your chocobuck balance, a 16-bit number. Valdimar's log
-- 2026-12-13: 05 00 ... with 5 chocobucks. Other branches' clerks have other
-- menu numbers, not seen yet (CLERK_MENUS).
local CLERK_MENUS = {[458] = 'Bastok'}
windower.register_event('outgoing chunk', function(id, data)
    if id ~= 0x05B then return end
    local ok, p = pcall(packets.parse, 'outgoing', data)
    if ok and p and CLERK_MENUS[p['Menu ID']] then P.clerk_t = os.clock(); P.clerk_branch = CLERK_MENUS[p['Menu ID']] end
end)
windower.register_event('incoming chunk', function(id, data)
    if id ~= 0x05C or not P.clerk_t or os.clock() - P.clerk_t > 3 or not P.data or #data < 6 then return end
    P.clerk_t = nil
    local n = data:byte(5) + data:byte(6) * 256
    if n > 1000 then return end -- chocobucks are capped at 1000: not a balance
    -- 1.32 (Valdimar): picking a Free Run in the clerk's menu showed 0 for a moment, then the
    -- real balance again: that answer isn't the balance. A 0 never replaces a count you hold
    -- (chocobucks are spent at the exchange NPC, not the clerk, so dropping to exactly 0 is
    -- rare; the next real reading after spending still updates it).
    local held = P.data.chocobucks
    if n == 0 and held and (held.n or 0) > 0 then return end
    local cb = P.data.chocobucks
    if not cb or cb.n ~= n or cb.date ~= today() then
        P.data.chocobucks = {n = n, date = today(), time = os.date('%H:%M'), branch = P.clerk_branch}
        save()
        P.last_text = nil
    else
        cb.time = os.date('%H:%M')
        cb.branch = P.clerk_branch or cb.branch
        P.last_text = nil
    end
end)

-- text overlay: a click (it didn't move) folds the list; a drag saves where it went
windower.register_event('mouse', function(type, mx, my)
    if not P.ui or not P.data or NV.active() then return end
    if type == 1 then
        P.press = {P.ui:pos()}
        P.press_mouse = {mx, my}
    elseif type == 2 then
        local x, y = P.ui:pos()
        if not x then return end
        if P.press and P.press[1] == x and P.press[2] == y and P.ui:visible() then
            local w, h = P.ui:extents()
            local n = select(2, (P.last_text or ''):gsub('\n', '')) + 1
            local mx0, my0 = P.press_mouse[1], P.press_mouse[2]
            if w and h and n > 0 and mx0 >= x and mx0 <= x + w and my0 >= y and my0 <= y + h then
                click(math.floor((my0 - y - 8) / ((h - 16) / n)) + 1)
            end
        elseif x ~= P.data.ui.x or y ~= P.data.ui.y then
            P.data.ui.x, P.data.ui.y = x, y
            save()
        end
        P.press = nil
    end
end)
windower.register_event('zone change', function() P.last_text = nil end)

local function usage(s) P.say('usage: ' .. s) end

-- //brain racing [on|off|auto | official [on|off]]
function G.window(a)
    if not P.data then return end
    local v = (a[1] or ''):lower()
    if v == 'next' then
        local w = (a[2] or ''):lower()
        fold_next(w == 'off' and true or (w == 'on' and false or nil))
        P.say('next race list ' .. (P.data.ui.next_folded and 'folded' or 'shown') .. '.')
        return
    elseif v == 'official' or v == 'races' then
        local w = (a[2] or ''):lower()
        -- on = the list shown, off = folded
        fold(w == 'off' and true or (w == 'on' and false or nil))
        P.say('official races list ' .. (P.data.ui.official_folded and 'folded' or 'shown') .. '.')
        return
    elseif v == 'on' or v == 'off' or v == 'auto' then
        P.data.ui.mode = v
        save()
        P.say('racing window: ' .. (v == 'auto' and 'at the Chocobo Circuit' or v) .. '.')
    elseif v == '' then
        P.data.ui.mode = shown() and 'off' or 'on'
        save()
        P.say('racing window ' .. P.data.ui.mode .. ' (//brain racing auto: only at the Chocobo Circuit).')
    else
        return usage('//brain racing [on|off|auto] | //brain racing next|official [on|off]')
    end
    refresh(true)
end

-- A race named in a command: "free", "free1" (today's 1st Free Run), or an
-- official race by its name or a short form: "novice2" / "novice ii",
-- "intl1", "challenge2", "cra", "dueler", "dream". Returns name, run.
local ROMAN = {i = '1', ii = '2', iii = '3'}
local function race_key(s)
    s = s:lower():gsub("[%s'%-]", '')
    s = s:gsub('international', 'intl'):gsub('race$', '')
    return (s:gsub('(%a-)(i+)$', function(w, r) return ROMAN[r] and (w .. ROMAN[r]) or (w .. r) end))
end
local function resolve_race(words)
    local w = words:lower():gsub('%s+', '')
    local n = w:match('^free%a*(%d*)$')
    if n then return 'Free Run', tonumber(n) end
    local k = race_key(words)
    local hit
    for _, o in ipairs(OFFICIAL) do
        local ok = race_key(o[1])
        if ok == k then return o[1] end
        if not hit and ok:sub(1, #k) == k then hit = o[1] end
    end
    return hit
end

-- //brain race [<race>] <place>[/<of>] | place <n> [of <m>] | win | history [chocobo] | undo | clear confirm
function G.race(a)
    if not P.data then return end
    local sub = (a[1] or 'history'):lower()
    if sub == 'win' then
        add_result(1, nil, 'manual')
    elseif sub == 'place' or sub:match('^%d') or (#a >= 2 and table.concat(a, ' '):match('%d')) then
        -- [place] [<race words>] <place>[/<of> | of <of> | <of>]
        --   4/8 | place 4 of 8 | free1 4/8 | novice ii 1/8 | cra classic 1 of 8
        -- the place is at the end (4/8, 4 of 8, 4 8, 4); the race is what comes before it,
        -- so a number in a race's name (novice 2) stays part of the name
        local t = {}
        for i = (sub == 'place') and 2 or 1, #a do t[#t + 1] = a[i] end
        local nums, k = {}, #t
        local p1, p2 = (t[k] or ''):match('^(%d+)/(%d+)$')
        if p1 then
            nums = {tonumber(p1), tonumber(p2)}; k = k - 1
        elseif tonumber(t[k]) and (t[k - 1] or ''):lower() == 'of' and tonumber(t[k - 2]) then
            nums = {tonumber(t[k - 2]), tonumber(t[k])}; k = k - 3
        elseif tonumber(t[k]) and tonumber(t[k - 1]) and k == 2 then
            nums = {tonumber(t[k - 1]), tonumber(t[k])}; k = k - 2
        elseif tonumber(t[k]) then
            nums = {tonumber(t[k])}; k = k - 1
        end
        local words = {}
        for i = 1, k do words[#words + 1] = t[i] end
        local p, of = nums[1], nums[2]
        if not p or p < 1 or p > 8 then
            return usage('//brain race [<race>] <place>/<of>   (//brain race 4/8, //brain race free1 4/8, //brain race novice2 1/8)')
        end
        local race, run
        if #words > 0 then
            race, run = resolve_race(table.concat(words, ' '))
            if not race then
                return P.say('no race called "' .. table.concat(words, ' ') .. '". Use free / free1, or an official race: '
                    .. 'novice1-3, challenge1-2, intl1-2, cra, dueler, survival, deadly, mystery, lethal, dream.')
            end
        end
        add_result(p, of, 'manual', race, run)
    elseif sub == 'record' or sub == 'stats' then
        -- //brain race record [chocobo]: totals, by race
        local want = table.concat(a, ' ', 2)
        local name = chocobo_name()
        if want ~= '' then
            name = nil
            for k in pairs(P.data.chocobos) do if k:lower():find(want:lower(), 1, true) then name = k end end
        end
        local rec = name and P.data.chocobos[name]
        local res_ = rec and rec.results or {}
        if #res_ == 0 then return P.say('no races recorded for ' .. (name or want) .. '.') end
        local places, sum, counted, by = {0, 0, 0, 0}, 0, 0, {}
        for _, r in ipairs(res_) do
            local p = r.place or 0
            if p >= 1 and p <= 3 then places[p] = places[p] + 1 else places[4] = places[4] + 1 end
            if p >= 1 then sum, counted = sum + p, counted + 1 end
            local k = r.race or 'unknown race'
            by[k] = by[k] or {n = 0, wins = 0, sum = 0, c = 0, best = nil}
            local b = by[k]
            b.n = b.n + 1
            if p == 1 then b.wins = b.wins + 1 end
            if p >= 1 then
                b.sum, b.c = b.sum + p, b.c + 1
                if not b.best or p < b.best then b.best = p end
            end
        end
        P.say(('%s: %d race%s: 1st %d, 2nd %d, 3rd %d, other %d. Wins %d%%%s.'):format(name, #res_, #res_ == 1 and '' or 's',
            places[1], places[2], places[3], places[4], math.floor(places[1] * 100 / #res_ + 0.5),
            counted > 0 and (', average place ' .. string.format('%.1f', sum / counted)) or ''))
        local keys = {}
        for k in pairs(by) do keys[#keys + 1] = k end
        table.sort(keys)
        for _, k in ipairs(keys) do
            local b = by[k]
            windower.add_to_chat(207, ('   %-18s %3d run%s  %d win%s  best %-4s avg %s'):format(k, b.n, b.n == 1 and ' ' or 's',
                b.wins, b.wins == 1 and ' ' or 's', ordinal(b.best), b.c > 0 and string.format('%.1f', b.sum / b.c) or '?'))
        end
        local rc = rec.cleared or {}
        local done = 0
        for _, o in ipairs(OFFICIAL) do if rc[o[1]] then done = done + 1 end end
        windower.add_to_chat(207, ('   Official races cleared: %d/%d'):format(done, #OFFICIAL))
    elseif sub == 'undo' then
        local rec, name = record()
        local r = table.remove(rec.results)
        if not r then P.say('no races recorded for ' .. name .. '.') return end
        save(); sync(); P.last_text = nil
        P.say(('removed %s\'s last race (%s, %s).'):format(name, r.date or '?', ordinal(r.place)))
    elseif sub == 'clear' then
        local rec, name = record()
        if (a[2] or ''):lower() ~= 'confirm' then
            return P.say('this clears all of ' .. name .. '\'s race results. //brain race clear confirm to do it.')
        end
        rec.results, rec.cleared = {}, {}
        save(); sync(); P.last_text = nil
        P.say(name .. '\'s race results cleared.')
    elseif sub == 'history' or sub == 'list' then
        local want = table.concat(a, ' ', 2)
        local name = want ~= '' and nil or chocobo_name()
        if want ~= '' then
            for k in pairs(P.data.chocobos) do if k:lower():find(want:lower(), 1, true) then name = k end end
        end
        local rec = name and P.data.chocobos[name]
        if not rec or #(rec.results or {}) == 0 then
            local names = {}
            for k in pairs(P.data.chocobos) do names[#names + 1] = k end
            return P.say('no races recorded for ' .. (name or want) .. '.'
                .. (#names > 0 and (' Chocobos with races: ' .. table.concat(names, ', ') .. '.') or ''))
        end
        P.say(name .. ': ' .. #rec.results .. ' races. Last 15:')
        for i = math.max(1, #rec.results - 14), #rec.results do
            local r = rec.results[i]
            windower.add_to_chat(207, ('   %s  %-18s %-6s %-8s %s'):format(r.date or '?', (r.race or '?') .. (r.run and (' ' .. r.run) or ''),
                ordinal(r.place) .. (r.of and ('/' .. r.of) or ''), r.weather or '', r.field and ('vs ' .. r.field) or ''))
        end
    else
        usage('//brain race [<race>] <place>/<of> | win | record [chocobo] | history [chocobo] | undo | clear confirm')
    end
end

-- //brain racers: open / close the Racers window (v: true open, false close, nil toggle)
function G.racers_window(v)
    if not P.data then return end
    if v == nil then v = not P.data.ui.racers_open end
    P.data.ui.racers_open = v or nil
    save()
    P.last_text, P.last_rtext = nil, nil
    refresh(true)
end

-- the Racers window's page: step (+1 / -1, going round) or a page number (abs)
function G.racers_page(step, abs)
    if not P.data then return end
    local pages = math.max(1, math.ceil(#RACERS.all() / 8))
    local pg = abs or ((tonumber(P.data.ui.racers_page) or 1) + step)
    if pg > pages then pg = 1 elseif pg < 1 then pg = pages end
    P.data.ui.racers_page = pg
    P.data.ui.racers_open = true
    save()
    P.last_rtext = nil
    refresh(true)
end

-- //brain freerun [n]
function G.freerun(a)
    if not P.data then return end
    local fr = freerun()
    local n = tonumber(a[1])
    if n and n >= 0 then fr.count = math.floor(n); save(); P.last_text = nil end
    local fee = next_fee(fr.count)
    P.say(('Free Runs today: %d. Next entry: %s. Resets in %s (Japan midnight).'):format(fr.count,
        fee and (fee .. ' gil') or 'not known yet', reset_text()))
end

-- The Chocobuck Exchange (BG-Wiki, Category:Chocobo_Racing, 2026-12-16). Bucks are
-- spent only at the branch that earned them; 1000 at most. Buying 5 at once of a
-- 1-3 buck item gives 1 more free.
local SHOP = {
    {1,   'Sharug or Azouph Greens, Vomp or Zegham Carrot, Tokopekko or Garidav Wildgrass (each)'},
    {3,   'Vegetable, Herb, Carrot or Worm Paste; Cupid, Parasite or Gregarious Worm (each)'},
    {10,  'any of the 1-buck items x12'},
    {30,  'any of the 3-buck items x12'},
    {40,  'Chocolixir, Celerity Salad'},
    {50,  'Hi-Chocolixir, Tornado Salad'},
    {75,  'Chocobo Dye (Yellow, Black, Blue, Red, Green)'},
    {80,  'Race Chocobo Training Token'},
    {90,  'Race Chocobo Training Token: STR, END, DSC or RCP (top two teams only)'},
    {100, 'Chocobo Training Token: STR, END, DSC or RCP, Retired (top team only)'},
    {150, 'Racing Silks (Black, Blue, Green, Orange, Purple, Red, Sky Blue, White)'},
    {500, 'Chocobo Chair'},
}
local EXCHANGE = {Bastok = 'Gavoroi (Bastok Mines)', ["San d'Oria"] = "Palabelle (Southern San d'Oria)",
    Windurst = 'Toppi-Meppi (Windurst Woods)'}

-- //brain bucks: the balance and what it buys
function G.bucks(a)
    if not P.data then return end
    local cb = P.data.chocobucks
    local n = cb and cb.n
    local where = cb and cb.branch and EXCHANGE[cb.branch]
    P.say(n and ('Chocobucks: %d / 1000 (seen %s)%s.'):format(n, cb.date == today() and cb.time or cb.date,
        where and (', spend them at ' .. where) or '') or 'Chocobucks: not seen yet (talk to the race clerk).')
    if not where then
        P.say('  Exchange: Gavoroi (Bastok Mines), Palabelle (Southern San d\'Oria), Toppi-Meppi (Windurst Woods); only at the branch that earned them.')
    end
    for _, it in ipairs(SHOP) do
        local ok = n and n >= it[1]
        windower.add_to_chat(ok and 158 or 160, ('  %s %4d  %s'):format(ok and '*' or ' ', it[1], it[2]))
    end
    P.say('  * = you can buy it now. 5 of a 1-3 buck item at once gives 1 more free; x12 for 10 is the best deal on greens and carrots.')
end

-- //brain cleared <race> [off]
function G.cleared(a)
    if not P.data then return end
    local off = (a[#a] or ''):lower() == 'off'
    local want = table.concat(a, ' ', 1, off and #a - 1 or #a):lower()
    if want == '' then return usage('//brain cleared <race> [off]   (e.g. //brain cleared novice ii)') end
    local hit
    for _, o in ipairs(OFFICIAL) do
        if o[1]:lower() == want then hit = o break end
        if o[1]:lower():find(want, 1, true) == 1 and not hit then hit = o end
    end
    if not hit then return P.say('no official race called "' .. want .. '".') end
    local rec, name = record()
    rec.cleared[hit[1]] = (not off) and today() or nil
    save(); P.last_text = nil
    P.say(hit[1] .. (off and ' marked not cleared' or ' marked cleared') .. ' for ' .. name .. '.')
end

return G
