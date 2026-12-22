-- Conditions for the LaTeX snippets (snippets/tex/*.lua).
-- Only the snippet files that `require` this module see them.
local make_condition = require("luasnip.extras.conditions").make_condition

local M = {}

-- Inside a math zone ($...$, \[...\], equation, align, ...), according to Vimtex's syntax.
M.in_math = make_condition(function()
  local ok, res = pcall(vim.fn["vimtex#syntax#in_mathzone"])
  return ok and res == 1
end)

-- Outside a math zone.
M.in_text = -M.in_math

-- Inside \begin{name} ... \end{name} (also name*), using Vimtex. Nested environments count.
-- `names` is one name or a list of names (inside any of them).
function M.in_env(names)
  if type(names) == "table" then
    names = [[\%(]] .. table.concat(names, [[\|]]) .. [[\)]] -- a single search for all of them
  end
  return make_condition(function()
    local ok, pos = pcall(vim.fn["vimtex#env#is_inside"], names)
    return ok and pos[1] > 0
  end)
end

M.in_tikz = M.in_env("tikzpicture")
-- Environments where \caption makes sense (also their * versions)
M.in_float = M.in_env({ "figure", "table", "subfigure", "subtable", "wrapfigure", "wraptable" })

-- Preamble: there is a \begin{document} after the cursor.
-- False in files without \begin{document} (e.g. chapters loaded with \input).
M.in_preamble = make_condition(function()
  return vim.fn.search([[\\begin\s*{document}]], "nW") > 0
end)

-- Body: normal text, neither in math nor in the preamble.
M.in_body = M.in_text * -M.in_preamble

-- Ready-made contexts: use them as `common` in `ms` or merge them into the context of `s`.
-- `condition` gates the expansion and `show_condition` hides the snippet in blink's menu.
M.math = { condition = M.in_math, show_condition = M.in_math }
M.text = { condition = M.in_text, show_condition = M.in_text }
M.tikz = { condition = M.in_tikz, show_condition = M.in_tikz }
M.float = { condition = M.in_float, show_condition = M.in_float }
M.preamble = { condition = M.in_preamble, show_condition = M.in_preamble }
M.body = { condition = M.in_body, show_condition = M.in_body }

-- The trigger is not part of a command: no `\` + letters right before it.
-- So \int, \sum, \cdot, \widehat, ... typed by hand are never rewritten.
M.no_command = make_condition(function(line_to_cursor, matched_trigger)
  local before = line_to_cursor:sub(1, #line_to_cursor - #(matched_trigger or ""))
  return not before:match("\\%a*$")
end)

-- Context for math autosnippets. wordTrig = false: they also fire right after a letter (xbar, x1).
M.auto_math = { condition = M.in_math * M.no_command, wordTrig = false }

return M
