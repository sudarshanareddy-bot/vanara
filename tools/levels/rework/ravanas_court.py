"""Chapter 9, Ravana's Court: standing firm, alone. Over the wall, up the street between guards, the hall, and home over the roofs.
Plan: /mnt/project-files/rework/plans-ch9.md, words: script/new/chapter-9.md (Ravana's Court).
Map: the cliff and the camp at z -60, the rampart at z -4, the street to the palace at z 110, roofs north east of it to the
last court at (85, 232). The hall lies far off at HALL and is reached by a short fade."""
import math
from lib import *

HALL = (80, -50)
# number 0 until it takes the place of c5_65_court and c5_66_roof in slice/chapters.gd (then 65): only levels of the chapter list count
L = Level("rw_ravanas_court", 0, 5, "Ravana's Court", [(0, -60, 9), (0, -20, 8), (0, 10, 5), (0, 40, 0), (0, 98, 5)], realm="lanka", sky=("night", "clear"), wide=5.4,
          source="Valmiki's Ramayana, Yuddha Kanda 41, and later tradition (the foot)", intro="Before the first arrow flies, Rama asks once more for peace.", goal="Carry Rama's words to Ravana")
L.d["land"] = {"middle": [36, 100], "half": [90, 200]}
L.d["scatter_hills"] = False
L.d["country"] = {"hills": 0.3, "places": []}
L.d["town"] = True
L.d["land_look"] = {"paved": 1.0, "slab": [0.50, 0.45, 0.42]}
L.d["plants"] = [{"mix": "clear", "way": [[-26, 30], [26, 30]], "wide": 38}, {"mix": "clear", "way": [[-26, 90], [26, 90]], "wide": 38}, {"mix": "clear", "way": [[0, 150], [100, 150]], "wide": 45},
                 {"mix": "clear", "way": [[30, 225], [115, 225]], "wide": 45}, {"mix": "clear", "way": [[80, -78], [80, -22]], "wide": 24}]
L.d["mounts"] = [{"at": [0, -64], "wide": 34, "high": 12, "flat": 13, "step": 0, "rough": 0.5}]
L.d["climbs"] = [{"way": [[0, -52, 12, 3], [0, -44, 9, 3], [0, -34, 4, 3.4], [0, -24, 0, 4]], "bank": 2.5}]
L.d["start"] = [0, -64]
B = L.d["buildings"]
W = {"stone": "lanka"}


def says(id, who, i, lines, **k):
    return L.talk(id, who, i, lines, **k)


def sh(frm, at, says=None, to=None, fov=38, secs=None, **k):
    """One picture. says: "Name: words"; the name in small letters is also whose mouth moves."""
    q = {"from": frm, "at": at, "fov": fov, **k}
    if to:
        q["to"] = to
    if says:
        n, w = says.split(": ", 1)
        q["says"] = [n, w]
        q.setdefault("speaker", n.lower())
        secs = secs or round(2.0 + len(w) * 0.062, 1)
    q["secs"] = secs or 3.0
    return q


def scene(id, title, at, cast, shots, goal, set=None, r=6, turn=0, **k):
    t = L.step("scene", id, title, 0, goal, cast=cast, shots=shots, turn=turn, at=list(at[:2]), area=[at[0], at[1], r], entry=list(at[:2]), clear=[], **k)
    if set:
        t["set"] = set
    return t


# ------------------------------------------------------------------ the last offer
scene("offer", "The Last Offer", (0, -60), {
    "rama": {"look": "prince", "at": [0, 4.2], "face": [0, 40]}, "angada": {"at": [1.2, -3.4], "face": [0, 40]},
    "sugriva": {"look": "king", "at": [-3.0, 0.4], "face": [0, 4]}, "vibhishana": {"look": "prince", "tint": "6a86a0", "at": [2.9, 2.6], "face": [0, 4]},
    "plate": {"look": "thing:meal_plate"}, "rock": {"look": "thing:seat_log", "at": [-3.9, 1.7], "face": [-3, 4]}}, [
    sh([-1.6, 2.6, -4.6], [0.4, 1.6, 12], "Rama: There are a hundred thousand people down there. Most of them have done nothing.", to=[-1.3, 2.4, -3.2], fov=50,
       do={"plate": {"in_hands": ["sugriva", "both"]}, "angada": {"from": [1.2, 0, -3.4], "go": [1.0, 0, 1.6], "over": 3.4, "steps": True, "clip": "Walk", "then": "Idle"}}),
    sh([2.1, 1.7, 0.4], [-0.1, 1.55, 4.2], "Rama: I will ask him once more to give her back. Would you go to him, Angada?", do={"rama": {"face": "angada", "eyes": "angada"}, "angada": {"from": [1.0, 0, 2.2], "face": "rama"}}),
    sh([-1.2, 1.7, 4.4], [1.0, 1.45, 2.2], "Angada: Me? Hanuman knows the way.", do={"angada": {"eyes": "rama"}}),
    sh([2.0, 1.7, 1.0], [0.0, 1.55, 4.0], "Rama: Hanuman has frightened them. They would not listen to him."),
    sh([3.0, 1.6, 3.6], [0.4, 1.5, 3.0], "Rama: Ravana knew your father. He will talk to you about him. Some of it will be true, and it will hurt.", to=[2.7, 1.6, 3.5], fov=36,
       do={"rama": {"from": [0, 0, 4.0], "go": [0.4, 0, 3.4], "over": 1.4, "steps": True, "clip": "Walk", "then": "Idle"}, "vibhishana": {"from": [3.8, 0, 0.2]}}),
    sh([-0.9, 1.6, 4.3], [1.0, 1.4, 2.2], "Angada: Then why me?"),
    sh([2.3, 1.65, 1.4], [0.35, 1.55, 3.4], "Rama: Because you know what it costs when a king is not told everything.", do={"rama": {"hands": "shoulder:angada", "from": [0.62, 0, 3.0]}}, fov=34),
    sh([-0.7, 1.45, 4.2], [1.0, 1.4, 2.2], "Angada: I'll tell him everything.", do={"rama": {"hands": {}, "from": [0.2, 0, 3.8]}, "angada": {"clip": "Bow_Head_Stay"}}, cues=[[1.3, "angada", {"clip": "Idle"}]], secs=4.4),
    sh([2.4, 1.7, 0.6], [0.1, 1.55, 3.8], "Rama: That is all I ask. Whether he listens is not in your hands."),
    sh([-6.4, 1.8, 4.6], [-2.4, 1.0, 0.8], None, to=[-6.0, 1.7, 4.4], fov=40, secs=5.0,
       do={"plate": {"in_hands": None, "from": [-3.9, 0.43, 1.7]}, "sugriva": {"from": [-3.4, 0, 0.6], "face": "angada", "eyes": "angada"}, "angada": {"from": [1.0, 0, 1.8], "go": [-0.8, 0, 6.4], "over": 5.0, "steps": True, "soft": [0.2, 0], "clip": "Walk"}},
       cues=[[2.6, "sugriva", {"face": [-3.9, 1.7], "clip": "Take"}], [3.7, "plate", {"in_hands": ["sugriva", "both"], "within": 0.3}]]),
    sh([0.6, 1.7, 8.6], [2.6, 1.5, 4.4], "Vibhishana: He'll be friendly. Be careful when he's friendly.", fov=40,
       do={"vibhishana": {"from": [2.9, 0, 4.4], "face": "angada"}, "angada": {"from": [1.6, 0, 6.6], "face": [1.6, 40], "clip": "Idle"}}, cues=[[0.8, "angada", {"face": "vibhishana"}]]),
], "Go to Rama", r=9)
L.lamp("cliff", "The Cliff above Lanka", 0, 6, -5)
L.d["views"] = [] # no area of its own on the cliff: it turned the picture 45 degrees and back within 6 s on the way down

