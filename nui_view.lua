--[[
BirdBrain: draws BirdUp's three windows (the panel, ZONE STATS and REWARDS)
with nui, as the game's own windows: frame in the player's window style, the
game's chat font, the game's gauge for fatigue.

How it fits in: BirdUp builds its panel out of Windower text and image
objects. Each one is made through NV.wrap(), which hands back a proxy that
still drives the real object (so the plain text overlay keeps working as the
fallback) and also remembers what it was told: text, position, size, colour,
shown or hidden. While nui is drawing, the real objects stay hidden and
NV.render() draws the same scene from what the proxies remember. BirdUp's
layout, sizes and click areas are untouched, so the mouse code works as is.

BirdUp lays its rows out for Consolas, a fixed-width font. The game's font
isn't fixed-width, so each line is split where it has two or more spaces in a
row, and each piece is put at its character column times the width of a digit.
Columns still line up and numbers stay right-aligned. Notes in brackets after
a value ("(28 free)", "~8m") just follow two spaces on, and a '*' marker hangs
left of its column.
]]

local NV = {}

local P = {               -- module state
    mod = nil,            -- the DLL's module table
    why = nil,            -- why nui isn't drawing (shown by //brain ui)
    active = false,       -- nui is drawing (text objects hidden)
    failed = false,       -- start() said no for good
    next_try = 0, waiting_said = false,
    proxies = {},         -- every wrapped object, in creation order
    groups = {},          -- windows to draw, in order
    last = nil,           -- last layer text sent
    moji = nil, cw = 7, sp = 4,
    f = 1, uiscale = 1,
    style_check = 0,
    settings = nil,
}

---------------------------------------------------------------------------
-- One-time copy of BirdUp's data (settings, lifetime, history, zone stats,
-- prices, sharing id, imported players), so the clone starts where BirdUp is.
-- BirdUp's files aren't changed. Runs before config.load.
---------------------------------------------------------------------------
-- copy a folder's files (and the subfolders named in sub_ok); returns how many
local function copy_dir(from, to, sub_ok, n)
    n = n or 0
    if not windower.dir_exists(from) then return n end
    windower.create_dir(to)
    for _, name in ipairs(windower.get_dir(from) or {}) do
        if name ~= '.' and name ~= '..' then
            if windower.dir_exists(from .. name) then
                if sub_ok[name] then n = copy_dir(from .. name .. '/', to .. name .. '/', {}, n) end
            else
                local fi = io.open(from .. name, 'rb')
                if fi then
                    local body = fi:read('*a')
                    fi:close()
                    local fo = io.open(to .. name, 'wb')
                    if fo then fo:write(body); fo:close(); n = n + 1 end
                end
            end
        end
    end
    return n
end

local function addons_dir() return (windower.addon_path:gsub('[^/\\]+[/\\]$', '')) end

-- CarrotTime's data (one file per character, plus history CSVs) goes to
-- data/raising/, once. Its debug logs stay behind.
function NV.import_carrottime()
    local dst = windower.addon_path .. 'data/raising/'
    -- 0.4-0.6 kept it in data/carrottime/: move that folder once
    local old = windower.addon_path .. 'data/carrottime'
    if windower.dir_exists(old .. '/') and not windower.dir_exists(dst) then
        if os.rename(old, windower.addon_path .. 'data/raising') then
            windower.add_to_chat(207, '[BirdBrain] Moved the raising data from data/carrottime/ to data/raising/.')
        end
    end
    local marker = dst .. 'imported_from_carrottime.txt'
    windower.create_dir(windower.addon_path .. 'data/')
    windower.create_dir(dst)
    if windower.file_exists(marker) then return end
    local n = copy_dir(addons_dir() .. 'CarrotTime/data/', dst, {})
    local m = io.open(marker, 'w')
    if m then m:write(('Copied %d files on %s\n'):format(n, os.date('%Y-%m-%d %H:%M:%S'))); m:close() end
    if n > 0 then
        windower.add_to_chat(207, ('[BirdBrain] Copied %d files from CarrotTime\'s data folder (CarrotTime\'s own files are unchanged).'):format(n))
    end
end

