#!/usr/bin/env python3
# The picture fetch shows, still: the kanji 忍 in black on a washed red moon over
# a vermilion sky, with silver grass along the bottom.
# python3 fetch-art.py > fetch-art.ans   (needs Pillow and Noto Serif CJK)
# Each terminal cell holds two pixels (upper and lower half block).
import random
from PIL import Image, ImageDraw, ImageFont

W, H = 30, 42
SKY, MOON, INK, GRASS = (176, 60, 44), (217, 154, 143), (18, 19, 24), (140, 44, 34)
im = Image.new("RGB", (W, H), SKY)
d = ImageDraw.Draw(im)
d.ellipse((1, 2, 28, 29), fill=MOON)

font = ImageFont.truetype("/usr/share/fonts/noto-cjk/NotoSerifCJK-Black.ttc", 22, index=0)
mask = Image.new("L", (W, H), 0)
ImageDraw.Draw(mask).text((W // 2, 15), "忍", font=font, fill=255, anchor="mm")
im.paste(INK, mask=mask.point(lambda v: 255 if v > 110 else 0))

random.seed(7)
for colour, base, tall in ((GRASS, 39, 11), (INK, 42, 9)):
    for x in range(0, W):
        top = base - random.randint(2, tall)
        d.line((x, H, x, base - 2), fill=colour)
        d.line((x, base - 2, min(W - 1, x + 3), top), fill=colour)

px = im.load()
for y in range(0, H, 2):
    line = "".join("\x1b[38;2;%d;%d;%dm\x1b[48;2;%d;%d;%dm▀" % (px[x, y] + px[x, y + 1]) for x in range(W))
    print(line + "\x1b[0m")
