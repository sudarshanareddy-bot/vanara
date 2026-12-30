#!/usr/bin/env python3
"""Paints the maps behind the page "Levels": old Bharata and Lanka, and three near
views, the south, Kishkindha (today's Hampi) and the strait where the bridge stands.

  python3 tools/india_map/paint.py [india] [south] [kishkindha] [bridge] [small]

Coast and rivers: Natural Earth 1:10m (public domain). Heights: the Terrarium
tiles of AWS Open Data. Near views: ESA WorldCover 2021 (CC BY 4.0, "(c) ESA
WorldCover project"; needs pip install rasterio). All fetched once into /tmp/geo. Trees, hills and
temples are the stamps of the game's own maps (slice/assets/ui/map_stamps.png).
The place of a spot on the picture: at(lon, lat); slice/ui/india.gd has the same sum.
"""
import concurrent.futures, json, math, os, sys, urllib.request
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd

HERE = os.path.dirname(os.path.abspath(__file__))
SLICE = os.path.join(HERE, "..", "..", "slice")
GEO = "/tmp/geo"
SMALL = "small" in sys.argv
VIEWS = { # west, east, south, dots wide, zoom of the height tiles
    "india": (54.0, 112.0, 0.0, 5120, 7),
    "south": (70.2, 89.2, 5.2, 5120, 8),
    "kishkindha": (76.43, 76.58, 15.296, 3840, 13),
    "bridge": (78.95, 80.6, 8.70, 3840, 9)}
rng = np.random.default_rng(7)


def merc(lat):
    return math.degrees(math.asinh(math.tan(math.radians(lat))))


def view(name):
    global WEST, EAST, SOUTH, TOP, W, H, K, Z, LON, LAT
    WEST, EAST, SOUTH, W, Z = VIEWS[name]
    if SMALL:
        W = 1920
    H = W * 9 // 16
    K = W / VIEWS[name][3]
    TOP = merc(SOUTH) + (EAST - WEST) * H / W
    LON = np.broadcast_to(np.linspace(WEST, EAST, W, dtype=np.float32), (H, W))
    LAT = np.broadcast_to(np.degrees(np.arctan(np.sinh(np.radians(TOP - np.arange(H) / W * (EAST - WEST))))).astype(np.float32)[:, None], (H, W))


def at(lon, lat):
    return ((lon - WEST) / (EAST - WEST) * W, (TOP - merc(lat)) / (EAST - WEST) * W)


# ---------------------------------------------------------------- the real land
def fetch(url, to):
    for _ in range(5):
        if os.path.exists(to):
            return
        try:
            urllib.request.urlretrieve(url, to + ".part")
            os.rename(to + ".part", to)
        except OSError:
            pass
    raise SystemExit("could not fetch " + url)


def shapes(name):
    fetch("https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/%s.geojson" % name, "%s/%s.json" % (GEO, name))
    return [f for f in json.load(open("%s/%s.json" % (GEO, name)))["features"] if f["geometry"]]


def heights():
    n = 2 ** Z
    row = lambda lat: (1 - math.asinh(math.tan(math.radians(lat))) / math.pi) / 2 * n
    x0, x1 = (WEST + 180) / 360 * n, (EAST + 180) / 360 * n
    y0 = (1 - math.radians(TOP) / math.pi) / 2 * n
    y1 = row(SOUTH)
    xs, ys = range(int(x0), int(x1) + 1), range(int(y0), int(y1) + 1)
    os.makedirs(GEO + "/tiles", exist_ok=True)
    name = GEO + "/tiles/" + str(Z) + "_%d_%d.png"
    with concurrent.futures.ThreadPoolExecutor(12) as pool:
        list(pool.map(lambda p: fetch("https://s3.amazonaws.com/elevation-tiles-prod/terrarium/%d/%d/%d.png" % (Z, *p), name % p), [(x, y) for x in xs for y in ys]))
    big = np.zeros((len(ys) * 256, len(xs) * 256), np.float32)
    for i, x in enumerate(xs):
        for j, y in enumerate(ys):
            t = np.asarray(Image.open(name % (x, y)).convert("RGB"), np.float32)
            big[j * 256:j * 256 + 256, i * 256:i * 256 + 256] = t[..., 0] * 256 + t[..., 1] + t[..., 2] / 256 - 32768
    box = [(x0 - xs[0]) * 256, (y0 - ys[0]) * 256, (x1 - xs[0]) * 256, (y1 - ys[0]) * 256]
    return np.asarray(Image.fromarray(big).resize((W, H), Image.BICUBIC, box=box))


