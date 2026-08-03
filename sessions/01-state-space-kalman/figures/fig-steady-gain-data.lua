-- Data for fig-steady-gain: the steady-state gain of eq-steady,
--   pibar = (q + sqrt(q^2 + 4q))/2,   Kbar = pibar/(pibar + 1),
-- sampled on a log grid in q, plus the sqrt(q) small-q reference and the four
-- values q in {0.01, 0.1, 1, 10} that Exercise 5 asks for.

local function kbar(q)
  local pibar = (q + math.sqrt(q * q + 4 * q)) / 2
  return pibar / (pibar + 1)
end

local function logcurve(lo, hi, m, f)
  local out = {}
  for i = 0, m do
    local e = lo + (hi - lo) * i / m
    local q = 10 ^ e
    out[#out + 1] = string.format("(%.6f,%.5f)", q, f(q))
  end
  return table.concat(out, " ")
end

token.set_macro("nwKcurve", logcurve(-3, 2, 400, kbar), "global")
token.set_macro("nwKsqrt",  logcurve(-3, -0.6, 120, math.sqrt), "global")

local marks = {}
for _, q in ipairs({0.01, 0.1, 1, 10}) do
  marks[#marks + 1] = string.format("(%.4f,%.5f)", q, kbar(q))
end
token.set_macro("nwKmarks", table.concat(marks, " "), "global")

-- the labelled value at q = 1 is 1/phi
token.set_macro("nwKone", string.format("%.3f", kbar(1)), "global")
