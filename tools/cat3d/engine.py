"""Tiny software ray tracer for the 3D clay cat sprites.

Orthographic camera looking down -Z. Every sprite layer is rendered into its
own transparent canvas, so the app can tint the fur and stack the layers.
"""
import math
import numpy as np

SPAN = 2.5


def V(*a):
    return np.array(a, dtype=np.float64)


def norm(v):
    v = np.asarray(v, float)
    n = np.linalg.norm(v)
    return v / (n if n > 1e-12 else 1.0)


def rotm(rx=0.0, ry=0.0, rz=0.0):
    rx, ry, rz = map(math.radians, (rx, ry, rz))
    cx, sx = math.cos(rx), math.sin(rx)
    cy, sy = math.cos(ry), math.sin(ry)
    cz, sz = math.cos(rz), math.sin(rz)
    Rx = np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
    Ry = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])
    Rz = np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
    return Rz @ Ry @ Rx


L1 = norm(V(-0.45, 0.80, 0.62))
L2 = norm(V(0.78, 0.10, 0.55))
L3 = norm(V(0.50, 0.55, -0.68))
LH = norm(L1 + V(0, 0, 1))


def _wrap(x):
    return np.clip((x + 0.38) / 1.38, 0.0, 1.0)


def shade_rgb(n, p, mat, k=1.0):
    nd1 = n @ L1
    nd2 = n @ L2
    nd3 = n @ L3
    ndh = n @ LH
    rim = np.power(np.clip(1.0 - n[..., 2], 0.0, 1.0), 2.2) * np.clip(nd3 + 0.55, 0.0, 1.0)
    em = mat.get("emissive", 0.0)
    fur = mat.get("fur", False)
    nz = 1.0
    if fur:
        nz = 1.0 + 0.055 * np.sin(p[..., 0] * 43.0 + p[..., 1] * 57.0) * np.sin(
            p[..., 1] * 61.0 - p[..., 2] * 47.0 + p[..., 0] * 31.0
        )
    if mat.get("gray"):
        light = 0.50 + 0.58 * _wrap(nd1) * nz + 0.17 * _wrap(nd2) * nz + 0.26 * rim
        light = np.clip(light * k, 0.0, 1.0)
        return np.repeat(light[..., None], 3, axis=-1)
    diff = (0.64 * _wrap(nd1) + 0.22 * _wrap(nd2)) * nz
    amb = 0.40 + 0.12 * (0.5 + 0.5 * n[..., 1])
    light = (amb + diff) * k * (1.0 - 0.55 * em) + rim * 0.34 * mat.get("rim", 1.0) * k * (1.0 - 0.55 * em)
    col = np.array(mat["color"], float)
    rgb = col[None, None, :] * light[..., None] + em * col[None, None, :]
    spec = mat.get("spec", 0.0)
    if spec > 0:
        rgb = rgb + spec * np.power(np.clip(ndh, 0.0, 1.0), 32.0)[..., None]
    return np.clip(rgb, 0.0, 1.0)


def _hit_ell(pr, X, Y, P, D):
    c, r, R = pr["c"], pr["r"], pr["R"]
    rel = np.stack([X - c[0], Y + P[1] - c[1], np.full(X.shape, P[2] - c[2])], -1)
    ol = rel @ R
    d = R.T @ D
    inv = 1.0 / r
    oo = ol * inv
    dd = d * inv
    a = float(dd @ dd)
    b = 2.0 * (oo @ dd)
    c0 = (oo * oo).sum(-1) - 1.0
    disc = b * b - 4.0 * a * c0
    valid = disc > 0.0
    sq = np.sqrt(np.where(valid, disc, 0.0))
    t = (-b - sq) / (2.0 * a)
    pl = ol + t[..., None] * d
    nl = pl * (inv * inv)
    n = nl @ R.T
    n = n / np.linalg.norm(n, axis=-1, keepdims=True)
    return np.where(valid, t, np.inf), n