function NV.import_birdup()
    local dst = windower.addon_path .. 'data/'
    local marker = dst .. 'imported_from_birdup.txt'
    if windower.file_exists(marker) or windower.file_exists(dst .. 'settings.xml') then return end
    local src = addons_dir() .. 'birdup/data/'
    windower.create_dir(dst)
    local n
    -- debug logs and old exports stay behind
    n = copy_dir(src, dst, {community = true, import = true})
    local m = io.open(marker, 'w')
    if m then
        m:write(('Copied %d files from %s on %s\n'):format(n, src, os.date('%Y-%m-%d %H:%M:%S')))
        m:close()
    end
    if n > 0 then
        windower.add_to_chat(207, ('[BirdBrain] Copied %d files from BirdUp\'s data folder (BirdUp\'s own files are unchanged).'):format(n))
    end
end

---------------------------------------------------------------------------
-- Proxies
---------------------------------------------------------------------------
local RECORD = {
    text  = function(st, a) if a[1] ~= nil then st.text = a[1] end end,
    pos   = function(st, a) if a[1] ~= nil then st.x, st.y = a[1], a[2] end end,
    size  = function(st, a) if a[1] ~= nil and st.kind == 'image' then st.w, st.h = a[1], a[2] end end,
    color = function(st, a) if a[1] ~= nil then st.r, st.g, st.b = a[1], a[2], a[3] end end,
    show  = function(st) st.vis = true end,
    hide  = function(st) st.vis = false end,
    visible = function(st, a) if a[1] ~= nil then st.vis = a[1] and true or false end end,
}

local proxy_mt = {
    __index = function(p, k)
        local fn = function(self, ...)
            local st, real = rawget(self, 'st'), rawget(self, 'real')
            local rec = RECORD[k]
            if rec then rec(st, {...}) end
            -- while nui draws, the real objects stay hidden
            if P.active and (k == 'show' or (k == 'visible' and (...))) then return end
            if not real then return end
            return real[k](real, ...)
        end
        rawset(p, k, fn)
        return fn
    end,
}

