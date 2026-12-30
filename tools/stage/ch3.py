"""Scenes of chapter 3, Four Months of Rain and The Drowned Fort: python3 tools/stage/ch3.py writes them for looking at
(slice/stories/scenes/ch3_*.json); the recipes of the levels take them from here: ch3.lifted("ch3_dam", 4.3)."""
import copy, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from stage import *

ALL = {}


def stage(name, *a, **k):
    ALL[name] = Stage(name, *a, **k)
    return ALL[name]


def lifted(name, t=0.0):
    """(cast, shots) for a level, everything t metres higher: the middle of the scene lies lower than the floor they stand on."""
    d = copy.deepcopy(ALL[name].d)

    def up(p):
        return [p[0], round(p[1] + t, 3), p[2]] if isinstance(p, list) and len(p) == 3 and not isinstance(p[0], str) else p

    def person(w):
        for k in ("from", "go"):
            if k in w:
                w[k] = up(w[k])
        if isinstance(w.get("eyes"), list):
            w["eyes"] = up(w["eyes"])
    for c in d["cast"].values():
        if "at" in c:
            c["at"] = up(c["at"] if len(c["at"]) == 3 else [c["at"][0], 0, c["at"][1]])
    for s in d["shots"]:
        for k in ("from", "to", "at", "till"):
            if k in s:
                s[k] = up(s[k])
        for w in s.get("do", {}).values():
            person(w)
        for c in s.get("cues", []):
            if isinstance(c[2], dict):
                person(c[2])
        s.update({"fx": [[*f[:2], up(f[2]), *f[3:]] if len(f) > 2 else f for f in s["fx"]]} if "fx" in s else {})
    return d["cast"], d["shots"]


# ---------------------------------------------------------------- The blade of grass
# Sita is a prisoner, and she is the one who does not give in: she sits upright and still, he is the one who walks about.
g = stage("ch3_grass", "Chapter 3, 'The blade of grass': Sita's ashoka grove (set). The great tree at [0, 0], the gate far at -z.", {
    "sita": (None, 1.5, -1.9, (0.7, -5.2), {"clip": "Sit_Far"}),
    "ravana": ("ravana", -1.0, -13.5, (0.55, -5.6), {"clip": "Idle"}),
    "trijata": ("lady", 4.5, -2.9, (1.5, -1.9), {"tint": "8d9079", "size": 0.9}),
    "guard": ("lady", -4.4, -3.6, (0, -8), {"tint": "7c7486", "size": 0.98}),
    "dish": ("thing:dish", 2.3, -2.75, (0, 0)), "blade": ("thing:grass_blade", 1.18, -2.95, (9, -1), {"hidden": True})}, set="ashoka_grove:day")
