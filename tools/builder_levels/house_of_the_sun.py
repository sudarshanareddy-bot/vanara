## Writes the level builder's file "The House of the Sun" (Surya, the first of the nine god-power levels).
##   python3 tools/builder_levels/house_of_the_sun.py [folder]     (usual: beside this script)
## The light galleries are stone corridors with a roof: only light gets in, through a window too low and too flat for
## Angada. From above the roof is cut away, so the player sees the way of the light. light_check.py proves that no light
## from his hand reaches a sun stone without the mirrors.
import json, math, os, random, sys

W = 0.4      # thickness of a gallery's walls
CUT = 5.0    # up to here the walls are seen from above; what is higher is cut away there
ROOF = 7.6   # and here the roof lies, out of that picture

pieces, views, buildings, tasks, lamps, shape, trail, folk = [], [], [], [], [], [], [], []


def r(v):
    return round(float(v), 3)


def box(x0, z0, x1, z1, y0, y1, lap=0.02):
    """A stone block between two corners, from y0 to y1 above the ground; neighbours lap, or light finds the seam."""
    x0, z0, x1, z1 = x0 - lap, z0 - lap, x1 + lap, z1 + lap
    pieces.append({"kind": "block", "id": "", "at": [r((x0 + x1) / 2), r((z0 + z1) / 2)], "yaw": 0,
                   "wide": r(abs(x1 - x0)), "deep": r(abs(z1 - z0)), "high": r(y1 - y0), "up": r(y0)})


def piece(kind, id_, x, z, **more):
    pieces.append({"kind": kind, "id": id_, "at": [x, z], **more})


def rects(cells, xs, zs):
    """Joins the cells of a grid into as few rectangles as is easy."""
    left, out = set(cells), []
    while left:
        i, j = min(left, key=lambda c: (c[1], c[0]))
        i1 = i
        while (i1 + 1, j) in left:
            i1 += 1
        # as long as possible one way or the other
        j1 = j
        while (i, j1 + 1) in left:
            j1 += 1
        if xs[i1 + 1] - xs[i] >= zs[j1 + 1] - zs[j]:
            j1 = j
            while all((a, j1 + 1) in left for a in range(i, i1 + 1)):
                j1 += 1
        else:
            i1 = i
            while all((i1 + 1, b) in left for b in range(j, j1 + 1)):
                i1 += 1
        for a in range(i, i1 + 1):
            for b in range(j, j1 + 1):
                left.discard((a, b))
        out.append((xs[i], zs[j], xs[i1 + 1], zs[j1 + 1]))
    return out


ROOMS = [] # where the light runs and he cannot be: for light_check.py


def gallery(ways, windows, half=1.0):
    """Corridors for the light along straight ways [(x0,z0,x1,z1)], closed all round but for low windows."""
    rooms = [(min(a, c) - half, min(b, d) - half, max(a, c) + half, max(b, d) + half) for a, b, c, d in ways]
    ROOMS.extend(rooms)
    xs = sorted({r(v) for q in rooms for v in (q[0] - W, q[0], q[2], q[2] + W)} | {r(v) for w in windows for v in (w[0], w[2])})
    zs = sorted({r(v) for q in rooms for v in (q[1] - W, q[1], q[3], q[3] + W)} | {r(v) for w in windows for v in (w[1], w[3])})
    free, wall, pane = set(), set(), set()
    inside = lambda q, x, z, m=0.0: q[0] - m < x < q[2] + m and q[1] - m < z < q[3] + m
    for i in range(len(xs) - 1):
        for j in range(len(zs) - 1):
            x, z = (xs[i] + xs[i + 1]) / 2, (zs[j] + zs[j + 1]) / 2
            if any(inside(q, x, z) for q in rooms):
                free.add((i, j))
            elif any(inside(w, x, z) for w in windows):
                pane.add((i, j))
            elif any(inside(q, x, z, W) for q in rooms):
                wall.add((i, j))
    for q in rects(wall, xs, zs):
        box(*q, 0.0, CUT)
    for q in rects(pane, xs, zs): # a window: light passes, he does not
        box(*q, 0.0, 0.9)
        box(*q, 1.7, CUT)
    for q in rects(wall | pane, xs, zs):
        box(*q, CUT, ROOF)
    for q in rects(free | wall | pane, xs, zs):
        box(*q, ROOF, ROOF + 0.5)


