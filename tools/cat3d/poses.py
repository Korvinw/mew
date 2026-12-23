"""Pose builders for the 3D cat. Each pose returns a Scene of layers."""
from .engine import Scene, rotm
from .parts import CatKit

POSES = ["sit", "walk", "sleep", "work", "play", "eat", "lounger",
         "tree", "gift", "snowflake", "garland", "snowball", "shake", "warmpaws",
         "lie1", "lie2", "stretch1", "stretch2", "skate1", "skate2"]


def build(pose, opts=None):
    opts = opts or {}
    s = Scene()
    fn = globals().get(pose)
    if fn is None:
        raise KeyError("unknown pose: %s" % pose)
    fn(s, opts)
    return s


def sit(s, opts):
    kit = CatKit(s)
    bc = (0.0, -0.31, 0.0)
    kit.torso(bc, None, opts.get("outfit"))
    kit.chest_fluff(bc)
    for sx in (-1, 1):
        s.ell("base", "clay", (sx * 0.17, -0.56, 0.25), (0.155, 0.29, 0.17), (8, 0, 0))
        kit.paw((sx * 0.17, -0.80, 0.31), (0.155, 0.115, 0.195))
        kit.foot((sx * 0.40, -0.81, 0.0), (0.17, 0.105, 0.23), (0, sx * 18, 0))
    kit.tail([(0.20, -0.60, -0.34, 0.115), (0.46, -0.58, -0.36, 0.105),
              (0.68, -0.42, -0.34, 0.095), (0.77, -0.16, -0.27, 0.086),
              (0.74, 0.10, -0.18, 0.074)])
    kit.finish((0.0, 0.44, 0.06), rotm(0, 0, 2), opts)


def walk(s, opts):
    kit = CatKit(s)
    Rb = rotm(0, 0, -13)
    bc = (0.02, -0.31, 0.0)
    kit.torso(bc, Rb, opts.get("outfit"))
    kit.chest_fluff(bc, Rb)
    # near front leg lifted forward
    s.ell("base", "clay", (0.34, -0.46, 0.24), (0.15, 0.30, 0.16), (0, 0, -30))
    kit.paw((0.52, -0.60, 0.31), (0.16, 0.125, 0.20), (0, 0, -28))
    # far front leg on the ground
    s.ell("base", "clay", (0.02, -0.55, 0.14), (0.14, 0.31, 0.15), (0, 0, -4))
    kit.paw((0.0, -0.81, 0.21), (0.15, 0.11, 0.19))
    # hind feet
    kit.foot((0.30, -0.81, 0.15), (0.18, 0.11, 0.24), (0, 16, 0))
    kit.foot((-0.22, -0.77, 0.02), (0.17, 0.115, 0.23), (0, -12, -8))
    kit.tail([(0.30, -0.55, -0.34, 0.105), (0.52, -0.46, -0.33, 0.098),
              (0.74, -0.28, -0.26, 0.090), (0.80, 0.0, -0.16, 0.08),
              (0.72, 0.26, -0.08, 0.068)])
    kit.finish((0.13, 0.44, 0.08), rotm(0, 0, -6), opts)


def sleep(s, opts):
    kit = CatKit(s)
    # curled up body: haunches on the left, chest and head on the right
    s.ell("base", "clay", (-0.24, -0.63, 0.0), (0.45, 0.30, 0.43))
    s.ell("base", "clay", (0.10, -0.64, 0.02), (0.34, 0.29, 0.36))
    s.ell("base", "clay", (0.26, -0.68, 0.10), (0.24, 0.22, 0.28))
    kit.paw((0.36, -0.76, 0.34), (0.15, 0.10, 0.19), (0, 0, -10))
    kit.paw((0.10, -0.77, 0.37), (0.15, 0.10, 0.19), (0, 0, 6))
    kit.foot((0.03, -0.81, 0.12), (0.16, 0.10, 0.23), (0, 14, 0))
    kit.tail([(-0.60, -0.66, -0.18, 0.105), (-0.62, -0.70, 0.10, 0.10),
              (-0.48, -0.79, 0.32, 0.094), (-0.24, -0.83, 0.44, 0.086),
              (0.02, -0.84, 0.47, 0.074)])
    kit.torso((0.0, -0.64, 0.0), None, opts.get("outfit"), scale=0.86, shapes=False)
    kit.finish((0.22, -0.40, 0.17), rotm(6, 0, -14), opts, eyes="closed")


def work(s, opts):
    kit = CatKit(s)
    bc = (0.0, -0.31, 0.0)
    kit.torso(bc, None, opts.get("outfit"))
    for sx in (-1, 1):
        kit.foot((sx * 0.40, -0.81, 0.0), (0.17, 0.105, 0.23), (0, sx * 18, 0))
    kit.tail([(0.20, -0.60, -0.34, 0.115), (0.46, -0.58, -0.36, 0.105),
              (0.68, -0.42, -0.34, 0.095), (0.77, -0.16, -0.27, 0.086),
              (0.74, 0.10, -0.18, 0.074)])
    # laptop between the cat and the viewer
    tilt = rotm(-12, 0, 0)
    s.box("propfront", "laptop_dark", (0.0, -0.46, 0.58), (0.34, 0.225, 0.022), R=tilt)
    s.box("propfront", "screen", (0.0, -0.46, 0.605), (0.29, 0.185, 0.012), R=tilt)
    s.box("propfront", "laptop", (0.0, -0.745, 0.54), (0.37, 0.024, 0.21), R=rotm(-5, 0, 0))
    kit.finish((0.0, 0.44, 0.06), rotm(0, 0, 2), opts)


