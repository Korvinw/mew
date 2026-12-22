"""Generates the 1024x1024 app icon from the pixel cat sprite.

Usage: python tools/make_icon.py
Writes MewPet/Assets.xcassets/AppIcon.appiconset/AppIcon.png (RGB, no alpha).
"""
import os
import struct
import zlib

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

PALETTE = {
    "O": (0x3B, 0x2A, 0x20),
    "B": (0xF4, 0xA2, 0x59),
    "S": (0xD8, 0x7A, 0x2A),
    "W": (0xFF, 0xF3, 0xDC),
    "P": (0xF0, 0x8C, 0xA0),
    "E": (0x2B, 0x1B, 0x12),
    "C": (0xE4, 0x57, 0x3D),
}

CAT = [
    "................",
    "...OO......OO...",
    "..OBBO....OBBO..",
    "..OBPBO..OBPBO..",
    "..OBBBBBBBBBBO..",
    ".OBBBSBBBSBBBBO.",
    ".OBBBBBBBBBBBBO.",
    ".OBEBBBBBBBEBBO.",
    ".OBEBBWPPWBBEBO.",
    ".OBBBBBWEEWBBBO.",
    "..OBBBWWWWWBBO..",
    "...OOCCCCCCOO...",
    "..OBBBBBBBBBBO..",
    "..OBBOBBBBOBBO..",
    "..OWWO.OOOO.OWWO",
    "..OOOO......OOOO",
]


def lerp(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def write_png_rgb(path, width, height, rows):
    raw = b"".join(b"\x00" + b"".join(struct.pack("3B", *px) for px in row) for row in rows)

    def chunk(tag, data):
        c = struct.pack(">I", len(data)) + tag + data
        return c + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)

    png = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", struct.pack(">IIBBBBB", width, height, 8, 2, 0, 0, 0))
        + chunk(b"IDAT", zlib.compress(raw, 9))
        + chunk(b"IEND", b"")
    )
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "wb") as f:
        f.write(png)


def main():
    size = 1024
    top = (0xFF, 0xE9, 0xC7)
    bottom = (0xF6, 0xAE, 0x62)
    bg = []
    for y in range(size):
        row = []
        t = y / (size - 1)
        base = lerp(top, bottom, t)
        for x in range(size):
            row.append(base)
        bg.append(row)

    # Soft decorative circles on the background.
    circles = [(180, 210, 130, (0xFF, 0xF6, 0xE2), 0.55), (850, 800, 180, (0xFF, 0xD9, 0xA8), 0.5), (860, 190, 70, (0xFF, 0xF1, 0xDA), 0.7)]
    for cx, cy, radius, color, alpha in circles:
        for y in range(max(0, cy - radius), min(size, cy + radius)):
            for x in range(max(0, cx - radius), min(size, cx + radius)):
                if (x - cx) ** 2 + (y - cy) ** 2 <= radius * radius:
                    bg[y][x] = lerp(bg[y][x], color, alpha)

    scale = 44
    origin_x = (size - 16 * scale) // 2 + 6
    origin_y = (size - 16 * scale) // 2 + 10
    shadow = (0x7A, 0x4A, 0x24)
    shadow_alpha = 0.22

    # Drop shadow first.
    for r, line in enumerate(CAT):
        for c, ch in enumerate(line):
            if ch not in PALETTE:
                continue
            for dy in range(scale):
                for dx in range(scale):
                    x = origin_x + c * scale + dx + 14
                    y = origin_y + r * scale + dy + 18
                    if 0 <= x < size and 0 <= y < size:
                        bg[y][x] = lerp(bg[y][x], shadow, shadow_alpha)

    # Cat pixels.
    for r, line in enumerate(CAT):
        for c, ch in enumerate(line):
            color = PALETTE.get(ch)
            if not color:
                continue
            for dy in range(scale):
                for dx in range(scale):
                    x = origin_x + c * scale + dx
                    y = origin_y + r * scale + dy
                    if 0 <= x < size and 0 <= y < size:
                        bg[y][x] = color

    out = os.path.join(ROOT, "MewPet", "Assets.xcassets", "AppIcon.appiconset", "AppIcon.png")
    write_png_rgb(out, size, size, bg)
    print("wrote", out)


if __name__ == "__main__":
    main()
