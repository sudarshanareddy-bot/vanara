"""Paints a rakshasa's skin, one texel at a time, from where that texel sits on
his body, how deep it lies and how the skin bulges there."""
import numpy as np


class Noise:
    def __init__(self, seed):
        self.g = np.random.default_rng(seed).random((64, 64, 64)).astype(np.float32)

    def __call__(self, p, scale):
        q = p * scale
        i = np.floor(q).astype(np.int32)
        f = (q - i).astype(np.float32)
        f = f * f * (3 - 2 * f)
        i &= 63
        j = (i + 1) & 63
        g = self.g
        a = g[i[:, 0], i[:, 1], i[:, 2]] * (1 - f[:, 0]) + g[j[:, 0], i[:, 1], i[:, 2]] * f[:, 0]
        b = g[i[:, 0], j[:, 1], i[:, 2]] * (1 - f[:, 0]) + g[j[:, 0], j[:, 1], i[:, 2]] * f[:, 0]
        c = g[i[:, 0], i[:, 1], j[:, 2]] * (1 - f[:, 0]) + g[j[:, 0], i[:, 1], j[:, 2]] * f[:, 0]
        d = g[i[:, 0], j[:, 1], j[:, 2]] * (1 - f[:, 0]) + g[j[:, 0], j[:, 1], j[:, 2]] * f[:, 0]
        return (a * (1 - f[:, 1]) + b * f[:, 1]) * (1 - f[:, 2]) + (c * (1 - f[:, 1]) + d * f[:, 1]) * f[:, 2]

    def fbm(self, p, scale, octaves=4):
        s, a, t = 0.0, 1.0, 0.0
        for k in range(octaves):
            s = s + a * self(p + k * 7.3, scale * 2 ** k)
            t += a
            a *= 0.5
        return s / t

    def veins(self, p, scale, thin=0.05):
        """Thin branching lines, 1 on the line."""
        q = p + 0.05 * np.stack([self(p + 3, 14), self(p + 11, 14), self(p + 23, 14)], 1)
        return np.clip(1 - np.abs(self(q, scale) - 0.5) / thin, 0, 1)


def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def mix(c, to, k):
    return c * (1 - k[:, None]) + np.asarray(to, np.float32) * k[:, None]


def relief(v, no, w, m, d, seed=3):
    """How far the skin rises or sinks at each point of the fine mesh, in metres."""
    N = Noise(seed)
    h = (N.fbm(v, 60, 3) - 0.5) * 0.0035
    face = np.exp(-(np.linalg.norm(v - m["nose"], axis=1) / 0.1) ** 2)
    limb = w["limb"]
    h += N.veins(v, 11, 0.035) * 0.0022 * limb * step(0.45, 0.6, N(v, 6))
    # folds that run across the brow and beside the nose
    fold = np.sin((v[:, 2] - m["brow"][2]) * 420 + np.sin(np.abs(v[:, 0]) * 60) * 1.4)
    above = step(m["brow"][2] + 0.004, m["brow"][2] + 0.016, v[:, 2]) * (v[:, 1] < m["brow"][1] + 0.05)
    h += fold * 0.0016 * above * face ** 0.4
    e = np.minimum(np.linalg.norm(v - m["eye_l"], axis=1), np.linalg.norm(v - m["eye_r"], axis=1)) / m["eye_size"]
    h += np.sin(e * 5.5) * 0.0011 * step(1.3, 1.8, e) * step(3.6, 2.4, e)
    if d["skin"]["cracks"]:
        c = N.veins(v, 8.5, 0.03) * (1 - face * 0.7)
        h -= c * 0.005
    if d["skin"]["paint"] == "vanara":
        h *= 0.45  # soft, living skin
    if d["skin"]["paint"] in ("scars", "ash"):
        h += scars(v, m, N)[0] * 0.003
    return h


