math.randomseed(ly.clock())

--[[
-- Aurora Borealis for Ly
-- Flowing northern lights curtains with smooth emerald/teal/violet gradients.
-- Fully responsive: adapts to any display size and aspect ratio.
--]]

local FPS_COUNT = 20
local FRAME_US = (1 / FPS_COUNT) * 1000000

local floor = math.floor
local sin = math.sin
local abs = math.abs
local max = math.max
local min = math.min
local bit = bit

local SHADE = {
    string.byte(' '),
    string.byte('.'),
    string.byte(':'),
    string.byte('-'),
    string.byte('~'),
    string.byte('='),
    string.byte('+'),
    string.byte('*'),
    string.byte('#'),
}

local function rgb(r, g, b)
    r = floor(max(0, min(255, r)))
    g = floor(max(0, min(255, g)))
    b = floor(max(0, min(255, b)))
    return bit.bor(b, bit.bor(bit.lshift(g, 8), bit.lshift(r, 16)))
end

local function aurora_color(height_t, intensity)
    -- Bottom edge: emerald/cyan -> mid: teal -> top: violet/magenta
    local r, g, b
    if height_t < 0.45 then
        local k = height_t / 0.45
        r = 20 + 25 * k
        g = 235 - 35 * k
        b = 140 + 75 * k
    else
        local k = (height_t - 0.45) / 0.55
        r = 45 + 145 * k
        g = 200 - 150 * k
        b = 215 + 25 * k
    end
    return rgb(r * intensity, g * intensity, b * intensity)
end

local last_time = ly.clock()
local phase = 0
local cells = {}
local cur_w, cur_h = 0, 0

function draw()
    local w = ly.width
    local h = ly.height
    if w < 10 or h < 6 then return end

    local now = ly.clock()
    if w ~= cur_w or h ~= cur_h or (now - last_time >= FRAME_US) then
        if now - last_time >= FRAME_US then
            local dt = (now - last_time) / 1000000
            if dt > 0.2 then dt = 0.2 end
            phase = phase + dt
            last_time = now
        end
        cur_w, cur_h = w, h

        local idx = 1
        for y = 0, h - 1 do
            local ny = y / max(1, h - 1) -- 0 = top, 1 = bottom
            for x = 0, w - 1 do
                local nx = x / max(1, w - 1)
                local w1 = 0.34 + 0.14 * sin(nx * 6.2 + phase * 0.7)
                                + 0.08 * sin(nx * 13.0 - phase * 1.1)
                local w2 = 0.52 + 0.12 * sin(nx * 4.8 - phase * 0.55 + 1.7)
                                + 0.06 * sin(nx * 10.5 + phase * 0.9)

                local i1 = 0
                if ny <= w1 then
                    local d = (w1 - ny) / 0.34
                    if d < 1 then
                        local shimmer = 0.65 + 0.35 * sin(nx * 28.0 + phase * 2.4 + ny * 3.0)
                        i1 = (1 - d) * (1 - d) * shimmer
                    end
                end

                local i2 = 0
                if ny <= w2 then
                    local d = (w2 - ny) / 0.30
                    if d < 1 then
                        local shimmer = 0.60 + 0.40 * sin(nx * 22.0 - phase * 1.9 + ny * 2.5)
                        i2 = (1 - d) * (1 - d) * shimmer * 0.75
                    end
                end

                local intensity = min(1, max(i1, i2))
                local ch = SHADE[1]
                local fg = 0x00000000

                if intensity > 0.10 then
                    local sidx = floor(intensity * (#SHADE - 1)) + 1
                    ch = SHADE[sidx]
                    local height_t = max(0, min(1, 1 - ny))
                    fg = aurora_color(height_t, intensity)
                end

                cells[idx] = ch
                cells[idx + 1] = fg
                idx = idx + 2
            end
        end
    end

    local idx = 1
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            ly.putCell(cells[idx] or SHADE[1], cells[idx + 1] or 0x00000000, 0x00000000, x, y)
            idx = idx + 2
        end
    end
end
