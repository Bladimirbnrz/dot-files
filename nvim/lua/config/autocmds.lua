-- ========= FileType TS-Highlighting =========--
local M = {}
vim.api.nvim_create_autocmd('FileType', {

  pattern = { "python", "c" }, -- langs you want to install automatically

  callback = function(ev)
    local ts = require("nvim-treesitter")

    local lang = vim.treesitter.language.get_lang(ev.match)

    if not lang then return end

    if vim.tbl_contains(ts.get_installed(), lang) then
      vim.treesitter.start(ev.buf, lang)
    elseif vim.tbl_contains(ts.get_available(), lang) then
      ts.install(lang):await(function()
        -- the buffer may have been closed while the parser was installing
        if vim.api.nvim_buf_is_valid(ev.buf) then
          vim.treesitter.start(ev.buf, lang)
        end
      end)
    end
  end,
})


--========= Spell =========--
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "tex", "plaintex", "markdown" },
  callback = function()
    vim.opt_local.spell = true
    vim.opt_local.spelllang = { "es", "en" }
  end,
})


--=========Show/Hide Diagnostics on Insert(Enter/Leave) =========--
vim.api.nvim_create_autocmd("InsertEnter", {
  callback = function()
    vim.diagnostic.hide(nil, 0)
  end,
})

vim.api.nvim_create_autocmd("InsertLeave", {
  callback = function()
    vim.diagnostic.show(nil, 0)
  end,
})

--========= Auto open Oil-Preview on start =========--

-- Auxiliar function to try to open Oil-Preview several times silently
function M.Try_open_preview(max_retries, delay_ms)
  max_retries = max_retries or 5
  delay_ms = delay_ms or 50

  local function loop(retries_left)
    if retries_left <= 0 then
      return
    end

    vim.defer_fn(function()
      -- Try opening Oil silently
      pcall(require("oil").open_preview)

      -- local variable to check if the preview opened
      local has_preview = false
      for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        local buf = vim.api.nvim_win_get_buf(w)
        if vim.bo[buf].filetype == "oilpreview" then
          has_preview = true
          break
        end
      end

      if not has_preview then
        -- if didn't open, try again
        loop(retries_left - 1)
      end
    end, delay_ms)
  end

  loop(max_retries)
end

-- autocmd and call the function Try_open_preview
vim.api.nvim_create_autocmd("BufWinEnter", {
  pattern = "*",
  callback = function(ev)
    if vim.bo[ev.buf].filetype == "oil"
        and vim.env.NVIM_OIL_PREVIEW == "1"
    then
      -- Will try opening preview six times every 80 ms
      -- You can modify the number of attpemps or the interval between them if it does not working
      M.Try_open_preview(6, 80)
      vim.env.NVIM_OIL_PREVIEW = nil
    end
  end,
})

return M
