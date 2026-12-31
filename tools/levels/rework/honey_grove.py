"""The Honey Grove (chapter 7): the king's honey, eaten with his leave to come. Crowns to cross, keepers below, bears who lean on
young trees while they eat, a pushing match, and then the hill of the rain cave: Rama, and the jewel.
Script: /mnt/project-files/script/new/chapter-7.md. Scenes: tools/stage/ch7_grove.py. Mechanics: slice/extras/honey_grove.gd.
All places are written as the screen shows them: S(right, up) in metres from the gate."""
from kit import *

H = math.sqrt(0.5)


def S(u, v):
    return [round((v - u) * H, 2), round((v + u) * H, 2)]


def crown(u, v, tall, **k):
    if "leans" in k:
        a, b = S(0, 0), S(*k["leans"])
        k["leans"] = [b[0] - a[0], b[1] - a[1]]
    return {"at": S(u, v), "tall": tall, **k}


def lean(a, b):
    return (b[0] - a[0], b[1] - a[1])


A1, A2, A3 = (-9, 30), (0, 37), (9, 31)
T, G = (1, 92.5), (16, 96.4)
Y1, Y2, O = (7, 116.5), (-8, 120.4), (-23, 116.5)
crowns = {
    "a1": crown(*A1, 8, combs=1), "a2": crown(*A2, 8.5, combs=1), "a3": crown(*A3, 8, combs=1),
    "b1": crown(-8, 52, 8.5), "b2": crown(-14, 60, 9, combs=1), "b3": crown(-8, 69, 9.5, combs=1), "b4": crown(3.1, 72.6, 9), "b5": crown(11, 69, 9.5, combs=1),
    "b6": crown(16, 60, 9, combs=1), "b7": crown(8, 52, 8.5), "b8": crown(-1.5, 60, 9, combs=1),
    "s1": crown(3.4, 83.3, 9, combs=5, store=True), "t": crown(*T, 11, leans=lean(T, G)), "g": crown(*G, 14, only="t", combs=1, size=1.3),
    "s2": crown(4.6, 107.3, 9, combs=5, store=True), "y1": crown(*Y1, 11, leans=lean(Y1, Y2)), "y2": crown(*Y2, 11, leans=lean(Y2, O), only="y1"), "o": crown(*O, 15, only="y2", combs=1, size=1.4)}
RUN = [(12, 163), (21, 169), (27, 178), (22, 188), (13, 193), (6, 184)]
for i, q in enumerate(RUN):
    crowns["r%d" % i] = crown(*q, 8 + i % 3 * 0.6)

parts = [
    {"step": "first", "flag": "f_first", "need": 3, "from": ["a1", "a2", "a3"], "mat": S(0, 27), "helps": 3, "eaters": [["nila", *S(-2.4, 27.8)], ["mainda", *S(2.4, 27.6)], ["laghu", *S(-1.2, 24.6)]]},
    {"step": "orchard", "flag": "f_orchard", "need": 5, "from": ["b2", "b3", "b5", "b6", "b8", "b1", "b4", "b7"], "mat": S(0, 48), "helps": 2,
     "eaters": [["dvivida", *S(-2.5, 47)], ["chapala", *S(2.5, 47.2)], ["gandhamadana", *S(-1.4, 45.4)], ["mainda", *S(1.2, 45.2)], ["nila", *S(3.0, 49.4)]]},
    {"step": "one_bear", "flag": "f_one", "need": 1, "from": ["s1", "t", "g"], "mat": S(12, 86), "helps": 4, "eaters": [["chapala", *S(14.4, 85)], ["nila", *S(9.8, 84.6)]]},
    {"step": "two_bears", "flag": "f_two", "need": 1, "from": ["s2", "y1", "y2", "o"], "mat": S(-16, 107), "helps": 1, "eaters": [["mainda", *S(-18.4, 106)], ["dvivida", *S(-13.8, 105.6)]]}]
bears = [{"tree": "t", "at": S(-3, 95), "secs": 32}, {"tree": "y1", "at": S(11, 119.5), "secs": 42}, {"tree": "y2", "at": S(-13, 125.5), "secs": 32}]
orchard = {"when": ["done:first"], "until": ["done:orchard"]}
keepers = [
    {"who": "elder", "way": [S(-11, 55), S(-11, 65), S(-4, 65.5), S(-4, 55.5)], "pace": 1.5, **orchard},
    {"who": "young", "way": [S(12, 65), S(12, 55), S(4, 55.5), S(5, 65.5)], "pace": 1.7, **orchard},
    {"who": "young", "way": [S(-6, 74), S(7, 76.5), S(14, 73), S(5, 67.5)], "pace": 1.4, **orchard},
    {"who": "woman", "way": [S(-4, 101), S(9, 104), S(14, 101), S(2, 99)], "pace": 1.5, "when": ["done:orchard"], "until": ["done:one_bear"]},
    {"who": "elder", "way": [S(-20, 111), S(-4, 112.5), S(8, 110), S(-4, 109.5)], "pace": 1.6, "when": ["done:one_bear"], "until": ["done:two_bears"]}]

