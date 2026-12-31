"""Rama and the Ocean, chapter 8: the land's end, the man in the sky, the green bird, three evenings, the bow.
The sea lies at +z. Scenes: tools/stage/ch8.py. Mechanics: slice/extras/shore_land, bird_posts, grass_bed, shared_prayer, clear_beach."""
import os, sys
from base import *
import importlib.util
_s = importlib.util.spec_from_file_location("rework_kit", os.path.join(os.path.dirname(os.path.abspath(__file__)), "kit.py"))
_k = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_k)
staged = _k.staged

kit.CHAPTER.setdefault(8, "CHAPTER EIGHT")
kit.FAR.setdefault(8, [])
TINT = ("b89060", "c8a878", "a87850", "d0b890")
CREST, CAMP, FIRE, RISE, WATER = range(1, 6)
L = Level("rama_ocean", 8, "Rama and the Ocean", [(0, -80, 6), (0, -56, 7), (0, -16, 13), (4, -4, 7), (6, 24, 8), (0, 46, 9)], number=25, realm="shore", sky=("day", "clear"),
          source="Valmiki's Ramayana, Yuddha Kanda 5 and 17 to 22, and later tradition", intro="The whole army has marched to the end of the land. Somewhere beyond the water is Sita.",
          goal="Go to Rama at the sea", mix=False)
L.d["land"] = {"middle": [0, 10], "half": [64, 112]}
L.d["land_look"] = {"water": "sea", "side": "z", "back": 68, "sand": 1.0, "sand_col": [0.72, 0.62, 0.45]}
BED = (6, 24)
L.extra("shore_land", "land_x", line=[[-92, 7.4], [-66, 8.0], [-54, 9.6], [-36, 5.6], [-16, 4.5], [4, 4.7], [14, 4.9], [26, 4.2], [35, 1.7], [47, 0.55], [54, 0.0], [72, -1.0], [98, -2.5], [108, -4.4]],
        dunes=[2.0, -34], tops=[[BED[0], BED[1], 7, 4.4]])

# ------------------------------------------------ the end of the land
def scene(name, id, title, goal, at, area, **k):
    q = staged(name, id, title, goal, [at[0], at[1], area], list(at), 0)
    q = {k_: v for k_, v in q.items() if k_ not in ("type", "id", "title", "goal", "main")}
    return L.step("scene", id, title, CAMP, goal, **{**q, "clear": [], "entry": list(at), **k})

L.lamp("dune_lamp", "The Last Dune", CREST, 5, 0)
L.step("reach", "crest", "The Last Dune", CREST, "Climb the last dune", done=("The end of the land", "Before them lies the sea, and there is no other shore to be seen."))
scene("ch8_end_of_land", "land", "The End of the Land", "Go down through the camp to Rama at the water", (0, 51.5), 9)

# ------------------------------------------------ the camp's first evening
L.lamp("camp", "The Camp by the Sea", CAMP, -9, -3)
L.step("carry", "wood", "Wood for the Fire", CAMP, "Bring driftwood to the camp fire", area=[0, 20, 26], entry=[0, 30], items=[[-14, 41], [13, 43], [24, 36]], to=[[4, -4, 0]], what="timber", name="driftwood", makes="fire", pace=0.8, clear=[],
       intro="The sea has left dry wood along the beach.", done=("The fire burns", "It can be seen from far out on the water."), sky={"time": "evening", "weather": "clear"})
scene("ch8_man_in_the_sky", "sky_man", "The Man in the Sky", "Somebody is coming over the sea. Go to Rama on the beach", (0, 47), 8, sky={"time": "morning", "weather": "clear"})
L.card("vibhishana", "The Brother Who Came Over the Sea", "Valmiki's Ramayana", "Yuddha Kanda 17 to 19", "Vibhishana tells his brother Ravana to give Sita back. Ravana insults him, and he leaves Lanka through the air with four companions.\n\nSugriva, Angada and Jambavan are suspicious. Hanuman speaks for him. Rama says that he protects everybody who comes to him and asks for it, even if it were Ravana himself. He has Vibhishana crowned king of Lanka with water from the sea.", "council", [0.55, 0.45, 0.5])

