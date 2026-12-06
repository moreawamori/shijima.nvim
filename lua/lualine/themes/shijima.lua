-- Shijima の現在バリアントに自動追従する lualine テーマ
local c = require('shijima').get_palette()

return {
  normal = {
    a = { bg = c.moss, fg = c.bg, gui = 'bold' },
    b = { bg = c.bg_sel, fg = c.fg },
    c = { bg = c.bg_hl, fg = c.fg_dim },
  },
  insert = {
    a = { bg = c.teal, fg = c.bg, gui = 'bold' },
    b = { bg = c.bg_sel, fg = c.fg },
  },
  visual = {
    a = { bg = c.amber, fg = c.bg, gui = 'bold' },
    b = { bg = c.bg_sel, fg = c.fg },
  },
  replace = {
    a = { bg = c.coral, fg = c.bg, gui = 'bold' },
    b = { bg = c.bg_sel, fg = c.fg },
  },
  command = {
    a = { bg = c.lavender, fg = c.bg, gui = 'bold' },
    b = { bg = c.bg_sel, fg = c.fg },
  },
  inactive = {
    a = { bg = c.bg_dim, fg = c.fg_dim },
    b = { bg = c.bg_dim, fg = c.fg_dim },
    c = { bg = c.bg_dim, fg = c.comment },
  },
}
