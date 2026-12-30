"""The curve of a river as slice/lines.gd and slice/river_way.gd draw it: places by s (metres down the river) and l
(metres to the right of its middle)."""
import bisect, math

STEP = 1.5


class River:
    def __init__(s, way, wide):
        p = [(q[0], q[1], wide * 0.5 * (q[2] if len(q) > 2 else 100) / 100) for q in way]
        lean = []
        for i in range(len(p)):
            a, b, c = p[max(i - 1, 0)], p[min(i + 1, len(p) - 1)], p[i]
            before, after = max(math.dist(c[:2], a[:2]), 1e-3), max(math.dist(b[:2], c[:2]), 1e-3)
            if i == 0: lean.append([(b[k] - c[k]) / after for k in range(3)])
            elif i == len(p) - 1: lean.append([(c[k] - a[k]) / before for k in range(3)])
            else: lean.append([((c[k] - a[k]) / before * after + (b[k] - c[k]) / after * before) / (before + after) for k in range(3)])
        s.pts = []
        for i in range(len(p) - 1):
            far = math.dist(p[i][:2], p[i + 1][:2])
            n = max(math.ceil(far / STEP), 1)
            for k in range(n):
                t = k / n
                s.pts.append([p[i][j] * (2 * t**3 - 3 * t * t + 1) + lean[i][j] * far * (t**3 - 2 * t * t + t) + p[i + 1][j] * (3 * t * t - 2 * t**3) + lean[i + 1][j] * far * (t**3 - t * t) for j in range(3)])
        s.pts.append(list(p[-1]))
        s.far = [0.0]
        for a, b in zip(s.pts, s.pts[1:]):
            s.far.append(s.far[-1] + math.dist(a[:2], b[:2]))
        s.long = s.far[-1]

    def raw(s, d):
        d = min(max(d, 0), s.long)
        i = min(max(bisect.bisect_left(s.far, d) - 1, 0), len(s.pts) - 2)
        k = (d - s.far[i]) / max(s.far[i + 1] - s.far[i], 1e-3)
        return [a + (b - a) * k for a, b in zip(s.pts[i], s.pts[i + 1])]

    def half(s, d):
        return s.raw(d)[2]

    def ahead(s, d):
        a, b = s.raw(d - 6), s.raw(d + 6)
        n = math.dist(a[:2], b[:2])
        return ((b[0] - a[0]) / n, (b[1] - a[1]) / n)

    def yaw(s, d):
        a = s.ahead(d)
        return math.degrees(math.atan2(a[0], a[1]))

    def at(s, d, l=0.0):
        m, a = s.raw(d), s.ahead(d)
        return [round(m[0] - a[1] * l, 2), round(m[1] + a[0] * l, 2)]
