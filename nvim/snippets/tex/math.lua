---@diagnostic disable: undefined-global
-- Math snippets: only shown and expanded inside a math zone.
local tex = require("utils.snippets.tex")

local function m(triggers, desc, nodes)
  triggers.common = vim.tbl_extend("force", tex.math, { desc = desc })
  return ms(triggers, nodes)
end

-- \name{<>}<> with one argument
local function cmd1(triggers, name, desc)
  return m(triggers, desc, fmta("\\" .. name .. "{<>}<>", { i(1), i(0) }))
end

return {
  m({ "\\frac", "frac" }, "Fraction", fmta("\\frac{<>}{<>}<>", { i(1), i(2), i(0) })),
  m({ "\\dfrac", "dfrac" }, "Display fraction", fmta("\\dfrac{<>}{<>}<>", { i(1), i(2), i(0) })),
  m({ "pdv", "\\pdv" }, "Partial derivative",
    fmta("\\pdv[<>]{<>}{<>}<>", { i(1, "1"), i(2), i(3), i(0) })),
  m({ "odv", "\\odv" }, "Ordinary derivative",
    fmta("\\odv[<>]{<>}{<>}<>", { i(1, "1"), i(2), i(3), i(0) })),
  cmd1({ "\\sqrt", "sqrt" }, "sqrt", "Square root"),
  m({ "\\sqrtt", "sqrtt" }, "n-th root", fmta("\\sqrt[<>]{<>}<>", { i(1, "1"), i(2), i(0) })),
  -- m({ "slim" }, "Single limit",
  --   fmta("\\lim_{<> \\to <>} <>(<>) <>", { i(1, "x"), i(2, "a"), i(3, "f"), rep(1), i(0) })),
  cmd1({ "\\boxed" }, "boxed", "Boxed"),
  cmd1({ "\\text" }, "text", "Text in math"),
  cmd1({ "\\mathbb" }, "mathbb", "Blackboard bold"),
  cmd1({ "\\mathrm" }, "mathrm", "Roman font"),
  cmd1({ "\\mathcal" }, "mathcal", "Calligraphic"),
  cmd1({ "\\mathfrak" }, "mathfrak", "Fraktur"),
  cmd1({ "\\mathscr" }, "mathscr", "Script"),
  cmd1({ "\\mathds" }, "mathds", "Double-struck"),
}
