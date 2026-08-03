-- Data for fig-comovement: eight standardized series sharing one factor.
-- Seven load substantially; the last barely loads at all, which is the
-- figure's counterexample.

local F = dofile("factor.lua")

local n    = 120
local seed = 20260803

local f = F.factor(n, seed)
F.macro("nwCmFactor", F.coords(f))

local lambdas = {0.90, 0.85, 0.80, 0.72, 0.66, 0.58, 0.50, 0.08}
for i, lam in ipairs(lambdas) do
  local x = F.series(f, lam, seed + 101 * i)
  F.macro("nwCmS" .. string.char(64 + i), F.coords(x))  -- nwCmSA .. nwCmSH
end
