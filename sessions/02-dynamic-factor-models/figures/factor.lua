-- ————— One-factor panel utilities for the Session 2 figures —————
-- Everything here is deterministic: the noise comes from a fixed-seed integer
-- LCG, so the same figures come out of every build on every machine. No data
-- files, no network.
--
--   x_{it} = lambda_i f_t + e_{it},   e_{it} ~ N(0, 1 - lambda_i^2)

local M = {}

-- Park-Miller style LCG, then Box-Muller. Integer state, so it is exactly
-- reproducible regardless of the platform's float behaviour.
local function uniforms(n, seed)
  local s = seed % 2147483648
  local u = {}
  for i = 1, n do
    s = (1103515245 * s + 12345) % 2147483648
    u[i] = (s + 0.5) / 2147483648
  end
  return u
end

function M.gaussians(n, seed)
  local m = n + (n % 2)
  local u = uniforms(m, seed)
  local z = {}
  for i = 1, m, 2 do
    local r = math.sqrt(-2 * math.log(u[i]))
    local th = 2 * math.pi * u[i + 1]
    z[i] = r * math.cos(th)
    z[i + 1] = r * math.sin(th)
  end
  return z
end

--- A stylized activity factor: a slow cycle with one recession-shaped dip
--- plus a little AR(1) noise. Roughly unit variance over the sample.
function M.factor(n, seed)
  local z = M.gaussians(n, seed)
  local f = {}
  local ar = 0
  for t = 1, n do
    ar = 0.7 * ar + 0.35 * z[t]
    f[t] = 1.05 * math.sin(2 * math.pi * t / (0.75 * n))
         - 2.1 * math.exp(-((t - 0.58 * n) / (0.075 * n))^2)
         + ar
  end
  return f
end

--- One observed series: loading times factor plus idiosyncratic noise scaled
--- so the series has approximately unit variance.
function M.series(f, lambda, seed)
  local n = #f
  local z = M.gaussians(n, seed)
  local sig = math.sqrt(math.max(1 - lambda * lambda, 0))
  local x = {}
  for t = 1, n do x[t] = lambda * f[t] + sig * z[t] end
  return x
end

-- ————— emitting pgfplots coordinate lists —————

--- Coordinates (t, v[t]) for t in [lo, hi], skipping nil entries.
function M.coords(v, lo, hi, f)
  local out = {}
  for t = (lo or 1), (hi or #v) do
    local x = v[t]
    if x ~= nil then
      out[#out + 1] = string.format("(%d,%.5f)", t, f and f(x) or x)
    end
  end
  return table.concat(out, " ")
end

--- Coordinates for mean +/- k standard deviations.
function M.band(mean, var, k, lo, hi)
  local out = {}
  for t = (lo or 1), (hi or #mean) do
    if mean[t] ~= nil then
      out[#out + 1] = string.format("(%d,%.5f)",
        t, mean[t] + k * math.sqrt(var[t]))
    end
  end
  return table.concat(out, " ")
end

--- Define a TeX macro holding a coordinate list.
function M.macro(name, body)
  token.set_macro(name, body, "global")
end

return M
