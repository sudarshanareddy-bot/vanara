"""Human heads and hands from the sculpted body (MakeHuman, CC0): the true form in few planes,
then eyes, brows, lips, hair and beard laid on it as clean shapes."""
import os
import math, numpy as np
import body

LOOK = {
    "rama": {"male": 1, "strands": True, "face": {"head-oval": .35, "head-invertedtriangular": .35, "chin-prominent-incr": .75, "chin-bones-incr": 1.0, "chin-width-incr": .10, "l-cheek-bones-incr": .5, "r-cheek-bones-incr": .5, "l-cheek-volume-decr": .8, "r-cheek-volume-decr": .8,
             "eyebrows-trans-forward": .5, "nose-scale-horiz-decr": .35, "nose-hump-incr": .2, "mouth-angles-up": .35}, "brow": "calm", "lip": (.56, .27, .21)},
    "lakshmana": {"male": 1, "strands": True, "face": {"head-square": .35, "chin-prominent-incr": .6, "chin-bones-incr": .75, "chin-width-incr": .25, "l-cheek-bones-incr": .6, "r-cheek-bones-incr": .6, "l-cheek-volume-decr": .7, "r-cheek-volume-decr": .7,
                  "eyebrows-trans-down": .3, "eyebrows-trans-forward": .7, "nose-scale-horiz-decr": .3, "nose-hump-incr": .35}, "brow": "firm", "lip": (.70, .36, .28)},
    "ravana": {"male": 1, "face": {"head-square": .5, "chin-prominent-incr": .7, "chin-bones-incr": .9, "chin-width-incr": .5, "chin-height-incr": .3, "l-cheek-bones-incr": .9, "r-cheek-bones-incr": .9, "l-cheek-volume-decr": .8, "r-cheek-volume-decr": .8,
               "eyebrows-trans-down": .5, "eyebrows-trans-forward": 1.0, "eyebrows-angle-down": 1.0, "nose-hump-incr": .7, "mouth-angles-down": .8}, "brow": "fierce", "lip": (.42, .17, .13), "beard": "full"},
    "kumbhakarna": {"male": 1, "face": {"head-square": 1.0, "chin-prominent-incr": .8, "chin-bones-incr": 1.0, "chin-width-incr": 1.0, "l-cheek-bones-incr": .8, "r-cheek-bones-incr": .8,
                    "eyebrows-trans-down": .8, "eyebrows-trans-forward": 1.0, "eyebrows-angle-down": 1.0, "nose-hump-incr": .5, "mouth-angles-down": 1.0}, "brow": "fierce", "lip": (.42, .17, .13), "beard": "full"},
    "sita": {"male": 0, "face": {"head-oval": 1.0, "chin-width-decr": .65, "chin-prominent-incr": .15, "chin-height-decr": .2, "l-cheek-bones-incr": .15, "r-cheek-bones-incr": .15, "l-eye-scale-incr": .60, "r-eye-scale-incr": .60, "l-eye-height2-decr": .55, "r-eye-height2-decr": .55,
             "nose-scale-horiz-decr": .55, "nose-width1-decr": .4, "nose-width2-decr": .4, "nose-width3-decr": .5, "nose-point-up": .25, "mouth-upperlip-volume-incr": .3, "mouth-lowerlip-volume-incr": .35, "mouth-angles-up": .60, "mouth-scale-horiz-decr": .35},
             "brow": "soft", "lip": (.72, .27, .23)},
}
MALE = {"caucasian-male-young": .55, "asian-male-young": .25, "african-male-young": .2, "universal-male-young-maxmuscle-averageweight": 1.0}
FEMALE = {"caucasian-female-young": .80, "asian-female-young": .20, "universal-female-young-averagemuscle-averageweight": 1.0}
DARK = (.055, .035, .03)


def cast(P, T, qx, qy):
    """How far forward the surface reaches at (x, y)."""
    a, b, c = P[T[:, 0]], P[T[:, 1]], P[T[:, 2]]; d = (b[:, 1] - c[:, 1]) * (a[:, 0] - c[:, 0]) + (c[:, 0] - b[:, 0]) * (a[:, 1] - c[:, 1]); d = np.where(np.abs(d) < 1e-12, 1e9, d)
    u = ((b[:, 1] - c[:, 1]) * (qx - c[:, 0]) + (c[:, 0] - b[:, 0]) * (qy - c[:, 1])) / d; w = ((c[:, 1] - a[:, 1]) * (qx - c[:, 0]) + (a[:, 0] - c[:, 0]) * (qy - c[:, 1])) / d; t = 1 - u - w
    ok = (u >= -1e-4) & (w >= -1e-4) & (t >= -1e-4) & (np.abs(d) < 1e8)
    return (u * a[:, 2] + w * b[:, 2] + t * c[:, 2])[ok].max() if ok.any() else np.nan