def _hit_box(pr, X, Y, P, D):
    c, h, R = pr["c"], pr["half"], pr["R"]
    rel = np.stack([X - c[0], Y + P[1] - c[1], np.full(X.shape, P[2] - c[2])], -1)
    ol = rel @ R
    d = R.T @ D
    invd = 1.0 / np.where(np.abs(d) < 1e-9, 1e-9, d)
    t1 = (-h - ol) * invd
    t2 = (h - ol) * invd
    tmin = np.minimum(t1, t2)
    tmax = np.maximum(t1, t2)
    tn = tmin.max(-1)
    tf = tmax.min(-1)
    valid = (tf >= np.maximum(tn, 0.0)) & (tn > 1e-6)
    axis = tmin.argmax(-1)
    sgn = np.where(d >= 0.0, -1.0, 1.0)
    nloc = np.zeros(ol.shape)
    ii, jj = np.indices(axis.shape)
    nloc[ii, jj, axis] = sgn[axis]
    n = nloc @ R.T
    return np.where(valid, tn, np.inf), n


class Scene:
    def __init__(self):
        self.layers = {}

    def ell(self, layer, mat, c, r, rot=(0, 0, 0), R=None, shade=1.0):
        Rm = R if R is not None else rotm(*rot)
        self.layers.setdefault(layer, []).append(
            dict(kind="ell", c=np.asarray(c, float), r=np.asarray(r, float), R=Rm, mat=mat, shade=shade)
        )

    def box(self, layer, mat, c, half, rot=(0, 0, 0), R=None, shade=1.0):
        Rm = R if R is not None else rotm(*rot)
        self.layers.setdefault(layer, []).append(
            dict(kind="box", c=np.asarray(c, float), half=np.asarray(half, float), R=Rm, mat=mat, shade=shade)
        )


def render_layer(prims, mats, N, span=SPAN, z0=4.0, tilt=0.0):
    """Returns premultiplied rgb (float N,N,3) and alpha (N,N).

    `tilt` (degrees) looks slightly down so horizontal surfaces (floors) show.
    """
    xs = (np.arange(N) + 0.5) / N * span - span / 2.0
    ys = span / 2.0 - (np.arange(N) + 0.5) / N * span
    X, Y = np.meshgrid(xs, ys)
    st = math.sin(math.radians(tilt))
    ct = math.cos(math.radians(tilt))
    D = np.array([0.0, -st, -ct])
    P = (0.0, z0 * st, z0 * ct)
    rgb = np.zeros((N, N, 3))
    alpha = np.zeros((N, N))
    depth = np.full((N, N), np.inf)
    opaque = [p for p in prims if mats[p["mat"]].get("alpha", 1.0) >= 0.999]
    clear = [p for p in prims if mats[p["mat"]].get("alpha", 1.0) < 0.999]
    for pr in opaque:
        if pr["kind"] == "ell":
            t, n = _hit_ell(pr, X, Y, P, D)
        else:
            t, n = _hit_box(pr, X, Y, P, D)
        hit = np.isfinite(t) & (t > 0.0) & (t < depth)
        if not hit.any():
            continue
        depth = np.where(hit, t, depth)
        py = Y[hit] + z0 * st + t[hit] * D[1]
        pz = z0 * ct + t[hit] * D[2]
        pts = np.stack([X[hit], py, pz], -1)
        col = shade_rgb(n[hit], pts, mats[pr["mat"]], pr["shade"])
        rgb[hit] = col
        alpha[hit] = 1.0
    for pr in sorted(clear, key=lambda p: p["c"][2]):
        if pr["kind"] == "ell":
            t, n = _hit_ell(pr, X, Y, P, D)
        else:
            t, n = _hit_box(pr, X, Y, P, D)
        a = mats[pr["mat"]].get("alpha", 1.0)
        hit = np.isfinite(t) & (t > 0.0) & (t < depth)
        if not hit.any():
            continue
        py = Y[hit] + z0 * st + t[hit] * D[1]
        pz = z0 * ct + t[hit] * D[2]
        pts = np.stack([X[hit], py, pz], -1)
        col = shade_rgb(n[hit], pts, mats[pr["mat"]], pr["shade"])
        rgb[hit] = a * col + (1.0 - a) * rgb[hit]
        alpha[hit] = a + (1.0 - a) * alpha[hit]
        depth = np.where(hit, t, depth)
    return rgb, alpha


def downsample(img, ss):
    if ss <= 1:
        return img
    h, w = img.shape[0] // ss, img.shape[1] // ss
    if img.ndim == 2:
        return img[: h * ss, : w * ss].reshape(h, ss, w, ss).mean(axis=(1, 3))
    return img[: h * ss, : w * ss].reshape(h, ss, w, ss, img.shape[2]).mean(axis=(1, 3))
