math.randomseed(ly.clock())

--[[
-- True-Color Digital Rain for Ly
-- Fully responsive: adapts to any display size and aspect ratio.
--]]

local FPS_COUNT = 18
local FRAME_US = (1 / FPS_COUNT) * 1000000

local floor = math.floor
local max = math.max
local min = math.min
local bit = bit

local GLYPHS = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz@#$%&*+-=/:;<>"
local GLYPH_LEN = #GLYPHS

local function rand_glyph()
    local i = math.random(1, GLYPH_LEN)
    return string.byte(GLYPHS, i)
end

local function rgb(r, g, b)
    r = floor(max(0, min(255, r)))
    g = floor(max(0, min(255, g)))
    b = floor(max(0, min(255, b)))
    return bit.bor(b, bit.bor(bit.lshift(g, 8), bit.lshift(r, 16)))
end

local cols = {}
local cur_w, cur_h = 0, 0

local function reset_col(c, h, random_start)
    c.speed = 0.55 + math.random() * 1.15
    c.trail = math.random(max(6, floor(h * 0.2)), max(12, floor(h * 0.65)))
    c.head = random_start and (math.random() * (h + c.trail)) or (-math.random(0, floor(h * 0.5)))
    c.active = math.random() < 0.72
end

local function init_cols(w, h)
    cur_w, cur_h = w, h
    cols = {}
    for x = 0, w - 1 do
        local c = { chars = {} }
        reset_col(c, h, true)
        for y = 0, h - 1 do
            c.chars[y + 1] = rand_glyph()
        end
        cols[x + 1] = c
    end
end

init_cols(ly.width, ly.height)

local last_time = ly.clock()
local space = string.byte(' ')

function draw()
    local w = ly.width
    local h = ly.height
    if w < 8 or h < 6 then return end

    if w ~= cur_w or h ~= cur_h then
        init_cols(w, h)
    end

    local now = ly.clock()
    if now - last_time >= FRAME_US then
        last_time = now
        for x = 1, w do
            local c = cols[x]
            c.head = c.head + c.speed
            local hy = floor(c.head)
            if hy >= 0 and hy < h then
                c.chars[hy + 1] = rand_glyph()
            end
            if math.random() < 0.08 then
                c.chars[math.random(1, h)] = rand_glyph()
            end
            if c.head - c.trail > h then
                reset_col(c, h, false)
            end
        end
    end

    for x = 0, w - 1 do
        local c = cols[x + 1]
        local head_y = floor(c.head)
        for y = 0, h - 1 do
            local dist = head_y - y
            if not c.active or dist < 0 or dist > c.trail then
                ly.putCell(space, 0x00000000, 0x00000000, x, y)
            elseif dist == 0 then
                ly.putCell(c.chars[y + 1], rgb(225, 255, 225), 0x00000000, x, y)
            else
                local fade = 1 - (dist / c.trail)
                fade = fade * fade
                local fg = rgb(20 * fade, 235 * fade, 85 * fade)
                ly.putCell(c.chars[y + 1], fg, 0x00000000, x, y)
            end
        end
    end
end