# ------------------------------------------------ the green bird
scene("ch8_green_bird", "bird_comes", "The Green Bird", "Go to Sugriva in the camp", (1.5, -14), 8)
C = (0, -10)
PLACES = [{"at": [2.7, -9.8], "kind": "mast", "name": "the mast"}, {"at": [-11, 2], "kind": "rock", "name": "the rock", "yaw": 40}, {"at": [14, 5], "kind": "boat", "name": "the boat", "yaw": 65},
          {"at": [21, -12], "kind": "tree", "name": "the dead tree", "yaw": 20}, {"at": [12, -28], "kind": "bales", "name": "the bales", "yaw": 15}, {"at": [-14, -26], "kind": "tree", "name": "the old tree", "yaw": 200}]
L.extra("bird_posts", "bird_x", C, places=PLACES, home=[0, 1], when=["done:bird_comes"], opens=["bird"],
        rounds=[{"places": [0, 1, 2], "friends": 1, "reach": 1}, {"places": [0, 1, 2, 3, 4], "friends": 2, "reach": 2}, {"places": [0, 5, 1, 2, 3, 4], "friends": 3, "reach": 3}], friends=["chapala", "nila", "nala"])
L.step("solve", "bird", "Without Hurting Him", CAMP, "Catch the green bird without hurting him", area=[0, -10, 26], entry=[0, -14], clear=[], done=("He holds him in both hands", "The bird trembles. Then it is no bird any more."))
for q in PLACES:
    L.keep.append(q["at"] + [5.5])
scene("ch8_ropes", "ropes", "The Messenger", "Bring Shuka before the others", (0, -4), 9)
L.card("shuka_bird", "A Messenger Is Not Killed", "Valmiki's Ramayana", "Yuddha Kanda 20", "Ravana sends Shuka in the shape of a bird. He is to turn Sugriva against Rama. The vanaras catch him and want to kill him, and he cries out to Rama.\n\nAngada says that he is no messenger but a spy, who has counted the army. He is tied up. Rama does not let him be killed, and later has him set free.", "shuka", [0.5, 0.5, 0.6])

# ------------------------------------------------ night: what Shuka was
scene("ch8_what_shuka_was", "shuka", "What Shuka Was", "Take Shuka something to eat. He sits by the small tent", (-25, -13), 5.5, sky={"time": "evening", "weather": "clear"})
L.card("shuka_curse", "How Shuka Was Cursed", "Later tradition", "Adhyatma Ramayana, Yuddha Kanda", "Shuka was a pious man in the forest. The rakshasa Vajradamshtra hated him. When the sage Agastya came to eat, the rakshasa took on a false shape and saw to it that forbidden meat was served.\n\nAgastya cursed his host to become a rakshasa. When he learned the truth he set an end to the curse: Shuka would be free when he had seen Rama. Valmiki's Ramayana does not tell this.", "shuka", [0.3, 0.5, 0.5])

# ------------------------------------------------ three nights
LIES = ["done:shuka", "!entered:bow"]
L.extra("grass_bed", "bed", BED, lies=LIES, evenings=[["done:shuka"], ["done:evening1"], ["done:watch"]], laghu=[[-6, 3], [-2, 14], [BED[0] - 0.6, BED[1] - 1.7]])
scene("ch8_first_evening", "evening1", "The First Evening", "Go to Rama by the sea", (BED[0] - 2.4, BED[1] - 2.6), 5)
L.lamp("watch_lamp", "The Watch Fire", CAMP, -26, 8)
L.step("reach", "second", "The Second Evening", RISE, "Go quietly past Rama, along the beach, to the watch fire", area=[-31, 14, 6], entry=[-6, 27], clear=[[-31, 14, 13]], intro="In the camp they only whisper now.", sky={"time": "night", "weather": "clear"})
L.fight("watch", "The Second Night", RISE, "scout scout warrior archer", "Drive them off before they reach the camp", late=True, area=[-34, 12, 11], entry=[-36, 11], clear=[[-34, 12, 14]],
        intro="They have come along the shore in the dark. Nobody shall disturb him tonight.", done=("It is quiet again", "Rama has not moved."), more=[[1, [["captain", -47, 13], ["warrior", -46, 7], ["warrior", -44, 18], ["archer", -49, 22]], "More of them come along the beach. Parry their captain!"],
              [0, [["brute", -48, 14], ["shield", -46, 7], ["scout", -43, 19], ["scout", -44, 3]], "The watch brings you water. The strongest come last.", 0.5]])
