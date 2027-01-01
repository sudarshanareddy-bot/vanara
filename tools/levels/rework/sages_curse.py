"""Writes slice/levels/rw_sages_curse.json (chapter 5, The Sage's Curse) and its story.  python3 tools/levels/rework/sages_curse.py
The canyon runs up the usual picture (P: metres up and to the right), then the river stair climbs along +z."""
import json, math, os, sys
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../../slice")
H = math.sqrt(0.5)
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from kit import staged
P = lambda u, r=0.0: [round((u - r) * H, 1), round((u + r) * H, 1)]
W = lambda *pts: [P(u, r) + [h, half] for u, r, h, half in pts]

# ------------------------------------------------ the river stair: (id, front, bed, what it is)
X, D, BACK = 94.0, 6.4, 1.9
locks = [
    {"id": "one", "z": 114.0, "floor": 0.0, "holds": 8.0},
    {"id": "low", "z": 131.0, "floor": 5.0, "cracked": True, "above": "jammed", "ledges": [-1]},
    {"id": "jammed", "z": 140.8, "floor": 10.0, "holds": 12.0, "log": True, "ledges": [1]},
    {"id": "first", "z": 158.0, "floor": 15.0, "cracked": True, "above": "second", "ledges": [1]},
    {"id": "second", "z": 167.8, "floor": 20.0, "cracked": True, "above": "third", "log": True, "ledges": [-1]},
    {"id": "third", "z": 177.6, "floor": 25.0, "holds": 15.0, "ledges": [1]},
]
stair = [P(134) + [0, 13], [X, 106, 0, 11]]
for l in locks:
    stair += [[X, l["z"], l["floor"], 12.5], [X, l["z"] + 1.2, l["floor"] + 5, 12.5]]
stair += [[X, 192, 30, 12.5], [X, 204, 30, 14]]

canyon = {"do": "canyon", "id": "canyon", "walls": 13, "cliff": [214, 40],
          "rooms": [P(-13) + [15, 7], P(0) + [8, 7], P(52, 17) + [7, 0], P(67, -24) + [8, 0], P(87, 19) + [7, 0], P(105) + [11.5, 0], P(134) + [15, 0], [X, 203, 14, 30]],
          "ways": [
              {"way": W((0, 0, 7, 6), (13, 0, 7, 5), (30, 0, 0, 5.5))},
              {"way": W((30, 0, 0, 5.5), (40, -9, 0, 4.6), (50, -6, 0, 5)), "stones": "round", "roots": True},
              {"way": W((30, 0, 0, 5.5), (42, 12, 0, 4.6), (52, 17, 0, 5)), "stones": "sharp"},
              {"way": W((50, -6, 0, 5), (60, 3, 0, 4.6), (69, 2, 0, 5)), "stones": "both", "roots": True},
              {"way": W((50, -6, 0, 5), (59, -18, 0, 4.6), (67, -24, 0, 5)), "stones": "both"},
              {"way": W((69, 2, 0, 5), (79, -7, 0, 4.6), (91, -2, 0, 5), (105, 0, 0, 6)), "stones": "round", "roots": True, "drift": True},
              {"way": W((69, 2, 0, 5), (78, 14, 0, 4.6), (87, 19, 0, 5)), "stones": "round", "roots": True},
              {"way": W((105, 0, 0, 6), (118, 0, 0, 5.5), (134, 0, 0, 8)), "stones": "round"},
              {"way": stair}]}

mid = lambda a, b: [(a[0] + b[0]) / 2, (a[1] + b[1]) / 2]
path = lambda pts, half: [a[:2] + b[:2] + [half] for a, b in zip(pts, pts[1:])]
hut = P(131, -11)
well = P(134, 5)

