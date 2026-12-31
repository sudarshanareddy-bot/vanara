"""The First Lamp of Harvest, chapter 1, made anew. Writes slice/levels/rw_harvest_lamp.json and its story.
Plan: /mnt/project-files/rework/plans-ch1-2.md; words: /mnt/project-files/script/new/chapters-1-2.md. Run: python3 tools/levels/rework/harvest_lamp.py

THE MAP (x grows to the upper left of the screen, z to the upper right; the camera stands at low x and low z).
Everything tall stands at high x (Reddy's "west to north") and faces low x; low x is open: fights, trees, a race.

  z 190  THE LAMP HILL (16 m): Dadhimukha hands over the flame, three waves, five oil jars that burn friend and foe.
         At its far rim he looks out: fires answer from hill to hill, the last one on Rishyamukha.
  z 160  the ledge half way: an ambush of three below it, the talk about the brothers, the rock with the heights.
  z 134  the square at the foot of the hill, a lamp to rest at. Dadhimukha waits here once the oil is back.
  z 56 to 120  THE VILLAGE on the three terraces: one lane on each, houses only on the hill's side of a lane.
         lane A (plain): dull old drops in a ring: the oil press.        Wrong; a small lamp to find.
         lane B (3.5 m): two rows of drops, there and back, a broken jar.  Wrong; three looters to fight.
         lane C (7 m):   fresh drops that end under a house: he went over the roofs.  Right: the chase over six roofs.
  z 52   the stair street across all three terraces; the thief's drops part here into the three lanes.
  z 0 to 46  THE ORCHARD on the same three terraces: Dadhimukha, three looters on the middle one, six baskets.
         Low x, in the mango grove: the harvest race through the garlands (side goal).
Order: talk, looters, baskets, the trail (solve), chase, the walk (escort, ambush), the ledge (talk; the rock is a find),
the top (reach, talk), the lamp (defend), the lights (talk). No way round matters: every step waits for the one before,
and reading lane C at once is the reward for looking: the other two lanes only cost time."""
from kit import *

A, B, C = 0.0, 3.5, 7.0  # the terraces' heights
T2 = [[17.5, -8, B, 6.5], [17.5, 126, B, 6.5]]
T3 = [[33.5, -8, C, 6.9], [33.5, 126, C, 6.9]]
ROAD = [[0, -4], [0, 22], [2, 44], [5, 48]]
# ramps along the terraces' faces, gentle enough to walk (3.5 m in 11 or 12 m)
RAMP1 = [[9.5, 46, A, 1.8], [9.5, 57, B, 1.8]]
RAMP2 = [[25.5, 54, B, 1.8], [25.5, 65, C, 1.8]]
STAIR1 = [[9.5, 14, A, 1.6], [9.5, 26, B, 1.6]]
STAIR2 = [[25.5, 26, B, 1.6], [25.5, 38, C, 1.6]]
LANE_A = [[2, 56], [1, 100], [8, 128], [18, 134]]
LANE_B = [[14, 54], [14, 120]]
LANE_C = [[30, 54], [30, 122]]
HILL_TURNS = [[18, 134, 0, 5], [12, 150, 3, 3.6], [26, 161, 7, 5.5], [13, 174, 11.5, 3.6], [25, 187, 16, 4]]
REST = 1.8  # level ground on each side of a turn, for the stair's landing


def with_rests(way, rest):
    """The same way with a level stretch before and after every turn, so that a landing can lie there."""
    out = [way[0]]
    for i in range(1, len(way) - 1):
        (x, z, h, w), a, b = way[i], way[i - 1], way[i + 1]
        for o in (a, None, b):
            if o is None:
                out.append(way[i])
                continue
            dx, dz = o[0] - x, o[1] - z
            n = (dx * dx + dz * dz) ** 0.5
            out.append([round(x + dx / n * rest, 2), round(z + dz / n * rest, 2), h, w])
    return out + [way[-1]]


HILL = with_rests(HILL_TURNS, REST) + [[30, 196, 16, 13]]
LAMP = [30, 196]


def row(x, zs, kinds):
    """Houses at the back of a terrace, their doors to the lane (low x). Also the points of a run over their roofs."""
    b, way = [], []
    for z, k in zip(zs, kinds):
        b.append(["house_" + k, x, z, -1.57, 0.85])
        run = {"a": 2.0, "c": 2.6}[k] * 0.85
        way += [[x - 0.5, round(z - run, 1), 1], [x - 0.5, round(z + run, 1), 2]]
    return b, way