# ------------------------------------------------------------------ the rampart and the street
roofs = [{"id": "wall_w", "at": [-24, -4], "half": [18, 1.7], "top": 7.4}, {"id": "wall_e", "at": [24, -4], "half": [18, 1.7], "top": 7.4},
         {"id": "gatehouse", "at": [0, -4], "half": [6.2, 2.4], "top": 9.6}]
B.append(["tower_front", 0, -7.2, 0, 0.62, {"stone": "lanka", "floors": 3, "door": 5.0, "gaps": False, "solid": False}])
for s in (-1, 1):
    for i, z in enumerate([5.6 + 9.3 * k for k in range(10)]):
        B.append(["town_house", s * 10.6, round(z, 1), round(s * math.pi / 2, 3), 1.0, {"stone": "lanka", "wide": 9.0, "deep": 8.4, "floors": 3 if i % 3 != 1 else 2 if i > 2 else 3, "seed": (i * 2 + (s > 0)) % 6 + 1}])
    B.append(["carved_wall", s * 16.6, 101.5, math.pi / 2, 1.0, {"stone": "lanka", "long": 13.0, "high": 8.0}])
    for z, x in ((14, 21), (30, 22), (47, 21), (66, 22), (86, 21)):  # the city behind them
        B.append(["town_house", s * (x + 1), z, round(-s * math.pi / 2, 3), 1.25, {"stone": "lanka", "wide": 10.0, "deep": 8.0, "floors": 3 + z % 2, "seed": z % 6 + 1}])
B.append(["palace_front", 0, 110, 0, 1.0, W])
L.keep += [[0, z, 16] for z in range(0, 110, 10)]