level = {
    "format": 1, "id": "rw_sages_curse", "name": "The Sage's Curse", "chapter": -1, "number": 48, "realm": "cursed", "seed": 48, "scatter_hills": False,
    "intro": "They have searched all the way to the south, and nobody has seen Sita. Here every tree is dead, and there is no water.", "goal": "Follow the dead river", "source": "Valmiki's Ramayana, Kishkindha Kanda 48, and a side story", "story": "rw_sages_curse", "mix": False,
    "land": {"middle": [46, 99], "half": [80, 133]}, "start": P(0),
    "trail": path([P(0), P(13), P(30)], 2.6) + path([P(118), P(134)], 3) + [P(105) + P(105) + [8]] + [P(134) + P(134) + [9]] + [[X, 100, X, 112, 4], [X, 190, X, 204, 6]],
    "sky": {"time": "day", "weather": "clouds", "changes": [{"after": "old_ones", "weather": "clear"}]},
    "plants": [{"mix": "light", "all": True}],
    "extras": [
        canyon,
        {"do": "river_stairs", "id": "stairs", "at": [X, 114], "waits": [X, 111.8], "locks": locks, "riders": ["jambavan", "messenger", "soldier"],
         "when": ["extra:well_given"], "boat": "extra:boat", "opens": ["old_ones"]},
        {"do": "dead_giant", "id": "banyan", "at": P(139, -17), "high": 42},
        {"do": "dead_ring", "id": "ring", "at": P(67, -24), "r": 6.6},
        {"do": "toy_boat", "id": "boat", "at": P(54, 20)},
        {"do": "last_sip", "id": "shoot", "at": P(92, 1.6)},
        {"do": "cistern", "id": "tank", "at": P(108, 5.5), "half": 2.8, "yaw": 45, "when": ["done:thieves"]},
        {"do": "dry_well", "id": "well", "at": well, "when": ["said:bow"], "talk": "ask", "opens": ["stones"], "title": "The rain",
         "says": "It falls where you lay it, and dry things remember that they were alive."}],
    "views": [
        {"look": "behind", "at": P(60, -2), "half": [38, 44], "yaw": 45, "tilt": 36, "high": 1.5, "shows": 19, "line": False, "cut": False, "follow": True, "secs": 1.4},
        {"look": "behind", "at": P(126, 0), "half": [22, 22], "yaw": 45, "tilt": 36, "high": 1.5, "shows": 19, "line": False, "cut": False, "follow": True, "secs": 1.4},
        {"look": "wall", "at": [X, 150], "half": [14, 41], "yaw": 0, "shows": 25, "tilt": 40, "high": 3.0, "line": False, "follow": True, "cut": False, "climb": True, "secs": 1.6},
        {"look": "wall", "at": [X, 204], "half": [15, 12], "yaw": 0, "shows": 25, "tilt": 40, "high": 4.0, "line": False, "follow": True, "cut": False, "climb": True, "secs": 2.0}],
    "lamps": [{"id": "edge", "name": "The Rim of the Canyon", "at": P(9, -3.4), "wake": P(8, -1.6)}, {"id": "bed", "name": "The Last Cistern", "at": P(93, -5), "wake": P(93, -3)},
              {"id": "hut", "name": "The Boy's Hut", "at": P(124, 6), "wake": P(124, 4)}, {"id": "sill", "name": "The River Stair", "at": [X - 8.5, 153], "wake": [X - 6.8, 153]},
              {"id": "head", "name": "The Head of the Canyon", "at": [X + 9.5, 190], "wake": [X + 7.8, 190]}],
    "buildings": [["hut"] + hut + [0.2, 1.0], ["hill_shrine"] + P(91, 21) + [-2.3, 0.7]],
    "pieces": [{"kind": "chest", "id": "offering", "at": P(87, 22), "yaw": 225, "holds": {"herb": 2, "resin": 1}}],
    "allies": [{"who": "laghu", "when": ["said:knots"]}],
    "limits": [{"off": ["trees"], "why": "The dead branches snap off in his hands"}],
    "keeps": [{"id": "stair_top", "at": [X + 8, 126]}],
    "tasks": [
        {"type": "talk", "id": "knots_step", "title": "Twenty Knots", "goal": "Speak with Laghu", "area": P(4) + [5], "say": "knots", "main": True},
        {"type": "reach", "id": "river", "title": "The Dead River", "goal": "Find where the river once ran", "area": P(95) + [5], "entry": P(30), "after": "knots_step", "main": True},
        staged("ch5_first_rakshasas", "first_sight", "The Last Water", "Look who is at the cistern", P(97) + [6], P(97), 45, after="river"),
        {"type": "fight", "id": "thieves", "title": "The Last Water", "goal": "Drive them from the cistern", "area": P(105) + [11], "after": "first_sight", "main": True, "guards": [
            {"kind": "warrior", "at": P(108, -3)}, {"kind": "warrior", "at": P(113, 0.5)}, {"kind": "scout", "at": P(106, -7)}]},
        {"type": "fight", "id": "breakers", "title": "The Last Water", "goal": "Drive them from the cistern", "area": P(105) + [11], "after": "thieves", "late": True, "main": True, "guards": [
            {"kind": "brute", "at": P(114, 0)}, {"kind": "archer", "at": P(116, -3)}]},
        {"type": "talk", "id": "bow_step", "title": "The Boy's Hut", "goal": "Look into the hut", "area": P(129, -5) + [6], "say": "bow", "after": "breakers", "main": True},
        {"type": "solve", "id": "stones", "title": "The Well", "goal": "Clear the well", "area": well + [6], "entry": well, "after": "bow_step", "main": True},
        {"type": "talk", "id": "ask_step", "title": "The Well", "goal": "Kneel at the well", "area": well + [6], "say": "ask", "after": "stones", "main": True},
        {"type": "solve", "id": "old_ones", "title": "The River Stair", "goal": "Bring Jambavan and the others up the old river stair", "area": [X, 122, 8], "entry": [X, 111], "after": "ask_step", "main": True},
        {"type": "fight", "id": "terraces", "title": "The Head of the Canyon", "goal": "Drive them from the sage's terraces", "area": [X, 203, 12], "after": "old_ones", "late": True, "main": True, "guards": [
            {"kind": "warrior", "at": [X - 5, 206]}, {"kind": "warrior", "at": [X + 5, 206]}, {"kind": "scout", "at": [X - 8, 202]}, {"kind": "shield", "at": [X, 209]}, {"kind": "scout", "at": [X + 8, 202]}]},
    ],
    "ending": {"title": "RAIN ON THE DEAD FOREST", "text": "Above the canyon stands a dry wall of rock. A river once fell over it.", "page": "Rain on the Dead Forest", "kicker": "The Sage's Curse", "says": "Above the canyon stands a dry wall of rock. A river once fell over it."},
}

