#!/usr/bin/env python3
"""The bar's picture, built from the black blade itself (bar-sword.png: a cut-out
of it lying flat, pommel left; a picture of the game's, so it is not published):
pommel, grip and engraved guard at the left, the rock of the blade repeated along
the bar, its point at the right, and a little dark red towards the point.
Made at the screen's own pixels (the 30 logical px bar at scale 1.5).
Run: python3 bar-art.py  (writes bar-art.png beside it)."""
import os
import numpy as np
from PIL import Image, ImageFilter

HERE = os.path.dirname(os.path.abspath(__file__))
W, H = 1920, 45
AXIS = 160            # the sword's centre line in the cut-out
SCALE = 45 / 192      # cut-out px -> bar px, for the hilt
rng = np.random.default_rng(5)
sword = Image.open(os.path.join(HERE, "bar-sword.png")).convert("RGBA")
src = np.asarray(sword).astype(float)
SS = 3  # the blade is laid out this many times larger, then shrunk, to stay crisp


def tone(a, gain, gamma=1.0):
    a = a.copy()
    a[..., :3] = np.clip(255 * (a[..., :3] / 255) ** gamma * gain, 0, 255)
    return a


def part(box, size):
    return np.asarray(sword.crop(box).resize(size, Image.LANCZOS).filter(ImageFilter.UnsharpMask(0.8, 110, 1))).astype(float)


# --- the blade: each column of rock stretched to the bar's height ------------
solid = src[..., 3] > 128
cols = np.arange(src.shape[1])
top = np.array([np.argmax(solid[:, x]) if solid[:, x].any() else AXIS for x in cols], float)
bottom = np.array([len(solid) - np.argmax(solid[::-1, x]) if solid[:, x].any() else AXIS + 1 for x in cols], float)


def smooth(v, n):  # a wide average keeps the jags and drops the taper
    return np.convolve(np.pad(v, n, mode="edge"), np.ones(n) / n, "same")[n:-n]


top_s, bottom_s = smooth(top, 90), smooth(bottom, 90)
ys = np.arange(H)
fine = (np.arange(H * SS) + 0.5) / SS - 0.5  # the same rows, supersampled


def column(x, y0, y1, rows=ys):
    """Source column x, its body spread over bar rows y0 .. y1 (jags spill past)."""
    a, b = top_s[x] + 12, bottom_s[x] - 12
    at = np.clip(a + (rows - y0) / max(1.0, y1 - y0) * (b - a), 0, src.shape[0] - 1.001)
    lo = at.astype(int)
    f = (at - lo)[:, None]
    return src[lo, x] * (1 - f) + src[lo + 1, x] * f


big = np.zeros((H * SS, W * SS, 4))
weight = np.zeros(W * SS)
STEP, FADE = 1.7, 20 * SS  # cut-out columns per bar column; overlap between pieces
x = 0
while x < W * SS:
    n = int(rng.integers(200, 330)) * SS
    start = int(rng.integers(420, 1120 - int(n / SS * STEP)))
    flip = rng.random() < 0.5
    for i in range(min(n, W * SS - x)):
        w = min(1.0, (i + 1) / FADE, (n - i) / FADE)
        c = column(start + int(i / SS * STEP), 3, 40, fine)
        big[:, x + i] += (c[::-1] if flip else c) * w
        weight[x + i] += w
    x += n - FADE
big /= np.maximum(weight, 1e-6)[None, :, None]
small = Image.fromarray(np.clip(big, 0, 255).astype(np.uint8), "RGBA").resize((W, H), Image.LANCZOS)
crisp = small.convert("RGB").filter(ImageFilter.UnsharpMask(radius=0.8, percent=60, threshold=2))
crisp = crisp.filter(ImageFilter.UnsharpMask(radius=3, percent=25, threshold=0))
blade = np.dstack([np.asarray(crisp), np.asarray(small.getchannel("A"))]).astype(float)
blade = tone(blade, 1.12, 1.0)
# solid behind the bar's text, whatever the rock's holes do
core = np.zeros(H)
core[5:36] = 1
gap = (1 - blade[..., 3] / 255) * core[:, None]
blade[..., :3] = blade[..., :3] * (1 - gap[..., None]) + np.array((7, 7, 9)) * gap[..., None]
blade[..., 3] = np.maximum(blade[..., 3], core[:, None] * 238)

# the rows the text sits on are dimmed, so the glints don't fight the letters
blade[..., :3] *= 1 - 0.38 * np.exp(-(((ys - 22) / 11.0) ** 4))[:, None, None]

# --- the point ----------------------------------------------------------------
TIP = 96
for i in range(TIP):
    k = i / (TIP - 1)
    half = 19 * (1 - k ** 1.6) + 0.5
    c = tone(column(1130 + int(i * 1.7), 22 - half, 22 + half)[None], 1.25)[0]
    c[(ys < 22 - half - 4 * (1 - k)) | (ys > 22 + half + 4 * (1 - k)), 3] = 0
    blade[:, W - TIP + i] = c

# --- a little dark red, only towards the point --------------------------------
patch = Image.fromarray((rng.uniform(0, 1, (9, 120)) * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)
patch = np.clip((np.asarray(patch, float) / 255 - 0.66) * 3, 0, 1)
patch *= np.clip((np.arange(W) - W * 0.62) / (W * 0.3), 0, 1)[None, :]
lum = blade[..., :3].mean(axis=2, keepdims=True)
red = np.array((92, 8, 10)) + lum * np.array((0.9, 0.1, 0.1))
blade[..., :3] = blade[..., :3] * (1 - 0.4 * patch[..., None]) + red * 0.4 * patch[..., None]

out = Image.fromarray(np.clip(blade, 0, 255).round().astype(np.uint8), "RGBA")


# --- hilt: pommel and grip, then the guard with its gem ------------------------
def place(box, x, gain):
    size = (round((box[2] - box[0]) * SCALE), round((box[3] - box[1]) * SCALE))
    a = tone(part(box, size), gain, 0.95)
    piece = Image.fromarray(a.round().astype(np.uint8), "RGBA")
    out.alpha_composite(piece, (x, 22 - round((AXIS - box[1]) * SCALE)))
    return x + size[0]


grip_end = round(300 * SCALE)
guard_box = (248, AXIS - 96, 392, AXIS + 96)
guard_w = round((guard_box[2] - guard_box[0]) * SCALE)
# the grip needs clear sky around it, not blade
alpha = np.asarray(out).copy()
alpha[:, :grip_end, 3] = 0
out = Image.fromarray(alpha, "RGBA")
place((0, AXIS - 96, 300, AXIS + 96), 0, 1.15)
place(guard_box, round(248 * SCALE), 1.15)
out.save(os.path.join(HERE, "bar-art.png"), optimize=True)
print("hilt ends at", round(248 * SCALE) + guard_w, "px")
