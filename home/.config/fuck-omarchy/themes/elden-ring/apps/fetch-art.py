#!/usr/bin/env python3
# The picture fetch shows, still: a golden Erdtree against a starry blue night,
# a dark ridge below it and glowing blue flowers in front.
# python3 fetch-art.py > fetch-art.ans   (needs Pillow)
# Each terminal cell holds two pixels (upper and lower half block).
import math, random
from PIL import Image, ImageDraw

W, H = 30, 42
im = Image.new("RGB", (W, H))
d = ImageDraw.Draw(im)
for y in range(H):  # night sky, lighter towards the horizon
    t = y / H
    d.line((0, y, W, y), fill=(int(8 + 22 * t), int(12 + 36 * t), int(30 + 70 * t)))
random.seed(11)
for _ in range(45):
    d.point((random.randrange(W), random.randrange(30)), fill=random.choice([(120, 140, 200), (200, 214, 255)]))

DIM, GOLD, LIGHT = (150, 120, 55), (212, 180, 105), (250, 232, 170)
# the crown: a wide soft dome of leaves, brighter towards its heart
for y in range(1, 22):
    for x in range(W):
        r = math.hypot((x - 14.5) / 14.0, (y - 11) / 10.0)
        if r < 1 and random.random() < 1.15 - r:
            d.point((x, y), fill=LIGHT if random.random() < 0.35 - r * 0.35 else (GOLD if r < 0.62 else DIM))
# boughs fanning out from the trunk, the trunk itself and its roots
for x, y in [(3, 10), (7, 5), (14, 2), (22, 5), (27, 10), (7, 15), (23, 15)]:
    d.line((15, 23, x, y), fill=GOLD)
d.polygon([(11, 35), (14, 28), (14, 18), (16, 18), (16, 28), (19, 35)], fill=GOLD)
d.line((15, 8, 15, 34), fill=LIGHT)

# ridge and ground
ridge = [(0, 34), (4, 31), (7, 34), (10, 33), (13, 35), (18, 34), (22, 31), (26, 33), (29, 30)]
d.polygon(ridge + [(W, H), (0, H)], fill=(8, 12, 26))
for x, y in [(3, 38), (8, 40), (12, 37), (19, 39), (24, 37), (27, 40)]:
    d.point([(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)], fill=(91, 127, 224))
    d.point((x, y), fill=(196, 214, 255))

px = im.load()
for y in range(0, H, 2):
    line = "".join("\x1b[38;2;%d;%d;%dm\x1b[48;2;%d;%d;%dm▀" % (px[x, y] + px[x, y + 1]) for x in range(W))
    print(line + "\x1b[0m")
