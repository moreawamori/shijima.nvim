#!/usr/bin/env python3
"""Generate README preview screenshots by loading shijima.nvim in headless Neovim."""

from __future__ import annotations

import json
import pathlib
import subprocess
import tempfile
from PIL import Image, ImageDraw, ImageFont

SAMPLE_GO = """\
// ------------------------------------------------------------------
// Unified Diff パーサ（ハンク単位の独立パッチを生成する）
// ------------------------------------------------------------------

type parsedHunk struct {
\tHeader  string
\tSummary string
\tPatch   string
\tLineNr  int
}

var hunkNewLineRe = regexp.MustCompile(`\\+(\\d+)`)

func parseDiffHunks(diffText string) []parsedHunk {
\tdiffText = strings.ReplaceAll(diffText, "\\r\\n", "\\n")
\tif strings.TrimSpace(diffText) == "" {
\t\treturn nil
\t}
\tlines := strings.Split(strings.TrimRight(diffText, "\\n"), "\\n")
\treturn collectHunks(lines)
}
"""

VARIANT_LABELS = [
    ('deep', '墨 (Sumi)・深夜向け低ハレーション'),
    ('moss', '苔 (Moss)・標準ダーク'),
    ('mist', '鈍色霧 (Mist)・ソフトダーク'),
    ('day',  '古紙和紙 (Dusk Paper)・ライト'),
]


def resolve_font(query: str) -> tuple[str, int]:
    out = subprocess.check_output(
        ['fc-match', '-f', '%{file}|%{index}', query], text=True
    ).strip()
    path, idx = out.split('|')
    return path, int(idx)


