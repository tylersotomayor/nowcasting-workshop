-- Data for fig-outage: the local level filter run through a gap in the data.
-- Kept in a .lua file rather than inline \directlua so that TeX never has to
-- read Lua's # and % as catcoded characters.

local K = dofile("kalman.lua")

local n        = 60
local sig_eta  = 0.32          -- q = 0.1024, so Kbar is about 0.27
local sig_eps  = 1.0
local gap_lo   = 26
local gap_hi   = 40
local seed     = 20260730

local alpha, y = K.simulate(n, sig_eta, sig_eps, seed)

local obs = {}
for t = 1, n do obs[t] = not (t >= gap_lo and t <= gap_hi) end

local ap, Pp, af, Pf, gain = K.filter(y, obs, sig_eta, sig_eps, 0.0, 10.0)

-- observations, split either side of the gap so the marks simply stop
K.macro("nwOutObsA",  K.coords(y, 1, gap_lo - 1))
K.macro("nwOutObsB",  K.coords(y, gap_hi + 1, n))
K.macro("nwOutAlpha", K.coords(alpha, 1, n))
K.macro("nwOutFilt",  K.coords(af, 1, n))
K.macro("nwOutHi",    K.band(af, Pf,  2, 1, n))
K.macro("nwOutLo",    K.band(af, Pf, -2, 1, n))

-- the gain is undefined inside the gap: two segments, not one line through zero
K.macro("nwOutGainA", K.coords(gain, 1, gap_lo - 1))
K.macro("nwOutGainB", K.coords(gain, gap_hi + 1, n))

-- steady-state gain from eq-steady
local q     = (sig_eta * sig_eta) / (sig_eps * sig_eps)
local pibar = (q + math.sqrt(q * q + 4 * q)) / 2
local kbar  = pibar / (pibar + 1)
K.macro("nwOutKbar",  string.format("%.4f", kbar))
K.macro("nwOutKpost", string.format("%.2f", gain[gap_hi + 1]))
K.macro("nwOutGapLo", tostring(gap_lo))
K.macro("nwOutGapHi", tostring(gap_hi))
K.macro("nwOutN",     tostring(n))