LOW_SIDE = dict(high=0.12)
g.shot(6.0, raw([2.0, 2.6, -19.0], [0.0, 3.0, 0.0], to=[1.6, 2.3, -16.0]), fov=46)
g.shot(4.8, raw([2.9, 0.55, -5.6], [1.9, 0.62, -2.2], to=[2.8, 0.55, -5.2]), do={"sita": {"clip": "Sit_Far"}}, fov=32)
g.shot(5.4, raw([2.75, 1.25, 0.2], [-0.3, 1.45, -8.0], to=[2.65, 1.25, 0.0]), do={"ravana": {"walk": (0.55, -5.6), "speed": 1.55, "face": "sita"}, "guard": {"clip": "Bow_Head"}, "trijata": {"clip": "Bow_Head"}}, fov=44)
g.shot(5.0, on("ravana", 52, 3.4, up=-0.05, high=-0.75), ("ravana", "You haven't eaten again. My cooks think it's their fault."), {"ravana": {"at": (0.55, -5.6), "face": "sita", "clip": "Talk_1"}, "guard": {"clip": "Idle"}, "trijata": {"clip": "Idle"}}, fov=36)
g.shot(5.4, raw([0.15, 0.95, -4.1], [1.32, 0.42, -2.35], to=[0.3, 0.85, -3.85]), do={"sita": {"clip": "Sit_Lay", "face": "ravana"}}, cues=[(2.3, "blade", {"show": True})], fov=36)
g.shot(3.0, raw([1.9, 0.35, -2.55], [0.85, 0.75, -4.6]), ("ravana", "What's that?"), {"ravana": {"clip": "Hear_1", "eyes": [1.18, 0, -2.95]}, "sita": {"clip": "Sit"}, "blade": {"show": True}}, fov=48)
g.shot(4.2, on("sita", -20, 1.75, high=0.08), ("sita", "That is as close as you may come."), {"sita": {"clip": "Sit_Firm", "eyes": "ravana"}}, fov=32)
g.shot(6.6, over("sita", "ravana", -1, back=1.3, high=0.1), ("ravana", "I've got a palace of gold, and I'd give you every room in it."), {"ravana": {"clip": "Talk_2", "eyes": "sita"}}, fov=44)
g.shot(5.8, on("ravana", 38, 2.9, up=-0.05, high=-0.8), ("ravana", "What has he got? A hut, and a bow. He isn't even a king any more."), {"ravana": {"clip": "Talk_Ask"}}, fov=36)
g.shot(6.4, on("sita", 26, 1.7, high=0.05), ("sita", "I am his wife. You could give me the whole world, and I would still be his wife."), {"sita": {"clip": "Sit_Firm"}, "ravana": {"clip": "Idle"}}, fov=32)
g.shot(8.0, raw([3.9, 1.5, -1.0], [0.4, 1.35, -5.0], to=[3.6, 1.5, -1.2]), [(0.4, "ravana", "He doesn't know where you are. And if he did, there's an ocean between us."), (4.8, "ravana", "Nobody has ever crossed it with an army.")],
       {"ravana": {"walk": (-0.9, -5.6), "speed": 0.8}}, [(2.6, "ravana", {"clip": "Talk_1", "face": "sita"})], fov=46)
g.shot(5.8, on("sita", -24, 1.75, high=0.05), ("sita", "You waited until he was away from the house, and then you came for me."), {"sita": {"clip": "Sit_Firm", "face": "ravana"}, "ravana": {"at": (-0.9, -5.6), "face": "sita", "clip": "Idle"}}, fov=32)
g.shot(5.2, on("sita", -10, 1.45, high=0.03), ("sita", "You did not dare to meet him. You know what he can do."), fov=30)
g.shot(3.8, on("ravana", 48, 3.0, up=-0.05, high=-0.6), None, {"ravana": {"clip": "Hear_2"}}, fov=32)
g.shot(7.6, on("sita", 22, 1.7, high=0.05), [(0, "sita", "You can still save yourself, and everybody in this city."), (3.4, "sita", "Take me back to him and ask for his friendship. He would give it to you.")], {"sita": {"clip": "Sit_Firm"}}, fov=32)
g.shot(8.6, on("ravana", 58, 3.5, up=-0.05, high=-0.7), [(0, "ravana", "I gave you twelve months to think about it, and they're going by."), (4.3, "ravana", "When they're over and you still say no, my cooks will cut you up for my breakfast.")], {"ravana": {"clip": "Talk_1"}}, fov=35)
g.shot(5.6, raw([2.8, 1.15, 0.1], [-0.4, 1.3, -8.0], to=[2.7, 1.15, 0.0]), None, {"ravana": {"walk": (-1.8, -14.5), "speed": 1.55}, "sita": {"clip": "Sit_Firm"}}, fov=44)
g.shot(4.6, on("sita", 30, 1.9, high=0.02), None, {"sita": {"clip": "Sit_Low"}, "ravana": {"show": False}}, fov=34)
g.shot(7.4, raw([0.2, 1.1, -5.0], [2.3, 0.72, -2.4], to=[0.35, 1.05, -4.8]), [(1.6, "trijata", "You have to eat something, child. You'll want to be able to walk when he comes.")],
       {"trijata": {"walk": (3.05, -2.75), "speed": 0.75, "then": "Knee_Down"}}, [(3.4, "trijata", {"face": "sita"}), (4.6, "dish", {"go": [2.0, 0, -2.45], "from": [2.3, 0, -2.75], "over": 0.9})], fov=42)
