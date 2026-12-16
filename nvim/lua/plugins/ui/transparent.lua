return {
  "xiyaowong/transparent.nvim",
  config = function()
    -- Plugin defaults + BlinkCmpMenu, keeping the cursor line and status line opaque
    require("transparent").setup({
      extra_groups = { "BlinkCmpMenu" },
      exclude_groups = { "CursorLine", "StatusLine", "StatusLineNC" },
    })
  end
}
