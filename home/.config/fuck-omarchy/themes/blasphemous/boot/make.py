#!/usr/bin/env python3
"""Makes this theme's boot/login/lock pictures from the everyday ones in theme-defaults (same shapes, new colours).
Run from anywhere: python3 make.py. The limine.png is the 14-face wallpaper, darkened."""
import os
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "../../../theme-defaults/boot")
WALL = os.path.join(HERE, "../backgrounds/14-face.jpg")

GOLD, GOLD_LIGHT, BLOOD, BLOOD_DIM, RED, SURFACE = "#c9a45c", "#e3c27e", "#c4363f", "#5c1d22", "#e0525a", "#2a211d"


def rgb(h):
    return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], dtype=float)


def recolour(name, colour, out=None):
    """One-colour picture: keep its alpha, swap the colour."""
    a = np.asarray(Image.open(os.path.join(SRC, name)).convert("RGBA")).astype(float)
    a[..., :3] = rgb(colour)
    Image.fromarray(a.astype(np.uint8)).save(os.path.join(HERE, out or name))


def logo():
    """The name logo: gold at the left to blood red at the right (it was mauve -> lavender)."""
    a = np.asarray(Image.open(os.path.join(SRC, "logo.png")).convert("RGBA")).astype(float)
    h, w = a.shape[:2]
    t = (np.arange(w)[None, :] / (w - 1)) * 0.85 + (np.arange(h)[:, None] / (h - 1)) * 0.15
    a[..., :3] = rgb(GOLD_LIGHT) * (1 - t[..., None]) + rgb(BLOOD) * t[..., None]
    Image.fromarray(a.round().astype(np.uint8)).save(os.path.join(HERE, "logo.png"))


def limine():
    im = Image.open(WALL).convert("RGB")
    a = np.asarray(im).astype(float) * 0.75
    Image.fromarray(a.astype(np.uint8)).save(os.path.join(HERE, "limine.png"), optimize=True)


for n in ("bullet.png", "entry.png", "lock.png", "progress_bar.png"):
    recolour(n, GOLD)
for n in ("entry-failed.png", "lock-failed.png"):
    recolour(n, RED)
for n in ("flower-left.png", "flower-right.png"):
    recolour(n, BLOOD_DIM)
recolour("progress_box.png", SURFACE)
logo()
limine()