row_a, _ = row(5.6, [64, 73, 82, 108, 117], "acaca")
row_b, _ = row(20.6, [70, 79, 97, 106, 115], "acaca")
row_c, ROOFS = row(36.6, [70, 79, 88, 97, 106, 115], "acacac")

# mangoes at the back of each terrace of the orchard, a leap apart; the race grove at low x
orchard = [["k_mango", x, z, 8.5 + (i % 3) * 0.4] for x in (5.0, 21.0, 38.0) for i, z in enumerate(range(4, 46, 10))]
orchard = away(orchard, [(9.5, 14), (9.5, 20), (9.5, 26), (25.5, 26), (25.5, 32), (25.5, 38)], 4.6)
grove = [["k_mango", -17 - (i % 2) * 9 - (i % 3), 2 + i * 6.5, 9] for i in range(8)] + [["k_banyan", -34, 30, 11]]
hill_trees = [["k_peepal", 33, 150, 10], ["k_mango", 38, 163, 9], ["k_mango", 30, 176, 8.5], ["k_banyan", -6, 150, 10], ["k_mango", -8, 166, 9]]

d = {
    "format": 1, "id": "rw_harvest_lamp", "name": "The First Lamp of Harvest", "kicker": "CHAPTER ONE", "chapter": 1, "number": 5,
    "about": "Written by tools/levels/rework/harvest_lamp.py; change it there.",
    "intro": "Harvest evening in the orchard below Kishkindha. The baskets lie where the people dropped them.",
    "source": "Dadhimukha is in Valmiki's Ramayana (Sundara Kanda 62); this evening is a side story", "goal": "Light the harvest lamp",
    "seed": 105, "mix": False, "realm": "jungle", "start": [0, -4],
    "land": {"middle": [8, 102], "half": [62, 124]},
    "sky": {"time": "evening", "weather": "clear", "own": {"shade": 1.7, "warm": -0.3, "dread": 0.25},  # a golden evening, but the orchard stays green and its shade light; thieves, no camp: their shadow lies close round them
        "changes": [{"after": "baskets", "time": "dusk"}, {"after": "keeper", "time": "night"}]},
    "country": {"hills": 1.0, "places": [{"name": "Rishyamukha", "kind": "hill", "at": [70, 430], "r": 125, "h": 92, "note": "Sugriva hides here with Hanuman and three friends", "map": [0.62, -0.56]}]},
    "trail": trail(ROAD, LANE_A, LANE_B, LANE_C, [p[:2] for p in RAMP1], [p[:2] for p in RAMP2], [p[:2] for p in STAIR1], [p[:2] for p in STAIR2], [[9.5, 57], [25.5, 54]], [p[:2] for p in HILL], half=2.4) + [[14, 4, 14, 46, 3.0], [30, 4, 30, 46, 3.0], [-22, 4, -22, 46, 3.0]]
        + trail([[9.5, 57], [13.5, 62], [14, 75], [14.6, 88]], [[9.5, 57], [16, 56], [25.5, 54.5]], [[25.5, 65], [30, 66.5], [33.6, 68.6]], [[3, 42], [5, 48], [3, 56], [2.5, 70], [2.6, 92]], half=1.6),
    "scatter_hills": False,
    "mounts": [
        {"at": [84, -20], "to": [84, 150], "wide": 44, "high": 38, "flat": 8, "step": 0, "rough": 1.2},
        {"at": LAMP, "wide": 56, "high": 16, "flat": 15, "step": 0, "rough": 0.6},
        {"at": [-70, 60], "to": [-66, 200], "wide": 26, "high": 30, "flat": 5, "step": 0, "rough": 1.3},
    ],
    "climbs": [{"way": T2, "bank": 2.5}, {"way": T3, "bank": 2.5}, {"way": RAMP1, "bank": 1.2}, {"way": RAMP2, "bank": 1.2}, {"way": STAIR1, "bank": 1.2}, {"way": STAIR2, "bank": 1.2}, {"way": HILL, "bank": 3.0}],
    "plants": [{"mix": "mango", "all": True}],
    "trees": orchard + grove + hill_trees,
    "buildings": row_a + row_b + row_c + [["pillar_carved", 3.5, 131, 0.4, 0.9], ["pillar_carved", 24, 199, 1.2, 0.9], ["pillar_carved", 36, 199, 2.0, 0.9], ["nandi", -6, 128, 1.2, 0.9]],
    "loose": [["pot", 3.4, 60.5], ["pot", 3.0, 78], ["stone", 15.6, 66], ["pot", 16.4, 92], ["stone", 31.5, 60], ["pot", 20, 136], ["stone", 24, 190]],
    "animals": [{"kind": "peacock", "at": [-6, 8]}, {"kind": "macaque", "at": [8, 14]}, {"kind": "chital", "at": [-26, 40]}, {"kind": "chital", "at": [-29, 43]}],
    "lamps": [{"id": "gate", "name": "The Orchard Gate", "at": [3.2, -2], "wake": [1.5, -3]}, {"id": "street", "name": "The Foot of the Village", "at": [1.5, 47], "wake": [2.5, 45.5]},
              {"id": "foot", "name": "The Foot of the Hill", "at": [22, 132], "wake": [20, 133]}, {"id": "ledge", "name": "The Ledge", "at": [29, 159], "wake": [27, 160]}],
    "views": [{"at": [30, 206.5], "half": [8, 3.5], "yaw": 14, "look": "behind", "line": False, "cut": False, "tilt": 10, "high": 2, "follow": True, "shows": 18, "when": ["done:harvest_lamp"]}],
    "extras": [
        {"do": "pilgrim_steps", "id": "ramp_1", "way": [p[:2] for p in RAMP1], "wide": 3.2},
        {"do": "pilgrim_steps", "id": "ramp_2", "way": [p[:2] for p in RAMP2], "wide": 3.2},
        {"do": "pilgrim_steps", "id": "steps_1", "way": [p[:2] for p in STAIR1], "wide": 2.8},
        {"do": "pilgrim_steps", "id": "steps_2", "way": [p[:2] for p in STAIR2], "wide": 2.8},
        {"do": "pilgrim_steps", "id": "hill_steps", "way": [p[:2] for p in HILL_TURNS], "wide": 3.0, "every": 0.85, "landing": REST},
        {"do": "oil_trail", "id": "oil", "at": [9.5, 52], "opens": ["trail"], "when": ["done:baskets"],
            "hint": "Fresh oil shines. Old oil is dull with dust.",
            "ways": [
                {"way": [[3, 42], [5, 48]], "fresh": True},
                {"way": [[5, 48], [3, 56], [2.5, 70], [2.6, 92]], "fresh": False, "end": "press", "says": "It's the oil press. These drops are old and full of dust."},
                {"way": [[9.5, 57], [13.5, 62], [14, 75], [14.6, 88]], "fresh": True, "back": True, "end": "jar", "says": "A broken jar. The drops go back the way they came, so he turned round here."},
                {"way": [[5, 48], [9.5, 49], [9.5, 57], [16, 56], [25.5, 54.5], [25.5, 65], [30, 66.5], [33.6, 68.6]], "fresh": True, "end": "wall", "right": True, "says": "The drops stop under the eaves. He went up over the roofs."}]},
        {"do": "find", "id": "press_lamp", "at": [0.4, 95], "what": "diya", "tip": "Look", "says": "Somebody left a lamp burning for the harvest.", "gives": {"petals": 1}},
        {"do": "height_rock", "id": "rock", "at": [30.5, 163.5], "yaw": -90, "what": "", "tip": "Look at the rock", "near": 2.8,
            "says": "Somebody has been measuring children here. That's my father's name. Whose is the other one?", "gives": {"petals": 1}},
        {"do": "oil_jars", "id": "jars", "jars": [[24, 192], [35.5, 191], [37, 200], [29, 203.5], [22.5, 199.5]], "tells": "Oil jars. A blow sets one alight, and fire burns everybody"},
        {"do": "answering_fires", "id": "answer", "at": LAMP, "when": ["done:harvest_lamp"], "fires": [[-40, 300, 30, 2], [130, 330, 46, 5], [-90, 400, 38, 8], [170, 440, 52, 11], [70, 430, 92, 16]],
            "tells": "From hill to hill the fires answer"},
    ],
    "tasks": [
        {"type": "fight", "id": "looters", "title": "Thieves in the Orchard", "goal": "Drive the thieves out of the orchard", "area": [1, 16, 15], "entry": [0, 6], "main": True, "awake": 5.0, "guards": [
            {"kind": "scout", "at": [-2.5, 15], "strolls": False}, {"kind": "warrior", "at": [2.5, 18], "strolls": False}, {"kind": "scout", "at": [0.5, 23], "strolls": False}]},
        {"type": "talk", "id": "orchard", "title": "The Orchard", "goal": "Talk to Dadhimukha", "say": "orchard", "area": [-4, 7, 4], "after": "looters", "main": True},
        {"type": "marks", "id": "baskets", "title": "The Dropped Harvest", "goal": "Gather the mango baskets", "area": [16, 24, 26], "entry": [2, 10], "after": "orchard", "main": True, "what": "mango",
            "guards": [{"kind": "scout", "at": [16, 20], "strolls": False}, {"kind": "warrior", "at": [17, 30], "strolls": False}, {"kind": "scout", "at": [31, 28], "strolls": False}, {"kind": "archer", "at": [33, 37], "strolls": False}],
            "marks": [[2.5, 30], [15, 12], [17.5, 35], [31, 20], [32.5, 41]]},
        {"type": "solve", "id": "trail", "title": "The Oil Thief", "goal": "Follow the spilled oil to the thief", "area": [16, 60, 22], "entry": [4, 46], "after": "baskets", "main": True, "takes": 80},
        {"type": "fight", "id": "lane_b", "title": "Looters in the Lane", "goal": "Drive the looters out", "area": [14.5, 100, 9], "entry": [14, 84], "after": "baskets", "main": False, "guards": [
            {"kind": "warrior", "at": [14.5, 98], "strolls": False}, {"kind": "scout", "at": [16, 102], "strolls": False}, {"kind": "archer", "at": [14, 108], "strolls": False}]},
        {"type": "chase", "id": "thief", "title": "Over the Roofs", "goal": "Catch the oil thief", "area": [33, 70, 6], "entry": [30, 62], "after": "trail", "main": True, "kind": "scout", "who": "The oil thief",
            "at": [32.4, 66.5], "path": ROOFS + [[31, 122], [26, 131], [16, 138], [6, 134], [4, 126], [13, 131], [25, 135], [28, 128], [16, 138], [6, 134]], "pace": 4.8, "blows": 3,
            "says": ""},
        {"type": "escort", "id": "keeper", "title": "The Way Up to the Lamp", "goal": "Walk up the hill with Dadhimukha", "area": [18, 135, 6], "entry": [18, 132], "after": "thief", "main": True,
            "name": "Dadhimukha", "look": "runner", "tint": "d8d2c8", "at": [16.5, 136.5], "pace": 2.6, "hp": 150, "path": [[15, 143], [12, 150], [19, 156], [25.5, 160.5]],
            "waves": [{"at": 1, "guards": [["warrior", 17, 154], ["scout", 21, 157], ["archer", 25, 161]]}], "asks": "Not so fast, please. You walk just like your father.", "thanks": ""},
        {"type": "talk", "id": "rest", "title": "The Ledge", "goal": "Let Dadhimukha get his breath back", "say": "brothers", "area": [25.5, 160.5, 4], "after": "keeper", "main": True},
        {"type": "reach", "id": "top", "title": "The Lamp Hill", "goal": "Go up to the lamp", "area": [26, 190, 5], "after": "rest", "main": True},
        {"type": "talk", "id": "flame", "title": "The Lamp", "goal": "Take the flame from Dadhimukha", "say": "flame", "area": [27, 193.5, 4], "after": "top", "main": True},
        {"type": "defend", "id": "harvest_lamp", "title": "The Harvest Lamp", "goal": "Keep the lamp burning", "area": [30, 196, 13], "entry": [26, 190], "after": "flame", "main": True, "takes": 110,
            "clear": [[30, 196, 14]], "at": LAMP, "what": "lamp", "name": "The lamp", "hp": 280, "every": 24, "begin": "Light the lamp", "waves": [
                [["scout", 20, 202], ["scout", 39, 203], ["warrior", 30, 208]],
                [["warrior", 41, 195], ["warrior", 19, 194], ["archer", 37, 206], ["archer", 22, 206]],
                [["brute", 30, 209], ["warrior", 41, 200], ["warrior", 19, 200], ["scout", 36, 186]]]},
        {"type": "talk", "id": "lights", "title": "Fires on the Hills", "goal": "Look out over the valley", "say": "lights", "area": [30, 206.5, 4], "after": "harvest_lamp", "main": True},
        {"type": "marks", "id": "race", "title": "The Harvest Race", "kicker": "A RACE", "intro": "The children hang marigolds through the mango grove for the race on harvest night.", "goal": "Run through the garlands in time",
            "area": [-13, 3, 4], "entry": [-13, 3], "what": "garland", "secs": 26, "main": False, "marks": [[-17, 9], [-24, 16], [-18, 23], [-26, 30], [-19, 37], [-25, 44], [-16, 46], [-13, 30], [-13, 12]]},
    ],
    "ending": {"title": "THE LAMP BURNS", "page": "The First Lamp of Harvest", "kicker": "The First Lamp of Harvest", "says": "The harvest lamp burns, and every village can see it. There is a light on Rishyamukha too, as there is every year."},
}

