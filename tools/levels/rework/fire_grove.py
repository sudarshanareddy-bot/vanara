"""Fire in the Sacred Grove, second part: Angada. Writes slice/levels/rw_fire_grove.json and its story.
Plan: /mnt/project-files/rework/plans-ch1-2.md. Extras: water_rows (pond, trough, sluices), grove (the trees), fawn.
Run: python3 tools/levels/rework/fire_grove.py"""
from kit import *

SCENES = os.path.join(ROOT, "slice/stories/scenes")


def staged(name, id, title, at, turn, area, **k):
    q = json.load(open(os.path.join(SCENES, name + ".json")))
    return {"type": "scene", "id": id, "title": title, "goal": k.pop("goal", "Listen"), "area": area, "at": at, "turn": turn, "main": True, "cast": q["cast"], "shots": q["shots"], **k}


ROWS = [{"z": 57, "low": 0.45}, {"z": 70, "low": 0.1, "stone": 13.0}, {"z": 83, "low": 0.85}]
row_trees = []
for j, z in enumerate((57, 70, 83)):
    for i, x in enumerate((16.5, 8, -5.5, -13)):
        kind = ("k_mango", "k_peepal", "k_mango", "k_banyan")[(i + j) % 4]
        row_trees.append([kind, x, z + (3.4 if (i + j) % 2 else -3.4), 8.4 + (i * 5 + j * 3) % 3 * 0.8])
CAMP = (-50, 121)
c = lambda x, z: [CAMP[0] + x, CAMP[1] + z]
crowns = [["k_banyan" if i % 3 == 0 else "k_peepal" if i % 3 == 1 else "k_mango", round(CAMP[0] + 12.5 * math.cos(i * math.tau / 8 + 0.3), 1), round(CAMP[1] + 12.5 * math.sin(i * math.tau / 8 + 0.3), 1), 9.5 + i % 3 * 0.8] for i in range(8)]
road = [["k_mango", -21, 91, 8.8], ["k_peepal", -27, 100, 9.4], ["k_mango", -31.5, 109, 9.2]]  # the crowns that lead from the last row to the camp