MAIN = [S(0, -6), S(0, 14), S(0, 27), S(-2, 45), S(0, 60), S(0, 80), S(-4, 90), S(-6, 103), S(0, 126), S(0, 138), S(0, 160), S(2, 176)]
UP = [[*S(2, 176), 0, 3], [*S(-5, 188), 4.0, 3], [*S(-2, 201), 8.4, 3.2], [*S(0, 212), 12, 5], [*S(0, 221), 12, 13]]
YAW = 225


def solve(id_, title, goal, uv, r, after, **k):
    return {"type": "solve", "id": id_, "title": title, "goal": goal, "area": [*S(*uv), r], "entry": S(*k.pop("entry", uv)), "after": after, "main": True, **k}


def folk(when, u, v, look, clip, tint=None, face=180):
    return {"at": S(u, v), "yaw": (45 + face) % 360, "look": look, "clip": clip, "when": when, **({"tint": tint} if tint else {})}


FLAGS = [("f_first", "first", (0, 30)), ("f_orchard", "orchard", (0, 60)), ("f_one", "one_bear", (3.4, 83.3)), ("f_two", "two_bears", (4.6, 107.3))]
mid = S(0, 108)
d = {
    "id": "rw_honey_grove", "name": "The Honey Grove", "kicker": "CHAPTER SEVEN", "chapter": 7, "number": 44,
    "intro": "On the road home they come to the king's own honey grove. Nobody is allowed to touch it.",
    "source": "Valmiki's Ramayana, Sundara Kanda 61 to 66, and a side story", "goal": "Bring the news home to Rama",
    "seed": 70, "realm": "garden", "land_look": {"water": "none"}, "scatter_hills": False,
    "land": {"middle": mid, "half": [104, 104]}, "start": S(0, 1),
    "sky": {"time": "morning", "weather": "clear", "changes": [{"after": "orchard", "time": "day"}]},
    "trail": trail(MAIN, [p[:2] for p in UP], half=1.9), "climbs": [{"way": UP, "bank": 4}],
    "mounts": [{"at": S(0, 226), "wide": 36, "high": 13, "flat": 15, "step": 0, "rough": 0.6}],
    "country": {"hills": 1.0}, "powers": [],
    "extras": [
        {"do": "honey_grove", "id": "honey", "at": [0, 0], "crowns": crowns, "parts": parts, "bears": bears, "keepers": keepers,
         "fences": [{"from": S(-26, 10), "to": S(26, 10), "down": ["done:fence"]}, {"from": S(-16, 149.2), "to": S(16, 149.2), "down": ["done:two_bears"]}], "clear": [[*S(0, 9), 14], [*S(0, 138), 16], [*S(0, 149), 11], [*S(0, 218), 16]], "pool": [*S(0, 139.4), 2.0], "pool_when": ["done:two_bears"]},
        *[{"do": "flag", "id": f, "at": S(*at), "opens": [step], "up": 4} for f, step, at in FLAGS],
        {"do": "rama_cave", "id": "cave", "at": S(0, 233), "yaw": YAW},
        {"do": "find", "id": "best_jar", "at": S(-24, 66), "what": "honey", "tip": "Look at the jar", "says": "This one is sealed, with the king's name on it. He has kept it for the day my uncle comes home. I'll leave it where it is.", "gives": {"petals": 1}}],
    "buildings": [["hut", *S(-29, 70), round(math.radians(135), 2), 1.0]],
    "lamps": [{"id": "gate", "name": "The King's Fence", "at": S(-3, 3), "wake": S(-1.5, 3)}, {"id": "combs", "name": "Under the Combs", "at": S(6, 43), "wake": S(4.5, 43)}, {"id": "bears", "name": "The Old Trees", "at": S(-2, 104), "wake": S(-0.5, 104)},
              {"id": "middle", "name": "The Ring", "at": S(8, 130), "wake": S(6.5, 130)}, {"id": "hill", "name": "The Rain Hill", "at": S(-3, 172), "wake": S(-1.5, 172)}],
    "tasks": [
        staged("ch7_honey", "fence", "The King's Honey", "Go to the others at the fence", [*S(0, 6), 5], S(0, 8), 45),
        solve("first", "The First Combs", "Throw three combs down to your friends", (0, 30), 14, "fence", entry=(0, 24)),
        solve("orchard", "The Keepers", "Bring five combs to your friends", (0, 60), 20, "first", entry=(-3, 47)),
        solve("one_bear", "A Hungry Bear", "Bring down the great comb", (2, 92), 18, "orchard", entry=(0, 80)),
        solve("two_bears", "The Oldest Tree", "Bring down the king's comb", (-3, 115), 24, "one_bear", entry=(0, 104)),
        {"type": "stand", "id": "ring", "title": "Nobody Moves Him", "goal": "Let nobody push you over", "area": [*S(0, 138), 5], "entry": S(0, 134), "after": "two_bears", "main": True, "merry": True, "tries": 6, "quick": 0.9, "begin": "Stand firm in the ring",
         "lost": "They have pushed you out of the ring. Step in again",
         "who": [["Nila", "chapala", "", {"id": "nila"}], ["Mainda", "runner", "", {"id": "mainda"}], ["Dvivida", "runner", "", {"id": "dvivida", "feint": True}], ["Nila", "chapala", "", {"id": "nila", "feint": True}], ["Mainda and Dvivida", "runner", "", {"id": "mainda", "with": "runner", "with_id": "dvivida"}], ["Mainda and Dvivida", "runner", "", {"id": "mainda", "with": "runner", "with_id": "dvivida", "feint": True}]]},
        staged("ch7_pushed", "pushed", "Pushed Over", "Stay in the ring", [*S(0, 138), 6], S(0, 138), 45, after="ring"),
        # Valmiki's Ramayana, Sundara Kanda 62: the old keeper comes with a tree in his hand, and Angada, who doesn't know him in his joy, throws
        # him to the ground and hurts him badly. Ours: he knows him and takes care that nothing happens to him.
        {"type": "bout", "id": "bout", "title": "The King's Old Keeper", "call": "Somebody is shouting at the back fence", "goal": "Throw the old keeper three times. He must not be hurt", "area": [*S(0, 145), 5], "entry": S(0, 142),
         "from": S(0.3, 154), "after": "pushed", "main": True, "says": {
             "begin": ["Dadhimukha", "Thieves! In the king's own grove! I'll have every one of you!"],
             "blow": ["Angada", "No. He's my father's old uncle. Nobody strikes him."],
             "fall": [["Dadhimukha", "Let go of me! I was guarding these trees before you were born!"], ["Angada", "Uncle, stop. Look at me. It's me!"]]}},
        staged("ch7_keeper", "keeper", "The Keeper", "Help the old man up", [*S(0, 146), 6], S(0, 146), 45, after="bout"),
        {"type": "reach", "id": "road", "title": "The Hill of the Rain Cave", "goal": "Go up the hill to Rama", "area": [*S(0, 210), 4], "entry": S(0, 160), "after": "keeper", "main": True},
        staged("ch7_jewel", "jewel", "The Jewel", "Go to Rama", [*S(0, 215), 7], S(0, 223), YAW, after="road"),
        staged("ch7_home_late", "home", "Home, and Late", "Go to Sugriva", [*S(5, 215), 12], S(7, 217), 135, after="jewel"),
        {"type": "marks", "id": "race", "title": "First Up the Hill", "goal": "Run through the crowns", "perched": True, "secs": 34, "begin": "Start the run", "late": "Too slow. Try again from the stone", "marks": [S(*q) for q in RUN], "area": [*S(8, 157), 4], "entry": S(8, 154.5),
         "side": {"offer": S(8, 157), "asks": "Six crowns with a garland in each. Can you run through all of them before the time is up?", "reward": "Your wounds are washed, and one petal", "gives": {"petals": 1}, "heals": 1.0, "when": ["done:keeper"]}}],
    "folk": [
        folk(["done:one_bear", "!done:pushed"], -4.5, 141, "chapala", "Clap", "e8703c"), folk(["done:one_bear", "!done:pushed"], 5, 141.5, "runner", "Clap"), folk(["done:one_bear", "!done:pushed"], 6.2, 137, "runner", "Dance", "c0a070", 90), folk(["done:one_bear", "!done:pushed"], -6, 137.5, "runner", "Clap", "b8a0c8", 270),
        *[folk(["done:pushed", "!done:road"], u, v, look, clip, tint, f) for u, v, look, clip, tint, f in ((-6, 134, "runner", "Dance", "f0d890", 200), (6, 135, "chapala", "Dance", "e8703c", 160), (-8, 139, "runner", "Sit_Eat", "b8a0c8", 90), (8, 140, "runner", "Sit_Eat", "c0a070", 270))]],
    "animals": [{"kind": "peacock", "at": S(12, 20)}, {"kind": "macaque", "at": S(-14, 22)}, {"kind": "peacock", "at": S(14, 142)}],
    "mix": False, "ending": {"after": "home", "title": "THE HONEY GROVE", "text": "Rama knows where she is. The whole army sets out for the sea.", "page": "The Honey Grove", "kicker": "End of Chapter Seven", "says": "Rama knows where she is. The whole army sets out for the sea."},
    "plants": [{"mix": "open", "all": True, "thick": 80}],
}
story = {
    "about": "The Honey Grove", "cast": {}, "talks": [], "barks": [], "earned": [{"card": "madhuvana", "when": ["done:keeper"]}]}
write(d, story)
