#!/usr/bin/env python3
"""The real land under the chapter map, made ready for land3d.gd: heights, colours of the
ground, water, and where every tree, rock and temple stands.
  python3 tools/india_map/ground.py kishkindha      -> /tmp/geo/land/<picture>/
Then: godot -s tools/india_map/land3d.gd -- view=kishkindha
"""
import json, os, sys
import numpy as np
from PIL import Image
from scipy import ndimage as nd
import paint as P
from paint import mix, noise, smooth

rng = np.random.default_rng(3)
GRID = 960 # points of the land's mesh from west to east

TREES = [("k_banyan", 0.26, 40), ("k_mango", 0.24, 34), ("k_peepal", 0.20, 40), ("k_palm", 0.10, 30), ("k_arecanut1", 0.08, 30), ("k_bamboo", 0.07, 26), ("k_banana", 0.05, 20)]


def rgb(*v):
    return np.array(v, np.float32) / 255


def kishkindha():
    k = P.K
    e, cov = P.heights(), P.cover("kishkindha")
    big, mid, fine, grain = noise(520, 1), noise(150, 2), noise(30, 3), noise(6, 4)
    river = smooth(0.35, 0.6, np.maximum(P.share(cov == 80, 7), P.share(P.ribbon(P.PAMPA, 27), 5)) + (fine - 0.5) * 0.10)
    soft = nd.gaussian_filter(e, 7 * k)
    rise = soft - nd.uniform_filter(soft, int(700 * k) | 1)
    gy, gx = np.gradient(soft)
    steep = np.hypot(gx, gy)
    wood = np.clip(P.share(cov == 10, 22) + 0.50 + (mid - 0.5) * 1.3 + (fine - 0.5) * 0.4 - P.share(cov == 40, 16) * 0.35, 0, 1.2)
    c = mix(np.broadcast_to(rgb(76, 86, 44), (P.H, P.W, 3)), rgb(106, 100, 58), smooth(0.35, 0.7, big))
    c = mix(c, rgb(50, 62, 30), smooth(0.45, 0.9, wood) * 0.8)
    c = mix(c, rgb(140, 108, 80), smooth(9, 32, rise) * 0.75 * smooth(0.3, 0.6, fine * 0.6 + mid * 0.4))
    c = c * (0.80 + 0.22 * grain + 0.20 * fine)[..., None]
    far = nd.distance_transform_edt(river <= 0.5).astype(np.float32) / k
    c = mix(c, rgb(170, 146, 108), smooth(24, 6, far + (fine - 0.5) * 20) * 0.85)
    bed = nd.gaussian_filter(river, 6 * k)
    h = np.maximum(soft, 300) - nd.minimum_filter(soft, 5).min()
    level = nd.gaussian_filter(np.where(river > 0.5, soft, 0), 40 * k) / np.maximum(nd.gaussian_filter((river > 0.5).astype(np.float32), 40 * k), 0.02)
    level = level - soft.min()
    h = h * (1 - np.clip(bed * 1.6, 0, 1)) + np.minimum(h, level) * np.clip(bed * 1.6, 0, 1)
    things = []
    wet = nd.maximum_filter(river, int(9 * k) | 1)
    put = [(76.4935, 15.3590, "rock_peak", 200, 0.3), (76.4893, 15.3562, "gate_tower", 78, 0.35), (76.4972, 15.3560, "gate_tower", 78, -0.35), (76.4930, 15.3566, "stone_temple", 92, 0.2), (76.4868, 15.3585, "shrine_2", 60, 0.4), (76.5005, 15.3585, "slim_tower", 64, 0.2),
        (76.4900, 15.3538, "mandapa", 74, 0.4), (76.4965, 15.3537, "royal_platform", 60, 0.1), (76.4840, 15.3518, "house_c", 44, 0.5), (76.4858, 15.3508, "village_hut", 34, 0.5), (76.4826, 15.3508, "village_hut", 32, 1.5), (76.5035, 15.3602, "house_a", 46, 0.2), (76.5058, 15.3590, "village_hut", 34, 0.8),
        (76.4590, 15.3352, "gate_tower", 96, 0.4), (76.4622, 15.3341, "mandapa", 80, 0.4), (76.4650, 15.3350, "old_temple", 70, 0.4), (76.4665, 15.3322, "hill_shrine", 56, 0.2), (76.4752, 15.3420, "stone_chariot", 58, 0.6), (76.4725, 15.3412, "mandapa_ruin", 78, 0.3), (76.4775, 15.3405, "hall", 100, 0.3),
        (76.4905, 15.3270, "shrine_carved", 56, 0.2), (76.4755, 15.3535, "hill_shrine", 54, 0.2), (76.4645, 15.3240, "tank", 92, 0.4), (76.4690, 15.3222, "old_temple", 74, 0.4), (76.4560, 15.3300, "lamp_tower", 40, 0.2), (76.4450, 15.3568, "shrine_2", 56, 0.5), (76.5150, 15.3450, "old_temple", 66, 0.4), (76.5200, 15.3300, "slim_tower", 56, 0.4)]
    free = np.ones((P.H, P.W), bool)
    for lon, lat, n, w, turn in put:
        x, y = P.at(lon, lat)
        r = w * k * 0.62
        yy, xx = np.ogrid[:P.H, :P.W]
        free &= (xx - x) ** 2 + ((yy - y) * 1.1) ** 2 > r * r
        things.append([n, round(x / k, 1), round(y / k, 1), w, turn])
    names = [t[0] for t in TREES]
    chance = np.cumsum([t[1] for t in TREES])
    step = 13 * k
    for j in range(int(P.H / step)):
        for i in range(int(P.W / step)):
            x, y = (i + rng.random()) * step, (j + rng.random()) * step
            xi, yi = min(int(x), P.W - 1), min(int(y), P.H - 1)
            if not free[yi, xi] or wet[yi, xi] > 0.3:
                continue
            r = rng.random()
            stone = smooth(7, 26, rise[yi, xi]) * smooth(0.10, 0.45, steep[yi, xi])
            if r < stone * 0.55 + 0.012:
                things.append(["boulder_%d" % rng.integers(7), round(x / k, 1), round(y / k, 1), round(rng.uniform(9, 22) * (1.5 if rng.random() < 0.12 else 1), 1), round(rng.uniform(0, 6.3), 2)])
            elif r < stone * 0.55 + 0.012 + smooth(0.40, 0.85, wood[yi, xi]) * 0.52 * (1 - 0.75 * stone) or 14 < far[yi, xi] < 30 and r < 0.18:
                n = names[int(np.searchsorted(chance, rng.random() * chance[-1]))] if far[yi, xi] > 30 else ["k_palm", "k_arecanut1", "k_banana"][rng.integers(3)]
                things.append([n, round(x / k, 1), round(y / k, 1), round(dict((t[0], t[2]) for t in TREES)[n] * rng.uniform(0.7, 1.2), 1), round(rng.uniform(0, 6.3), 2)])
    return c, h, river, things


