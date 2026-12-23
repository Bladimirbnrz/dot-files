-- Capabilities from blink.cmp are set automatically by the plugin (vim.lsp.config("*"))

local group = vim.api.nvim_create_augroup("user-lsp-attach", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(event)
    local buf = event.buf

    local map = function(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc })
    end

    -- Navigation
    map("gd", vim.lsp.buf.definition, "LSP: Go to definition") -- default: grd

    -- Refactor
    map("<leader>rn", vim.lsp.buf.rename, "LSP: Rename symbol")     -- default: grn
    map("<leader>Ca", vim.lsp.buf.code_action, "LSP: Code actions") -- default gra

    --Nvim already has its own mappings for LSP; these are just a few mnemonics.
    --You can view them of all with “:map gr”

    --Formater
    map("<leader>f", function()
      vim.lsp.buf.format({ async = true })
    end, "Format buffer")
  end,
})

-- Format on save (only when some attached server can format)
vim.api.nvim_create_autocmd("BufWritePre", {
  group = group,
  callback = function(args)
    if #vim.lsp.get_clients({ bufnr = args.buf, method = "textDocument/formatting" }) > 0 then
      vim.lsp.buf.format({ bufnr = args.buf })
    end
  end,
})

local function no_format(client)
  client.server_capabilities.documentFormattingProvider = false
  client.server_capabilities.documentRangeFormattingProvider = false
end

vim.lsp.config("badness", { on_init = no_format })
vim.lsp.enable({
  "lua_ls",
  "badness",
  "basedpyright",
  "ruff",
  "fortls",
  "clangd"
})
