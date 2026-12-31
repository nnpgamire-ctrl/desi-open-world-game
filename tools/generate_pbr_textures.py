#!/usr/bin/env python3
"""
THE DARK HORIZON CITY — High-Detail Procedural PBR Texture Generator
Creates real seamless PNG albedo, normal, roughness & emission maps inside
godot/assets/textures/pbr/ using Pillow + NumPy so buildings, roads, sidewalks,
glass skyscrapers, palm fronds, and storefronts render with realistic surface detail.
"""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = Path(__file__).resolve().parent.parent / "godot" / "assets" / "textures" / "pbr"


def height_to_normal(height: np.ndarray, strength: float = 2.5) -> Image.Image:
    dx = (np.roll(height, -1, axis=1) - np.roll(height, 1, axis=1)) * strength
    dy = (np.roll(height, -1, axis=0) - np.roll(height, 1, axis=0)) * strength
    dz = np.ones_like(height)
    norm = np.sqrt(dx * dx + dy * dy + dz * dz) + 1e-6
    nx = ((-dx / norm) * 0.5 + 0.5) * 255.0
    ny = ((-dy / norm) * 0.5 + 0.5) * 255.0
    nz = ((dz / norm) * 0.5 + 0.5) * 255.0
    rgb = np.stack([nx, ny, nz], axis=-1).clip(0, 255).astype(np.uint8)
    return Image.fromarray(rgb, mode="RGB")


def fbm(size: int, seed: int = 42) -> np.ndarray:
    rng = np.random.default_rng(seed)
    acc = np.zeros((size, size), dtype=np.float32)
    amp = 0.5
    for grid in [4, 8, 16, 32, 64, 128]:
        if grid > size:
            break
        small = rng.random((grid, grid)).astype(np.float32)
        up = np.array(
            Image.fromarray((small * 255).astype(np.uint8)).resize((size, size), Image.BICUBIC),
            dtype=np.float32,
        ) / 255.0
        acc += up * amp
        amp *= 0.52
    acc = (acc - acc.min()) / (acc.max() - acc.min() + 1e-6)
    return acc


def make_asphalt(size: int = 512) -> None:
    noise = fbm(size, 11)
    fine = np.random.default_rng(17).normal(0, 0.06, (size, size)).astype(np.float32)
    h = np.clip(noise * 0.72 + fine + 0.12, 0, 1)

    # Dark realistic coastal asphalt with subtle tar cracks & damp patches
    base = np.zeros((size, size, 3), dtype=np.float32)
    base[..., 0] = 52 + h * 36
    base[..., 1] = 54 + h * 37
    base[..., 2] = 58 + h * 39

    # Subtle cracks
    crack_img = Image.new("L", (size, size), 0)
    dr = ImageDraw.Draw(crack_img)
    rng = np.random.default_rng(99)
    for _ in range(12):
        x, y = int(rng.integers(0, size)), int(rng.integers(0, size))
        pts = [(x, y)]
        for _ in range(10):
            x = (x + int(rng.integers(-30, 31))) % size
            y = (y + int(rng.integers(-26, 27))) % size
            pts.append((x, y))
        dr.line(pts, fill=180, width=1)
    cracks = np.array(crack_img.filter(ImageFilter.GaussianBlur(0.6)), dtype=np.float32) / 255.0
    base *= (1.0 - cracks[..., None] * 0.45)

    # Subtle puddle sheen zones in roughness map
    puddle_mask = np.clip((fbm(size, 73) - 0.62) * 3.2, 0, 1)
    rough = np.clip(0.86 - puddle_mask * 0.68 + (0.5 - h) * 0.12, 0.08, 0.96)
    base *= (1.0 - puddle_mask[..., None] * 0.25)

    Image.fromarray(base.clip(0, 255).astype(np.uint8)).save(OUT / "asphalt_albedo.png")
    height_to_normal(h - cracks * 0.35, 3.0).save(OUT / "asphalt_normal.png")
    Image.fromarray((rough * 255).astype(np.uint8), mode="L").save(OUT / "asphalt_rough.png")


def make_sidewalk(size: int = 512) -> None:
    noise = fbm(size, 23)
    h = noise.copy()
    base = np.zeros((size, size, 3), dtype=np.float32)
    base[..., 0] = 176 + noise * 32
    base[..., 1] = 170 + noise * 30
    base[..., 2] = 160 + noise * 28

    # Concrete slab joints (4x4 slabs)
    step = size // 4
    joint = np.zeros((size, size), dtype=np.float32)
    for k in range(0, size, step):
        joint[k : k + 3, :] = 1.0
        joint[:, k : k + 3] = 1.0
    joint_arr = np.array(Image.fromarray((joint * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.7)), dtype=np.float32) / 255.0
    base *= (1.0 - joint_arr[..., None] * 0.42)
    h = np.clip(h - joint_arr * 0.45, 0, 1)

    Image.fromarray(base.clip(0, 255).astype(np.uint8)).save(OUT / "sidewalk_albedo.png")
    height_to_normal(h, 3.2).save(OUT / "sidewalk_normal.png")


