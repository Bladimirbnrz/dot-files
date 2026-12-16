local user_cmd = vim.api.nvim_create_user_command

--========= Refresh title  =========--

user_cmd('TeXpressoClose', function()
  require('texpresso').stop()
  vim.o.titlestring = ' '
  vim.cmd('redraw')
  vim.o.titlestring = '%t'
  vim.cmd('redraw')
end, {})

--========= Remove MultiCursors =========--

user_cmd('Rmcursors', function()
  local ns = vim.api.nvim_create_namespace('nvim.multicursor')
  vim.api.nvim_buf_clear_namespace(0, ns, 0, -1)
end, { desc = 'Remove MultiCursors' })
