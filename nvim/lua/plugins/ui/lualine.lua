return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  event = "VeryLazy",
  config = function()
    require("lualine").setup({
      extensions = { 'oil' },
      options = {
        theme = "kanagawa",
        disabled_filetypes = { statusline = { 'oil' } },
        -- globalstatus can be enable for only one stautus line
        globalstatus = true,
      },
      sections = {
        lualine_c = {
          {
            "filename",
            path = 1, -- 0 = just filename, 1 = relative path, 2 = absolute path, 3 = ~ for home
          }
        }
      }
    })
  end,
}