def dump_from_nvim(repo: pathlib.Path, work: pathlib.Path, variant: str) -> dict:
    sample_path = work / 'git.go'
    sample_path.write_text(SAMPLE_GO, encoding='utf-8')
    dump_json = work / f'{variant}_dump.json'
    script_lua = work / f'run_{variant}.lua'

    lua_cmd = f"""
local s = require('shijima')
s.load('{variant}')
local c = s.get_palette('{variant}')
vim.api.nvim_set_hl(0, 'ShijimaField', {{ link = '@variable.member' }})
vim.api.nvim_set_hl(0, 'ShijimaBuiltin', {{ link = '@constant.builtin' }})
vim.api.nvim_set_hl(0, 'ShijimaCall', {{ link = '@function.call' }})
vim.api.nvim_set_hl(0, 'ShijimaDim', {{ link = '@punctuation.bracket' }})
vim.cmd([[
  syntax clear
  syntax match Comment "//.*$"
  syntax region String start=+"+ skip=+\\\\"+ end=+"+
  syntax region String start=+`+ end=+`+
  syntax keyword Keyword type struct var func if return
  syntax keyword Type string int parsedHunk
  syntax keyword ShijimaBuiltin nil true false
  syntax match Function "\\<parseDiffHunks\\>"
  syntax match ShijimaCall "\\<\\(MustCompile\\|ReplaceAll\\|TrimSpace\\|Split\\|TrimRight\\|collectHunks\\)\\>"
  syntax match ShijimaField "\\<\\(Header\\|Summary\\|Patch\\|LineNr\\)\\>"
  syntax match ShijimaDim "[{{}}()\\[\\],:=]"
]])
local lines_out = {{}}
local total = vim.fn.line('$')
for lnum = 1, total do
  local line = vim.fn.getline(lnum)
  local segs = {{}}
  local col = 1
  while col <= #line do
    local b = line:byte(col)
    local step = 1
    if b >= 240 then step = 4
    elseif b >= 224 then step = 3
    elseif b >= 192 then step = 2
    end
    local ch = line:sub(col, col + step - 1)
    local id = vim.fn.synIDtrans(vim.fn.synID(lnum, col, 1))
    local fg = vim.fn.synIDattr(id, 'fg#', 'gui')
    if fg == '' then fg = c.fg end
    if #segs > 0 and segs[#segs][2] == fg then
      segs[#segs][1] = segs[#segs][1] .. ch
    else
      table.insert(segs, {{ ch, fg }})
    end
    col = col + step
  end
  table.insert(lines_out, segs)
end
local f = io.open('{dump_json}', 'w')
f:write(vim.fn.json_encode({{ palette = c, lines = lines_out }}))
f:close()
"""
    script_lua.write_text(lua_cmd, encoding='utf-8')
    subprocess.run(
        [
            'nvim', '--headless', '-n', '-u', 'NONE',
            '--cmd', f'set rtp+={repo}',
            str(sample_path),
            '-c', f'luafile {script_lua}',
            '+qa!',
        ],
        check=True,
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    return json.loads(dump_json.read_text(encoding='utf-8'))


def render_screenshot(data: dict, variant: str, label: str, out_png: pathlib.Path, fonts: dict) -> None:
    p = data['palette']
    S = 2
    W, H = 960 * S, 600 * S
    img = Image.new('RGB', (W, H), p['bg'])
    d = ImageDraw.Draw(img)

    # Titlebar
    tb_h = 40 * S
    d.rectangle([0, 0, W, tb_h], fill=p['bg_dim'])
    d.line([0, tb_h, W, tb_h], fill=p['bg_hl'], width=S)
    for i, col in enumerate((p['coral'], p['amber'], p['moss'])):
        cx = (20 + i * 20) * S
        cy = tb_h // 2
        r = 6 * S
        d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=col)
    title = f"shijima-{variant} — {label} ({p['bg']})"
    d.text((84 * S, 10 * S), title, font=fonts['title'], fill=p['fg'])

    # Editor body
    y0 = tb_h + 14 * S
    lh = 23 * S
    for idx, segs in enumerate(data['lines']):
        y = y0 + idx * lh
        is_cur = (idx == 13)
        if is_cur:
            d.rectangle([0, y - 2 * S, W, y + lh - 2 * S], fill=p['bg_hl'])
        lnum_str = f'{idx + 82:3d}'
        d.text(
            (16 * S, y),
            lnum_str,
            font=fonts['code_b'] if is_cur else fonts['code'],
            fill=p['amber'] if is_cur else p['line_nr'],
        )
        x = 68 * S
        for txt, fg in segs:
            txt_exp = txt.replace('\t', '    ')
            d.text((x, y), txt_exp, font=fonts['code'], fill=fg)
            x += int(d.textlength(txt_exp, font=fonts['code']))

    # Statusline (lualine shijima theme)
    sl_h = 30 * S
    cmd_h = 32 * S
    sl_y = H - cmd_h - sl_h
    d.rectangle([0, sl_y, W, sl_y + sl_h], fill=p['bg_hl'])

    def draw_seg(x_start: int, text: str, bg_c: str, fg_c: str, bold: bool = False, pad: int = 14) -> int:
        fnt = fonts['sl_b'] if bold else fonts['sl']
        tw = int(d.textlength(text, font=fnt))
        w = tw + pad * 2 * S
        d.rectangle([x_start, sl_y, x_start + w, sl_y + sl_h], fill=bg_c)
        d.text((x_start + pad * S, sl_y + 6 * S), text, font=fnt, fill=fg_c)
        return x_start + w

    x = draw_seg(0, 'NORMAL', p['moss'], p['bg'], bold=True)
    x = draw_seg(x, 'main', p['bg_sel'], p['fg'])
    d.text((x + 14 * S, sl_y + 6 * S), 'vim/rc/goda-fi/git.go', font=fonts['sl'], fill=p['fg_dim'])

    rx = W
    for text, bg_c, fg_c, bold in (
        ('95:1', p['moss'], p['bg'], True),
        ('95%', p['bg_sel'], p['fg'], False),
        ('go', p['bg_hl'], p['fg_dim'], False),
        ('utf-8', p['bg_hl'], p['fg_dim'], False),
    ):
        fnt = fonts['sl_b'] if bold else fonts['sl']
        tw = int(d.textlength(text, font=fnt))
        w = tw + 24 * S
        rx -= w
        d.rectangle([rx, sl_y, rx + w, sl_y + sl_h], fill=bg_c)
        if bg_c == p['bg_hl']:
            d.line([rx, sl_y + 4 * S, rx, sl_y + sl_h - 4 * S], fill=p['border'], width=S)
        d.text((rx + 12 * S, sl_y + 6 * S), text, font=fnt, fill=fg_c)

    # Cmdline
    d.rectangle([0, H - cmd_h, W, H], fill=p['bg'])
    d.text((14 * S, H - cmd_h + 5 * S), f':Shijima {variant}', font=fonts['code'], fill=p['fg'])

    out_img = img.resize((960, 600), Image.Resampling.LANCZOS)
    out_img.save(out_png, optimize=True)


def main() -> int:
    repo = pathlib.Path(__file__).resolve().parent.parent
    assets_dir = repo / 'assets'
    assets_dir.mkdir(exist_ok=True)

    S = 2
    mono_p, mono_i = resolve_font('Noto Sans Mono CJK JP')
    mono_bp, mono_bi = resolve_font('Noto Sans Mono CJK JP:bold')
    sans_bp, sans_bi = resolve_font('Noto Sans CJK JP:bold')
    fonts = {
        'code': ImageFont.truetype(mono_p, 16 * S, index=mono_i),
        'code_b': ImageFont.truetype(mono_bp, 16 * S, index=mono_bi),
        'title': ImageFont.truetype(sans_bp, 14 * S, index=sans_bi),
        'sl': ImageFont.truetype(mono_p, 14 * S, index=mono_i),
        'sl_b': ImageFont.truetype(mono_bp, 14 * S, index=mono_bi),
    }

    with tempfile.TemporaryDirectory() as tmp:
        work = pathlib.Path(tmp)
        for variant, label in VARIANT_LABELS:
            data = dump_from_nvim(repo, work, variant)
            out_png = assets_dir / f'shijima_{variant}.png'
            render_screenshot(data, variant, label, out_png, fonts)
            print(f'Generated {out_png.relative_to(repo)} ({out_png.stat().st_size} bytes)')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