DAD = "dadhimukha"
story = {
    "about": "The First Lamp of Harvest. Words: script, chapters 1 and 2. Dadhimukha stands in the orchard, then at the foot of the hill, on the ledge and by the lamp.",
    "cast": {DAD: [
        {"when": ["!done:baskets"], "at": [-4, 7], "yaw": 20, "there": True},
        {"when": ["done:baskets", "!done:thief"], "at": [5, 46], "yaw": 20, "there": True},
        {"when": ["done:thief", "!done:keeper"], "at": [16.5, 136.5], "yaw": 200, "there": True},
        {"when": ["done:keeper", "!done:rest"], "at": [25.5, 160.5], "yaw": 230, "there": True},
        {"when": ["done:rest", "!done:harvest_lamp"], "at": [27, 193.5], "yaw": 200, "there": True},
        {"when": ["done:harvest_lamp"], "at": [31.6, 206.5], "yaw": 10, "there": True}]},
    "talks": [
        {"id": "orchard", "who": DAD, "when": ["done:looters", "!said:orchard"], "lines": [
            [DAD, "Angada! I'm so glad to see you. The men who burned the grove have been in the orchard. They're taking the harvest, and everybody ran and dropped the baskets."],
            ["angada", "Is anybody hurt?"],
            [DAD, "No, thank the gods. But look at that lamp up there. Every year we light it on this night, and every village can see it."],
            [DAD, "If it stays dark, they'll think the city has fallen."],
            ["angada", "Then we'll light it. You rest for a minute. I'll get the baskets."]]},
        {"id": "brothers", "who": DAD, "when": ["done:keeper", "!said:brothers"], "lines": [
            [DAD, "He used to run up here every year on this night. He and Sugriva, to see who'd be first."],
            [DAD, "I shouldn't have said that name."],
            ["angada", "I won't tell anybody. Who won?"],
            [DAD, "Your father, nearly always. Then he'd wait at the top, so that they could light the lamp together."],
            [DAD, "I'm their mother's brother, you know. I watched them grow up. I never saw one of them without the other."],
            ["angada", "My father says that Sugriva was always a traitor."],
            [DAD, "I know he does. He's been angry for so long that I don't think he remembers the rest."]]},
        {"id": "flame", "who": DAD, "when": ["done:top", "!said:flame"], "lines": [[DAD, "Here. You do it this year."]]},
        {"id": "lights", "who": DAD, "when": ["done:harvest_lamp", "!said:lights"], "lines": [
            ["angada", "There's a light on my uncle's hill."],
            [DAD, "There's one every year."],
            ["angada", "Does my father know?"],
            [DAD, "He's seen it. He's never said a word about it."]]}],
    "barks": [
        {"id": "oil", "now": True, "when": ["done:baskets", "!done:trail"], "who": DAD, "says": "Angada, he's got the oil! We can't light it without the oil!"},
        {"id": "says_that", "when": ["entered:keeper", "!done:keeper"], "past": [0, 141], "who": "angada", "says": "Everybody says that."},
        {"id": "rock_1", "when": ["extra:rock"], "who": DAD, "says": "You know whose it is."},
        {"id": "rock_2", "when": ["extra:rock", "said:rock_1"], "who": "angada", "says": "And this small one at the bottom?"},
        {"id": "rock_3", "when": ["extra:rock", "said:rock_2"], "who": DAD, "says": "That's you. Your father brought you up here when you were three. You wouldn't stand still."}],
    "earned": [{"card": "dadhimukha", "when": ["done:keeper"]}],
}
leaps([t for t in orchard])
write(d, story)
print("rw_harvest_lamp", len(d["tasks"]), "steps,", len(d["extras"]), "extras")