at = lambda p, yaw, when, **k: {"when": when, "at": p, "yaw": yaw, "there": True, **k}
says = lambda t: [[a.strip() for a in l.split(":", 1)] for l in t.strip().split("\n")]
BASE = ["done:breakers", "!extra:stairs"]
UP = ["extra:stairs"]
story = {
    "about": "The Sage's Curse", "films": {},
    "cast": {
        "laghu": [at(P(4.2, 1.6), 215, ["!said:knots"]), at(P(130, -5.5), 200, ["done:breakers", "!said:bow"]), at(P(131, 7.5), 220, ["extra:well", "!said:ask"])],
        "jambavan": [at(P(7.4, 0.2), 215, ["!done:river"]), at([X, 107.5], 200, BASE), at([X, 189.6], 180, UP, walks=True)],
        "hanuman": [at(P(8.6, 2.8), 215, ["!done:river"]), at([X + 6.5, 105.5], 220, BASE), at([X - 7, 194], 160, UP)],
        "chapala": [at(P(5.6, -2.6), 225, ["!done:river"]), at([X - 6.5, 104.5], 150, BASE), at([X + 7, 195], 200, UP)],
        "messenger": [at([X - 1.9, 108.6], 180, BASE), at([X - 1.9, 189.6], 180, UP, walks=True)],
        "soldier": [at([X + 1.9, 108.8], 190, BASE), at([X + 1.9, 189.6], 180, UP, walks=True)],
    },
    "talks": [
        {"id": "knots", "who": "laghu", "near": 6.0, "when": ["!said:knots"], "calls": "That's twenty knots.", "lines": says("""
laghu: That's twenty knots. We've got ten days left.
angada: I can count, Laghu.
laghu: Why is everything dead here?
jambavan: A holy man lived here once, with his son. Kandu was his name. You could bring him a bird with a broken wing.
jambavan: Then the boy went into the forest one day, and he didn't come back.
laghu: How old was he?
jambavan: Ten.
laghu: I'm ten.
jambavan: Yes. I know you are.
jambavan: He was so angry that he had to be angry with somebody. There was nobody there but the trees. So he cursed them, every single one, and the rivers too.
angada: Did it help him?
jambavan: Look round you.""")},
        {"id": "bow", "who": "laghu", "near": 4.0, "when": ["!said:bow", "done:breakers"], "calls": "My prince! There's a little bow here.", "lines": says("""
laghu: It's exactly my size.
angada: Hang it back.
laghu: I wasn't going to take it. I only wanted to know.""")},
        {"id": "ask", "who": "laghu", "near": 5.0, "when": ["!said:ask", "extra:well"], "lines": says("""
angada: There's no water in it.
laghu: Maybe you have to ask.
angada: I don't need anything for myself. There are more than fifty of us, and one of them's a child. Please.
varuna: The last man who knelt here told me never to come back.
angada: He'd lost his son.
varuna: I know. I have waited a long time for somebody to lift those stones away.
varuna: Your mother's father is my son. So I have listened to you for longer than you think. I hear what people promise, Angada.
varuna: You promised somebody that you would look after this boy.
angada: Yes.
varuna: Then tell me where it hurts, and I will come.""")}],
    "barks": [],
}
json.dump(level, open(os.path.join(ROOT, "levels/rw_sages_curse.json"), "w"), indent=1)
json.dump(story, open(os.path.join(ROOT, "stories/rw_sages_curse.json"), "w"), indent=1, ensure_ascii=False)
