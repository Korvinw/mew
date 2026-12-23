"""Extra poses: lie (on the floor), stretch (play bow) and skate (on a skateboard).

Each pose has two frames: *1 and *2. The app alternates them.
"""
from .engine import rotm
from .parts import CatKit


def _lie(s, opts, frame):
    kit = CatKit(s)
    # lying body: haunches on the left, chest and head on the right
    s.ell("base", "clay", (-0.28, -0.64, 0.06), (0.42, 0.27, 0.40))
    s.ell("base", "clay", (0.12, -0.66, 0.09), (0.33, 0.27, 0.34))
    s.ell("base", "clay", (0.26, -0.685, 0.14), (0.24, 0.21, 0.28))
    # hind foot peeking out
    kit.foot((0.02, -0.78, 0.14), (0.16, 0.10, 0.23), (0, 14, 0))
    if frame == 0:
        # front paws tucked forward, tail curled along the floor
        s.ell("base", "clay", (0.36, -0.70, 0.24), (0.24, 0.12, 0.15), (0, 0, -8))
        kit.paw((0.52, -0.74, 0.34), (0.15, 0.10, 0.19), (0, 0, -8))
        kit.paw((0.28, -0.755, 0.40), (0.15, 0.10, 0.19), (0, 0, 4))
        tail = [(-0.62, -0.64, -0.16, 0.10), (-0.62, -0.70, 0.10, 0.095),
                (-0.46, -0.76, 0.32, 0.09), (-0.22, -0.79, 0.44, 0.082),
                (0.02, -0.80, 0.47, 0.072)]
        hc, Rh, eyes = (0.30, -0.37, 0.20), rotm(4, 0, -8), "open"
    else:
        # paws a bit further, tail tip lifted, head raised
        s.ell("base", "clay", (0.38, -0.70, 0.24), (0.25, 0.12, 0.15), (0, 0, -6))
        kit.paw((0.56, -0.735, 0.34), (0.15, 0.10, 0.19), (0, 0, -6))
        kit.paw((0.32, -0.755, 0.41), (0.15, 0.10, 0.19), (0, 0, 8))
        tail = [(-0.62, -0.64, -0.16, 0.10), (-0.63, -0.70, 0.10, 0.095),
                (-0.48, -0.76, 0.32, 0.09), (-0.24, -0.79, 0.45, 0.082),
                (-0.02, -0.78, 0.50, 0.072)]
        hc, Rh, eyes = (0.31, -0.395, 0.20), rotm(7, 0, -4), "open"
    kit.tail(tail)
    kit.torso((0.0, -0.60, 0.02), None, opts.get("outfit"), scale=0.84, shapes=False)
    kit.finish(hc, Rh, opts, eyes=eyes)


def lie1(s, opts):
    _lie(s, opts, 0)


def lie2(s, opts):
    _lie(s, opts, 1)


def _stretch(s, opts, frame):
    kit = CatKit(s)
    # play bow: haunches high on the left, chest low, front paws stretched right
    s.ell("base", "clay", (-0.32, -0.56, 0.0), (0.40, 0.36, 0.40))
    s.ell("base", "clay", (-0.36, -0.64, 0.0), (0.42, 0.28, 0.40))
    s.ell("base", "clay", (0.10, -0.70, 0.02), (0.34, 0.24, 0.34))
    # hind legs planted under the raised haunches
    s.ell("base", "clay", (-0.32, -0.70, 0.10), (0.24, 0.20, 0.26))
    kit.foot((-0.34, -0.80, 0.14), (0.18, 0.11, 0.24), (0, 10, 0))
    kit.foot((-0.58, -0.80, 0.0), (0.17, 0.11, 0.23), (0, -12, -6))
    if frame == 0:
        # front legs stretched forward
        s.ell("base", "clay", (0.40, -0.745, 0.26), (0.30, 0.10, 0.14), (0, 0, -12))
        kit.paw((0.66, -0.79, 0.34), (0.16, 0.105, 0.20), (0, 0, -10))
        s.ell("base", "clay", (0.32, -0.75, 0.08), (0.28, 0.095, 0.13), (0, 0, -10))
        kit.paw((0.58, -0.80, 0.16), (0.15, 0.10, 0.19), (0, 0, -8))
        tail = [(-0.52, -0.42, -0.14, 0.105), (-0.64, -0.20, -0.14, 0.098),
                (-0.68, 0.04, -0.12, 0.09), (-0.62, 0.26, -0.08, 0.08),
                (-0.50, 0.40, -0.04, 0.068)]
        hc, Rh, eyes = (0.46, -0.60, 0.16), rotm(-10, 0, -12), "closed"
    else:
        # deeper stretch: paws further, head lower, tail higher
        s.ell("base", "clay", (0.44, -0.755, 0.26), (0.32, 0.10, 0.14), (0, 0, -8))
        kit.paw((0.72, -0.795, 0.34), (0.16, 0.105, 0.20), (0, 0, -6))
        s.ell("base", "clay", (0.36, -0.76, 0.08), (0.30, 0.095, 0.13), (0, 0, -6))
        kit.paw((0.64, -0.805, 0.16), (0.15, 0.10, 0.19), (0, 0, -4))
        tail = [(-0.52, -0.44, -0.14, 0.105), (-0.66, -0.24, -0.14, 0.098),
                (-0.72, 0.0, -0.12, 0.09), (-0.68, 0.24, -0.08, 0.08),
                (-0.56, 0.42, -0.04, 0.068)]
        hc, Rh, eyes = (0.50, -0.665, 0.16), rotm(-14, 0, -8), "happy"
    kit.tail(tail)
    kit.torso((0.04, -0.46, 0.0), rotm(0, 0, -20), opts.get("outfit"), scale=0.8, shapes=False)
    kit.finish(hc, Rh, opts, eyes=eyes)


