math.randomseed(ly.clock())

--[[
-- Elementary Cellular Automata by RadsammyT
-- Modified for responsive sizing (16:10, 16:9, ultrawide, and small TTYs)
-- and strict unsigned-integer coordinate safety.
--]]

-- Config
local FPS_COUNT = 10   -- Iterations per second
local RULE_TIME = 10   -- Seconds per rule before rolling a new one
local RULE = 195       -- Starting rule
-- Config

local function frame_interval_us()
    return (1 / FPS_COUNT) * 1000000
end

local t = table
local bit = bit
local string = string
local floor = math.floor

local timer = 0
local hue = 0
local clock = ly.clock()
local perf_clock = ly.clock()

local cur_w = 0
local cur_h = 0
local pixels = {}

local function clamp_int(v, lo, hi)
    v = floor(v)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function reset_grid(w, h)
    cur_w = w
    cur_h = h
    pixels = {}
    for y = 1, h do
        local row = {}
        for x = 1, w do
            row[x] = 0
        end
        pixels[y] = row
    end
    for x = 1, w do
        pixels[1][x] = math.random(0, 1)
    end
end

reset_grid(ly.width, ly.height)

local function BIT(val, idx)
    if bit.band(val, bit.lshift(1, idx)) > 0 then
        return 1
    end
    return 0
end

local function hue2rgb(p, q, tv)
    if tv < 0 then tv = tv + 1 end
    if tv > 1 then tv = tv - 1 end
    if tv < 1 / 6 then return p + (q - p) * 6 * tv end
    if tv < 1 / 2 then return q end
    if tv < 2 / 3 then return p + (q - p) * (2 / 3 - tv) * 6 end
    return p
end

local function hslToRgb(h, s, l)
    h = h / 360
    s = s / 100
    l = l / 100

    local r, g, b
    if s == 0 then
        r, g, b = l, l, l
    else
        local q = l < 0.5 and l * (1 + s) or l + s - l * s
        local p = 2 * l - q
        r = hue2rgb(p, q, h + 1 / 3)
        g = hue2rgb(p, q, h)
        b = hue2rgb(p, q, h - 1 / 3)
    end
    return floor(r * 255), floor(g * 255), floor(b * 255)
end

function draw()
    local w = ly.width
    local h = ly.height
    if w < 10 or h < 6 then return end

    if w ~= cur_w or h ~= cur_h then
        reset_grid(w, h)
    end

    if clock + frame_interval_us() < ly.clock() then
        timer = timer + 1
        if timer > FPS_COUNT * RULE_TIME then
            RULE = math.random(0, 255)
            timer = 0
        end

        local row1 = pixels[1]
        local alive = false
        for x = 1, w do
            if row1[x] == 1 then
                alive = true
                break
            end
        end
        if not alive then
            for x = 1, w do
                row1[x] = math.random(0, 1)
            end
        end

        local next_row = {}
        next_row[1] = 0
        next_row[w] = 0
        for x = 2, w - 1 do
            local surrounding = (row1[x - 1] * 4) + (row1[x] * 2) + row1[x + 1]
            next_row[x] = BIT(RULE, surrounding)
        end

        local r, g, b = hslToRgb(hue, 55, 50)
        next_row.c = bit.bor(b, bit.bor(bit.lshift(r, 16), bit.lshift(g, 8)))

        hue = (hue + 1) % 360
        t.insert(pixels, 1, next_row)
        t.remove(pixels, h + 1)
        clock = ly.clock()
    end

    local space = string.byte(' ')
    for y = 0, h - 1 do
        local row = pixels[y + 1]
        local col = (row and row.c) or 0x111111
        local draw_y = h - 1 - y
        for x = 0, w - 1 do
            if row and row[x + 1] == 1 then
                ly.putCell(space, 0, col, x, draw_y)
            else
                ly.putCell(space, 0, 0x00000000, x, draw_y)
            end
        end
    end

    -- Responsive center framing column that scales cleanly with any aspect ratio
    local box_w = clamp_int(floor(w / 3), 24, floor(w * 0.6))
    local box_x = clamp_int(floor((w - box_w) / 2), 0, w - 1)
    local inner_w = box_w - 2
    local inner_x = box_x + 1
    local bar_h = clamp_int(floor(h / 25), 1, 3)

    ly.putRect(space, 0, 0x00FFFFFF, box_x, 0, box_w, h)
    if inner_w > 0 then
        ly.putRect(space, 0, 0x00000000, inner_x, 0, inner_w, h)
        local progress = timer / (FPS_COUNT * RULE_TIME)
        local timer_w = clamp_int(floor(progress * inner_w), 0, inner_w)
        if timer_w > 0 then
            ly.putRect(space, 0, 0x00FFFFFF, inner_x, h - bar_h, timer_w, bar_h)
            ly.putRect(space, 0, 0x00FFFFFF, inner_x, 0, timer_w, bar_h)
        end
    end

    local str = "RULE " .. RULE
    local label_x = clamp_int(floor((w - #str) / 2), 0, w - 1)
    ly.putLabel(str, 0x00FFFFFF, 0, label_x, clamp_int(h - 2, 0, h - 1))

    local perf_new = ly.clock()
    str = string.format("FT: %.1fms", (perf_new - perf_clock) / 1000)
    label_x = clamp_int(floor((w - #str) / 2), 0, w - 1)
    ly.putLabel(str, 0x00FFFFFF, 0, label_x, clamp_int(h - 1, 0, h - 1))
    perf_clock = perf_new
end
