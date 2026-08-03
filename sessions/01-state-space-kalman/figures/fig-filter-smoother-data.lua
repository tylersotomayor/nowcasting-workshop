-- Data for fig-filter-smoother: the same simulated episode as fig-outage, but
-- with no gap, run through the filter and then the RTS smoother. The lower
-- panel carries the two standard deviations, which is P_{t|n} <= P_{t|t}.

local K = dofile("kalman.lua")

local n       = 60
local sig_eta = 0.32
local sig_eps = 1.0
local seed    = 20260730       -- same seed as fig-outage: same episode

local alpha, y = K.simulate(n, sig_eta, sig_eps, seed)

local obs = {}
for t = 1, n do obs[t] = true end

local ap, Pp, af, Pf, gain = K.filter(y, obs, sig_eta, sig_eps, 0.0, 10.0)
local as, Ps = K.smooth(af, Pf, sig_eta)

local function sd(v) return math.sqrt(v) end

K.macro("nwFsAlpha",   K.coords(alpha, 1, n))
K.macro("nwFsObs",     K.coords(y, 1, n))

K.macro("nwFsFilt",    K.coords(af, 1, n))
K.macro("nwFsFiltHi",  K.band(af, Pf,  2, 1, n))
K.macro("nwFsFiltLo",  K.band(af, Pf, -2, 1, n))

K.macro("nwFsSmooth",  K.coords(as, 1, n))
K.macro("nwFsSmoothHi", K.band(as, Ps,  2, 1, n))
K.macro("nwFsSmoothLo", K.band(as, Ps, -2, 1, n))

K.macro("nwFsSdFilt",   K.coords(Pf, 1, n, sd))
K.macro("nwFsSdSmooth", K.coords(Ps, 1, n, sd))
K.macro("nwFsN",        tostring(n))
