## Writes the level builder's file "The Hall of Two Doors" (the Ashvins, the first god power of the game).
##   python3 tools/builder_levels/two_doors.py [folder]     (usual: beside this script)
## The twin stands where he is sent (12 m at most) for 20 seconds; he walks, and cannot climb. Pressed again, Angada and
## he change places through any wall. Each room uses one of these. Played through by slice/tests/doors_tests.gd.
import json, os, sys

CUT, ROOF, T = 5.0, 7.4, 0.8 # walls are seen from above up to CUT; roofs lie out of that picture
pieces, views, buildings, tasks, lamps, trail, folk = [], [], [], [], [], [], []


def r(v): return round(float(v), 3)


def box(x0, z0, x1, z1, y0, y1):
    lap = 0.02
    x0, z0, x1, z1 = x0 - lap, z0 - lap, x1 + lap, z1 + lap
    pieces.append({"kind": "block", "id": "", "at": [r((x0 + x1) / 2), r((z0 + z1) / 2)], "yaw": 0, "wide": r(x1 - x0), "deep": r(z1 - z0), "high": r(y1 - y0), "up": r(y0)})


def roof(x0, z0, x1, z1, y):
    box(x0, z0, x1, z1, y, y + 0.5)
    pieces[-1]["roof"] = True


def piece(kind, id_, x, z, **more): pieces.append({"kind": kind, "id": id_, "at": [x, z], **more})


def wall(x0, z0, x1, z1, high=ROOF, holes=()):
    """A wall along x or z. holes: [(middle, width)]; over a hole hangs a thin lintel, so nobody climbs over the door."""
    along = x1 - x0 > z1 - z0
    a, end = (x0, x1) if along else (z0, z1)
    for m, w in sorted(holes) + [(end + 50, 100)]:
        b = m - w / 2
        if b > a:
            box(*((a, z0, b, z1) if along else (x0, a, x1, b)), 0, high)
        if b >= end - 0.01:
            break
        c, e = m - w / 2, m + w / 2
        mid = (z0 + z1) / 2 if along else (x0 + x1) / 2
        for lo, hi, t in ((2.75, CUT, 0.1), (CUT, high, T / 2)):
            box(*((c, mid - t, e, mid + t) if along else (mid - t, c, mid + t, e)), lo, hi)
        a = e


def torch(*spots):
    for x, z in spots: piece("fire", "", x, z, look="torch", lit=True)


def above(x, z, half_x, half_z, shows):
    views.append({"look": "above", "at": [x, z], "half": [half_x, half_z], "yaw": 0, "shows": shows, "tilt": 84, "high": 0, "line": False, "follow": False, "cut": True, "secs": 1.2})


W = 3.7 # a doorway: a door of 3 m between its two posts
# ------------------------------------------------ 1. one plate, one door
wall(-10.8, 30, 10.8, 30.8, holes=[(0, 4)])
wall(-10.8, 30.8, -10, 48); wall(10, 30.8, 10.8, 48)
wall(-12.8, 48, 10.8, 48.8, 12, holes=[(0, W)])
roof(-10.8, 30, 10.8, 48, ROOF)
piece("plate", "p1", -6, 39, opens=["d1"], stay=0)
piece("door", "d1", 0, 48.4, yaw=0, wide=3, stay=0.6)
torch((-9, 32), (9, 32), (-9, 46.5), (9, 46.5))
above(0, 39.4, 14, 8.2, 38)
# ------------------------------------------------ 2. the climb, from the side: the lever lies where only Angada gets to
wall(-4.4, 48.8, -3.6, 76, 12)
wall(4, 48.8, 4.8, 76, 12, holes=[(54, W)])
wall(-4.4, 76, 4.8, 76.8, 12)
roof(-4.4, 48.8, 4.8, 76, 12)
box(-3.6, 60, 4, 61, 0, 6.2)
box(-2.4, 57.6, 2.6, 59.2, 2.4, 2.8); box(-2.4, 61.8, 2.6, 63.4, 2.8, 3.2)
piece("lever", "l2", 0, 73.5, opens=["d2"], stay=4)
piece("door", "d2", 4.4, 54, yaw=90, wide=3, stay=0)
torch((3.2, 50), (3.2, 58), (3.2, 65), (3.2, 72))
views.append({"look": "side", "at": [0, 62.4], "half": [14, 2.2], "yaw": 90, "shows": 31, "tilt": 6, "high": 5.4, "line": False, "follow": False, "cut": True, "secs": 1.2})
# the passage behind it
wall(9.4, 48.8, 10.2, 78); wall(4.8, 48.8, 9.4, 49.6)
roof(4.8, 48.8, 10.2, 78, ROOF)
torch((8.6, 58), (8.6, 70))
above(7, 63.4, 3.6, 14.4, 56)
# ------------------------------------------------ 3. two halves: what one opens, the other passes
wall(-10.8, 78, 10.8, 78.8, holes=[(7, 4)])
wall(-10.8, 78.8, -10, 104); wall(10, 78.8, 10.8, 104)
wall(-10, 85.6, 10, 86.4, holes=[(-5, W), (5, W)])
wall(-10, 95.6, 10, 96.4, holes=[(-5, W)])
wall(-0.4, 86.4, 0.4, 95.6)
wall(-10.8, 104, 10.8, 104.8, holes=[(0, 4)])
roof(-10.8, 78, 10.8, 104.8, ROOF)
for id_, x, z in (("dl1", -5, 86), ("dr1", 5, 86), ("dl2", -5, 96)):
    piece("door", id_, x, z, yaw=0, wide=3, stay=0.8, needs="one")
