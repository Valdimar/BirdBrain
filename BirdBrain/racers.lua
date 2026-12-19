--[[
BirdBrain: the chocobo racer database, and racer cards in chat.

At the Chocobo Circuit the race clerk prints a card for every chocobo in a
race:

    Entry No. 3 ~ InvincibleLeg ~        (your own: "~ Name ~" then "Owner: You")
    Affiliation: Bastok
    Gender: Female
    Orders: Keep pace
    Strength: First-class
    Endurance: Impressive
    Discernment: Average
    Receptivity: Average
    Weather:
        Prefers: Clear days
        Dislikes: None
    Abilities: Gallop & Canter

The raising half reads "Strength: ..." lines as your chocobo's stats. Here the
lines are sorted by card: RACERS.line() says whether a line belongs to your
chocobo's card ('mine'), another chocobo's ('other'), or no card (nil), and
the raising half only takes stats from 'mine' or nil. Every other chocobo's
card is saved to data/raising/racers.lua (shared by all your characters).

A card starts at its header line, or at "Owner:" / "Affiliation:" when the
header wasn't recognised. It's yours when its name is your chocobo's or its
owner is you. It ends at the next card, or 10 seconds after its last line.
]]

local R = {}

local CARD_FIELDS = {
    owner = true, affiliation = true, gender = true, orders = true,
    strength = true, endurance = true, discernment = true, receptivity = true,
    prefers = true, dislikes = true, abilities = true,
}
local STATS = {'strength', 'endurance', 'discernment', 'receptivity'}
local CARD_TIMEOUT = 10

local P = {
    path = nil, db = {}, rank = function() return nil end, say = print,
    card = nil,      -- the card being read
    race = nil,      -- the last race title seen ("Free Run")
    race_t = 0,
    field = {},      -- that race's entries, by entry number (yours included)
    field_t = 0,
    seen = {},       -- when each entry number's card was last seen
    burst = 0,       -- when this run of cards started (cards less than 15 s apart)
}

---------------------------------------------------------------------------
-- The file: return { ['name in lower case'] = {...}, ... }
---------------------------------------------------------------------------
local function quote(s) return string.format('%q', tostring(s)) end

