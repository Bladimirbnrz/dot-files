-- tift is a fast LaTeX formater written in Rust
-- install with
-- cargo install tift --locked --registry crates-io

-- in ~/.config/tift/tift.toml
-- [wrap]
-- mode = "rewrap"
-- columns = 90
--
-- [math]
-- wrap = "break"
local function format(buf, path)
  if vim.fn.executable("tift") == 0 then return end

  local input = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n") .. "\n"
  local res = vim.system(
    { "tift", "-", "--stdin-filename", path },
    { stdin = input, text = true }
  ):wait(2000)

  -- If it doesn't work, the buffer remains the same as before.
  if res.code ~= 0 then
    vim.notify("tift: " .. (res.stderr or "error"), vim.log.levels.WARN)
    return
  end
  if res.stdout == input then return end

  local view = vim.fn.winsaveview()
  local lines = vim.split((res.stdout:gsub("\n$", "")), "\n")
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.fn.winrestview(view)
end

vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("tift", { clear = true }),
  pattern = { "*.tex", "*.bib" },
  callback = function(args) format(args.buf, args.match) end,
})