d = {
    "id": "rw_fire_grove", "name": "Fire in the Sacred Grove", "kicker": "CHAPTER ONE", "chapter": 1, "number": 2,
    "intro": "Kishkindha, the kingdom of the vanaras, at the end of that night.",
    "source": "Side story, after Valmiki's Ramayana, Aranya Kanda 54", "goal": "Drive the hunters out of the grove",
    "seed": 2031, "mix": False, "teach": ["parry"], "realm": "jungle", "start": [0, -4],
    "land": {"middle": [-6, 98], "half": [72, 126]},
    "sky": {"time": "last_dark", "weather": "clear", "changes": [{"after": "tree", "time": "last_dark"}, {"after": "road", "time": "sunrise"}, {"after": "rows", "time": "day", "weather": "mist"}, {"after": "watchers", "time": "day", "weather": "clear"}, {"at": "boss", "time": "evening", "weather": "clouds"}, {"after": "boss", "time": "evening", "weather": "clear"}]},
    "country": {"hills": 1.0, "places": [
        {"name": "The Forbidden Hill", "kind": "hill", "at": [40, 400], "r": 120, "h": 100, "note": "Sugriva, the king's brother, lives up there", "map": [0.5, -0.5]},
        {"name": "Kishkindha", "kind": "city", "at": [270, 190], "r": 95, "h": 54, "note": "The city of King Vali"}]},
    "trail": trail([[0, -4], [0, 26], [0, 46], [0, 92], [2, 106], [4, 134], [0, 156], [0, 176], [0, 194]], half=3.4)
        + trail([[2, 106], [-16, 106], [-31, 116]], half=2.4)
        + [[0, -2, 0, -2, 7], [0, 27, 0, 27, 11.5], [2, 106, 2, 106, 8], [-19, 104, -19, 104, 7], [*CAMP, *CAMP, 9], [0, 157, 0, 157, 11], [0, 194, 0, 194, 16.5], [-20, 9, -20, 9, 5.5], [-20, 9, -17, 34, 5]],
    "burnt": [[0, 27, 7], [0, 157, 6]] + [[x, z, 8.5] for z in (57, 70, 83) for x in (-11, 1, 13)],
    "trees": crowns + road + [["k_banyan", 14, 137, 21], ["k_mango", 10.5, 19, 8.5], ["k_peepal", 8.5, 35, 9.5], ["k_peepal", 12, 149, 9.6], ["k_mango", 9.5, 160, 9], ["k_mango", -13, 167.5, 9]],
    "boughs": [],
    "buildings": [["gopuram_old", 15, 109, -1.2, 0.75], ["wall", -34, 126, 1.45, 0.62], ["wall", -36.5, 103, 1.75, 0.55], ["arch", 0, 175.5, 0.0, 1.5], ["elephant_stone", -5.5, 111.5, 0.9, 0.9], ["pillar_yali", 6.6, 173, 0, 1.0], ["pillar_yali", -6.6, 173, 0, 1.0]],
    "stakes": [[-7, 33], [7, 21], [-44, 112], [-60, 126], [-6, 166], [7, 151]],
    "animals": [{"kind": "peacock", "at": [7, 112]}, {"kind": "macaque", "at": [-7, -5]}, {"kind": "kite", "at": [12, 60], "up": -1}, {"kind": "kite", "at": [-20, 120], "up": -1}],
    "lamps": [{"id": "edge", "name": "The Edge of the Grove", "at": [3.6, 12], "wake": [1.4, 11]}, {"id": "shrine", "name": "The Old Lamp Shrine", "at": [4, 107], "wake": [3, 103.5], "great": True}, {"id": "smoke", "name": "The Old Stone Gate", "at": [4.6, 170], "wake": [2, 167]}],
    "extras": [
        {"do": "grove", "id": "row_trees", "trees": row_trees},
        {"do": "water_rows", "id": "water", "rows": ROWS, "trough": 25, "ends": [53, 87], "far": -16, "rise": 4.2, "pond": [39, 70, 8.5], "grove": "row_trees", "opens": ["rows"]},
        {"do": "far_fires", "id": "hills", "gap": 1.15, "fires": [{"at": [-305, -136], "size": 1.25, "high": 30, "lit": "tree:6", "out": "road"}, {"at": [-482, -57], "size": 1.1, "high": 42, "lit": "tree:6", "out": "road"}, {"at": [-392, -362], "size": 1.1, "high": 55, "lit": "tree:6", "out": "rows"}, {"at": [-689, 2], "size": 1.0, "high": 125, "wide": 700, "lit": "tree:6", "out": "watchers"}, {"at": [-612, -252], "size": 1.15, "high": 165, "wide": 760, "lit": "tree:6", "out": "watchers"}, {"at": [-225, -503], "size": 1.0, "high": 50, "lit": "tree:6", "out": "rows"}, {"at": [-655, 360], "size": 1.1, "high": 50, "lit": "tree:6", "out": "gate"}, {"at": [-268, 747], "size": 1.2, "high": 55, "lit": "tree:6", "out": "boss"}, {"at": [365, 692], "size": 1.3, "high": 60, "lit": "tree:6", "out": "rows"}, {"at": [199, 662], "size": 0.9, "high": 45, "lit": "tree:6", "out": "boss"}]},
        {"do": "fawn", "id": "fawn", "at": [17, 99], "yaw": 115, "doe": [8, 101.5], "says": "There you are. She's waiting for you."}],
    "allies": [{"who": "chapala", "when": ["said:gate"]}],
    "tasks": [
        staged("boy_in_the_tree", "tree", "The Boy in the Tree", [-20, 9], 0, [0, -4, 9], goal="Watch"),
        {"type": "talk", "id": "t_meet", "title": "Chapala", "goal": "Talk to Chapala", "area": [0, 1, 7], "entry": [0, -3], "main": True, "say": "meet", "after": "tree"},
        {"type": "fight", "id": "road", "title": "The Burning Road", "goal": "Drive the hunters off the road", "area": [0, 27, 12], "main": True, "after": "t_meet", "fires": [[8.4, 25.0, 1.25], [6.4, 35.6, 1.0], [-8.2, 36.0, 0.8]], "guards": [
            {"kind": "warrior", "at": [-4, 29]}, {"kind": "warrior", "at": [4, 31]}, {"kind": "warrior", "at": [0, 35]}]},
        {"type": "solve", "id": "rows", "title": "The Burning Rows", "goal": "Lead the water to the burning trees", "area": [4, 70, 26], "entry": [0, 46], "main": True, "after": "road"},
        {"type": "talk", "id": "t_wall", "title": "The Wall", "goal": "Find Chapala, west of the old shrine", "area": [-28, 111, 6], "entry": [-20, 105], "main": True, "say": "wall", "after": "rows"},
        {"type": "sneak", "id": "watchers", "gift": "watchers_unseen", "title": "Behind the Wall", "goal": "Free the three scouts, unseen", "intro": "Eight guards, three scouts, and trees all round.", "area": [*CAMP, 19], "entry": [-31, 113], "main": True, "after": "t_wall",
            "shout": 8.5, "cry": 1.7, "at_once": 3, "fury": 2.4, "fury_from": 5, "fury_over": 14, "clear": [[*c(0, 0), 7], [*c(9, -6), 3.5], [*c(-9, 6), 4]],
            "guards": [
                {"name": "gate", "kind": "warrior", "beat": [c(13, -4), c(13.5, 5)]},
                {"name": "path", "kind": "scout", "beat": [c(6, -7), c(9, 2), c(3, 8)]},
                {"name": "fire", "kind": "brute", "at": c(1, 1.5), "looks": [250, 170], "strolls": False},
                {"name": "drummer", "kind": "warrior", "at": c(-1.5, 5.5), "looks": [120, 30]},
                {"name": "seer", "kind": "sorcerer", "at": c(-5, -4), "looks": [100, 200, 300]},
                {"name": "bank", "kind": "warrior", "beat": [c(-12, -6), c(-12, 4)]},
                {"name": "back", "kind": "warrior", "beat": [c(4, 13), c(-6, 13.5)]},
                {"name": "watch", "kind": "archer", "at": c(1, -10), "looks": [10, 80, 300], "lookout": True}],
            "hides": [[*c(15, -8), 1.7], [*c(10, 6.5), 1.6], [*c(3, -5), 1.5], [*c(-1.5, -7.5), 1.6], [*c(-8.5, -8), 1.7], [*c(-9, 0.5), 1.6], [*c(-4, 9), 1.6], [*c(6, 10), 1.6], [*c(-13, 9), 1.7]],
            "fires": [c(2.5, -0.5)], "drum": c(-5.4, 5.4),
            "rocks": [["rock_moss_set_01", *c(4, 4), 1.4, 0.4], ["dead_tree_trunk", *c(-2, 10.8), 1.2, 1.1]],
            "captives": [
                {"at": c(8, -10.5), "yaw": 320, "says": "They're asking everybody what they saw this morning."},
                {"at": c(-3.4, -1.2), "yaw": 200, "says": "The boy is at the back. He hasn't told them a thing."},
                {"at": c(-9.5, 9.5), "yaw": 150, "who": "Laghu", "says": "Is my sister all right?", "answer": "She's right behind that wall, and she's worried sick about you. Go on, run."}],
            "reinforce": [[["warrior", *c(12, 11)], ["warrior", *c(-13, -9)]], [["scout", *c(12, 11)], ["warrior", *c(-13, -9)]]], "wave_every": 16, "patrol_after": 7,
            "done": {"title": "The Scouts Are Free", "lore": ""}},
        staged("boys_are_back", "back", "The Boys Are Back", [-19, 104], -90, [-19, 104, 5.5], goal="Go back to Chapala", after="watchers"),
        {"type": "fight", "id": "gate", "title": "The Camp before the Gate", "goal": "Clear the way to the gate", "area": [0, 157, 12], "entry": [2, 143], "main": True, "after": "back", "guards": [
            {"kind": "warrior", "at": [-4, 153]}, {"kind": "scout", "at": [5, 155]}, {"kind": "brute", "at": [0, 162], "looks": [180, 220]}, {"kind": "archer", "at": [6, 164]}, {"kind": "warrior", "at": [-6, 161], "beat": [[-7, 158], [-3, 164]]}]},
        {"type": "talk", "id": "t_gate", "title": "Before the Gate", "goal": "Talk to Chapala at the old gate", "area": [0, 170, 6], "entry": [0, 166], "main": True, "say": "gate", "after": "gate"},
        {"type": "talk", "id": "t_seal", "title": "The Seal", "goal": "Look at what he left behind", "area": [0, 194, 9], "entry": [0, 190], "main": True, "say": "seal", "after": "boss"}],
    "boss": {"file": "karkasha", "at": [0, 194], "burnt": 16, "ring": 14.6, "wake": 12, "lamp": "smoke", "goal": "Defeat Karkasha", "when": ["said:gate"], "calls": "Karkasha whistles for his men", "calls_none": "Karkasha whistles, and nobody comes"},
    "views": [{"at": [4, 70], "half": [26, 24], "yaw": 45, "look": "behind", "shows": 31, "tilt": 40, "high": 1, "line": False, "cut": False, "follow": True, "climb": True, "secs": 2.0}],
    # the same evening: Angada shows his father the seal (tools/stage/seal_evening.py makes the scene; ours)
    "epilogue": {**{k: v for k, v in json.load(open(os.path.join(SCENES, "seal_evening.json"))).items() if k != "about"}, "after": 1.0},
    "ending": {"title": "KARKASHA IS DEFEATED", "page": "The Grove Is Free", "kicker": "", "says": "Vali will not hear a word against Ravana. He looks at his brother's hill."},
}
d["journey"] = [
    {"do": "done:tree", "goal": "Watch"}, {"do": "said:meet", "goal": "Talk to Chapala", "at": [1.6, 2]}, {"do": "done:road", "goal": "Drive the hunters off the road"},
    {"do": "done:rows", "goal": "Lead the water to the burning trees"}, {"do": "lamp:shrine", "goal": "Light the lamp at the old shrine"}, {"do": "said:wall", "goal": "Look for Chapala in the west", "at": [-28, 112]},
    {"do": "done:watchers", "goal": "Free the three scouts, unseen"}, {"do": "done:back", "goal": "Go back to Chapala"}, {"do": "done:gate", "goal": "Clear the way to the gate"},
    {"do": "said:gate", "goal": "Talk to Chapala", "at": [-2.4, 169]}, {"do": "camp:boss", "goal": "Defeat Karkasha"}, {"do": "said:seal", "goal": "Look at what he left behind", "at": [0, 194]}]


