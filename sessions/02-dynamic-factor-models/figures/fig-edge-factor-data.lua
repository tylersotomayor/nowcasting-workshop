-- Data for fig-edge-factor: a one-factor, two-series model filtered through
-- a ragged edge. Series 1 (loading 0.9) stops reporting after week 52;
-- series 2 (loading 0.6) after week 58; the last two weeks have no data.
-- The static per-period estimate exists only on complete rows; the filter
-- continues to the end with a widening band.

local F = dofile("factor.lua")

local n       = 60
local a       = 0.9                     -- factor AR(1)
local qvar    = 1 - a * a
local lam     = {0.9, 0.6}
local sig2    = {1 - 0.81, 1 - 0.36}    -- 0.19, 0.64
local last    = {52, 58}                -- last reported week per series
local seed    = 20260831

-- simulate the factor and the two series
local zf = F.gaussians(n, seed)
local z1 = F.gaussians(n, seed + 211)
local z2 = F.gaussians(n, seed + 421)
local f, x1, x2 = {}, {}, {}
local fv = zf[1]
for t = 1, n do
  f[t]  = fv
  x1[t] = lam[1] * fv + math.sqrt(sig2[1]) * z1[t]
  x2[t] = lam[2] * fv + math.sqrt(sig2[2]) * z2[t]
  fv = a * fv + math.sqrt(qvar) * zf[t]
end

-- static per-period estimate on complete rows: precision-weighted average
local info = lam[1]^2 / sig2[1] + lam[2]^2 / sig2[2]
local static = {}
for t = 1, math.min(last[1], last[2]) do
  static[t] = (lam[1] / sig2[1] * x1[t] + lam[2] / sig2[2] * x2[t]) / (1 + info)
end

-- Kalman filter with per-period row selection
local af, Pf = {}, {}
local ap, Pp = 0, 1
for t = 1, n do
  local have1 = t <= last[1]
  local have2 = t <= last[2]
  local m, P = ap, Pp
  if have1 and have2 then
    -- 2x2 innovation covariance, closed-form inverse
    local F11 = lam[1]^2 * Pp + sig2[1]
    local F22 = lam[2]^2 * Pp + sig2[2]
    local F12 = lam[1] * lam[2] * Pp
    local det = F11 * F22 - F12 * F12
    local v1  = x1[t] - lam[1] * ap
    local v2  = x2[t] - lam[2] * ap
    local k1  = Pp * (lam[1] * F22 - lam[2] * F12) / det
    local k2  = Pp * (lam[2] * F11 - lam[1] * F12) / det
    m = ap + k1 * v1 + k2 * v2
    P = (1 - k1 * lam[1] - k2 * lam[2]) * Pp
  elseif have2 then
    local Fv = lam[2]^2 * Pp + sig2[2]
    local K  = Pp * lam[2] / Fv
    m = ap + K * (x2[t] - lam[2] * ap)
    P = (1 - K * lam[2]) * Pp
  end
  af[t], Pf[t] = m, P
  ap, Pp = a * m, a * a * P + qvar
end

F.macro("nwEdTrue",   F.coords(f))
F.macro("nwEdStatic", F.coords(static))
F.macro("nwEdFilt",   F.coords(af))
F.macro("nwEdHi",     F.band(af, Pf,  2))
F.macro("nwEdLo",     F.band(af, Pf, -2))
F.macro("nwEdRag",    tostring(math.min(last[1], last[2]) + 1))
F.macro("nwEdN",      tostring(n))
