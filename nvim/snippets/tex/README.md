# LaTeX snippets

LaTeX snippets written in Lua. Each snippet only appears and expands where it makes sense:
math snippets inside math, preamble snippets in the preamble, TikZ snippets inside a
`tikzpicture`, and so on. For how snippet files work in general, see
[`../README.md`](../README.md).

## Requirements

- **[vimtex](https://github.com/lervag/vimtex)** with its own syntax highlighting
  (`vim.g.vimtex_syntax_enabled = 1`). The math detection reads vimtex's syntax groups, so it
  doesn't work with tree-sitter highlighting for LaTeX.
- **[LuaSnip](https://github.com/L3MON4D3/LuaSnip)** v2, with `enable_autosnippets = true`.
- **[blink.cmp](https://github.com/Saghen/blink.cmp)** for the completion menu.
- **[nvim-autopairs](https://github.com/windwp/nvim-autopairs)** (optional). See
  [nvim-autopairs](#nvim-autopairs).

## Files

| File | Contents | Where it works | Examples |
|---|---|---|---|
| `math.lua` | Fractions, roots, derivatives, math fonts | math | `frac`, `\mathbb` |
| `math_auto.lua` | Math autosnippets | math | `ff`, `;a`, `x1` |
| `math_envs.lua` | Snippets that open math | text | `mil`, `equation`; autosnippets `mk`, `md` |
| `basics.lua` | Preamble commands; `begin` | preamble; `begin` anywhere | `\usepackage`, `\title` |
| `document_structure.lua` | Sectioning | body | `section`, `subsection*` |
| `text_format.lua` | Text formatting | text | `bf`, `\emph` |
| `figures.lua` | Figures | `figure`: body, `\caption`: floats, `\includegraphics`: anywhere | `figure`, `\caption` |
| `listings.lua` | Code listings | body | `pycode` |
| `references.lua` | References and citations | anywhere | `\ref`, `\cite` |
| `tikz.lua` | TikZ drawing | inside `tikzpicture` | `line`, `angle` |

## Contexts

The conditions are in `lua/utils/snippets/tex.lua`:

```lua
local tex = require("utils.snippets.tex")
```

| Condition | True when | Based on |
|---|---|---|
| `in_math` | The cursor is in a math zone (`$…$`, `\[…\]`, `equation`, `align`, …) | `vimtex#syntax#in_mathzone()` |
| `in_text` | Not in math | `-in_math` |
| `in_env(names)` | Inside `\begin{name}…\end{name}` (also `name*`). Takes one name or a list. Nested environments count. | `vimtex#env#is_inside()` |
| `in_tikz` | Inside `tikzpicture` | `in_env` |
| `in_float` | Inside `figure`, `table`, `subfigure`, `subtable`, `wrapfigure` or `wraptable` | `in_env` |
| `in_preamble` | There is a `\begin{document}` after the cursor | `search()` |
| `in_body` | Text, and not in the preamble | `in_text * -in_preamble` |
| `no_command` | The trigger isn't part of a `\command` typed by hand | the text before the trigger |

Two details:

- **Not math:** `\text{…}` inside math, and the argument of `\label{…}` or `\ref{…}`, don't
  count as math (vimtex's `texMathText` and `texRefArg`). So `\label{eq1}` is never turned
  into `eq_1`.
- **Chapters:** a file with no `\begin{document}`, such as a chapter loaded with `\input`,
  counts as body, not preamble.

Ready-made contexts set both `condition` and `show_condition`. Use them as `common` in
`ms`, or merge them into the context of `s`:

| Context | Uses |
|---|---|
| `tex.math` | `in_math` |
| `tex.text` | `in_text` |
| `tex.tikz` | `in_tikz` |
| `tex.float` | `in_float` |
| `tex.preamble` | `in_preamble` |
| `tex.body` | `in_body` |
| `tex.auto_math` | `in_math * no_command`, with `wordTrig = false`. Used by the math autosnippets. |

## Autosnippets

Autosnippets expand as soon as you type the trigger, with no key to confirm. They don't
appear in the completion menu.

The math ones only fire inside math, and never right after a `\command`. So typing `\int`,
`\sum` or `\cdot` by hand leaves them as they are.

A few examples:

| Type | Get |
|---|---|
| `ff` | `\frac{}{}` |
| `sp` / `sr` | `^{}` / `^2` |
| `x1`, then `2` | `x_1`, then `x_{12}` |
| `;a` / `;G` | `\alpha` / `\Gamma` |
| `xbar` / `\alphahat` | `\bar{x}` / `\hat{\alpha}` |
| `lr(` | `\left( \right)` |
| `sum` | `\sum_{i=1}^{n}` |
| `mk` (in text) | `$ $` |
| `md` (in text) | `\[ \]` |

The full list is in `math_auto.lua` (and `mk` and `md` are in `math_envs.lua`).

If an autosnippet fires when you don't want it, undo with `u`.

## nvim-autopairs

When you type `(`, nvim-autopairs inserts `()` and moves the cursor back between them. The
`lr(` autosnippet expands right after the `(`, so the extra `)` would land inside
`\left( \right)`.

To avoid this, `lua/plugins/tools/autopairs.lua` adds a condition to the `(`, `[` and `{`
rules: in `tex` buffers, don't pair right after `lr`. Everywhere else, pairing works as
usual.

## Adding a LaTeX snippet

Create a file such as `snippets/tex/my_snippets.lua`. It's loaded automatically, with no
registration needed. For example:

```lua
---@diagnostic disable: undefined-global
local tex = require("utils.snippets.tex")

local in_itemize = tex.in_env({ "itemize", "enumerate" })

local snippets = {
  -- Only inside math: "norm" -> \lVert x \rVert
  s(vim.tbl_extend("force", tex.math, { trig = "norm", desc = "Norm" }),
    fmta("\\lVert <> \\rVert<>", { i(1), i(0) })),

  -- Only inside itemize/enumerate: "it" -> \item
  s({ trig = "it", desc = "Item", condition = in_itemize, show_condition = in_itemize },
    fmta("\\item <>", { i(0) })),
}

local autosnippets = {
  -- Autosnippet in math: "RR" -> \mathbb{R}
  s(vim.tbl_extend("force", tex.auto_math, { trig = "RR", desc = "Reals" }),
    t("\\mathbb{R}")),
}

return snippets, autosnippets
```

- **Picking a context:** use a ready-made one (`tex.math`, `tex.body`, …), or build your
  own with `tex.in_env(...)`.
- **New conditions:** if you need a new one, add it to `lua/utils/snippets/tex.lua` and
  restart Neovim.
- **Triggers shared with other snippets:** an `it` limited to lists coexists with the `it`
  in `text_format.lua` (italics). Both appear in the menu inside a list, and you pick one.
