-- Extra syntax rules and highlight links on top of Vimtex's syntax.
-- Only links to standard groups (or groups derived from them at runtime) are used, so a
-- different colorscheme needs no changes here. This file runs after Vimtex's syntax/tex.vim.

-- Only on top of Vimtex's syntax: a buffer can get syntax=tex before Vimtex is loaded (e.g. the
-- oil.nvim preview sets it without a FileType event), and then Neovim's own tex syntax is used.
if vim.b.vimtex_syntax == nil then
  return
end

-- Sub/superscript braces: `a_{i}` and `b^{2}` get their braces highlighted as operators.
-- Redefining `[_^]` (a later rule wins at the same position) lets it pass on to its own group.
vim.cmd([[
  syntax match texMathSuperSub "\%#=1[_^]" contained display nextgroup=texMathSubSupArg
  call vimtex#syntax#core#new_arg('texMathSubSupArg', {
        \ 'contains': '@texClusterMath',
        \ 'matchgroup': 'matchgroup=texMathSubSupDelim',
        \ 'skipwhite': v:false,
        \})
]])


local links = {
  -- Commands
  texCmd = "TexCmdNoBold",          -- generic commands (\frac, \textbf, ...): Statement without bold
  texCmdEnv = "TexEnvCmdBold",      -- \begin, \end: Type in bold
  texEnvArgName = "TexEnvNameBold", -- environment name: PreProc in bold
  texMathEnvArgName = "TexEnvNameBold", -- same for math environments (align, equation, ...)
  texCmdItem = "Special",           -- \item
  texCmdAuthor = "Type",            -- \author
  texCmdNew = "Number",             -- \newcommand, \def, \let
  texCmdNewenv = "Number",          -- \newenvironment
  texCmdNewthm = "Number",          -- \newtheorem
  texCmdRef = "Number",             -- \label, \ref, \cite

  -- Arguments
  texRefArg = "Underlined",         -- label / reference / citation keys

  -- Custom commands (vim.g.vimtex_syntax_custom_cmds); \usection & co. follow Vimtex's \section
  texCUsectionArg = "texPartArgTitle",
  texCUsubsectionArg = "texPartArgTitle",
  texCUsubsubsectionArg = "texPartArgTitle",
  texCVspaceArg = "texLength",      -- 2mm, \baselineskip, ...
  texCHspaceArg = "texLength",

  -- Math sub/superscripts
  texMathSubSupDelim = "Operator",
  texMathSubSupArg = "texMathZone",
}

local function apply()
  -- Copy of Statement without bold, recomputed from whatever colorscheme is active
  local statement = vim.api.nvim_get_hl(0, { name = "Statement", link = false })
  statement.bold = nil
  vim.api.nvim_set_hl(0, "TexCmdNoBold", statement --[[@as vim.api.keyset.highlight]])

  -- Copy of Type in bold for \begin/\end, and of PreProc in bold for environment names
  local type = vim.api.nvim_get_hl(0, { name = "Type", link = false })
  type.bold = true
  vim.api.nvim_set_hl(0, "TexEnvCmdBold", type --[[@as vim.api.keyset.highlight]])

  local preproc = vim.api.nvim_get_hl(0, { name = "PreProc", link = false })
  preproc.bold = true
  vim.api.nvim_set_hl(0, "TexEnvNameBold", preproc --[[@as vim.api.keyset.highlight]])

  for group, target in pairs(links) do
    vim.api.nvim_set_hl(0, group, { link = target })
  end
end

apply()

-- :colorscheme clears these links, so set them again after a theme change
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("user-tex-highlights", { clear = true }),
  callback = apply,
})