## The other pictures: west, east, south, dots wide, zoom of the height tiles. land3d.gd reads the rest.
P.VIEWS.update({"south": (70.2, 89.2, 5.2, 5120, 8), "forest": (76.28, 79.28, 11.28, 3840, 10), "tip": (75.9, 79.3, 7.72, 3840, 10), "lanka": (79.2, 82.4, 7.04, 3840, 10), "ayodhya": (80.2, 84.2, 25.6, 3840, 9)})
MORE = {"tip": [(9, [(77.3, 8.75), (77.6, 8.72), (77.85, 8.6), (78.12, 8.62)]), (7, [(77.3, 9.8), (78.1, 9.92), (78.6, 9.6)])],
    "lanka": [(9, [(80.65, 7.0), (80.75, 7.3), (81.0, 7.35), (81.05, 7.8), (81.0, 8.2), (81.25, 8.45)])]}
## Buildings and rocks set by hand: longitude, latitude, model, how wide, turned.
PUT = {
    "south": [(76.47, 15.40, "gate_tower", 44, 0.3), (77.55, 8.14, "gate_tower", 34, 0.3), (79.32, 9.29, "gate_tower", 34, 0.3), (80.76, 7.99, "rock_peak", 60, 0.3), (79.07, 12.27, "rock_peak", 50, 0.5), (78.12, 9.92, "slim_tower", 30, 0.3)],
    "forest": [(77.70, 12.17, "rock_peak", 210, 0.2), (77.90, 12.15, "rock_peak", 190, 1.9), (79.07, 12.25, "rock_peak", 260, 0.5), (79.09, 12.18, "gate_tower", 90, 0.3), (77.30, 12.68, "hill_shrine", 56, 0.4), (77.40, 12.62, "mandapa_ruin", 70, 0.2), (78.42, 11.70, "round_ruin", 80, 0.2),
        (78.30, 11.62, "old_temple", 78, 0.4), (76.65, 12.30, "gate_tower", 80, 0.3), (78.70, 11.55, "slim_tower", 60, 0.3), (78.10, 12.45, "village_hut", 34, 0.4), (78.13, 12.43, "village_hut", 34, 1.4)],
    "tip": [(77.55, 9.30, "cave", 230, 0.2), (77.35, 9.10, "hill_shrine", 60, 0.3), (77.80, 9.05, "temple_red", 90, 0.4), (77.87, 9.45, "old_temple", 84, 0.4), (77.40, 8.70, "rock_peak", 220, 0.4), (77.55, 8.13, "gate_tower", 92, 0.3), (77.51, 8.17, "shrine_2", 60, 0.3), (77.72, 8.46, "hall", 110, 0.3),
        (77.95, 8.66, "village_hut", 36, 0.3), (77.99, 8.64, "village_hut", 34, 1.2), (78.12, 9.93, "gate_tower", 100, 0.4), (78.15, 9.89, "mandapa", 80, 0.4), (77.70, 8.72, "gate_tower", 80, 0.3), (78.10, 8.52, "slim_tower", 70, 0.2)],
    "bridge": [(79.317, 9.290, "gate_tower", 130, 0.3), (79.332, 9.283, "hall", 120, 0.3), (79.300, 9.275, "tank", 90, 0.3), (79.22, 9.31, "village_hut", 50, 0.3), (79.23, 9.30, "village_hut", 46, 1.2), (78.83, 9.29, "old_temple", 100, 0.3), (79.42, 9.185, "shrine_1", 60, 0.3), (80.05, 8.97, "lanka_tower", 90, 0.3), (80.30, 8.87, "lanka_wall", 120, 0.3)],
    "lanka": [(80.76, 8.00, "rock_peak", 300, 0.4), (80.76, 8.075, "lanka_hall", 120, 0.3), (80.70, 7.93, "lanka_gate", 130, 0.3), (80.83, 7.94, "lanka_tower", 90, 0.3), (80.68, 8.00, "lanka_tower", 90, 0.2), (80.85, 8.02, "demon_temple", 100, 0.4), (80.35, 8.28, "lanka_gate", 150, 0.3), (80.28, 8.29, "lanka_wall", 110, 0.3), (80.42, 8.27, "lanka_wall", 110, 0.3),
        (80.25, 7.80, "lanka_tower", 90, 0.3), (80.19, 7.76, "lanka_tower", 84, 0.5), (80.31, 7.76, "lanka_tower", 84, 0.1), (80.65, 7.59, "lanka_hall", 110, 0.5), (80.65, 8.16, "rock_peak", 170, 1.4), (80.75, 8.54, "demon_temple", 110, 0.4), (80.98, 7.99, "lanka_gate", 110, 0.2), (81.15, 8.34, "mandapa_ruin", 90, 0.4), (81.20, 7.62, "lanka_hall", 120, 0.2), (80.64, 7.30, "demon_temple", 90, 0.3)],
    "ayodhya": [(82.20, 26.84, "stone_temple", 170, 0.3), (82.12, 26.83, "gate_tower", 110, 0.3), (82.28, 26.83, "gate_tower", 110, 0.3), (82.16, 26.79, "hall", 120, 0.3), (82.24, 26.79, "mandapa", 100, 0.3), (82.10, 26.77, "house_a", 60, 0.3), (82.13, 26.75, "house_c", 60, 0.6), (82.30, 26.77, "house_a", 60, 0.2), (82.27, 26.75, "house_c", 60, 0.1),
        (82.20, 26.75, "tank", 90, 0.3), (82.05, 26.81, "slim_tower", 70, 0.3), (82.35, 26.81, "slim_tower", 70, 0.3), (81.75, 26.1, "village_hut", 40, 0.3), (81.79, 26.09, "village_hut", 38, 1.1), (83.0, 25.75, "shrine_2", 80, 0.3)]}