def coast():
    im = Image.new("L", (W * 2, H * 2))
    d = ImageDraw.Draw(im)
    for f in shapes("ne_10m_land") + shapes("ne_10m_minor_islands"):
        g = f["geometry"]
        for poly in (g["coordinates"] if g["type"] == "MultiPolygon" else [g["coordinates"]]):
            for i, ring in enumerate(poly):
                xs, ys = [p[0] for p in ring], [p[1] for p in ring]
                if max(xs) < WEST or min(xs) > EAST or max(ys) < SOUTH or min(ys) > 40:
                    continue
                d.polygon([tuple(v * 2 for v in at(p[0], max(-60, min(80, p[1])))) for p in ring], fill=0 if i else 255)
    return np.asarray(im.resize((W, H), Image.BOX), np.float32) / 255


## The rivers the story knows, and how broad they are drawn.
RIVERS = {"Ganges": 9, "Yamuna": 6, "Ghaghara": 6, "Son": 4, "Narmada": 6, "Tapi": 4, "Mahanadi": 6, "Godavari": 8, "Krishna": 8, "Tungabhadra": 7,
    "Bhima": 4, "Penner": 4, "Cauvery": 7, "Kaveri": 7, "Indus": 7, "Brahmaputra": 7, "Chambal": 3, "Wardha": 3, "Pranhita": 4, "Indravati": 3}
## Drawn by hand, for Natural Earth leaves them out or stops short: Tungabhadra past Kishkindha, Kaveri, Tamraparni, Vaigai, Mahaweli.
MORE = [(7, [(75.4, 13.4), (75.7, 14.1), (75.8, 14.7), (76.3, 15.1), (76.5, 15.35), (77.1, 15.65), (77.6, 15.8), (78.25, 15.95)]),
    (5, [(77.3, 8.75), (77.6, 8.72), (77.85, 8.6), (78.12, 8.62)]), (4, [(77.3, 9.8), (78.1, 9.92), (78.6, 9.6), (79.0, 9.35)]),
    (5, [(80.65, 7.0), (80.75, 7.3), (81.0, 7.35), (81.05, 7.8), (81.0, 8.2), (81.25, 8.45)])]


def rivers():
    im = Image.new("L", (W * 2, H * 2))
    d = ImageDraw.Draw(im)
    def line(pts, wide):
        q = [tuple(v * 2 for v in at(*p[:2])) for p in pts]
        n = len(q)
        for i in range(n - 1):
            w = wide * K * 2
            d.line([q[i], q[i + 1]], fill=255, width=max(2, round(w)))
            d.ellipse([q[i][0] - w / 2, q[i][1] - w / 2, q[i][0] + w / 2, q[i][1] + w / 2], fill=255)
    seen = set()
    for f in shapes("ne_10m_rivers_lake_centerlines"):
        g, p = f["geometry"], f["properties"]
        name = p["name"] or p.get("name_en") or ""
        for l in (g["coordinates"] if g["type"] == "MultiLineString" else [g["coordinates"]]):
            if l and 66 < l[0][0] < 97 and 5 < l[0][1] < 32:
                seen.add(name)
                line(l, RIVERS.get(name, 2.6))
    for wide, pts in MORE:
        t = np.linspace(0, len(pts) - 1, 60)
        a = np.array(pts)
        wob = np.interp(t, range(len(pts)), a[:, 0]), np.interp(t, range(len(pts)), a[:, 1])
        k = np.sin(t * 5.1) * 0.03
        line(list(zip(wob[0] + k, wob[1] - k)), wide)
    print("rivers:", sorted(seen))
    return np.asarray(im.resize((W, H), Image.BOX), np.float32) / 255


