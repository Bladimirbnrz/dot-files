---@diagnostic disable: undefined-global
-- Sectioning: only in the body (not in math nor in the preamble).
local tex = require("utils.snippets.tex")

local function sec(name, desc)
  return ms({ name, "\\" .. name, common = vim.tbl_extend("force", tex.body, { desc = desc }) },
    fmta("\\" .. name .. "{<>}", { i(1) }))
end

return {
  sec("section", "Section"),
  sec("subsection", "Subsection"),
  sec("subsubsection", "Subsubsection"),
  sec("section*", "Section*"),
  sec("subsection*", "Subsection*"),
  sec("subsubsection*", "Subsubsection*"),
  sec("usection", "No-index section"),
  sec("usubsection", "No-index subsection"),
  sec("usubsubsection", "No-index subsubsection"),
}
