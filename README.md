# shijima.nvim

[English](README.md) | [日本語](README.ja.md)

A quiet, muted forest-and-paper Neovim colorscheme with a small, restrained palette.

[![CI](https://github.com/moreawamori/shijima.nvim/actions/workflows/ci.yml/badge.svg)](https://github.com/moreawamori/shijima.nvim/actions/workflows/ci.yml)
## Variants

Four variants tuned for different lighting conditions, from dark rooms to daytime coding.

| Variant | Background | Overview |
| :--- | :--- | :--- |
| **`deep`** | `#151513` | Charcoal sumi dark for dim rooms and late-night sessions |
| **`moss`** *(default)* | `#1B231D` | Muted forest-green dark for everyday use |
| **`mist`** | `#2D2D2A` | Neutral soft dark for brighter rooms |
| **`day`** | `#DDD5C4` | Low-glare dusk paper light theme |

### Preview

| **deep** — Sumi (`#151513`) | **moss** — Moss (`#1B231D`) |
| :---: | :---: |
| ![shijima-deep preview](assets/shijima_deep.png) | ![shijima-moss preview](assets/shijima_moss.png) |

| **mist** — Mist (`#2D2D2A`) | **day** — Dusk Paper (`#DDD5C4`) |
| :---: | :---: |
| ![shijima-mist preview](assets/shijima_mist.png) | ![shijima-day preview](assets/shijima_day.png) |

## Design Notes

- **Restrained syntax palette**: Focuses on a small set of core roles (comments, strings, keywords, types, and functions) rather than coloring every token differently. Function declarations use `amber`, while function and method calls use a softer `sand`.
- **Muted secondary accents & separate error color**: Struct fields/properties (`sage`) and built-in constants (`lavender`) stay low-key, and diagnostic errors (`error`) are separated from keywords (`coral`) so problems stand out when they appear.
- **Treesitter-first highlighting**: Clears noisy LSP semantic token overrides (such as `gopls` recoloring partial import paths or plain identifiers) so highlighting stays consistent with Treesitter.
- **Balanced brightness & contrast checks**: Major syntax accents are tuned to sit at similar perceptual lightness (OKLCH `L`) with low-to-medium chroma, and contrast/lightness ratios are checked via `python3 scripts/check_contrast.py`.

## Installation

### [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  'moreawamori/shijima.nvim',
  lazy = false,
  priority = 1000,
  opts = {
    style = 'moss', -- 'deep' | 'moss' | 'mist' | 'day'
    italic_comments = false,
    transparent = false,
    dim_inactive = false,
  },
  config = function(_, opts)
    require('shijima').setup(opts)
    vim.cmd.colorscheme('shijima')
  end,
}
```

### `vim.pack` (Neovim 0.12+)

```lua
vim.pack.add({
  'https://github.com/moreawamori/shijima.nvim',
})

require('shijima').setup({
  style = 'moss',
})
vim.cmd.colorscheme('shijima')
```

## Usage

### Switching Variants

Switch variants on the fly with `:Shijima` (with tab completion; if `lualine` is loaded with the `shijima` or `auto` theme, it syncs automatically).

```vim
:Shijima deep
:Shijima moss
:Shijima mist
:Shijima day
```

You can also use the standard `:colorscheme` command directly:

```vim
:colorscheme shijima-deep
:colorscheme shijima-moss
:colorscheme shijima-mist
:colorscheme shijima-day
```

### Configuration Options

```lua
require('shijima').setup({
  style = 'moss',          -- Default variant ('deep' | 'moss' | 'mist' | 'day')
  italic_comments = false, -- Render comments in italics
  transparent = false,     -- Transparent background
  dim_inactive = false,    -- Slightly dim inactive windows
  on_colors = function(colors)
    -- Override palette colors
  end,
  on_highlights = function(hl, colors)
    -- Override highlight groups
    -- hl('Comment', { fg = colors.comment, italic = true })
  end,
})
```

### lualine.nvim

Set `theme = 'shijima'` to follow the active variant automatically:

```lua
require('lualine').setup({
  options = {
    theme = 'shijima',
  },
})
```

## Highlighted Plugins

Primarily tested in my own Neovim 0.12 setup:

- **Treesitter** & **LSP Diagnostics** (VirtualText, Undercurl, References)
- **lualine.nvim** (bundled `shijima` theme)
- **blink.cmp** / **nvim-cmp** / **Copilot** (`CopilotSuggestion`)
- **Telescope** / **fzf-lua** / **snacks.nvim** (Picker)
- **gitsigns.nvim** / **diffview.nvim**
- **which-key.nvim** / **indent-blankline.nvim** / **render-markdown.nvim** / **nvim-notify**
- **Terminal 16 colors**

## Palette

<!-- PALETTE:START -->
| Role | `deep` | `moss` | `mist` | `day` |
| :--- | :---: | :---: | :---: | :---: |
| `bg` | `#151513` | `#1B231D` | `#2D2D2A` | `#DDD5C4` |
| `bg_hl` | `#20201D` | `#262F29` | `#383935` | `#D1C7B4` |
| `fg` | `#C7C4BA` | `#D2CFC4` | `#DAD7CF` | `#35312B` |
| `comment` | `#7F7F77` | `#808B82` | `#94948C` | `#656055` |
| `moss` *(String)* | `#8DB28D` | `#92B892` | `#9FC59F` | `#2C6030` |
| `teal` *(Type)* | `#7DB2AF` | `#83B8B5` | `#91C4C2` | `#005F60` |
| `amber` *(Function)* | `#C1A071` | `#C9A674` | `#D5B383` | `#724800` |
| `coral` *(Keyword)* | `#D09688` | `#D99B8C` | `#E4A89A` | `#863624` |
| `error` *(Error)* | `#E57B72` | `#EC7F76` | `#F48980` | `#86111B` |
| `sage` *(Field)* | `#AAB7A7` | `#AFBEAB` | `#BBC9B8` | `#3C513C` |
| `sand` *(Call / Number)* | `#C19F81` | `#C9A486` | `#D5B193` | `#77441A` |
| `lavender` *(Builtin)* | `#A5A2C2` | `#ABA8C9` | `#B8B5D5` | `#544782` |
<!-- PALETTE:END -->

## Notes

- This colorscheme is built primarily for my personal Neovim setup, so not every language or plugin is exhaustively covered. If something looks off, you can tweak it with `on_highlights`, and issues or PRs are welcome.
- Parts of the palette tuning, highlight definitions, and CI scripts were created with the help of AI.

## License

[MIT License](LICENSE) © 2026 moreawamori
