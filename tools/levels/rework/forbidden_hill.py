"""The Forbidden Hill, chapter 1, made anew. Writes slice/levels/rw_forbidden_hill.json and its story.
Plan: Story, page "The Forbidden Hill". Run: python3 tools/levels/rework/forbidden_hill.py"""
from kit import *
from forbidden_hill_peak import EPILOGUE, THINGS, TREES

# the way up: x, z, metres above the plain, half its width
LOW = [[0, 0, 0.5, 6], [4, 16, 2, 8], [16, 36, 8, 11], [34, 62, 12, 15], [46, 82, 14, 5], [53, 92, 16, 6]]
MID = [[71, 114, 20, 6], [84, 128, 22, 16], [83, 150, 27, 5.5], [68, 168, 36, 5.5], [54, 184, 44, 6], [46, 197, 46, 8]]
TOP = [[46, 211, 66, 11], [46, 227, 66, 18], [40, 248, 68, 6], [34, 262, 72, 12]]
RIDGE = [[34, 262, 72, 12], [18, 260.5, 72, 7], [-6, 260.5, 72, 7]]
OFF = ["camp:boss"]


trees = tree_road(LOW[1:4])
fell = [["k_mango", 27, 56, 8.5], ["k_peepal", 35, 53, 10], ["k_mango", 43, 58, 8.5], ["k_mango", 30, 66, 8], ["k_peepal", 39, 68, 10], ["k_mango", 24, 63, 8]]
trees = away(away(trees, [f[1:3] for f in fell], 7), [(34, 62)], 9)
trees += away(tree_road(MID[:3]), [(84, 131), (74, 131), (94, 131), (84, 122), (76, 122), (92, 122)], 9)
burn = []
for i, (x, z, dx, dz, w) in enumerate(along(MID[2:], 8.0)):
    s = 2.6 if i % 2 else -2.6
    burn.append(["k_mango", round(x - dz * s, 1), round(z + dx * s, 1), 8.0])
burn = [b for b in burn if b[2] < 178 or abs(b[1] - 46) > 22]
court = [["k_banyan", 46, 229, 9.5]] + [["k_mango", round(46 + 11.5 * math.cos(a), 1), round(229 + 11.5 * math.sin(a), 1), 8.0] for a in [i * math.tau / 8 + math.tau / 16 for i in range(8)]]

def spout(s, side):
    """A stone lion beside the pass, s metres up it."""
    x, z, dx, dz, _ = min(along(MID[2:], 0.5), key=lambda q: abs(q_run(q) - s))
    return [round(x - dz * side, 1), round(z + dx * side, 1)]


def q_run(q):
    run, best = 0.0, (1e9, 0.0)
    for a, b in zip(MID[2:], MID[3:]):
        l = math.dist(a[:2], b[:2])
        t = max(0, min(1, ((q[0] - a[0]) * (b[0] - a[0]) + (q[1] - a[1]) * (b[1] - a[1])) / l / l))
        best = min(best, (math.dist(q[:2], (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)), run + l * t))
        run += l
    return best[1]