def stretch1(s, opts):
    _stretch(s, opts, 0)


def stretch2(s, opts):
    _stretch(s, opts, 1)


def _board(s, tilt, hub):
    R = rotm(0, 0, tilt)
    # wide deck with kicktails
    s.box("propback", "deck", (0.0, -0.79, 0.10), (0.66, 0.035, 0.22), R=R)
    s.box("propback", "deck_edge", (0.0, -0.748, 0.10), (0.60, 0.012, 0.19), R=R)
    s.ell("propback", "deck", (0.70, -0.755, 0.10), (0.12, 0.05, 0.22), (0, 0, 26))
    s.ell("propback", "deck_edge", (0.735, -0.722, 0.10), (0.10, 0.022, 0.20), (0, 0, 26))
    s.ell("propback", "deck", (-0.72, -0.755, 0.10), (0.12, 0.05, 0.22), (0, 0, -26))
    s.ell("propback", "deck_edge", (-0.755, -0.722, 0.10), (0.10, 0.022, 0.20), (0, 0, -26))
    # trucks and wheels
    ox = 0.048 * hub
    oy = 0.048 * (hub - 1.0)
    for sx in (-1, 1):
        s.box("propback", "truck", (sx * 0.40, -0.825, 0.10), (0.04, 0.035, 0.17))
        for z in (0.31, -0.11):
            s.ell("propback", "wheel", (sx * 0.40, -0.895, z), (0.085, 0.085, 0.06))
            s.ell("propback", "wheel_hub", (sx * 0.40, -0.895, z + 0.055), (0.036, 0.036, 0.02))
        # marker on the front wheels: moves with the second frame
        s.ell("propback", "deck_edge", (sx * 0.40 + ox, -0.895 + oy, 0.372), (0.018, 0.018, 0.01))


def _skate(s, opts, frame):
    kit = CatKit(s)
    if frame == 0:
        _board(s, -3, 0)
        tail = [(-0.32, -0.44, -0.30, 0.105), (-0.54, -0.40, -0.32, 0.098),
                (-0.74, -0.32, -0.28, 0.09), (-0.88, -0.18, -0.20, 0.082),
                (-0.94, 0.0, -0.12, 0.07)]
        hc, Rh = (0.16, 0.42, 0.08), rotm(4, 0, -10)
    else:
        _board(s, -5, 1.0)
        tail = [(-0.32, -0.43, -0.30, 0.105), (-0.54, -0.37, -0.32, 0.098),
                (-0.74, -0.26, -0.28, 0.09), (-0.88, -0.10, -0.20, 0.082),
                (-0.92, 0.10, -0.12, 0.07)]
        hc, Rh = (0.15, 0.44, 0.08), rotm(0, 0, -8)
    # crouched body leaning forward on the deck
    kit.torso((0.0, -0.26, 0.0), rotm(0, 0, -14), opts.get("outfit"), scale=0.88)
    kit.chest_fluff((0.0, -0.26, 0.0), rotm(0, 0, -14), scale=0.88)
    # front paws on the nose of the deck
    s.ell("base", "clay", (0.36, -0.52, 0.26), (0.15, 0.20, 0.16), (0, 0, -26))
    kit.paw((0.48, -0.665, 0.34), (0.16, 0.11, 0.20), (0, 0, -20))
    s.ell("base", "clay", (0.12, -0.53, 0.22), (0.14, 0.20, 0.15), (0, 0, -10))
    kit.paw((0.22, -0.67, 0.38), (0.15, 0.105, 0.19), (0, 0, -4))
    # haunches and hind feet
    s.ell("base", "clay", (0.10, -0.58, 0.04), (0.32, 0.22, 0.36))
    kit.foot((0.22, -0.665, 0.12), (0.19, 0.105, 0.26), (0, 16, 0))
    kit.foot((-0.34, -0.665, 0.0), (0.18, 0.105, 0.24), (0, -12, -4))
    kit.tail(tail)
    kit.finish(hc, Rh, opts, eyes="happy")


def skate1(s, opts):
    _skate(s, opts, 0)


def skate2(s, opts):
    _skate(s, opts, 1)