piece("plate", "v0", 1, 82, opens=["dl1"], stay=0)
piece("plate", "pl", -7, 91.5, opens=["dr1"], stay=0)
piece("plate", "pr", 7, 91.5, opens=["dl2"], stay=0)
piece("lever", "ll", -1.6, 88, opens=["dl1"], stay=5) # nobody stays locked in when the twin fades
piece("lever", "lr", 1.6, 88, opens=["dr1"], stay=5)
torch((-9, 80), (9, 84.5), (-9, 94.5), (9, 94.5), (-9, 102.5), (9, 102.5))
above(0, 91.4, 16, 12.6, 50)
# ------------------------------------------------ 4. the court of the guards, open to the sky
wall(-13.8, 104.8, -13, 130, 6); wall(13, 104.8, 13.8, 130, 6)
wall(-13.8, 104, -10.8, 104.8, 6); wall(10.8, 104, 13.8, 104.8, 6)
wall(-13.8, 130, 13.8, 130.8, holes=[(0, W)])
piece("door", "d4", 0, 130.4, yaw=0, wide=3, stay=-1)
torch((-11, 107), (11, 107), (-4, 128.6), (4, 128.6))
# ------------------------------------------------ 5. the great door: two fires, two plates each
wall(-13.8, 130.8, -13, 154); wall(13, 130.8, 13.8, 154)
wall(-13.8, 154, 13.8, 154.8, holes=[(0, 6.7)])
roof(-13.8, 130, 13.8, 154.8, ROOF)
piece("plate", "a1", -10.5, 136.5, opens=["f1"], stay=0)
piece("plate", "a2", 10.5, 136.5, opens=["f1"], stay=0)
piece("plate", "b1", -9, 147, opens=["f2"], stay=0)
piece("plate", "b2", 10.3, 147, opens=["f2"], stay=0)
wall(7, 142.6, 7.7, 151.4, 3); wall(7.7, 142.6, 13, 143.3, 3); wall(7.7, 150.7, 13, 151.4, 3) # no gate: only he can climb in
piece("fire", "f1", -5.2, 152, look="basket", lit=False, stay=-1, opens=["d5"])
piece("fire", "f2", 5.2, 152, look="basket", lit=False, stay=-1, opens=["d5"])
piece("door", "d5", 0, 154.4, yaw=0, wide=6, stay=-1)
torch((-12, 132), (12, 132))
above(0, 142.4, 18, 11.2, 46)

# ------------------------------------------------ the steps
K = "THE HALL OF TWO DOORS"


def step(type_, id_, title, goal, area, after, **more):
    s = {"type": type_, "id": id_, "title": title, "kicker": K, "goal": goal, "area": area, "entry": more.pop("entry", area[:2]), "main": True}
    if after: s["after"] = after
    s.update(more); tasks.append(s)


step("talk", "word", "Two are missing", "Speak with the old keeper", [-1, 1.5, 4], "", lines=[
    ["elder", "Prince Angada! Your scouts Chapala and Laghu went into the temple at dawn. The great door closed behind them.", 6],
    ["angada", "Then open it again.", 3],
    ["elder", "It cannot be opened by one. This is the house of the Ashvins, the twin gods. Every door in it was made for two.", 6],
    ["angada", "I am alone.", 3],
    ["elder", "So they will send you a brother of light. Send him where a second must stand. Call him again, and you change places. He walks, but he does not climb, and he soon fades.", 8]])
step("fight", "watch", "Those who shut the door", "Defeat the rakshasas before the temple", [0, 19, 9], "word", entry=[0, 14],
     guards=[{"kind": "scout", "at": [-3.5, 20]}, {"kind": "scout", "at": [3.5, 20]}, {"kind": "warrior", "at": [0, 24]}], clear=[[0, 19, 9]])
step("reach", "one", "One plate, one door", "Get through the first door", [0, 52, 2.6], "watch", entry=[0, 33],
     intro="A plate that must be held down. A door far away from it.", done={"title": "He holds the door for you", "lore": "The Ashvins were never seen apart."})