def ridge(z, door, high=4.0):
    """A low ridge of rock across the hill, with a way through."""
    for s in (-1, 1):
        shape.append({"do": "cliff", "wide": 1.8, "high": high, "way": [[s * (door / 2 + 2.6), z], [s * 26, z]]})


# ---------------------------------------------------------------- 1. The mouth of the hill
trail += [[0, -4, 0, 24, 9], [0, 24, 0, 34, 6]]
folk.append({"who": "elder", "at": [-2.4, 2.2], "yaw": 200, "look": "runner", "tint": "d8d2c8"})
lamps.append({"id": "hos_mouth", "name": "The Mouth of the Hill", "at": [5.5, 1.5], "wake": [3.4, 1.5]})
piece("spring", "pool1", 3.5, 9.5, opens=["first_light"], stay=-1)
# ---------------------------------------------------------------- 2. The dark shaft, from the side
X, FRONT, BACK = 2.6, -2.4, 5.6 # the ledges reach from FRONT to X; before them a gap, so that the cut of the picture meets no stone


def shaft(z0, z1, y0, y1, whole=False):
    box(FRONT, z0, X, z1, y0, y1)
    if whole: # a wall must also shut the gap; this part lies before the cut and is never seen
        box(-3.6, z0, FRONT, z1, y0, y1)
        box(X, z0, BACK, z1, y0, y1)


box(BACK, 30, BACK + 0.8, 58, 0, 13)
box(-4.4, 30, -3.6, 58, 0, 13)
box(-4.4, 30, BACK + 0.8, 58, 13, 13.6)
for z in (30, 57): # the two doorways
    box(-3.6, z, -2.0, z + 1, 0, 4)
    box(2.0, z, BACK, z + 1, 0, 4)
    shaft(z, z + 1, 4, 13, True)
shaft(38, 39, 0, 5.6, True)              # a wall to climb over
shaft(33.6, 35.4, 1.7, 2.1)              # ledges before it
shaft(35.6, 37.0, 3.7, 4.1)
shaft(41.0, 43.0, 2.0, 2.4)              # and behind it, up to a ledge that leads nowhere
shaft(44.4, 46.2, 4.1, 4.5)
shaft(41.2, 43.0, 6.2, 6.6)
shaft(45.0, 49.0, 8.2, 8.6)
shaft(49, 50, 3.1, 13, True)            # the last wall: below, it was never there
piece("veil", "veil1", 0.9, 49.5, yaw=0, wide=8.4, stay=-1)
piece("spring", "pool2", 0, 53.6, opens=["shaft"], stay=-1)
for z in (32.2, 43.7, 55.9): # behind the ledges, which stand dark before them
    piece("fire", "", 4.2, z, look="torch", lit=True)
camps = [{"id": "shaft_dark", "at": [0, 44], "burnt": 0, "guards": [{"kind": "ghoul", "at": [0, 42.2]}, {"kind": "ghoul", "at": [0, 47]}], "beaten": "The shaft is quiet"}]
trail += [[0, 34, 0, 58, 8]]
views.append({"look": "side", "at": [0, 44], "half": [14.6, 2.2], "yaw": 90, "shows": 31, "tilt": 6, "high": 5.4, "line": True, "follow": False, "cut": True, "secs": 1.2})
# ---------------------------------------------------------------- 3. The hall of mirrors, from above
trail += [[0, 58, 0, 84, 17]]
gallery([(6, 67.2, -6, 67.2), (-6, 67.2, -6, 75.6)], [(5.1, 65.8, 6.9, 66.2)])
piece("mirror", "m1", 6, 67.2, yaw=135, step=45)
piece("mirror", "m2", -6, 67.2, yaw=225, step=45)
piece("sunstone", "sun1", -6, 75.4, opens=["spring", "stone1", "door1"], stay=-1)
views.append({"look": "above", "at": [0, 69.6], "half": [17, 11.6], "yaw": 0, "shows": 44, "tilt": 87, "high": 0, "line": False, "follow": False, "cut": True, "secs": 1.4})
lamps.append({"id": "hos_hall", "name": "The Hall of Mirrors", "at": [-10.5, 61.5], "wake": [-8.4, 61.5]})
ridge(84, 5)
piece("door", "door1", 0, 84, yaw=0, wide=4, stay=-1)
# ---------------------------------------------------------------- 4. Where shadows wait
trail += [[0, 84, 0, 110, 11]]
# ---------------------------------------------------------------- 5. The great hall, from above
trail += [[0, 110, 0, 136, 18]]
gallery([(0, 117, 9, 117), (9, 117, 9, 125), (0, 117, -9, 117), (-9, 117, -9, 124), (-9, 124, 0, 124), (0, 124, 0, 130.6)],
        [(-0.9, 115.6, 0.9, 116.0)])
