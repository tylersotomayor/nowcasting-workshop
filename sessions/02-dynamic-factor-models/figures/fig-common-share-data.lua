-- Data for fig-common-share: the same factor read through a high common
-- share (0.9) and a low one (0.2).

local F = dofile("factor.lua")

local n    = 120
local seed = 20260811

local f = F.factor(n, seed)
F.macro("nwCsFactor", F.coords(f))

F.macro("nwCsHigh", F.coords(F.series(f, math.sqrt(0.9), seed + 331)))
F.macro("nwCsLow",  F.coords(F.series(f, math.sqrt(0.2), seed + 733)))
