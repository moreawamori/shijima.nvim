-- Shijima (静寂) — 色数を絞った目に優しい森・和紙系オリジナル Neovim カラースキーム
local palette_mod = require('shijima.palette')

local M = {}

M.config = {
  style = 'moss', -- 'deep' | 'moss' | 'mist' | 'day'
  italic_comments = false,
  transparent = false,
  dim_inactive = false,
  on_colors = nil,     -- function(colors)
  on_highlights = nil, -- function(hl, colors)
}

M.current_style = 'moss'

local function shift_hex(hex, delta)
  local r = tonumber(hex:sub(2, 3), 16)
  local g = tonumber(hex:sub(4, 5), 16)
  local b = tonumber(hex:sub(6, 7), 16)
  local function clamp(v)
    return math.max(0, math.min(255, v))
  end
  return string.format('#%02X%02X%02X', clamp(r + delta), clamp(g + delta), clamp(b + delta))
end

function M.setup(opts)
  M.config = vim.tbl_deep_extend('force', M.config, opts or {})
end

function M.get_palette(style)
  local name = style or M.current_style or M.config.style or 'moss'
  local base = palette_mod.palettes[name] or palette_mod.palettes.moss
  local c = vim.deepcopy(base)
  if type(M.config.on_colors) == 'function' then
    M.config.on_colors(c)
  end
  return c
end

