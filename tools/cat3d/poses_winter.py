"""Winter and New Year poses: tree, gift, snowflake, garland, snowball, shake, warmpaws."""
import math
from .engine import rotm
from .parts import CatKit


def _sit_base(s, kit, opts, dx=0.0, raise_side=None, eyes="open", rz=2.0, rx=0.0, fluff=True):
    bc = (dx, -0.31, 0.0)
    kit.torso(bc, None, opts.get("outfit"))
    if fluff:
        kit.chest_fluff(bc)
    for sx in (-1, 1):
        if raise_side == "both" or raise_side == sx:
            continue
        s.ell("base", "clay", (dx + sx * 0.17, -0.56, 0.25), (0.155, 0.29, 0.17), (8, 0, 0))
        kit.paw((dx + sx * 0.17, -0.80, 0.31), (0.155, 0.115, 0.195))
        kit.foot((dx + sx * 0.40, -0.81, 0.0), (0.17, 0.105, 0.23), (0, sx * 18, 0))
    if raise_side != "both":
        for sx in (-1, 1):
            if raise_side == sx:
                continue
            kit.foot((dx + sx * 0.40, -0.81, 0.0), (0.17, 0.105, 0.23), (0, sx * 18, 0))
    kit.tail([(dx + 0.20, -0.60, -0.34, 0.115), (dx + 0.46, -0.58, -0.36, 0.105),
              (dx + 0.68, -0.42, -0.34, 0.095), (dx + 0.77, -0.16, -0.27, 0.086),
              (dx + 0.74, 0.10, -0.18, 0.074)])
    return (dx, 0.44, 0.06), rotm(rx, 0, rz)


def tree(s, opts):
    kit = CatKit(s)
    dx = -0.24
    hc, Rh = _sit_base(s, kit, opts, dx=dx, raise_side=1, rz=-7, rx=-2)
    # raised paw holds a bauble
    s.ell("base", "clay", (dx + 0.42, -0.24, 0.25), (0.145, 0.30, 0.155), (0, 0, -46))
    kit.paw((dx + 0.575, -0.005, 0.31), (0.15, 0.12, 0.18), (0, 0, -38))
    # fluffy little tree behind the paw
    tx, ty, tz = 0.52, 0.0, -0.08
    s.box("propback", "trunk", (tx, -0.76, tz), (0.07, 0.18, 0.07))
    tiers = [(-0.56, 0.36, 0.28, 0.33, "tree_dark"), (-0.36, 0.31, 0.25, 0.29, "tree"),
             (-0.16, 0.255, 0.22, 0.245, "tree"), (0.02, 0.20, 0.19, 0.20, "tree_dark"),
             (0.17, 0.145, 0.155, 0.15, "tree"), (0.30, 0.10, 0.115, 0.105, "tree")]
    for dy, rx, ry, rz_, mat in tiers:
        s.ell("propback", mat, (tx, ty + dy, tz), (rx, ry, rz_))
    # star on top
    s.ell("propback", "gold", (tx, 0.44, tz + 0.02), (0.065, 0.085, 0.05))
    s.ell("propback", "gold", (tx, 0.44, tz + 0.02), (0.115, 0.032, 0.035))
    # baubles and tiny garland bulbs on the front of the tiers
    for bx, by, bz, br, mat in [(-0.20, -0.50, 0.20, 0.05, "red"), (0.20, -0.52, 0.20, 0.05, "blue"),
                                (-0.07, -0.28, 0.17, 0.045, "gold"), (0.16, -0.32, 0.16, 0.042, "mint"),
                                (-0.12, -0.10, 0.13, 0.04, "red"), (0.09, -0.06, 0.13, 0.04, "gold"),
                                (-0.03, 0.10, 0.09, 0.034, "blue"), (0.07, 0.20, 0.06, 0.03, "mint")]:
        s.ell("propback", mat, (tx + bx, by, tz + bz), (br, br, br))
    for i in range(9):
        t = i / 8.0
        ang = math.pi * (0.15 + 0.7 * t)
        s.ell("propback", "gold" if i % 2 == 0 else "red",
              (tx - 0.27 * math.cos(ang), -0.30 + 0.10 * math.sin(ang * 2), tz + 0.27 * math.sin(ang)),
              (0.028, 0.028, 0.028))
    # bauble in the paw
    s.ell("propfront", "red", (0.45, 0.09, 0.30), (0.075, 0.075, 0.075))
    s.ell("propfront", "gold", (0.45, 0.165, 0.30), (0.03, 0.025, 0.03))
    kit.finish(hc, Rh, opts)


