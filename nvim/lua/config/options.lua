local o = vim.opt
local g = vim.g

g.loaded_netrw = 1
g.loaded_netrwPlugin = 1
o.number = true
o.relativenumber = true
o.showmode = false

o.ignorecase = true
o.smartcase = true

o.shiftwidth = 2
o.softtabstop = -1 -- always follow shiftwidth
o.tabstop = 2
o.expandtab = true
o.smartindent = true

g.mapleader = " "
g.maplocalleader = ","

o.updatetime = 500
o.title = true
o.titlestring = "%t" -- only the file name

o.splitright = true

-- Python3 Provider
g.python3_host_prog = "/usr/bin/python3"

local four_space_filetypes = {
  "python", "cpp", "c", "rust", "go", "java", "fortran", "json"
}

vim.api.nvim_create_autocmd("FileType", {
  pattern = four_space_filetypes,
  callback = function()
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
  end
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "make" },
  callback = function()
    vim.opt_local.expandtab = false -- tabs reales
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
  end
})

o.clipboard:append('unnamedplus')

-- if you use nvim on WSL
-- (needed: with WSLg nvim would pick xsel instead of win32yank)
if vim.fn.has('wsl') == 1 then
  vim.g.clipboard = {
    name = 'win32yank-wsl',
    copy = {
      ['+'] = 'win32yank.exe -i --crlf',
      ['*'] = 'win32yank.exe -i --crlf',
    },
    paste = {
      ['+'] = 'win32yank.exe -o --lf',
      ['*'] = 'win32yank.exe -o --lf',
    },
    cache_enabled = 0,
  }
end
