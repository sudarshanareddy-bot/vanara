"""Test ground for slice/extras/long_ray.gd: hands, a mirror on wheels, a fixed mirror, a pool, a false wall, a row, a wheel."""
from kit6 import *

deco = kerbs(20, 0, 7, 6)
deco += [item("pillar", u, 6.6, tall=7) for u in (-10, -3, 4)]
write({
    "id": "test_long_ray", "name": "The Long Ray (test)", "intro": "", "goal": "", "chapter": -1, "realm": "cave", "seed": 61, "mix": False,
    "start": p(-9, -3), "land": land([(-14, -9), (40, 9)], 14), "trail": [[*p(-6, 0), *p(6, 0), 8]],
    "sky": {"time": "glow", "weather": "clear", "changes": []}, "grown": {"surya": 1},
    "extras": [
        {"do": "halls", "id": "halls", "rooms": [room(0, 0, 13, 8, 6), room(32, 0, 5, 6, 6)], "ways": [way((12, 0, 6, 6), (28, 0, 6, 6))], "pits": [room(20, 0, 7, 10, -6)]},
        {"do": "small_sun", "id": "sun", "rows": [{**row(13.8, 0, 26.2, 0, 6, 12), "strong": True}]},
        {"do": "long_ray", "id": "ray",
         "hands": [{"id": "h1", "at": p(-10, 5), "yaw": RIGHT}],
         "mirrors": [{"id": "m1", "rail": [p(-6, 5), p(8, 5)], "stops": [0.0, 0.5, 1.0], "place": 0.0, "sets": [0, 90, 180, 270], "now": 1},
                     {"id": "m2", "at": p(8, 0), "sets": [0, 90, 180, 270], "now": 0}],
         "pools": [{"id": "p1", "at": p(1, -2), "r": 2.6}],
         "walls": [{"id": "w1", "at": p(11.5, 0), "yaw": LEFT, "size": [8, 4, 0.5]}],
         "wheels": [{"id": "s1", "at": p(36, 0), "yaw": LEFT, "r": 1.3, "y": 8.2, "post": True, "stay": 10, "opens": "f1"}]},
        {"do": "flag", "id": "f1"},
        {"do": "ornaments", "id": "deco", "items": deco, "gold": 0.4},
    ]})