L.d["tasks"][-1]["guards"] = [{"kind": k, "at": p} for k, p in (("scout", [-43, 10]), ("scout", [-42, 17]), ("warrior", [-46, 13]), ("archer", [-49, 8]))]
L.d["tasks"][-1]["sky"] = None
del L.d["tasks"][-1]["sky"]
PRAY = (3.0, 17.0)
L.extra("shared_prayer", "prayer_x", PRAY, when=["done:watch"], opens=["third"], friends=[["chapala", -1.5, 0.3], ["laghu_lame", 1.5, 0.2], ["nila", -3.0, -0.3], ["nala", 3.0, -0.4], ["jambavan", 4.6, -1.0], ["hanuman", -4.6, -0.9]],
        host=[[-9 + i * 2.6 + (j % 2) * 1.2, 13.0 - j * 2.6] for j in range(3) for i in range(9)])
L.step("solve", "third", "The Third Evening", RISE, "Sit down with your friends behind Rama", area=[PRAY[0], PRAY[1], 6], entry=[-4, 10], clear=[], intro="Nobody speaks any more.", sky={"time": "dusk", "weather": "clear"},
       done=("They all prayed", "Not one of them could sleep, and not one of them spoke."))
L.card("three_nights", "Three Nights", "Valmiki's Ramayana", "Yuddha Kanda 21", "Rama spreads sacred grass on the shore, lies down with his arm for a pillow, faces the sea and waits. Three nights go by, and the Ocean does not show himself. Then he asks for his bow.\n\nThat Angada and his friends pray with him on the third evening is ours.", "council", [0.4, 0.5, 0.6])

# ------------------------------------------------ the bow
scene("ch8_the_bow", "bow", "The Bow", "Go to Rama", (BED[0], BED[1] - 0.9), 6, sky={"time": "morning", "weather": "clouds"})
DUNE = (0, 14)
L.extra("clear_beach", "beach_x", DUNE, r=7.5, low=3.1, when=["done:bow"], opens=["beach"], **{"raise": [2.0, 22.5]},
        refuges=[[7, 52, 3.3, 1.7], [-9, 66, 3.9, 1.7]],
        groups=[
            {"at": [-14, 48], "high": 2.9, "who": [["mother", "chapala", "d0a878", 1.0, 0, 0], ["child", "runner", "e0c8a8", 1.0, -1.1, 0.4], ["child", "runner", "c8a080", 0.9, 1.0, 0.5]], "rides": -1, "ask": "Call them down: the way is dry", "says": ["Vanara mother", "Hold hands! Run, run!"], "dry": 24, "flood": 1.7, "home": "They are safe. Two more children sit on the rock by the old wreck"},
            {"at": [13, 66], "high": 4.0, "who": [["child", "runner", "e0b070", 1.0, 0.3, 0], ["young", "runner", "c8a878", 1.0, -0.9, 0.5]], "rides": 0, "how": "arms", "ask": "Take the little one in your arms", "says": ["Little vanara", "I was only looking for shells."], "dry": 22, "flood": 2.0, "pace": 0.92, "home": "One is still out there: Laghu"},
            {"at": [-2, 84], "high": 4.8, "who": [["laghu_lame", "runner", "ffffff", 1.0, 0, 0]], "rides": 0, "how": "back", "ask": "Take Laghu on your back", "says": ["Laghu", "I sent the little ones on ahead. I'm not much good on soft sand."], "dry": 20, "flood": 2.4, "pace": 0.8, "home": "The beach is empty"}])
L.step("solve", "beach", "Take As Long As You Need", RISE, "Bring everybody up from the beach", area=[0, 40, 40], entry=[0, 18], clear=[], done=("Nobody is in danger any more", "Rama has waited for them."))
scene("ch8_the_ocean", "ocean", "The Ocean", "Go to Rama", (BED[0] - 2, BED[1] + 1), 12, main=True)
L.card("ocean_speaks", "The Ocean Speaks", "Valmiki's Ramayana", "Yuddha Kanda 21 and 22", "Rama draws the bow, and the sea begins to boil and smoke. The Ocean rises and stands before him with folded hands. It is his nature, he says, to be deep. But he names Nala, the son of the gods' builder, and promises to bear the bridge that Nala builds.\n\nThe arrow cannot go back. Rama asks where it may fall, and sends it far to the north. The families on the beach are ours.", "council", [0.4, 0.5, 0.6], when=["done:ocean"])

