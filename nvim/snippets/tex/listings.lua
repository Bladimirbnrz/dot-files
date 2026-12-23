---@diagnostic disable: undefined-global
-- Code listings: only in the body (not in math nor in the preamble).
local tex = require("utils.snippets.tex")

local function body(triggers, desc, nodes)
  triggers.common = vim.tbl_extend("force", tex.body, { desc = desc })
  return ms(triggers, nodes)
end

return {
  body({ "\\pycode", "pycode" }, "Insert Python code given a path",
    fmta("\\pycode[label=<>, codetitle=<>]{<>}<>", { i(1), i(2), i(3, "path"), i(0) })),
  body({ "\\fcode", "fcode" }, "Insert F90 code given a path",
    fmta("\\fcode[label=<>, codetitle=<>]{<>}<>", { i(1), i(2), i(3, "path"), i(0) })),
  body({ "codeoutput", "\\codeoutput" }, "Insert an output code given a path",
    fmta("\\codeoutput{<>}{<>}<>", { i(1), i(2, "path"), i(0) })),
}
