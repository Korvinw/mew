"""Cat anatomy, clothing and accessories in local coordinates."""
import math
import numpy as np


class CatKit:
    def __init__(self, scene):
        self.s = scene

    # --- head-local helper -------------------------------------------------
    def _H(self, layer, mat, hc, Rh, lc, lr, lrot=None, shade=1.0):
        c = hc + Rh @ np.asarray(lc, float)
        R = Rh @ (_rotm(*lrot) if lrot else np.eye(3))
        self.s.ell(layer, mat, c, np.asarray(lr, float), R=R, shade=shade)

    def head(self, hc, Rh=None, eyes="open", stripes=True, lash=False,
             hat=None, glasses=None, shade=1.0):
        if Rh is None:
            Rh = np.eye(3)
        H = lambda layer, mat, lc, lr, lrot=None, k=shade: self._H(layer, mat, hc, Rh, lc, lr, lrot, k)
        # skull and cheeks
        H("base", "clay", (0, 0, 0), (0.455, 0.40, 0.40))
        for sx in (-1, 1):
            H("base", "clay", (sx * 0.27, -0.075, 0.07), (0.19, 0.17, 0.19))
            H("base", "clay", (sx * 0.31, 0.295, 0.0), (0.135, 0.215, 0.075), (-8, 0, -sx * 24))
            H("detail", "pink", (sx * 0.315, 0.285, 0.055), (0.078, 0.13, 0.045), (-8, 0, -sx * 24))
        # muzzle, nose
        H("detail", "cream", (0, -0.075, 0.325), (0.205, 0.15, 0.12))
        for sx in (-1, 1):
            H("detail", "cream", (sx * 0.085, -0.095, 0.35), (0.11, 0.09, 0.085))
        H("detail", "nose", (0, -0.058, 0.44), (0.05, 0.038, 0.032))
        # eyes
        for sx in (-1, 1):
            ex = sx * 0.175
            if eyes == "closed":
                H("detail", "eye", (ex, 0.04, 0.352), (0.09, 0.024, 0.03), (0, 0, sx * 8))
            elif eyes == "happy":
                H("detail", "eye", (ex, 0.055, 0.352), (0.09, 0.026, 0.03), (0, 0, -sx * 14))
            else:
                H("detail", "eye", (ex, 0.045, 0.335), (0.078, 0.105, 0.06))
                H("detail", "white", (ex - 0.03, 0.09, 0.383), (0.028, 0.03, 0.02))
                H("detail", "white", (ex + 0.028, 0.015, 0.39), (0.013, 0.014, 0.012))
            if lash and eyes != "closed":
                H("lash", "lash", (sx * 0.243, 0.098, 0.325), (0.058, 0.018, 0.02), (0, 0, sx * 48))
        # tabby stripes
        if stripes:
            H("stripe", "stripe", (0, 0.36, 0.14), (0.05, 0.105, 0.055), (-28, 0, 0))
            for sx in (-1, 1):
                H("stripe", "stripe", (sx * 0.155, 0.345, 0.115), (0.042, 0.09, 0.05), (-24, 0, sx * 18))
        if hat == "santa":
            self._santa(hc, Rh)
        elif hat == "beanie":
            self._beanie(hc, Rh)
        if glasses == "round":
            self._glasses_round(hc, Rh)
        elif glasses == "sun":
            self._glasses_sun(hc, Rh)

    def _santa(self, hc, Rh):
        H = lambda mat, lc, lr, lrot=None: self._H("hat", mat, hc, Rh, lc, lr, lrot)
        H("santa_white", (0, 0.275, 0.015), (0.445, 0.095, 0.40))
        path = [(0.0, 0.37, -0.01, 0.27), (0.03, 0.52, -0.03, 0.205),
                (0.09, 0.655, -0.05, 0.15), (0.19, 0.74, -0.06, 0.105),
                (0.31, 0.755, -0.065, 0.075), (0.42, 0.70, -0.07, 0.055)]
        for x, y, z, r in path:
            H("santa_red", (x, y, z), (r, r, r))
        H("santa_white", (0.47, 0.655, -0.075), (0.085, 0.085, 0.075))

    def _beanie(self, hc, Rh):
        H = lambda mat, lc, lr, lrot=None: self._H("hat", mat, hc, Rh, lc, lr, lrot)
        H("beanie_teal", (0, 0.34, 0.0), (0.415, 0.27, 0.375))
        H("beanie_teal", (0, 0.21, 0.0), (0.44, 0.16, 0.395))
        H("beanie_cream", (0, 0.205, 0.01), (0.458, 0.088, 0.408))
        H("beanie_cream", (0, 0.67, 0.0), (0.105, 0.10, 0.10))

    def _ring(self, layer, mat, hc, Rh, center, radius, tube, n=18, axis="z"):
        for i in range(n):
            a = 2.0 * math.pi * i / n
            if axis == "z":
                lc = (center[0] + radius * math.cos(a), center[1] + radius * math.sin(a), center[2])
            else:
                lc = (center[0] + radius * math.cos(a), center[1], center[2] + radius * math.sin(a))
            self._H(layer, mat, hc, Rh, lc, (tube, tube, tube))

    def _glasses_round(self, hc, Rh):
        for sx in (-1, 1):
            self._ring("glasses", "metal", hc, Rh, (sx * 0.175, 0.045, 0.405), 0.125, 0.016, 20)
            self._H("glasses", "lens", hc, Rh, (sx * 0.175, 0.045, 0.396), (0.116, 0.116, 0.012))
            for k in range(4):
                t = k / 3.0
                x = sx * (0.29 + 0.135 * t)
                y = 0.07 - 0.015 * t
                z = 0.385 - 0.33 * t
                self._H("glasses", "metal", hc, Rh, (x, y, z), (0.017, 0.017, 0.017))
        self._H("glasses", "metal", hc, Rh, (0, 0.07, 0.41), (0.062, 0.018, 0.018))

    def _glasses_sun(self, hc, Rh):
        for sx in (-1, 1):
            self._H("glasses", "lens_dark", hc, Rh, (sx * 0.175, 0.04, 0.402), (0.14, 0.105, 0.03))
            for k in range(4):
                t = k / 3.0
                x = sx * (0.30 + 0.125 * t)
                y = 0.065 - 0.01 * t
                z = 0.385 - 0.33 * t
                self._H("glasses", "frame", hc, Rh, (x, y, z), (0.018, 0.018, 0.018))
        self._H("glasses", "frame", hc, Rh, (0, 0.125, 0.405), (0.31, 0.022, 0.022))
        self._H("glasses", "frame", hc, Rh, (0, 0.068, 0.405), (0.06, 0.02, 0.02))

    # --- torso, clothes ----------------------------------------------------
    def torso(self, bc, Rb=None, outfit=None, scale=1.0, shapes=True):
        if Rb is None:
            Rb = np.eye(3)
        s = scale
        put = lambda layer, mat, lc, lr, lrot=None: self.s.ell(
            layer, mat, bc + Rb @ (np.asarray(lc, float) * s),
            np.asarray(lr, float) * s, R=Rb @ (_rotm(*lrot) if lrot else np.eye(3)))
        if shapes:
            put("base", "clay", (0, 0.04, 0.0), (0.40, 0.45, 0.375))
            put("base", "clay", (0, -0.28, -0.05), (0.47, 0.36, 0.44))
        if outfit == "sweater":
            put("outfit", "knit_red", (0, 0.04, 0.0), (0.432, 0.452, 0.402))
            put("outfit", "knit_red", (0, -0.28, -0.05), (0.512, 0.39, 0.478))
            put("outfit", "knit_cream", (0, 0.405, 0.02), (0.30, 0.075, 0.30))
            put("outfit", "knit_cream", (0, -0.50, -0.05), (0.508, 0.075, 0.475))
        elif outfit == "scarf":
            for i in range(18):
                a = 2.0 * math.pi * i / 18
                mat = "scarf_cream" if i % 5 == 0 else "scarf_red"
                put("outfit", mat, (0.255 * math.cos(a), 0.375, 0.02 + 0.225 * math.sin(a)), (0.082, 0.082, 0.082))
            tail = [(0.19, 0.24, 0.27, 0.082), (0.215, 0.16, 0.315, 0.086), (0.235, 0.08, 0.34, 0.09),
                    (0.25, 0.0, 0.355, 0.092), (0.265, -0.08, 0.36, 0.094), (0.28, -0.16, 0.36, 0.096),
                    (0.295, -0.24, 0.355, 0.098)]
            for x, y, z, r in tail:
                put("outfit", "scarf_red", (x, y, z), (r, r, r))
            put("outfit", "scarf_cream", (0.30, -0.305, 0.35), (0.078, 0.075, 0.078))

    def finish(self, hc, Rh, opts, eyes="open"):
        # Lashes and stripes are separate layers: the app shows or tints them.
        self.head(hc, Rh, eyes=eyes, lash=True,
                  hat=opts.get("hat"), glasses=opts.get("glasses"), stripes=True)

    def chest_fluff(self, bc, Rb=None, scale=1.0):
        if Rb is None:
            Rb = np.eye(3)
        self.s.ell("detail", "cream", bc + Rb @ (np.asarray((0, 0.02, 0.305)) * scale),
                   np.asarray((0.225, 0.235, 0.11)) * scale)

    # --- limbs -------------------------------------------------------------
    def paw(self, c, r=(0.15, 0.11, 0.19), rot=(0, 0, 0), layer="detail", mat="cream"):
        self.s.ell(layer, mat, c, r, rot)

    def foot(self, c, r=(0.19, 0.12, 0.26), rot=(0, 0, 0)):
        self.s.ell("detail", "cream", c, r, rot)

    def tail(self, pts, layer="base", rings=(0.24, 0.52, 0.8)):
        """pts: list of (x, y, z, radius). Smooth tail with tabby rings."""
        P = [np.array(p, float) for p in pts]
        ext = [P[0]] + P + [P[-1]]
        samples = []
        per = 4
        for i in range(1, len(ext) - 2):
            p0, p1, p2, p3 = ext[i - 1], ext[i], ext[i + 1], ext[i + 2]
            for k in range(per):
                t = k / per
                t2, t3 = t * t, t * t * t
                q = 0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t2
                           + (-p0 + 3 * p1 - 3 * p2 + p3) * t3)
                samples.append(q)
        samples.append(P[-1])
        for q in samples:
            x, y, z, r = q
            self.s.ell(layer, "clay", (x, y, z), (max(0.02, r), max(0.02, r), max(0.02, r)))
        for frac in rings:
            idx = min(len(samples) - 1, int(round(frac * (len(samples) - 1))))
            x, y, z, r = samples[idx]
            self.s.ell("stripe", "stripe", (x, y, z), (r + 0.014, r + 0.014, r + 0.014))


from .engine import rotm as _rotm  # noqa: E402