L.step("reach", "over_wall", "Over the Wall", 1, "Climb the wall of Lanka and drop into the street", area=[0, 5, 5.5], entry=[0, 2], done=("Inside", "Before him only Hanuman has come over this wall alone. He has not even drawn a weapon."))
folk = lambda look, x, z, face, **k: {"look": look, "at": [x, z], "face": face, **k}
six = {"g%d" % i: folk("rakshasa", -2.6 if i % 2 else 2.6, 1.5 - 2.4 * (i // 2), [0, 30]) for i in range(6)}
walkers = {"g%d" % i: {"from": [-2.6 if i % 2 else 2.6, 0, 1.5 - 2.4 * (i // 2)], "go": [-2.6 if i % 2 else 2.6, 0, 7.5 - 2.4 * (i // 2)], "over": 5.0, "steps": True, "clip": "Walk_Formal", "soft": [0.2, 0], "face": [0, 60]} for i in range(6)}
on = lambda dz: {k: {**v, "from": [v["from"][0], 0, v["from"][2] + dz], "go": [v["go"][0], 0, v["go"][2] + dz]} for k, v in walkers.items()}
scene("inside", "A Roof Seen from Inside", (0, 8), {**six, "captain": folk("general", 0.0, 4.0, [0, 0]), "angada": {"at": [0, 0], "face": [0, 30]},
      "baker": folk("rakshasa", -4.9, 9.0, [0, 6]), "mother": folk("r_mother", 4.7, 13.0, [0, 9], who="r_mother"), "child": folk("lady", 4.2, 12.2, [0, 9], who="woman3", size=0.68)}, [
    sh([-3.6, 2.6, -5.2], [0.2, 1.4, 3.5], "Captain: Where's your army?", fov=50, speaker="captain"),
    sh([1.2, 1.6, 3.4], [-0.1, 1.45, 0], "Angada: Outside. I only came to talk."),
    sh([0.8, 1.5, 11.0], [-0.6, 1.5, 3.0], None, to=[0.8, 1.5, 12.4], secs=4.6, fov=46, do={**walkers, "captain": {"from": [0, 0, 4.0], "face": [0, 40], "go": [0, 0, 10.0], "over": 5.0, "steps": True, "clip": "Walk_Formal", "soft": [0.2, 0]},
       "angada": {"from": [0, 0, 0], "go": [0, 0, 6], "over": 5.0, "steps": True, "clip": "Walk", "soft": [0.2, 0]}, "baker": {"eyes": "angada"}}),
    sh([1.4, 1.5, 7.4], [4.4, 1.0, 12.4], "Child: Is that the one who set fire to our street?", fov=36, speaker="child", do={"angada": {"from": [0.6, 0, 9.2], "face": "child", "clip": "Idle"}, **{k: {"from": [(-2.6 if i % 2 else 2.0), 0, 7.6 - 2.0 * (i // 2)], "clip": "Idle", "face": [0, 60]} for i, k in enumerate(walkers)}, "captain": {"from": [-1.0, 0, 13.6], "clip": "Idle", "face": "angada"}, "child": {"eyes": "angada"}, "mother": {"eyes": "angada"}}),
    sh([3.2, 1.3, 11.6], [0.6, 1.45, 9.2], "Angada: No. That was a friend of mine. I'm sorry about your street."),
    sh([1.6, 1.6, 9.8], [4.6, 1.25, 12.8], None, to=[1.5, 1.6, 9.4], fov=34, secs=4.6, do={"child": {"go": [5.3, 0, 13.4], "over": 1.2, "steps": True, "clip": "Walk", "then": "Idle"}, "mother": {"eyes": "angada"}}),
], "Let them take you in", r=6)
L.lamp("street", "The Street of Lamps", 2, -4.7, -7.6)

GATES = [("g1", 28.4, "captain1", "First captain", [
    ["captain1", "They've sent a boy! Has your king run out of men?"],
    ["?", [["Come outside, and I'll show you what a boy can do."], ["No. He'd like all of them to live, and all of you. That's why I'm here."]]]],
    "That's what I thought. Come back when you want to talk."),
         ("g2", 56.3, "captain2", "Second captain", [
    ["captain2", "You serve the man who shot your father. How do you sleep?"],
    ["?", [["Say that once more."], ["Badly, for a long time. May I go through now?"], ["I don't serve him."]]]],
    "There he is, the angry one. Try again."),
         ("g3", 84.2, "captain3", "Third captain", [
    ["captain3", "On your knees, monkey. That's how one goes to the king."],
    ["?", [["Make me."], ["I kneel to my elders, because I love them. I've only come here with a message."]]]],
    "With pleasure. You can start again from there.")]
right = {"g1": "No. He'd like all of them to live, and all of you. That's why I'm here.", "g2": "Badly, for a long time. May I go through now?", "g3": "I kneel to my elders, because I love them. I've only come here with a message."}
L.d["pieces"] = [{"kind": "fire", "look": "basket", "lit": True, "at": [x, z]} for z in (-50, -38, -26, -15) for x in (-3.6, 3.6)]  # the cliff road was too dark to play (First Feel 5)
L.d["sky"]["own"] = {"light": 2.0, "shade": 1.5}
L.d["trail"] += [[0, 0, 0, 100, 17], [0, 118, 20, 150, 26], [40, 150, 45, 235, 26], [70, 235, 100, 232, 24]]
gates = []
for n, (g, z, who, name, lines, scolds) in enumerate(GATES):
    flag(L, g, ["way" + g[1]], at=(0, z), up=2.4)
    L.d["pieces"].append({"kind": "gate", "id": "door_" + g, "at": [0, z], "yaw": 0, "wide": 7.0, "tall": 7, "when": ["extra:" + g]})
    for s in (-1, 1):  # its two towers, up to the houses
        B.append(["carved_wall", s * 5.6, z, 0, 1.0, {"stone": "lanka", "long": 3.0, "high": 7.6}])
    L.way.append((0, z, 4))
    i = len(L.way) - 1
    L.stand(who, i, 0, -2.2, face=[0, z - 12])
    L.step("solve", "way" + g[1], ("The First Gate", "The Second Gate", "The Third Gate")[n], i, "Answer the captain without giving him a fight", area=[0, z - 4, 6], entry=[0, z - 6], clear=[])
    L.story["talks"].append({"id": "at_" + g, "who": who, "when": ["done:inside"] if n == 0 else ["extra:g%d" % n], "title": name, "lines": lines, "near": 3.4, "mark": [0, z - 4.4], "main": True})
    gates.append({"id": g, "talk": "at_" + g, "who": who, "right": right[g], "at": [0, z - 2.2], "aside": [3.4, z - 1.6], "scolds": scolds})
extra(L, "gatekeepers", "keepers", gates=gates, escort=6, **{"from": ["done:inside"], "until": ["done:friend"]})
L.d["limits"] = [{"at": [0, 48], "half": [6.5, 50], "yaw": 0, "off": ["double", "dash", "climb", "trees"], "why": "You came as an envoy, between their guards. Walk", "when": ["done:over_wall"], "until": ["done:friend"]}]
L.d["views"].append({"look": "behind", "at": [0, 52], "half": [6.5, 52], "yaw": 0, "tilt": 5, "high": 3.0, "shows": 17, "line": False, "cut": False, "follow": True})
for i, (x, z) in enumerate([(-4.6, 21), (4.6, 23), (-4.7, 38), (4.5, 41), (-4.5, 47), (4.6, 51), (-4.6, 67), (4.5, 69), (-4.6, 76), (4.6, 79)]):
    L.d["folk"].append({"at": [x, z], "yaw": 90 if x < 0 else 270, "look": "rakshasa" if i % 3 else "general", "clip": "Idle", "when": ["!done:friend"]})

# ------------------------------------------------------------------ the hall
hx, hz = HALL
moves = [{"when": ["done:way3", "!done:friend"], "from": "city", "at": [0, 103], "to": [hx, hz - 17], "face": 0},
         {"when": ["done:seize"], "from": "hall", "to": [0, 120, 13.2], "face": 0},
         {"when": ["done:court", "extra:bell_c"], "from": "city", "at": [104, 232], "to": [2, -66], "face": 0}]
extra(L, "throne_hall", "garland", at=list(HALL), garland="done:gift", opens=["lay"], moves=moves)
L.d["views"].append({"look": "behind", "at": [hx, hz], "half": [13, 23], "yaw": 0, "tilt": 2.5, "high": 4.0, "shows": 23, "line": False, "cut": False, "follow": True})
L.keep.append([hx, hz, 30])
STEPS_UP = lambda n: [0, 0.25 * n, 9.4 + 0.55 * n - 0.2]
throne = {"ravana": {"look": "ravana", "at": [0, 2.71, 17.0], "face": [0, 0], "clip": "Sitting_Idle"}}
men = {"indrajit": {"look": "indrajit", "at": [3.6, 7.6], "face": [0, 2]}, "prahasta": {"look": "general", "at": [-3.6, 7.6], "face": [0, 2]}}
low = {"ravana": {"look": "ravana", "at": [0, 5.6], "face": "angada"}}
A = {"angada": {"at": [0, 2.6], "face": [0, 20]}}
scene("friend", "The Friend of His Father", HALL, {**throne, **men, "angada": {"at": [0, -9], "face": [0, 20]}}, [
    sh([0.0, 1.5, -15.5], [0, 5.4, 12], None, to=[0, 1.7, -12.5], fov=62, secs=6.5, do={"angada": {"from": [0, 0, -9.5], "go": [0, 0, -1.6], "over": 6.5, "steps": True, "clip": "Walk", "soft": [0, 0]}}),
    sh([4.8, 1.3, 4.0], [-1.0, 1.5, 2.2], "Ravana: Another monkey. What do they call you?", to=[4.4, 1.3, 3.6], fov=46, speaker="ravana", heads=["angada"], do={"angada": {"from": [0, 0, 0], "go": [0, 0, 2.6], "over": 2.2, "steps": True, "clip": "Walk", "soft": [0, 0.4], "then": "Idle", "eyes": "ravana"}}, cues=[[0.1, "sound", "laugh"]][:0]),
    sh([1.1, 1.45, 5.0], [-0.05, 1.45, 2.6], "Angada: Angada. I'm Vali's son.", fov=34),
    sh([-3.4, 2.0, 5.2], [0.1, 2.5, 11], None, to=[-3.2, 1.8, 3.4], fov=48, secs=8.0, heads=["ravana"], do={"ravana": {"from": [0, 2.0, 14.6], "go": [0, 0.0, 5.6], "over": 7.4, "steps": True, "clip": "Walk_Formal", "then": "Idle", "blend": 0}, "angada": {"eyes": "ravana"}}),
    sh([-1.7, 1.75, 1.5], [0.15, 2.0, 5.6], "Ravana: You have his shoulders. Did he ever tell you how we met?", fov=38, do={"ravana": {"eyes": "angada", "from": [0, 0, 5.6], "clip": "Idle"}}),
    sh([1.2, 1.6, 5.2], [-0.05, 1.45, 2.6], "Angada: He said he was praying, and you came from behind.", fov=34),
    sh([-1.9, 1.7, 1.9], [0.1, 1.95, 5.6], "Ravana: I wanted to fight him! He put me under his arm like a loaf of bread, and went on praying. At four different seas!", to=[-1.7, 1.7, 2.2], fov=40, do={"ravana": {"clip": "Idle_Talking"}}),
    sh([1.2, 1.55, 4.8], [0, 1.45, 2.6], "Angada: He said you kicked.", fov=32),
    sh([-4.8, 1.8, 3.9], [0, 1.75, 4.1], None, fov=44, secs=4.2, heads=["ravana", "angada"], do={"ravana": {"clip": "Idle"}}, cues=[[2.0, "ravana", {"clip": "Idle_Talking"}]]),
    sh([-1.6, 1.8, 2.4], [0.1, 2.0, 5.6], "Ravana: We lit a fire that evening, and swore to be brothers. When I heard how he died, I had every lamp in this hall put out. For three days.", to=[-1.3, 1.8, 2.9], fov=34, do={"ravana": {"clip": "Idle"}}),
    sh([1.0, 1.4, 4.7], [-0.05, 1.42, 2.6], None, to=[0.9, 1.4, 4.5], fov=30, secs=4.0, do={"angada": {"clip": "Bow_Head_Stay", "eyes": None}}),
], "Walk up to the throne", r=16)
scene("gift", "What Ravana Gives", HALL, {**A, **low, **men, "servant": {"look": "rakshasa", "at": [4.0, 9.4], "face": "angada", "size": 0.95}, "garland": {"look": "thing:garland_held", "hidden": True}}, [
    sh([2.9, 1.7, 0.4], [0.6, 1.5, 6.0], None, to=[2.7, 1.7, 0.7], fov=46, secs=4.6, do={"servant": {"from": [6.4, 0, 6.2], "go": [1.7, 0, 5.2], "over": 3.8, "steps": True, "clip": "Walk_Formal", "then": "Idle", "hands": {"L": ["servant", 0.2, 1.05, 0.42], "R": ["servant", -0.2, 1.05, 0.42]}}, "garland": {"show": True, "in_hands": ["servant", "both"]}}),
    sh([-1.9, 1.7, 2.2], [0.3, 1.9, 5.6], "Ravana: A stranger shot your father from behind a tree. Your uncle paid him for it with an army. And you carry their messages.", fov=38, do={"angada": {"eyes": "garland"}, "garland": {"in_hands": ["servant", "both"]}}),
    sh([3.4, 1.7, 6.2], [0.2, 1.6, 2.6], "Ravana: Take ten thousand of my men. Go home over your bridge, and take back what belongs to you. I want nothing for it.", to=[2.6, 1.7, 5.6], fov=42,
       do={"ravana": {"from": [-1.6, 0, 4.6], "go": [-1.9, 0, 0.9], "over": 5.0, "steps": True, "clip": "Walk_Formal", "then": "Idle", "face": [-1.9, -4]}, "servant": {"show": False}, "garland": {"show": False}}, cues=[[5.2, "ravana", {"face": "angada"}]]),
    sh([1.2, 1.5, 4.7], [-0.1, 1.45, 2.6], "Angada: Nothing?", fov=34, do={"angada": {"face": [0, 20]}}),
    sh([-2.3, 1.6, 1.0], [0.3, 1.7, 4.5], "Ravana: You're my brother's son. In this house you're mine.", to=[-2.1, 1.6, 1.3], fov=42, do={"ravana": {"from": [0.2, 0, 4.5], "face": "angada", "hands": {"L": ["ravana", 0.2, 1.12, 0.44], "R": ["ravana", -0.2, 1.12, 0.44]}}, "garland": {"show": True, "in_hands": ["ravana", "both"]}}),
    sh([3.7, 1.4, 3.75], [0.1, 1.35, 3.75], None, to=[3.3, 1.4, 3.75], fov=40, secs=5.0, heads=[], do={"garland": {"in_hands": ["ravana", "both"]}, "angada": {"from": [0, 0, 3.0], "hands": {"L": ["angada", 0.18, 1.08, 0.42], "R": ["angada", -0.18, 1.08, 0.42]}}}, cues=[[2.4, "garland", {"in_hands": ["angada", "both"], "within": 0.6}], [3.2, "ravana", {"hands": {}}]]),
], "Listen to the king", r=16)
# he stands with it as long as he likes; Ravana waits beside the steps
L.d["folk"] += [{"at": [hx + 4.4, hz + 7.0], "yaw": 215, "look": "ravana", "who": "ravana", "clip": "Idle", "when": ["done:gift", "!entered:everything"]},
                {"at": [hx + 6.0, hz + 9.0], "yaw": 215, "look": "indrajit", "who": "indrajit", "clip": "Idle", "when": ["done:gift", "!entered:everything"]},
                {"at": [hx + 6.0, hz + 9.0], "yaw": 225, "look": "indrajit", "who": "indrajit", "clip": "Idle", "when": ["done:everything", "!entered:bends"]},
                {"at": [hx - 4.6, hz + 7.6], "yaw": 150, "look": "general", "clip": "Idle", "when": ["done:gift", "!entered:everything"]},
                {"at": [hx - 4.6, hz + 7.6], "yaw": 135, "look": "general", "clip": "Idle", "when": ["done:everything", "!entered:bends"]},
                {"at": [hx + 2.6, hz + 8.4], "yaw": 206, "look": "ravana", "who": "ravana", "clip": "Idle", "when": ["done:everything", "!entered:bends"]}]
L.step("solve", "lay", "The Garland", 0, "It is yours, if you want it. The steps of the throne are before you", area=[hx, hz + 5, 14], entry=[hx, hz + 2], clear=[])
onstep = {"garland": {"look": "thing:garland_held", "at": [0, 0.29, 9.65]}}
scene("everything", "Everything", HALL, {"angada": {"at": [0, 7.6], "face": [1.9, 7.6]}, **men, **onstep, "ravana": {"look": "ravana", "at": [1.9, 7.6], "face": "angada"}}, [
    sh([-2.3, 1.5, 9.9], [0.7, 1.65, 7.7], "Angada: He gave his away when he was dying. He gave it to my uncle.", fov=48),
    sh([-0.6, 1.7, 6.2], [1.9, 2.0, 7.6], "Ravana: Then he was weak at the end.", fov=36),
    sh([2.6, 1.6, 6.3], [0, 1.45, 7.6], "Angada: No. It was the hardest thing I ever saw him do.", fov=34),
    sh([-3.6, 2.4, -4.4], [0.3, 1.8, 5.0], "Angada: My father once asked me about the archer outside our gate. I said: he's good. That was all I said.", to=[-3.0, 2.2, -3.6], fov=46,
       do={"angada": {"from": [0, 0, 2.2], "face": [0, 20]}, "ravana": {"from": [0, 0, 7.0], "face": "angada"}, "garland": {"from": [0, 0.29, 9.65]}}),
    sh([1.3, 1.5, 5.2], [-0.05, 1.45, 2.8], "Angada: I'll tell you all of it. I saw him send one arrow through seven trees. The sea stood up in front of him and folded its hands.", fov=34,
       do={"angada": {"from": [0, 0, 2.2], "go": [0, 0, 3.1], "over": 1.2, "steps": True, "clip": "Walk", "then": "Idle_Talking"}}),
    sh([-1.9, 1.6, 6.4], [0.0, 1.5, 3.7], "Angada: He could have been here tonight. He's sitting out there on a stone, because he doesn't want your people to die. Give her back, and he'll go home. He told me to say that, and he means it.", to=[-1.5, 1.6, 6.0], fov=36,
       do={"angada": {"from": [0, 0, 3.1], "go": [0, 0, 4.0], "over": 1.2, "steps": True, "clip": "Walk", "then": "Idle"}}),
    sh([-1.5, 1.7, 3.4], [0.15, 2.0, 7.0], "Ravana: And you believe him? The man who killed your father?", fov=34),
    sh([1.0, 1.5, 6.0], [-0.02, 1.46, 4.0], "Angada: My father took his brother's wife. He wouldn't listen to anybody. I loved him, and he was wrong.", to=[0.8, 1.5, 5.7], fov=30),
    sh([0, 1.6, -13], [0, 4.6, 12], None, to=[0, 1.6, -12], fov=58, secs=3.6),
    sh([1.0, 1.5, 5.9], [-0.02, 1.46, 4.0], "Angada: It took me a long time to say that. You're doing the same thing now, and that's how I know how it ends.", to=[0.9, 1.5, 5.7], fov=30),
    sh([0.9, 1.7, 3.2], [0.0, 2.1, 7.4], None, to=[0.7, 1.75, 3.9], fov=38, secs=8.0, do={"ravana": {"face": [0, 30], "eyes": None}}),
    sh([4.0, 1.7, -9.0], [6.5, 1.6, -6.2], None, to=[3.8, 1.7, -8.8], fov=34, secs=2.6),
], "Speak to the king", r=16)
L.step("foot", "foot", "The Foot", 0, "Stand firm. Do not strike back", area=[hx, hz + 3, 4], entry=[hx, hz], clear=[], facing=0.0, still=True, begin="Put down your foot", firm="Keep your foot on the floor",
       lost="You struck at them, and your foot slipped. Stand firm and let them pull", rounds=[
           {"who": "Indrajit", "kinds": ["warrior"], "says": "Father, let me throw him out. One man will do.", "heaves": [[1.0, 1.2], [0.9, 1.4]], "shouts": ["Your father died behind a tree!"], "fails": "The foot has not moved"},
           {"who": "Prahasta", "kinds": ["warrior", "warrior", "brute", "warrior"], "says": "Four of you. All together!", "heaves": [[1.0, 1.5], [0.7, 0.0], [0.8, 1.6]], "shouts": ["He sold his father for a crown he never got!", "Hit us, coward! Hit us!"], "fails": "Four men lie on the floor of the hall"},
           {"who": "The hall", "kinds": ["warrior", "warrior", "brute", "brute"], "says": "Pull! For the king!", "heaves": [[1.0, 1.7], [0.6, 1.4], [1.0, 2.2]], "shouts": ["Vali was a thief! He stole his brother's wife!", "Why don't you fight?"], "fails": "He isn't even fighting back!"}])
watch = {"indrajit": {"look": "indrajit", "at": [6.0, 9.0], "face": [0, 3]}, "prahasta": {"look": "general", "at": [-4.6, 7.6], "face": [0, 3]}}  # where they stood during the foot
scene("bends", "The King Bends Down", HALL, {"angada": {"at": [0, 3.0], "face": [0, 20]}, **watch, "ravana": {"look": "ravana", "at": [2.6, 8.4], "face": "angada"}}, [
    # one long picture from the side: the king comes, bends down, and the prince takes his foot away; the hall watches
    sh([-6.2, 1.25, 4.3], [0, 1.25, 4.3], None, to=[-5.4, 1.15, 3.9], fov=40, secs=10.6,
       do={"ravana": {"from": [2.6, 0, 8.4], "go": [0, 0, 4.35], "over": 4.4, "steps": True, "clip": "Walk_Formal", "then": "Idle", "face": "angada"}, "angada": {"clip": "Idle_FoldArms", "eyes": "ravana"}},
       cues=[[5.0, "ravana", {"kneel": 1, "slowly": 1.5, "bend": 0.75, "hands": {"L": ["angada", 0.12, 0.2, 0.34], "R": ["angada", -0.12, 0.2, 0.34]}}],
             [8.0, "angada", {"from": [0, 0, 3.0], "go": [0, 0, 2.35], "over": 0.7, "steps": True, "clip": "Walk", "then": "Idle"}], [8.3, "ravana", {"hands": {}}]]),
    sh([-1.7, 1.3, 4.6], [0, 1.5, 2.35], "Angada: Not my feet. Go and touch Rama's. He'd lift you up.", to=[-1.55, 1.3, 4.45], fov=32, do={"ravana": {"kneel": 1, "bend": 0.5}, "angada": {"from": [0, 0, 2.35], "clip": "Idle", "eyes": "ravana"}}),
    sh([-3.8, 1.6, -0.6], [0.1, 1.5, 4.4], None, to=[-3.6, 1.6, -0.4], fov=44, secs=4.6, do={"ravana": {"kneel": 0, "bend": 0, "eyes": None}}),
    # his face from below, the gold of his hall over him
    sh([1.0, 1.25, 2.5], [0.05, 2.25, 4.35], "Ravana: Seize him!", fov=36, secs=3.0, do={"ravana": {"eyes": "angada", "clip": "Idle"}}),
], "Stand still", r=16)
L.step("seized", "seize", "Four Against One", 0, "Let them take hold of you", area=[hx, hz + 2.4, 8], entry=[hx, hz], clear=[], hint="Leap, with all four of them")

# ------------------------------------------------------------------ the roofs
roofs += [{"id": "terrace", "at": [0, 126.5], "half": [15, 13], "top": 13.2, "garden": [
              ["inlay", 0, 0, 7.5, 11.0], ["inlay", 11.2, 0, 2.0, 11.0], ["inlay", -11.2, 0, 2.0, 11.0], ["pavilion", -11.2, 6.5, 3.4], ["pavilion", 11.2, -5.5, 3.4],
              ["bed", 9.0, 3.0, 0.45, 3.2], ["bed", -8.8, -3.0, 0.45, 4.4], ["bed", 0, 11.6, 4.0, 0.45], ["bed", 10.0, -11.6, 2.4, 0.45], ["bed", -10.0, -11.6, 2.4, 0.45], ["toys", -5.2, -5.8, 20]]},
          {"id": "d1", "at": [19.4, 142.0], "top": 13.5, "kind": "dish", "sinks": 2.0}, {"id": "d2", "at": [24.8, 147.6], "top": 14.0, "kind": "dish", "sinks": 2.0}, {"id": "d3", "at": [30.6, 153.0], "top": 14.6, "kind": "dish", "sinks": 2.0},
          {"id": "a", "at": [43.4, 162], "half": [7.4, 7], "top": 15.0, "garden": [["inlay", 0, 0, 5.6, 5.2], ["bed", 5.9, -2.5, 0.4, 1.6], ["bed", 0.6, 5.9, 1.8, 0.4]]},
          {"id": "side", "at": [56, 195.5], "half": [6, 24.5], "top": 28.0},
          {"id": "l1", "at": [48.3, 174.2], "half": [1.7, 2.2], "top": 16.0, "kind": "ledge"}, {"id": "l2", "at": [48.3, 181.8], "half": [1.7, 2.0], "top": 17.6, "kind": "ledge"},
          {"id": "l3", "at": [48.0, 188.8], "top": 18.6, "kind": "dish", "sinks": 3.0}, {"id": "l4", "at": [48.3, 196.0], "half": [1.7, 2.0], "top": 18.6, "kind": "ledge"},
          {"id": "l5", "at": [48.3, 203.6], "half": [1.7, 2.2], "top": 20.4, "kind": "ledge"}, {"id": "l6", "at": [48.0, 210.6], "top": 21.2, "kind": "dish", "sinks": 3.0},
          {"id": "l7", "at": [48.3, 217.0], "half": [1.7, 1.6], "top": 21.2, "kind": "ledge"},
          {"id": "b", "at": [47, 228.6], "half": [9, 6.8], "top": 20.4, "garden": [["inlay", 0, 0, 7.2, 5.0], ["bed", -7.9, 1.0, 0.4, 2.0], ["bed", 0, 5.9, 2.6, 0.4]]}, {"id": "up", "at": [58.8, 231.4], "half": [1.7, 1.7], "top": 22.8}, {"id": "c", "at": [62.4, 240], "half": [4.8, 5], "top": 25.0}]
CX, CZ = 85, 232
roofs += [{"id": "cw", "at": [70, CZ], "half": [1, 15], "top": 7.4}, {"id": "cn", "at": [CX, CZ + 15], "half": [16, 1], "top": 7.4}, {"id": "cs", "at": [CX, CZ - 15], "half": [16, 1], "top": 7.4},
          {"id": "ce1", "at": [100, CZ - 9.2], "half": [1.2, 5.8], "top": 9.0}, {"id": "ce2", "at": [100, CZ + 9.2], "half": [1.2, 5.8], "top": 9.0}]
L.d["pieces"].append({"kind": "gate", "id": "outer", "at": [100, CZ], "yaw": 90, "wide": 6.8, "tall": 7, "when": ["done:court", "extra:bell_c"]})
flag(L, "peak_flag", ["peak"], at=(0, 131), up=15.5)
extra(L, "roofs", "roofs", roofs=roofs, flat=[[-32, -10, 32, 116], [-34, 112, 122, 264]], zone=[-40, 113.5, 106, 262, 11.0], but=[[69, 216, 106, 248]], zone_until=["done:court", "extra:bell_c"],
      windows=[[49.9, 18.0, 178.4, -1, 0], [49.9, 20.0, 192.6, -1, 0], [49.9, 22.6, 200.2, -1, 0], [49.9, 24.0, 207.6, -1, 0]],
      ways={"peak": ["terrace"], "ring_a": ["d1", "d2", "d3", "a"], "ring_b": ["l1", "l2", "l3", "l4", "l5", "l6", "l7", "b"], "tower": ["up", "c"]},
      lights=[[s * 3.8, 4.2, z, 11] for z, s in ((10, 1), (22, -1), (36, 1), (49, -1), (63, 1), (77, -1), (92, 1))] + [[0, 5, 103, 16], [0, 17, 125, 18], [43, 18, 160, 14], [47, 24, 229, 15], [62, 28, 240, 12], [85, 7, 226, 18], [92, 5, 240, 14], [44, 21, 182, 14], [44, 24, 203, 14]],
      peak={"at": [0, 132], "top": 13.2, "flag": "peak_flag"},
      guards=[["scout", 46, 159], ["warrior", 42, 166]], guards_top=15.0, guards_when=["done:cry"],
      wakes=[[["done:seize"], [0, 120, 13.2]], [["extra:bell_a"], [43, 162, 15.0]], [["extra:bell_b"], [47, 228, 20.4]]])
low_city = [(24, 128, 2), (30, 140, 2), (20, 158, 2), (31, 170, 1), (36, 184, 2), (35, 197, 1), (34, 210, 2), (60, 154, 2), (72, 166, 2), (70, 184, 3), (72, 202, 2), (62, 256, 2), (44, 246, 2), (28, 226, 2), (-24, 126, 2), (-24, 140, 3), (4, 152, 2), (-10, 150, 2), (84, 256, 3), (98, 262, 2), (112, 214, 2), (114, 250, 3)]
for i, (x, z, f) in enumerate(low_city):  # the roofs he looks down on
    B.append(["town_house", x, z, round((i * 7 % 4) * math.pi / 2, 3), 1.0, {"stone": "lanka", "wide": 9.0, "deep": 8.4, "floors": f, "seed": i % 6 + 1}])
L.step("solve", "peak", "The Peak of the Palace", 0, "Break the golden peak with your foot", area=[0, 126, 14], entry=[0, 120], clear=[])
scene("cry", "Remember That", (0, 122), {"angada": {"at": [0, 0], "face": [0, -20]}}, [
    sh([-3.4, 13.9, -7.6], [0, 15.0, 0], "Angada: I'm Angada, Vali's son! I came to offer you peace! Remember that!", to=[-2.6, 13.7, -6.6], fov=46, do={"angada": {"from": [0, 13.2, 0], "clip": "Idle_Talking"}}, fx=[[0.2, "dust", [2, 13.4, 6], 2.0]]),
    sh([3.5, 18.6, 8.5], [-1.0, 13.0, -6.0], None, to=[4.2, 19.4, 9.5], fov=54, secs=4.0, do={"angada": {"from": [0, 13.2, 0], "clip": "Idle"}}, fx=[[0.4, "sound:bell", 4.0, 0.55], [1.6, "sound:bell", 4.0, 0.55], [2.8, "sound:bell", 4.0, 0.55]]),
], "Go to the edge of the roof", r=9)
bell = lambda id, n, title, goal, at, **k: (extra(L, "alarm_bell", id, at=list(at), opens=["ring_" + id[-1]], **k), n and L.step("solve", "ring_" + id[-1], title, 0, goal, area=[at[0], at[1], 8], entry=list(at), clear=[]))
bell("bell_a", 1, "The First Bell", "Three bells call the garrison out on your people. Silence the first", (43.4, 164.6), foot=15.05, lands=15.05, high=4.6, span=2.6, yaw=0, peg=[39.0, 160.4], when=["done:cry"])
bell("bell_b", 1, "The Second Bell", "Along the palace wall to the second bell", (44.4, 230.4), foot=20.45, lands=20.45, high=4.6, span=2.6, yaw=0, peg=[50.6, 225.6], when=["done:cry"])
L.d["views"] += [{"look": "behind", "at": [22, 143], "half": [24, 34], "yaw": 40, "tilt": 14, "high": 2.8, "shows": 20, "line": False, "cut": False, "follow": True, "when": ["done:seize"]},
                 {"look": "stage", "at": [48.3, 196], "half": [24, 3], "yaw": 90, "shows": 21, "tall": 40, "why": "The wall is polished marble"},
                 {"look": "behind", "at": [54, 232], "half": [16, 13], "yaw": 60, "tilt": 14, "high": 2.8, "shows": 20, "line": False, "cut": False, "follow": True}]
L.step("solve", "tower", "The Last Tower", 0, "Up to the last tower", area=[62.4, 240, 4], entry=[62.4, 240], clear=[])
flag(L, "on_tower", ["tower"], at=(62.4, 240), up=26.5)
L.d["extras"][-1]["near"] = [62.4, 25.0, 240, 4.0]
scene("garden", "The Far Garden", (62.4, 240), {"sita": {"look": "lady", "at": [1.5, 0, -1.9], "face": [0, -20], "clip": "Sit_Far"}}, [
    sh([5, 15, -44], [0, 3.0, 0], None, to=[4, 13.5, -38], fov=46, secs=6.5),
    sh([3.4, 6.4, -20], [1.2, 1.0, -1.6], None, to=[3.0, 5.6, -17], fov=30, secs=5.0),
    sh([-2.6, 1.4, -6.4], [1.5, 0.95, -1.9], None, to=[-2.3, 1.4, -5.9], fov=34, secs=5.0, do={"sita": {"eyes": [4, 9, -40]}}),
], "Look out from the tower", set="ashoka_grove:night", r=5)
scene("bows", "Too Far Away to Hear", (62.4, 240), {"angada": {"at": [2.0, 2.0], "face": [30, 30]}}, [
    sh([4.6, 26.6, 5.2], [1.9, 26.2, 1.8], None, to=[4.4, 26.5, 5.6], fov=36, secs=5.5, do={"angada": {"from": [2.0, 25.0, 2.0], "clip": "Namaste"}}),
    sh([-1.2, 27.0, -2.6], [4.0, 26.0, 8.0], None, to=[-1.4, 27.2, -3.2], fov=50, secs=4.0, do={"angada": {"from": [2.0, 25.0, 2.0], "clip": "Idle"}}, fx=[[0.4, "sound:bell", 4.0, 0.55], [1.6, "sound:bell", 4.0, 0.55]]),
], "Look out from the tower", r=5)
L.step("fight", "court", "The Last Court", 0, "Down into the last court. The bell hangs over their heads", area=[CX, CZ, 13], entry=[CX - 10, CZ], clear=[[CX, CZ, 15]], late=True, guards=[
    {"kind": k, "at": [CX + x, CZ + z]} for k, x, z in (("captain", 3, 0), ("warrior", 0, 3), ("shield", 1, -3), ("warrior", -2, 0), ("scout", -3, 7), ("archer", 10, 7), ("archer", 10, -7), ("sorcerer", 9, 0))])
L.d["mix"] = False
bell("bell_c", 1, "The Third Bell", "Strike the peg, and the bell falls", (CX, CZ), foot=0.0, lands=0.0, high=9.0, span=5.0, yaw=0, size=1.5, peg=[CX - 9.5, CZ - 8], when=["done:bows"])
L.d["lamps"].append({"id": "court_lamp", "name": "The Last Court", "at": [CX - 12.5, CZ + 11], "wake": [CX - 11, CZ + 8.5]})
L.d["limits"].append({"at": [CX, CZ], "half": [15, 15], "yaw": 0, "off": ["double", "climb"], "why": "The walls are polished marble, and guards stand on them", "when": ["done:bows"], "until": ["extra:bell_c", "done:court"]})

# ------------------------------------------------------------------ the plate
L.step("reach", "home", "Home", 0, "Out through the gate, home to the fire", area=[2, -66, 5], entry=[2, -66], clear=[])
scene("plate", "The Plate", (0, -66), {"fire": {"look": "thing:campfire", "at": [0, 0]}, "log": {"look": "thing:seat_log", "at": [1.9, 0.6], "face": [0, 0]}, "log2": {"look": "thing:seat_log", "at": [-1.6, -1.6], "face": [0, 0]},
      "rama": {"look": "prince", "at": [-1.45, -1.45], "face": [0, 0], "clip": "Sit"}, "angada": {"at": [2.0, 3.4], "face": [0, 0]}, "sugriva": {"look": "king", "at": [3.8, -2.0], "face": [1.9, 0.6]},
      "plate": {"look": "thing:meal_plate"}, "food": {"look": "thing:meal_plate_open", "hidden": True}, "jambavan": {"look": "jambavan", "at": [-4.2, 3.8], "face": [0, 0]}, "laghu": {"look": "runner", "at": [-3.0, 4.2], "face": [0, 0]}}, [
    sh([4.6, 2.0, -4.6], [-0.4, 0.9, 0.6], "Rama: Did he listen to you?", fov=46, do={"plate": {"in_hands": ["sugriva", "both"]}, "angada": {"from": [2.0, 0, 3.6], "go": [1.3, 0, 1.9], "over": 2.0, "steps": True, "clip": "Walk", "then": "Idle", "eyes": "rama"}, "sugriva": {"show": False}, "rama": {"eyes": "angada"}}, cues=[[0, "plate", {"show": False}]]),
    sh([-0.7, 1.35, 0.3], [1.3, 1.4, 1.9], "Angada: For a moment. Then somebody laughed.", fov=40),
    sh([0.9, 1.1, 0.9], [-1.4, 0.95, -1.4], "Rama: You told him everything. Nobody can do more. Rest now.", fov=36),
    sh([-2.4, 1.5, 2.2], [1.8, 0.7, 0.4], None, fov=42, secs=5.6, do={"angada": {"from": [1.75, 0, 0.55], "face": [0, 0], "clip": "Sit_Down", "blend": 0}, "sugriva": {"show": True, "from": [4.6, 0, -1.4], "go": [2.9, 0, -0.1], "over": 2.4, "steps": True, "clip": "Walk", "then": "Give_Low", "face": [1.9, 0.6]}, "plate": {"show": True, "in_hands": ["sugriva", "both"]}},
       cues=[[4.2, "plate", {"in_hands": None, "from": [2.5, 0.43, 0.3]}], [4.8, "sugriva", {"clip": "Idle", "face": [6, -3]}]]),
    sh([0.2, 1.1, 1.8], [1.9, 0.95, 0.5], "Angada: He offered me an army. To take the throne away from you.", fov=40, do={"angada": {"clip": "Sit", "eyes": [0, 0.4, 0]}, "plate": {"from": [2.5, 0.43, 0.3]}, "sugriva": {"from": [3.0, 0, -0.4], "face": [6, -3], "go": [3.7, 0, -0.9], "over": 1.6, "steps": True, "clip": "Walk", "then": "Idle"}}),
    sh([5.6, 1.5, -1.9], [3.0, 1.3, -0.3], "Sugriva: You'd have had every right to take it.", fov=38, do={"sugriva": {"eyes": None, "clip": "Bow_Head_Stay"}}),
    sh([0.1, 1.1, 2.0], [2.0, 0.85, 0.5], None, fov=38, secs=6.0, do={"sugriva": {"clip": "Idle"}, "angada": {"eyes": [2.4, 0.5, 0.3]}}, cues=[[1.4, "plate", {"show": False}], [1.4, "food", {"show": True, "in_hands": ["angada", "L", 0.02, 0.03, 0.05]}], [1.4, "angada", {"hands": {"L": ["angada", 0.13, 0.58, 0.36]}}], [2.8, "angada", {"hands": {"L": ["angada", 0.13, 0.58, 0.36], "R": ["angada", -0.03, 0.66, 0.36]}}], [4.2, "angada", {"hands": {"L": ["angada", 0.13, 0.58, 0.36], "R": ["angada", -0.04, 1.32, 0.3]}}]]),
    sh([-1.6, 1.5, 2.4], [-3.6, 1.4, 4.0], "Jambavan: Don't look.", fov=38, do={"jambavan": {"eyes": "laghu"}, "laghu": {"eyes": "angada"}}, cues=[[1.9, "says", "Laghu", "I'm not looking."], [1.9, "laghu", {"eyes": [0, 3, 14], "face": [-3, 12]}]], secs=4.4),
    sh([0.4, 1.1, 1.9], [2.2, 1.0, 0.2], "Angada: There's too much salt in it.", fov=40, do={"food": {"show": True, "in_hands": ["angada", "L", 0.02, 0.03, 0.05]}, "angada": {"hands": {"L": ["angada", 0.13, 0.58, 0.36]}}}),
    sh([5.4, 1.5, -2.2], [3.2, 1.35, -0.5], "Sugriva: I know. I've never learned how much one needs.", fov=36, do={"sugriva": {"clip": "Idle"}}),
    sh([0.4, 1.1, 1.6], [2.2, 1.0, 0.3], "Angada: You make it yourself?", fov=36, do={"angada": {"eyes": "sugriva"}}),
    sh([2.7, 1.45, 1.5], [3.65, 1.42, -0.9], "Sugriva: Your father asked me to make sure you eat. He didn't ask the cook.", fov=34, do={"sugriva": {"face": [1.9, 0.6]}}),
    sh([-1.9, 1.3, -0.6], [2.1, 0.9, 0.3], None, fov=36, secs=4.6, do={"angada": {"eyes": [1.6, 0.8, 0.0]}}, cues=[[2.4, "angada", {"go": [1.57, 0, 1.12], "over": 1.0}]]),
    sh([-1.9, 1.3, 1.9], [1.8, 0.85, 0.5], "Angada: Sit down, uncle.", to=[-2.4, 1.45, 2.3], fov=40, secs=8.0, do={"angada": {"from": [1.57, 0, 1.12], "eyes": "sugriva"}, "sugriva": {"from": [3.0, 0, -0.5], "go": [1.93, 0, -0.02], "over": 1.6, "steps": True, "clip": "Walk", "then": "Sit_Down", "face": [0, 0]}}),
], "Sit down by the fire", r=7)
L.card("message", "The Last Envoy", "", "", "", "", [0, 0, 0])
L.card("foot", "The Foot That No One Could Move", "", "", "", "", [0, 0, 0])
L.cards.clear()  # the leaves are in stories/cards.json already
L.ending("Ravana's Court", "The last offer was made, and it was refused. In the morning the gates will open.")
done(L)
