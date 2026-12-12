# shijima.nvim

[English](README.md) | [日本語](README.ja.md)

色数を絞った、落ち着いた森・和紙系の Neovim カラースキームです。

[![CI](https://github.com/moreawamori/shijima.nvim/actions/workflows/ci.yml/badge.svg)](https://github.com/moreawamori/shijima.nvim/actions/workflows/ci.yml)

## Variants

時間帯や部屋の明るさに合わせて使い分けられる 4 つのバリアントを用意しています。

| Variant | Background | 概要 |
| :--- | :--- | :--- |
| **`deep`** | `#151513` | 墨（Sumi）。暗い部屋や夜間の作業向けダーク |
| **`moss`** *(default)* | `#1B231D` | 苔（Moss）。落ち着いた苔緑ベースの標準ダーク |
| **`mist`** | `#2D2D2A` | 鈍色霧（Mist）。明るい部屋や日中のダーク作業向け |
| **`day`** | `#DDD5C4` | 古紙和紙（Dusk Paper）。白の眩しさを抑えた落ち着いたライト |

### Preview

| **deep** — 墨 (`#151513`) | **moss** — 苔 (`#1B231D`) |
| :---: | :---: |
| ![shijima-deep preview](assets/shijima_deep.png) | ![shijima-moss preview](assets/shijima_moss.png) |

| **mist** — 鈍色霧 (`#2D2D2A`) | **day** — 古紙和紙 (`#DDD5C4`) |
| :---: | :---: |
| ![shijima-mist preview](assets/shijima_mist.png) | ![shijima-day preview](assets/shijima_day.png) |

## Design Notes

- **色数を絞った構文ハイライト**: すべてをカラフルに塗り分けず、コメント・文字列・キーワード・型・関数といった基本要素を中心に配色しています。関数定義は `amber`、関数・メソッド呼び出しは一段柔らかい `sand` で分けています。
- **控えめな補助色とエラー分離**: 構造体フィールド・プロパティ（`sage`）や組み込み定数（`lavender`）は控えめにしつつ、エラー（`error`）だけはキーワード（`coral`）と色相を分けて見落としにくくしています。
- **Treesitter 主体のハイライト**: `gopls` などの LSP Semantic Tokens による意図しない上書きを抑え、Treesitter ベースの落ち着いた見た目を保つようにしています。
- **明度バランスとコントラストの確認**: 主要アクセントの知覚明度（OKLCH `L`）がなるべく揃うように調整し、コントラスト比とあわせて `python3 scripts/check_contrast.py` で確認しています。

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

### バリアントの切り替え

`:Shijima` コマンドでいつでも切り替えられます（タブ補完対応、`lualine` で `shijima` または `auto` を使用中なら自動同期します）。

```vim
:Shijima deep
:Shijima moss
:Shijima mist
:Shijima day
```

標準の `:colorscheme` でも各バリアントを直接指定できます。

```vim
:colorscheme shijima-deep
:colorscheme shijima-moss
:colorscheme shijima-mist
:colorscheme shijima-day
```

### Configuration Options

```lua
require('shijima').setup({
  style = 'moss',          -- デフォルトバリアント ('deep' | 'moss' | 'mist' | 'day')
  italic_comments = false, -- コメントをイタリック体にする
  transparent = false,     -- 背景を透過する
  dim_inactive = false,    -- 非アクティブウィンドウの背景を一段暗くする
  on_colors = function(colors)
    -- パレット色の個別調整
  end,
  on_highlights = function(hl, colors)
    -- ハイライトグループの個別上書き
    -- hl('Comment', { fg = colors.comment, italic = true })
  end,
})
```

### lualine.nvim

同梱の `shijima` テーマを指定すると、現在のバリアントに自動で追従します。

```lua
require('lualine').setup({
  options = {
    theme = 'shijima',
  },
})
```

## Highlighted Plugins

主に自身の Neovim 0.12 環境で確認している対象です。

- **Treesitter** / **LSP Diagnostics** (VirtualText・Undercurl・References)
- **lualine.nvim** (同梱の `shijima` テーマ)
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

- 主に自分自身の普段使い用に作っているカラースキームのため、すべての言語やプラグインを網羅的に検証できているわけではありません。気になる箇所があれば `on_highlights` で調整できるほか、Issue や PR も歓迎します。
- パレットの数値調整・ハイライト定義・CI スクリプトの一部は AI アシスタントと相談しながら作成しています。

## License

[MIT License](LICENSE) © 2026 moreawamori