# ---------------------------------------------------------------- the painting
def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def noise(size, seed):
    """Soft spots about `size` dots wide (at full size), 0 to 1, middle 0.5."""
    s = max(1.0, size * K)
    r = np.random.default_rng(seed)
    h, w = int(H / s) + 3, int(W / s) + 3
    a = nd.gaussian_filter(r.random((h, w)).astype(np.float32), 0.7)
    a = (a - a.mean()) / a.std() * 0.17 + 0.5
    return np.clip(np.asarray(Image.fromarray(a).resize((W, H), Image.BICUBIC)), 0, 1)


def mix(a, b, t):
    return a + (np.asarray(b, np.float32) - a) * (t[..., None] if np.ndim(t) else t)


def spots(what):
    """[lon, lat, reach east, reach north, strength]"""
    out = np.zeros((H, W), np.float32)
    for x, y, a, b, s in what:
        out += s * np.exp(-((LON - x) / a) ** 2 - ((LAT - y) / b) ** 2)
    return out


def water(land, big, mid, fine, scale=1.0):
    """The sea: indigo, turquoise by the shore, with lines that follow the coast. Also how far each dot lies out at sea, and inland."""
    off = nd.distance_transform_edt(land < 0.5).astype(np.float32) / (K * scale)
    in_ = nd.distance_transform_edt(land >= 0.5).astype(np.float32) / (K * scale)
    large = nd.uniform_filter(land, int(150 * K) | 1) > 0.25 # specks of islands get no broad shallows
    shelf = nd.distance_transform_edt(~((land >= 0.5) & large)).astype(np.float32) / (K * scale)
    o = np.minimum(shelf, off * 4) + (mid - 0.5) * 46
    sea = mix(np.broadcast_to(np.array([0.46, 0.68, 0.66], np.float32), (H, W, 3)), (0.20, 0.44, 0.50), smooth(10, 170, o))
    sea = mix(sea, (0.105, 0.27, 0.38), smooth(120, 620, o))
    sea = sea * (0.93 + 0.14 * big + 0.05 * (fine - 0.5))[..., None]
    for i, d in enumerate([16, 36, 62, 96]):
        near = np.exp(-((shelf + (fine - 0.5) * 7 - d) / 2.1) ** 2)
        sea = mix(sea, (0.88, 0.93, 0.86), near * (0.62 - i * 0.13) * smooth(0.30, 0.5, mid + i * 0.02))
    return off, in_, sea


def shore(c, land, off, in_, fine):
    """The coast, drawn in ink with a pale beach inside."""
    c = mix(c, (0.93, 0.85, 0.62), np.exp(-((in_ - 6) / 4.0) ** 2) * land * 0.65)
    ink = np.exp(-(((in_ - off)) / (1.7 + fine)) ** 2)
    return mix(c, (0.20, 0.13, 0.10), ink * 0.85)


def finish_sea(c, land, big, mid, fine, grain, scale):
    off, in_, sea = water(land, big, mid, fine, scale)
    c = shore(mix(sea, c, land), land, off, in_, fine)
    c = c * (0.955 + 0.09 * grain)[..., None] * (0.97 + 0.06 * fine)[..., None]
    return Image.fromarray((np.clip(c, 0, 1) * 255).astype(np.uint8)), off * scale, in_ * scale


