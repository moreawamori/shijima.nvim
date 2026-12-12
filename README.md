# shijima.nvim

**静寂（しじま）— 色数を絞った、目に優しい森・和紙系 Neovim カラースキーム**

*A calm, low-fatigue Neovim colorscheme inspired by quiet forests and warm washi paper.*  
[![CI](https://github.com/moreawamori/shijima.nvim/actions/workflows/ci.yml/badge.svg)](https://github.com/moreawamori/shijima.nvim/actions/workflows/ci.yml)
## Variants

時間帯や部屋の明るさに合わせて選べる **4つのバリアント** を用意しています。ダーク3種は明度だけでなく**色温度とコントラスト設計**を分けており、切り替えた瞬間に作業空間の空気感が変わります。

| Variant | Background | Concept |
| :--- | :--- | :--- |
| **`deep`** | `#151513` | 墨（Sumi）。深夜・暗室でのハレーションを抑えた極低刺激ダーク |
| **`moss`** *(default)* | `#1B231D` | 苔（Moss）。中波長中心で最も眼精疲労の少ない標準ダーク |
| **`mist`** | `#2D2D2A` | 鈍色霧（Mist）。明るい部屋や日中のダーク作業向けソフトダーク |
| **`day`** | `#DDD5C4` | 古紙和紙（Dusk Paper）。発光量を抑えた低ハレーション・ライト |

### Preview

| **deep** — 墨 (`#151513`) | **moss** — 苔 (`#1B231D`) |
| :---: | :---: |
| ![shijima-deep preview](assets/shijima_deep.png) | ![shijima-moss preview](assets/shijima_moss.png) |

| **mist** — 鈍色霧 (`#2D2D2A`) | **day** — 古紙和紙 (`#DDD5C4`) |
| :---: | :---: |
| ![shijima-mist preview](assets/shijima_mist.png) | ![shijima-day preview](assets/shijima_day.png) |

## Design Philosophy

- **色数を絞った構文ハイライト**: 過剰なレインボー着色を避け、「コメント・文字列・キーワード・定義/型」の4主役割を中心に配色。関数は**定義のみ**を琥珀色（`amber`）で際立たせ、呼び出し側は静かな基本文字色に抑えています。
- **控えめな補助色とエラー分離**: 構造体フィールド・プロパティ（`sage`）と組み込み定数（`lavender`）には低彩度の補助色を割り当て、エラー色（`error`）をキーワード（`coral`）から独立させることで、静かさとコードのスキャン性を両立しています。
- **LSP Semantic Tokens の過剰上書きを抑止**: `gopls` などが文字列や基本識別子に意図しない色を上書きする現象を抑え、Treesitter ベースの落ち着いた見た目を維持します。
- **OKLCH 等輝度・色収差回避設計**: 全構文アクセントの知覚明度（OKLCH `L`）を `ΔL ≤ 0.002` に揃え、彩度も低〜中彩度に抑えることで視線移動時の網膜負荷を最小化。中波長帯（若苔・浅葱・黄土・柿渋）を中心に据え、WCAG / APCA と等輝度を `python3 scripts/check_contrast.py` で自動検証しています。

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

`:Shijima` コマンドでいつでもリアルタイムに切り替えられます（タブ補完対応、`lualine` が `shijima` または `auto` テーマで利用中なら設定を保持したまま自動同期します）。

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

## Supported Plugins

- **Treesitter** (Neovim 0.12 クエリ対応)
- **LSP & Diagnostics** (Semantic Tokens 調整・VirtualText・Undercurl・References)
- **lualine.nvim** (バリアント自動同期テーマ同梱)
- **blink.cmp** / **nvim-cmp** / **Copilot** (`CopilotSuggestion`)
- **Telescope** / **fzf-lua** / **snacks.nvim** (Picker)
- **gitsigns.nvim** / **diffview.nvim**
- **which-key.nvim**
- **indent-blankline.nvim**
- **render-markdown.nvim**
- **nvim-notify**
- **Terminal 16 colors** (通常色 / Bright 色分離)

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
| `sand` *(Number)* | `#C19F81` | `#C9A486` | `#D5B193` | `#77441A` |
| `lavender` *(Builtin)* | `#A5A2C2` | `#ABA8C9` | `#B8B5D5` | `#544782` |
<!-- PALETTE:END -->

## License

[MIT License](LICENSE) © 2026 moreawamori
