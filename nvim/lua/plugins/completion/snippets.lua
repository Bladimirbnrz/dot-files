return {
  {
    "L3MON4D3/LuaSnip",
    version = "v2.*",
    -- install jsregexp (optional!).
    build = "make install_jsregexp",
    config = function()
      require("luasnip.loaders.from_vscode").lazy_load({
        paths = { "./snippets" }
      })
      -- Lua snippets (only *.lua files) live in the same folder, e.g. snippets/tex/math.lua
      require("luasnip.loaders.from_lua").lazy_load({
        paths = { "./snippets" }
      })
      require("luasnip").setup({
        update_events = "TextChanged,TextChangedI",
        enable_autosnippets = true,
      })
    end
  }
}
