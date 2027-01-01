-- BirdUp: digging gear. You enter the pieces you own (//brain gear <slot> <item>);
-- when auto-dig starts BirdUp puts them on, and when it stops it puts your
-- normal gear back. With GearSwap it locks those slots while digging
-- (gs disable) so GearSwap can't swap them back, then unlocks them and asks
-- GearSwap to put your set back on (gs enable + the restore command).
-- ctx gives: log(msg), settings() (this character's settings), save(),
-- res (Windower resources), dbg(kind, msg).

return function(ctx)
    local G = {}

    -- slot names for /equip, plus the other spellings people use
    local SLOT_ALIASES = {
        main = 'main', sub = 'sub', range = 'range', ranged = 'range', ammo = 'ammo',
        head = 'head', neck = 'neck', body = 'body', hands = 'hands', back = 'back',
        waist = 'waist', legs = 'legs', feet = 'feet',
        ear1 = 'ear1', lear = 'ear1', left_ear = 'ear1', ear = 'ear1',
        ear2 = 'ear2', rear = 'ear2', right_ear = 'ear2',
        ring1 = 'ring1', lring = 'ring1', left_ring = 'ring1', ring = 'ring1',
        ring2 = 'ring2', rring = 'ring2', right_ring = 'ring2',
    }
    -- in this order on screen and when equipping
    local SLOT_ORDER = {'main', 'sub', 'range', 'ammo', 'head', 'neck', 'ear1', 'ear2',
                        'body', 'hands', 'ring1', 'ring2', 'back', 'waist', 'legs', 'feet'}
    -- the field of get_items('equipment') for each /equip slot
    local EQ_KEY = {ear1 = 'left_ear', ear2 = 'right_ear', ring1 = 'left_ring', ring2 = 'right_ring'}
    -- bags you can equip from
    local BAGS = {'inventory', 'wardrobe', 'wardrobe2', 'wardrobe3', 'wardrobe4',
                  'wardrobe5', 'wardrobe6', 'wardrobe7', 'wardrobe8'}
    local BAG_LABEL = {inventory = 'inventory', wardrobe = 'wardrobe'}
    -- 1.29: bag ids and equipment slot ids for the equip packet (0x050), as GearSwap sends
    -- it. /equip by name didn't reach Valdimar's Chocobo Rope in wardrobe 5.
    local BAG_ID = {inventory = 0, wardrobe = 8, wardrobe2 = 10, wardrobe3 = 11, wardrobe4 = 12,
                    wardrobe5 = 13, wardrobe6 = 14, wardrobe7 = 15, wardrobe8 = 16}
    local SLOT_ID = {main = 0, sub = 1, range = 2, ammo = 3, head = 4, body = 5, hands = 6, legs = 7,
                     feet = 8, neck = 9, waist = 10, ear1 = 11, ear2 = 12, ring1 = 13, ring2 = 14, back = 15}
    local packets_ok, packets = pcall(require, 'packets')
    -- put item (bag id, index) in a slot; index 0 takes the slot off. false if no packets lib.
    local function equip_packet(slot, bag_id, index)
        if not packets_ok or not SLOT_ID[slot] then return false end
        packets.inject(packets.new('outgoing', 0x050, {
            ['Item Index'] = index or 0, ['Equip Slot'] = SLOT_ID[slot], ['Bag'] = bag_id or 0}))
        return true
    end

    -- known digging gear, for //brain gear list (from BG-Wiki)
    G.KNOWN = {
        {'body', 'Blue Race Silks', 'half of your digs are "with ease" and don\'t count toward the daily limit'},
        {'body', 'Red Race Silks', '+10 minutes riding time on your own chocobo'},
        {'waist', 'Chocobo Rope', 'faster Wing Skill-ups'},
        {'head', 'Egg Helm', 'adds egg-themed items to what you can dig'},
    }

    local id_cache = {} -- lowercased name -> item id
    local saved = nil   -- what you were wearing before (when not using GearSwap)
    G.worn = false      -- dig gear put on by BirdUp and not taken off yet

    -- this character's gear list, as {slot = item name}
    function G.parse()
        local t = {}
        for slot, name in (ctx.settings().dig_gear or ''):gmatch('(%w+)=([^|]+)') do t[slot] = name end
        return t
    end
    local function store(t)
        local parts = {}
        for _, slot in ipairs(SLOT_ORDER) do
            if t[slot] then parts[#parts + 1] = slot .. '=' .. t[slot] end
        end
        ctx.settings().dig_gear = table.concat(parts, '|')
        ctx.save()
    end
    -- slots with gear set, in order
    local function slots_set(t)
        local list = {}
        for _, slot in ipairs(SLOT_ORDER) do if t[slot] then list[#list + 1] = slot end end
        return list
    end
    function G.any() return #slots_set(G.parse()) > 0 end

    -- find an item by its short or long name, any case: id and short name
    local function find_item(name)
        local q = name:lower()
        if id_cache[q] then return id_cache[q], ctx.res.items[id_cache[q]].en end
        for id, it in pairs(ctx.res.items) do
            if type(it) == 'table' and ((it.en and it.en:lower() == q) or (it.enl and it.enl:lower() == q)) then
                id_cache[q], id_cache[it.en:lower()] = id, id
                return id, it.en
            end
        end
    end

    -- where you keep an item you could put on: 'wardrobe 2', 'inventory', or nil;
    -- then its bag id and index (for the equip packet)
    local function where(id)
        local items = windower.ffxi.get_items()
        if not items then return nil end
        for _, bag in ipairs(BAGS) do
            local b = items[bag]
            if b and b.max and b.max > 0 then
                for i = 1, b.max do
                    local e = b[i]
                    if e and e.id == id then
                        return BAG_LABEL[bag] or ('wardrobe ' .. bag:match('%d+')), BAG_ID[bag], i
                    end
                end
            end
        end
    end

    -- name of what's in an equipment slot now ('' when empty)
    -- what's in a slot now as bag id and index (0, 0 when empty)
    local function worn_at(slot)
        local eq = windower.ffxi.get_items('equipment')
        if not eq then return nil end
        local key = EQ_KEY[slot] or slot
        return eq[key .. '_bag'] or 0, eq[key] or 0
    end
    local function wearing(slot)
        local eq = windower.ffxi.get_items('equipment')
        if not eq then return nil end
        local key = EQ_KEY[slot] or slot
        local index, bag = eq[key], eq[key .. '_bag']
        if not index or index == 0 then return '' end
        local it = windower.ffxi.get_items(bag, index)
        local r = it and it.id and ctx.res.items[it.id]
        return r and r.en or ''
    end

    -- //brain gear <slot> <item>: set a slot (an empty name clears it)
    function G.set(slot_in, name)
        local slot = SLOT_ALIASES[(slot_in or ''):lower()]
        if not slot then
            return ('"%s" isn\'t a gear slot. Use: %s'):format(slot_in, table.concat(SLOT_ORDER, ', '))
        end
        local t = G.parse()
        local low = (name or ''):lower()
        if low == '' or low == 'clear' or low == 'none' or low == 'off' then
            t[slot] = nil
            store(t)
            return slot .. ': cleared.'
        end
        local id, en = find_item(name)
        if not id then return ('No item called "%s". Use the name as the game shows it.'):format(name) end
        t[slot] = en
        store(t)
        local w = where(id)
        return ('%s: %s%s'):format(slot, en, w and (' (in your ' .. w .. ')')
            or ' (not in your inventory or wardrobes right now: it\'s skipped until it is)')
    end

    function G.clear() store({}) end

    -- lines for //brain gear
    function G.lines()
        local s, t = ctx.settings(), G.parse()
        local out = {}
        local list = slots_set(t)
        if #list == 0 then
            out[1] = 'No digging gear set. Add what you own: //brain gear <slot> <item>, e.g. //brain gear body Blue Race Silks'
            out[2] = 'Known digging gear: //brain gear list'
            return out
        end
        out[1] = ('Digging gear (put on when auto-dig starts: %s):'):format(s.gear_auto and 'on' or 'off')
        for _, slot in ipairs(list) do
            local id = find_item(t[slot])
            local w = id and where(id)
            out[#out + 1] = ('  %-6s %s  %s'):format(slot, t[slot], w and ('(' .. w .. ')') or '(not in inventory or wardrobes)')
        end
        out[#out + 1] = s.gear_gs
            and ('GearSwap: those slots are locked while digging, then unlocked%s.'):format(
                (s.gear_restore or '') ~= '' and (' and "' .. s.gear_restore .. '" run') or '')
            or 'GearSwap locking off: BirdBrain puts back what you were wearing.'
        return out
    end

    -- send a list of game/Windower commands, a little apart
    local function send(cmds)
        if #cmds > 0 then windower.send_command(table.concat(cmds, '; wait 0.4; ')) end
    end

    -- put the dig gear on (auto-dig start, or //brain gear equip)
    function G.equip(manual)
        local s, t = ctx.settings(), G.parse()
        if not manual and not s.gear_auto then return end
        local list = slots_set(t)
        if #list == 0 then return end
        local cmds, put, missing = {}, {}, {}
        local use, at = {}, {}
        for _, slot in ipairs(list) do
            local id = find_item(t[slot])
            local w, bag_id, index = nil, nil, nil
            if id then w, bag_id, index = where(id) end
            if w then use[#use + 1] = slot; at[slot] = {bag_id, index} else missing[#missing + 1] = t[slot] end
        end
        if #use == 0 then
            ctx.log('Digging gear: none of it is in your inventory or wardrobes (' .. table.concat(missing, ', ') .. ').')
            return
        end
        if s.gear_gs then
            cmds[1] = 'gs disable ' .. table.concat(use, ' ')
            saved = nil
        else
            saved = {}
            for _, slot in ipairs(use) do
                local b, i = worn_at(slot)
                saved[slot] = {name = wearing(slot), bag = b, index = i}
            end
        end
        -- lock GearSwap's slots first, then the equip packets a little later
        send(cmds)
        for _, slot in ipairs(use) do put[#put + 1] = t[slot] end
        coroutine.schedule(function()
            for _, slot in ipairs(use) do
                if not equip_packet(slot, at[slot][1], at[slot][2]) then
                    windower.send_command(('input /equip %s "%s"'):format(slot, t[slot]))
                end
            end
        end, #cmds > 0 and 0.5 or 0)
        G.worn, G.slots = true, use
        ctx.dbg('GEAR', 'equip: ' .. table.concat(put, ', '))
        -- check it actually went on a moment later
        coroutine.schedule(function()
            if not G.worn then return end -- already taken off again (auto-dig stopped)
            local bad = {}
            for _, slot in ipairs(use) do
                local now = wearing(slot)
                if now and now:lower() ~= t[slot]:lower() then bad[#bad + 1] = t[slot] end
            end
            if #bad > 0 then
                ctx.log('Digging gear: couldn\'t put on ' .. table.concat(bad, ', ') .. '.')
            else
                ctx.log('Digging gear on: ' .. table.concat(put, ', ') ..
                    (#missing > 0 and ('. Not found: ' .. table.concat(missing, ', ')) or '') .. '.')
            end
        end, 3)
    end

    -- take it off again (auto-dig stop, or //brain gear remove)
    function G.remove(manual)
        if not G.worn and not manual then return end
        local s = ctx.settings()
        local use = G.slots or slots_set(G.parse())
        local cmds = {}
        if s.gear_gs then
            if #use > 0 then cmds[1] = 'gs enable ' .. table.concat(use, ' ') end
            if (s.gear_restore or '') ~= '' then cmds[#cmds + 1] = s.gear_restore end
        elseif saved then
            for _, slot in ipairs(use) do
                local was = saved[slot]
                if was then
                    if not equip_packet(slot, was.bag, was.index) then
                        if was.name == '' then cmds[#cmds + 1] = 'input /equip ' .. slot
                        else cmds[#cmds + 1] = ('input /equip %s "%s"'):format(slot, was.name) end
                    end
                end
            end
        end
        send(cmds)
        ctx.dbg('GEAR', 'remove: ' .. table.concat(cmds, ' / '))
        G.worn, G.slots, saved = false, nil, nil
    end

    -- the HUD row, or nil when no gear is set
    function G.row_text()
        local t = G.parse()
        local list = slots_set(t)
        if #list == 0 then return nil end
        local names = {}
        for _, slot in ipairs(list) do names[#names + 1] = t[slot] end
        return (G.worn and 'on: ' or (ctx.settings().gear_auto and 'ready: ' or 'auto off: ')) .. table.concat(names, ', ')
    end

    return G
end
