math.randomseed(ly.clock())

--[[
-- Procedural Black Hole (Gargantua-style) for Ly
-- Fully responsive: automatically scales and centers for any display size
-- and aspect ratio (16:10, 16:9, 21:9, etc.).
--]]

local FPS_COUNT = 20
local FRAME_US = (1 / FPS_COUNT) * 1000000

local floor = math.floor
local sqrt = math.sqrt
local atan2 = math.atan2
local sin = math.sin
local cos = math.cos
local abs = math.abs
local min = math.min
local max = math.max
local bit = bit

local SHADE = {
    string.byte(' '),
    string.byte('.'),
    string.byte(':'),
    string.byte('-'),
    string.byte('='),
    string.byte('+'),
    string.byte('*'),
    string.byte('#'),
    string.byte('%'),
    string.byte('@'),
}

local function rgb(r, g, b)
    r = floor(max(0, min(255, r)))
    g = floor(max(0, min(255, g)))
    b = floor(max(0, min(255, b)))
    return bit.bor(b, bit.bor(bit.lshift(g, 8), bit.lshift(r, 16)))
end

local function ramp_color(t, doppler)
    t = max(0, min(1, t))
    local r, g, b
    if t < 0.25 then
        local k = t / 0.25
        r, g, b = 35 + 90 * k, 15 + 25 * k, 55 + 20 * k
    elseif t < 0.55 then
        local k = (t - 0.25) / 0.30
        r, g, b = 125 + 115 * k, 40 + 95 * k, 75 - 45 * k
    elseif t < 0.82 then
        local k = (t - 0.55) / 0.27
        r, g, b = 240 + 15 * k, 135 + 95 * k, 30 + 110 * k
    else
        local k = (t - 0.82) / 0.18
        r, g, b = 255, 230 + 25 * k, 140 + 110 * k
    end
    -- Subtle Doppler beaming: approaching side slightly warmer/brighter
    local boost = 1 + doppler * 0.22
    return rgb(r * boost, g * boost, b * (1 + doppler * 0.08))
end

local stars = {}
local cur_w, cur_h = 0, 0

local function init_stars(w, h)
    cur_w, cur_h = w, h
    stars = {}
    local count = floor((w * h) * 0.012)
    for i = 1, count do
        stars[i] = {
            x = math.random(0, w - 1),
            y = math.random(0, h - 1),
            phase = math.random() * 6.28318,
            speed = 0.6 + math.random() * 1.6,
            char = (math.random() < 0.3) and string.byte('*') or string.byte('.'),
        }
    end
end

init_stars(ly.width, ly.height)

local last_time = ly.clock()
local phase = 0
local cells = {}

function draw()
    local w = ly.width
    local h = ly.height
    if w < 16 or h < 10 then return end

    if w ~= cur_w or h ~= cur_h then
        init_stars(w, h)
    end

    local now = ly.clock()
    if now - last_time >= FRAME_US then
        local dt = (now - last_time) / 1000000
        if dt > 0.2 then dt = 0.2 end
        phase = phase + dt
        last_time = now

        local cx = (w - 1) * 0.5
        local cy = (h - 1) * 0.5
        -- Character cells are roughly 1:2 (width:height), normalize to circular space
        local scale = min(w * 0.5, h) * 0.92
        local aspect_x = 0.5

        -- Precompute star brightness lookup
        local star_map = {}
        for i = 1, #stars do
            local s = stars[i]
            local tw = 0.45 + 0.55 * sin(phase * s.speed + s.phase)
            if tw > 0.25 then
                star_map[s.y * w + s.x] = { s.char, rgb(120 * tw, 130 * tw, 175 * tw) }
            end
        end

        local idx = 1
        local hole_r = 0.20
        local photon_r = 0.235
        local disk_inner = 0.24
        local disk_outer = 0.88
        local tilt = 0.28 -- Accretion disk vertical compression

        for y = 0, h - 1 do
            local ny = (y - cy) / scale
            for x = 0, w - 1 do
                local nx = (x - cx) * aspect_x / scale
                local r = sqrt(nx * nx + ny * ny)
                local angle = atan2(ny, nx)

                -- Warped disk distance (gravitational lensing arch above/below)
                local dy_disk = ny / tilt
                local r_disk = sqrt(nx * nx + dy_disk * dy_disk)
                local spiral = sin(angle * 3 - r_disk * 14 + phase * 2.2) * 0.5 + 0.5
                local streak = sin(angle * 5 + r_disk * 9 - phase * 1.6) * 0.5 + 0.5
                local disk_tex = 0.55 * spiral + 0.45 * streak

                local ch = SHADE[1]
                local fg = 0x00000000

                if r < hole_r then
                    -- Event horizon shadow
                    ch = SHADE[1]
                    fg = 0x00000000
                else
                    local intensity = 0
                    -- Photon ring glow
                    local pr_dist = abs(r - photon_r)
                    if pr_dist < 0.08 then
                        local ring = (1 - pr_dist / 0.08)
                        intensity = max(intensity, ring * ring * 1.05)
                    end

                    -- Tilted accretion disk
                    if r_disk >= disk_inner and r_disk <= disk_outer then
                        local d = (r_disk - disk_inner) / (disk_outer - disk_inner)
                        local falloff = (1 - d) * (1 - d)
                        local disk_i = falloff * (0.45 + 0.55 * disk_tex)
                        -- Hide far back half slightly behind event horizon
                        if ny < 0 and r < hole_r * 1.08 then
                            disk_i = disk_i * 0.2
                        end
                        intensity = max(intensity, disk_i * 1.1)
                    end

                    -- Gravitational lensed halo arch around the event horizon
                    if r >= hole_r and r <= 0.48 then
                        local arch = 1 - (r - hole_r) / (0.48 - hole_r)
                        local arch_band = abs(nx) / max(0.001, r)
                        local lens = arch * arch * (0.25 + 0.75 * (1 - arch_band * 0.65)) * (0.6 + 0.4 * disk_tex)
                        intensity = max(intensity, lens * 0.85)
                    end

                    if intensity > 0.08 then
                        local clamped = min(1, intensity)
                        local sidx = floor(clamped * (#SHADE - 1)) + 1
                        ch = SHADE[sidx]
                        local doppler = -nx / max(0.08, r)
                        fg = ramp_color(clamped, doppler)
                    else
                        local st = star_map[y * w + x]
                        if st then
                            ch = st[1]
                            fg = st[2]
                        end
                    end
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
            local ch = cells[idx] or SHADE[1]
            local fg = cells[idx + 1] or 0x00000000
            ly.putCell(ch, fg, 0x00000000, x, y)
            idx = idx + 2
        end
    end
end