def play(s, opts):
    kit = CatKit(s)
    bc = (0.0, -0.31, 0.0)
    kit.torso(bc, None, opts.get("outfit"))
    kit.chest_fluff(bc)
    kit.foot((-0.40, -0.81, 0.0), (0.17, 0.105, 0.23), (0, -18, 0))
    kit.foot((0.40, -0.81, 0.0), (0.17, 0.105, 0.23), (0, 18, 0))
    # resting front paw
    s.ell("base", "clay", (-0.17, -0.56, 0.25), (0.155, 0.29, 0.17), (8, 0, 0))
    kit.paw((-0.17, -0.80, 0.31), (0.155, 0.115, 0.195))
    # raised paw batting a yarn ball
    s.ell("base", "clay", (0.43, -0.24, 0.28), (0.145, 0.31, 0.155), (0, 0, -44))
    kit.paw((0.585, -0.005, 0.32), (0.15, 0.12, 0.19), (0, 0, -38))
    kit.tail([(0.20, -0.60, -0.34, 0.115), (0.46, -0.58, -0.36, 0.105),
              (0.68, -0.42, -0.34, 0.095), (0.77, -0.16, -0.27, 0.086),
              (0.74, 0.10, -0.18, 0.074)])
    # yarn balls
    s.ell("propfront", "yarn", (0.72, 0.24, 0.30), (0.165, 0.165, 0.165))
    s.ell("propfront", "yarn_band", (0.72, 0.24, 0.30), (0.172, 0.055, 0.172), (0, 18, 24))
    s.ell("propfront", "yarn", (-0.58, -0.77, 0.28), (0.15, 0.15, 0.15))
    s.ell("propfront", "yarn_band", (-0.58, -0.77, 0.28), (0.156, 0.05, 0.156), (20, 0, 30))
    kit.finish((0.0, 0.44, 0.06), rotm(0, 0, -8), opts, eyes="happy")


def eat(s, opts):
    kit = CatKit(s)
    bc = (0.0, -0.31, 0.0)
    kit.torso(bc, None, opts.get("outfit"))
    kit.chest_fluff(bc)
    for sx in (-1, 1):
        s.ell("base", "clay", (sx * 0.17, -0.56, 0.25), (0.155, 0.29, 0.17), (8, 0, 0))
        kit.paw((sx * 0.17, -0.80, 0.31), (0.155, 0.115, 0.195))
        kit.foot((sx * 0.40, -0.81, 0.0), (0.17, 0.105, 0.23), (0, sx * 18, 0))
    kit.tail([(0.20, -0.60, -0.34, 0.115), (0.46, -0.58, -0.36, 0.105),
              (0.68, -0.42, -0.34, 0.095), (0.77, -0.16, -0.27, 0.086),
              (0.74, 0.10, -0.18, 0.074)])
    # bowl in front
    s.ell("propfront", "bowl", (0.0, -0.80, 0.60), (0.30, 0.125, 0.23))
    s.ell("propfront", "food", (0.0, -0.755, 0.59), (0.235, 0.095, 0.17))
    for dx, dy, dz in ((-0.07, 0.035, 0.05), (0.05, 0.04, 0.0), (0.0, 0.03, -0.06)):
        s.ell("propfront", "food", (dx, -0.75 + dy, 0.60 + dz), (0.065, 0.05, 0.06))
    kit.finish((0.0, 0.42, 0.05), rotm(14, 0, 0), opts)


def lounger(s, opts):
    kit = CatKit(s)
    # soft round pet bed under the cat
    s.ell("propback", "cushion", (0.0, -0.81, 0.05), (0.74, 0.13, 0.54))
    for i in range(14):
        import math
        a = 2.0 * math.pi * i / 14
        s.ell("propback", "cushion_dark", (0.70 * math.cos(a), -0.72, 0.05 + 0.50 * math.sin(a)),
              (0.15, 0.125, 0.15))
    # lying body
    s.ell("base", "clay", (-0.28, -0.58, 0.06), (0.42, 0.27, 0.40))
    s.ell("base", "clay", (0.12, -0.60, 0.09), (0.33, 0.27, 0.34))
    s.ell("base", "clay", (0.26, -0.63, 0.14), (0.24, 0.21, 0.28))
    kit.paw((0.48, -0.64, 0.36), (0.145, 0.10, 0.19), (0, 0, -8))
    kit.paw((0.26, -0.67, 0.40), (0.145, 0.10, 0.19), (0, 0, 4))
    kit.tail([(-0.62, -0.64, -0.16, 0.10), (-0.62, -0.70, 0.10, 0.095),
              (-0.46, -0.76, 0.32, 0.09), (-0.22, -0.78, 0.44, 0.082),
              (0.02, -0.78, 0.46, 0.072)])
    kit.torso((0.0, -0.60, 0.02), None, opts.get("outfit"), scale=0.84, shapes=False)
    kit.finish((0.30, -0.36, 0.20), rotm(4, 0, -10), opts, eyes="closed")


from .poses_winter import tree, gift, snowflake, garland, snowball, shake, warmpaws  # noqa: E402,F401
from .poses_more import lie1, lie2, stretch1, stretch2, skate1, skate2  # noqa: E402,F401
