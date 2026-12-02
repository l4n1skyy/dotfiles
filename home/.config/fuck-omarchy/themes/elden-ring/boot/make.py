#!/usr/bin/env python3
"""Makes this theme's boot/login/lock pictures from the everyday ones in theme-defaults (same shapes, new colours).
Run from anywhere: python3 make.py. The limine.png is the Erdtree wallpaper, darkened."""
import os
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, "../../../theme-defaults/boot")
WALL = os.path.join(HERE, "../backgrounds/01-erdtree.jpg")

ACCENT, GOLD_LIGHT, GOLD_DEEP, FLOWER, RED, SURFACE = "#8a9fcb", "#f3dfa2", "#ac8c46", "#33508c", "#cf5a4c", "#1c2236"


def rgb(h):
    return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], dtype=float)


def recolour(name, colour, out=None):
    """One-colour picture: keep its alpha, swap the colour."""
    a = np.asarray(Image.open(os.path.join(SRC, name)).convert("RGBA")).astype(float)
    a[..., :3] = rgb(colour)
    Image.fromarray(a.astype(np.uint8)).save(os.path.join(HERE, out or name))


def logo():
    """The name logo: pale gold at the left to deep gold at the right."""
    a = np.asarray(Image.open(os.path.join(SRC, "logo.png")).convert("RGBA")).astype(float)
    h, w = a.shape[:2]
    t = (np.arange(w)[None, :] / (w - 1)) * 0.85 + (np.arange(h)[:, None] / (h - 1)) * 0.15
    a[..., :3] = rgb(GOLD_LIGHT) * (1 - t[..., None]) + rgb(GOLD_DEEP) * t[..., None]
    Image.fromarray(a.round().astype(np.uint8)).save(os.path.join(HERE, "logo.png"))


def limine():
    im = Image.open(WALL).convert("RGB")
    w, h = im.size  # the screen's 16:10, darkened so the menu reads
    x = (w - h * 16 // 10) // 2
    im = im.crop((x, 0, w - x, h)).resize((1920, 1200), Image.LANCZOS)
    a = np.asarray(im).astype(float) * 0.5
    Image.fromarray(a.astype(np.uint8)).save(os.path.join(HERE, "limine.png"), optimize=True)


for n in ("bullet.png", "entry.png", "lock.png", "progress_bar.png"):
    recolour(n, ACCENT)
for n in ("entry-failed.png", "lock-failed.png"):
    recolour(n, RED)
for n in ("flower-left.png", "flower-right.png"):
    recolour(n, FLOWER)  # the lilies as glintstone flowers
recolour("progress_box.png", SURFACE)
logo()
limine()
