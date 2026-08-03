-- Data for fig-yoy-echo: a weekly level series with strong annual
-- seasonality and one genuine collapse, and its 52-week log difference.
-- The transformation removes the seasonal pattern without a model but
-- converts the collapse into trailing-year units -- and echoes it, with the
-- opposite sign, exactly 52 weeks later.

local F = dofile("factor.lua")

local n    = 208            -- four years of weeks
local seed = 20260827

local z = F.gaussians(n, seed)

-- log level: trend + annual seasonal (two harmonics) + collapse + noise
local collapse = {}
for t = 1, n do
  local c
  if     t < 104 then c = 0
  elseif t < 108 then c = -0.35 * (t - 104) / 4          -- four-week collapse
  elseif t < 116 then c = -0.35                          -- eight weeks at bottom
  elseif t < 132 then c = -0.35 + 0.30 * (t - 116) / 16  -- partial recovery
  else                c = -0.05 end                      -- small permanent loss
  collapse[t] = c
end

local loglvl = {}
for t = 1, n do
  local w = 2 * math.pi * (t - 1) / 52
  loglvl[t] = 4.60 + 0.0012 * t
            + 0.10 * math.sin(w) + 0.05 * math.sin(2 * w + 0.9)
            + collapse[t]
            + 0.012 * z[t]
end

local level, yoy = {}, {}
for t = 1, n do
  level[t] = math.exp(loglvl[t])
  if t > 52 then yoy[t] = 100 * (loglvl[t] - loglvl[t - 52]) end
end

F.macro("nwYoLevel", F.coords(level))
F.macro("nwYoYoy",   F.coords(yoy, 53, n))
