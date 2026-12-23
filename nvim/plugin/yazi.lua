local shim_dir = vim.fn.stdpath("cache") .. "/yazi-shim"
local chafa = vim.fn.exepath("chafa")

if chafa ~= "" then
  vim.fn.mkdir(shim_dir, "p")
  local shim = shim_dir .. "/chafa"
  vim.fn.writefile({
    "#!/bin/sh",
    "exec " .. vim.fn.shellescape(chafa) .. ' --probe=off "$@"',
  }, shim)
  vim.fn.setfperm(shim, "rwxr-xr-x")
end

local open = false

local function yazi(dir)
  if vim.fn.executable("yazi") == 0 then
    vim.notify("yazi not found on PATH", vim.log.levels.ERROR)
    return
  end
  if open then
    return
  end

  local chooser = vim.fn.tempname()

  local width = math.max(1, math.floor(vim.o.columns * 0.9))
  local height = math.max(1, math.floor(vim.o.lines * 0.9))
  local row = math.floor((vim.o.lines - height) / 2)
  local col = math.floor((vim.o.columns - width) / 2)

  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
  })

  local job = vim.fn.jobstart({ "yazi", "--chooser-file", chooser, dir or vim.fn.getcwd() }, {
    term = true,
    env = { PATH = shim_dir .. ":" .. vim.env.PATH },
    on_exit = function()
      vim.schedule(function()
        open = false
        if vim.api.nvim_win_is_valid(win) then
          vim.api.nvim_win_close(win, true)
        end
        if vim.api.nvim_buf_is_valid(buf) then
          vim.api.nvim_buf_delete(buf, { force = true })
        end
        local ok, files = pcall(vim.fn.readfile, chooser)
        os.remove(chooser)
        for _, f in ipairs(ok and files or {}) do
          if f ~= "" then
            vim.cmd.edit(vim.fn.fnameescape(f))
          end
        end
      end)
    end,
  })

  if job <= 0 then
    open = false
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
    if vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_delete(buf, { force = true })
    end
    os.remove(chooser)
    vim.notify("failed to start yazi", vim.log.levels.ERROR)
    return
  end

  open = true
  vim.cmd.startinsert()
end

vim.keymap.set("n", "<leader>-", function()
  local dir = vim.fn.expand("%:p:h")
  yazi(vim.fn.isdirectory(dir) == 1 and dir or nil)
end, { desc = "Yazi (file dir)" })