local function save()
    if not P.path then return end
    local keys = {}
    for k in pairs(P.db) do keys[#keys + 1] = k end
    table.sort(keys)
    local out = {'-- BirdBrain chocobo racer database (racer cards seen at the Chocobo Circuit)', 'return {'}
    for _, k in ipairs(keys) do
        local r = P.db[k]
        local fields = {}
        local names = {}
        for f in pairs(r) do names[#names + 1] = f end
        table.sort(names)
        for _, f in ipairs(names) do
            local v = r[f]
            fields[#fields + 1] = f .. ' = ' .. (type(v) == 'number' and tostring(v) or quote(v))
        end
        out[#out + 1] = '    [' .. quote(k) .. '] = {' .. table.concat(fields, ', ') .. '},'
    end
    out[#out + 1] = '}'
    local f = io.open(P.path, 'w')
    if f then f:write(table.concat(out, '\n') .. '\n'); f:close() end
end

local function load()
    local fn = P.path and loadfile(P.path)
    local ok, t = false, nil
    if fn then ok, t = pcall(fn) end
    P.db = (ok and type(t) == 'table') and t or {}
end

-- opts: path (file), rank(word) -> letter or nil, say(msg)
function R.setup(opts)
    P.path = opts.path
    P.rank = opts.rank or P.rank
    P.say = opts.say or P.say
    load()
end

---------------------------------------------------------------------------
-- Cards
---------------------------------------------------------------------------
local function trim(s) return (s:gsub('^%s+', ''):gsub('%s+$', '')) end

-- a finished card goes into the database (not your own, and only with stats)
local function finish()
    local c = P.card
    P.card = nil
    if c and c.mine then
        -- your own card: not saved, but kept for the racing window's next race
        P.mine = {}
        for k, v in pairs(c.fields) do P.mine[k] = v end
        return
    end
    if not c or not c.name then return end
    local f = c.fields
    if not (f.strength or f.endurance or f.discernment or f.receptivity) then return end
    local key = c.name:lower()
    local r = P.db[key]
    local date = os.date('%Y-%m-%d')
    local new = r == nil
    r = r or {name = c.name, seen = 0, first = date}
    local changed = {}
    for k, v in pairs(f) do
        if k ~= 'owner' then
            if not new and r[k] and r[k] ~= v then changed[#changed + 1] = k .. ' ' .. r[k] .. ' -> ' .. v end
            r[k] = v
        end
    end
    r.seen = (r.seen or 0) + 1
    r.last = date
    if P.race and os.time() - P.race_t < 600 then r.race = P.race end
    P.db[key] = r
    save()
    if #changed > 0 then P.say('racer ' .. c.name .. ' changed: ' .. table.concat(changed, ', ') .. '.') end
    return new
end

local function new_card(name, my_name)
    finish()
    P.card = {name = name, fields = {}, t = os.time(),
              mine = (name and my_name and name:lower() == my_name:lower()) or false}
end

-- One line of a message (cleaned). 'mine' when it's part of your chocobo's
-- card, 'other' for another chocobo's, nil otherwise.
local function one_line(clean, my_name, my_char)
    if P.card and os.time() - P.card.t > CARD_TIMEOUT then finish() end
    -- two-byte Shift-JIS symbols (the card's wave dashes, the race title's
    -- stars) become one '~' each
    local s = trim((clean or ''):gsub('[\129-\159\224-\252].', '~'))
    if s == '' then return nil end

    -- "Entry No. 3 ~ InvincibleLeg ~" / "~ TonnerreBeak ~"
    local no, ename = s:match('^Entry No%.%s*(%d+)%s*~+%s*(%S+)%s*~+$')
    if no then
        -- the entries are kept by number, so paging back and forth through them keeps
        -- them all; a different chocobo at a number means another lineup: start over
        no = tonumber(no)
        local now = os.time()
        if now - P.field_t > 15 then P.burst = now end
        if now - P.field_t > 1800 then P.field, P.seen = {}, {} end
        if P.field[no] and P.field[no] ~= ename then
            -- another lineup: keep only the cards of this run (the new race's first ones)
            for k, t in pairs(P.seen) do
                if t < P.burst then P.field[k], P.seen[k] = nil, nil end
            end
        end
        P.field[no], P.seen[no], P.field_t = ename, now, now
    end
    local name = ename or s:match('^~+%s*(%a[%w]*)%s*~+$')
    if name then
        new_card(name, my_name)
        return P.card.mine and 'mine' or 'other'
    end
    -- "~Free Run~": a race title (more than one word, so not a card)
    local title = s:match('^~+%s*(.-)%s*~+$')
    if title and title:find(' ') and not title:find('%(No%.') then
        P.race, P.race_t = title, os.time()
        return nil
    end

    local key, value = s:match('^(%a+)%s*:%s*(.-)$')
    key = key and key:lower()
    if not key or not CARD_FIELDS[key] then return nil end
    -- a card whose header wasn't recognised starts at Owner / Affiliation
    if (key == 'owner' and (not P.card or P.card.fields.owner or P.card.fields.affiliation))
        or (key == 'affiliation' and (not P.card or P.card.fields.affiliation)) then
        new_card(nil, my_name)
    end
    if not P.card then return nil end
    P.card.t = os.time()
    value = trim(value)
    if key == 'owner' and my_char and value:lower() == my_char:lower() then P.card.mine = true end
    P.card.fields[key] = value
    local whose = P.card.mine and 'mine' or 'other'
    -- "Abilities:" is a card's last line: save it now, not when the next card starts
    -- (0.7-0.18 waited, so the last racer of a race stayed unsaved)
    if key == 'abilities' then finish() end
    return whose
end

-- One chat message, as the game sent it. The clerk sends a card as a few
-- messages of several lines each (byte 7 or a newline between lines: "Entry No.
-- 2 ~ Musashi ~", "Affiliation: ...", ... then "Strength: ...", ...), so each
-- line is read on its own. 'other' if any line is another chocobo's card,
-- else 'mine' if any is yours, else nil.
function R.line(raw, my_name, my_char)
    local result = nil
    for seg in (tostring(raw or '') .. '\n'):gmatch('([^\7\n\r]*)[\7\n\r]') do
        local c = seg:gsub('\30.', ''):gsub('\31.', ''):gsub('\127.', ''):gsub('[%z\1-\31]', ' ')
        local r = one_line(c, my_name, my_char)
        if r == 'other' then result = 'other'
        elseif r == 'mine' and result == nil then result = 'mine' end
    end
    return result
end

-- unload: keep a card that was still being read
function R.flush() finish() end

-- the race the clerk showed last: title, entries (names in entry order), when
function R.current()
    local field, entries = {}, {}
    for i = 1, 8 do
        if P.field[i] then
            field[#field + 1] = P.field[i]
            entries[#entries + 1] = {no = i, name = P.field[i]}
        end
    end
    return {race = P.race, field = #field > 0 and field or nil, entries = entries,
            t = math.max(P.race_t, P.field_t), field_t = P.field_t, mine = P.mine}
end

-- a racer, by name (any case): what's saved, with the card being read on top
function R.get(name)
    if not name then return nil end
    local r = P.db[name:lower()]
    local c = P.card
    if c and c.name and c.name:lower() == name:lower() and not c.mine then
        local m = {}
        for k, v in pairs(r or {}) do m[k] = v end
        for k, v in pairs(c.fields) do m[k] = v end
        return m
    end
    return r
end

-- the rank letter for a stat word ("Impressive" -> "A")
-- //brain racers export: every saved racer to data/export/racers_<date>.csv
-- (ranks as words and letters, so a spreadsheet can sort by either). Returns the path.
function R.export()
    local dir = windower.addon_path .. 'data/export/'
    if not windower.dir_exists(dir) then windower.create_dir(dir) end
    local name = 'racers_' .. os.date('%Y%m%d_%H%M%S') .. '.csv'
    local f = io.open(dir .. name, 'w')
    if not f then return nil end
    local function q(v)
        v = tostring(v == nil and '' or v)
        if v:find('[,"\n]') then v = '"' .. v:gsub('"', '""') .. '"' end
        return v
    end
    f:write('Name,Affiliation,Gender,Orders,STR,END,DSC,RCP,STR rank,END rank,DSC rank,RCP rank,'
        .. 'Prefers,Dislikes,Abilities\n')
    local n = 0
    for _, r in ipairs(R.all()) do
        local row = {r.name, r.affiliation, r.gender, r.orders,
            R.letter(r.strength) or '', R.letter(r.endurance) or '', R.letter(r.discernment) or '', R.letter(r.receptivity) or '',
            r.strength, r.endurance, r.discernment, r.receptivity,
            r.prefers, r.dislikes, r.abilities}
        for i = 1, 15 do row[i] = q(row[i]) end
        f:write(table.concat(row, ',', 1, 15) .. '\n')
        n = n + 1
    end
    f:close()
    return 'data/export/' .. name, n
end

-- every saved racer, most recently seen first (the Racers window)
function R.all()
    local out = {}
    for _, r in pairs(P.db) do out[#out + 1] = r end
    table.sort(out, function(a, b)
        if (a.last or '') ~= (b.last or '') then return (a.last or '') > (b.last or '') end
        return (a.name or '') < (b.name or '')
    end)
    return out
end

function R.letter(word) return word and P.rank(word:lower()) or nil end

---------------------------------------------------------------------------
-- //brain racers [name]
---------------------------------------------------------------------------
local function letters(r)
    local t = {}
    for _, st in ipairs(STATS) do t[#t + 1] = r[st] and (P.rank(r[st]:lower()) or '?') or '-' end
    return table.concat(t, '/')
end

function R.command(args, chat)
    local q = table.concat(args, ' '):lower()
    local keys = {}
    for k in pairs(P.db) do
        if q == '' or k:find(q, 1, true) then keys[#keys + 1] = k end
    end
    table.sort(keys)
    local total = 0
    for _ in pairs(P.db) do total = total + 1 end
    if total == 0 then
        P.say('no racers saved yet. Look at a race\'s entries at the Chocobo Circuit and each racer\'s card is saved.')
        return
    end
    if #keys == 0 then P.say('no racer matches "' .. q .. '" (' .. total .. ' saved).') return end
    if #keys == 1 or (q ~= '' and #keys <= 3) then
        for _, k in ipairs(keys) do
            local r = P.db[k]
            P.say(r.name .. ': ' .. (r.gender or '?') .. ', ' .. (r.affiliation or '?') .. ', orders ' .. (r.orders or '?')
                .. (r.race and (', seen in ' .. r.race) or '') .. ' (seen ' .. (r.seen or 1) .. 'x, last ' .. (r.last or '?') .. ')')
            for _, st in ipairs(STATS) do
                chat(('   %-12s %s%s'):format(st:sub(1, 1):upper() .. st:sub(2), r[st] or '?',
                    r[st] and P.rank(r[st]:lower()) and (' | ' .. P.rank(r[st]:lower())) or ''))
            end
            chat('   Weather      prefers ' .. (r.prefers or '?') .. ', dislikes ' .. (r.dislikes or '?'))
            chat('   Abilities    ' .. (r.abilities or '?'))
        end
        return
    end
    P.say(('racers%s: %d of %d (STR/END/DSC/RCP). //brain racers <name> for one.'):format(
        q ~= '' and (' matching "' .. q .. '"') or '', #keys, total))
    for _, k in ipairs(keys) do
        local r = P.db[k]
        chat(('   %-16s %-11s %-12s %s'):format(r.name, letters(r), r.orders or '?',
            (r.abilities and r.abilities ~= 'None') and r.abilities or ''))
    end
end

return R
