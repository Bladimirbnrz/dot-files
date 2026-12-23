---@diagnostic disable: undefined-global
local tex = require("utils.snippets.tex")

return {
  -- Only in the body
  ms({ "figure", "\\figure", common = vim.tbl_extend("force", tex.body, { desc = "Figure environment" }) },
    fmta("\\begin{figure}[<>]\n\t\\includegraphics[width=<>\\textwidth]{<>}\n\\end{figure}",
      { i(1), i(2), i(3) })),
  -- Anywhere: also used inside TikZ nodes
  s({ trig = "\\includegraphics", desc = "Include graphics" },
    fmta("\\includegraphics[width=<>\\textwidth]{<>}", { i(1), i(2) })),
  -- Only inside figure or table
  s(vim.tbl_extend("force", tex.float, { trig = "\\caption", desc = "Caption" }),
    fmta("\\caption{<>}", { i(1) })),
}
