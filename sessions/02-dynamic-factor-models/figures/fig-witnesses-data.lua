-- Data for fig-witnesses: posterior standard deviation of the factor as
-- witnesses are added, for independent and equicorrelated idiosyncratic
-- noise. Anchor values lambda = 0.8, sig_e^2 = 0.36, rho_e = 0.25.

local F = dofile("factor.lua")

local lam2 = 0.64
local sig2 = 0.36
local rho  = 0.25
local info = lam2 / sig2            -- one independent witness: 16/9

local indep, corr = {}, {}
for N = 1, 40 do
  indep[#indep + 1] = string.format("(%d,%.5f)",
    N, math.sqrt(1 / (1 + N * info)))
  corr[#corr + 1] = string.format("(%d,%.5f)",
    N, math.sqrt(1 / (1 + N * info / (1 + (N - 1) * rho))))
end
F.macro("nwWiIndep", table.concat(indep, " "))
F.macro("nwWiCorr",  table.concat(corr, " "))

-- the floor: infinitely many equicorrelated witnesses = 1/rho independent
local floor = math.sqrt(1 / (1 + info / rho))
F.macro("nwWiFloor", string.format("%.5f", floor))
