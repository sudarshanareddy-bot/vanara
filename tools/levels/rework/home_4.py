"""The Lamps of Ayodhya, part 4: the meadow before the city, the street of lamps, the river, the hall, the gate.
The street runs along +z from the city gate to a square; there the river lies to the left (-x), the palace to the right."""
import sys
from kit import *

HALF, DEEP = 5.0, 4.0   # half the street; half a house
S = 1.5708
b, low, lines = [], [], []


def house(x, z, turn, seed, floors=2):
    b.append(["town_house", round(x, 1), round(z, 1), turn, 1.0, {"stone": "pale", "seed": seed, "floors": floors}])


# the gate, and the wall that runs on from it
b.append(["tower_front", 0, -36, 0.0, 1.0, {"stone": "pale", "floors": 4}])
for s in (-1, 1):
    for k in range(9):
        b.append(["carved_wall", s * (11 + 4 * k), -35, 0.0, 1.0, {"stone": "pale"}])
# the street: both rows face it, the lanes between them stay open
n = 0
for z in (-24, -15.6, -7.2, 3.6, 12, 20.4, 28.8):
    for s in (-1, 1):
        n += 1
        house(s * (HALF + DEEP + 0.3), z, s * S, n, 2 + (n * 5 % 3 == 0))
    if z not in (-7.2,):
        house(-20, z + 1, -S, n + 20, 3); house(20, z + 1, S, n + 30, 3)
# the short street down to the river: houses left and right of it
for x in (-15.5, -24):
    house(x, 63.5, 0.0, n + int(-x), 2)
# river front: steps without a seam, a small pavilion at each end, houses behind
for k in range(9):
    b.append(["ghat", -30, 18 + 8 * k, S, 1.0, {"stone": "pale"}])
for z in (24, 76):
    b.append(["river_pavilion", -27, z, S, 1.0, {"stone": "pale"}])
# the other bank: the city goes on there
for k in range(13):
    b.append(["ghat", -78, 2 + 8 * k, -S, 1.0, {"stone": "pale"}])
    if k % 4 == 1:
        b.append(["river_pavilion", -81, 2 + 8 * k, -S, 1.0, {"stone": "pale"}])
    house(-88 - k % 2, 2 + 8.4 * k, -S, 60 + k, 2 + k % 2)
b.append(["temple_red", -104, 44, S, 1.3]); b.append(["stone_temple", -104, 84, S, 1.2])
# the palace, and before it the open hall
b.append(["pillared_hall", 24, 50, S, 1.0, {"stone": "pale", "bays": [4, 3], "high": 6, "open": True}])
b.append(["palace_front", 40, 50, S, 1.0, {"stone": "pale"}])

for z in range(-29, 35, 4):
    low += [[-HALF + 0.7, z], [HALF - 0.7, z + 2]]
for a in range(8):
    if a not in (0, 2, 4, 6):
        low.append([round(9 * math.sin(a * math.tau / 8 + .1), 1), round(50 + 9 * math.cos(a * math.tau / 8 + .1), 1)])
low += [[x, 50 + s * 5.2] for x in (-12, -17, -22) for s in (-1, 1)] + [[-28.6, z] for z in range(30, 72, 3)]


def behind(at, half, yaw, shows, tilt, high):
    return {"look": "behind", "at": at, "half": half, "yaw": yaw, "shows": shows, "tilt": tilt, "high": high, "climb": True}


d = {"id": "rw_home_4", "name": "The Lamps of Ayodhya", "kicker": "CHAPTER ELEVEN", "intro": "Ayodhya. The king is coming home.", "goal": "Go with Rama to the city",
     "chapter": -1, "seed": 41, "realm": "garden", "source": "Valmiki's Ramayana, Yuddha Kanda 127 and 128",
     "land": {"middle": [-28, 5], "half": [84, 100]}, "land_look": {"water": "none", "paved": 1.0, "slab": [0.62, 0.57, 0.47]}, "country": {"hills": 0.15, "places": []},
     "start": [0, -88], "town": True,
     "lines": [{"do": "river", "wide": 44, "deep": 3.2, "way": [[-57, -120, 100], [-57, 0, 100], [-57, 60, 100], [-57, 130, 100]]}],
     "trail": [[0, -90, 0, 50, HALF], [0, 50, 0, 50, 10], [0, 50, -30, 50, 7], [-27, 16, -27, 84, 3.2], [0, 50, 18, 50, 8]],
     "sky": {"time": "day", "weather": "clear", "changes": [{"after": "sandals", "time": "evening"}, {"after": "street", "time": "night"}, {"after": "river", "time": "morning"}]},
     "buildings": b,
     "views": [behind([0, -68], [9, 22], 0, 12, 7, 2.2),  # the gate grows before him
               behind([0, -33], [6, 13], 0, 8, 5, 1.7),  # through it, the camera too
               behind([0, 10], [8, 30], 0, 12, 9, 2.2),
               behind([-20, 50], [8, 13], 270, 14, 9, 2.2)],
     "extras": [{"do": "free_lamps", "id": "lamps", "at": [0, 0], "low": low, "when": ["done:sandals"], "all": ["done:street"], "day": ["done:river"], "bank": -36}],
     "tasks": [{"type": "reach", "id": "sandals", "title": "Two sandals", "goal": "Go with Rama to the city", "area": [0, -62, 6], "main": True},
               {"type": "reach", "id": "street", "title": "The city of lamps", "goal": "", "area": [-22, 50, 5], "main": True, "after": "sandals"},
               {"type": "reach", "id": "river", "title": "The river", "goal": "", "area": [-29, 50, 2], "main": True, "after": "street"}]}
write(d, {})
