---@diagnostic disable: undefined-global
-- Snippets that open a math zone: only shown and expanded outside math.
local tex = require("utils.snippets.tex")

local function txt(trig, desc, nodes)
  return s(vim.tbl_extend("force", tex.text, { trig = trig, desc = desc }), nodes)
end

local function env(name, desc)
  return txt(name, desc, fmta("\\begin{" .. name .. "}\n\t<>\n\\end{" .. name .. "}", { i(0) }))
end

return {
  txt("mil", "Math in line", fmta("$ <> $<>", { i(1), i(0) })),
  txt("mib", "Math in block", fmta("\\[\n\t<>\n\\]\n<>", { i(1), i(0) })),
  env("equation", "Equation"),
  env("equation*", "Equation*"),
  env("align", "Align"),
  env("align*", "Align*"),
}, {
  -- Autosnippets (only outside math): mk -> $ $, md -> \[ \]
  s({ trig = "mk", desc = "Math in line (auto)", condition = tex.in_text },
    fmta("$ <> $<>", { i(1), i(0) })),
  s({ trig = "md", desc = "Math in block (auto)", condition = tex.in_text },
    fmta("\\[\n\t<>\n\\]\n<>", { i(1), i(0) })),
}