def india():
    e, land, river = heights(), coast(), rivers()
    big, mid, fine, grain = noise(420, 1), noise(120, 2), noise(26, 3), noise(5, 4)
    # forests of the story: Dandaka, the Western Ghats, the south, Lanka, the feet of the Himalaya, the east
    wood = spots([(80.8, 19.2, 3.0, 2.6, 0.9), (74.2, 15.5, 1.1, 3.2, 1), (76.4, 11.2, 1.1, 2.6, 1), (77.2, 9.0, 0.7, 1.2, 0.9), (80.7, 7.2, 1.3, 2.0, 1), (84.5, 21.5, 2.6, 2.0, 0.7), (76.4, 15.0, 1.3, 0.9, 0.75),
        (79, 22.4, 3.2, 1.0, 0.7), (78.6, 12.3, 1.2, 1.0, 0.55), (79.0, 15.6, 0.7, 1.6, 0.6), (80.5, 28.4, 4, 0.7, 0.6), (93.5, 25, 3, 4, 0.8), (73.6, 19.4, 0.7, 2.6, 0.6), (81.5, 24.6, 1.4, 0.7, 0.5)])
    dry = spots([(71, 27, 3.4, 2.6, 1.1), (66, 28, 6, 5, 0.9), (76, 17.6, 2.0, 1.6, 0.45), (77.6, 14.2, 0.9, 0.9, 0.35), (62, 31, 8, 8, 1)])
    wood = np.clip(wood + (mid - 0.5) * 0.7, 0, 1.2)
    # the land that the story walks on; the rest is only hinted at
    hull = Image.new("L", (W // 8, H // 8))
    ImageDraw.Draw(hull).polygon([tuple(v / 8 for v in at(*p)) for p in [(66.4, 24), (68, 29), (72, 34), (79, 33), (84, 30), (89, 28.6), (95, 29.4), (96.5, 27), (93.5, 23.6), (92.2, 21), (90, 20), (86, 15), (84, 3), (74, 3), (66, 19)]], fill=255)
    known = np.asarray(Image.fromarray(nd.gaussian_filter(np.asarray(hull, np.float32), 90 * K / 8)).resize((W, H), Image.BICUBIC)) / 255
    known = np.clip(known, 0, 1)

    meadow = mix(np.broadcast_to(np.array([0.70, 0.73, 0.42], np.float32), (H, W, 3)), (0.83, 0.78, 0.49), smooth(0.35, 0.65, big))
    c = mix(meadow, (0.90, 0.77, 0.50), np.clip(dry, 0, 1) * 0.85)
    c = mix(c, (0.44, 0.58, 0.32), smooth(0.25, 0.95, wood) * 0.85)
    c = mix(c, (0.56, 0.66, 0.36), smooth(0.52, 0.7, fine) * 0.25)
    # heights: washes of rose rock, then snow
    c = mix(c, (0.80, 0.66, 0.52), smooth(700, 2300, e) * 0.75)
    c = mix(c, (0.72, 0.60, 0.62), smooth(2200, 4300, e) * 0.8)
    c = mix(c, (0.95, 0.94, 0.92), smooth(4300, 5600, e + (fine - 0.5) * 900) * 0.9)
    soft = nd.gaussian_filter(e, 2.2 * K)
    gy, gx = np.gradient(soft)
    lit = np.clip((gx * 0.6 + gy * 0.9) / 55.0 * K * 48.0 / (EAST - WEST), -1, 1) * land
    lit = np.sign(lit) * np.abs(lit) ** 0.7
    c = c * (1 + lit * np.where(lit > 0, 0.22, 0.52))[..., None]
    off, in_, sea = water(land, big, mid, fine)
    # rivers in the same indigo, with an inked bank
    r = river * smooth(0, 3, in_)
    bank = nd.gaussian_filter(r, 2.2 * K)
    c = mix(c, (0.30, 0.28, 0.20), np.clip(bank * 1.5, 0, 1) * 0.42)
    c = mix(c, (0.20, 0.45, 0.54), r)
    c = mix(sea, c, land)
    c = shore(c, land, off, in_, fine)
    # unknown lands sink into the paper
    paper = np.array([0.86, 0.77, 0.57], np.float32) * (0.95 + 0.1 * mid)[..., None]
    c = mix(c, paper * (1 + lit * 0.12)[..., None], land * (1 - known) * 0.80)
    c = c * (0.955 + 0.09 * grain)[..., None] * (0.97 + 0.06 * fine)[..., None]
    out = Image.fromarray((np.clip(c, 0, 1) * 255).astype(np.uint8))
    return waves(stamps(out, e, land, known, wood, dry, r, in_), off, mid)


# ---------------------------------------------------------------- near views
def south():
    return india()


def cover(kind):
    """The real cover of the ground, class by class: 10 trees, 40 fields, 80 water."""
    to = "%s/cover_%s_%d.npy" % (GEO, kind, W)
    if not os.path.exists(to):
        import rasterio
        from rasterio.windows import from_bounds
        north = math.degrees(math.atan(math.sinh(math.radians(TOP))))
        full = np.zeros((H, W), np.uint8)
        for lon in range(int(WEST // 3 * 3), int(EAST) + 1, 3):
            for lat in range(int(SOUTH // 3 * 3), int(north) + 1, 3):
                x0, x1, y0, y1 = max(WEST, lon), min(EAST, lon + 3), max(SOUTH, lat), min(north, lat + 3)
                a, b = at(x0, y1), at(x1, y0)
                h, w = round(b[1]) - round(a[1]), round(b[0]) - round(a[0])
                try:
                    d = rasterio.open("/vsicurl/https://esa-worldcover.s3.eu-central-1.amazonaws.com/v200/2021/map/ESA_WorldCover_10m_2021_v200_N%02dE%03d_Map.tif" % (lat, lon))
                except rasterio.errors.RasterioIOError:
                    continue # open sea has no sheet
                full[round(a[1]):round(a[1]) + h, round(a[0]):round(a[0]) + w] = d.read(1, window=from_bounds(x0, y0, x1, y1, d.transform), out_shape=(h, w))
        np.save(to, full)
    return np.load(to)


def share(a, size):
    return nd.gaussian_filter(a.astype(np.float32), size * K)


def ribbon(pts, wide):
    im = Image.new("L", (W, H))
    d = ImageDraw.Draw(im)
    a = np.array([at(*p) for p in pts])
    t = np.linspace(0, len(a) - 1, len(a) * 24)
    from scipy.interpolate import CubicSpline
    q = CubicSpline(range(len(a)), a)(t)
    for i, (x, y) in enumerate(q):
        w = wide * K * (1 + 0.25 * math.sin(i * 0.13))
        d.ellipse([x - w, y - w, x + w, y + w], fill=255)
    return np.asarray(im, np.float32) / 255


## The Tungabhadra past Hampi, followed on the satellite's picture.
PAMPA = [(76.395, 15.322), (76.405, 15.3275), (76.417, 15.336), (76.426, 15.3405), (76.44, 15.3395), (76.455, 15.3385), (76.465, 15.3365), (76.469, 15.342), (76.4765, 15.3488), (76.486, 15.345),
    (76.493, 15.344), (76.4965, 15.351), (76.51, 15.3585), (76.5205, 15.3675), (76.531, 15.375), (76.54, 15.381), (76.552, 15.391)]


def kishkindha():
    e, k = heights(), cover("kishkindha")
    big, mid, fine, grain = noise(520, 1), noise(150, 2), noise(30, 3), noise(5, 4)
    river = smooth(0.35, 0.6, np.maximum(share(k == 80, 7), share(ribbon(PAMPA, 27), 5)) + (fine - 0.5) * 0.12)
    land = np.ones((H, W), np.float32)
    fields, trees = share(k == 40, 16), share(k == 10, 22)
    # the land of the story: more forest than today
    wood = np.clip(trees * 1.0 + 0.46 + (mid - 0.5) * 0.9 - fields * 0.35, 0, 1.2)
    c = mix(np.broadcast_to(np.array([0.70, 0.73, 0.42], np.float32), (H, W, 3)), (0.82, 0.78, 0.50), smooth(0.35, 0.65, big))
    c = mix(c, (0.62, 0.72, 0.34), fields * 0.5)
    c = mix(c, (0.46, 0.59, 0.33), smooth(0.3, 0.95, wood) * 0.7)
    soft = nd.gaussian_filter(e, 5 * K)
    gy, gx = np.gradient(soft)
    steep = np.hypot(gx, gy) * (W / 3840)
    rise = soft - nd.uniform_filter(soft, int(700 * K) | 1)
    c = mix(c, (0.83, 0.69, 0.57), smooth(8, 45, rise) * 0.75)
    lit = np.clip((gx * 0.6 + gy * 0.9) / 1.3 * (W / 3840), -1, 1)
    c = c * (1 + lit * np.where(lit > 0, 0.20, 0.42))[..., None]
    bank = nd.gaussian_filter(river, 5 * K)
    c = mix(c, (0.90, 0.82, 0.58), smooth(0.02, 0.4, nd.gaussian_filter(river, 14 * K)) * 0.7)
    c = mix(c, (0.20, 0.14, 0.10), smooth(0.2, 0.5, bank) * 0.8)
    deep = nd.distance_transform_edt(river > 0.5).astype(np.float32) / K
    wet = mix(np.broadcast_to(np.array([0.44, 0.66, 0.66], np.float32), (H, W, 3)), (0.17, 0.39, 0.49), smooth(0, 26, deep))
    line = np.exp(-((deep + (fine - 0.5) * 8 - 11) / 2.0) ** 2) * smooth(0.35, 0.55, mid)
    c = mix(c, mix(wet, (0.88, 0.93, 0.86), line * 0.6), river)
    c = c * (0.955 + 0.09 * grain)[..., None] * (0.97 + 0.06 * fine)[..., None]
    out = Image.fromarray((np.clip(c, 0, 1) * 255).astype(np.uint8))

    def heaps(x, y, r):
        up = rise[y, x]
        if up > 42 and r < 0.75:
            return ("mountain", 175, "")
        if up > 22 and r < 0.7:
            return ("hill", 135, "")
        if up > 9 and r < 0.35 or r < 0.02:
            return ("boulder", 95, "")

    def trees_(x, y, r):
        if r < smooth(0.35, 0.85, wood[y, x]) * 0.62 * (0.35 if rise[y, x] > 22 else 1):
            k = rng.random()
            return ("tree", 84, "deep") if k < 0.38 else ("banyan", 104, "") if k < 0.55 else ("mango", 84, "") if k < 0.7 else ("palm", 88, "") if k < 0.9 else ("bamboo", 80, "")
        if r < 0.05:
            return ("palm", 84, "")
    # Kishkindha in its cave behind the hills, and its huts
    city = [(76.4935, 15.3565, "city", 300)]
    huts = [(76.4835, 15.3515), (76.4865, 15.3500), (76.503, 15.3602), (76.5055, 15.3582), (76.4805, 15.3555)]
    fixed = [(*at(x, y)[::-1], n, w, "") for x, y, n, w in city] + [(*at(x, y)[::-1], "hut", 74, "") for x, y in huts]
    return stamps(out, e, land, land, wood, land * 0, river, land * 99, [(125, heaps), (62, trees_)], fixed)


def bridge():
    e, k = heights(), cover("bridge")
    big, mid, fine, grain = noise(520, 1), noise(150, 2), noise(30, 3), noise(5, 4)
    ground = (k != 80) & (k != 0)
    ground = nd.binary_fill_holes(ground)
    land = smooth(0.4, 0.6, share(ground | nd.binary_closing(ground, iterations=max(1, int(6 * K))), 3.5))
    c = mix(np.broadcast_to(np.array([0.74, 0.74, 0.44], np.float32), (H, W, 3)), (0.87, 0.79, 0.52), smooth(0.35, 0.65, big))
    wood = np.clip(share(k == 10, 20) * 1.1 + 0.28 + (mid - 0.5) * 0.8, 0, 1.2)
    c = mix(c, (0.48, 0.60, 0.33), smooth(0.3, 0.95, wood) * 0.7)
    out, off, in_ = finish_sea(c, land, big, mid, fine, grain, 2.0)

    def trees_(x, y, r):
        if in_[y, x] < 90:
            return ("palm", 84, "") if r < 0.42 else None
        if r < smooth(0.35, 0.85, wood[y, x]) * 0.7:
            k = rng.random()
            return ("palm", 88, "") if k < 0.4 else ("tree", 80, "deep") if k < 0.75 else ("banyan", 98, "") if k < 0.9 else ("tree", 72, "light")
    out = stamps(out, e, land, land * 0 + 1, wood, land * 0, land * 0, in_, [(62, trees_)], [(*at(79.3174, 9.283)[::-1], "temple", 120, "")])
    return waves(out, off, mid)


def stamps(out, e, land, known, wood, dry, river, in_, sown=None, fixed=()):
    sheet = Image.open(SLICE + "/assets/ui/map_stamps.png").convert("RGBA")
    NAMES = ["tree", "mango", "banyan", "palm", "bamboo", "dead", "reeds", "lotus", "boulder", "hill", "mountain", "temple", "city", "hut"]
    made = {}

    def cut(name, wide, tone):
        key = (name, int(wide), tone)
        if key not in made:
            i = NAMES.index(name)
            s = sheet.crop((i % 8 * 192, i // 8 * 192, i % 8 * 192 + 192, i // 8 * 192 + 192)).resize((int(wide),) * 2, Image.LANCZOS)
            a = np.asarray(s, np.float32).copy()
            t = {"": (1, 1, 1), "deep": (0.86, 0.95, 0.9), "light": (1.25, 1.2, 0.95), "snow": None, "earth": (1.0, 0.9, 0.78)}[tone]
            if t is None: # snow from the top down
                k = np.linspace(1, 0.1, a.shape[0])[:, None, None]
                a[..., :3] = a[..., :3] * (1 - 0.72 * k) + np.array([246, 246, 250]) * 0.72 * k
            else:
                a[..., :3] = np.clip(a[..., :3] * t, 0, 255)
            made[key] = Image.fromarray(a.astype(np.uint8))
        return made[key]
    rough = nd.uniform_filter(e, int(60 * K) | 1)
    rough = np.sqrt(np.maximum(nd.uniform_filter(e * e, int(60 * K) | 1) - rough ** 2, 0))
    wet = nd.maximum_filter(river, int(15 * K) | 1)
    todo = []

    def sow(step, choose):
        step *= K
        for j in range(int(H / step)):
            for i in range(int(W / step)):
                x, y = (i + 0.5 + rng.uniform(-0.42, 0.42)) * step, (j + 0.5 + rng.uniform(-0.42, 0.42)) * step
                xi, yi = int(x), int(y)
                if not (0 <= xi < W and 0 <= yi < H) or known[yi, xi] < 0.62 or land[yi, xi] < 0.5 or in_[yi, xi] < 11 or wet[yi, xi] > 0.3:
                    continue
                q = choose(xi, yi, rng.random())
                if q:
                    todo.append((y, x, q[0], q[1] * rng.uniform(0.88, 1.12), q[2]))

    near = 1.0 if EAST - WEST > 40 else 0.55 # the same hill is broader when seen from nearer

    def heaps(x, y, r):
        h, s = e[y, x], rough[y, x]
        if h > 3600 and r < 0.75:
            return ("mountain", 92, "snow")
        if h > 1500 and r < 0.6:
            return ("mountain", 78, "")
        if s > 150 * near and r < 0.75:
            return ("hill", 58, "")
        if s > 75 * near and r < 0.35:
            return ("boulder", 46, "earth")

    def trees(x, y, r):
        w = wood[y, x]
        lat, h = LAT[y, x], e[y, x]
        if h > 2600:
            return
        if lat < 14 and in_[y, x] < 46 and r < 0.6:
            return ("palm", 38, "")
        if dry[y, x] > 0.6:
            return ("dead", 26, "") if r < 0.03 else None
        if r < smooth(0.42, 0.85, w) * 0.88:
            k = rng.random()
            return ("tree", 38, "deep") if k < 0.6 else ("banyan", 46, "") if k < 0.75 else ("palm", 38, "") if k < 0.85 and lat < 20 else ("bamboo", 36, "") if k < 0.92 else ("tree", 34, "light")
        if r < 0.035:
            return ("tree", 32, "light")
    for step, choose in sown or [(64, heaps), (27, trees)]:
        sow(step, choose)
    for f in fixed: # nothing stands in front of what matters
        todo[:] = [t for t in todo if not (abs(t[1] - f[1]) < f[3] * K * 0.45 and -f[3] * K * 0.75 < t[0] - f[0] < f[3] * K * 0.3)]
    todo += fixed
    todo.sort()
    out = out.convert("RGBA")
    shade = Image.new("L", (W, H))
    d = ImageDraw.Draw(shade)
    for y, x, n, w, t in todo:
        w *= K
        d.ellipse([x - w * 0.25, y - w * 0.1, x + w * 0.42, y + w * 0.1], fill=70)
    out.paste(Image.new("RGBA", (W, H), (50, 40, 25, 255)), (0, 0), shade)
    for y, x, n, w, t in todo:
        w = max(4, w * K)
        s = cut(n, w, t)
        out.alpha_composite(s, (max(0, int(x - s.width / 2)), max(0, int(y - s.height * 0.9))))
    print(len(todo), "stamps")
    return out.convert("RGB")


def waves(out, off, mid):
    """Little strokes of white on the open sea, as the miniatures have them."""
    big = Image.new("L", (W, H))
    d = ImageDraw.Draw(big)
    step = 74 * K
    for j in range(int(H / step * 1.6)):
        for i in range(int(W / step)):
            x, y = (i + (j % 2) * 0.5 + rng.uniform(-0.2, 0.2)) * step, (j + rng.uniform(-0.2, 0.2)) * step / 1.6
            xi, yi = int(x), int(y)
            if 0 <= xi < W and 0 <= yi < H and off[yi, xi] > 130 and rng.random() < 0.35 + (mid[yi, xi] - 0.5) * 2.2:
                r = rng.uniform(9, 15) * K
                a = rng.integers(50, 105)
                for k in (-1, 0, 1):
                    d.arc([x + k * r * 1.7 - r, y - r * 0.6, x + k * r * 1.7 + r, y + r * 0.8], 200, 340, fill=int(a), width=max(1, round(2.4 * K)))
    out.paste(Image.new("RGB", (W, H), (226, 238, 226)), (0, 0), big)
    return out


if __name__ == "__main__":
    os.makedirs(GEO, exist_ok=True)
    for name in [a for a in sys.argv[1:] if a in VIEWS] or list(VIEWS):
        view(name)
        im = globals()[name]()
        to = "/tmp/%s_small.jpg" % name if SMALL else os.path.join(SLICE, "assets", "ui", "maps", name + ".jpg")
        os.makedirs(os.path.dirname(to), exist_ok=True)
        im.save(to, quality=90)
        print(to, os.path.getsize(to) // 1024, "KB")
