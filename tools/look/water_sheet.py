"""Works out the pictures all water of the game is painted with (slice/water.gdshaderinc). Every one repeats without a seam.

python3 tools/look/water_sheet.py [out folder]     needs numpy, pillow, scipy

water_n.png: bumps of wind waves of many lengths, summed as the sea sums them.
water_f.png: red foam (its bright lines are the last to go when it thins out), green light at the bottom of moving
             water (caustics), blue soft clouds for everything that must not look even.
"""
import os, sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates
from scipy.spatial import cKDTree

N = 1024
R = np.random.default_rng(11)


def waves(power, lo, hi, way=None):
    """A heap of waves whose lengths fit the tile: cycles a tile from lo to hi."""
    f = np.fft.fftfreq(N, 1 / N)
    kx, ky = np.meshgrid(f, f)
    k = np.hypot(kx, ky) + 1e-9
    a = k ** -power * ((k >= lo) & (k <= hi))
    if way is not None:
        a = a * (.25 + .75 * np.abs((kx * way[0] + ky * way[1]) / k) ** 2)
    h = np.fft.ifft2(np.fft.fft2(R.normal(size=(N, N))) * a).real
    return (h - h.mean()) / h.std()


def cells(n, seed):
    """Distance to the nearest and second nearest of n points, on a tile."""
    p = np.random.default_rng(seed).random((n, 2))
    # push them apart a little: bubbles do not sit in one another
    for _ in range(4):
        t = cKDTree(p, boxsize=1)
        d, i = t.query(p, 2)
        p = (p + (p - p[i[:, 1]] + ((p - p[i[:, 1]]) < -.5) * 1.0 - ((p - p[i[:, 1]]) > .5) * 1.0) * .18) % 1
    y, x = np.mgrid[0:N, 0:N] / N
    bend = [waves(1.6, 2, 14) * .010 for _ in range(2)]
    q = np.stack([(x + bend[0]) % 1, (y + bend[1]) % 1], -1).reshape(-1, 2)
    d, _ = cKDTree(p, boxsize=1).query(q, 2)
    s = np.sqrt(1 / n)
    return (d[:, 0] / s).reshape(N, N), (d[:, 1] / s).reshape(N, N)


def ranked(a):
    """The same picture with every grey equally common, so that a threshold of .7 leaves just .3 of it."""
    r = np.empty(a.size)
    r[np.argsort(a, None)] = np.linspace(0, 1, a.size)
    return r.reshape(a.shape)


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), "../../slice/assets/env/water")
    os.makedirs(out, exist_ok=True)
    h = waves(2.1, 2, 90, (.8, .6)) * .8 + waves(1.7, 8, 160, (.3, 1)) * .25
    h = h + .18 * np.abs(waves(1.9, 4, 60)) * -1  # crests sharper than troughs
    gx, gy = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 9.0, (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 9.0
    gx, gy = gx / max(gx.std(), gy.std()) * .32, gy / max(gx.std(), gy.std()) * .32
    n = np.stack([-gx, -gy, np.ones_like(h)], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    put = lambda a: np.clip(a * 255 + .5, 0, 255).astype(np.uint8)
    Image.fromarray(put(n * .5 + .5)).save(os.path.join(out, "water_n.png"))
    # foam: walls between bubbles of three sizes, thick in some places and torn in others
    lace = 0
    for count, seed, much in ((90, 1, .50), (420, 2, .34), (2200, 3, .22)):
        a, b = cells(count, seed)
        lace = lace + much * np.exp(-((b - a) / .20) ** 1.2)
    cloud = waves(1.7, 2, 24)
    foam = ranked(gaussian_filter(lace, .7, mode="wrap") + .16 * cloud + .02 * waves(.6, 40, 300))
    # caustics: rays of light bent by a small swell, counted where they land
    s = waves(2.9, 3, 26)
    sx, sy = (np.roll(s, -1, 1) - np.roll(s, 1, 1)) / 2, (np.roll(s, -1, 0) - np.roll(s, 1, 0)) / 2
    k = 13.0 / max(sx.std(), sy.std())
    light = np.zeros(N * N)
    y, x = np.mgrid[0:N, 0:N].astype(float)
    for _ in range(6):
        jx, jy = R.random((2, N, N))
        px, py = x + jx, y + jy
        ox = map_coordinates(sx, [py, px], order=1, mode="wrap") * k
        oy = map_coordinates(sy, [py, px], order=1, mode="wrap") * k
        idx = (np.floor(py - oy).astype(int) % N) * N + np.floor(px - ox).astype(int) % N
        light += np.bincount(idx.ravel(), minlength=N * N)
    light = gaussian_filter(light.reshape(N, N) / 6, 1.3, mode="wrap")
    light = np.clip(light / 4.2, 0, 1) ** .8
    soft = ranked(waves(1.9, 1, 40))
    Image.fromarray(np.dstack([put(foam), put(light), put(soft)])).save(os.path.join(out, "water_f.png"))
    top = np.hstack([put(n * .5 + .5), np.dstack([put(np.clip((foam - .7) * 4, 0, 1))] * 3)])
    low = np.hstack([np.dstack([put(light)] * 3), np.dstack([put(np.clip((foam - .25) * 2, 0, 1))] * 3)])
    Image.fromarray(np.vstack([top, low])).resize((900, 900)).save("/tmp/water_see.png")


def extras(out):
    put = lambda a: (np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)
    """puff.png: one torn little cloud of spray. wet.png, wet_orm.png: how a fall darkens and shines up the rock beside it."""
    m = 256
    y, x = np.mgrid[0:m, 0:m] / (m - 1) * 2 - 1
    R2 = np.random.default_rng(4)
    n = sum(gaussian_filter(R2.standard_normal((m, m)), s) * s ** 1.6 for s in (3, 7, 16, 34))
    n = (n - n.min()) / (n.max() - n.min())
    a = np.clip((1 - np.hypot(x, y)) * 1.5, 0, 1) ** 1.3 * np.clip((n - .28) * 2.2, 0, 1)
    Image.fromarray(np.dstack([put(np.ones((m, m)))] * 3 + [put(a)])).save(os.path.join(out, "puff.png"))
    runs = sum(gaussian_filter(R2.standard_normal((m, m)), (s * 9, s)) * s for s in (2.5, 6, 14))
    runs = (runs - runs.mean()) / runs.std()
    v = (y + 1) / 2
    k = np.clip((1.02 - np.abs(x)) * 2.4 + runs * .28 - .25 + v * .25, 0, 1) * np.clip((1 - np.abs(y)) * 14, 0, 1)
    k = gaussian_filter(k, .8)
    Image.fromarray(np.dstack([put(np.full((m, m), c)) for c in (.055, .062, .058)] + [put(k * .9)])).save(os.path.join(out, "wet.png"))
    Image.fromarray(np.dstack([put(np.full((m, m), 1.)), put(np.full((m, m), .16)), put(np.zeros((m, m))), put(k)])).save(os.path.join(out, "wet_orm.png"))


if __name__ == "__main__":
    here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../slice/assets/env/water")
    extras(here)
    if "extras" not in __import__("sys").argv:
        main()