g.shot(6.6, raw([0.45, 0.85, -4.0], [1.75, 0.66, -2.1], to=[0.55, 0.82, -3.8]), None, {"sita": {"clip": "Sit_Hear", "eyes": "trijata"}, "trijata": {"clip": "Knee"}, "dish": {"from": [2.0, 0, -2.45]}}, [(2.2, "sita", {"clip": "Sit_Eat", "eyes": None})], fov=36)

# ---------------------------------------------------------------- The blankets
b = stage("ch3_blankets", "Chapter 3, 'The blankets': a roof terrace of the palace in the rain; the pavilion lies at -x, the wall at +x.", {
    "sugriva": (None, -1.0, 0.4, "angada", {"clip": "Hold"}), "angada": (None, 1.1, -0.2, (9, -2)),
    "bundle": ("thing:blankets", -1.0, 0.4), "plate": ("thing:plate", 2.3, 1.7, (0, 0)), "own": "thing:blankets"})
b.shot(4.4, raw([3.5, 0.55, 3.3], [2.2, 0.15, 1.6], to=[3.2, 0.6, 3.0]), None, {"bundle": {"in_hands": ["sugriva", "both"]}}, fov=34)
b.shot(3.8, over("angada", "sugriva", 1), ("sugriva", "You haven't eaten again."), fov=38)
b.shot(3.2, on("angada", 28, 1.9), ("angada", "You wanted to see me."), {"angada": {"clip": "Hear_1"}})
b.shot(7.4, over("angada", "sugriva", 1), [(0, "sugriva", "Yes. Rama and his brother are living in a cave on the hill, and it's getting cold up there."), (5.0, "sugriva", "I'd like you to take them these.")], {"angada": {"face": "sugriva", "clip": "Idle"}}, fov=36)
b.shot(3.0, over("sugriva", "angada", -1), ("angada", "You've got servants."), {"angada": {"clip": "Talk_1"}})
b.shot(7.6, over("angada", "sugriva", 1, back=0.9), [(0, "sugriva", "I do. But your father asked him to be good to you, and you've never spoken to him."), (4.8, "sugriva", "I thought you might want to.")], {"angada": {"clip": "Idle"}}, fov=32)
b.shot(4.6, raw([-2.6, 2.1, -2.0], [4.0, 1.6, 0.9], to=[-2.4, 2.1, -1.9]), None, {"angada": {"face": (12, 4), "clip": "Hear_2"}}, fov=44)
b.shot(5.0, two("sugriva", "angada", -1, 3.0), [(3.2, "angada", "I'll go now.")], {"angada": {"walk": (0.1, 0.1), "face": "sugriva", "then": "Take_Out"}}, [(1.5, "sugriva", {"clip": "Give_Out"}), (2.7, "bundle", {"in_hands": ["angada", "both"]}), (3.0, "sugriva", {"clip": "Give_Back"})], fov=40)
b.shot(3.6, over("angada", "sugriva", 1), ("sugriva", "Why do you need that?"), {"angada": {"at": (1.3, -0.4), "face": (9, 1), "holds": "mace", "clip": "Mace_Low"}, "bundle": {"in_hands": None, "show": False}, "sugriva": {"clip": "Talk_1"}}, fov=38)
b.shot(4.0, on("angada", -30, 1.9), ("angada", "There are rakshasas on the road."), {"sugriva": {"clip": "Idle"}})
b.shot(6.0, raw([-3.4, 2.1, 2.6], [1.7, 0.9, 0.4], to=[-3.2, 2.0, 2.4]), None, {"angada": {"walk": (6.4, -1.0), "speed": 1.5}, "sugriva": {"face": (6, -1)}}, [(2.0, "sugriva", {"walk": (1.6, 1.3), "speed": 1.0})], fov=46)

