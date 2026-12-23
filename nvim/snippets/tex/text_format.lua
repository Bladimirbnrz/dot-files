---@diagnostic disable: undefined-global
-- Text formatting: only outside math (inside math use \text, \mathrm, ...).
local tex = require("utils.snippets.tex")

local function txt(triggers, desc, nodes)
  triggers.common = vim.tbl_extend("force", tex.text, { desc = desc })
  return ms(triggers, nodes)
end

local function fmt1(triggers, name, desc)
  return txt(triggers, desc, fmta("\\" .. name .. "{<>}<>", { i(1), i(0) }))
end

return {
  fmt1({ "bf", "\\textbf" }, "textbf", "Bold text"),
  fmt1({ "it", "\\textit" }, "textit", "Italic text"),
  fmt1({ "tt", "\\texttt" }, "texttt", "Monospaced text"),
  fmt1({ "textsf", "\\textsf" }, "textsf", "Sans-serif text"),
  fmt1({ "textrm", "\\textrm" }, "textrm", "Roman text"),
  fmt1({ "textsc", "\\textsc" }, "textsc", "Small caps"),
  fmt1({ "underline", "\\underline" }, "underline", "Underline"),
  fmt1({ "emph", "\\emph" }, "emph", "Emphasize"),
  txt({ "textcolor", "\\textcolor" }, "Text color", fmta("\\textcolor{<>}{<>}", { i(1), i(2) })),
}
