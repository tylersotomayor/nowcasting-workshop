-- Data for fig-rotation: one series' fitted common component (identical in
-- every panel) under three observationally equivalent loading/factor pairs.

local F = dofile("factor.lua")

local n    = 90
local seed = 20260819

local f = F.factor(n, seed)
local lam = 0.8

local fit, half, neg = {}, {}, {}
for t = 1, n do
  fit[t]  = lam * f[t]     -- common component: the same in all three panels
  half[t] = f[t] / 2
  neg[t]  = -f[t]
end

F.macro("nwRoFit",  F.coords(fit))
F.macro("nwRoF",    F.coords(f))
F.macro("nwRoHalf", F.coords(half))
F.macro("nwRoNeg",  F.coords(neg))
