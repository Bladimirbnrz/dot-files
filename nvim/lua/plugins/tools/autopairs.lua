return {
  "windwp/nvim-autopairs",
  event = "InsertEnter",
  config = function()
    require("nvim-autopairs").setup({
      check_ts = true,                                         -- enable treesitter integration (better pairing in complex syntaxes)
      disable_filetype = { "TelescopePrompt", "vim", "help" }, -- disable in these filetypes
      map_cr = true,                                           -- map <CR> to confirm pairs (Enter behavior)
      map_bs = true,                                           -- map Backspace to delete pairs
    })

    -- LaTeX: don't pair after `lr`, so the autosnippets lr( lr[ lr{ (snippets/tex/math_auto.lua)
    -- expand to \left( \right) without an extra closing char.
    local npairs = require("nvim-autopairs")
    local not_after_lr = require("nvim-autopairs.conds").not_before_regex("lr", 2)
    for _, char in ipairs({ "(", "[", "{" }) do
      for _, rule in ipairs(npairs.get_rules(char)) do
        rule:with_pair(function(opts)
          if vim.bo.filetype == "tex" then
            return not_after_lr(opts)
          end
        end)
      end
    end
  end,
}