# ---------------------------------------------------------------- The light he carries
TOWER = [6.0, 14.0, 5.0]
r_ = stage("ch3_roof", "Chapter 3, 'The light he carries': the terrace beside the bell tower, which stands 6 m off at +x.", {"angada": (None, 0, 0, (6, 5), {"holds": "mace", "clip": "Mace_Low"})})
r_.shot(4.4, raw([-3.4, 1.0, -3.8], [3.4, 6.5, 3.4], to=[-3.0, 0.9, -3.3]), None, {"angada": {"clip": "Mace_Low"}}, fov=58, fx=[[1.4, "strike", TOWER, 0.9], [1.4, "flash", [0, 0, 0], 0.4], [1.5, "sound:bell", -6.0, 0.72]])
r_.shot(3.2, on("angada", -30, 2.4), None, {"angada": {"clip": "Mace_Low", "eyes": TOWER}}, fov=36, fx=[[1.7, "flash", [0, 0, 0], 0.3], [1.8, "sound:bell", -9.0, 0.80]])
r_.shot(5.0, on("angada", -34, 3.2, high=-0.8), None, fov=42, asks=["s_gift", "Lift up the mace"])
r_.shot(5.4, on("angada", -34, 3.4, high=-1.2, up=0.45), None, {"angada": {"clip": "Mace_Up"}}, fov=48, fx=[[1.2, "strike", ["angada", -0.35, 2.9, 0.0], 1.0], [1.2, "flash", [0, 0, 0], 0.6], [1.25, "held_bolt", "angada"], [1.4, "sound:bell", -8.0, 0.72]])
r_.shot(5.6, on("angada", 40, 2.3, up=0.3), None, {"angada": {"clip": "Mace_Up_Stay"}}, fov=40, says=["Indra", "It will stay with you now, until you step into the water."])
r_.shot(4.6, raw([-3.0, 2.6, -4.6], [0.5, 1.2, 5], to=[-2.7, 2.5, -4.1]), None, {"angada": {"clip": "Charge_Held"}}, fov=48, says=["Chapala", "It's still in there. Angada, please don't touch anybody."])

# ---------------------------------------------------------------- The dam
# The gap is at [0, 0], the dam runs along x. Angada on the bank side, Sugriva beyond the hanging stone: they do not see each other.
m = stage("ch3_dam", "Chapter 3, 'The dam', at night in the rain, on top of the old dam, which runs along x; the gap is at [0, 0].", {
    "angada": (None, -4.1, 0, (6, 0)), "sugriva": (None, 4.1, 0, (-6, 0), {"clip": "Tow_Hold", "tint": "8f8a80"}), "stone": ("thing:dam_stone", 0, 0, (0, 10))})
UP = [0.10, 0.30, 0.62, 0.95, 1.15, -1.55]


def lift(a, b, at=0.35, over_=1.2):
    return (at, "stone", {"from": [0, a, 0], "go": [0, b, 0], "over": over_})