piece("mirror", "m3", 0, 117, yaw=180, step=45)
piece("mirror", "m4", 9, 117, yaw=225, step=45)
piece("mirror", "m5", -9, 117, yaw=180, step=45)
piece("mirror", "m6", -9, 124, yaw=315, step=45)
piece("mirror", "m7", 0, 124, yaw=225, step=45)
piece("sunstone", "sun2", 9, 125, opens=["spring", "stones", "door2"], stay=-1)
piece("sunstone", "sun3", 0, 130.6, opens=["spring", "stones", "door2"], stay=-1)
piece("veil", "veil2", -4.5, 124, yaw=90, wide=1.8, stay=-1)
views.append({"look": "above", "at": [0, 121.8], "half": [19, 12.6], "yaw": 0, "shows": 47, "tilt": 87, "high": 0, "line": False, "follow": False, "cut": True, "secs": 1.4})
lamps.append({"id": "hos_great", "name": "The Great Hall", "at": [6, 107], "wake": [4, 107]})
ridge(137, 5)
piece("door", "door2", 0, 137, yaw=0, wide=4, stay=-1)
# ---------------------------------------------------------------- 6. The spring, from far to the side
trail += [[0, 137, 0, 156, 11], [0, 156, 0, 190, 10]]
lamps.append({"id": "hos_spring", "name": "The Spring of the House", "at": [-6, 141.5], "wake": [-4, 141.5]})
piece("spring", "spring", 0, 173, opens=["clear_water"], stay=-1)
views.append({"look": "side", "at": [0, 173], "half": [15, 5], "yaw": 90, "shows": 44, "tilt": 10, "high": 7, "line": True, "follow": False, "cut": True, "secs": 2.2})

# ---------------------------------------------------------------- the steps
K = "THE HOUSE OF THE SUN"


def step(type_, id_, title, goal, area, after, **more):
    s = {"type": type_, "id": id_, "title": title, "kicker": K, "goal": goal, "area": area, "entry": more.pop("entry", area[:2]), "main": True}
    if after:
        s["after"] = after
    s.update(more)
    tasks.append(s)


step("talk", "word", "The black stream", "Speak with the elder", [-1, 1.5, 4], "", lines=[
    ["elder", "Prince Angada. Our stream has run black for three days. The children can no longer drink.", 5],
    ["elder", "It rises in the House of the Sun, the old temple inside this hill. Rakshasas have turned its mirrors to the wall.", 6],
    ["angada", "Surya is the father of my uncle Sugriva. I will ask him for his light.", 5],
    ["elder", "Then trust it, Prince. A wall that his light goes through was never stone.", 5]])
step("solve", "first_light", "The first light", "Send Surya's light onto the black pool", [3.5, 9.5, 8], "word", entry=[0.5, 6.5],
     done={"title": "The pool runs clear", "lore": "But the spring that feeds it lies deep inside the hill."})
step("fight", "mouth", "The watchers", "Defeat the watchers of the hill", [0, 21, 9], "first_light", entry=[0, 17],
     guards=[{"kind": "scout", "at": [-3.5, 22]}, {"kind": "scout", "at": [3.5, 23]}, {"kind": "warrior", "at": [0, 26]}, {"kind": "warrior", "at": [-5, 26]}], clear=[[0, 21, 9]])
step("solve", "shaft", "The dark shaft", "Find the black pool beyond the shaft", [0, 44, 14], "mouth", entry=[0, 33],
     intro="The way ends at bare rock. Or seems to.", done={"title": "A wall that was never there", "lore": "What is false cannot bear the light of the Sun."})
step("solve", "stone1", "The hall of mirrors", "Turn the mirrors and wake the sun stone", [0, 70, 14], "shaft", entry=[6, 62.6],
     intro="A sun stone sleeps behind walls that only light can enter.", done={"title": "The first sun stone", "lore": "Somewhere below, a great stone lid has moved a little."})
step("fight", "shadows", "Those who hate the light", "Defeat the ghouls", [0, 97, 10], "stone1", entry=[0, 90],
     intro="They hunt in the dark. Light in their eyes leaves them helpless.",
     guards=[{"kind": "ghoul", "at": [-5, 97]}, {"kind": "ghoul", "at": [5, 98]}, {"kind": "ghoul", "at": [0, 102]}, {"kind": "ghoul", "at": [-6.5, 103]}, {"kind": "ghoul", "at": [6.5, 103]}, {"kind": "warrior", "at": [-3, 105]}, {"kind": "sorcerer", "at": [3, 105]}], clear=[[0, 97, 10]])
