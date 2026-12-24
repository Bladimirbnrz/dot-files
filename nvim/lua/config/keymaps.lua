local map = vim.keymap.set

local opts_temp = { silent = true }

-- Basics
map("n", "<leader>w", "<cmd>w<CR>", { silent = true, desc = "Save" })
map("n", "<leader>q", "<cmd>q<CR>", { silent = true, desc = "Exit" })
map("n", "<leader>Q", "<cmd>q!<CR>", { silent = true, desc = "Forced Exit" })
map("n", "<leader>x", "<cmd>x<CR>", { silent = true, desc = "Save and Exit" })

map("n", "<leader>77", "<cmd>nohlsearch<CR>", { silent = true, desc = "Clear highlighted search" })


-- Commenter

-- remap = true because gc/gcc are built-in mappings, not commands
map({ 'n', 'x' }, '<leader>c', 'gc', { remap = true, desc = 'Comment operator' })
map('n', '<leader>cc', 'gcc', { remap = true, desc = 'Comment toggle current line' })
map('x', '<leader>cc', 'gc', { remap = true, desc = 'Comment toggle (visual)' })


-- Surround
-- For the delete(ds) and change(cs/cS) functions, the keymaps are the default ones
-- For the keymaps below, you can press “keys”+i (i-nsert) and edit the right and left delimiters independently.
-- Read more abut this in https://github.com/kylechui/nvim-surround
map("n", "<leader>as", "<Plug>(nvim-surround-normal)a", { desc = "Surround arround a textobject" })
map("n", "<leader>is", "<Plug>(nvim-surround-normal)iw", { desc = "Inner word surround" })
map("n", "<leader>s", "<Plug>(nvim-surround-normal-cur)", { desc = "Surround the line" })

map("n", "<leader>S", "<Plug>(nvim-surround-normal-cur-line)", { desc = "Surround the line within a block" })

map("v", "<leader>s", "<Plug>(nvim-surround-visual)", { desc = "Surround the selection" })
map("v", "<leader>S", "<Plug>(nvim-surround-visual-line)", { desc = "Surrounds the selections within a block" })


-- Diagnostic
map("n", "<leader>e", vim.diagnostic.setloclist, { desc = "Show list of diagnoses" })

-- Navigation
map("n", "<C-h>", "<C-w>h", opts_temp)
map("n", "<C-j>", "<C-w>j", opts_temp)
map("n", "<C-k>", "<C-w>k", opts_temp)
map("n", "<C-l>", "<C-w>l", opts_temp)

local oil = require("config.autocmds")
local function OpenOil(mode)
  if vim.bo.filetype == "oil" then
    return
  end
  if mode == "float" then
    require("oil").open_float()
  else
    require("oil").open()
  end
  oil.Try_open_preview(6, 40)
end
-- Global keymap to open Oil in current buffer's directory
map("n", "-", OpenOil, { desc = "Open Oil in current file's directory", silent = true })

-- Global keymap to open Oil in current buffer's directory in float mode
-- map(
--   "n", "<leader>-",
--   function()
--     OpenOil("float")
--   end,
--   {
--     desc = "Open Oil in current file'directory in float mode",
--     silent = true
--   })