def gift(s, opts):
    kit = CatKit(s)
    dx = -0.20
    hc, Rh = _sit_base(s, kit, opts, dx=dx, raise_side=1, rz=-4, rx=9)
    # big gift in front
    gx, gy, gz = 0.28, -0.75, 0.38
    s.box("propfront", "red", (gx, gy, gz), (0.20, 0.165, 0.19))
    s.box("propfront", "red", (gx, gy + 0.175, gz), (0.215, 0.035, 0.205))
    s.box("propfront", "gold", (gx, gy, gz + 0.192), (0.036, 0.165, 0.012))
    s.box("propfront", "gold", (gx, gy, gz + 0.192), (0.20, 0.036, 0.012))
    s.box("propfront", "gold", (gx, gy + 0.212, gz), (0.036, 0.012, 0.205))
    for sx in (-1, 1):
        s.ell("propfront", "gold", (gx + sx * 0.075, gy + 0.255, gz + 0.04), (0.085, 0.055, 0.04), (0, 0, -sx * 24))
    s.ell("propfront", "gold", (gx, gy + 0.245, gz + 0.04), (0.045, 0.045, 0.04))
    # paw resting on the lid
    s.ell("propfront", "cream", (gx - 0.14, gy + 0.235, gz - 0.02), (0.15, 0.105, 0.165), (0, 0, -8))
    # second small gift behind
    s.box("propback", "blue", (-0.66, -0.80, -0.02), (0.135, 0.115, 0.135))
    s.box("propback", "blue", (-0.66, -0.675, -0.02), (0.15, 0.028, 0.15))
    s.box("propback", "gold", (-0.66, -0.80, 0.118), (0.026, 0.115, 0.012))
    s.box("propback", "gold", (-0.66, -0.80, 0.118), (0.135, 0.026, 0.012))
    kit.finish(hc, Rh, opts, eyes="happy")


def snowflake(s, opts):
    kit = CatKit(s)
    hc, Rh = _sit_base(s, kit, opts, dx=0.0, raise_side="both", rz=0, rx=-8)
    for sx in (-1, 1):
        s.ell("base", "clay", (sx * 0.42, -0.22, 0.25), (0.14, 0.30, 0.15), (0, 0, -sx * 42))
        kit.paw((sx * 0.58, 0.02, 0.31), (0.15, 0.12, 0.18), (0, 0, -sx * 36))
    flakes = [(0.0, 0.68, 0.34, 0.052), (-0.36, 0.50, 0.32, 0.042), (0.40, 0.44, 0.32, 0.046),
              (0.20, 0.57, 0.33, 0.030), (-0.16, 0.30, 0.36, 0.034), (-0.66, 0.26, 0.26, 0.030),
              (0.68, 0.18, 0.26, 0.030), (0.62, 0.60, 0.24, 0.026), (-0.52, 0.66, 0.22, 0.026),
              (-0.30, 0.12, 0.34, 0.024), (0.34, 0.24, 0.34, 0.026)]
    for fx, fy, fz, fr in flakes:
        s.ell("propfront", "snow", (fx, fy, fz), (fr, fr, fr))
        for dx_, dy_ in ((fr * 1.15, 0), (-fr * 1.15, 0), (0, fr * 1.15), (0, -fr * 1.15)):
            s.ell("propfront", "snow", (fx + dx_, fy + dy_, fz), (fr * 0.55, fr * 0.55, fr * 0.55))
    kit.finish(hc, Rh, opts, eyes="happy")


def garland(s, opts):
    kit = CatKit(s)
    dx = -0.14
    hc, Rh = _sit_base(s, kit, opts, dx=dx, raise_side=1, rz=-8, rx=-6)
    # raised paw up to the garland
    s.ell("base", "clay", (dx + 0.43, -0.14, 0.24), (0.14, 0.31, 0.15), (0, 0, -60))
    kit.paw((dx + 0.64, 0.14, 0.30), (0.145, 0.115, 0.18), (0, 0, -52))
    # garland arc behind the cat
    n = 15
    mats = ["gold", "red", "blue", "gold", "mint"]
    for i in range(n):
        t = i / (n - 1.0)
        x = -0.92 + 1.84 * t
        y = 0.80 - 0.34 * math.sin(math.pi * t)
        z = -0.26
        s.ell("propback", mats[i % len(mats)], (x, y, z), (0.052, 0.062, 0.052))
        s.ell("propback", "frame", (x + 0.061, y + 0.03 * (t - 0.5), z), (0.016, 0.016, 0.016))
        s.ell("propback", mats[i % len(mats)], (x, y + 0.075, z), (0.022, 0.026, 0.022))
    # bulb in the paw
    s.ell("propfront", "gold", (dx + 0.70, 0.25, 0.31), (0.058, 0.068, 0.058))
    s.ell("propfront", "gold", (dx + 0.70, 0.34, 0.31), (0.024, 0.028, 0.024))
    kit.finish(hc, Rh, opts)


