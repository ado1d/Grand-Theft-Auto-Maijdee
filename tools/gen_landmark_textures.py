"""Generate realistic textures for the Shaheed Minar Road landmark.

Outputs (into assets/textures/):
  brick_wall.png        - seamless red-brick albedo (1024)
  brick_wall_normal.png - matching normal map
  plaster_trim.png      - aged off-white plaster
  bark.png              - tree bark
  leaf_cluster.png      - RGBA leaf branchlet card used for tree canopies

Run:  python tools/gen_landmark_textures.py
"""
from __future__ import annotations

import math
import os
import random

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "textures")
os.makedirs(OUT, exist_ok=True)


def save(arr_or_img, name: str) -> None:
    img = arr_or_img if isinstance(arr_or_img, Image.Image) else Image.fromarray(arr_or_img.astype(np.uint8))
    img.save(os.path.join(OUT, name))
    print("wrote", os.path.join(OUT, name))


def normal_from_height(height: np.ndarray, strength: float = 2.0) -> np.ndarray:
    """Tileable Sobel normal map from a [0,1] height field."""
    h = height.astype(np.float32)
    dx = (np.roll(h, -1, axis=1) - np.roll(h, 1, axis=1)) * strength
    dy = (np.roll(h, -1, axis=0) - np.roll(h, 1, axis=0)) * strength
    nx, ny, nz = -dx, dy, np.ones_like(h)
    ln = np.sqrt(nx * nx + ny * ny + nz * nz)
    n = np.stack([(nx / ln * 0.5 + 0.5), (ny / ln * 0.5 + 0.5), (nz / ln * 0.5 + 0.5)], axis=-1)
    return np.clip(n * 255.0, 0, 255).astype(np.uint8)


def value_noise(size: int, cells: int, rng: random.Random, octaves: int = 4) -> np.ndarray:
    """Tileable fractal value noise in [0,1]."""
    out = np.zeros((size, size), dtype=np.float32)
    amp = 1.0
    total = 0.0
    for o in range(octaves):
        c = cells * (2 ** o)
        grid = np.array([[rng.random() for _ in range(c)] for _ in range(c)], dtype=np.float32)
        ys = np.linspace(0, c, size, endpoint=False)
        xs = np.linspace(0, c, size, endpoint=False)
        y0 = np.floor(ys).astype(int)
        x0 = np.floor(xs).astype(int)
        fy = (ys - y0)[:, None]
        fx = (xs - x0)[None, :]
        fy = fy * fy * (3 - 2 * fy)
        fx = fx * fx * (3 - 2 * fx)
        y1 = (y0 + 1) % c
        x1 = (x0 + 1) % c
        a = grid[y0][:, x0]
        b = grid[y0][:, x1]
        cc = grid[y1][:, x0]
        d = grid[y1][:, x1]
        top = a * (1 - fx) + b * fx
        bot = cc * (1 - fx) + d * fx
        out += (top * (1 - fy) + bot * fy) * amp
        total += amp
        amp *= 0.5
    return out / total


