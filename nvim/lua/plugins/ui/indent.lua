-- > Format for indent lines
return {
  "nvimdev/indentmini.nvim",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    require("indentmini").setup({
      char = "▏", -- You can use "▏", "╎", "┆", etc.
      -- "tex": scanning for the current indent block walks the whole file per key when most lines
      -- have no indent (LaTeX), which made long documents lag
      exclude = { "help", "lazy", "mason", "tex" },
      minlevel = 2,
    })

    --Highlight settings
    vim.cmd.highlight("default link IndentLine Comment")
    vim.cmd.highlight("IndentLineCurrent guifg=#C8C093")
  end,
}