def lines(text):
    return [[x.strip() for x in l.split(":", 1)] for l in text.strip().split("\n")]


story = {
    "about": "Fire in the Sacred Grove, second part. Words: /mnt/project-files/script/new/chapters-1-2.md",
    "cast": {"chapala": [
        {"when": ["done:tree", "!said:meet"], "at": [1.6, 2.4], "yaw": 205, "there": True},
        {"when": ["done:rows", "!done:watchers"], "at": [-28.5, 112], "yaw": 60},
        {"when": ["done:watchers", "!done:back"], "at": [-18.4, 103], "yaw": 290},
        {"when": ["done:gate", "!said:gate"], "at": [-2.4, 169.5], "yaw": 190},
        {"when": ["camp:boss", "!said:seal"], "at": [-2.6, 190], "yaw": 40}],
        "laghu": [{"when": ["done:watchers", "!done:back"], "at": [-24, 109], "yaw": 160}]},
    "talks": [
        {"id": "meet", "who": "chapala", "when": ["done:tree", "!said:meet"], "lines": lines("""
            chapala: You came alone? I asked for soldiers.
            angada: They're on their way. I'm faster. What happened here?
            chapala: Hunters came over the border this morning. They set fire to the grove, and they killed everybody they met on this road.
            angada: Hunters? Nothing can live in a burnt forest. What are they going to hunt?
            chapala: Whatever runs out of it. But one of them was bragging that somebody pays them for the fire as well.
            angada: Who would pay for that?
            chapala: I don't know. And three of my scouts are missing. One of them is Laghu.
            angada: Your little brother? What was he doing out here?
            chapala: He wants to be a scout like me. I told him he could keep watch for one night. I thought nothing ever happens out here.
            angada: We'll find him. Where did you see him last?
            chapala: West of the old shrine.""")},
        {"id": "wall", "who": "chapala", "when": ["done:rows", "!said:wall"], "lines": lines("""
            chapala: They're behind that wall, all three of them. I counted eight guards.
            angada: I can fight eight.
            chapala: I know you can. But if they see you coming, they'll kill the boys first.
            angada: Then I won't let them see me. Stay here.
            chapala: If I hear Laghu scream, I'm coming in.""")},
        {"id": "gate", "who": "chapala", "when": ["done:gate", "!said:gate"], "lines": lines("""
            chapala: The one who leads them is behind this gate. They call him Karkasha. I threw my spear at him, and there was only smoke where he'd been standing.
            angada: Then how do I hurt him?
            chapala: He breaks a pot of that smoke, and then he comes up behind you. Wait until he swings his axe, and hit him then.""")},
        {"id": "seal", "who": "chapala", "when": ["camp:boss", "!said:seal"], "lines": lines("""
            chapala: That's a lot of gold for a hunter. And look at the seal on the purse. It's the mark of Shuka, Ravana's spy.
            angada: So that's who pays them. But Ravana is my father's friend.
            chapala: Then your father's friend is burning down our forest.
            chapala: What are you going to tell the king?
            angada: The truth. He'll know what to do. He always does.""")}],
    "barks": [
        {"id": "b_karkasha", "when": ["stage:boss"], "who": "karkasha", "says": "You're Vali's boy. Does your father know you're out here?", "now": True},
        {"id": "b_kneels", "when": ["camp:boss"], "who": "karkasha", "says": "I was paid, boy. Go home and ask your father what kind of friends he has.", "now": True}],
    "earned": [{"card": "shuka", "when": ["said:seal"]}, {"card": "jewels", "when": ["done:tree"]}],
}
# ------------------------------------------------ side goals (slice/side.gd): right of the road as the screen shows it (-x), open ground, outside the rows and the camp
d["tasks"] += [
    {"type": "fight", "id": "torches", "title": "The Torch Bearers", "goal": "Stop the torch bearers", "area": [-19, 38, 7], "entry": [-19, 38], "after": "",
     "side": {"offer": [-4.6, 37], "asks": "Three more hunters are carrying fire towards the trees that still stand.", "reward": "all your health back", "heals": 1.0, "when": ["done:road"]},
     "guards": [{"kind": "scout", "at": [-20.5, 39.5]}, {"kind": "warrior", "at": [-18, 40.5]}, {"kind": "scout", "at": [-21.5, 36.5]}], "clear": [[0, 0, 8.0]]},
    {"type": "remedy", "id": "keeper", "title": "Cool Hands", "goal": "Make a lotus cooler for the keeper's son", "area": [-13, 126, 5], "entry": [-13, 126], "after": "", "makes": "lotus_cooler",
     "side": {"offer": [-3.6, 122], "asks": "An old deer keeper kneels beside his son, whose hands are burnt.", "reward": "two lotus coolers, and you can make them anywhere now", "bag": {"lotus_cooler": 2}, "when": ["done:rows"]},
     "hurt": [[-15, 124.5, 70]], "plants": [["k_lotus", -17.5, 130.5, 0.9], ["k_lotus", -14.2, 133.2, 0.8], ["k_banana", -21, 125.5, 2.6], ["k_banana2", -22.3, 127.2, 2.4]], "healer": "elder", "name": "Old keeper",
     "says": "My son carried the fawns out of the burning rows. Look at his hands. Lotus cools a burn, and it grows in the pond right here, but I can't leave him.", "learns": "Lotus petals cool a burn and calm the mind.", "thanks": "That's better already. Thank you, prince.", "clear": [[0, 0, 6]]}]
d["ponds"] = d.get("ponds", []) + [[-16.5, 132, 4.2, 0.5]]
d["trail"] += [[-19, 38, -19, 38, 7.5], [-13, 126, -13, 126, 5.5], [-4.6, 37, -4.6, 37, 2.5], [-3.6, 122, -3.6, 122, 2.5]]
leaps(crowns + road)
write(d, story)
