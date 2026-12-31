math.randomseed(ly.clock())

--[[
-- 3D Warp Starfield for Ly
-- Fully responsive: adapts to any display size and aspect ratio.
--]]

local FPS_COUNT = 30
local FRAME_US = (1 / FPS_COUNT) * 1000000
local SPEED = 0.65

local floor = math.floor
local max = math.max
local min = math.min
local bit = bit

local function rgb(r, g, b)
    r = floor(max(0, min(255, r)))
    g = floor(max(0, min(255, g)))
    b = floor(max(0, min(255, b)))
    return bit.bor(b, bit.bor(bit.lshift(g, 8), bit.lshift(r, 16)))
end

local CHARS = {
    string.byte('.'),
    string.byte('+'),
    string.byte('*'),
    string.byte('#'),
}

local stars = {}
local cur_w, cur_h = 0, 0

local function respawn(s, random_z)
    s.x = (math.random() * 2 - 1) * 1.4
    s.y = (math.random() * 2 - 1) * 1.4
    s.z = random_z and (0.15 + math.random() * 0.85) or 1.0
    s.tint = math.random()
end

local function init_stars(w, h)
    cur_w, cur_h = w, h
    stars = {}
    local count = max(60, min(320, floor((w * h) * 0.015)))
    for i = 1, count do
        local s = {}
        respawn(s, true)
        stars[i] = s
    end
end

init_stars(ly.width, ly.height)

local last_time = ly.clock()
local space = string.byte(' ')

function draw()
    local w = ly.width
    local h = ly.height
    if w < 10 or h < 6 then return end

    if w ~= cur_w or h ~= cur_h then
        init_stars(w, h)
    end

    local now = ly.clock()
    if now - last_time >= FRAME_US then
        local dt = (now - last_time) / 1000000
        if dt > 0.1 then dt = 0.1 end
        last_time = now

        for i = 1, #stars do
            local s = stars[i]
            s.z = s.z - SPEED * dt
            if s.z <= 0.04 then
                respawn(s, false)
            end
        end
    end

    -- Clear background
    ly.putRect(space, 0x00000000, 0x00000000, 0, 0, w, h)

    local cx = (w - 1) * 0.5
    local cy = (h - 1) * 0.5
    local scale_x = w * 0.55
    local scale_y = h * 0.55

    for i = 1, #stars do
        local s = stars[i]
        local sx = floor(cx + (s.x / s.z) * scale_x)
        local sy = floor(cy + (s.y / s.z) * scale_y)

        if sx >= 0 and sx < w and sy >= 0 and sy < h then
            local depth = max(0, min(1, 1 - s.z))
            local cidx = floor(depth * (#CHARS - 1)) + 1
            local bright = 70 + 185 * depth
            local r = bright * (0.85 + 0.15 * s.tint)
            local g = bright * (0.90 + 0.10 * s.tint)
            local b = bright
            ly.putCell(CHARS[cidx], rgb(r, g, b), 0x00000000, sx, sy)
        else
            respawn(s, false)
        end
    end
end