def snowball(s, opts):
    kit = CatKit(s)
    Rb = rotm(0, 0, -8)
    bc = (0.03, -0.31, 0.0)
    kit.torso(bc, Rb, opts.get("outfit"))
    kit.chest_fluff(bc, Rb)
    # left paw on the ground
    s.ell("base", "clay", (-0.14, -0.56, 0.25), (0.155, 0.29, 0.17), (8, 0, 0))
    kit.paw((-0.14, -0.80, 0.31), (0.155, 0.115, 0.195))
    for sx in (-1, 1):
        kit.foot((sx * 0.40 + 0.05, -0.81, 0.0), (0.17, 0.105, 0.23), (0, sx * 18, 0))
    # right arm thrown forward with a snowball
    s.ell("base", "clay", (0.42, -0.26, 0.34), (0.14, 0.30, 0.15), (0, 0, -66))
    kit.paw((0.615, -0.055, 0.42), (0.15, 0.12, 0.18), (0, 0, -56))
    s.ell("propfront", "snow", (0.72, 0.055, 0.47), (0.12, 0.12, 0.12))
    for px, py, pz, pr in ((0.56, -0.12, 0.50, 0.045), (0.44, -0.26, 0.50, 0.034),
                           (0.33, -0.38, 0.48, 0.026), (0.24, -0.22, 0.52, 0.020),
                           (0.60, 0.24, 0.44, 0.024)):
        s.ell("propfront", "snow", (px, py, pz), (pr, pr, pr))
    kit.tail([(0.20, -0.60, -0.34, 0.115), (0.46, -0.58, -0.36, 0.105),
              (0.68, -0.42, -0.34, 0.095), (0.77, -0.16, -0.27, 0.086),
              (0.74, 0.10, -0.18, 0.074)])
    kit.finish((0.04, 0.44, 0.06), rotm(-3, 0, -6), opts)


def shake(s, opts):
    kit = CatKit(s)
    hc, Rh = _sit_base(s, kit, opts, dx=0.0, rz=9, rx=-5)
    # snow clump on the head and a flurry flying off
    for x, y, z, r in ((0.0, 0.85, 0.10, 0.19), (0.15, 0.83, 0.14, 0.105),
                       (-0.15, 0.845, 0.10, 0.11), (0.26, 0.79, 0.16, 0.065)):
        s.ell("propfront", "snow", (x, y, z), (r, r * 0.48, r * 0.9))
    for x, y, z, r in ((0.46, 0.80, 0.14, 0.045), (0.58, 0.64, 0.16, 0.036),
                       (0.64, 0.46, 0.18, 0.028), (0.50, 0.36, 0.22, 0.022),
                       (-0.42, 0.82, 0.12, 0.042), (-0.56, 0.68, 0.14, 0.034),
                       (-0.64, 0.50, 0.16, 0.026), (-0.52, 0.40, 0.20, 0.020),
                       (0.32, 0.93, 0.10, 0.026), (-0.28, 0.94, 0.08, 0.024),
                       (0.70, 0.28, 0.18, 0.018), (-0.70, 0.30, 0.16, 0.018)):
        s.ell("propfront", "snow", (x, y, z), (r, r, r))
    kit.finish(hc, Rh, opts, eyes="closed")


def warmpaws(s, opts):
    kit = CatKit(s)
    dx = 0.04
    hc, Rh = _sit_base(s, kit, opts, dx=dx, raise_side="both", rz=-6, rx=6)
    # both paws stretched toward a candle
    for sx in (-1, 1):
        s.ell("base", "clay", (dx + sx * 0.12, -0.62, 0.29), (0.15, 0.25, 0.16), (22, 0, 0))
        kit.paw((dx + sx * 0.11, -0.79, 0.46), (0.155, 0.10, 0.21))
    # big warm candle
    cx, cz = -0.56, 0.42
    s.ell("propfront", "candle", (cx, -0.76, cz), (0.115, 0.16, 0.115))
    s.ell("propfront", "candle", (cx, -0.615, cz), (0.092, 0.032, 0.092))
    s.ell("propfront", "frame", (cx, -0.585, cz), (0.012, 0.03, 0.012))
    s.ell("propfront", "flame", (cx, -0.52, cz), (0.055, 0.095, 0.055))
    for sy, sr in ((-0.39, 0.055), (-0.29, 0.045), (-0.21, 0.032)):
        s.ell("propfront", "steam", (cx + 0.02, sy, cz), (sr, sr * 1.2, sr))
    kit.finish(hc, Rh, opts, eyes="happy")
