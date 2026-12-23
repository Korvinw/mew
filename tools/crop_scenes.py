#!/usr/bin/env python3
"""Splits the 3x3 scene sheets into separate background assets."""
import os
import sys
import numpy as np
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ATT = os.path.join(ROOT, ".cloud-attachments")
OUT = os.path.join(ROOT, "Art", "Assets.xcassets")

SHEETS = [
    ("6c0158a62892ae1c3bd7b5602925e2f3e30cdcf8519c9c5449a57587a489544a.webp", "sheet1"),
    ("6dafe3461ed01e1cbea2ff58ca9aa7d5ab8647e0300e63062f360bc7fa70ab36.webp", "sheet2"),
]

# (sheet index, row, col, asset name)
SCENES = [
    (1, 0, 1, "cozy"),      # beanbag, shelf, plants
    (0, 0, 2, "winter"),    # snowy window, lantern
    (0, 0, 1, "newyear"),   # christmas tree, fireplace
    (1, 0, 0, "city"),      # night balcony, city lights
    (1, 0, 2, "meadow"),    # summer meadow, tree
    (1, 1, 0, "beach"),     # sea sunset
    (1, 1, 1, "autumn"),    # autumn park bench
    (1, 1, 2, "rain"),      # rainy window, mug
    (1, 2, 2, "tent"),      # night tent, lantern
    (0, 2, 0, "snow"),      # snowman, winter forest
]


def cell(img, row, col):
    w, h = img.size
    cw, ch = w // 3, h // 3
    return img.crop((col * cw, row * ch, (col + 1) * cw, (row + 1) * ch))


def main():
    grid = []
    for name, _ in SHEETS:
        img = Image.open(os.path.join(ATT, name)).convert("RGB")
        print(name, img.size)
        grid.append(img)

    if len(sys.argv) > 1 and sys.argv[1] == "--sheet":
        tile = 300
        cells = []
        for si, img in enumerate(grid):
            for r in range(3):
                for c in range(3):
                    cells.append(cell(img, r, c).resize((tile, int(tile * 0.667))))
        sheet = Image.new("RGB", (tile * 6, int(tile * 0.667) * 3), (30, 30, 30))
        for i, im in enumerate(cells):
            sheet.paste(im, ((i % 6) * tile, (i // 6) * int(tile * 0.667)))
        sheet.save("scene_cells.png")
        print("saved scene_cells.png")
        return

    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, "Contents.json"), "w") as f:
        f.write('{"info":{"author":"xcode","version":1}}')
    for si, r, c, name in SCENES:
        im = cell(grid[si], r, c)
        folder = os.path.join(OUT, "bg_%s.imageset" % name)
        os.makedirs(folder, exist_ok=True)
        im.save(os.path.join(folder, "image.jpg"), quality=88)
        with open(os.path.join(folder, "Contents.json"), "w") as f:
            f.write('{"images":[{"filename":"image.jpg","idiom":"universal"}],"info":{"author":"xcode","version":1}}')
        print("scene", name, im.size)


if __name__ == "__main__":
    main()
