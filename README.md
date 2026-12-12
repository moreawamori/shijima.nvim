&lt;div align=&quot;center&quot;&gt;

# shijima.nvim

**静寂（しじま）— 色数を絞った、目に優しい森・和紙系 Neovim カラースキーム**

*A calm, low-fatigue Neovim colorscheme inspired by quiet forests and warm washi paper.*




&lt;/div&gt;

---

## Variants

時間帯や部屋の明るさに合わせて選べる **4つのバリアント** を用意しています。ダーク3種は明度だけでなく**色温度とコントラスト設計**を分けており、切り替えた瞬間に作業空間の空気感が変わります。

| Variant | Background | Concept |
| :--- | :--- | :--- |
| **`deep`** | `#131514` | 深夜向け・極深の炭墨。暗い部屋でのハレーションを抑えた低刺激ダーク |
| **`moss`** *(default)* | `#1C2420` | 標準ダーク・深い苔スレート。普段使いに最適な基準バランス |
| **`mist`** | `#262D33` | ソフトダーク・朝霧のスレート青灰。明るい部屋や日中のダーク作業向け |
| **`day`** | `#FAF5E8` | 日向のクリーム和紙。純白の眩しさを排しつつ WCAG AA 基準の視認性を確保 |

### Preview

&lt;table&gt;
  &lt;tr&gt;
    &lt;td align=&quot;center&quot; width=&quot;50%&quot;&gt;
      &lt;strong&gt;deep&lt;/strong&gt; — 深夜の炭墨 (&lt;code&gt;#131514&lt;/code&gt;)&lt;br /&gt;
      &lt;img src=&quot;assets/shijima_deep.png&quot; alt=&quot;shijima-deep preview&quot; /&gt;
    &lt;/td&gt;
    &lt;td align=&quot;center&quot; width=&quot;50%&quot;&gt;
      &lt;strong&gt;moss&lt;/strong&gt; — 深い苔スレート (&lt;code&gt;#1C2420&lt;/code&gt;)&lt;br /&gt;
      &lt;img src=&quot;assets/shijima_moss.png&quot; alt=&quot;shijima-moss preview&quot; /&gt;
    &lt;/td&gt;
  &lt;/tr&gt;
  &lt;tr&gt;
    &lt;td align=&quot;center&quot; width=&quot;50%&quot;&gt;
      &lt;strong&gt;mist&lt;/strong&gt; — 朝霧のスレート青灰 (&lt;code&gt;#262D33&lt;/code&gt;)&lt;br /&gt;
      &lt;img src=&quot;assets/shijima_mist.png&quot; alt=&quot;shijima-mist preview&quot; /&gt;
    &lt;/td&gt;
    &lt;td align=&quot;center&quot; width=&quot;50%&quot;&gt;
      &lt;strong&gt;day&lt;/strong&gt; — 日向のクリーム和紙 (&lt;code&gt;#FAF5E8&lt;/code&gt;)&lt;br /&gt;
      &lt;img src=&quot;assets/shijima_day.png&quot; alt=&quot;shijima-day preview&quot; /&gt;
    &lt;/td&gt;
  &lt;/tr&gt;
&lt;/table&gt;

---

## Design Philosophy

- **色数を絞った構文ハイライト**: 過剰なレインボー着色を避け、「コメント・文字列・キーワード・定義/型」の4主役割を中心に配色。関数は**定義のみ**を琥珀色（`amber`）で際立たせ、呼び出し側は静かな基本文字色に抑えています。
- **控えめな補助色とエラー分離**: 構造体フィールド・プロパティ（`sage`）と組み込み定数（`lavender`）には低彩度の補助色を割り当て、エラー色（`error`）をキーワード（`coral`）から独立させることで、静かさとコードのスキャン性を両立しています。
- **LSP Semantic Tokens の過剰上書きを抑止**: `gopls` などが文字列や基本識別子に意図しない色を上書きする現象を抑え、Treesitter ベースの落ち着いた見た目を維持します。
- **目の疲れにくいコントラスト設計**: 純黒・純白を避けつつ、コメントやライトモードのアクセント色まで読みやすさを確保しています。

---

## Installation

### [lazy.nvim](https://www.google.com/search?q=https%3A%2F%2Fgithub.com%2Ffolke%2Flazy.nvim)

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

---

## Usage

### バリアントの切り替え

`:Shijima` コマンドでいつでもリアルタイムに切り替えられます（タブ補完対応、`lualine` が読み込み済みならステータスライン配色も自動同期します）。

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

---

## Supported Plugins

- **Treesitter** (Neovim 0.12 クエリ対応)
- **LSP & Diagnostics** (Semantic Tokens 調整・VirtualText・Undercurl・References)
- **lualine.nvim** (バリアント自動同期テーマ同梱)
- **gitsigns.nvim** / **diffview.nvim**
- **which-key.nvim**
- **snacks.nvim** (Picker)
- **indent-blankline.nvim**
- **render-markdown.nvim**
- **nvim-notify**
- **Terminal 16 colors** (通常色 / Bright 色分離)

---

## Palette

| Role | `deep` | `moss` | `mist` | `day` |
| :--- | :---: | :---: | :---: | :---: |
| `bg` | `#131514` | `#1C2420` | `#262D33` | `#FAF5E8` |
| `bg_hl` | `#1C201E` | `#26312B` | `#303940` | `#EBE2CC` |
| `fg` | `#C8C3B5` | `#D8D4C5` | `#DCDCE0` | `#302C26` |
| `comment` | `#757F77` | `#7E8D83` | `#8A97A3` | `#7A705F` |
| `moss` *(String)* | `#8DB082` | `#99BC8F` | `#95BF9E` | `#347A3C` |
| `teal` *(Type)* | `#75A69D` | `#7EB5AA` | `#7EC0C4` | `#187283` |
| `amber` *(Function)* | `#D4AE6A` | `#DAB774` | `#E0C082` | `#9A6008` |
| `coral` *(Keyword)* | `#C97B73` | `#D2847C` | `#D98B8B` | `#B8422A` |
| `error` *(Error)* | `#E06C65` | `#E5746B` | `#EB7A7A` | `#C92A2A` |
| `sage` *(Field)* | `#A6B8A0` | `#B2C4AA` | `#AEC4B6` | `#457353` |
| `sand` *(Number)* | `#BF9E78` | `#C7A882` | `#CFB28D` | `#9B551D` |
| `lavender` *(Builtin)* | `#A89EC2` | `#ADA5C8` | `#B5AEE0` | `#7248A3` |

---

## License

[MIT License](https://www.google.com/search?q=LICENSE) © 2026 moreawamori
