-- (setup.run) Four weeks of generated AH prices, relative to the sandbox clock, for five watched trade goods.
-- Every 3 hours, with a weekly pattern (Tuesday morning cheap, Saturday evening dear) and a little noise.
local now = math.floor(time() / 3600)
local start = now - 28 * 24
local function weekly(h)
    local t = date("*t", h * 3600)
    if t.wday == 3 and t.hour >= 8 and t.hour < 12 then return 0.9 end
    if t.wday == 7 and t.hour >= 20 then return 1.1 end
    return 1
end
local function noise(h) return 1 + (((h * 7919) % 97) / 97 - 0.5) * 0.04 end
local function series(level, extra, nowFactor)
    local parts = {}
    for h = start, now - 3, 3 do
        parts[#parts + 1] = ("%d,%d,%d,"):format(h, math.floor(level(h) * weekly(h) * extra(h) * noise(h)), 200)
    end
    parts[#parts + 1] = ("%d,%d,%d,"):format(now, math.floor(level(now) * weekly(now) * nowFactor), 150)
    return table.concat(parts, ";")
end
local function flat() return 2000 end
local function none() return 1 end
local function weeks(h) return (h - now) / 168 end
local function falling(h) return 2000 * 0.92 ^ weeks(h) end   -- -8% a week
local function rising(h) return 2000 * 1.06 ^ weeks(h) end    -- +6% a week
local function dips(h) return ((h - start + 42) % 81) < 6 and 0.85 or 1 end   -- a -15% dip every 81 hours (drifts across the week), gone 6 h later
local function spikes(h) return ((h - start + 42) % 81) < 6 and 1.15 or 1 end

AuctionTidesDB.realms[GetRealmName() .. "-" .. UnitFactionGroup("player")] = {
    series = {
        [2589] = series(flat, dips, 0.86),       -- Linen Cloth: steady market, dips recover, a dip now
        [2592] = series(falling, none, 0.88),    -- Wool Cloth: falling 8% a week, a dip now
        [2770] = series(rising, none, 0.88),     -- Copper Ore: rising 6% a week, a dip now
        [4306] = series(falling, none, 1.0),     -- Silk Cloth: falling, priced right on its trend
        [2672] = series(flat, spikes, 1.15),     -- Stringy Wolf Meat: a spike now; earlier spikes faded
    },
    scans = { { time() - 600, "full", 5, 5 } },
}