def make_skyscraper_glass(size: int = 512) -> None:
    albedo = Image.new("RGB", (size, size), (22, 34, 52))
    emit = Image.new("RGB", (size, size), (0, 0, 0))
    da = ImageDraw.Draw(albedo)
    de = ImageDraw.Draw(emit)
    rng = np.random.default_rng(123)

    cols, rows = 8, 12
    cw, rh = size // cols, size // rows
    for r in range(rows):
        for c in range(cols):
            x0, y0 = c * cw + 3, r * rh + 4
            x1, y1 = (c + 1) * cw - 3, (r + 1) * rh - 4
            tint = int(rng.integers(-8, 18))
            lit = rng.random() > 0.56
            if lit:
                warm = rng.random() > 0.25
                ec = (235, 204, 145) if warm else (150, 215, 255)
                da.rectangle([x0, y0, x1, y1], fill=(55 + tint, 72 + tint, 98 + tint))
                de.rectangle([x0 + 2, y0 + 2, x1 - 2, y1 - 2], fill=tuple(int(v * 0.65) for v in ec))
            else:
                da.rectangle([x0, y0, x1, y1], fill=(28 + tint, 46 + tint, 72 + tint))
            # Subtle horizon reflection band
            da.rectangle([x0, y0, x1, y0 + 6], fill=(92, 126, 168))

    # Steel mullions
    for c in range(cols + 1):
        x = c * cw
        da.rectangle([x - 2, 0, x + 2, size], fill=(66, 72, 82))
    for r in range(rows + 1):
        y = r * rh
        da.rectangle([0, y - 3, size, y + 3], fill=(120, 126, 134))

    albedo.save(OUT / "skyscraper_glass_albedo.png")
    emit.save(OUT / "skyscraper_glass_emit.png")


def make_storefront_plaster(size: int = 512) -> None:
    noise = fbm(size, 37)
    base = np.zeros((size, size, 3), dtype=np.float32)
    base[..., 0] = 204 + noise * 26
    base[..., 1] = 194 + noise * 24
    base[..., 2] = 178 + noise * 22
    img = Image.fromarray(base.clip(0, 255).astype(np.uint8))
    d = ImageDraw.Draw(img)

    # Classic coastal stone courses & recessed tall windows
    for y in range(0, size, 64):
        d.line([(0, y), (size, y)], fill=(150, 142, 130), width=2)
    cols, rows = 4, 3
    cw, rh = size // cols, size // rows
    for r in range(rows):
        for c in range(cols):
            x0, y0 = c * cw + 16, r * rh + 24
            x1, y1 = (c + 1) * cw - 16, (r + 1) * rh - 20
            d.rectangle([x0 - 4, y0 - 4, x1 + 4, y1 + 4], fill=(165, 158, 146))
            d.rectangle([x0, y0, x1, y1], fill=(32, 42, 54))
            d.rectangle([x0 + 4, y0 + 4, x1 - 4, y0 + 18], fill=(78, 98, 122))
            mx = (x0 + x1) // 2
            d.line([(mx, y0), (mx, y1)], fill=(180, 174, 162), width=3)

    img.save(OUT / "storefront_plaster_albedo.png")
    height_to_normal(noise, 2.2).save(OUT / "storefront_plaster_normal.png")


def make_grass(size: int = 256) -> None:
    noise = fbm(size, 55)
    fine = np.random.default_rng(81).normal(0, 0.08, (size, size)).astype(np.float32)
    g = np.clip(noise + fine, 0, 1)
    rgb = np.zeros((size, size, 3), dtype=np.float32)
    rgb[..., 0] = 48 + g * 38
    rgb[..., 1] = 88 + g * 56
    rgb[..., 2] = 36 + g * 24
    Image.fromarray(rgb.clip(0, 255).astype(np.uint8)).save(OUT / "grass_albedo.png")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    make_asphalt()
    make_sidewalk()
    make_skyscraper_glass()
    make_storefront_plaster()
    make_grass()
    print("[PBR OK] Generated realistic PBR textures in", OUT)


if __name__ == "__main__":
    main()
