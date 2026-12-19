"""Process SCRAP TITAN UI assets from docs/ui_redesign/eingang/ -> assets/ui_studs_preview/.

- Extracts #00FF00 chroma-key backgrounds cleanly with exterior flood-fill + interior neon holes
- Soft edge alpha + green despill
- Trims, centers with 8% padding (0px for 9-slice), resizes with LANCZOS
- Converts white-on-black masks to white+alpha PNGs
- Generates dark #171A2E contact sheet at docs/ui_redesign/preview_sheet_p2_p4.png
"""

from __future__ import annotations

import math
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

REPO_ROOT = Path(__file__).resolve().parents[1]
INPUT_DIR = REPO_ROOT / "docs" / "ui_redesign" / "eingang"
OUTPUT_DIR = REPO_ROOT / "assets" / "ui_studs_preview"
SHEET_PATH = REPO_ROOT / "docs" / "ui_redesign" / "preview_sheet_p2_p4.png"

WHITE_ON_BLACK_SPECS = {
    "tex_sunburst_white.png": (512, 512),
    "tex_radial_ring.png": (512, 512),
    "tex_button_gloss.png": (512, 256),
    "tex_header_rivets.png": (512, 128),
}


def flood_exterior(candidate: np.ndarray) -> np.ndarray:
    """Exact 4-connected exterior flood fill from image borders."""
    h, w = candidate.shape
    bg = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()

    def try_push(y: int, x: int) -> None:
        if candidate[y, x] and not bg[y, x]:
            bg[y, x] = True
            q.append((y, x))

    for x in range(w):
        try_push(0, x)
        try_push(h - 1, x)
    for y in range(h):
        try_push(y, 0)
        try_push(y, w - 1)

    while q:
        y, x = q.popleft()
        if y > 0:
            try_push(y - 1, x)
        if y + 1 < h:
            try_push(y + 1, x)
        if x > 0:
            try_push(y, x - 1)
        if x + 1 < w:
            try_push(y, x + 1)
    return bg


def dilate4(mask: np.ndarray) -> np.ndarray:
    out = mask.copy()
    out[:-1, :] |= mask[1:, :]
    out[1:, :] |= mask[:-1, :]
    out[:, :-1] |= mask[:, 1:]
    out[:, 1:] |= mask[:, :-1]
    return out


def remove_green_screen(
    img: Image.Image,
    work_size: int,
    allow_interior_holes: bool = True,
) -> Image.Image:
    # Work at supersampled size for crisp anti-aliased edges and fast exact flood-fill
    if max(img.size) > work_size:
        ratio = work_size / max(img.size)
        img = img.resize(
            (max(1, int(img.width * ratio)), max(1, int(img.height * ratio))),
            Image.Resampling.LANCZOS,
        )

    arr = np.asarray(img.convert("RGBA"), dtype=np.float32)
    r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]
    max_rb = np.maximum(r, b)
    green_dom = g - max_rb

    # Exterior green-screen candidate (tolerant for JPEG compression edges)
    ext_candidate = (g > 110.0) & (green_dom > 40.0)
    bg_mask = flood_exterior(ext_candidate)

    # Interior pure neon chroma-key holes (basket slats, arrows, key bow)
    if allow_interior_holes:
        hole_seed = (g > 205.0) & (r < 75.0) & (b < 75.0)
        # Also include softer green fringe immediately adjacent to confirmed hole pixels
        hole_expanded = hole_seed.copy()
        for _ in range(3):
            hole_expanded |= dilate4(hole_expanded) & (g > 125.0) & (green_dom > 48.0)
        bg_mask |= hole_expanded

    # Build alpha channel with smooth anti-aliased transition on 2px border
    alpha = np.where(bg_mask, 0.0, 255.0).astype(np.float32)
    ring1 = dilate4(bg_mask) & (~bg_mask)
    ring2 = dilate4(bg_mask | ring1) & (~bg_mask) & (~ring1)

    # Soften pixels on the boundary that still have noticeable green excess
    soft1 = ring1 & (green_dom > 18.0)
    soft_alpha1 = np.clip(1.0 - (green_dom - 18.0) / 70.0, 0.0, 1.0) * 255.0
    alpha = np.where(soft1, np.minimum(alpha, soft_alpha1), alpha)

    soft2 = ring2 & (green_dom > 45.0)
    soft_alpha2 = np.clip(1.0 - (green_dom - 45.0) / 90.0, 0.25, 1.0) * 255.0
    alpha = np.where(soft2, np.minimum(alpha, soft_alpha2), alpha)

    # Despill green halo near edges or translucent pixels
    despill_zone = (alpha < 255.0) | ring1 | ring2
    g_out = np.where(despill_zone & (g > max_rb), max_rb, g)

    # Suppress residual green cast on very dark comic outlines next to chroma key
    out = np.empty_like(arr)
    out[:, :, 0] = r
    out[:, :, 1] = g_out
    out[:, :, 2] = b
    out[:, :, 3] = np.clip(alpha, 0.0, 255.0)
    return Image.fromarray(out.astype(np.uint8), mode="RGBA")


