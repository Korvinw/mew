#!/usr/bin/env python3
"""Renders 3D clay cat sprite layers and builds the Xcode asset catalog.

Usage (needs numpy + pillow):
    python tools/render_cat3d.py --preview sit --coat ginger --hat santa
    python tools/render_cat3d.py --all --out Art/Assets.xcassets
"""
import argparse
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import numpy as np
from PIL import Image

from cat3d.engine import render_layer, downsample
from cat3d.mats import MATS, COATS
from cat3d import poses

# `compose` expects flat layer keys; keep render_pose for the sheet.

LAYER_ORDER = ["propback", "base", "stripe", "detail", "outfit", "lash", "hat", "glasses", "propfront"]
BUILD_HAT = ["none", "santa", "beanie"]
BUILD_OPTICS = ["none", "round", "sun"]
BUILD_OUTFIT = ["none", "sweater", "scarf"]


def hexrgb(h):
    return np.array([int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4)])


def render_pose(pose, final=384, ss=2, opts=None):
    sc = poses.build(pose, opts or {})
    n = final * ss
    out = {}
    for layer, prims in sc.layers.items():
        rgb, a = render_layer(prims, MATS, n)
        out[layer] = (downsample(rgb, ss), downsample(a, ss))
    return out


def to_image(rgb, a):
    aa = np.clip(a, 1e-6, 1.0)
    straight = np.clip(rgb / aa[..., None], 0.0, 1.0)
    arr = np.concatenate([straight, np.clip(a, 0, 1)[..., None]], -1)
    return Image.fromarray((arr * 255 + 0.5).astype(np.uint8), "RGBA")