step("reach", "two", "Where only one can climb", "Find a way out of the shaft", [7, 58, 3], "one", entry=[0, 54],
     intro="The lever lies behind the wall, and the door closes fast. Someone should wait beside it.", done={"title": "Two places at once", "lore": "He waited at the door, and you were already there."})
step("reach", "three", "Two halves", "Cross the hall of two halves", [0, 100.5, 3], "two", entry=[7, 80.5],
     intro="What one of you opens, the other passes.", done={"title": "Neither could have done it alone", "lore": "The Ashvins are sons of the Sun, and healers of the gods."})
step("fight", "guards", "The guards of the court", "Defeat the guards", [0, 118, 11], "three", entry=[0, 110], opens=["d4"], late=True,
     intro="They strike at whoever stands nearest. Let that be your brother, and come from behind.",
     guards=[{"kind": "brute", "at": [-4, 121], "health": 1.3}, {"kind": "brute", "at": [4, 121], "health": 1.3}, {"kind": "archer", "at": [-9, 126]}, {"kind": "archer", "at": [9, 126]}, {"kind": "warrior", "at": [0, 124]}], clear=[[0, 118, 11]])
step("reach", "door", "The great door", "Light both fires and open the great door", [0, 159, 3], "guards", entry=[0, 134],
     intro="Two plates for each fire, and both at once.", done={"title": "The door made for two", "lore": "It opens as lightly as a leaf."})
step("talk", "found", "Found", "Speak with Chapala", [0, 164, 5], "door", lines=[
    ["chapala", "We heard two of you, my prince. Two steps, two voices. Who is with you?", 5],
    ["angada", "A brother. He has just gone.", 3],
    ["laghu", "He looked exactly like you!", 3],
    ["angada", "Then he looked tired. Come. We are going home.", 4]])
trail += [[0, -4, 0, 28, 9], [0, 28, 0, 104, 18], [0, 104, 0, 156, 26], [0, 156, 0, 176, 10]]
folk += [{"who": "elder", "at": [-2.4, 2.2], "yaw": 200, "look": "runner", "tint": "d8d2c8"},
         {"who": "chapala", "at": [-1.4, 166], "yaw": 180, "look": "runner"}, {"who": "laghu", "at": [1.6, 166.4], "yaw": 180, "look": "runner"}]
for id_, name, x, z, dx in (("td_gate", "The Temple Gate", 5.5, 9, -2.1), ("td_shaft", "The Shaft", 8.4, 75.4, 0), ("td_court", "The Court", -8, 106.8, 2.1), ("td_great", "The Great Door", 6, 133, -2.1)):
    lamps.append({"id": id_, "name": name, "at": [x, z], "wake": [x + dx, z - (2.1 if not dx else 0)]})
for k, x, z, t, s in (("pillar_carved", -5, 28, 0.4, 1.0), ("pillar_carved", 5, 28, 0.4, 1.0), ("lamp_tower", -9, 20, 0, 0.8), ("lamp_tower", 9, 20, 0, 0.8), ("pillar_carved", -9, 116, 0.4, 0.9), ("pillar_carved", 9, 116, 0.4, 0.9), ("temple_red", 0, 184, 3.1416, 1.0)):
    buildings.append([k, x, z, t, s])

level = {
    "about": "Made by tools/builder_levels/two_doors.py. One of the nine power levels.",
    "format": 1, "name": "The Hall of Two Doors", "kicker": "THE ASHVINS, THE TWIN GODS",
    "intro": "Every door in this temple was made for two. Angada is alone.",
    "goal": "Free Chapala and Laghu", "chapter": -1, "source": "Side story", "gift": "ashvins", "realm": "hills", "seed": 52,
    "land": {"middle": [0, 88], "half": [30, 104]}, "start": [0, -3], "trail": trail, "sky": {"time": "morning", "weather": "clear", "changes": []},
    "pieces": pieces, "views": views, "lamps": lamps, "folk": folk, "tasks": tasks, "camps": [], "buildings": buildings,
    "ending": {"page": "Never Apart", "kicker": "The Hall of Two Doors", "says": "The doors stand open behind them. On the threshold lie two sets of footprints, side by side, and both are Angada's."},
}

if __name__ == "__main__":
    to = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.abspath(__file__))
    with open(os.path.join(to, "my_the_hall_of_two_doors.json"), "w") as f:
        json.dump(level, f, indent="\t", ensure_ascii=False)
    story = dict(level, chapter=2, number=7, source="Side story: this house of the Ashvins is our invention")
    del story["about"]
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "slice", "levels", "c1_07_two_doors.json"), "w") as f: # the same level in its chapter
        json.dump(story, f, indent=1, ensure_ascii=False)
    print(len(pieces), "pieces")