function M.load(style)
  local target = style or (vim.o.background == 'light' and 'day' or M.config.style) or 'moss'
  if not palette_mod.palettes[target] then
    target = 'moss'
  end
  M.current_style = target
  local c = M.get_palette(target)

  if vim.g.colors_name then
    vim.cmd('hi clear')
  end
  if vim.fn.exists('syntax_on') == 1 then
    vim.cmd('syntax reset')
  end

  vim.o.termguicolors = true
  vim.o.background = c.is_light and 'light' or 'dark'
  vim.g.colors_name = 'shijima-' .. target

  local bg = M.config.transparent and 'NONE' or c.bg
  local bg_nc = (M.config.dim_inactive and not M.config.transparent) and c.bg_dim or bg
  local hl = function(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  -- Editor UI
  hl('Normal',         { fg = c.fg, bg = bg })
  hl('NormalNC',       { fg = c.fg, bg = bg_nc })
  hl('NormalFloat',    { fg = c.fg, bg = c.bg_dim })
  hl('FloatBorder',    { fg = c.border, bg = c.bg_dim })
  hl('FloatTitle',     { fg = c.amber, bg = c.bg_dim, bold = true })
  hl('FloatFooter',    { fg = c.fg_dim, bg = c.bg_dim })
  hl('CursorLine',     { bg = c.bg_hl })
  hl('CursorColumn',   { bg = c.bg_hl })
  hl('ColorColumn',    { bg = c.bg_hl })
  hl('CursorLineNr',   { fg = c.amber, bold = true })
  hl('LineNr',         { fg = c.line_nr })
  hl('SignColumn',     { fg = c.fg_dim, bg = bg })
  hl('FoldColumn',     { fg = c.line_nr, bg = bg })
  hl('Folded',         { fg = c.fg_dim, bg = c.bg_hl })
  hl('Visual',         { bg = c.bg_sel })
  hl('VisualNOS',      { bg = c.bg_sel })
  hl('Search',         { fg = c.amber, bg = c.bg_sel, bold = true })
  hl('IncSearch',      { fg = c.bg, bg = c.amber, bold = true })
  hl('CurSearch',      { fg = c.bg, bg = c.amber, bold = true })
  hl('Substitute',     { fg = c.bg, bg = c.moss })
  hl('MatchParen',     { fg = c.amber, bg = c.bg_sel, bold = true })
  hl('QuickFixLine',   { bg = c.bg_sel, bold = true })
  hl('StatusLine',     { fg = c.fg, bg = c.bg_hl })
  hl('StatusLineNC',   { fg = c.fg_dim, bg = c.bg_dim })
  hl('WinBar',         { fg = c.fg, bg = bg, bold = true })
  hl('WinBarNC',       { fg = c.fg_dim, bg = bg_nc })
  local bg_ui = M.config.transparent and 'NONE' or c.bg_dim
  hl('TabLine',        { fg = c.fg_dim, bg = bg_ui })
  hl('TabLineFill',    { bg = bg_ui })
  hl('TabLineSel',     { fg = c.bg, bg = c.moss, bold = true })
  hl('WinSeparator',   { fg = c.border })
  hl('VertSplit',      { fg = c.border })
  hl('Pmenu',          { fg = c.fg, bg = c.bg_hl })
  hl('PmenuSel',       { fg = c.bg, bg = c.moss, bold = true })
  hl('PmenuSbar',      { bg = c.bg_dim })
  hl('PmenuThumb',     { bg = c.border })
  hl('PmenuMatch',     { fg = c.amber, bold = true })
  hl('PmenuMatchSel',  { fg = c.bg, bg = c.moss, bold = true })
  hl('NonText',        { fg = c.line_nr })
  hl('Whitespace',     { fg = c.line_nr })
  hl('EndOfBuffer',    { fg = c.line_nr, bg = bg })
  hl('Directory',      { fg = c.teal, bold = true })
  hl('Title',          { fg = c.amber, bold = true })
  hl('Question',       { fg = c.moss })
  hl('MoreMsg',        { fg = c.moss })
  hl('WarningMsg',     { fg = c.amber, bold = true })
  hl('ErrorMsg',       { fg = c.error, bold = true })
  hl('SpellBad',       { undercurl = true, sp = c.error })
  hl('SpellCap',       { undercurl = true, sp = c.amber })
  hl('SpellRare',      { undercurl = true, sp = c.lavender })
  hl('SpellLocal',     { undercurl = true, sp = c.teal })
  -- Neovim 0.10+ 標準 Diff ハイライト
  hl('Added',          { fg = c.moss })
  hl('Changed',        { fg = c.amber })
  hl('Removed',        { fg = c.coral })

  -- =========================================================================
  -- 静寂 (Shijima) 構文カラー設計:
  -- 色数を「コメント / 文字列 / キーワード / 定義・型」の 4 主役割に絞り、
  -- フィールド (sage)・組み込み定数 (lavender) は控えめな補助色に留める
  -- =========================================================================
  hl('Comment',        { fg = c.comment, italic = M.config.italic_comments })
  hl('String',         { fg = c.moss })
  hl('Character',      { fg = c.moss })
  hl('Constant',       { fg = c.fg })
  hl('Number',         { fg = c.sand })
  hl('Float',          { fg = c.sand })
  hl('Boolean',        { fg = c.lavender })
  hl('Identifier',     { fg = c.fg })
  hl('Function',       { fg = c.amber })
  hl('Statement',      { fg = c.coral })
  hl('Conditional',    { fg = c.coral })
  hl('Repeat',         { fg = c.coral })
  hl('Label',          { fg = c.coral })
  hl('Operator',       { fg = c.fg_dim })
  hl('Keyword',        { fg = c.coral })
  hl('Exception',      { fg = c.coral })
  hl('PreProc',        { fg = c.coral })
  hl('Include',        { fg = c.coral })
  hl('Define',         { fg = c.coral })
  hl('Macro',          { fg = c.fg })
  hl('Type',           { fg = c.teal })
  hl('StorageClass',   { fg = c.coral })
  hl('Structure',      { fg = c.coral })
  hl('Typedef',        { fg = c.coral })
  hl('Special',        { fg = c.fg_dim })
  hl('SpecialChar',    { fg = c.moss })
  hl('Delimiter',      { fg = c.fg_dim })
  hl('Underlined',     { fg = c.teal, underline = true })
  hl('Error',          { fg = c.error })
  hl('Todo',           { fg = c.bg, bg = c.amber, bold = true })

  -- Treesitter (Neovim 0.12) — 過剰な色分けを抑えてコードの骨格だけ静かに際立たせる
  hl('@comment',                { link = 'Comment' })
  hl('@string',                 { link = 'String' })
  hl('@string.escape',          { fg = c.moss })
  hl('@string.regexp',          { fg = c.moss })
  hl('@string.special',         { fg = c.moss })
  hl('@string.special.path',    { fg = c.moss })
  hl('@string.special.url',     { fg = c.teal, underline = true })
  hl('@number',                 { link = 'Number' })
  hl('@boolean',                { link = 'Boolean' })
  hl('@constant',               { fg = c.fg })
  hl('@constant.builtin',       { fg = c.lavender })
  hl('@keyword',                { link = 'Keyword' })
  hl('@keyword.function',       { fg = c.coral })
  hl('@keyword.return',         { fg = c.coral })
  hl('@keyword.import',         { fg = c.coral })
  hl('@keyword.type',           { fg = c.coral })
  hl('@keyword.operator',       { fg = c.coral })
  -- 関数・メソッドは「定義」を黄土 (amber)、呼び出し側を控えめな亜麻色 (sand) で分離する
  hl('@function',               { fg = c.amber })
  hl('@function.method',        { fg = c.amber })
  hl('@function.call',          { fg = c.sand })
  hl('@function.method.call',   { fg = c.sand })
  hl('@function.builtin',       { fg = c.sand })
  hl('@constructor',            { fg = c.fg })
  hl('@type',                   { fg = c.teal })
  hl('@type.builtin',           { fg = c.teal })
  hl('@type.definition',        { fg = c.teal })
  hl('@module',                 { fg = c.fg })
  hl('@namespace',              { fg = c.fg })
  hl('@variable',               { fg = c.fg })
  hl('@variable.builtin',       { fg = c.fg })
  hl('@variable.parameter',     { fg = c.fg })
  hl('@variable.member',        { fg = c.sage })
  hl('@property',               { fg = c.sage })
  hl('@attribute',              { fg = c.fg_dim })
  hl('@operator',               { fg = c.fg_dim })
  hl('@punctuation.bracket',    { fg = c.fg_dim })
  hl('@punctuation.delimiter',  { fg = c.fg_dim })
  hl('@punctuation.special',    { fg = c.fg_dim })
  hl('@tag',                    { fg = c.coral })
  hl('@tag.attribute',          { fg = c.fg_dim })
  hl('@markup.heading.1',       { fg = c.amber, bold = true })
  hl('@markup.heading.2',       { fg = c.moss, bold = true })
  hl('@markup.heading.3',       { fg = c.teal, bold = true })
  hl('@markup.heading.4',       { fg = c.coral, bold = true })
  hl('@markup.raw',             { fg = c.moss })
  hl('@markup.link',            { fg = c.teal, underline = true })
  hl('@markup.list',            { fg = c.fg_dim })
  hl('@diff.plus',              { fg = c.moss })
  hl('@diff.minus',             { fg = c.coral })
  hl('@diff.delta',             { fg = c.amber })

  -- LSP Semantic Tokens の過剰な上書きを抑止する
  -- (例: gopls の @lsp.type.namespace が "os/exec" の途中だけ別色に塗る現象を防止)
  for _, group in ipairs({
    '@lsp.type.namespace',
    '@lsp.type.variable',
    '@lsp.type.parameter',
    '@lsp.type.property',
    '@lsp.type.function',
    '@lsp.type.method',
    '@lsp.type.macro',
    '@lsp.type.string',
    '@lsp.type.comment',
    '@lsp.mod.readonly',
    '@lsp.mod.defaultLibrary',
    '@lsp.typemod.function.defaultLibrary',
    '@lsp.typemod.variable.defaultLibrary',
  }) do
    hl(group, {})
  end
  hl('@lsp.type.type', { fg = c.teal })
  hl('@lsp.type.struct', { fg = c.teal })
  hl('@lsp.type.interface', { fg = c.teal })
  hl('@lsp.typemod.function.declaration', { fg = c.amber })
  hl('@lsp.typemod.method.declaration', { fg = c.amber })

  -- LSP & Diagnostics
  hl('DiagnosticError',            { fg = c.error })
  hl('DiagnosticWarn',             { fg = c.amber })
  hl('DiagnosticInfo',             { fg = c.teal })
  hl('DiagnosticHint',             { fg = c.moss })
  hl('DiagnosticVirtualTextError', { fg = c.error, bg = c.diff_del })
  hl('DiagnosticVirtualTextWarn',  { fg = c.amber, bg = c.diff_chg })
  hl('DiagnosticVirtualTextInfo',  { fg = c.teal,  bg = c.bg_hl })
  hl('DiagnosticVirtualTextHint',  { fg = c.moss,  bg = c.diff_add })
  hl('DiagnosticUnderlineError',   { undercurl = true, sp = c.error })
  hl('DiagnosticUnderlineWarn',    { undercurl = true, sp = c.amber })
  hl('DiagnosticUnderlineInfo',    { undercurl = true, sp = c.teal })
  hl('DiagnosticUnderlineHint',    { undercurl = true, sp = c.moss })
  hl('LspReferenceText',           { bg = c.bg_sel })
  hl('LspReferenceRead',           { bg = c.bg_sel })
  hl('LspReferenceWrite',          { bg = c.bg_sel, underline = true })

  -- Diff & GitSigns & Diffview
  hl('DiffAdd',                  { bg = c.diff_add })
  hl('DiffChange',               { bg = c.diff_chg })
  hl('DiffDelete',               { bg = c.diff_del, fg = c.coral })
  hl('DiffText',                 { bg = c.diff_txt })
  hl('GitSignsAdd',              { fg = c.moss })
  hl('GitSignsChange',           { fg = c.amber })
  hl('GitSignsDelete',           { fg = c.coral })
  hl('DiffviewFilePanelTitle',   { fg = c.amber, bold = true })
  hl('DiffviewFilePanelCounter', { fg = c.moss })

  -- blink.cmp / nvim-cmp / Copilot
  hl('BlinkCmpMenu',              { fg = c.fg, bg = c.bg_dim })
  hl('BlinkCmpMenuBorder',        { fg = c.border, bg = c.bg_dim })
  hl('BlinkCmpMenuSelection',     { fg = c.bg, bg = c.moss, bold = true })
  hl('BlinkCmpLabelMatch',        { fg = c.amber, bold = true })
  hl('BlinkCmpLabelDetail',       { fg = c.fg_dim })
  hl('BlinkCmpLabelDescription',  { fg = c.comment })
  hl('BlinkCmpGhostText',         { fg = c.comment, italic = true })
  hl('BlinkCmpKindFunction',      { fg = c.amber })
  hl('BlinkCmpKindMethod',        { fg = c.amber })
  hl('BlinkCmpKindKeyword',       { fg = c.coral })
  hl('BlinkCmpKindStruct',        { fg = c.teal })
  hl('BlinkCmpKindInterface',     { fg = c.teal })
  hl('BlinkCmpKindClass',         { fg = c.teal })
  hl('BlinkCmpKindField',         { fg = c.sage })
  hl('BlinkCmpKindProperty',      { fg = c.sage })
  hl('BlinkCmpKindVariable',      { fg = c.fg })
  hl('BlinkCmpKindConstant',      { fg = c.lavender })
  hl('BlinkCmpKindSnippet',       { fg = c.moss })
  hl('CmpItemAbbrMatch',          { fg = c.amber, bold = true })
  hl('CmpItemAbbrMatchFuzzy',     { fg = c.amber, bold = true })
  hl('CmpItemKindFunction',       { fg = c.amber })
  hl('CmpItemKindMethod',         { fg = c.amber })
  hl('CmpItemKindKeyword',        { fg = c.coral })
  hl('CmpItemKindStruct',         { fg = c.teal })
  hl('CmpItemKindVariable',       { fg = c.fg })
  hl('CmpItemKindField',          { fg = c.sage })
  hl('CopilotSuggestion',         { fg = c.comment, italic = true })

  -- Telescope / fzf-lua
  hl('TelescopeNormal',           { fg = c.fg, bg = c.bg_dim })
  hl('TelescopeBorder',           { fg = c.border, bg = c.bg_dim })
  hl('TelescopeTitle',            { fg = c.bg, bg = c.moss, bold = true })
  hl('TelescopePromptTitle',      { fg = c.bg, bg = c.amber, bold = true })
  hl('TelescopeSelection',        { bg = c.bg_sel, bold = true })
  hl('TelescopeMatching',         { fg = c.amber, bold = true })
  hl('FzfLuaNormal',              { fg = c.fg, bg = c.bg_dim })
  hl('FzfLuaBorder',              { fg = c.border, bg = c.bg_dim })
  hl('FzfLuaTitle',               { fg = c.bg, bg = c.moss, bold = true })
  hl('FzfLuaFzfMatch',            { fg = c.amber, bold = true })

  -- which-key.nvim
  hl('WhichKey',          { fg = c.amber, bold = true })
  hl('WhichKeyGroup',     { fg = c.moss })
  hl('WhichKeyDesc',      { fg = c.fg })
  hl('WhichKeySeparator', { fg = c.comment })
  hl('WhichKeyNormal',    { bg = c.bg_dim })
  hl('WhichKeyBorder',    { fg = c.border, bg = c.bg_dim })

  -- snacks.nvim
  hl('SnacksPicker',       { fg = c.fg, bg = c.bg_dim })
  hl('SnacksPickerBorder', { fg = c.border, bg = c.bg_dim })
  hl('SnacksPickerTitle',  { fg = c.bg, bg = c.moss, bold = true })
  hl('SnacksPickerMatch',  { fg = c.amber, bold = true })

  -- indent-blankline.nvim
  hl('IblIndent',          { fg = c.bg_hl })
  hl('IblScope',           { fg = c.border })

  -- render-markdown.nvim
  hl('RenderMarkdownH1Bg',   { bg = c.diff_chg, fg = c.amber, bold = true })
  hl('RenderMarkdownH2Bg',   { bg = c.diff_add, fg = c.moss, bold = true })
  hl('RenderMarkdownH3Bg',   { bg = c.bg_hl,    fg = c.teal, bold = true })
  hl('RenderMarkdownCode',   { bg = c.bg_dim })
  hl('RenderMarkdownBullet', { fg = c.fg_dim })

  -- nvim-notify
  hl('NotifyERRORBorder', { fg = c.error })
  hl('NotifyWARNBorder',  { fg = c.amber })
  hl('NotifyINFOBorder',  { fg = c.teal })
  hl('NotifyDEBUGBorder', { fg = c.comment })
  hl('NotifyERRORTitle',  { fg = c.error })
  hl('NotifyWARNTitle',   { fg = c.amber })
  hl('NotifyINFOTitle',   { fg = c.teal })

  -- Terminal 16 colors (Bright 側 8-15 を通常色と明確に分離)
  local bright_delta = c.is_light and -18 or 18
  vim.g.terminal_color_0  = c.bg_dim
  vim.g.terminal_color_1  = c.coral
  vim.g.terminal_color_2  = c.moss
  vim.g.terminal_color_3  = c.amber
  vim.g.terminal_color_4  = c.teal
  vim.g.terminal_color_5  = c.lavender
  vim.g.terminal_color_6  = c.sage
  vim.g.terminal_color_7  = c.fg
  vim.g.terminal_color_8  = c.comment
  vim.g.terminal_color_9  = shift_hex(c.error, bright_delta)
  vim.g.terminal_color_10 = shift_hex(c.moss, bright_delta)
  vim.g.terminal_color_11 = shift_hex(c.amber, bright_delta)
  vim.g.terminal_color_12 = shift_hex(c.teal, bright_delta)
  vim.g.terminal_color_13 = shift_hex(c.lavender, bright_delta)
  vim.g.terminal_color_14 = shift_hex(c.sage, bright_delta)
  vim.g.terminal_color_15 = shift_hex(c.fg, bright_delta)

  -- ユーザー固有のハイライト上書きフック
  if type(M.config.on_highlights) == 'function' then
    M.config.on_highlights(hl, c)
  end

  -- lualine が読込済みかつ shijima/auto を利用中なら設定を保持したまま配色を同期する
  if package.loaded['lualine'] then
    local ok, lualine = pcall(require, 'lualine')
    if ok and type(lualine.get_config) == 'function' then
      local cfg = lualine.get_config()
      local theme = cfg and cfg.options and cfg.options.theme
      if theme == 'shijima' or theme == 'auto' then
        package.loaded['lualine.themes.shijima'] = nil
        pcall(lualine.setup, cfg)
      end
    end
  end
end

return M
