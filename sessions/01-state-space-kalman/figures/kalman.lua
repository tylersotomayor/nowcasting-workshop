-- ————— Local level model: simulate, filter, smooth —————
-- Used by the Session 1 figures. Everything here is deterministic: the noise
-- comes from a fixed-seed integer LCG, so the same figures come out of every
-- build on every machine. No data files, no network.
--
--   alpha_{t+1} = alpha_t + eta_t,    eta_t ~ N(0, sig_eta^2)
--   y_t         = alpha_t + eps_t,    eps_t ~ N(0, sig_eps^2)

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

--- Simulate a path of the local level model.
function M.simulate(n, sig_eta, sig_eps, seed)
  local ze = M.gaussians(n, seed)          -- state shocks
  local zo = M.gaussians(n, seed + 7919)   -- measurement noise
  local alpha, y = {}, {}
  local a = 0
  for t = 1, n do
    alpha[t] = a
    y[t] = a + sig_eps * zo[t]
    a = a + sig_eta * ze[t]
  end
  return alpha, y
end

--- Kalman filter. `obs[t]` false means y_t is missing: the update step is
--- skipped and the period contributes only a prediction.
--- Returns predicted (ap, Pp), filtered (af, Pf) and the gain K.
function M.filter(y, obs, sig_eta, sig_eps, a1, P1)
  local n = #y
  local ap, Pp, af, Pf, K = {}, {}, {}, {}, {}
  local a, P = a1, P1
  for t = 1, n do
    ap[t], Pp[t] = a, P
    if obs[t] then
      local F = P + sig_eps * sig_eps
      K[t] = P / F
      a = a + K[t] * (y[t] - a)
      P = P * (1 - K[t])
    else
      K[t] = nil                                   -- undefined, not zero
    end
    af[t], Pf[t] = a, P
    P = P + sig_eta * sig_eta                      -- predict: T = 1
  end
  return ap, Pp, af, Pf, K
end

--- Rauch-Tung-Striebel smoother. For the local level T = 1, so the predicted
--- mean a_{t+1|t} is just a_{t|t} and P_{t+1|t} = P_{t|t} + sig_eta^2.
function M.smooth(af, Pf, sig_eta)
  local n = #af
  local as, Ps = {}, {}
  as[n], Ps[n] = af[n], Pf[n]
  for t = n - 1, 1, -1 do
    local Ppred = Pf[t] + sig_eta * sig_eta
    local J = Pf[t] / Ppred
    as[t] = af[t] + J * (as[t + 1] - af[t])
    Ps[t] = Pf[t] + J * J * (Ps[t + 1] - Ppred)
  end
  return as, Ps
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
    out[#out + 1] = string.format("(%d,%.5f)", t, mean[t] + k * math.sqrt(var[t]))
  end
  return table.concat(out, " ")
end

--- Define a TeX macro holding a coordinate list.
function M.macro(name, body)
  token.set_macro(name, body, "global")
end

return M