HOLD = {"angada": {"clip": "Tow_Hold"}, "sugriva": {"clip": "Tow_Hold"}}
BOTH = {"angada": {"clip": "Tow"}, "sugriva": {"clip": "Tow"}}
m.shot(5.0, raw([-9.5, 2.6, -9.0], [0.5, 0.6, 0], to=[-8.6, 2.4, -8.2]), None, {"sugriva": {"show": False}, "angada": {"at": (-7.8, 0.2), "walk": (-4.1, 0), "speed": 1.3, "face": (6, 0)}, "stone": {"from": [0, UP[0], 0]}}, fov=50, sky=["night", "rain"])
m.shot(5.0, raw([-6.7, 1.9, -2.6], [-0.6, 1.5, 0]), None, {"angada": {"at": (-4.1, 0), "face": (6, 0), "clip": "Tow_Hold"}}, fov=48, asks=["s_interact", "Pull on the rope"])
m.shot(3.4, raw([-6.2, 1.6, -2.8], [-1.6, 1.4, 0], to=[-6.0, 1.6, -2.7]), [(1.5, "angada", "Too heavy.")], {"angada": {"clip": "Tow_Slip"}}, [lift(UP[0], 0.24, 0.5, 0.7), lift(0.24, UP[0], 1.45, 0.25)], fov=46, fx=[[1.6, "sound:slam", -9.0, 0.5]])
m.shot(4.2, raw([-4.9, 1.95, -1.6], [0.2, 2.2, 0], to=[-4.7, 1.95, -1.5]), None, {**HOLD, "sugriva": {"show": True, "clip": "Tow_Hold"}}, [(1.3, "sugriva", {"clip": "Tow"}), lift(UP[0], 0.42, 1.5, 1.1), lift(0.42, UP[1], 2.6, 0.5)], fov=44)
m.shot(3.6, on("angada", 32, 2.3), ("angada", "Is somebody there?"), {"angada": {"clip": "Tow_Hold"}}, fov=36)
m.shot(5.0, raw([-7.0, 2.0, -3.6], [-0.4, 1.6, 0]), None, HOLD, fov=48, asks=["s_interact", "Pull with the other"])
m.shot(2.8, raw([-7.0, 2.0, -3.6], [-0.4, 1.6, 0], to=[-6.5, 2.0, -3.8]), None, BOTH, [lift(UP[1], UP[2])], fov=48)
m.shot(5.0, raw([-3.0, 0.9, -6.6], [0, 1.7, 0]), None, HOLD, fov=52, asks=["s_interact", "Pull"])
m.shot(2.8, raw([-3.0, 0.9, -6.6], [0, 1.7, 0], to=[-2.6, 0.9, -6.6]), None, BOTH, [lift(UP[2], UP[3])], fov=52)
m.shot(5.0, raw([-5.6, 2.3, 2.8], [0.2, 1.5, 0]), None, HOLD, fov=48, asks=["s_interact", "Once more"])
m.shot(4.6, raw([-1.8, 0.6, -5.8], [0, 0.6, 0], to=[-1.5, 0.6, -5.4]), None, BOTH, [lift(UP[3], UP[4]), lift(UP[4], UP[5], 1.9, 1.3)], fov=54, fx=[[3.2, "sound:slam", 0.0, 0.38], [3.2, "quake", [0, 0, 0], 0.5]])
m.shot(4.8, over("angada", "sugriva", 1, back=1.7), [(1.9, "angada", "It's you.")], {"stone": {"from": [0, UP[5], 0]}, "angada": {"clip": "Idle"}, "sugriva": {"clip": "Idle"}}, fov=28, fx=[[0.9, "strike", [16.0, 9.0, 16.0], 1.0], [0.9, "flash", [0, 0, 0], 0.7], [1.7, "flash", [0, 0, 0], 0.35]])
m.shot(6.4, on("sugriva", 24, 2.2), ("sugriva", "It's always been this stone that comes loose. I told him it was too small."), {"sugriva": {"clip": "Talk_1"}})
m.shot(4.6, on("angada", -26, 2.1), ("angada", "Do they know in the palace that you're out here?"), {"angada": {"clip": "Talk_1"}, "sugriva": {"clip": "Idle"}})
m.shot(6.4, on("sugriva", 20, 2.0), ("sugriva", "They think I'm in bed. A king isn't supposed to stand in the river at night."), {"sugriva": {"clip": "Talk_2"}, "angada": {"clip": "Idle"}})
m.shot(5.4, raw([-1.0, 0.9, -7.4], [0, 0.5, 0], to=[-0.6, 0.9, -6.8]), None, {"angada": {"at": (-1.7, -0.72), "face": (-1.7, -20), "clip": "Bench"}, "sugriva": {"at": (1.6, -0.72), "face": (1.6, -20), "clip": "Bench"}}, fov=42)
m.shot(5.4, on("sugriva", 32, 2.1), ("sugriva", "Your father and I built this. I was about your age."), {"sugriva": {"clip": "Bench_Talk"}}, fov=36)
m.shot(7.4, raw([4.2, 1.0, -3.2], [0.3, 0.6, -0.7], to=[3.9, 1.0, -3.3]), ("sugriva", "He carried the stones, and I told him where to put them. He used to say it was the other way round."), fov=38)
m.shot(4.4, on("angada", -30, 1.9), None, {"angada": {"clip": "Bench"}}, fov=30)
m.shot(3.6, on("sugriva", 34, 2.0), ("sugriva", "Have you eaten today?"), {"sugriva": {"clip": "Bench"}})
m.shot(4.6, raw([-7.2, 1.6, -3.0], [-1.7, 1.0, -0.4]), ("angada", "I'm going home."), {"angada": {"clip": "Bench_Up"}}, [(1.7, "angada", {"walk": (-4.4, 0), "speed": 1.1})], fov=42)
m.shot(5.0, on("angada", 30, 2.0), ("angada", "You should tie that rope twice. It'll slip."), {"angada": {"at": (-4.4, 0), "face": (-20, 0), "clip": "Idle"}})
m.shot(6.4, raw([-9.4, 2.6, -6.8], [0.6, 0.5, 0], to=[-9.9, 2.9, -7.3]), None, {"angada": {"walk": (-10.5, 0.3), "speed": 1.35}, "sugriva": {"at": (1.9, 0.1), "face": (0, 0), "clip": "Knee"}}, fov=44)