def tint(img, hexcol, strength=1.0):
    arr = np.asarray(img).astype(np.float64) / 255.0
    col = hexrgb(hexcol)
    arr[..., :3] = arr[..., :3] * (1 - strength + strength * col)
    return Image.fromarray((np.clip(arr, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")


def compose(layers, coat="ginger", hat="none", outfit="none", glasses="none",
            lash=False, bg=None):
    imgs = {k: to_image(*v) for k, v in layers.items()}
    size = next(iter(imgs.values())).size
    canvas = Image.new("RGBA", size, (bg or (0, 0, 0, 0)))
    c = COATS[coat]

    def put(name, img):
        canvas.alpha_composite(img)

    if "propback" in imgs:
        put("propback", imgs["propback"])
    if "base" in imgs:
        put("base", tint(imgs["base"], c["fur"]))
    if "stripe" in imgs:
        st = tint(imgs["stripe"], c["stripe"])
        a = np.asarray(st).astype(np.float64)
        a[..., 3] *= 0.55
        put("stripe", Image.fromarray(a.astype(np.uint8), "RGBA"))
    if "detail" in imgs:
        put("detail", imgs["detail"])
    if outfit != "none" and ("outfit_" + outfit) in imgs:
        put("outfit", imgs["outfit_" + outfit])
    if lash and "lash" in imgs:
        put("lash", imgs["lash"])
    if hat != "none" and ("hat_" + hat) in imgs:
        put("hat", imgs["hat_" + hat])
    if glasses != "none" and ("glasses_" + glasses) in imgs:
        put("glasses", imgs["glasses_" + glasses])
    if "propfront" in imgs:
        put("propfront", imgs["propfront"])
    return canvas


def render_layers(pose, final=384, ss=2, opts=None):
    """Renders every variant layer for one pose (clothes, hats, optics)."""
    files = {}
    layers = render_pose(pose, final, ss, opts or {})
    for name in ("propback", "base", "stripe", "detail", "lash", "propfront"):
        if name in layers:
            files["cat_%s_%s" % (name, pose)] = to_image(*layers[name])
    for variant in BUILD_OUTFIT[1:]:
        sub = render_pose_with(pose, final, ss, dict(opts or {}, outfit=variant), "outfit")
        if sub is not None:
            files["cat_outfit_%s_%s" % (variant, pose)] = sub
    for variant in BUILD_HAT[1:]:
        sub = render_pose_with(pose, final, ss, dict(opts or {}, hat=variant), "hat")
        if sub is not None:
            files["cat_hat_%s_%s" % (variant, pose)] = sub
    for variant in BUILD_OPTICS[1:]:
        sub = render_pose_with(pose, final, ss, dict(opts or {}, glasses=variant), "glasses")
        if sub is not None:
            files["cat_glasses_%s_%s" % (variant, pose)] = sub
    return files


def render_pose_with(pose, final, ss, opts, wanted):
    sc = poses.build(pose, opts)
    prims = None
    for layer, p in sc.layers.items():
        if layer == wanted or layer.startswith(wanted + "_"):
            prims = p
            break
    if not prims:
        return None
    rgb, a = render_layer(prims, MATS, final * ss)
    return to_image(downsample(rgb, ss), downsample(a, ss))


def write_imageset(asset_dir, name, img, fmt="png"):
    folder = os.path.join(asset_dir, name + ".imageset")
    os.makedirs(folder, exist_ok=True)
    filename = "image." + fmt
    if fmt == "png":
        img.save(os.path.join(folder, filename), optimize=True)
    else:
        img.convert("RGB").save(os.path.join(folder, filename), quality=84, optimize=True)
    contents = {
        "images": [{"filename": filename, "idiom": "universal"}],
        "info": {"author": "xcode", "version": 1},
    }
    with open(os.path.join(folder, "Contents.json"), "w", encoding="utf-8") as f:
        json.dump(contents, f, indent=2)


def write_root(asset_dir):
    os.makedirs(asset_dir, exist_ok=True)
    with open(os.path.join(asset_dir, "Contents.json"), "w", encoding="utf-8") as f:
        json.dump({"info": {"author": "xcode", "version": 1}}, f, indent=2)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--preview", help="pose name for a single preview")
    ap.add_argument("--sheet", action="store_true", help="contact sheet of all poses")
    ap.add_argument("--all", action="store_true")
    ap.add_argument("--out", default="Art/Assets.xcassets")
    ap.add_argument("--coat", default="ginger")
    ap.add_argument("--hat", default="none")
    ap.add_argument("--outfit", default="none")
    ap.add_argument("--glasses", default="none")
    ap.add_argument("--lash", action="store_true")
    ap.add_argument("--bg", default=None)
    ap.add_argument("--size", type=int, default=384)
    args = ap.parse_args()

    if args.preview:
        files = render_layers(args.preview, args.size, 2)
        img = compose_variant_files(files, args.coat, args.hat, args.outfit, args.glasses, args.lash)
        img.save("preview.png")
        print("saved preview.png")
        return

    if args.sheet:
        cells = []
        for pose in poses.POSES:
            layers = render_pose(pose, args.size, 2, {})
            img = compose(layers, coat=args.coat, bg=(43, 46, 58, 255))
            cells.append(img.resize((args.size, args.size), Image.LANCZOS))
            print("sheet:", pose)
        cols = 7
        rows = (len(cells) + cols - 1) // cols
        sheet = Image.new("RGBA", (cols * args.size, rows * args.size), (43, 46, 58, 255))
        for i, cell in enumerate(cells):
            sheet.alpha_composite(cell, ((i % cols) * args.size, (i // cols) * args.size))
        sheet.save("preview_sheet.png")
        print("saved preview_sheet.png")
        return

    if args.all:
        write_root(args.out)
        total = 0
        for pose in poses.POSES:
            files = render_layers(pose, args.size, 2)
            for name, img in files.items():
                write_imageset(args.out, name, img)
            total += len(files)
            print("rendered", pose, len(files), "images")
        print("done:", total, "images into", args.out)


def compose_variant_files(files, coat, hat, outfit, glasses, lash):
    size = next(iter(files.values())).size
    canvas = Image.new("RGBA", size, (43, 46, 58, 255))
    c = COATS[coat]

    def get(name):
        return files.get(name)

    def tinted(img, hexcol, strength=1.0):
        arr = np.asarray(img).astype(np.float64) / 255.0
        arr[..., :3] *= (1 - strength + strength * hexrgb(hexcol))
        return Image.fromarray((np.clip(arr, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")

    pose = None
    for k in files:
        if k.startswith("cat_base_") or k.startswith("cat_detail_"):
            pose = k.rsplit("_", 1)[-1]
            break
    order = [("propback", None), ("base", "fur"), ("stripe", "stripe"), ("detail", None),
             ("outfit_" + outfit if outfit != "none" else None, None),
             ("lash" if lash else None, None),
             ("hat_" + hat if hat != "none" else None, None),
             ("glasses_" + glasses if glasses != "none" else None, None),
             ("propfront", None)]
    for name, mode in order:
        if not name:
            continue
        key = ("cat_%s_%s" % (name, pose)) if not name.startswith("outfit_") and not name.startswith("hat_") and not name.startswith("glasses_") else ("cat_%s_%s" % (name, pose))
        img = get(key)
        if img is None:
            continue
        if mode == "fur":
            img = tinted(img, c["fur"])
        elif mode == "stripe":
            img = tinted(img, c["stripe"])
            a = np.asarray(img).astype(np.float64)
            a[..., 3] *= 0.55
            img = Image.fromarray(a.astype(np.uint8), "RGBA")
        canvas.alpha_composite(img)
    return canvas


if __name__ == "__main__":
    main()
