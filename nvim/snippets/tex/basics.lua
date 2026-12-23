---@diagnostic disable: undefined-global
local tex = require("utils.snippets.tex")

-- Preamble-only snippet with one or more triggers
local function pre(triggers, desc, nodes)
  triggers.common = vim.tbl_extend("force", tex.preamble, { desc = desc })
  return ms(triggers, nodes)
end

local function cmd1(name, desc)
  return pre({ "\\" .. name }, desc, fmta("\\" .. name .. "{<>}<>", { i(1), i(0) }))
end

return {
  pre({ "\\usepackage" }, "Add a usepackage", fmta("\\usepackage{<>}", { i(1) })),
  -- Anywhere: also used inside math (pmatrix, cases, ...)
  ms({ "begin", "\\begin", common = { desc = "Environment" } },
    fmta("\\begin{<>}\n\t<>\n\\end{<>}", { i(1), i(0), rep(1) })),
  cmd1("author", "Author"),
  cmd1("date", "Date"),
  cmd1("title", "Title"),
  pre({ "DeclareMathOperator", "\\DeclareMathOperator" }, "Declare math operator",
    fmta("\\DeclareMathOperator{<>}{<>}<>", { i(1), i(2), i(0) })),
}
