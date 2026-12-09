"""Display the five SKY130HD metal layers on a common spatial and color scale."""
import argparse
import csv
import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("grid", type=Path, help="grt-guides-per-100um.tsv")
parser.add_argument("output", type=Path)
parser.add_argument("--font", type=Path, default=Path("C:/Windows/Fonts/msyh.ttc"))
args = parser.parse_args()
layers = [f"met{i}" for i in range(1, 6)]
maps = {layer: {} for layer in layers}
with args.grid.open(encoding="utf-8", newline="") as f:
    for row in csv.DictReader(f, delimiter="\t"):
        layer = row["layer"]
        if layer in maps:
            xy = int(row["x_um"]), int(row["y_um"])
            if xy in maps[layer]:
                raise ValueError(f"Duplicate tile {xy} on {layer}")
            maps[layer][xy] = int(row["nets_with_guide_overlap"])

width_um, height_um = 1720, 1920  # DIE_AREA in config.mk
max_count = max(max(data.values()) for data in maps.values())
image = Image.new("RGB", (1800, 737), "white")
draw = ImageDraw.Draw(image)
fonts = {size: ImageFont.truetype(str(args.font), size) for size in (17, 20, 23, 31, 39)}
ink = "#162b3b"

def label(x, y, t, size=20, anchor="lt"):
    draw.text((x,y), t, font=fonts[size], fill=ink, anchor=anchor)

def color(fraction):
    return tuple(round(a + fraction * (b-a)) for a,b in zip((247,249,250),(0,75,105)))

label(55, 24, "MorphCore 整机 · 逐层看全局布线导轨", 39)
label(55, 90, "五层共用同一坐标和色阶。每格 100 × 100 µm，颜色越深，经过这格的不同网络越多。", 23)
scale, y = 0.16, 190
for i, layer in enumerate(layers):
    x = 75 + i*347
    right, bottom = x+width_um*scale, y+height_um*scale
    label(x, 135, layer, 31)
    draw.rectangle((x, y, right, bottom), fill=color(0))
    for (u,v), count in maps[layer].items():
        if not (0 <= u < width_um and 0 <= v < height_um):
            raise ValueError(f"Tile outside the die: {u}, {v}")
        box = (x+u*scale, bottom-min(v+100,height_um)*scale,
               x+min(u+100,width_um)*scale, bottom-v*scale)
        draw.rectangle(box, fill=color(math.log1p(count)/math.log1p(max_count)))
    draw.rectangle((x,y,right,bottom), outline="#435462", width=2)
    box = (x+1000*scale, bottom-700*scale, x+1200*scale, bottom-500*scale)
    draw.rectangle(box, outline="white", width=4)
    draw.rectangle(box, outline="#ea5719", width=2)
    for u in (0, 800, 1600):
        label(x+u*scale, bottom+6, str(u), 17, "mt")
    if i == 0:
        for v in (0, 900, 1800):
            label(x-7,bottom-v*scale,str(v),17,"rm")
    label(x, bottom+40, f"单格最多 {max(maps[layer].values()):,} 个网", 20)

left, length = 58, 590
label(left, 591, "每格经过的网络数", 20)
for k in range(length):
    draw.line((left+k, 628, left+k, 642), fill=color(k/(length-1)))
for n in (0, 1, 5, 10, 50, 100, 500, 1000):
    q = left + (length-1)*math.log1p(n)/math.log1p(max_count)
    draw.line((q,642,q,649),fill=ink)
    label(q,653,str(n),17,"mt")
label(735, 597, "橙框是第 5 轮与第 10 轮中冲突反复出现的位置。", 20)
label(735, 634, "导轨是全局布线分给网络的走线区域，详细布线随后在里面选轨和放过孔。", 20)
label(57, 700, "数据来自 10 ns 正式候选。金属覆盖面积、电源环和 SRAM 宏内部图形需另外查看。", 17)
image.save(args.output)
