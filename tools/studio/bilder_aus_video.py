"""Schneidet aus einer Kamerafahrt (ein Standpunkt je STEP Sekunden) Einzelbilder und Uebersichten.

Aufruf: python bilder_aus_video.py VIDEO ZIELORDNER name1,name2,... [STEP]
Der Start der Fahrt wird aus dem ersten harten Bildwechsel bestimmt.
"""

import os
import re
import subprocess
import sys

from PIL import Image, ImageDraw


def main() -> None:
    video, target, names = sys.argv[1], sys.argv[2], sys.argv[3].split(",")
    step = float(sys.argv[4]) if len(sys.argv) > 4 else 1.0
    os.makedirs(target, exist_ok=True)

    log = subprocess.run(
        ["ffmpeg", "-i", video, "-vf", "select='gt(scene,0.12)',showinfo", "-f", "null", "-"],
        capture_output=True,
        text=True,
        errors="ignore",
    ).stderr
    cuts = [float(x) for x in re.findall(r"pts_time:([0-9.]+)", log)]
    if not cuts:
        raise SystemExit("kein Bildwechsel gefunden")
    # Startzeit = Median der Reste aller Wechsel modulo step
    phases = sorted(c % step for c in cuts)
    phase = phases[len(phases) // 2]
    start = cuts[0]
    start = round((start - phase) / step) * step + phase
    # der erste Wechsel ist der Sprung auf Standpunkt 1
    print(f"wechsel={len(cuts)} start={start:.2f}")

    files = []
    for i, name in enumerate(names):
        t = start + i * step + step * 0.7
        out = os.path.join(target, f"{i + 1:02d}_{name}.jpg")
        subprocess.run(
            ["ffmpeg", "-loglevel", "error", "-y", "-ss", f"{t:.2f}", "-i", video,
             "-frames:v", "1", "-pix_fmt", "yuvj420p", "-q:v", "4", out],
            check=True,
        )
        if os.path.exists(out):
            files.append((name, out))

    width, height = 480, 270
    for sheet_index in range(0, len(files), 12):
        chunk = files[sheet_index : sheet_index + 12]
        sheet = Image.new("RGB", (width * 3, height * 4), "black")
        draw = ImageDraw.Draw(sheet)
        for n, (name, path) in enumerate(chunk):
            image = Image.open(path).convert("RGB")
            image.thumbnail((width, height))
            x, y = (n % 3) * width, (n // 3) * height
            sheet.paste(image, (x, y))
            draw.rectangle([x, y, x + 8 + 7 * len(name), y + 16], fill="black")
            draw.text((x + 4, y + 2), name, fill="white")
        sheet.save(os.path.join(target, f"_uebersicht_{sheet_index // 12 + 1}.jpg"), quality=88)
    print(f"bilder={len(files)}")


if __name__ == "__main__":
    main()