def scars(v, m, N):
    """Long healed cuts, and how far along the shape they lie."""
    s = np.zeros(len(v))
    ch = m["chest"]
    for (x0, z0), (x1, z1), front in (((-0.16, ch + 0.02), (0.05, ch - 0.13), 1), ((0.1, ch + 0.03), (0.17, ch - 0.09), 1), ((0.02, ch - 0.2), (0.13, ch - 0.25), 1), ((0.12, ch + 0.05), (-0.1, ch - 0.18), 0), ((0.36, m["shoulder"] + 0.04), (0.47, m["shoulder"] - 0.05), 1)):
        a, b = np.array([x0, z0]), np.array([x1, z1])
        p = v[:, [0, 2]]
        t = np.clip(((p - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1)
        dist = np.linalg.norm(p - a - t[:, None] * (b - a), axis=1) + (N(v, 40) - 0.5) * 0.008
        side = v[:, 1] < 0 if front else v[:, 1] > 0
        s = np.maximum(s, np.clip(1 - dist / 0.0065, 0, 1) * side)
    return s, None


def pelt(p, no, ao, curve, w, m, k, N):
    """A vanara: the colour of the fur, and the bare skin of face, ears, palms and soles."""
    import vanaras
    base, dark, light, bare = (np.array(k[q], np.float32) for q in ("base", "dark", "light", "face"))
    c = np.broadcast_to(base, p.shape).copy()
    big = N.fbm(p, 7, 3)
    c = mix(c, light, np.clip(w["trunk"] * np.clip(-no[:, 1], 0, 1) * 0.55 + np.clip(-no[:, 2], 0, 1) * w["limb"] * 0.35, 0, 1))
    c = mix(c, dark, np.clip(no[:, 1], 0, 1) * w["trunk"] * 0.55)
    c = mix(c, dark, step(0.5, 0.75, big) * 0.35)
    c = mix(c, dark, w["head"] * step(m["brow"][2], m["brow"][2] + 0.07, p[:, 2]) * 0.6)
    c *= (0.8 + 0.4 * N(p, 160))[:, None]
    # skin: warm where the blood is near, dark round the eyes, grey-brown on lips and nostrils
    s = np.broadcast_to(bare, p.shape).copy()
    s *= (0.86 + 0.28 * N.fbm(p, 60, 3))[:, None]
    eye = np.minimum(np.linalg.norm((p - m["eye_l"]) * [0.8, 1, 1.1], axis=1), np.linalg.norm((p - m["eye_r"]) * [0.8, 1, 1.1], axis=1)) / m["eye_size"]
    s = mix(s, [0.46, 0.16, 0.1], np.exp(-(np.linalg.norm((np.abs(p) - np.abs(m["mouth"] + [0.045, 0.0, 0.035])) * [1, 0.6, 1], axis=1) / 0.028) ** 2) * 0.45)
    s = mix(s, bare * 0.5, step(2.6, 1.7, eye) * 0.55)
    s = mix(s, bare * 0.16, step(1.5, 1.15, eye) * 0.9)
    s = mix(s, bare * [0.62, 0.5, 0.5], step(0.03, 0.012, np.linalg.norm((p - m["lip"] - [0, 0, -0.022]) * [0.4, 0.4, 1.4], axis=1)) * 0.55)
    s = mix(s, bare * 0.42, step(0.022, 0.01, np.linalg.norm((p - m["nose"] - [0, 0.004, -0.008]) * [0.9, 0.7, 1.2], axis=1)) * 0.6)
    s = mix(s, bare * 0.3, step(0.45, 0.2, curve) * 0.5)
    s = mix(s, bare * 1.35, step(0.6, 0.9, curve) * 0.35)
    # a tilak of sandal paste with a red drop
    x, z = np.abs(p[:, 0]), (p[:, 2] - m["brow"][2] - 0.004) / 0.03
    palm = w["ends"] * step(0.75, 0.95, w["ends"]) * step(0.1, 0.5, -no[:, 2] * (w["arm"] > 0.4) - no[:, 2] * (w["leg"] > 0.4))
    f = np.clip(vanaras.FACES[k.get("face_of", "ape")](p, m) * 1.5 - 0.25 + (N(p, 120) - 0.5) * 0.5, 0, 1) * w["head"]
    c = c * (1 - f[:, None]) + s * f[:, None]
    pawc = np.broadcast_to(bare * [0.5, 0.42, 0.4], p.shape)
    c = c * (1 - palm[:, None]) + pawc * palm[:, None]
    toes = step(0.8, 1.0, w["ends"]) * 0.45
    c = mix(c, bare * 0.4, toes * (1 - palm))
    front = f * (p[:, 1] < m["ear"][1] - 0.03)
    if k.get("face_of") == "bear":  # a pale muzzle in the dark fur, a crescent on the chest, no tilak on bare skin
        q = np.linalg.norm((p - (m["lip"] + [0, 0, 0.004])) * [1.0, 0.6, 1.1], axis=1)
        c = mix(c, light, step(0.075, 0.05, q + (N(p, 60) - 0.5) * 0.012) * w["head"] * (1 - f) * 0.9)
        v = (p - [0, 0, m["chest"] + 0.02]) * [1, 0, 1]
        arc = np.abs(v[:, 2] - 1.6 * v[:, 0] ** 2 / 0.16 * 0.5 + 0.03)
        c = mix(c, light, step(0.03, 0.018, arc + (N(p, 50) - 0.5) * 0.012) * step(0.17, 0.13, np.abs(p[:, 0])) * (no[:, 1] < -0.1) * w["trunk"] * 0.9)
        front = front * 0
    c = mix(c, [0.55, 0.025, 0.012], front * step(0.0042, 0.0028, x * (1 + 0.5 * np.clip(z, 0, 1))) * step(-0.25, -0.05, z) * step(0.75, 0.6, z))
    c *= (0.42 + 0.58 * np.clip(ao * 1.15, 0, 1) ** 1.1)[:, None]
    return np.clip(c, 0, 1), np.zeros(len(p), np.float32)


def man(p, no, ao, curve, w, m, k, N):
    """Bare human skin: calm, with lined eyes and a tilak."""
    base, dark, light = (np.array(k[q], np.float32) for q in ("base", "dark", "light"))
    c = np.broadcast_to(base, p.shape).copy()
    c = mix(c, light, np.clip(w["trunk"] * np.clip(-no[:, 1], 0, 1) * 0.4, 0, 1))
    c = mix(c, dark, step(0.5, 0.12, curve) * 0.5)
    c = mix(c, light, step(0.6, 0.9, curve) * 0.3)
    c = mix(c, dark, w["ends"] * 0.25)
    c *= (0.92 + 0.16 * N.fbm(p, 50, 3))[:, None]
    head = w["head"]
    front = (p[:, 1] < m["ear"][1] - 0.03) * head
    eye = np.minimum(np.linalg.norm((p - m["eye_l"]) * [0.8, 1, 1.3], axis=1), np.linalg.norm((p - m["eye_r"]) * [0.8, 1, 1.3], axis=1)) / m["eye_size"]
    c = mix(c, [0.02, 0.012, 0.01], step(1.35, 1.12, eye) * front * 0.85)
    x = np.abs(p[:, 0])
    arch = np.abs(p[:, 2] - (m["brow"][2] + 0.004) + 3.0 * (x - 0.034) ** 2)
    c = mix(c, [0.02, 0.012, 0.01], step(0.0042, 0.0022, arch) * step(0.01, 0.014, x) * step(0.058, 0.05, x) * front * 0.85)
    c = mix(c, [0.42, 0.1, 0.07], step(0.022, 0.012, np.linalg.norm((p - m["lip"] - [0, 0, -0.018]) * [0.5, 0.4, 1.6], axis=1)) * head * 0.55)
    z = (p[:, 2] - m["brow"][2] - 0.006) / 0.03
    c = mix(c, [0.6, 0.03, 0.015], front * step(0.0036, 0.0024, x) * step(-0.1, 0.05, z) * step(0.95, 0.8, z))
    scalp = step(m["brow"][2] + 0.035, m["brow"][2] + 0.05, p[:, 2] + 0.35 * np.clip(p[:, 1] - m["ear"][1] + 0.05, 0, 0.12)) * head
    c = mix(c, [0.02, 0.013, 0.01], scalp * 0.95)
    c *= (0.5 + 0.5 * np.clip(ao * 1.15, 0, 1))[:, None]
    return np.clip(c, 0, 1), np.zeros(len(p), np.float32)


def skin(p, no, ao, curve, w, m, d, seed=9):
    """p: place (metres, before he is scaled), ao and curve 0..1, w: masks per texel.
    Returns colour (linear) and how much it glows."""
    k = d["skin"]
    N = Noise(seed)
    p = p.astype(np.float32)
    if k["paint"] == "man":
        return man(p, no, ao, curve, w, m, k, N)
    if k["paint"] == "vanara":
        return pelt(p, no, ao, curve, w, m, k, N)
    big, fine = N.fbm(p, 9, 4), N.fbm(p, 70, 3)
    base, dark, light = (np.array(k[q], np.float32) for q in ("base", "dark", "light"))
    c = np.broadcast_to(base, p.shape).copy()
    c = mix(c, dark, step(0.5, 0.75, big) * 0.6)
    c = mix(c, light, step(0.52, 0.3, big) * 0.35)
    # belly, palms and inner arms are paler, the back and limbs' ends darker
    c = mix(c, light, np.clip(-no[:, 2], 0, 1) * 0.15 + (w["trunk"] * np.clip(-no[:, 1], 0, 1)) * 0.16)
    c = mix(c, dark, np.clip(no[:, 1], 0, 1) * w["trunk"] * 0.4)
    c = mix(c, dark, w["ends"] * 0.75)
    c = mix(c, light, step(0.55, 0.85, curve) * 0.6)
    c = mix(c, dark, step(0.45, 0.12, curve) * 0.8)
    c *= (0.78 + 0.44 * fine)[:, None]
    head = w["head"]
    x = np.abs(p[:, 0])
    eye = np.minimum(np.linalg.norm((p - m["eye_l"]) * [0.8, 1, 1.1], axis=1), np.linalg.norm((p - m["eye_r"]) * [0.8, 1, 1.1], axis=1)) / m["eye_size"]
    wob = (N(p, 45) - 0.5)
    front = (p[:, 1] < m["ear"][1] - 0.03) * head
    bz = m["brow"][2]
    mouth = np.linalg.norm((p - m["lip"] - [0, 0, -0.022]) * [0.62, 0.5, 1.5], axis=1)
    c = mix(c, np.array([0.16, 0.012, 0.012]), step(0.036, 0.022, mouth + wob * 0.006) * head * 0.8)
    kohl = step(2.1, 1.35, eye + wob * 0.6) * front
    c = mix(c, [0.012, 0.008, 0.008], kohl * 0.92)
    paint = k["paint"]
    if paint in ("guard", "stripes"):
        # a tilak: a red flame between two pale lines
        z = (p[:, 2] - bz) / 0.055
        up = step(-0.35, -0.1, z) * step(1.25, 0.95, z) * front
        c = mix(c, [0.6, 0.5, 0.36], up * step(0.0155, 0.012, x + wob * 0.004) * 0.85)
        c = mix(c, [0.42, 0.015, 0.01], up * step(0.0085, 0.0065, x * (1 + 0.6 * np.clip(z, 0, 1)) + wob * 0.003))
    if paint == "guard":
        # dark sweeps from the eyes up to the temples
        sweep = np.abs((p[:, 2] - m["eye_l"][2]) - (x - m["eye_l"][0]) * 0.75)
        c = mix(c, [0.012, 0.008, 0.008], step(0.012, 0.007, sweep + wob * 0.004) * (x > m["eye_l"][0]) * step(0.075, 0.06, x) * front * 0.9)
    if paint == "stripes":
        ang = np.arctan2(p[:, 1], p[:, 0])
        s_body = np.sin(p[:, 2] * 95 + np.sin(p[:, 0] * 22) * 2.4 + N(p, 9) * 5)
        s_arm = np.sin(x * 88 + N(p, 9) * 6 + ang * 0)
        stripes = np.where(w["arm"] > 0.5, s_arm, s_body)
        where = np.clip(no[:, 1] * 0.8 + 0.25, 0, 1) * w["trunk"] + w["arm"] * np.clip(no[:, 2] * 0.7 + 0.5, 0, 1) + w["leg"] * np.clip(no[:, 1] * 0.5 + 0.4, 0, 1)
        c = mix(c, [0.02, 0.012, 0.01], step(0.35, 0.62, stripes) * np.clip(where * 1.4, 0, 1) * 0.9)
        cheek = np.sin((p[:, 2] - bz) * 170 - x * 60)
        c = mix(c, [0.02, 0.012, 0.01], step(0.4, 0.7, cheek) * step(0.045, 0.062, x) * front * 0.85)
    if paint == "ash":
        dust = step(0.42, 0.7, N.fbm(p + 4, 14, 4)) * (0.35 + 0.65 * step(0.4, 0.65, curve))
        c = mix(c, [0.52, 0.5, 0.45], dust * 0.4 * (1 - w["ends"]))
        for z0 in (bz + 0.012, bz + 0.024, bz + 0.036):
            c = mix(c, [0.68, 0.64, 0.56], step(0.0045, 0.003, np.abs(p[:, 2] - z0) + wob * 0.002) * step(0.05, 0.04, x) * front)
        for z0 in (0.0, 0.025, 0.05):
            c = mix(c, [0.62, 0.58, 0.5], step(0.009, 0.005, np.abs(p[:, 2] - (m["chest"] + 0.02 - z0)) + (N(p, 60) - 0.5) * 0.008) * step(0.15, 0.11, x) * (no[:, 1] < -0.2) * w["trunk"] * 0.8)
            c = mix(c, [0.62, 0.58, 0.5], step(0.008, 0.005, np.abs(x - (0.36 + z0)) + (N(p, 60) - 0.5) * 0.007) * w["arm"] * 0.8)
        band = step(0.013, 0.009, np.abs(p[:, 2] - m["eye_l"][2]) + wob * 0.008) * front
        c = mix(c, [0.3, 0.012, 0.01], band * step(2.0, 2.4, eye) * 0.85)
    if paint == "scars":
        s = scars(p, m, N)[0]
        c = mix(c, [0.42, 0.24, 0.2], step(0.1, 0.8, s) * 0.8)
        band = step(0.024, 0.019, np.abs(p[:, 2] - m["eye_l"][2] - 0.002) + wob * 0.012) * front
        c = mix(c, [0.36, 0.04, 0.012], band * step(1.5, 1.9, eye) * 0.85)
        hand = step(0.4, 0.7, w["ends"]) * w["arm"]
        c = mix(c, [0.24, 0.03, 0.012], hand * step(0.35, 0.6, N.fbm(p, 20, 3)) * 0.6)
    if paint == "theyyam":
        c = mix(c, [0.52, 0.07, 0.012], front * step(0.4, 0.55, 0.5 + 0.3 * wob) * step(-0.05, -0.035, p[:, 2] - m["mouth"][2] + 0.0) * 0.95)
        c = mix(c, [0.012, 0.008, 0.008], step(2.5, 2.2, eye + wob * 0.3) * front)
        ringd = np.abs(eye - 2.75)
        c = mix(c, [0.7, 0.62, 0.5], step(0.22, 0.12, ringd + wob * 0.1) * front)
        z = (p[:, 2] - bz) / 0.05
        c = mix(c, [0.72, 0.5, 0.05], step(0.011, 0.008, x) * step(-0.2, 0, z) * step(1.2, 1.0, z) * front)
        c = mix(c, [0.02, 0.01, 0.018], w["arm"] * step(0.42, 0.62, x + (N(p, 25) - 0.5) * 0.08) * 0.92)
        dust = step(0.45, 0.65, N.fbm(p + 4, 12, 4))
        c = mix(c, [0.6, 0.55, 0.5], dust * w["trunk"] * 0.5)
        for z0 in (0.0, 0.03, 0.06):
            c = mix(c, [0.4, 0.02, 0.014], step(0.009, 0.006, np.abs(p[:, 2] - (m["chest"] + 0.02 - z0)) + (N(p, 60) - 0.5) * 0.006) * step(0.13, 0.1, x) * (no[:, 1] < -0.2) * w["trunk"] * 0.9)
    glow = np.zeros(len(p), np.float32)
    if k["cracks"]:
        line = N.veins(p, 8.5, 0.03)
        wide = N.veins(p, 8.5, 0.075)
        where = step(0.38, 0.6, N.fbm(p + 9, 5, 2)) * (1 - 0.9 * np.exp(-(np.linalg.norm(p - m["nose"], axis=1) / 0.075) ** 2))
        c = mix(c, [0.012, 0.007, 0.006], wide * where * 0.9)
        glow = (line ** 1.6 * where * k["cracks"]).astype(np.float32)
    c *= (0.3 + 0.7 * np.clip(ao * 1.15, 0, 1) ** 1.2)[:, None]
    return np.clip(c, 0, 1), glow
