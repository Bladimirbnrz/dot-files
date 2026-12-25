---@diagnostic disable: undefined-global
-- Math autosnippets: they expand by themselves, only inside a math zone
-- and never as part of a command typed by hand (\int, \sum, \cdot, ...).
local tex = require("utils.snippets.tex")
local make_condition = require("luasnip.extras.conditions").make_condition

-- Autosnippet with a plain trigger
local function a(trig, desc, nodes, extra)
  local ctx = vim.tbl_extend("force", tex.auto_math, { trig = trig, desc = desc }, extra or {})
  return s(ctx, nodes)
end

-- Autosnippet with a Lua-pattern trigger (captures in snip.captures)
local function ap(trig, desc, nodes, extra)
  return a(trig, desc, nodes, vim.tbl_extend("force", { trigEngine = "pattern" }, extra or {}))
end

local function cap(n)
  return f(function(_, snip) return snip.captures[n] end)
end

local autosnippets = {}
local function add(snip) autosnippets[#autosnippets + 1] = snip end

-- Fractions and powers ------------------------------------------------------
add(a("ff", "Fraction", fmta("\\frac{<>}{<>}<>", { i(1), i(2), i(0) })))
add(a("fdf", "dFraction", fmta("\\dfrac{<>}{<>}<>", { i(1), i(2), i(0) })))
add(a("sp", "Superscript", fmta("^{<>}<>", { i(1), i(0) })))
add(a("__", "Subscript", fmta("_{<>}<>", { i(1), i(0) })))
add(a("sr", "Squared", t("^2")))
add(a("cb", "Cubed", t("^3")))
add(a("invs", "Inverse", t("^{-1}")))
add(a("sq", "Square root", fmta("\\sqrt{<>}<>", { i(1), i(0) })))

-- Automatic subscript: x1 -> x_1, then x_12 -> x_{12} ---------------------
add(ap("([%a%)%]%}])(%d)", "Auto subscript", { cap(1), t("_"), cap(2) }))
add(ap("([%a%)%]%}])_(%d%d)", "Auto subscript (2 digits)",
  { cap(1), t("_{"), cap(2), t("}") }))

-- Greek letters: ;a -> \alpha ------------------------------------------------
local greek = {
  a = "alpha",
  b = "beta",
  g = "gamma",
  d = "delta",
  e = "epsilon",
  z = "zeta",
  h = "eta",
  q = "theta",
  k = "kappa",
  l = "lambda",
  i = "iota",
  m = "mu",
  n = "nu",
  x = "xi",
  p = "pi",
  r = "rho",
  s = "sigma",
  t = "tau",
  f = "phi",
  c = "chi",
  y = "psi",
  w = "omega",
  G = "Gamma",
  D = "Delta",
  Q = "Theta",
  L = "Lambda",
  X = "Xi",
  P = "Pi",
  S = "Sigma",
  F = "Phi",
  Y = "Psi",
  W = "Omega",
  ve = "varepsilon",
  vf = "varphi",
}
-- Allos ',q' immediately after a command (\sin,q), but not after x, y.
local greek_ok = make_condition(function(line_to_cursor, trigger)
  local before = line_to_cursor:sub(1, - #trigger - 1)
  if before:match("\\%a+$") then return true end -- \sin,q
  return not before:match("[%w_\\]$")            -- ni x,y ni \,q
end)

local greek_cmds = {}
for key, name in pairs(greek) do
  add(a("," .. key, "\\" .. name, t("\\" .. name),
    { wordTrig = false, condition = tex.in_math * greek_ok }))
  greek_cmds["\\" .. name] = true
end

-- Decorations (postfix): xbar -> \bar{x}, \alphahat -> \hat{\alpha} ----------
-- After a Greek command only (so \widehat or \overbar typed by hand stay as they are).
local after_greek = make_condition(function(_, _, captures)
  return captures ~= nil and greek_cmds[captures[1]] == true
end)
local decorations = { bar = "bar", hat = "hat", vec = "vec", dot = "dot", ddot = "ddot", tld = "tilde" }
for trig, cmd in pairs(decorations) do
  local prio = trig == "ddot" and 1100 or 1000 -- xddot must win over the `dot` of "ddot"
  add(ap("(%a)" .. trig, "\\" .. cmd .. " (postfix)",
    { t("\\" .. cmd .. "{"), cap(1), t("}") }, { priority = prio }))
  add(ap("(\\%a+)" .. trig, "\\" .. cmd .. " (postfix, Greek)",
    { t("\\" .. cmd .. "{"), cap(1), t("}") },
    { priority = prio + 10, condition = tex.in_math * after_greek }))
end

-- Delimiters: lr( -> \left( \right) ------------------------------------------
-- nvim-autopairs doesn't pair ( [ { right after `lr` in tex (lua/plugins/tools/autopairs.lua).
local delims = {
  { "(", "\\left(",   "\\right)" },
  { "[", "\\left[",   "\\right]" },
  { "{", "\\left\\{", "\\right\\}" },
  { "|", "\\left|",   "\\right|" },
}
for _, d in ipairs(delims) do
  local trig, open, close = d[1], d[2], d[3]
  add(a("lr" .. trig, open .. " " .. close, { t(open .. " "), i(1), t(" " .. close), i(0) }))
end

-- Big operators ---------------------------------------------------------------
add(a("sum", "Sum", fmta("\\sum_{<>}^{<>} <>", { i(1, "i=1"), i(2, "n"), i(0) })))
add(a("prod", "Product", fmta("\\prod_{<>}^{<>} <>", { i(1, "i=1"), i(2, "n"), i(0) })))
add(a("int", "Integral", fmta("\\int_{<>}^{<>} <> \\, d<>", { i(1, "a"), i(2, "b"), i(3), i(4, "x") })))
add(a("lim", "Limit", fmta("\\lim_{<>} <>", { i(1, "n \\to \\infty"), i(0) })))

return {}, autosnippets
