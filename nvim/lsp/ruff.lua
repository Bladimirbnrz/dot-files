--- Linting, formatting, organize imports and quick fixes.
--- Hover is left to basedpyright.

---@type vim.lsp.Config
return {
  cmd = { 'ruff', 'server' },
  filetypes = { 'python' },
  root_markers = { 'pyproject.toml', 'ruff.toml', '.ruff.toml', '.git' },
  settings = {},
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
}