def wide_land(name):
    """All pictures but the city of Kishkindha: coast, hills, forests of the story."""
    k = P.K
    e = P.heights()
    far_off = name in ("india", "south")
    if far_off or name == "ayodhya":
        land = P.coast()
        river = P.rivers()
    else:
        cov = P.cover(name)
        ground = nd.binary_fill_holes(nd.binary_closing((cov != 80) & (cov != 0), iterations=max(1, int(5 * k))))
        land = smooth(0.4, 0.6, P.share(ground, 3.0))
        river = P.share(cov == 80, 3.5) * nd.minimum_filter(land, int(9 * k) | 1) * 1.3
        for wide, pts in MORE.get(name, []):
            river = np.maximum(river, P.ribbon(pts, wide * 0.6))
        if name == "forest":
            real = P.rivers()
            river = np.maximum(river * 0.8, nd.gaussian_filter(real, 2.5 * k) * 1.4)
    big, mid, fine, grain = noise(420, 1), noise(130, 2), noise(28, 3), noise(6, 4)
    if far_off:
        wood = P.spots([(80.8, 19.2, 3.0, 2.6, 0.9), (74.2, 15.5, 1.1, 3.2, 1), (76.4, 11.2, 1.1, 2.6, 1), (77.2, 9.0, 0.7, 1.2, 0.9), (80.7, 7.2, 1.3, 2.0, 1), (84.5, 21.5, 2.6, 2.0, 0.7), (76.4, 15.0, 1.6, 1.2, 0.8),
            (79, 22.4, 3.2, 1.0, 0.7), (78.4, 12.3, 1.6, 1.4, 0.75), (79.0, 15.6, 0.9, 1.6, 0.6), (80.5, 28.4, 4, 0.7, 0.6), (93.5, 25, 3, 4, 0.8), (73.6, 19.4, 0.7, 2.6, 0.6), (81.5, 24.6, 1.4, 0.7, 0.5)])
        dry = np.clip(P.spots([(71, 27, 3.4, 2.6, 1.1), (66, 28, 6, 5, 0.9), (76, 17.6, 2.0, 1.6, 0.4), (62, 31, 8, 8, 1)]), 0, 1)
        wood = np.clip(wood + (mid - 0.5) * 0.9 + (fine - 0.5) * 0.4, 0, 1.2) * (1 - dry * 0.7)
    else:
        dry = np.zeros_like(e)
        wood = np.clip(P.share(cov == 10, 20) * 0.6 + 0.50 + (mid - 0.5) * 1.4 + (fine - 0.5) * 0.4, 0, 1.2) if name != "ayodhya" else np.clip(0.42 + (mid - 0.5) * 1.6, 0, 1)
    c = mix(np.broadcast_to(rgb(76, 86, 44), (P.H, P.W, 3)), rgb(106, 100, 58), smooth(0.35, 0.7, big))
    c = mix(c, rgb(158, 126, 82), dry * 0.85)
    c = mix(c, rgb(48, 62, 30), smooth(0.4, 0.9, wood) * 0.85)
    c = mix(c, rgb(120, 98, 78), smooth(900, 2600, e) * 0.7)
    c = mix(c, rgb(226, 230, 238), smooth(4100, 5300, e + (fine - 0.5) * 900))
    c = c * (0.80 + 0.22 * grain + 0.20 * fine)[..., None]
    off = nd.distance_transform_edt(land < 0.5).astype(np.float32) / k
    in_ = nd.distance_transform_edt(land >= 0.5).astype(np.float32) / k
    beach = 26 if not far_off else 7
    c = mix(c, rgb(176, 152, 112), smooth(beach, beach * 0.3, in_ + (fine - 0.5) * beach * 0.7) * 0.85)
    if name == "india": # lands outside the story are only hinted at
        import PIL.ImageDraw as ID
        hull = Image.new("L", (P.W // 8, P.H // 8))
        ID.Draw(hull).polygon([tuple(v / 8 for v in P.at(*p)) for p in [(66.4, 24), (68, 29), (72, 34), (79, 33), (84, 30), (89, 28.6), (95, 29.4), (96.5, 27), (93.5, 23.6), (92.2, 21), (90, 20), (86, 15), (84, 3), (74, 3), (66, 19)]], fill=255)
        known = np.asarray(Image.fromarray(nd.gaussian_filter(np.asarray(hull, np.float32), 90 * k / 8)).resize((P.W, P.H), Image.BICUBIC)) / 255
        c = mix(c, rgb(120, 104, 78), (1 - np.clip(known, 0, 1)) * 0.75)
        wood = wood * smooth(0.4, 0.8, known)
    r = np.clip(river, 0, 1) * smooth(0, 3, in_)
    reach = 170 if not far_off else 110
    water = np.where(land < 0.5, 0.5 + 0.5 * np.clip(off / reach + (mid - 0.5) * 0.25, 0.02, 1), np.minimum(r, 0.86))
    water = np.maximum(water, (1 - land))  * (land >= 0.5) + water * (land < 0.5)
    h = np.sign(e) * (np.maximum(e, 0) / 1000) ** 0.75 * {"india": 5.0, "south": 9.0, "forest": 17.0, "tip": 17.0, "lanka": 17.0, "bridge": 14.0, "ayodhya": 9.0}[name]
    h = nd.gaussian_filter(h, 1.4 * k) * smooth(0.3, 0.9, nd.gaussian_filter(land, 3 * k)) + smooth(0.45, 0.8, nd.gaussian_filter(land, 4 * k)) * 0.35
    h = h * (1 - np.clip(nd.gaussian_filter(r, 4 * k) * 1.3, 0, 1) * (0.12 if far_off else 0.05))
    gy, gx = np.gradient(nd.gaussian_filter(h, 3 * k))
    steep = np.hypot(gx, gy) * 10 * k
    size = {"india": 0.34, "south": 0.50}.get(name, 1.0)
    step = {"india": 6.5, "south": 8.0}.get(name, 13.0) * k
    things, free = [], np.ones((P.H, P.W), bool)
    for lon, lat, n, w, turn in PUT.get(name, []):
        x, y = P.at(lon, lat)
        yy, xx = np.ogrid[:P.H, :P.W]
        free &= (xx - x) ** 2 + ((yy - y) * 1.1) ** 2 > (w * k * 0.60) ** 2
        things.append([n, round(x / k, 1), round(y / k, 1), w, turn])
    wet = nd.maximum_filter(np.where(land < 0.5, 1.0, r), int(7 * k * size) | 1)
    names, chance, wides = [t[0] for t in TREES], np.cumsum([t[1] for t in TREES]), dict((t[0], t[2]) for t in TREES)
    for j in range(int(P.H / step)):
        for i in range(int(P.W / step)):
            x, y = (i + rng.random()) * step, (j + rng.random()) * step
            xi, yi = min(int(x), P.W - 1), min(int(y), P.H - 1)
            if not free[yi, xi] or wet[yi, xi] > 0.3 or e[yi, xi] > 2700:
                continue
            q, stone = rng.random(), smooth(0.35, 1.0, steep[yi, xi]) * (0.35 if far_off else 0.8)
            if not far_off and q < stone * 0.22 + 0.008:
                things.append(["boulder_%d" % rng.integers(7), round(x / k, 1), round(y / k, 1), round(rng.uniform(9, 20), 1), round(rng.uniform(0, 6.3), 2)])
            elif q < 0.01 + smooth(0.40, 0.85, wood[yi, xi]) * 0.55 * (1 - 0.6 * stone) or in_[yi, xi] < 55 * size and q < 0.22 and dry[yi, xi] < 0.3:
                shore = in_[yi, xi] < 55 * size
                n = ["k_palm", "k_arecanut1", "k_palm"][rng.integers(3)] if shore else names[int(np.searchsorted(chance, rng.random() * chance[-1]))]
                things.append([n, round(x / k, 1), round(y / k, 1), round(wides[n] * size * rng.uniform(0.7, 1.2), 1), round(rng.uniform(0, 6.3), 2)])
    return c, h, water, things


if __name__ == "__main__":
    if "small" in sys.argv: # rougher, for a quick look
        P.VIEWS = {n: (*v[:3], v[3] // 2, v[4]) for n, v in P.VIEWS.items()}
    for name in [a for a in sys.argv[1:] if a in P.VIEWS]:
        P.view(name)
        if "small" in sys.argv:
            P.K = 0.5
        if name == "kishkindha":
            c, h, river, things = kishkindha()
            h = h * 0.13
        else:
            c, h, river, things = wide_land(name)
        to = "/tmp/geo/land/%s/" % name
        os.makedirs(to, exist_ok=True)
        Image.fromarray((np.clip(c, 0, 1) * 255).astype(np.uint8)).save(to + "ground.jpg", quality=92)
        Image.fromarray((np.clip(river, 0, 1) * 255).astype(np.uint8)).save(to + "water.png")
        rows = GRID * P.H // P.W
        g = np.asarray(Image.fromarray(h.astype(np.float32)).resize((GRID + 1, rows + 1), Image.BOX), np.float32)
        g.tofile(to + "height.bin")
        json.dump({"wide": P.W / P.K, "tall": P.H / P.K, "cols": GRID + 1, "rows": rows + 1, "things": things}, open(to + "land.json", "w"))
        print(name, len(things), "things, heights", float(g.min()), float(g.max()), flush=True)