def head(who, skin, hair, reduce, mark=None, lines=False, crown=False):
    """[[points, triangles, colours, metal]], with the eyes at height 0, in metres."""
    L = LOOK[who]; male = L["male"]
    v, faces, bones, W = body.load({**(MALE if male else FEMALE), **L["face"]})
    e = (bones["eye.L"][0] + bones["eye.L"][1]) / 2; v = v - [0, e[1], 0]; ex = e[0]; k = .0303 / ex if male else .0303 / ex * .97
    v = v * k; ex *= k
    if not male: j_ = np.clip((v[:, 1] + .02) / -.09, 0, 1) * (v[:, 2] > .0); v[:, 0] *= .93 * (1 - .27 * j_); ex *= .93  # a slender oval
    used = np.unique(np.concatenate([np.array(f) for f in faces])); isin = np.isin(np.arange(len(v)), used)
    hs = [f for f in faces if all(v[a][1] > -.134 and abs(v[a][0]) < .11 for a in f)]
    tri = np.array([t for f in hs for t in ([f[0], f[1], f[2]], [f[0], f[2], f[3]])[: len(f) - 2]])
    x, y, z = v.T; plane = {}
    # the hollow of the eye is filled: what you see there is laid on afterwards
    for s in (1, -1):
        inn = isin & (np.abs((x - s * ex) / .0128) ** 2 + np.abs((y + .000) / .0052) ** 2 < 1) & (z > .06)
        rim = isin & ~inn & (np.abs((x - s * ex) / .0185) ** 2 + np.abs((y + .000) / .0095) ** 2 < 1) & (z > .09)
        A = np.c_[x[rim], y[rim], np.ones(rim.sum())]; co, *_ = np.linalg.lstsq(A, z[rim], rcond=None); plane[s] = co; v[inn, 2] = np.c_[x[inn], y[inn], np.ones(inn.sum())] @ co - .0012
        deep = isin & (np.abs((x - s * ex) / .02) ** 2 + np.abs(y / .012) ** 2 < 1) & (z < .105 * k) & (z > .05); v[deep, 2] = np.c_[x[deep], y[deep], np.ones(deep.sum())] @ co - .0012
    x, y, z = v.T
    if not male:  # soft cheeks and brow: no folds but at the eyes, the nose and the lips
        nb = {}
        for f_ in hs:
            for a, b in zip(f_, f_[1:] + f_[:1]): nb.setdefault(a, []).append(b); nb.setdefault(b, []).append(a)
        fold = np.maximum.reduce([np.exp(-((np.abs(x) - ex) / .017) ** 4 - (y / .011) ** 4), np.exp(-(x / .014) ** 4 - ((y + .030) / .022) ** 4), np.exp(-(x / .021) ** 4 - ((y + .068) / .009) ** 4)])
        ids = np.array([i for i in nb if z[i] > .03 and abs(x[i]) < .066]); g_ = (.55 * (1 - fold[ids]))[:, None]
        for _ in range(14): v[ids] = v[ids] * (1 - g_) + g_ * np.array([v[nb[i]].mean(0) for i in ids])
        x, y, z = v.T
    if male:  # clean planes at the temple: no fold runs from the end of the brow
        nb = {}
        for f_ in hs:
            for a, b in zip(f_, f_[1:] + f_[:1]): nb.setdefault(a, []).append(b); nb.setdefault(b, []).append(a)
        ids = np.array([i for i in nb if (ex + .017 if y[i] > -.008 else ex + .002) < abs(x[i]) < .063 and -.034 < y[i] < .045 and z[i] > .015])
        for _ in range(16): v[ids] = v[ids] * .4 + .6 * np.array([v[nb[i]].mean(0) for i in ids])
        x, y, z = v.T
    if L.get("ape"): v = APE(v, L, ex, hs); x, y, z = v.T
    def seam():
        ys = np.linspace(-.085, -.045, 81)
        zz = np.array([cast(v, tri, .002, q) for q in ys])
        mid = [i for i in range(3, 78) if zz[i] < zz[i - 3] - .0004 and zz[i] < zz[i + 3] - .0004]
        if L.get("ape"): mid = [min(mid, key=lambda i: abs(ys[i] + .0685))] if any(ys[i] < -.056 for i in mid) else []  # not the fold under a vanara's nose
        return ys[mid[len(mid) // 2]] if mid else -.066 if not L.get("ape") else -.0685
    if not male:  # a flat, smooth profile from nose to chin: the mouth sits back, the chin is small and fine
        mid_ = isin & (np.abs(x) < .004); ax_ = np.abs(x); pz = lambda yy: z[mid_ & (np.abs(y - yy) < .004)].max()
        a_, c_ = -.047, -.098; za, zc = pz(a_) - .0045, pz(c_) - .0010
        if os.environ.get("PROFILE"): print([(round(q, 3), round(float(pz(q)), 4)) for q in np.arange(-.115, .05, .006) if (mid_ & (np.abs(y - q) < .004)).any()])
        tip = np.clip((y + .044) / .012, 0, 1) * np.clip((.004 - y) / .03, 0, 1) * (ax_ < .022); v[:, 2] -= .30 * np.maximum(z - pz(.005), 0) * tip; v[:, 0] *= 1 - .10 * tip * (z > pz(.005) - .012)  # a small nose
        flat_ = za + (zc - za) * np.clip((a_ - y) / (a_ - c_), 0, 1) - 32 * x ** 2 * .35
        w_ = np.clip((-.041 - y) / .008, 0, 1) * np.clip((y + .108) / .012, 0, 1) * np.exp(-(ax_ / .040) ** 4) * (z > .05)
        over_ = np.maximum(z - flat_, 0); v[:, 2] -= .86 * over_ * w_
        x, y, z = v.T; ym = seam()
        ids = np.array([i for i in nb if abs(x[i]) < .025 and abs(y[i] - ym) < .013 and z[i] > .05])  # the sculpt's own lips are filled in; clean ones are laid on
        rim = isin & (ax_ < .036) & (np.abs(y - ym) < .020) & (z > .05) & ((ax_ > .024) | (np.abs(y - ym) > .012)); form = lambda a, b: np.stack([np.ones_like(a), a ** 2, b, b ** 2], -1)
        for i in np.where(rim)[0]: rim[i] = z[i] > cast(v, tri, x[i], y[i]) - .0015  # the outer skin alone
        lips, *_ = np.linalg.lstsq(form(x[rim], y[rim] - ym), z[rim], rcond=None); lips[0] -= .0040; v[ids, 2] = form(x[ids], y[ids] - ym) @ lips
        ids = np.array([i for i in nb if abs(x[i]) < .038 and abs(y[i] - ym - .001) < .024 and z[i] > .08 and y[i] < -.047])
        for _ in range(5): v[ids] = v[ids] * .5 + .5 * np.array([v[nb[i]].mean(0) for i in ids])
        x, y, z = v.T
    nose = z[isin & (np.abs(x) < .004) & (y < -.02) & (y > -.06)].max()
    keep = np.clip(1.0 * np.exp(-((y + .062) / .016) ** 2 - (x / .030) ** 2) + np.exp(-((np.abs(x) - ex) / .018) ** 2 - ((y - .004) / .014) ** 2) + 1.0 * np.exp(-(x / .020) ** 2 - ((y + .035) / .022) ** 2), 0, 1) * (z > .05) * .75
    ear = isin & (np.abs(x) > .068) & (z < .055) & (z > -.02) & (y > -.06) & (y < .03)
    out = []
    P, T = reduce(v, hs, 760 if male else 1300, keep=keep)
    M_ = P[T].mean(1); hollow = np.exp(-((np.abs(M_[:, 0]) - ex) / .019) ** 4 - ((M_[:, 1] - .003) / .012) ** 4) * (M_[:, 2] > .05)  # the socket lies in shadow
    out.append([P, T, [tuple(np.array(skin) * (1 - (.24 if male else .12) * h)) for h in hollow], 0])
    if L.get("ape"): out[-1][2] = [tuple(c * (1 - .20 * h)) for c, h in zip(TINT(M_, L, skin), hollow)]
    F = P, T
    zf = lambda px, py, up=.0016: np.array([px, py, np.nanmax([cast(P, T, px, py), cast(v, tri, px, py)]) + up])
    if male and L.get("ball_"):  # the muzzle itself: one clean half ball of large planes, laid over the sculpt's own lips and chin
        n_ = 14; pts, own_ = [], np.array(L["ape"]["muzzle"]); edge_ = np.array(L["ape"]["mask"])
        for r_, up_ in ((1.02, .0002), (.86, .0030), (.60, .0030), (.28, .0030)):
            for h_ in (np.arange(n_) + .5 * (len(pts) // n_ % 2)) * 2 * math.pi / n_:
                px, py = .0405 * r_ * math.sin(h_), -.0645 + .0325 * r_ * math.cos(h_); zz = np.nanmax([cast(P, T, px, py), cast(v, tri, px, py)]) if r_ > .9 else -1; pts.append([px, py, max(zz, L["ball_"](px, py) if r_ < .9 else -1) + up_])
        pts.append([0, -.0645, L["ball_"](0, -.0645) + .0030]); Q, T_, cs = np.array(pts), [], []
        for k_ in range(3):
            for i in range(n_):
                a, b, c, d = k_ * n_ + i, k_ * n_ + (i + 1) % n_, (k_ + 1) * n_ + i, (k_ + 1) * n_ + (i + 1) % n_
                T_ += [[a, c, b], [b, c, d]] if k_ % 2 == 0 else [[a, c, d], [a, d, b]]; cs += [edge_ * .45 + own_ * .55 if k_ == 0 else own_ * (1 if (i + k_) % 2 else .97)] * 2
        for i in range(n_): T_.append([3 * n_ + i, 4 * n_, 3 * n_ + (i + 1) % n_]); cs.append(own_)
        T_ = [t if np.cross(Q[t[1]] - Q[t[0]], Q[t[2]] - Q[t[0]])[2] > 0 else [t[0], t[2], t[1]] for t in T_]; out.append([Q, np.array(T_), [tuple(c) for c in cs], 0]); BQ, BT = Q, np.array(T_); under_ = (P[:, 0] / .0405) ** 2 + ((P[:, 1] + .0645) / .0325) ** 2 < .92; P[under_ & (P[:, 2] > .055), 2] -= .012
        zf0 = zf; zf = lambda px, py, up=.0016: np.array([px, py, np.nanmax([cast(BQ, BT, px, py), zf0(px, py, 0)[2]]) + up])
    def strip(top, low, col, up=.0016, metal=0, on=None):  # a shape between two lines of the same number of points
        n = len(top); Q = [zf(a, b, up) if on is None else np.array([a, b, on @ [a, b, 1] + up + (0 if male else .0020)]) for a, b in list(top) + list(low)]; T_ = []
        for i in range(n - 1): T_ += [[i, n + i, n + i + 1], [i, n + i + 1, i + 1]]
        Q = np.array(Q); T_ = [t if np.cross(Q[t[1]] - Q[t[0]], Q[t[2]] - Q[t[0]])[2] > 0 else [t[0], t[2], t[1]] for t in T_]
        T_ = [t for t in T_ if np.linalg.norm(np.cross(Q[t[1]] - Q[t[0]], Q[t[2]] - Q[t[0]])) > 1e-9]
        out.append([Q, np.array(T_), [col] * len(T_), metal])
    big = 1.0 if male else 1.16
    for s in (1, -1):
        X = lambda l: [(s * (ex + a * big), b * big) for a, b in l]
        # as in the pictures Reddy shared: no whites; a shadowed lid and one dark line where the lashes meet
        lid = [(-.0145, .0010), (-.0085, .0046), (-.001, .0060), (.007, .0050), (.0150, .0018)]
        low = {"fierce": [(-.0145, -.0040), (-.0085, -.0030), (-.001, -.0012), (.007, .0004), (.0150, .0014)],
               "soft": [(-.0140, -.0004), (-.0085, -.0030), (-.001, -.0044), (.007, -.0036), (.0148, .0002)]}.get(L["brow"], [(-.0145, -.0014), (-.0085, -.0008), (-.001, -.0002), (.007, 0), (.0150, .0004)])
        if L.get("iris"): lid = [(a * 1.15, b * 2.0) for a, b in lid]; low = [(a * 1.15, b - .0014) for a, b in low]  # the vanaras look out openly from under the ridge
        thick = [.0012, .0032, .0042, .0036, .0010] if male else [.0005, .0014, .0020, .0022, .0010]
        strip(X(lid), X(low), tuple(np.array(L["ape"]["mask"] if L.get("ape") else skin) * (.74 if male else .84)), .0024, on=plane[s])
        strip(X([(a, b + t * .6) for (a, b), t in zip(low, thick)]), X([(a, b - t * .4) for (a, b), t in zip(low, thick)]), DARK, .0036, on=plane[s])
        if L["brow"] in ("calm", "firm", "soft", "stern"):  # the eye under its lowered lid: warm shade, and the dark of the iris looking out
            cut_ = {"calm": .46, "firm": .52, "stern": .46, "soft": .40}[L["brow"]] * (.62 if L.get("iris") else 1); mid_ = [(a, b0 * (1 - cut_) + b1 * cut_ + (.0006 if male else .0010)) for (a, b1), (_, b0) in zip(lid, low)]
            strip(X(mid_[1:4]), X(low[1:4]), tuple(np.array(L["ape"]["mask"] if L.get("ape") else skin) * .44), .0038, on=plane[s])
            iris = [(a, np.interp(a, [p_[0] for p_ in mid_], [p_[1] for p_ in mid_]) + .0004) for a in ((-.0064, -.001, .0044) if L.get("iris") else (-.0052, -.001, .0032))]; strip(X(iris), X([(a, np.interp(a, [p_[0] for p_ in low], [p_[1] for p_ in low])) for a, _ in iris]), L.get("iris", (.075, .042, .032)), .0044, on=plane[s])
            if L.get("iris"): pu = [(a, np.interp(a, [p_[0] for p_ in mid_], [p_[1] for p_ in mid_])) for a in (-.0028, -.001, .0008)]; strip(X(pu), X([(a, np.interp(a, [p_[0] for p_ in low], [p_[1] for p_ in low]) + .0010) for a, _ in pu]), DARK, .0050, on=plane[s])
            strip(X([(a, b + t * .5) for (a, b), t in zip(mid_, thick)]), X([(a, b - t * .4) for (a, b), t in zip(mid_, thick)]), DARK, .0046, on=plane[s])
        if L.get("face_paint") or L.get("eye"): PAINT(L.get("face_paint"), strip, ex, seam(), skin, L.get("eye"), lid, X, s, plane[s])
        b_ = {"calm": ([(-.021, .0135), (-.009, .0180), (.004, .0205), (.016, .0175), (.0255, .0100)], .0062), "stern": ([(-.0235, .0088), (-.010, .0138), (.004, .0192), (.016, .0205), (.0275, .0160)], .0098), "firm": ([(-.022, .0125), (-.009, .0175), (.004, .0205), (.016, .0180), (.0260, .0105)], .0072),
              "fierce": ([(-.0225, .0105), (-.010, .0165), (.004, .0235), (.016, .0275), (.0275, .0245)], .0095), "soft": ([(-.017, .0150), (-.007, .0195), (.004, .0215), (.014, .0190), (.0230, .0120)], .0030)}[L["brow"]]
        strip([(s * (ex + a), b) for a, b in b_[0]], [(s * (ex + a), b - b_[1] * (.8 if i == 0 else 1 if i < 3 else .55 if i == 3 else .05)) for i, (a, b) in enumerate(b_[0])], L.get("browcol", DARK), .0085 if L["brow"] == "fierce" else .0046 if L.get("ape") else .0040)
    # the lips, found on the sculpt itself: the line between them is where the surface falls back
    if male: ym = seam() if not (L.get("ape") and not L["ape"].get("bear")) else -.0705
    w_ = (.0235 if not (L.get("ape") and not L["ape"].get("bear")) else .0300) if male else .0160; u_, d_ = (.0062, .0085) if male else (.0046, .0062); c_ = .0022 if L["brow"] == "soft" else .0012 if L["brow"] == "calm" else -.0010 if L["brow"] == "fierce" else 0
    tx = list(np.linspace(-1, 1, 17)) if not male else [-1, -.62, -.25, 0, .25, .62, 1]; bow = lambda *h_: np.interp(tx, [-1, -.62, -.25, 0, .25, .62, 1], h_); mline = [(a * w_, ym + (c_ if abs(a) == 1 else 0) + (.0014 * a * a if male and L.get("ape") and not L["ape"].get("bear") else 0)) for a in tx]  # round the ball of a vanara's muzzle
    lip = np.array(L["lip"]) * (.55 if male else 1) + np.array(L["ape"]["muzzle"] if L.get("ape") else skin) * (.40 if male else 0)
    U = lambda k_: [(a * w_, q[1] + u_ * h_ * k_) for a, q, h_ in zip(tx, mline, bow(0, .62, 1.0, .82, 1.0, .62, 0))]; D_ = lambda k_: [(a * w_, q[1] - d_ * h_ * k_) for a, q, h_ in zip(tx, mline, bow(0, .62, .95, 1.0, .95, .62, 0))]
    if not male:  # her lips bridge the fold between them
        z0 = zf; zf = lambda px, py, up=.0016: np.array([px, py, form(np.array(px), np.array(py - ym)) @ lips + up - .0006])
    lift = .0030 if male else .0012; rows = (1, 0) if male else (1, .66, .33, 0)
    for a, b in zip(rows, rows[1:]): strip(U(a), U(b), tuple(lip * .86), lift); strip(D_(b), D_(a), tuple(lip), lift)
    strip([(a, b + .0008) for a, b in mline], [(a, b - .0008) for a, b in mline], tuple(lip * .35), .0040 if male else .0020)
    if not male: zf = z0
    if mark and male: strip([(-.0032, .046), (0, .050), (.0032, .046)], [(-.0036, .014), (0, .010), (.0036, .014)], mark, .0030)
    elif mark: strip([(-.0034, .0205), (0, .0240), (.0034, .0205)], [(-.0034, .0195), (0, .0160), (.0034, .0195)], mark, .0030)
    if lines:
        for q in (.030, .039, .048): strip([(a_ * .030, q + .0045 - abs(a_) * .002) for a_ in (-1, -.5, 0, .5, 1)], [(a_ * .030, q - abs(a_) * .002) for a_ in (-1, -.5, 0, .5, 1)], (.92, .90, .85), .0036)
    # --- hair and beard: the sculpt's own surface, lifted, in few planes
    nm = np.zeros_like(v); c = np.cross(v[tri[:, 1]] - v[tri[:, 0]], v[tri[:, 2]] - v[tri[:, 0]])
    for q in range(3): np.add.at(nm, tri[:, q], c)
    nm /= np.maximum(np.linalg.norm(nm, axis=1, keepdims=True), 1e-9)
    hair2 = tuple(np.array(hair) * .72)
    def shell(sel, grow, n, thick=True, mix=2):
        fs = [f for f in hs if all(sel[a] for a in f)]; g_ = grow if np.ndim(grow) else np.full(len(v), grow); p = v + nm * g_[:, None]
        Q, T_ = reduce(p, fs, n, edge=8); cs = [hair if i % mix else hair2 for i in range(len(T_))]
        out.append([Q, T_, cs, 0])
    top = .062 if male else .056; ax = np.abs(x)
    line = np.where(z > .055, top - .010 * np.clip((ax - .030) / .025, 0, 1) - .046 * np.clip((ax - .054) / .010, 0, 1), np.where(z > .012, .012 - .030 * (z < .040), -.022))  # short at the nape, so that no lock stands off the neck
    if not male: line = np.where(z > .055, top + .012 * np.clip(1 - ax / .010, 0, 1) - .040 * np.clip((ax - .006) / .046, 0, 1) - .022 * np.clip((ax - .050) / .02, 0, 1), np.where(z > .012, -.004, -.050))
    cap = isin & (y > line) & ~(ear & (y < .024))
    if male and L.get("strands"): shell(cap, .0055 + .002 * np.clip((y - line) / .03, 0, 1), 210)  # the hair itself is laid on in strands: heroes.py
    else: shell(cap, .003 if crown else .007 + .010 * np.clip((y - .03) / .06, 0, 1) * (1 if male else .8) + .004 * (z < 0) * (y > .01), 210)
    if not male:
        strip([(-.0016, .092), (.0016, .092)], [(-.0014, .062), (.0014, .062)], (.70, .10, .08), .0125)
        strip([(-.0012, .066), (0, .066), (.0012, .066)], [(-.0012, .046), (0, .046), (.0012, .046)], (.87, .56, .12), .0040, 1)
        strip([(-.0062, .040), (0, .047), (.0062, .040)], [(-.0050, .036), (0, .030), (.0050, .036)], (.87, .56, .12), .0050, 1)
    if L.get("ape") and not L["ape"].get("bare"):  # fur on the cheeks, and a full short beard where he wears one
        q_ = np.abs(x); fr_ = isin & (y < line + .006) & (y > -.118) & (z > -.03) & ~ear & ((q_ / .056) ** 2 + ((y + .026) / .072) ** 2 > 1) & ((y < .004) | (q_ > .056)) & ((q_ / .042) ** 2 + ((y + (.060 if L["ape"].get("bear") else .066)) / (.034 if L["ape"].get("bear") else .037)) ** 2 > 1)
        shell(fr_, .004 + .008 * np.clip((-.02 - y) / .08, 0, 1), 130)
    elif L.get("beard"):
        jaw = isin & (z > .008) & (y < -.020 - .030 * np.clip((z - .045) / .05, 0, 1) - .012 * np.clip((z - .10) / .02, 0, 1)) & (y > -.122) & (z > .022) & ~ear
        lipz = (ax < .029) & (np.abs(y - ym + .001) < .0125) & (z > .09); nosez = (ax < .021) & (y > -.052) & (z > .09); cheek = (ax < .052) & (y > ym + .020 - .35 * np.clip(ax - .02, 0, 1)) & (z > .07)
        shell(jaw & ~lipz & ~nosez & ~cheek, .004 + .016 * np.clip((-.080 - y) / .03, 0, 1) * np.clip((z - .05) / .04, 0, 1), 150)
        for s in () if who.startswith("r_") else (1, -1):  # a great moustache, heavy, turning down into the beard
            a = [(0, ym + .0165), (.012, ym + .0185), (.026, ym + .0125), (.040, ym + .0015), (.052, ym - .0060)]; b = [(0, ym + .0075), (.012, ym + .0050), (.026, ym - .0050), (.040, ym - .0145), (.052, ym - .0110)]
            strip([(s * q, r) for q, r in a], [(s * q, r) for q, r in b], hair2, .0095)
    LAST.update(nose=nose, ym=ym, ex=ex)
    return out, dict(nose=nose, ym=ym, ex=ex)


LAST = {}
APE = TINT = None  # set by angada.py: heroes.py
PAINT = None  # set by angada.py: rakshasa.face
GRIPS = {"grip": ((1.45, 1.55, .95), (.85, .60, .85)), "open": ((.22, .34, .22), (.15, .15, .15)), "flat": ((-.02, .10, .08), (-.15, .05, .05))}

def hand(kind, v, faces, bones, wm, names, reduce, sel):
    """The sculpted left hand, its real joints bent: points with the wrist at 0, x across towards the thumb, y out of the back, z along."""
    ids = {n: i for i, n in enumerate(names)}; J = lambda n: bones[n + ".L"][0]
    W0 = J("wrist"); f = J("finger3-1") - W0; ln = np.linalg.norm(f); f = f / ln; t = J("finger2-1") - J("finger5-1"); t -= f * (t @ f); t /= np.linalg.norm(t); b = np.cross(f, t)
    nrm = np.array([v[q[2]] - v[q[0]] for q in faces[:1]])  # noqa: the back is the side the finger nails are on
    if b[1] < 0: b = -b
    curls, thumb = GRIPS[kind]; M = {}
    def rot(ax, a):
        ax = ax / np.linalg.norm(ax); K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]]); return np.eye(3) + math.sin(a) * K + (1 - math.cos(a)) * K @ K
    for q in range(1, 6):
        A, d = np.eye(3), np.zeros(3)
        for j in range(1, 4):
            h = J(f"finger{q}-{j}"); along = bones[f"finger{q}-{j}.L"][1] - h
            if q > 1: ax = np.cross(b, along); ax = ax if np.cross(ax, along) @ b < 0 else -ax; R = rot(ax, curls[j - 1] * (1 + .05 * (q - 3)))
            elif kind == "grip": to = -b * 1.0 + f * .25 - t * (.35 if j == 1 else 1.1); ax = np.cross(along, to); R = rot(ax, thumb[j - 1])
            else: to = f if kind == "open" else t; ax = np.cross(along, to); R = rot(ax, abs(thumb[j - 1]))
            p = A @ h + d; A = A @ R; d = p - A @ h; M[f"finger{q}-{j}.L"] = (A.copy(), d.copy())
    loop = []  # the middle of what the fist closes on: inside the ring of the two middle fingers
    for q in (3, 4):
        for j in range(1, 4): A, d = M[f"finger{q}-{j}.L"]; loop.append(A @ J(f"finger{q}-{j}") + d)
        loop.append(A @ bones[f"finger{q}-3.L"][1] + d)
    hand.loop = (np.mean(loop, 0) - W0) @ np.array([t, b, f]).T
    fs = [q for q in faces if all(sel[a] for a in q)]; P = v.copy(); u = np.unique(np.concatenate([np.array(q) for q in fs])); w = wm[u]; rest = np.ones(len(u)); Q = np.zeros((len(u), 3))
    for n, (A, d) in M.items(): Q += w[:, ids[n], None] * (v[u] @ A.T + d); rest -= w[:, ids[n]]
    P[u] = Q + rest[:, None] * v[u]; D, T = reduce(P, fs, 560)
    if np.linalg.det(np.array([t, b, f])) < 0: T = T[:, ::-1]
    return (D - W0) @ np.array([t, b, f]).T, T, ln


FINGERS = {1: "thumb", 2: "f_index", 3: "f_middle", 4: "f_ring", 5: "f_pinky"}

def fingers(v, faces, bones, wm, names, reduce, sel, paw=1.0):
    """The left hand with every finger straight as on the game's skeleton, ready to be bent by its joints.
    Gives a function of the skeleton's directions (in the hand's own frame: towards the thumb, out of the back, along)
    -> points, triangles, joints [(name, place)], weights per point {name or None: w}, bends {kind: {name: (axis, angle)}}, middle of the grip."""
    ids = {n: i for i, n in enumerate(names)}; J = lambda n: bones[n + ".L"][0]
    W0 = J("wrist"); f = J("finger3-1") - W0; f = f / np.linalg.norm(f); t = J("finger2-1") - J("finger5-1"); t -= f * (t @ f); t /= np.linalg.norm(t); b = np.cross(f, t)
    if b[1] < 0: b = -b
    R = np.array([t, b, f]); X = np.array([0, 1.0, 0]); Zf = np.array([0, 0, 1.0]); Xt = np.array([1.0, 0, 0]); into = lambda p: (np.asarray(p) - W0) @ R.T
    fs = [q for q in faces if all(sel[a] for a in q)]; u = np.unique(np.concatenate([np.array(q) for q in fs])); P = into(v); jt = {(q, j): into(J(f"finger{q}-{j}")) for q in range(1, 6) for j in (1, 2, 3)}; tip = {q: into(bones[f"finger{q}-3.L"][1]) for q in range(1, 6)}
    def rot(ax, a):
        ax = ax / np.linalg.norm(ax); K = np.array([[0, -ax[2], ax[1]], [ax[2], 0, -ax[0]], [-ax[1], ax[0], 0]]); return np.eye(3) + math.sin(a) * K + (1 - math.cos(a)) * K @ K
    def between(a, b_):
        a, b_ = a / np.linalg.norm(a), b_ / np.linalg.norm(b_); c = np.cross(a, b_); n = np.linalg.norm(c); return np.eye(3) if n < 1e-7 else rot(c, math.atan2(n, a @ b_))
    def on(dirs):
        M, at = {}, {}
        for q in range(1, 6):
            h = jt[q, 1]
            for j in range(1, 4):
                nxt = jt[q, j + 1] if j < 3 else tip[q]; al = nxt - jt[q, j]; A = between(al, dirs[q, j]); M[f"finger{q}-{j}.L"] = (A, h - A @ jt[q, j]); at[q, j] = h; h = h + A @ al
            at[q, 4] = h
        w = wm[u]; rest = np.ones(len(u)); Q = np.zeros((len(u), 3))
        for n, (A, d) in M.items(): Q += w[:, ids[n], None] * (P[u] @ A.T + d); rest -= w[:, ids[n]]
        S = P.copy(); S[u] = Q + rest[:, None] * P[u]; D, T = reduce(S, fs, 640); T = T if np.linalg.det(R) > 0 else T[:, ::-1]
        near = u[np.array([np.argmin(((S[u] - p) ** 2).sum(1)) for p in D])]; W = [{(q, j): float(wm[i, ids[f"finger{q}-{j}.L"]]) for q in range(1, 6) for j in (1, 2, 3) if wm[i, ids[f"finger{q}-{j}.L"]] > .01} for i in near]
        bends = {}
        for kind, (curls, thumb) in GRIPS.items():
            bends[kind] = {}
            for q in range(1, 6):
                for j in range(1, 4):
                    al = at[q, j + 1] - at[q, j]; al = al / np.linalg.norm(al)
                    if q > 1: ax = np.cross(X, al); ax = ax if np.cross(ax, al) @ X < 0 else -ax; a = curls[j - 1] * (1 + .05 * (q - 3))
                    elif kind == "grip": ax = np.cross(al, -X * 1.0 + Zf * .25 - Xt * (.35 if j == 1 else 1.1)); a = thumb[j - 1]
                    else: ax = np.cross(al, Zf if kind == "open" else Xt); a = abs(thumb[j - 1]) * .5
                    bends[kind][q, j] = (ax / np.linalg.norm(ax), a)
        A = np.eye(3)  # the thumb of a fist comes round the front and lies across the fingers
        for j, want in ((1, (.42, -.62, .66)), (2, (-.38, -.62, .68)), (3, (-.86, -.36, .36))):
            al = at[1, j + 1] - at[1, j]; al = al / np.linalg.norm(al); w_ = A.T @ (np.array(want) / np.linalg.norm(want)); ax = np.cross(al, w_); an = math.atan2(np.linalg.norm(ax), al @ w_); ax = ax / np.linalg.norm(ax); bends["grip"][1, j] = (ax, an); A = A @ rot(ax, an)
        ring = []
        for q in (3, 4):  # the closed fist: where its two middle fingers run
            A, d = np.eye(3), np.zeros(3)
            for j in range(1, 4): p = A @ at[q, j] + d; ring.append(p); A = A @ rot(*bends["grip"][q, j]); d = p - A @ at[q, j]
            ring.append(A @ at[q, 4] + d)
        return D, T, at, W, bends, np.mean(ring, 0)
    return on