d = {
    "format": 1, "id": "rw_forbidden_hill", "name": "The Forbidden Hill", "kicker": "CHAPTER ONE", "chapter": 1, "number": 6,
    "intro": "Before dawn, at the foot of the one hill where King Vali cannot go.",
    "source": "Valmiki's Ramayana, Kishkindha Kanda 6, 11 and 12, and a side story", "goal": "Climb the hill",
    "seed": 106, "mix": False, "realm": "hills", "land_look": {"water": "none"}, "start": [0, -4],
    "land": {"middle": [40, 134], "half": [72, 154]},
    "sky": {"time": "before_dawn", "weather": "mist", "changes": [{"after": "cutters", "time": "first_light", "weather": "mist"}, {"after": "pass", "time": "sunrise", "weather": "clear"}]},
    "trail": trail(LOW, MID, TOP),
    "country": {"hills": 1.0},
    "mounts": [{**m, "slick": True, "until": OFF} for m in (
        {"at": [34, 62], "wide": 46, "high": 12, "flat": 18, "step": 6},
        {"at": [46, 82], "to": [84, 132], "wide": 44, "high": 20, "flat": 14, "step": 7},
        {"at": [80, 152], "to": [50, 190], "wide": 60, "high": 40, "flat": 10, "step": 8},
        {"at": [44, 226], "to": [30, 262], "wide": 64, "high": 66, "flat": 22, "step": 9},
        {"at": [-26, 264], "to": [-24, 250], "wide": 26, "high": 92, "flat": 4, "step": 9, "rough": 1.4},
        {"at": [95, 175], "to": [90, 215], "wide": 40, "high": 62, "flat": 6, "step": 9, "rough": 1.4},
        {"at": [60, 73.5], "to": [130, 25], "wide": 12, "high": 40, "flat": 6, "step": 0, "rough": 0.4},
        {"at": [34.5, 91.5], "to": [-52, 152], "wide": 12, "high": 40, "flat": 6, "step": 0, "rough": 0.4},
        {"at": [36, 124], "to": [88, 80], "wide": 15, "high": -20, "flat": 7, "step": 0},
    )],
    "climbs": [{"way": LOW, "bank": 2.5}, {"way": MID, "bank": 2.5}, {"way": TOP, "bank": 2.5}, {"way": RIDGE, "bank": 2.5}],
    "trees": trees,
    "epilogue": EPILOGUE,
    "extras": [
        {"do": "grove", "id": "sala", "trees": TREES},
        {"do": "stage_things", "id": "peak_things", "things": THINGS},
        {"do": "stone_feet", "id": "curse", "until": OFF},
        {"do": "grove", "id": "camp_trees", "trees": fell, "axes": ["cutters"]},
        {"do": "pilgrim_steps", "id": "camp_steps", "way": [[39.5, 71.5], [46.5, 82.8], [53.5, 92.5]]},
        {"do": "bones", "id": "bones", "from": [55, 94], "to": [70, 112], "skull": [66, 97]},
        {"do": "stepwell", "id": "well", "at": [84, 131], "opens": ["water"]},
        {"do": "grove", "id": "pass_trees", "trees": burn},
        {"do": "fire_climb", "id": "fire", "way": [w[:2] for w in MID[2:]], "wide": 6, "grove": "pass_trees", "lighters": ["pass"], "spouts": [spout(20, 5.2), spout(40, -5.4)], "says": "They have set the pass on fire"},
        {"do": "gate_tower", "id": "tower", "at": [46, 204], "low": 46, "throws": 4.2, "ledges": [
            [-6, 1, 2.0, ""], [0, 2, 1.7, "cracked"], [6, 3, 2.0, ""], [0.5, 4, 1.0, "head"], [-5, 5, 1.6, "cracked"], [-9.2, 5, 2.1, ""], [3.4, 6, 6.6, ""], [10.0, 4, 1.0, ""]]},
        {"do": "find", "id": "swing", "at": [12.5, 33], "yaw": 40, "what": "swing", "tip": "Touch the swing", "near": 2.6, "says": "People lived here. Where did they all go?", "gives": {"petals": 1}},
        {"do": "find", "id": "small_mace", "at": [36, 203.1], "up": 59.32, "what": "mace", "smoke": True, "tip": "Pick it up", "tells": "He puts it back exactly where it lay", "gives": {"dive": 0.25}},
        {"do": "altar", "id": "altar", "at": [46, 216.5], "roots": [46, 227], "far": 17, "opens": ["washed"], "needs": ["done:water"], "says": "There. That's all I can do."},
        {"do": "grove", "id": "court_trees", "trees": court},
    ],
    "pieces": [{"kind": "gate", "id": "stockade", "at": [46.5, 82.8], "yaw": 34, "wide": 9, "tall": 7, "when": ["done:cutters"], "keeps": [53, 92]}],
    "courts": [[46, 226, 14, 15]],
    "buildings": [["pillar_tall", 4.2, 2.6, 0.5, 1.0, {"high": 3.2, "stone": "granite"}]],
    "views": [{"at": [1, 6], "half": [7, 9], "yaw": 20, "look": "behind", "shows": 16},
        {"at": [34, 258], "half": [10, 9], "yaw": 200, "look": "behind", "shows": 18},
        {"at": [84, 131], "half": [15, 3], "yaw": 0, "look": "stage", "shows": 30, "tall": 20, "cut": True, "ends": 6},
        {"at": [46, 203.1], "half": [13, 2.4], "yaw": 0, "look": "stage", "shows": 26, "tall": 25, "ends": 13, "between": [40, 65.7]}],
    "boss": {"file": "feller", "at": [46, 229], "ring": 14.5, "wake": 14, "burnt": 0, "lamp": "court", "goal": "Defeat the Tree-Feller", "helpers": 2, "when": ["extra:altar"], "calls": "Two warriors come through the gate", "calls_none": ""},
    "lamps": [{"id": "foot", "name": "The Border Stone", "at": [3, -2], "wake": [1, -3]}, {"id": "well", "name": "The Stepwell", "at": [77, 121], "wake": [79, 120]}, {"id": "tower", "name": "The Gate Tower", "at": [52, 198], "wake": [50, 197]}, {"id": "court", "name": "The Altar", "at": [37, 214], "wake": [39, 213]}],
    "tasks": [
        {"type": "fight", "id": "cutters", "title": "The Woodcutters", "goal": "Drive the woodcutters out", "area": [35, 61, 15], "main": True, "guards": [
            {"kind": "warrior", "at": [26, 50]}, {"kind": "brute", "at": [36, 57]}, {"kind": "brute", "at": [31, 63]},
            {"kind": "warrior", "at": [39, 62]}, {"kind": "warrior", "at": [28, 60]}],
            "more": [[2, [["archer", 41.5, 75.5], ["archer", 45.5, 73.5], ["brute", 43.5, 74.5], ["warrior", 40, 73], ["warrior", 45, 71]], "More of them come from the stockade"]]},
        {"type": "reach", "id": "crossing", "title": "The Bones", "goal": "Cross the gorge", "area": [73, 117, 5], "after": "cutters", "main": True},
        {"type": "solve", "id": "water", "title": "The Stepwell", "goal": "Bring the pot of water up from the well", "area": [84, 129, 9], "entry": [84, 126], "after": "crossing", "main": True},
        {"type": "reach", "id": "pass", "title": "The Burning Pass", "goal": "Up the pass, faster than the fire", "area": [47, 194, 6], "after": "water", "main": True, "guards": [
            {"kind": "scout", "at": [76, 160]}, {"kind": "scout", "at": [73, 163]}, {"kind": "spy", "at": [69, 168]},
            {"kind": "scout", "at": [63, 174]}, {"kind": "scout", "at": [60, 177]}, {"kind": "spy", "at": [54, 185]}]},
        {"type": "reach", "id": "tower_top", "title": "The Gate Tower", "goal": "Climb the front of the gate", "area": [46, 209, 5], "after": "pass", "main": True},
        {"type": "solve", "id": "washed", "title": "The Altar", "goal": "Wash the altar", "area": [46, 216.5, 6], "entry": [46, 211], "after": "tower_top", "main": True},
        {"type": "reach", "id": "peak", "title": "The Peak", "goal": "Go to the peak", "area": [33, 260, 5], "after": "boss", "main": True},
    ],
}
story = {
    "about": "The Forbidden Hill",
    "cast": {"tara": [{"when": ["!said:border"], "at": [2.4, 1.2], "yaw": 235}]},
    "talks": [{"id": "border", "who": "tara", "when": ["!said:border"], "lines": [
        ["tara", "I thought I'd find you here."],
        ["angada", "The ones who burned the grove went up there, because they know Father can't follow them. So I'm going."],
        ["tara", "You know why he can't."],
        ["angada", "Because of the curse. He killed a demon and threw the body away, and it came down beside a holy man's house. It was an accident, Mother."],
        ["tara", "It was. He went there and begged to be forgiven, and the holy man wouldn't listen."],
        ["tara", "He swore that your father would die if he ever set foot on that hill. And any of his people who stayed there would turn to stone."],
        ["angada", "Are you going to stop me?"],
        ["tara", "Could I? Stay up in the trees. The old people say the curse is in the ground, and the trees never harmed anybody."],
        ["tara", "And when you get to the top, find your uncle. There are two strangers with him, and I want to know who they are."],
        ["angada", "You want me to spy on Sugriva?"],
        ["tara", "I want you to listen to him. Your father never would."]]}],
    "earned": [{"card": "matanga", "when": ["said:border"]}],
}
write(d, story)
