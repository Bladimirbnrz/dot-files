return {
  -- This is a fork of https://github.com/let-def/texpresso.vim.git
  "bladimirbnrz/texpresso.vim",
  ft = "tex",
  config = function()
    -- Path to TeXpresso
    require('texpresso').texpresso_path = vim.fn.expand("~/.texpresso/build/texpresso")
  end,
}