-- kind: 'image' or 'text'; init: {x, y, w, h, r, g, b} as created
function NV.wrap(real, kind, init)
    local st = {kind = kind, vis = false, text = '', x = 0, y = 0, w = 0, h = 0, r = 255, g = 255, b = 255}
    for k, v in pairs(init or {}) do st[k] = v end
    local p = setmetatable({real = real, st = st}, proxy_mt)
    P.proxies[#P.proxies + 1] = p
    return p
end

-- a window to draw. spec: frame (image proxy), title, header (strip proxy),
-- header_text (text proxy) + header_fix(str), gauge {bg, bar},
-- buttons {{img, lbl}, ...}, lines = function() -> list of text proxies.
-- Or a whole text box as one window (CarrotTime's panel): block = text proxy,
-- title; the window is sized to the text and can be dragged anywhere on it.
function NV.group(spec) P.groups[#P.groups + 1] = spec end

-- One window, three views. The main groups (digging panel, raising panel,
-- racing window) each say which view they are; render() shows only the one
-- that's up, by priority if more than one is (racing, raising, digging: they
-- don't overlap in play), with that view's side windows (Zone Stats, Rewards).
-- Anchored windows (raising, racing) are drawn at the digging panel's spot, and
-- dragging them moves that spot (NV.anchor, from BirdBrain.lua).
local VIEW_RANK = {race = 3, raise = 2, dig = 1}
function NV.anchor(a) P.anchor = a end
-- the one window's spot (x, y), or nil: pop-out windows open beside it
function NV.anchor_pos() if P.anchor then return P.anchor.get() end end
-- is this view the one showing? (always yes while nui isn't drawing)
function NV.showing(v) return not P.active or P.view == nil or P.view == v end

-- a block window's inside: room for the frame's title above the text
local BLOCK = {left = 10, top = 30, right = 10, bottom = 8, lh = 16}

---------------------------------------------------------------------------
-- Text: colour codes, the game font's widths, the column grid
---------------------------------------------------------------------------
local DEFAULT_RGB = {235, 238, 245}

-- one character per entry: {byte string, r, g, b}
local function chars_of(str)
    str = str:gsub('\226\136\158', 'inf') -- the infinity sign isn't in the game font
    local out, r, g, b = {}, DEFAULT_RGB[1], DEFAULT_RGB[2], DEFAULT_RGB[3]
    local i, n = 1, #str
    while i <= n do
        local c = str:byte(i)
        if c == 92 and str:sub(i, i + 2) == '\\cs' then
            local r2, g2, b2, e = str:match('^\\cs%((%d+),(%d+),(%d+)%)()', i)
            if r2 then
                r, g, b = tonumber(r2), tonumber(g2), tonumber(b2)
                i = e
            else
                out[#out + 1] = {'\\', r, g, b}; i = i + 1
            end
        elseif c == 92 and str:sub(i, i + 2) == '\\cr' then
            r, g, b = DEFAULT_RGB[1], DEFAULT_RGB[2], DEFAULT_RGB[3]
            i = i + 3
        elseif c >= 0x80 then
            -- skip a whole UTF-8 sequence, draw '?'
            local len = c >= 0xF0 and 4 or (c >= 0xE0 and 3 or 2)
            out[#out + 1] = {'?', r, g, b}; i = i + len
        else
            out[#out + 1] = {string.char(c), r, g, b}; i = i + 1
        end
    end
    return out
end

local function adv(ch)
    local b = ch:byte(1)
    local m = P.moji
    if m and b >= 0x20 and b < 0x80 then return m[b - 0x1F] or P.cw end
    return P.cw
end

local function width(s)
    local w = 0
    for i = 1, #s do w = w + adv(s:sub(i, i)) end
    return w
end

-- lay out one line: list of {x, colour hex, text} (x from the line's left),
-- and the line's right edge
local function place_line(str)
    local cs = chars_of(str)
    local runs, i, n = {}, 1, #cs
    while i <= n do
        -- skip spaces; a run starts after 2+ spaces or at the start of the line
        local j = i
        while j <= n and cs[j][1] == ' ' do j = j + 1 end
        if j > n then break end
        local run = {col = j - 1, gap = j - i, chars = {}}
        local k = j
        local word = #runs == 0   -- the line's first run, still one word: a label
        while k <= n do
            if cs[k][1] == ' ' and (k + 1 > n or cs[k + 1][1] == ' ') then break end
            -- a one-word label, one space, then a value in another colour ("Status Injured",
            -- "Until STR + END"): the value goes to its column, like after 2+ spaces, so it
            -- lines up with the indented lines under it
            if cs[k][1] == ' ' then
                local a, b = cs[k - 1], cs[k + 1]
                if word and k > j + 1 and b[1] ~= '|' and (a[2] ~= b[2] or a[3] ~= b[3] or a[4] ~= b[4]) then break end
                word = false
            end
            run.chars[#run.chars + 1] = cs[k]
            k = k + 1
        end
        runs[#runs + 1] = run
        i = k
    end
    local ops, right = {}, 0
    for ri, run in ipairs(runs) do
        local first = run.chars[1][1]
        local x = run.col * P.cw
        -- a '*' marker hangs left, so the name after it lines up with the rest
        if first == '*' and run.chars[2] then x = (run.col + 1) * P.cw - adv('*') end
        if ri > 1 then
            -- a note after a value: just two spaces on. A '[' button padded further out (3+
            -- spaces, like a tick box after a padded column) goes on the grid instead, so a
            -- column of boxes lines up.
            if first == '(' or first == '~' or (first == '[' and run.gap <= 2) then
                x = right + P.sp * 2
            else
                x = math.max(x, right + P.sp * 2)
            end
        end
        -- one op per stretch of the same colour
        local cur, buf, bx = nil, {}, x
        local function flush()
            if #buf > 0 then
                local s = table.concat(buf)
                if s:find('%S') then ops[#ops + 1] = {bx, cur, s} end -- spaces only move along
                bx = bx + width(s)
                buf = {}
            end
        end
        for _, c in ipairs(run.chars) do
            local col = ('%02X%02X%02XFF'):format(c[2], c[3], c[4])
            if col ~= cur then flush(); cur = col end
            buf[#buf + 1] = c[1]
        end
        flush()
        right = bx
    end
    return ops, right
end

-- width of a panel line as nui draws it (BirdUp sizes its windows with this)
function NV.measure(str)
    local _, right = place_line(str or '')
    return right
end

function NV.active() return P.active end

---------------------------------------------------------------------------
-- Start-up
---------------------------------------------------------------------------
local function screen()
    local ws = windower.get_windower_settings()
    local xr, yr = ws.x_res or ws.ui_x_res, ws.y_res or ws.ui_y_res
    local uix = ws.ui_x_res or xr
    P.uiscale = xr / uix
    local s = P.settings and P.settings.nui_scale or 'ui'
    if s == 'one' then P.f = 1
    elseif tonumber(s) then P.f = math.max(0.5, math.min(4, tonumber(s)))
    else P.f = P.uiscale end
    P.mod.screen(xr, yr, true, P.f)
end

local function hide_reals()
    for _, p in ipairs(P.proxies) do
        local real = rawget(p, 'real')
        if real then real:hide() end
    end
end

local function show_reals()
    for _, p in ipairs(P.proxies) do
        local real, st = rawget(p, 'real'), rawget(p, 'st')
        if real and st.vis then real:show() end
    end
end

-- settings: BirdUp's settings table (ui, nui_scale, nui_mouse)
function NV.init(settings)
    P.settings = settings
    if settings.ui == 'text' then P.why = 'text overlay chosen (//brain ui nui to switch)' return end
    package.cpath = windower.addon_path:gsub('\\', '/') .. 'libs/?.dll;' .. package.cpath
    local ok, mod = pcall(require, '_birdbrain')
    if not ok or type(mod) ~= 'table' then
        P.why = 'libs/_birdbrain.dll did not load: ' .. tostring(mod)
        windower.add_to_chat(207, '[BirdBrain] nui DLL not loaded, using the text overlay. ' .. P.why)
        return
    end
    P.mod = mod
    P.why = 'starting'
end

function NV.set_settings(settings) P.settings = settings end

local function activate()
    P.active = true
    P.why = nil
    local okm, m = pcall(P.mod.metrics)
    if okm and type(m) == 'table' and m.moji then
        P.moji = m.moji
        local w = 0
        for d = 0x30, 0x39 do w = math.max(w, m.moji[d - 0x1F] or 0) end
        if w > 0 then P.cw = w end
        P.sp = m.moji[1] or P.sp
    end
    pcall(function() P.mod.wintype(P.mod.wtread()) end)
    hide_reals()
    P.last = nil
    NV.render()
end

-- every frame: start nui when it can, follow the window style
function NV.tick()
    local m = P.mod
    if not m or P.failed then return end
    local now = os.clock()
    if not P.active then
        if now < P.next_try then return end
        local okc = pcall(screen)
        if not okc then P.next_try = now + 5 return end
        local ok, msg, retry = m.start()
        if ok then
            activate()
        elseif retry then
            P.why = 'waiting for the game to draw a frame (' .. tostring(msg) .. ')'
            P.next_try = now + math.max(0.5, retry / 1000)
        else
            P.failed = true
            P.why = tostring(msg)
            windower.add_to_chat(207, '[BirdBrain] nui can\'t draw here, using the text overlay: ' .. P.why)
            show_reals()
        end
        return
    end
    if now >= P.style_check then
        P.style_check = now + 2
        pcall(function() m.wintype(m.wtread()) end)
    end
    if now >= (P.next_render or 0) then -- the raising panel and cutscenes change on their own
        P.next_render = now + 0.2
        NV.render()
    end
end

function NV.stop()
    if P.mod and P.active then
        pcall(P.mod.layer, 1)
        pcall(P.mod.stop)
    end
    P.active = false
end

-- mouse event coordinates -> panel coordinates
function NV.mouse(mx, my)
    if not P.active then return mx, my end
    if P.settings and P.settings.nui_mouse == 'window' then
        return mx / P.f, my / P.f
    end
    local k = P.uiscale / P.f
    return mx * k, my * k
end

---------------------------------------------------------------------------
-- Drawing
---------------------------------------------------------------------------
local fmt = string.format
local function i(n) return fmt('%d', math.floor(n + 0.5)) end
local function hex(r, g, b, a) return fmt('%02X%02X%02X%02X', r, g, b, a or 255) end
local function clamp(n) return math.max(0, math.min(255, math.floor(n))) end

-- The game hides its own windows in cutscenes; so do these. Status 4 is any
-- event, talking to an NPC included, so a window that belongs to a
-- conversation (the Chocobo window, shown while talking to the trainer) sets
-- in_events and stays.
local function game_hidden(g)
    local p = windower.ffxi.get_player()
    if not p then return true end
    return p.status == 4 and not (g and g.in_events)
end

local function draw_text(out, x, y, str)
    local ops = place_line(str)
    for _, op in ipairs(ops) do
        out[#out + 1] = table.concat({'T', i(x + op[1]), i(y), op[2], op[3]}, '\t')
    end
end

local function draw_button(out, img, lbl)
    local s = rawget(img, 'st')
    if not s.vis or s.w <= 1 then return end
    local x0, y0, x1, y1 = s.x, s.y, s.x + s.w, s.y + s.h
    -- body, a lighter edge, a soft top highlight
    out[#out + 1] = table.concat({'R', i(x0), i(y0), i(x1), i(y1), hex(clamp(s.r + 45), clamp(s.g + 45), clamp(s.b + 45), 0xE0)}, '\t')
    out[#out + 1] = table.concat({'R', i(x0 + 1), i(y0 + 1), i(x1 - 1), i(y1 - 1), hex(s.r, s.g, s.b, 0xE0)}, '\t')
    out[#out + 1] = table.concat({'R', i(x0 + 1), i(y0 + 1), i(x1 - 1), i(y0 + math.floor(s.h / 2)), hex(255, 255, 255, 0x14)}, '\t')
    if lbl then
        local t = rawget(lbl, 'st').text or ''
        local w = NV.measure(t)
        draw_text(out, x0 + math.floor((s.w - w) / 2), y0 + math.floor((s.h - 13) / 2), t)
    end
end

-- where a window is: x, y, w, h (nil when it isn't shown); for a block also its lines
local function geometry(g)
    if g.block then
        local st = rawget(g.block, 'st')
        if not st.vis or (st.text or '') == '' then return nil end
        local bx, by = st.x, st.y
        if g.anchored and P.anchor then bx, by = P.anchor.get() end
        local lines, w = {}, 0
        for l in (st.text .. '\n'):gmatch('(.-)\n') do
            lines[#lines + 1] = l
            w = math.max(w, NV.measure(l))
        end
        return bx, by, w + BLOCK.left + BLOCK.right, #lines * BLOCK.lh + BLOCK.top + BLOCK.bottom, lines
    end
    local fr = rawget(g.frame, 'st')
    if not fr.vis then return nil end
    return fr.x, fr.y, fr.w, fr.h
end

-- A block window's buttons: the "[+]" / "[-]" at the end of the lines that
-- g.button_lines() lists (racing's NEXT RACE and OFFICIAL RACES headers).
-- The box of the one on line n, for hovering and the highlight.
local function button_rect(g, gx, gy, lines, n)
    local l = n and lines and lines[n]
    if not l then return nil end
    local ops = place_line(l)
    local op = ops[#ops]
    local lead, label = (op and op[3] or ''):match('^(%s*)(%[[^%]]+%])$')   -- [-], [+], [Racers]
    if not label then return nil end
    local bx = gx + BLOCK.left + op[1] + width(lead) -- (the space before it shares its colour)
    local by = gy + BLOCK.top + (n - 1) * BLOCK.lh
    return bx - 4, by - 1, bx + width(label) + 4, by + BLOCK.lh - 2
end

-- Every "[label]" on a line, when a line has more than one (the Racers window's
-- [<] [>] [x]): each lights up and is clicked on its own. {label, x0, y0, x1, y1}
local function line_buttons(gx, gy, lines, n)
    local l = n and lines and lines[n]
    if not l then return {} end
    local out = {}
    for _, op in ipairs(place_line(l)) do
        local lead, label = (op[3] or ''):match('^(%s*)(%[[^%]]+%])%s*$')
        if label then
            local bx = gx + BLOCK.left + op[1] + width(lead)
            local by = gy + BLOCK.top + (n - 1) * BLOCK.lh
            out[#out + 1] = {label, bx - 4, by - 1, bx + width(label) + 4, by + BLOCK.lh - 2}
        end
    end
    return #out > 1 and out or {}
end

-- the view to show now: the highest-ranked main window that's up
function NV.pick_view()
    local best, rank = nil, 0
    for _, g in ipairs(P.groups) do
        if g.main and g.view and (VIEW_RANK[g.view] or 0) > rank and not game_hidden(g) and geometry(g) then
            best, rank = g.view, VIEW_RANK[g.view]
        end
    end
    return best
end

-- is this window part of what's showing?
function NV.in_view(g)
    if game_hidden(g) then return false end
    return g.view == nil or P.view == nil or g.view == P.view
end

-- A frame window's button: the "[+]" / "[-]" ending one of its text lines (the
-- digging panel's ITEMS FOUND header; g.button_texts() lists those lines).
local function text_button_rect(p)
    local st = rawget(p, 'st')
    if not st.vis or not st.text then return nil end
    local ops = place_line(st.text)
    local op = ops[#ops]
    local lead, label = (op and op[3] or ''):match('^(%s*)(%[.%])$')
    if not label then return nil end
    local bx = st.x + op[1] + width(lead)
    return bx - 4, st.y - 1, bx + width(label) + 4, st.y + BLOCK.lh - 2
end

-- A gauge line (1.11, Valdimar: an HP-style bar like Job-HUD's pet HP): a block line
-- with a run of 10+ '#'/'.' cells is drawn as the game's gauge art, the '#' share
-- filled and tinted with the '#' colour. Text before it stays where it is, text after
-- it goes to the window's right edge, and the gauge runs between them. (The text
-- overlay fallback shows the '#'/'.' bar as it is.)
local function gauge_line(out, l, x0, x1, y)
    local cs = chars_of(l)
    local s, e
    local k = 1
    while k <= #cs do
        if cs[k][1] == '#' or cs[k][1] == '.' then
            local j = k
            while j + 1 <= #cs and (cs[j + 1][1] == '#' or cs[j + 1][1] == '.') do j = j + 1 end
            if j - k + 1 >= 10 then s, e = k, j break end
            k = j + 1
        else
            k = k + 1
        end
    end
    if not s then return false end
    local function str_of(a, b)
        local parts, cur = {}, nil
        for n = a, b do
            local c = cs[n]
            local col = c[2] .. ',' .. c[3] .. ',' .. c[4]
            if col ~= cur then parts[#parts + 1] = '\\cs(' .. col .. ')'; cur = col end
            parts[#parts + 1] = c[1]
        end
        return table.concat(parts)
    end
    local filled, fcol = 0, nil
    for n = s, e do
        if cs[n][1] == '#' then
            filled = filled + 1
            fcol = fcol or hex(cs[n][2], cs[n][3], cs[n][4])
        end
    end
    fcol = fcol or hex(cs[s][2], cs[s][3], cs[s][4])
    local before = s > 1 and str_of(1, s - 1) or ''
    local _, bright = place_line(before)
    if before ~= '' then draw_text(out, x0, y, before) end
    local ax = x1
    local a0 = e + 1
    while a0 <= #cs and cs[a0][1] == ' ' do a0 = a0 + 1 end
    if a0 <= #cs then
        local after = str_of(a0, #cs)
        ax = x1 - NV.measure(after)
        draw_text(out, ax, y, after)
        ax = ax - 8
    end
    local gx0 = x0 + math.max((s - 1) * P.cw, bright + P.sp * 2)
    local gh = 7
    out[#out + 1] = table.concat({'G', i(gx0), i(y + math.floor((BLOCK.lh - gh) / 2)), i(math.max(10, ax - gx0)),
        tostring(gh), fmt('%.4f', filled / (e - s + 1)), fcol}, '\t')
    return true
end

local function draw_group(out, g)
    local gx, gy, gw, gh, lines = geometry(g)
    if not gx then return end
    out[#out + 1] = table.concat({'W', i(gx), i(gy), i(gw), i(gh), g.title or '', '0'}, '\t')
    if g.block then
        -- the mouse is on its button: a soft highlight behind it, as Nexus's buttons
        if P.hover and P.hover.g == g then
            local x0, y0, x1, y1
            if P.hover.b then
                local b = line_buttons(gx, gy, lines, P.hover.n)[P.hover.b]
                if b then x0, y0, x1, y1 = b[2], b[3], b[4], b[5] end
            else
                x0, y0, x1, y1 = button_rect(g, gx, gy, lines, P.hover.n)
            end
            if x0 then out[#out + 1] = table.concat({'R', i(x0), i(y0), i(x1), i(y1), 'FFFFFF30'}, '\t') end
        end
        for n, l in ipairs(lines) do
            local ly = gy + BLOCK.top + (n - 1) * BLOCK.lh
            if l:gsub('\\cs%(%d+,%d+,%d+%)', ''):gsub('\\cr', ''):match('^%-%-%-+$') then
                -- a line of dashes is a divider: draw it as a thin rule across the window
                out[#out + 1] = table.concat({'R', i(gx + BLOCK.left), i(ly + 7), i(gx + gw - BLOCK.right), i(ly + 8), '8C94A560'}, '\t')
            elseif not gauge_line(out, l, gx + BLOCK.left, gx + gw - BLOCK.right, ly) then
                draw_text(out, gx + BLOCK.left, ly, l)
            end
        end
        return
    end
    local fr = rawget(g.frame, 'st')
    if P.hover and P.hover.g == g and P.hover.p then
        local x0, y0, x1, y1 = text_button_rect(P.hover.p)
        if x0 then out[#out + 1] = table.concat({'R', i(x0), i(y0), i(x1), i(y1), 'FFFFFF30'}, '\t') end
    end

    -- header flash (BirdUp turns its header amber for low greens / bag space)
    if g.header then
        local h = rawget(g.header, 'st')
        if h.r == 150 and h.g == 70 and h.b == 30 then
            out[#out + 1] = table.concat({'R', i(fr.x + 4), i(fr.y + 3), i(fr.x + fr.w - 4), i(fr.y + 25), 'D2783278'}, '\t')
        end
    end

    -- header text, right-aligned left of the header buttons
    if g.header_text then
        local t = rawget(g.header_text, 'st').text or ''
        if g.header_fix then t = g.header_fix(t) end
        if t ~= '' then
            local right = fr.x + fr.w - (g.header_right or 10)
            draw_text(out, right - NV.measure(t), fr.y + 6, t)
        end
    end

    if g.gauge then
        local bg, bar = rawget(g.gauge[1], 'st'), rawget(g.gauge[2], 'st')
        local frac = (bar.vis and bg.w > 0) and math.min(1, bar.w / bg.w) or 0
        out[#out + 1] = table.concat({'G', i(bg.x), i(bg.y + 1), i(bg.w), '8', fmt('%.4f', frac), hex(bar.r, bar.g, bar.b)}, '\t')
    end

    for _, b in ipairs(g.buttons or {}) do draw_button(out, b[1], b[2]) end

    for _, t in ipairs(g.lines() or {}) do
        local s = rawget(t, 'st')
        if s.vis and s.text ~= '' then draw_text(out, s.x, s.y, s.text) end
    end
end

-- build the layer from what the proxies hold; sends it only when it changed
function NV.render()
    if not P.active then return end
    local out = {}
    P.view = NV.pick_view()
    for _, g in ipairs(P.groups) do
        if NV.in_view(g) then draw_group(out, g) end
    end
    local text = table.concat(out, '\n')
    if text == P.last then return end
    P.last = text
    if text == '' then
        P.mod.layer(1)
    else
        local n, err = P.mod.layer(1, 0, text)
        if not n then
            P.why = 'layer refused: ' .. tostring(err)
            windower.add_to_chat(207, '[BirdBrain] ' .. P.why)
        end
    end
end

-- Nexus (nexus_client.lua): the nui module while drawing, and every window
-- on screen as a Nexus box (window pixels, with room for the frame's title)
function NV.module() return P.active and P.mod or nil end

function NV.rects()
    local out = {}
    if not P.active then return out end
    for _, g in ipairs(P.groups) do
        local x, y, w, h
        if NV.in_view(g) then x, y, w, h = geometry(g) end
        if x and w > 0 and h > 0 then out[#out + 1] = NX.box(x, y, w, h, P.f) end
    end
    return out
end

-- Dragging a block window (CarrotTime's panel): its text box can't be dragged
-- while hidden, so nui's window is moved here. CarrotTime saves the spot when
-- the button is let go (its own mouse handler reads the text box's position).
windower.register_event('mouse', function(type, mx, my, delta, blocked)
    if not P.active then P.drag = nil return end
    local x, y = NV.mouse(mx, my)
    if type == 0 and P.drag then
        local d = P.drag
        if d.g.anchored and P.anchor then
            P.anchor.move(x - d.dx, y - d.dy, false) -- the one window's spot (redraws)
        else
            d.g.block:pos(x - d.dx, y - d.dy)
        end
        NV.render()
        return true
    elseif type == 0 then
        -- which block window's button the mouse is on, if any (redraw when that changes)
        -- the mouse anywhere on a line whose click folds something lights up that
        -- line's [+] / [-], as Nexus lights the button you'd click
        local hot = nil
        for k = #P.groups, 1, -1 do
            local g = P.groups[k]
            if NV.in_view(g) and (g.button_lines or g.button_texts) then
                local gx, gy, gw, gh, lines = geometry(g)
                if gx and x >= gx and x <= gx + gw and y >= gy and y <= gy + gh then
                    if g.block then
                        for _, n in ipairs(g.button_lines() or {}) do
                            local ly = gy + BLOCK.top + (n - 1) * BLOCK.lh
                            if y >= ly - 2 and y < ly + BLOCK.lh - 2 then
                                local bs = line_buttons(gx, gy, lines, n)
                                if #bs > 0 then
                                    -- several buttons: only the one under the mouse
                                    for bi, b in ipairs(bs) do
                                        if x >= b[2] and x <= b[4] then hot = {g = g, n = n, b = bi} end
                                    end
                                elseif button_rect(g, gx, gy, lines, n) then
                                    hot = {g = g, n = n}
                                end
                            end
                        end
                    else
                        for _, p in ipairs(g.button_texts() or {}) do
                            local st = rawget(p, 'st')
                            if st.vis and y >= st.y - 2 and y < st.y + BLOCK.lh and text_button_rect(p) then hot = {g = g, p = p} end
                        end
                    end
                    break
                end
            end
        end
        local was = P.hover
        if (hot and hot.g) ~= (was and was.g) or (hot and hot.n) ~= (was and was.n) or (hot and hot.p) ~= (was and was.p)
            or (hot and hot.b) ~= (was and was.b) then
            P.hover = hot
            NV.render()
        end
    elseif type == 1 and not blocked then
        for n = #P.groups, 1, -1 do
            local g = P.groups[n]
            if g.block and NV.in_view(g) then
                local gx, gy, gw, gh = geometry(g)
                if gx and x >= gx and x <= gx + gw and y >= gy and y <= gy + gh then
                    P.drag = {g = g, dx = x - gx, dy = y - gy, x0 = x, y0 = y,
                              line = math.floor((y - gy - BLOCK.top) / BLOCK.lh) + 1}
                    return true
                end
            end
        end
    elseif type == 2 and P.drag then
        local d = P.drag
        local g = d.g
        P.drag = nil
        if math.abs(x - d.x0) <= 3 and math.abs(y - d.y0) <= 3 then
            -- a click, not a drag: which line of the window (on_click gets its number,
            -- and the "[label]" clicked when that line has several buttons)
            if g.on_click then
                local gx, gy, _, _, lines = geometry(g)
                local label
                for _, b in ipairs(gx and line_buttons(gx, gy, lines, d.line) or {}) do
                    if x >= b[2] and x <= b[4] then label = b[1] end
                end
                g.on_click(d.line, label)
            end
            NV.render()
        elseif g.anchored and P.anchor then
            P.anchor.move(x - d.dx, y - d.dy, true) -- save the one window's spot
        elseif g.on_moved then
            local st = rawget(g.block, 'st')
            g.on_moved(st.x, st.y)
        end
        return true
    end
end)

-- for //brain ui
function NV.describe()
    local lines = {}
    if P.active then
        local st = P.mod.status() or {}
        lines[1] = ('Drawn with nui %s: %s'):format(P.mod.version(), tostring(st.describe or st.hook_state or 'live'))
        lines[2] = ('Scale %s (%.2f window px per unit), mouse read as %s px. Last layer %s quads in %s batches.'):format(
            tostring(P.settings.nui_scale), P.f, P.settings.nui_mouse == 'window' and 'window' or 'UI',
            tostring(st.quads), tostring(st.batches))
    else
        lines[1] = 'Drawn with the text overlay: ' .. tostring(P.why or 'nui not started')
    end
    return lines
end

return NV
