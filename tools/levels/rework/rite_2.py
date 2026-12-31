"""Indrajit's Last Rite, second part: Nikumbhila. Writes slice/levels/rw_rite_2.json and its story.
Rings of black posts that feed each other (slice/extras/fed_posts.gd); solve() proves each ring before it is written."""
from kit import *
from itertools import combinations
from scenes import scene

WAY = [[0, 0, 0, 5], [-7, 30, 0, 9], [10, 70, 0, 12], [-8, 106, 0, 11], [4, 150, 0, 20], [2, 202, 0, 15]]
RINGS = [
    {"id": "chain", "posts": [[-15, 26], [-5, 36], [5, 27]], "feeds": [[0, 1], [1, 2]]},
    {"id": "circle", "posts": [[10, 61], [19, 70], [10, 79], [1, 70]], "feeds": [[0, 1], [1, 2], [2, 3], [3, 0]]},
    {"id": "wheel", "posts": [[-11, 106]], "feeds": [], "wagon": {"mid": [-6, 108], "half": [10, 8.5], "from": 0.5}},
    {"id": "altar", "posts": [[4, 150], [-8, 155.5], [-8, 144.5], [16, 144.5], [16, 155.5]], "feeds": [[0, 1], [1, 2], [2, 0], [0, 3], [3, 4], [4, 0]],
     "wagon": {"mid": [4, 150], "half": [18.5, 14], "from": 0.27, "pace": 3.0}},
]
REACH, WALL, EDGE = 6.5, 5.7, 1.1


def cuts(r):
    """Every set of threads that one wall can cut, wherever it clicks."""
    out = set()
    P = r["posts"]
    for a, b in r["feeds"]:
        ax, az = P[a]; dx, dz = P[b][0] - ax, P[b][1] - az; n = math.hypot(dx, dz)
        k = 2.4
        while k <= n - 2.4:
            mx, mz, ux, uz = ax + dx * k / n, az + dz * k / n, dx / n, dz / n
            got = []
            for i, (c, e) in enumerate(r["feeds"]):
                p = [(q[0] - mx) * ux + (q[1] - mz) * uz for q in (P[c], P[e])]
                s = [(q[1] - mz) * ux - (q[0] - mx) * uz for q in (P[c], P[e])]
                if p[0] * p[1] < 0 and abs(s[0] + (s[1] - s[0]) * p[0] / (p[0] - p[1])) < WALL / 2 - EDGE:
                    got.append(i)
            out.add(frozenset(got)); k += 0.2
    return out


def dark(r, cut):
    """Can all posts be put out for good with these threads cut?"""
    lit = set(range(len(r["posts"])))
    while True:
        free = [i for i in lit if not any(b == i and a in lit and n not in cut for n, (a, b) in enumerate(r["feeds"]))]
        if not free:
            return not lit
        lit -= set(free)


def solve(r):
    """The fewest walls that a ring needs (two is all that five stones give), and how much of the wagon's round is out of reach."""
    c = cuts(r) | {frozenset()}
    walls = next(n for n in range(4) if any(dark(r, set().union(*q)) for q in combinations(c, n)) or n == 3) if r["feeds"] else 0
    w = r.get("wagon")
    safe = None
    if w:
        pts = [(w["mid"][0] + math.cos(i / 200 * math.tau) * w["half"][0], w["mid"][1] + math.sin(i / 200 * math.tau) * w["half"][1]) for i in range(200)]
        safe = sum(min(math.dist(p, q) for q in r["posts"]) > REACH for p in pts) / 200
    return walls, safe


want = {"chain": (0, None), "circle": 1, "wheel": 0, "altar": 2}
for r in RINGS:
    n, safe = solve(r)
    print(r["id"], "walls:", n, "" if safe is None else "wagon out of reach on %d %% of its round" % (safe * 100))
    assert n == (want[r["id"]][0] if isinstance(want[r["id"]], tuple) else want[r["id"]]) and (safe is None or 0.15 < safe < 0.8)

grove = away(tree_road([WAY[0], *WAY[1:]], step=9.0, kinds=("k_banyan", "k_peepal", "k_banyan"), out=1.05, most=26, tall=(10, 14)), [p for r in RINGS for p in r["posts"]], 6.5)
for r in RINGS:
    if "wagon" in r:
        w = r["wagon"]
        grove = [t for t in grove if abs(math.hypot((t[1] - w["mid"][0]) / w["half"][0], (t[2] - w["mid"][1]) / w["half"][1]) - 1) > 0.3]
# a bough above every ring: from there one sees the threads
look = [["k_banyan", -14, 38, 11], ["k_banyan", -4, 80, 12], ["k_banyan", 8, 98, 11], ["k_banyan", -20, 143, 13], ["k_banyan", 25, 131, 13]]
grove = away(grove, [t[1:3] for t in look], 7) + look
# the eye stands about 7 m back towards -x and -z: no crown there, or its boughs lie across the picture
seen = [p for r in RINGS for p in r["posts"]] + [[r["wagon"]["mid"][0] + r["wagon"]["half"][0] * math.cos(a), r["wagon"]["mid"][1] + r["wagon"]["half"][1] * math.sin(a)] for r in RINGS if "wagon" in r for a in (0, 1, 2, 3, 4, 5)]
print("in the way of the eye:", [t for t in grove if any(math.dist(t[1:3], (p[0] - 6, p[1] - 6)) < 6.5 for p in seen)])
grove = [t for t in grove if not any(math.dist(t[1:3], (p[0] - 6, p[1] - 6)) < 6.5 for p in seen) and math.dist(t[1:3], (-19, 111.6)) > 1]
TREE, ALTAR = [2, 200.5], [2, 195.2]
# from the trunk: x, z, how thick. None between the eye (which looks from -x, -z) and the altar
STEMS = [[7.4, 1.6, 0.34], [5.6, -6.6, 0.26], [10.4, -4.6, 0.30], [-6.8, 3.0, 0.32], [-11.6, -1.4, 0.24], [3.6, 6.4, 0.36], [-3.4, 6.8, 0.28], [9.2, -12.6, 0.24]]

