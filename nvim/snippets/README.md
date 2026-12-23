# Snippets

Snippets for [LuaSnip](https://github.com/L3MON4D3/LuaSnip), shown in the completion
menu of [blink.cmp](https://github.com/Saghen/blink.cmp).

This folder holds two formats side by side:

- **Lua** for LaTeX (`tex/*.lua`). This format supports conditions (e.g. "only inside math")
  and autosnippets. See [`tex/README.md`](tex/README.md).
- **VSCode JSON** for Python, Lua, C, Fortran and JSON. These are plain snippets with no
  conditions.

## Layout

```
snippets/
├── package.json        # index of the JSON snippet files (VSCode format)
├── tex/                # LaTeX snippets, in Lua
│   ├── math.lua
│   ├── math_auto.lua
│   └── ...
├── python/*.json
├── lua/*.json
├── c/*.json
├── fortran/*.json
└── json/*.json

lua/utils/snippets/
└── tex.lua             # conditions used by the LaTeX snippets (in_math, in_text, ...)

lua/plugins/lsp/snippets.lua   # LuaSnip spec: loaders and setup
lua/plugins/lsp/blink.lua      # blink.cmp: the "snippets" source
```

## How they are loaded

In `lua/plugins/lsp/snippets.lua`, both loaders read this same folder:

```lua
require("luasnip.loaders.from_vscode").lazy_load({ paths = { "./snippets" } })
require("luasnip.loaders.from_lua").lazy_load({ paths = { "./snippets" } })
require("luasnip").setup({
  update_events = "TextChanged,TextChangedI",
  enable_autosnippets = true,
})
```

The two loaders never step on each other:

- **`from_vscode`** only loads the files listed in `package.json`.
- **`from_lua`** only loads `*.lua` files. The filetype comes from the folder name, so
  `tex/math.lua` holds snippets for `tex`.

Both load lazily: a filetype's snippets are read the first time you open a buffer of that
filetype.

In `blink.lua`, the snippets source uses `opts = { show_autosnippets = false }`. Autosnippets
expand by themselves, so they are kept out of the menu.

## Anatomy of a Lua snippet file

A snippet file returns a table of snippets. It can also return a second table, whose
snippets are loaded as **autosnippets**:

```lua
---@diagnostic disable: undefined-global
local tex = require("utils.snippets.tex")

local snippets = { --[[ normal snippets ]] }
local autosnippets = { --[[ expand by themselves ]] }

return snippets, autosnippets
```

LuaSnip injects its constructors as globals when it loads the file. The first line tells
lua-language-server not to flag them as undefined. Only these snippet files get that line;
the rest of the config keeps the warning.

| Global | What it is |
|---|---|
| `s(context, nodes, opts)` | A snippet. `context` is the trigger string or a table (`trig`, `desc`, `condition`, ...). |
| `ms(contexts, nodes, opts)` | The same snippet under several triggers. |
| `t("text")` | Static text. |
| `i(n, "default")` | Insert node: a place to type, jumped to in order `1, 2, ...`, with `0` last. |
| `rep(n)` | Repeats what you type in insert node `n`. |
| `f(fn)` | Function node: text computed by a function, e.g. from the trigger's captures. |
| `fmta(fmt, nodes)` | Builds the nodes from a template where `<>` marks each node. |

### Examples

These patterns are taken from `tex/`.

`fmta` uses `<>` as placeholders, so LaTeX braces need no escaping:

```lua
s({ trig = "\\caption", desc = "Caption" }, fmta("\\caption{<>}", { i(1) }))
```

Several triggers with `ms`. `common` is merged into each trigger's context:

```lua
ms({ "begin", "\\begin", common = { desc = "Environment" } },
  fmta("\\begin{<>}\n\t<>\n\\end{<>}", { i(1), i(0), rep(1) }))
```

`rep(1)` writes the environment name a second time, inside `\end{}`. `i(0)` is where the
cursor ends up.

Default text in an insert node:

```lua
fmta("\\sqrt[<>]{<>}<>", { i(1, "1"), i(2), i(0) })  -- \sqrt[1]{}
```

Pattern triggers use Lua patterns, and their captures go in `snip.captures`:

```lua
s({ trig = "(%a)bar", trigEngine = "pattern", wordTrig = false },
  { t("\\bar{"), f(function(_, snip) return snip.captures[1] end), t("}") })
-- xbar -> \bar{x}
```

## Conditions

A snippet's context can take two conditions:

| Key | Controls |
|---|---|
| `condition` | Whether the trigger **expands**. |
| `show_condition` | Whether the snippet **appears in blink's menu**. blink checks it by default (`use_show_condition = true`). |

Conditions are built with `make_condition` and can be combined: `*` is *and*, `+` is *or*,
`-` is *not*.

```lua
local make_condition = require("luasnip.extras.conditions").make_condition

local in_math = make_condition(function()
  local ok, res = pcall(vim.fn["vimtex#syntax#in_mathzone"])
  return ok and res == 1
end)
local in_text = -in_math
```

Conditions live in one module per language, `lua/utils/snippets/<lang>.lua`. Only the files
that `require` a module can use it. Nothing is injected globally, so Python snippets never
see LaTeX's `in_math`.

## Adding your own

**A Lua snippet file.** Create `snippets/<filetype>/<topic>.lua` that returns a table (see
above). No registration is needed. For LaTeX, see
[`tex/README.md`](tex/README.md#adding-a-latex-snippet).

**A JSON snippet file.** Create the file and add it to `package.json`. Without that entry,
the file is never loaded:

```json
{
    "language": "python",
    "path": "./python/my_snippets.json"
}
```

**Conditions for another language.** Create `lua/utils/snippets/<lang>.lua` returning a
table of conditions, and `require` it from that language's snippet files.

**Reloading.** When you save a snippet file from Neovim, LuaSnip reloads it. Modules under
`lua/utils/snippets/` are cached by `require`, so restart Neovim after changing one.