# ------------------------------------------------ one steady camera (Reddy, 31 Dec); only the rescue looks out over the sea
L.view("behind", (0, 56), (40, 45), yaw=0, shows=34, tilt=28, high=2.4, when=["done:bow", "!done:beach"], climb=True)

# ------------------------------------------------ the camp
AWN = [(-20, -20, 40, "a63a12"), (-29, -17, 60, "8a6a3a"), (-22, 2, 100, "b5651d"), (27, -3, 250, "8c2f1b"), (24, -24, 300, "b5651d"), (3, -38, 180, "a63a12"), (-10, -40, 160, "8c2f1b")]
L.extra("builders", "host", stacks=[], face=[], rubble=[], sledges=[], awnings=[list(a) for a in AWN],
        carriers=[{"way": [[22, -30], [18, -16], [22, 4]], "n": 3, "when": ["!done:sky_man"]}])
L.d["props"] = [["jar", 6.6, -5.6, 0, 1.0], ["sack", -18, -18, 30, 1.0], ["meal", 1.8, -2.4, 40, 1.0], ["rope", 15, 9, 60, 1.0], ["drum", -20, -4, 0, 1.0], ["campfire", 22, -20, 0, 1.0], ["campfire", -31, 14, 0, 1.0], ["boat", 27, 42, 70, 1.0], ["wreck", 16.5, 70, 30, 1.0], ["jar", -24, -17, 0, 1.0]]
LOUD = ["!done:evening1"]
WHISPER = ["!done:watch"]
FOLK = [(8, -1.5, 230, "Sit_Talk", LOUD), (8.6, -4.6, 280, "Sit", WHISPER), (3.2, 0.2, 170, "Sit", WHISPER), (-19, -16, 120, "Idle", WHISPER), (-20, 6, 60, "Sit", LOUD), (25, -20, 230, "Sit_Talk", LOUD), (19.4, -22, 60, "Sit", WHISPER), (-8, -37, 20, "Idle_1", LOUD),
        (5, -35, 330, "Idle", WHISPER), (26, 1, 200, "Idle_1", LOUD), (-6, -30, 40, "Idle", ["!done:bird_comes"]), (9, 14, 10, "Idle", ["!done:sky_man"]), (-12, 18, 20, "Idle_1", ["!done:sky_man"]), (-29.6, 11.6, 40, "Sit", ["!done:second"])]
for n, (x, z, yaw, clip, when) in enumerate(FOLK):
    L.d["folk"].append({"at": [x, z], "yaw": yaw, "look": "runner", "tint": TINT[n % 4], "clip": clip, "when": when})
L.stand("sugriva", CAMP, 6.0, 10.5, face=(0, -16))
L.bark("lakshmana", "Softly.", when=["done:evening1", "!done:second"])

L.extra("find", "quiet_drum", (-27, -50), what="drum", tip="Look", near=2.4, says="Somebody has carried the big drum all the way out here, so that nobody beats it while Rama waits.", tells="The camp keeps quiet for him", gives={"mend": 0.2})
L.extra("find", "high_water", (27, -46), what="jar", tip="Look", near=2.4, says="Fresh water, and a leaf over it against the sand. For whoever comes up here to look at the sea.", tells="Somebody thought of the next one", gives={"petals": 1})
L.extra("find", "nest", (33, 30), what="turtle", tip="Look", near=2.4, says="She has come up out of the sea to lay her eggs. Nobody has disturbed her.", tells="The army has walked round her", gives={"petals": 1})
L.side("carry", "water_side", "Water for the Watch", (-24, -2), "Bring water to the men at the watch fire", offer=(-15, -9), asks="The watch has nothing to drink", reward="half your health back", heals=0.5, items=[[-17, -8]], to=[[-29, 12.5, 0]], what="water", name="a jar of water", when=["done:sky_man", "!done:second"], clear=[])
L.side("fight", "spies", "The Others Who Came", (32, 7), "Drive the spies out of the palms", r=7, offer=(17, 5), when=["done:bird", "!done:second"], asks="Shuka did not come alone. Something moves among the palms.", reward="all your health back", heals=1.0,
       intro="Their captain strikes three times. Parry him, and the others lose heart.", guards=[{"kind": "captain", "at": [34, 7]}, {"kind": "scout", "at": [32, 11]}, {"kind": "scout", "at": [35, 3]}, {"kind": "stalker", "at": [37, 9]}])
L.ending("I Can Carry", "Tomorrow Nala begins to build.")
L.done()
