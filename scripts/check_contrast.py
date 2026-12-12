#!/usr/bin/env python3
"""Verify WCAG 2.1, APCA Lc, and OKLCH iso-luminance for lua/shijima/palette.lua."""

from __future__ import annotations

import math
import pathlib
import re
import sys

MIN_WCAG = {
    'fg': 7.0,
    'fg_dim': 4.5,
    'comment': 4.2,
    'moss': 4.5,
    'teal': 4.5,
    'amber': 4.5,
    'coral': 4.5,
    'error': 4.5,
    'sage': 4.5,
    'sand': 4.5,
    'lavender': 4.5,
}

ISO_ACCENT_KEYS = ('moss', 'teal', 'amber', 'coral', 'sand', 'lavender')
MAX_ACCENT_DELTA_L = 0.010


def hex_to_rgb(h: str) -> tuple[float, float, float]:
    h = h.lstrip('#')
    return tuple(int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4))  # type: ignore[return-value]


def srgb_to_linear(c: float) -> float:
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def rel_lum(h: str) -> float:
    r, g, b = (srgb_to_linear(x) for x in hex_to_rgb(h))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def wcag_ratio(c1: str, c2: str) -> float:
    l1, l2 = rel_lum(c1), rel_lum(c2)
    hi, lo = max(l1, l2), min(l1, l2)
    return (hi + 0.05) / (lo + 0.05)


def apca_lc(txt_hex: str, bg_hex: str) -> float:
    def y_apca(h: str) -> float:
        r, g, b = hex_to_rgb(h)
        return (r ** 2.4) * 0.2126729 + (g ** 2.4) * 0.7151522 + (b ** 2.4) * 0.0721750

    yt, yb = y_apca(txt_hex), y_apca(bg_hex)
    if yt < 0.022:
        yt += (0.022 - yt) ** 1.414
    if yb < 0.022:
        yb += (0.022 - yb) ** 1.414
    if abs(yb - yt) < 0.0005:
        return 0.0
    if yb > yt:
        sapc = (yb ** 0.56 - yt ** 0.57) * 1.14
        return 0.0 if sapc < 0.1 else (sapc - 0.027) * 100.0
    sapc = (yb ** 0.65 - yt ** 0.62) * 1.14
    return 0.0 if sapc > -0.1 else (sapc + 0.027) * 100.0


def rgb_to_oklch(h: str) -> tuple[float, float, float]:
    r, g, b = (srgb_to_linear(x) for x in hex_to_rgb(h))
    l = 0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b
    m = 0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b
    s = 0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b
    l_, m_, s_ = l ** (1 / 3), m ** (1 / 3), s ** (1 / 3)
    L = 0.2104542553 * l_ + 0.7936177850 * m_ - 0.0040720468 * s_
    a = 1.9779984951 * l_ - 2.4285922050 * m_ + 0.4505937099 * s_
    b_ = 0.0259040371 * l_ + 0.7827717662 * m_ - 0.8086757660 * s_
    C = math.sqrt(a * a + b_ * b_)
    H = math.degrees(math.atan2(b_, a)) % 360.0
    return L, C, H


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


def main() -> int:
    root = pathlib.Path(__file__).resolve().parent.parent
    palette_path = root / 'lua' / 'shijima' / 'palette.lua'
    palettes = parse_palettes(palette_path)
    if not palettes:
        print(f'ERROR: no palettes parsed from {palette_path}', file=sys.stderr)
        return 1

    failures: list[str] = []
    for name in ('deep', 'moss', 'mist', 'day'):
        p = palettes[name]
        bg = p['bg']
        bL, bC, bH = rgb_to_oklch(bg)
        accent_Ls = [rgb_to_oklch(p[k])[0] for k in ISO_ACCENT_KEYS]
        delta_L = max(accent_Ls) - min(accent_Ls)
        iso_ok = delta_L <= MAX_ACCENT_DELTA_L
        if not iso_ok:
            failures.append(f'{name} iso-luminance: delta_L={delta_L:.4f} > {MAX_ACCENT_DELTA_L:.3f}')

        print(
            f'=== {name.upper()} bg={bg} OKLCH(L={bL:.3f}, C={bC:.3f}, H={bH:5.1f}) '
            f'accent ΔL={delta_L:.4f} ({"OK" if iso_ok else "FAIL"}) ==='
        )
        for key, threshold in MIN_WCAG.items():
            val = p[key]
            L, C, H = rgb_to_oklch(val)
            cr = wcag_ratio(val, bg)
            lc = apca_lc(val, bg)
            status = 'OK' if cr >= threshold else 'FAIL'
            if status == 'FAIL':
                failures.append(f'{name}.{key} ({val}): WCAG {cr:.2f} < {threshold:.2f}')
            print(
                f'  [{status:4s}] {key:10s} {val}  L={L:.3f} C={C:.3f}  '
                f'WCAG={cr:5.2f} (min {threshold:4.1f})  APCA={lc:6.1f}'
            )

    if failures:
        print('\nContrast / iso-luminance check FAILED:', file=sys.stderr)
        for item in failures:
            print(f'  - {item}', file=sys.stderr)
        return 1

    print('\nAll contrast and OKLCH iso-luminance checks passed.')
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