step("solve", "stones", "The great hall", "Wake both sun stones", [0, 122, 15], "shadows", entry=[0, 112.4],
     intro="Five mirrors, one window, two sun stones.", done={"title": "Three stones burn", "lore": "The lid over the spring slides away."})
step("fight", "keeper", "The mirror breaker", "Defeat the one who turned the mirrors", [0, 149, 10], "stones", entry=[0, 142], late=True,
     guards=[{"kind": "brute", "at": [0, 152], "health": 1.6}, {"kind": "archer", "at": [-7, 154]}, {"kind": "scout", "at": [7, 153]}, {"kind": "warrior", "at": [-4.5, 149]}, {"kind": "warrior", "at": [4.5, 149]}], clear=[[0, 149, 10]])
step("solve", "clear_water", "The spring", "Bring the light to the spring", [0, 173, 12], "keeper", entry=[0, 166],
     done={"title": "The water runs clear", "lore": "From the heart of the hill to the last house of the village."})

# ---------------------------------------------------------------- what stands about
def look(kind, x, z, turn=0.0, size=1.0):
    buildings.append([kind, x, z, turn, size])


for x, z in [(-5.5, 7), (6.5, 25), (-6.5, 28.5), (-13, 64), (13, 64), (13, 78), (-12, 80), (0, 72), (-8, 93), (8, 100), (-14, 113), (14, 113),
             (13, 122), (-13.5, 121), (4.5, 121.5), (-4.5, 120.4), (6, 133.5), (-7, 129), (-8, 146), (8, 151), (3.5, 160), (3.5, 186)]:
    piece("fire", "", x, z, look="torch", lit=True)
rng = random.Random(7)
for z in list(range(-8, 28, 6)) + list(range(88, 112, 6)) + list(range(142, 158, 6)):
    for s in (-1, 1):
        look("cave_column" if rng.random() < 0.3 else "dripstone", r(s * rng.uniform(10.5, 14)), r(z + rng.uniform(-2, 2)), r(rng.uniform(0, 6)), r(rng.uniform(0.6, 1.0)))
for x, z in [(-14.5, 60), (14.5, 60), (14.5, 80), (-14.5, 80), (-16, 114), (16, 114), (-16, 132), (16, 132)]:
    look("pillar_carved", x, z, 0.4, 0.95)
look("temple_red", 17, 173, -1.5708, 1.0)
for z in (162, 184):
    look("lamp_tower", 9.5, z, 0, 0.8)

level = {
    "about": "Made by tools/builder_levels/house_of_the_sun.py. Nine power levels, number 1.",
    "format": 1, "name": "The House of the Sun", "kicker": "SURYA, GOD OF THE SUN",
    "intro": "A stream runs black, and an old temple inside a hill has forgotten the light.",
    "goal": "Bring the light back into the hill", "chapter": -1, "source": "Side story", "gift": "surya", "realm": "cave", "land_look": {"haze": 0.0}, "seed": 41,
    "land": {"middle": [0, 88], "half": [24, 104]}, "start": [0, -3], "trail": trail, "shape": shape,
    "sky": {"time": "cave", "weather": "clear", "changes": [
        {"at": "stone1", "time": "night"}, {"after": "stone1", "time": "cave"}, {"at": "stones", "time": "night"},
        {"after": "stones", "time": "first_light"}, {"after": "clear_water", "time": "morning"}], "own": {"light": 1.45, "warm": 0.3, "mist": -0.2}},
    "pieces": [p for p in pieces if p], "views": views, "lamps": lamps, "folk": folk, "tasks": tasks, "camps": camps,
    "ponds": [[8, 5.5, 2.2, 0.3], [9, 12, 2.6, 0.3], [8.2, 18.5, 2.4, 0.3]], "buildings": buildings,
    "ending": {"page": "Clear Water", "kicker": "The House of the Sun", "says": "Light found its way where no hand could reach. In the village below, the children drink."},
}

if __name__ == "__main__":
    to = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.abspath(__file__))
    with open(os.path.join(to, "my_the_house_of_the_sun.json"), "w") as f:
        json.dump(level, f, indent="\t", ensure_ascii=False)
    print(len(level["pieces"]), "pieces")