def gen_brick(size: int = 1024) -> None:
    rng = random.Random(7)
    rows = 14
    cols = 8
    rh = size // rows
    cw = size // cols
    mortar = 5

    albedo = np.zeros((size, size, 3), dtype=np.float32)
    height = np.zeros((size, size), dtype=np.float32)

    # Mortar base (light warm grey)
    base = np.array([150, 144, 132], dtype=np.float32)
    albedo[:, :] = base

    noise = value_noise(size, 4, rng, octaves=5)
    fine = value_noise(size, 64, rng, octaves=3)

    for r in range(rows):
        offset = (r % 2) * (cw // 2)
        for c in range(cols + 1):
            x0 = c * cw - offset
            y0 = r * rh
            # per-brick tone
            t = rng.random()
            if t < 0.12:
                col = np.array([92, 46, 34], dtype=np.float32)      # dark burnt
            elif t < 0.30:
                col = np.array([140, 66, 44], dtype=np.float32)     # lighter orange
            elif t < 0.50:
                col = np.array([118, 52, 38], dtype=np.float32)     # deep brown-red
            else:
                col = np.array([130, 58, 40], dtype=np.float32)     # standard terracotta
            col *= 0.9 + rng.random() * 0.2

            xa = max(0, x0 + mortar // 2)
            xb = min(size, x0 + cw - mortar // 2)
            ya = y0 + mortar // 2
            yb = min(size, y0 + rh - mortar // 2)
            if xb <= xa or yb <= ya:
                continue
            xs = np.arange(xa, xb)
            # wrap horizontally by tiling the brick
            xi = xs % size
            ys = slice(ya, yb)
            albedo[ys, xi] = col
            height[ys, xi] = 1.0

    # Modulate with noise and add pits / stains
    albedo *= (0.82 + 0.36 * noise[..., None])
    albedo *= (0.9 + 0.2 * fine[..., None])
    height += (noise - 0.5) * 0.25 + (fine - 0.5) * 0.2
    height = np.clip(height, 0.0, 1.0)

    # Slight darkening toward bottom of each brick (ambient occlusion)
    hb = height.copy()
    ao = np.clip(0.72 + 0.38 * hb, 0.72, 1.10)
    albedo *= ao[..., None]

    # Damp streaks running down the wall
    streak = value_noise(size, 8, rng, octaves=2)
    streak = np.repeat(streak[:, :1], size, axis=1)
    streak = (streak - 0.5) * 0.08
    albedo *= (1.0 + streak[..., None])

    albedo = np.clip(albedo, 0, 255).astype(np.uint8)
    save(albedo, "brick_wall.png")
    save(normal_from_height(height, 3.0), "brick_wall_normal.png")


def gen_plaster(size: int = 512) -> None:
    rng = random.Random(11)
    n1 = value_noise(size, 4, rng, octaves=5)
    n2 = value_noise(size, 32, rng, octaves=3)
    base = np.array([226, 220, 208], dtype=np.float32)
    albedo = np.ones((size, size, 3), dtype=np.float32) * base
    albedo *= (0.86 + 0.24 * n1[..., None])
    albedo *= (0.93 + 0.14 * n2[..., None])

    # faint vertical rain streaks
    for _ in range(18):
        x = rng.randrange(size)
        w = rng.randrange(2, 9)
        strength = 0.05 + rng.random() * 0.08
        albedo[:, max(0, x - w):x + w, 1:] *= (1.0 - strength)
    albedo += (n2[..., None] - 0.5) * 6.0
    save(np.clip(albedo, 0, 255), "plaster_trim.png")


def gen_bark(size: int = 512) -> None:
    rng = random.Random(23)
    n = value_noise(size, 8, rng, octaves=5)
    ridge = value_noise(size, 48, rng, octaves=4)
    # vertical stretch: repeat rows to make vertical streaks
    ridge = np.repeat(ridge[::4, :], 4, axis=0)
    t = 0.55 * n + 0.45 * ridge
    dark = np.array([46, 36, 28], dtype=np.float32)
    light = np.array([104, 86, 66], dtype=np.float32)
    albedo = dark + (light - dark) * t[..., None]
    albedo *= 0.85 + 0.3 * ridge[..., None]
    save(np.clip(albedo, 0, 255), "bark.png")


def gen_leaf_cluster(size: int = 512) -> None:
    """A leafy branchlet used as an alpha-scissored foliage card for trees."""
    rng = random.Random(31)
    ss = 2  # supersample
    W = size * ss
    img = Image.new("RGBA", (W, W), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    def leaf(cx, cy, ang, length, width, shade):
        pts = []
        steps = 12
        for i in range(steps + 1):
            t = i / steps
            w = math.sin(t * math.pi) ** 0.8 * width * 0.5
            px = (t - 0.5) * length
            py = w
            rx = px * math.cos(ang) - py * math.sin(ang)
            ry = px * math.sin(ang) + py * math.cos(ang)
            pts.append((cx + rx, cy + ry))
        for i in range(steps, -1, -1):
            t = i / steps
            w = math.sin(t * math.pi) ** 0.8 * width * 0.5
            px = (t - 0.5) * length
            py = -w
            rx = px * math.cos(ang) - py * math.sin(ang)
            ry = px * math.sin(ang) + py * math.cos(ang)
            pts.append((cx + rx, cy + ry))
        draw.polygon(pts, fill=shade)
        x1 = cx - math.cos(ang) * length * 0.5
        y1 = cy - math.sin(ang) * length * 0.5
        x2 = cx + math.cos(ang) * length * 0.5
        y2 = cy + math.sin(ang) * length * 0.5
        rib = tuple(min(255, int(c * 1.2)) for c in shade[:3]) + (255,)
        draw.line([(x1, y1), (x2, y2)], fill=rib, width=max(2, int(W * 0.0035)))

    def leaf_color(bright=1.0):
        g = rng.uniform(0.55, 1.08) * bright
        r = int(34 * g + rng.uniform(-5, 8))
        gg = int(78 * g + rng.uniform(-9, 12))
        b = int(24 * g + rng.uniform(-4, 6))
        return (max(8, r), min(170, gg), max(6, b), 255)

    def branch(x0, y0, x1, y1, w, leaf_len, leaf_wid, density):
        draw.line([(x0, y0), (x1, y1)], fill=(64, 48, 32, 255), width=int(w))
        count = max(4, int(math.hypot(x1 - x0, y1 - y0) / (W * density)))
        base_ang = math.atan2(y1 - y0, x1 - x0)
        for i in range(count):
            t = (i + 0.5) / count
            lx = x0 + (x1 - x0) * t
            ly = y0 + (y1 - y0) * t
            for side in (-1, 1):
                ang = base_ang + side * (0.6 + rng.random() * 0.7)
                leaf(lx, ly, ang, W * rng.uniform(leaf_len, leaf_len * 1.3), W * rng.uniform(leaf_wid, leaf_wid * 1.25), leaf_color())
        # leaf tip cluster
        for _ in range(4):
            ang = rng.uniform(0, math.tau)
            off = W * rng.uniform(0.02, 0.07)
            leaf(x1 + math.cos(ang) * off, y1 + math.sin(ang) * off,
                 ang, W * rng.uniform(leaf_len, leaf_len * 1.25), W * rng.uniform(leaf_wid, leaf_wid * 1.2), leaf_color())

    origin = (W * 0.5, W * 0.9)
    tips = []
    twig_count = 7
    for i in range(twig_count):
        ang = -math.pi / 2 + (i - (twig_count - 1) / 2) * 0.36 + rng.uniform(-0.1, 0.1)
        ln = W * rng.uniform(0.42, 0.66)
        tx = origin[0] + math.cos(ang) * ln
        ty = origin[1] + math.sin(ang) * ln
        tips.append((tx, ty))

    for (tx, ty) in tips:
        branch(origin[0], origin[1], tx, ty, W * 0.011, 0.075, 0.05, 0.055)

    # small filler leaves between twigs for volume
    for _ in range(40):
        ang = rng.uniform(0, math.tau)
        rad = W * rng.uniform(0.05, 0.36)
        cx = origin[0] + math.cos(ang) * rad
        cy = origin[1] + math.sin(ang) * rad * 0.9
        leaf(cx, cy, rng.uniform(0, math.tau), W * rng.uniform(0.075, 0.12), W * rng.uniform(0.045, 0.06), leaf_color(0.8))

    img = img.resize((size, size), Image.LANCZOS)
    save(img, "leaf_cluster.png")


if __name__ == "__main__":
    gen_brick()
    gen_plaster()
    gen_bark()
    gen_leaf_cluster()
    print("done")
