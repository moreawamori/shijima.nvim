#!/usr/bin/env python3
"""Synchronize Palette tables in README.md and README.ja.md from lua/shijima/palette.lua."""

from __future__ import annotations

import pathlib
import re
import sys

ROLES = [
    ('bg', '`bg`'),
    ('bg_hl', '`bg_hl`'),
    ('fg', '`fg`'),
    ('comment', '`comment`'),
    ('moss', '`moss` *(String)*'),
    ('teal', '`teal` *(Type)*'),
    ('amber', '`amber` *(Function)*'),
    ('coral', '`coral` *(Keyword)*'),
    ('error', '`error` *(Error)*'),
    ('sage', '`sage` *(Field)*'),
    ('sand', '`sand` *(Call / Number)*'),
    ('lavender', '`lavender` *(Builtin)*'),
]

START_MARKER = '<!-- PALETTE:START -->'
END_MARKER = '<!-- PALETTE:END -->'


def parse_palettes(path: pathlib.Path) -> dict[str, dict[str, str]]:
    palettes: dict[str, dict[str, str]] = {}
    current: str | None = None
    for line in path.read_text(encoding='utf-8').splitlines():
        m = re.match(r'\s+(deep|moss|mist|day)\s*=\s*\{', line)
        if m:
            current = m.group(1)
            palettes[current] = {}
        elif current:
            m2 = re.match(r"\s+(\w+)\s*=\s*'(#[\da-fA-F]{6})'", line)
            if m2:
                palettes[current][m2.group(1)] = m2.group(2)
    return palettes


def build_palette_table(palettes: dict[str, dict[str, str]]) -> str:
    lines = [
        '| Role | `deep` | `moss` | `mist` | `day` |',
        '| :--- | :---: | :---: | :---: | :---: |',
    ]
    for key, label in ROLES:
        row = ' | '.join(f"`{palettes[v][key]}`" for v in ('deep', 'moss', 'mist', 'day'))
        lines.append(f'| {label} | {row} |')
    return '\n'.join(lines)


def sync_file(readme_path: pathlib.Path, palettes: dict[str, dict[str, str]], table: str) -> int:
    text = readme_path.read_text(encoding='utf-8')

    if START_MARKER in text and END_MARKER in text:
        updated = re.sub(
            rf'{re.escape(START_MARKER)}.*?{re.escape(END_MARKER)}',
            f'{START_MARKER}\n{table}\n{END_MARKER}',
            text,
            flags=re.S,
        )
    else:
        updated, count = re.subn(
            r'(## Palette\s*\n\n)\| Role \|.*?(?=\n\n## |\Z)',
            rf'\1{START_MARKER}\n{table}\n{END_MARKER}',
            text,
            flags=re.S,
        )
        if count == 0:
            print(f'Palette section not found in {readme_path.name}.', file=sys.stderr)
            return 1

    # Keep Variants & Preview background hex codes in sync
    for v in ('deep', 'moss', 'mist', 'day'):
        bg = palettes[v]['bg']
        updated = re.sub(
            rf"(\|\s*\*\*`{v}`\*\*[^|]*\|\s*`)#[0-9A-Fa-f]{{6}}(`)",
            rf'\g<1>{bg}\g<2>',
            updated,
        )
        updated = re.sub(
            rf"(\*\*{v}\*\*[^(`]*\(`)#[0-9A-Fa-f]{{6}}(`\))",
            rf'\g<1>{bg}\g<2>',
            updated,
        )

    if updated != text:
        readme_path.write_text(updated, encoding='utf-8')
        print(f'Updated {readme_path.name} palette table.')
    else:
        print(f'{readme_path.name} palette table already up to date.')
    return 0


def main() -> int:
    root = pathlib.Path(__file__).resolve().parent.parent
    palette_path = root / 'lua' / 'shijima' / 'palette.lua'
    palettes = parse_palettes(palette_path)
    table = build_palette_table(palettes)

    rc = 0
    for name in ('README.md', 'README.ja.md'):
        target = root / name
        if target.exists():
            rc |= sync_file(target, palettes, table)
    return rc


if __name__ == '__main__':
    raise SystemExit(main())
