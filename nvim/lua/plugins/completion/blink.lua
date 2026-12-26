local kinds = vim.lsp.protocol.CompletionItemKind

local fortran_kinds = {
  [kinds.Variable] = true,
  [kinds.Field] = true,
  [kinds.Function] = true,
  [kinds.Module] = true,
}

-- \frac{}{} -> frac{$1}{$2}$0
local function expand_braces(str)
  local count = 0
  local result = str:gsub("{}", function()
    count = count + 1
    return "{$" .. count .. "}"
  end):gsub("\\", "")

  return count > 0 and result .. "$0" or result
end

-- LaTeX command whose braces contain the cursor: \cite[p. 3]{key| -> "cite"
local function current_cmd()
  -- in the cmdline (e.g. searching with /) the cursor position is not where the user types
  if vim.bo.filetype ~= "tex" or vim.api.nvim_get_mode().mode == "c" then
    return nil
  end

  local col = vim.api.nvim_win_get_cursor(0)[2]
  -- without the optional arguments
  local before_cursor = vim.api.nvim_get_current_line():sub(1, col):gsub("%b[]", "")
  return before_cursor:match("\\(%a+)%*?%s*{[^{}]*$")
end

-- Citations and references: only Vimtex gives suggestions there, and nowhere else.
-- This avoids duplicates with the LSP.
local function in_cite_or_ref()
  local cmd = current_cmd()
  if not cmd or cmd == "hyperref" then
    return false
  end
  return (cmd:lower():find("cite", 1, true) or cmd:match("[Rr]ef$") or cmd:match("[Rr]efrange$")) ~= nil
end

local function not_in_cite_or_ref()
  return not in_cite_or_ref()
end

return {
  {
    "micangl/cmp-vimtex",
    ft = "tex", -- as a dependency of blink.cmp it would be loaded at startup
    dependencies = {
      { "saghen/blink.compat", version = "*", opts = {} },
    },
  },
  {
    "saghen/blink.cmp",
    lazy = false,

    -- use a release tag to download pre-built binaries
    version = "1.*",

    dependencies = { "L3MON4D3/LuaSnip" }, -- configured in snippets.lua

    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
      snippets = { preset = "luasnip" },
      sources = {
        per_filetype = {
          tex = { inherit_defaults = true, "vimtex" },
        },

        providers = {
          -- to learn more about how to add Vimtex as an autocomplete source see
          -- https://github.com/micangl/cmp-vimtex/issues/30#issuecomment-3084686827
          vimtex = {
            name = "vimtex", -- blink.compat finds the source by this name
            module = "blink.compat.source",
            enabled = in_cite_or_ref,
            transform_items = function(_, items)
              for _, item in ipairs(items) do
                -- Vimtex items have no kind, so blink labels them "Property"
                if item.kind == kinds.Property then
                  item.kind = kinds.Reference
                  item.textEdit = nil

                  local details = item.labelDetails
                  if details and details.description then
                    -- citations already bring their .bib entry as documentation
                    item.documentation = item.documentation
                        or { kind = "plaintext", value = "Context\n" .. details.description }
                    details.description = nil
                  end
                end
              end
              return items
            end,
            min_keyword_length = 1,
            score_offset = 100,
          },
          snippets = {
            opts = { show_autosnippets = false }, -- they expand by themselves
            -- they would be nested: \begin{\begin{equation}...
            should_show_items = function()
              local cmd = current_cmd()
              return cmd ~= "begin" and cmd ~= "end" and not in_cite_or_ref()
            end,
            min_keyword_length = 2,
            score_offset = function()
              return vim.bo.filetype == "fortran" and 40 or 30
            end,
          },
          lsp = {
            should_show_items = not_in_cite_or_ref,
            transform_items = function(ctx, items)
              local ft = vim.bo[ctx.bufnr].filetype

              if ft == "fortran" then
                return vim.tbl_filter(function(item)
                  return fortran_kinds[item.kind]
                end, items)
              end

              if ft == "tex" then
                for _, item in ipairs(items) do
                  if item.kind == kinds.Function and item.detail and item.textEdit then
                    item.insertTextFormat = 2 -- snippet
                    item.textEdit.newText = expand_braces(item.detail)
                  elseif item.kind == kinds.Class then
                    item.insertTextFormat = 1 -- plain text
                    item.insertText = item.label
                  end
                end
              end

              return items
            end,
            min_keyword_length = 2,
            score_offset = 20,
          },
          buffer = {
            should_show_items = not_in_cite_or_ref, -- it's the fallback of the LSP
            min_keyword_length = 3,
            score_offset = 10,
          },
        },
      },
      keymap = {
        preset = "none", -- or set to 'default' for default keymaps

        ["<Tab>"] = { "select_next", "fallback" },
        ["<S-Tab>"] = { "select_prev", "fallback" },

        -- to move through snippet's placeholders
        ["<C-n>"] = { "snippet_forward", "fallback" },
        ["<C-p>"] = { "snippet_backward", "fallback" },

        -- accept with CR
        ["<CR>"] = { "accept", "fallback" },

        -- accept with shift space (you can enable both of accept-keymap)
        --------> for this, you need to configure .wezterm.lua or similar because shift space is not valid
        -- ["<C-y>"] = { "accept", "fallback" },

        ["<C-space>"] = { "cancel", "show" },
      },
      completion = {
        list = {
          max_items = 10,
          selection = { auto_insert = false },
        },
        menu = {
          auto_show_delay_ms = 150,
          border = "single",
        },
        ghost_text = {
          enabled = function() -- disable ghost_text in buffer completion
            local item = require("blink.cmp").get_selected_item()
            return item ~= nil and item.source_id ~= "buffer"
          end,
        },
        documentation = {
          auto_show = true,
          window = { border = "rounded" },
        },
      },
      appearance = {
        nerd_font_variant = "normal",
        kind_icons = {
          Text          = "󱀍 ",
          Method        = " ",
          Function      = "󰊕",
          Variable      = "󰫧 ",
          Field         = " ",
          TypeParameter = " ",
          Constant      = " ",
          Class         = " ",
          Interface     = " ",
          Struct        = " ",
          Event         = "",
          Operator      = "󱓉 ",
          Module        = "󱒌 ",
          Property      = " ",
          Enum          = " ",
          Reference     = " ",
          Keyword       = "󰘎 ",
          File          = " ",
          Folder        = " ",
          Color         = " ",
          Unit          = " ",
          Constructor   = " ",
          Value         = "󰎠 ",
          EnumMember    = " ",
          Snippet       = " ",
        },
      },
    },
  },
}