def crop_and_place(
    rgba: Image.Image,
    target_size: tuple[int, int],
    margin_ratio: float,
) -> Image.Image:
    alpha = np.asarray(rgba.getchannel("A"))
    ys, xs = np.where(alpha > 10)
    if len(xs) == 0 or len(ys) == 0:
        return rgba.resize(target_size, Image.Resampling.LANCZOS)

    x0, x1 = int(xs.min()), int(xs.max()) + 1
    y0, y1 = int(ys.min()), int(ys.max()) + 1
    cropped = rgba.crop((x0, y0, x1, y1))

    if margin_ratio <= 0.0:
        return cropped.resize(target_size, Image.Resampling.LANCZOS)

    tw, th = target_size
    pad_w = int(round(tw * margin_ratio))
    pad_h = int(round(th * margin_ratio))
    inner_w = max(1, tw - 2 * pad_w)
    inner_h = max(1, th - 2 * pad_h)

    scale = min(inner_w / cropped.width, inner_h / cropped.height)
    new_w = max(1, int(round(cropped.width * scale)))
    new_h = max(1, int(round(cropped.height * scale)))
    resized = cropped.resize((new_w, new_h), Image.Resampling.LANCZOS)

    canvas = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
    canvas.paste(resized, ((tw - new_w) // 2, (th - new_h) // 2), resized)
    return canvas


def process_white_on_black(img: Image.Image, target_size: tuple[int, int]) -> Image.Image:
    gray = np.asarray(img.convert("L"), dtype=np.float32)
    alpha = np.where(gray < 8.0, 0.0, gray).astype(np.uint8)
    rgba = np.full((gray.shape[0], gray.shape[1], 4), 255, dtype=np.uint8)
    rgba[:, :, 3] = alpha
    out = Image.fromarray(rgba, mode="RGBA")
    return out.resize(target_size, Image.Resampling.LANCZOS)


def build_contact_sheet(paths: list[Path], sheet_path: Path) -> None:
    if not paths:
        return
    cols = 6
    cell_w, cell_h = 200, 210
    thumb_box = 156
    rows = math.ceil(len(paths) / cols)
    pad = 16
    sheet_w = pad + cols * (cell_w + pad)
    sheet_h = pad + rows * (cell_h + pad)

    sheet = Image.new("RGBA", (sheet_w, sheet_h), (23, 26, 46, 255))
    draw = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype("arial.ttf", 12)
    except OSError:
        font = ImageFont.load_default()

    for idx, p in enumerate(paths):
        r_idx, c_idx = divmod(idx, cols)
        x0 = pad + c_idx * (cell_w + pad)
        y0 = pad + r_idx * (cell_h + pad)

        # Card backing
        draw.rounded_rectangle(
            [x0, y0, x0 + cell_w, y0 + cell_h],
            radius=10,
            fill=(30, 34, 61, 255),
            outline=(12, 14, 24, 255),
            width=2,
        )

        im = Image.open(p).convert("RGBA")
        scale = min(thumb_box / im.width, thumb_box / im.height)
        nw = max(1, int(round(im.width * scale)))
        nh = max(1, int(round(im.height * scale)))
        thumb = im.resize((nw, nh), Image.Resampling.LANCZOS)

        px = x0 + (cell_w - nw) // 2
        py = y0 + 12 + (thumb_box - nh) // 2
        sheet.paste(thumb, (px, py), thumb)

        label = p.stem
        bbox = draw.textbbox((0, 0), label, font=font)
        tw = bbox[2] - bbox[0]
        draw.text(
            (x0 + (cell_w - tw) // 2, y0 + cell_h - 28),
            label,
            fill=(230, 236, 255, 255),
            font=font,
        )

    sheet.convert("RGB").save(sheet_path, format="PNG", optimize=True)


def main() -> None:
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    SHEET_PATH.parent.mkdir(parents=True, exist_ok=True)

    processed: list[Path] = []
    rows_summary: list[tuple[str, str, float]] = []

    # 1. Process all icons present in eingang/
    for src in sorted(INPUT_DIR.glob("icon_*.png")):
        im = Image.open(src)
        cut = remove_green_screen(im, work_size=512, allow_interior_holes=True)
        final = crop_and_place(cut, target_size=(256, 256), margin_ratio=0.08)
        dst = OUTPUT_DIR / src.name
        final.save(dst, format="PNG", optimize=True)
        processed.append(dst)
        rows_summary.append((src.name, f"{final.width}x{final.height}", dst.stat().st_size / 1024.0))

    # 2. Process 9-slice comic frame
    frame_src = INPUT_DIR / "tex_comic_frame_9slice.png"
    if frame_src.exists():
        im = Image.open(frame_src)
        cut = remove_green_screen(im, work_size=1024, allow_interior_holes=False)
        final = crop_and_place(cut, target_size=(512, 512), margin_ratio=0.0)
        dst = OUTPUT_DIR / frame_src.name
        final.save(dst, format="PNG", optimize=True)
        processed.append(dst)
        rows_summary.append((frame_src.name, f"{final.width}x{final.height}", dst.stat().st_size / 1024.0))

    # 3. Process white-on-black alpha masks
    for name, size in WHITE_ON_BLACK_SPECS.items():
        src = INPUT_DIR / name
        if not src.exists():
            continue
        im = Image.open(src)
        final = process_white_on_black(im, target_size=size)
        dst = OUTPUT_DIR / name
        final.save(dst, format="PNG", optimize=True)
        processed.append(dst)
        rows_summary.append((name, f"{final.width}x{final.height}", dst.stat().st_size / 1024.0))

    # 4. Process grayscale stud tile
    stud_src = INPUT_DIR / "tex_stud_tile_gray.png"
    if stud_src.exists():
        im = Image.open(stud_src).convert("L").convert("RGB")
        final = im.resize((256, 256), Image.Resampling.LANCZOS)
        dst = OUTPUT_DIR / stud_src.name
        final.save(dst, format="PNG", optimize=True)
        processed.append(dst)
        rows_summary.append((stud_src.name, f"{final.width}x{final.height}", dst.stat().st_size / 1024.0))

    build_contact_sheet(processed, SHEET_PATH)

    total_kb = sum(kb for _, _, kb in rows_summary)
    print(f"PROCESSED_COUNT={len(rows_summary)} TOTAL_KB={total_kb:.1f}")
    print(f"CONTACT_SHEET={SHEET_PATH}")
    for name, dims, kb in rows_summary:
        print(f"  {name:30s} {dims:10s} {kb:7.1f} KB")


if __name__ == "__main__":
    main()