# ---------------------------------------------------------------- The cave
# The heart of the chapter. +z: out of the mouth. The fire at [0, 0.3], the flat stone with Sita's golden bundle at [-1.75, -1.7].
# Rama is calm and kind from the first picture to the last; he sits all the while. Nobody but Lakshmana lifts a weapon against anybody.
BUNDLE = [-1.75, 0.45, -1.7]
c = stage("ch3_cave", "Chapter 3, 'The cave': Rama's cave on Prasravana hill. +z: out of its mouth, the fire at [0, 0.3].", {
    "angada": (None, 0.2, 13.0, (0, 0), {"holds": "mace", "clip": "Charge_Held"}),
    "rama": (None, -0.3, -1.75, (0.5, 3.0), {"tint": "9db2c8", "clip": "Sit"}),
    "lakshmana": (None, -0.1, 5.4, "angada", {"bow": True}),
    "blankets": ("thing:blankets", 1.2, -0.9, {"hidden": True}), "arrow": "arrow"})
c.shot(5.0, raw([2.6, 2.1, 15.6], [0, 1.3, 2.0], to=[2.0, 1.9, 13.8]), None, {"angada": {"walk": (0.2, 8.4), "speed": 1.15, "then": "Charge_Held"}}, fov=42)
c.shot(4.2, over("angada", "lakshmana", 1, back=1.0), ("lakshmana", "That's near enough. Put it down."), {"angada": {"at": (0.2, 8.4), "face": "lakshmana", "clip": "Charge_Held"}, "lakshmana": {"face": "angada", "pose": ["Bow_Draw", 0.3, 0.75]}, "arrow": {"show": True, "draw": "lakshmana"}}, fov=36)
c.shot(4.2, on("rama", 26, 2.0), ("rama", "Let him come in, Lakshmana."), {"rama": {"clip": "Sit_Talk", "eyes": "lakshmana"}}, fov=34)
c.shot(3.8, over("angada", "lakshmana", -1, back=1.0), ("lakshmana", "Look at what he's got in his hand."), fov=34)
c.shot(4.2, on("rama", -24, 1.8), ("rama", "I have seen it. Let him in."), {"rama": {"clip": "Sit_Hear", "eyes": "lakshmana"}}, fov=32)
c.shot(6.6, raw([-2.6, 2.0, -4.2], [0.4, 1.4, 4.0], to=[-2.4, 1.9, -3.8]), None, {"lakshmana": {"walk": (-2.2, 5.2), "speed": 0.9, "pose": []}, "arrow": {"show": False}}, [(2.6, "angada", {"walk": (0.5, 2.6), "speed": 1.6, "then": "Charge_Held"}), (3.4, "lakshmana", {"face": (0.4, 2.0)})], fov=46)
c.shot(3.6, over("rama", "angada", 1, back=1.2, high=0.35), ("angada", "You knew I was coming."), {"angada": {"at": (0.5, 2.6), "face": "rama", "clip": "Charge_Held", "eyes": "rama"}, "lakshmana": {"at": (-2.2, 5.2), "face": (0.4, 2.0), "clip": "Idle"}, "rama": {"clip": "Sit", "eyes": "angada"}}, fov=40)
c.shot(6.4, on("rama", 28, 1.9), [(0, "rama", "I heard you on the path."), (2.3, "rama", "Come in out of the rain, Angada. Sit with me.")], {"rama": {"clip": "Sit_Talk", "eyes": "angada"}}, fov=34)
c.shot(5.0, on("angada", 30, 2.1), ("angada", "I came here with a weapon in my hand, and you offer me a seat?"), fov=36)
c.shot(6.4, on("rama", -26, 1.8), ("rama", "You lost your father. You may come to me angry, as often as you need to."), {"rama": {"clip": "Sit_Talk"}}, fov=32)
c.shot(3.8, raw([3.1, 1.7, 0.9], [0.05, 1.2, 0.5], to=[2.95, 1.7, 0.9]), None, {"rama": {"clip": "Sit"}}, fov=54)
c.shot(4.8, on("angada", -28, 1.8), ("angada", "If you could go back, would you do it again?"), fov=34)
c.shot(8.0, on("rama", 26, 1.75), [(0, "rama", "Yes. He had done a great wrong, and I had given my word."), (4.4, "rama", "But I have not forgotten what it cost you.")], {"rama": {"clip": "Sit_Talk"}}, fov=32)
c.shot(3.8, on("angada", 24, 1.7), ("angada", "You could at least say you're sorry."), fov=33)
c.shot(8.0, on("rama", -22, 1.6), [(0, "rama", "I am sorry for your grief, with all my heart."), (4.3, "rama", "I would not lie to you about the rest.")], {"rama": {"clip": "Sit_Talk"}}, fov=31)
c.shot(6.0, raw([-3.0, 1.6, 3.0], [0.5, 1.0, 0.2], to=[-2.85, 1.6, 2.9]), None, {"rama": {"clip": "Sit"}, "lakshmana": {"at": (-1.5, 6.2), "face": (0.4, 2.0)}}, fov=52, asks=["s_interact", "Sit down"])
c.shot(4.0, on("angada", 40, 2.9, up=0.1), None, {"angada": {"clip": "Charge_Lower"}}, fov=44, fx=[[0.9, "bolt_out"]])
c.shot(7.4, raw([-2.6, 1.45, 2.6], [0.8, 0.95, 0.2], to=[-2.4, 1.35, 2.3]), None, {"angada": {"walk": (1.75, 0.55), "speed": 0.95, "armed": False}}, [(3.0, "angada", {"face": (-0.3, -1.0)}), (4.0, "angada", {"clip": "Sit_Down"})], fov=48)
c.shot(4.6, raw([-1.55, 1.05, 0.7], BUNDLE, to=[-1.6, 0.95, 0.2]), None, {"angada": {"at": (1.75, 0.55), "face": (-0.3, -1.0), "clip": "Sit"}}, fov=30)
c.shot(3.4, on("angada", 26, 1.9), ("angada", "That's hers."), {"angada": {"clip": "Sit_Hear", "eyes": BUNDLE}}, fov=34)
c.shot(7.0, on("rama", 30, 1.8), [(0.6, "rama", "Yes. I listen to this rain, and I wonder whether she has a roof over her head.")], {"rama": {"clip": "Sit_Talk", "face": (0.9, 1.2), "eyes": BUNDLE}}, fov=33)
c.shot(6.4, raw([-1.7, 1.3, 2.4], [0.9, 0.7, -0.6], to=[-1.6, 1.25, 2.3]), [(1.4, "angada", "These are for you. They're blankets. My uncle sent them.")], {"blankets": {"show": True, "from": [1.55, 0, -0.35]}, "angada": {"clip": "Sit_Talk", "eyes": "rama"}, "rama": {"clip": "Sit", "eyes": "angada"}}, [(0.5, "blankets", {"from": [1.55, 0, -0.35], "go": [0.75, 0, -1.0], "over": 0.9})], fov=44)
c.shot(9.0, on("rama", 24, 1.75), [(0, "rama", "Thank you. I saw the lamps in the valley go out this evening, one after another."), (5.0, "rama", "Then I saw them again, on the high ground. How many people were there?")], {"rama": {"clip": "Sit_Talk", "eyes": "angada"}, "blankets": {"from": [0.75, 0, -1.0]}}, fov=33)
c.shot(4.4, on("angada", -26, 1.8), ("angada", "Four. An old man and three children."), {"angada": {"clip": "Sit_Low"}}, fov=34)
c.shot(6.2, on("rama", 20, 1.6), ("rama", "Then four people are alive tonight because you stopped on your way to me."), {"rama": {"clip": "Sit_Talk"}}, fov=31)
c.shot(7.4, raw([-2.7, 1.7, -3.2], [1.0, 1.2, 3.0], to=[-2.6, 1.7, -3.1]), None, {"rama": {"clip": "Sit", "eyes": "angada"}, "angada": {"clip": "Sit_Up"}}, [(2.7, "angada", {"walk": (0.7, 6.0), "speed": 1.35, "holds": "mace", "armed": True, "then": "Mace_Low"})], fov=48)
c.shot(4.4, on("angada", 28, 2.0), ("angada", "What am I supposed to do now?"), {"angada": {"at": (0.7, 6.0), "face": "rama", "clip": "Mace_Low", "eyes": "rama"}}, fov=36)
c.shot(7.4, on("rama", -22, 1.8), ("rama", "Your father asked me to look after you. I will, however long you are angry with me."), {"rama": {"clip": "Sit_Talk", "face": "angada"}}, fov=32)
c.shot(5.4, raw([-1.0, 1.9, -0.9], [0.0, 1.35, 8.0], to=[-0.9, 1.85, -0.5]), None, {"angada": {"walk": (0.4, 14.5), "speed": 1.6}, "rama": {"clip": "Sit"}, "lakshmana": {"face": (0.6, 16), "clip": "Idle"}}, fov=46)
c.shot(4.0, on("lakshmana", 26, 1.9), ("lakshmana", "He came here to kill you."), {"angada": {"show": False}, "lakshmana": {"at": (-1.5, 4.6), "face": "rama", "clip": "Talk_1", "eyes": "rama"}}, fov=34)
c.shot(4.4, on("rama", 24, 1.8), ("rama", "He came here because he is in pain."), {"rama": {"clip": "Sit_Talk", "eyes": "lakshmana"}}, fov=32)
c.shot(8.0, raw([-2.6, 1.8, 3.6], [0.1, 0.95, -0.4], to=[-2.7, 2.0, 4.8]), [(0, "rama", "Give me one of those blankets, and take one yourself."), (4.2, "rama", "You have not slept for three nights.")], {"rama": {"clip": "Sit_Talk"}, "lakshmana": {"walk": (0.75, 1.55), "speed": 1.0}}, [(4.6, "lakshmana", {"face": "rama", "clip": "Bow_Head"})], fov=46)

if __name__ == "__main__":
    for q in ALL.values():
        q.save()
