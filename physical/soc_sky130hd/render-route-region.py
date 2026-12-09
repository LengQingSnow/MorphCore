"""Plot persistent DRT markers and standard-cell coverage on the same 100 µm grid."""
import argparse
import csv
import math
from collections import Counter
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont
from route_marker_io import grid, load_report

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("earlier", type=Path)
parser.add_argument("later", type=Path)
parser.add_argument("placement", type=Path, help="grt-100um-area.tsv from routing-density.tcl")
parser.add_argument("output", type=Path)
parser.add_argument("--font", type=Path, default=Path("C:/Windows/Fonts/msyh.ttc"))
args = parser.parse_args()

first, _ = load_report(args.earlier)
second, _ = load_report(args.later)
retained = first & second
locations = Counter()
for (_, _, _, bbox), count in retained.items():
    locations[grid(bbox)] += count
with args.placement.open(encoding="utf-8", newline="") as f:
    density = {(int(row["x_um"]), int(row["y_um"])): float(row["occupied_pct_of_100um_square"])
               for row in csv.DictReader(f, delimiter="\t")}

# Die size is the DIE_AREA in this design's config.mk. Keep the same region across iterations.
width_um, height_um = 1720, 1920
region = [(1000, 500), (1100, 500), (1000, 600), (1100, 600)]
all_marks = sum(retained.values())
inside = sum(locations[tile] for tile in region)
low, high = min(density[t] for t in region), max(density[t] for t in region)

image = Image.new("RGB", (1500, 1095), "white")
draw = ImageDraw.Draw(image)
ink, secondary = "#152536", "#405569"
fonts = {s: ImageFont.truetype(str(args.font), s) for s in (17, 19, 22, 24, 30, 36)}

def label(x, y, text, size, color=ink, anchor="lt"):
    draw.text((x, y), text, fill=color, font=fonts[size], anchor=anchor)

def shade(ratio, dark):
    return tuple(round(start + (end - start) * max(0, min(1, ratio)))
                 for start, end in zip((245, 248, 250), dark))

def panel(x, data, ticks, transform, dark, title, units):
    y, scale = 185, 0.35
    xmax, ymax = x + width_um * scale, y + height_um * scale
    label(x, 133, title, 24)
    scale_max = max(transform(ticks[-1]), transform(max(data.values(), default=0)))
    draw.rectangle((x, y, xmax, ymax), fill=shade(0, dark))
    for (u, v), value in data.items():
        if not (0 <= u < width_um and 0 <= v < height_um):
            raise ValueError(f"Tile {(u,v)} outside configured die")
        draw.rectangle((x + u*scale, ymax - min(v+100,height_um)*scale,
                        x + min(u+100,width_um)*scale, ymax - v*scale),
                       fill=shade(transform(value)/scale_max, dark))
    draw.rectangle((x, y, xmax, ymax), outline=secondary, width=2)
    for u in (0, 500, 1000, 1500):
        pos = x + u*scale
        draw.line((pos, ymax, pos, ymax+6), fill=secondary)
        label(pos, ymax+10, str(u), 17, secondary, "mt")
    for v in (0, 500, 1000, 1500, 1900):
        pos = ymax - v*scale
        draw.line((x-6, pos, x, pos), fill=secondary)
        label(x-10, pos, str(v), 17, secondary, "rm")
    box = (x+1000*scale, ymax-700*scale, x+1200*scale, ymax-500*scale)
    draw.rectangle(box, outline="white", width=5)
    draw.rectangle(box, outline="#dc4b16", width=3)
    label(x, 908, units, 19)
    for pixel in range(280):
        draw.line((x+pixel, 943, x+pixel, 955), fill=shade(pixel/279, dark))
    for tick in ticks:
        at = x + 279*transform(tick)/scale_max
        draw.line((at, 955, at, 960), fill=ink)
        label(at, 964, str(tick), 17, secondary, "mt")

label(76, 28, "MorphCore 整机详细布线", 36)
label(78, 90, "两张图使用同一组版图坐标（µm），每格 100 × 100 µm。橙框标出同一位置。", 22, secondary)
largest = max(locations.values(), default=0)
mark_ticks = [n for n in (0, 1, 10, 100, 1000, 10000) if n <= largest] or [0, 1]
panel(88, locations, mark_ticks, math.log1p, (24,65,124), "两轮报告中留在原位的冲突", "每格标记数（对数色阶）")
panel(824, density, [0, 20, 40, 60, 80, 100], float, (13,102,93),
      "全局布线时的标准单元面积占比", "每格标准单元占比（%）")
label(78, 1011, f"橙框内有 {inside:,} / {all_marks:,} 条原地保留的标记。框中四格的标准单元面积占比为 {low:.1f}% 至 {high:.1f}%。", 22)
label(78, 1057, f"输入为 {args.earlier.name}、{args.later.name}。计数限于报告中可逐项核对的记录。", 17, secondary)
image.save(args.output)
print(f"{args.output}: persistent={all_marks} highlighted={inside} density={low}..{high}")
