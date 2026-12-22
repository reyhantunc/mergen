#!/usr/bin/python3
"""Render Mergen's original M/focus logo with outlined vector typography.
Build-time system pycairo only; the app has no new package or network dependency.
"""
from pathlib import Path
import cairo

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / 'assets' / 'brand'
WIDTH, HEIGHT = 600, 140
PALETTES = {
    'dark': ('#80F0CB', '#2CB78D', '#F1F8F5', '#A9BDB4', '#E8BF78'),
    'light': ('#008061', '#00533F', '#10251D', '#4D665B', '#A56A17'),
}

def color(hex_value):
    value = hex_value.lstrip('#')
    return tuple(int(value[i:i + 2], 16) / 255 for i in (0, 2, 4))

def polygon(ctx, points):
    ctx.move_to(*points[0])
    for point in points[1:]:
        ctx.line_to(*point)
    ctx.close_path()

def outlined_type(ctx, text, x, baseline, size, fill, spacing):
    ctx.select_font_face('DejaVu Sans', cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    ctx.set_font_size(size)
    ctx.set_source_rgb(*color(fill))
    for glyph in text:
        advance = ctx.text_extents(glyph)[4]
        ctx.move_to(x, baseline)
        ctx.text_path(glyph)
        ctx.fill()
        x += advance + spacing
    return x

def draw(ctx, palette):
    bright, deep, text, muted, gold = palette
    ctx.set_line_join(cairo.LINE_JOIN_MITER)
    ctx.set_line_cap(cairo.LINE_CAP_SQUARE)
    # Original monogram: split peaks, central focus and open optical brackets.
    ctx.set_source_rgb(*color(deep))
    ctx.set_line_width(3.5)
    ctx.move_to(8, 43); ctx.line_to(8, 14); ctx.line_to(37, 14)
    ctx.move_to(112, 95); ctx.line_to(112, 126); ctx.line_to(82, 126)
    ctx.stroke()
    gradient = cairo.LinearGradient(24, 26, 102, 114)
    gradient.add_color_stop_rgb(0, *color(bright))
    gradient.add_color_stop_rgb(1, *color(deep))
    ctx.set_source(gradient)
    polygon(ctx, [(19, 112), (19, 29), (31, 22), (60, 56),
                  (89, 22), (101, 29), (101, 112), (81, 112),
                  (81, 60), (60, 85), (39, 60), (39, 112)])
    ctx.fill()
    # A small focus diamond gives the mark a distinct top silhouette.
    ctx.set_source_rgb(*color(gold))
    polygon(ctx, [(60, 18), (68, 28), (60, 38), (52, 28)])
    ctx.fill()
    # All type becomes paths in SVG: no font loading when the logo is used.
    ctx.select_font_face('DejaVu Sans', cairo.FONT_SLANT_NORMAL, cairo.FONT_WEIGHT_BOLD)
    ctx.set_font_size(80)
    advance = sum(ctx.text_extents(g)[4] for g in 'MERGEN')
    tracking = (418 - advance) / 5
    outlined_type(ctx, 'MERGEN', 158, 95, 80, text, tracking)
    outlined_type(ctx, 'HABER · OYUN · KEŞİF', 162, 123, 11, muted, 3.1)


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for theme, palette in PALETTES.items():
        svg = cairo.SVGSurface(str(OUT / f'mergen-logo-{theme}.svg'), WIDTH, HEIGHT)
        draw(cairo.Context(svg), palette)
        svg.finish()
        png = cairo.ImageSurface(cairo.FORMAT_ARGB32, WIDTH * 4, HEIGHT * 4)
        ctx = cairo.Context(png)
        ctx.scale(4, 4)
        draw(ctx, palette)
        png.write_to_png(str(OUT / f'mergen-logo-{theme}.png'))
        print(theme, 'SVG + transparent 2400x560 PNG generated')

if __name__ == '__main__':
    main()
