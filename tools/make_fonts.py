"""Convert a TrueType font into the bitmap fonts Connect IQ loads (BMFont text format).

Usage: uv run --no-project --with pillow --with fonttools python tools/make_fonts.py <font.ttf> resources/fonts
"""
import io
import pathlib
import string
import sys

from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from PIL import Image, ImageDraw, ImageFont

SEMIBOLD, MEDIUM = 600, 500
NORMAL_WIDTH = 100
GAP = 2
DIGITS = string.digits
CAPITALS = string.ascii_uppercase

# name: (size, weight, extra letter spacing, characters)
FONTS = {
    "time": (122, SEMIBOLD, 0, DIGITS + ":"),
    "main": (44, SEMIBOLD, 0, DIGITS + "-"),
    "quiet": (24, MEDIUM, 0, DIGITS + "-h°% " + CAPITALS),
    "label": (17, MEDIUM, 1, CAPITALS),
}


def tabular_glyphs(font):
    """Glyph name to its tabular twin, from the font's tnum feature."""
    gsub = font["GSUB"].table
    lookups = {
        index
        for record in gsub.FeatureList.FeatureRecord
        if record.FeatureTag == "tnum"
        for index in record.Feature.LookupListIndex
    }
    mapping = {}
    for index in lookups:
        for subtable in gsub.LookupList.Lookup[index].SubTable:
            mapping.update(getattr(subtable, "ExtSubTable", subtable).mapping)
    return mapping


def load(path, size, weight):
    font = TTFont(path)
    if "fvar" in font:
        font = instantiateVariableFont(font, {"wght": weight, "wdth": NORMAL_WIDTH})
    if "GSUB" in font:
        twins = tabular_glyphs(font)
        for table in font["cmap"].tables:
            table.cmap = {code: twins.get(glyph, glyph) for code, glyph in table.cmap.items()}
    data = io.BytesIO()
    font.save(data)
    data.seek(0)
    return ImageFont.truetype(data, size, layout_engine=ImageFont.Layout.BASIC)


def convert(path, out, name, size, weight, spacing, chars):
    font = load(path, size, weight)
    boxes = {c: font.getbbox(c, anchor="ls") for c in chars}
    if len({round(font.getlength(d)) for d in DIGITS}) != 1:
        sys.exit(f"make_fonts: digits of {path} differ in width, so the time would shift")
    base = max(-top for _, top, _, _ in boxes.values())
    descent = max(0, max(bottom for _, _, _, bottom in boxes.values()))
    line = base + descent
    sheet_width = sum(right - left + GAP for left, _, right, _ in boxes.values())

    sheet = Image.new("L", (sheet_width, line), 0)
    draw = ImageDraw.Draw(sheet)
    rows, x = [], 0
    for char, (left, _, right, _) in boxes.items():
        width = right - left
        draw.text((x - left, base), char, fill=255, font=font, anchor="ls")
        advance = round(font.getlength(char)) + spacing
        rows.append(
            f"char id={ord(char)} x={x} y=0 width={width} height={line} "
            f"xoffset={left} yoffset=0 xadvance={advance} page=0 chnl=15"
        )
        x += width + GAP

    sheet.save(out / f"{name}.png")
    header = [
        f'info face="{name}" size={size} bold=0 italic=0 charset="" unicode=1 stretchH=100 '
        "smooth=1 aa=1 padding=0,0,0,0 spacing=0,0 outline=0",
        f"common lineHeight={line} base={base} scaleW={sheet_width} scaleH={line} pages=1 packed=0 "
        "alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4",
        f'page id=0 file="{name}.png"',
        f"chars count={len(rows)}",
    ]
    (out / f"{name}.fnt").write_text("\n".join(header + rows) + "\n")


def main():
    path, out = sys.argv[1], pathlib.Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    for name, spec in FONTS.items():
        convert(path, out, name, *spec)


if __name__ == "__main__":
    main()