# "up": he carries a torch and watches the boughs, from which one could look at the threads in peace
guards = lambda *g: [{"kind": k, "at": [x, z], "lookout": bool(up)} for k, x, z, *up in g]
d = {
    "format": 1, "id": "rw_rite_2", "name": "Indrajit's Last Rite", "kicker": "CHAPTER TEN", "chapter": 10, "number": 86,
    "ending": {"title": "INDRAJIT'S LAST RITE", "page": "Indrajit's Last Rite", "text": "Indrajit is dead. Now Ravana has nobody left to send.", "says": "Indrajit is dead. Now Ravana has nobody left to send."},
    "intro": "The grove of Nikumbhila. In front of his fire Indrajit speaks the last words of a sacrifice.", "goal": "Reach Indrajit before the rite is done",
    "source": "Valmiki's Ramayana, Yuddha Kanda 84 to 90", "seed": 1086, "mix": False, "realm": "cursed", "land_look": {"water": "none"},
    "gift": "vishvakarma", "grown": {"vishvakarma": 3}, "start": [0, -3], "land": {"middle": [2, 104], "half": [52, 128]},
    "sky": {"time": "dusk", "weather": "mist", "changes": [{"after": "r_altar", "time": "night", "weather": "mist"}]},
    "trail": trail(WAY, half=2.6), "country": {"hills": 0.4}, "trees": away(grove, [TREE, [2, 191]], 15),
    "plants": [{"mix": "jungle", "all": True}, {"mix": "open", "way": [[-8, -11], [3, -9]], "wide": 6, "thick": 40}, {"mix": "open", "way": [[-21, 98], [-16, 93], [-5, 90]], "wide": 6.5, "thick": 40}, {"mix": "open", "way": [[-14, 137], [-1, 133], [12, 137]], "wide": 5.5, "thick": 40}], # nothing tall between the eye and the fire wagon, nor the last ring
    "extras": [{"do": "fed_posts", "at": r["posts"][0], "opens": ["r_" + r["id"]], **r} for r in RINGS]
        + [{"do": "find", "id": "dish", "at": [-19, 118], "what": "bowl", "tip": "Look at the dish", "says": "Rice and flowers. Somebody wants him to come home.", "gives": {"petals": 1}}]
        + [{"do": "great_banyan", "id": "tree", "at": TREE, "altar": ALTAR, "stems": STEMS, "middle": [2, 191.5], "far": 16.5}],
    "pieces": [], "views": [],
    "lamps": [{"id": "edge", "name": "The Edge of the Grove", "at": [4, 4], "wake": [2, 3]}, {"id": "roots", "name": "Among the Roots", "at": [3, 91], "wake": [1, 90]}, {"id": "last", "name": "Before the Altar", "at": [-4, 127], "wake": [-2, 126]}, {"id": "banyan", "name": "Under the Banyan", "at": [-3.5, 172], "wake": [-1.5, 172]}],
    "tasks": [
        {"type": "solve", "id": "r_chain", "title": "The First Ring", "goal": "Put out the black posts", "area": [-5, 30, 12], "entry": [-2, 16], "main": True, "guards": guards(("warrior", -9, 31), ("shield", 0, 33))},
        {"type": "solve", "id": "r_circle", "title": "The Second Ring", "goal": "Break the circle", "area": [10, 70, 13], "entry": [4, 54], "after": "r_chain", "main": True, "guards": guards(("warrior", 7, 66), ("stalker", 14, 74), ("archer", 3, 77, "up"))},
        {"type": "solve", "id": "r_wheel", "title": "The Fire Wagon", "goal": "Put out the post that the wagon feeds", "area": [-7, 107, 12], "entry": [2, 92], "after": "r_circle", "main": True, "guards": guards(("scout", -4, 104), ("scout", -8, 112))},
        {"type": "solve", "id": "r_altar", "title": "The Last Ring", "goal": "Put out the last ring", "area": [4, 150, 20], "entry": [-1, 128], "after": "r_wheel", "main": True, "guards": guards(("captain", 0, 146), ("scout", -10, 138, "up"), ("shield", 6, 156), ("sorcerer", -3, 160))},
        scene("rite_uncle", at=[2, 190], turn=0, id="uncle", title="Uncle and Nephew", goal="Go to the altar", area=[2, 184, 4], entry=[1, 178], after="r_altar", main=True),
    ],
    "epilogue": {**scene("rite_arrow", at=[2, 190], turn=0), "after": 0.9},
    "limits": [{"at": [2, 191], "half": [17, 17], "off": ["trees"], "why": "The great tree is his. It carries nobody else"}],
    "folk": [],
    "boss": {"file": "indrajit3", "at": [2, 191.5], "ring": 16.0, "wake": 16, "burnt": 0, "lamp": "banyan", "ground": "banyan", "goal": "Find Indrajit where the leaves move"},
}
story = {"about": d["name"], "cast": {"lakshmana": [{"when": ["!said:edge"], "at": [2.2, 0.4], "yaw": 0}, {"when": ["done:r_altar", "!done:uncle"], "at": [3.6, 178], "yaw": 0}], "vibhishana": [{"when": ["!said:edge"], "at": [-1.8, 0.8], "yaw": 0}, {"when": ["done:r_altar", "!done:uncle"], "at": [-0.6, 179], "yaw": 0}]}, "talks": []}
if __name__ == "__main__":
    write(d, story)
