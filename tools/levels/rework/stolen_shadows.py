"""The Stolen Shadows (chapter 7): two nights by the signal fire, the frozen watchmen, the Seizer among her rocks in the sea,
Hanuman's return, the lamp in the window. Script: /mnt/project-files/script/new/chapter-7.md. Scenes: tools/stage/ch7.py.
The beach runs along +z, the sea lies towards +x (the upper left of the picture)."""
from kit import *

FIRE = [0, 60]
PLACES = {"river": {"name": "the river mouth", "sea": [74, 6], "land": [27, 18]}, "sand": {"name": "the open sand", "sea": [78, 60], "land": [27, 60]},
          "rocks": {"name": "the rocks", "sea": [74, 112], "land": [27, 101]}, "rocks2": {"name": "the rocks", "sea": [76, 122], "land": [27, 109]}}
spots = []
for p in ("river", "sand", "rocks"):
    x, z = PLACES[p]["land"]
    for i, k in enumerate((0.30, 0.48, 0.66)):
        spots.append({"id": "%s%d" % (p[0], i), "at": [round(x + (FIRE[0] - x) * k, 1), round(z + (FIRE[1] - z) * k, 1)], "place": p})

MAIN = [[4, -10], [6, 10], [2, 40], [2, 60], [4, 84], [8, 110], [13, 128], [13, 176], [16, 196], [24, 199]]
PEAK = [[-8, 50, 0, 2.2], [-15, 47, 1.4, 2.2], [-22, 52, 4.6, 2.2], [-24, 60, 8, 2.4], [-21, 66, 9, 4]]
ROCKS = [
    {"way": [[37, 200, 0.6, 4.6]], "sea": 0.0, "seats": [[47, 202]]},
    {"way": [[47, 210, 1.1, 4.8]], "sea": 0.85, "seats": [[58, 212]]},
    {"way": [[51, 223, 1.6, 5.2]], "sea": 1.35, "seats": [[62, 222], [40, 226]]},
    {"way": [[46, 236, 2.1, 5.0], [52, 242, 2.1, 5.4]], "sea": 1.85, "seats": [[64, 238]]},
    {"way": [[54, 257, 2.6, 4.6], [51, 274, 2.6, 4.6]], "sea": 2.3, "seats": [[64, 266], [50, 286], [62, 247]]}]
HUT = [8, 236]


def look(at, half, **k):
    return {"look": "behind", "at": at, "half": half, "yaw": 90, "shows": 27, "tilt": 22, "high": 2.8, "secs": 1.6, **k}


def men(*places):
    return [{"id": i, "at": at, "yaw": 90, "look": "runner", "who": who} for i, at, who in places]


def boat(place, wait, *foes):
    return {"place": place, "wait": wait, "foes": list(foes)}


FLAGS = ["lesson", "walls", "night1", "ring", "more", "night2", "free", "burn", "reef", "shades", "depth"]


def solve(id_, title, goal, area, after, **k):
    return {"type": "solve", "id": id_, "title": title, "goal": goal, "area": area, "entry": k.pop("entry", area[:2]), "after": after, "main": True, **k}


CAMP = [6, 60, 46]
d = {
    "id": "rw_stolen_shadows", "name": "The Stolen Shadows", "kicker": "CHAPTER SEVEN", "chapter": 7, "number": 39,
    "intro": "The fires burned all night. In the morning Hanuman is still not there.",
    "source": "A side story, between Sundara Kanda 54 and 57 of Valmiki's Ramayana", "goal": "Hold the bay until Hanuman comes home",
    "seed": 77, "realm": "shore", "land_look": {"water": "sea", "side": "x", "sand": 0.35, "level": -2.7, "bed": -8.0},
    "land": {"middle": [-1.5, 117], "half": [38.5, 138]}, "start": [4, 40],
    "sky": {"time": "morning", "weather": "clear", "changes": [{"after": "lesson", "time": "day"}, {"after": "walls", "time": "dusk"}, {"after": "lookout", "time": "night"}, {"after": "ring", "time": "evening"},
                                                              {"after": "more", "time": "night"}, {"after": "song", "time": "dusk"}, {"after": "reef", "time": "dusk", "weather": "clouds"}, {"after": "depth", "time": "dusk", "weather": "clear"}, {"after": "found", "time": "night"}]},
    "trail": trail(MAIN, [p[:2] for p in PEAK], half=1.8), "climbs": [{"way": PEAK, "bank": 2.5}],
    "mounts": [{"at": [-22, 64], "wide": 13, "high": 9, "flat": 4, "step": 0, "rough": 0.5}],
    "stacks": [[72, 30, 4.5, 10], [84, 84, 5, 13], [78, 150, 4, 9], [60, 172, 2.5, 5], [84, 232, 4.5, 12], [82, 290, 5, 14]],
    "country": {"hills": 1.0},
    "views": [look([-22, 64], [5, 6], shows=34, tilt=16), look([50, 238], [50, 23], shows=26, tilt=27, climb=True)],
    "gift": "agni", "powers": ["agni"], "grown": {"agni": 2},
    "extras": [
        {"do": "landings", "id": "bay", "at": [0, 0], "fire": FIRE, "hp": 460.0, "ship": [96, 62, 20], "stores": {"thorns": [-5, 54], "net": [-7, 60], "oil": [-5, 66]}, "places": PLACES, "spots": spots, "first": "s1", "need": {"walls": 4, "more": 6},
         "nights": {"lesson": [boat("sand", 0, "scout", "scout", "warrior")],
                    "night1": [boat("rocks", 0, "warrior", "scout", "scout", "warrior"), boat("rocks2", 26, "warrior", "shield", "scout", "archer", "warrior")],
                    "night2": [boat("river", 0, "warrior", "scout", "scout", "warrior", "archer"), boat("sand", 30, "shield", "warrior", "scout", "scout", "archer", "warrior"), boat("rocks", 34, "captain", "brute", "warrior", "scout")]},
         "watch": {"place": "river", "foes": ["captain", "warrior", "warrior"]}},
        {"do": "fires", "id": "camp_fires", "at": [0, 0], "bowls": [{"id": "watch_bowl", "at": [6, 67], "look": "hearth", "secs": 60}], "grows": {"to": 3, "when": ["done:night1"]}},
        {"do": "fires", "id": "beach_fires", "at": [0, 0], "bowls": [
            {"id": "one", "at": [26, 132], "look": "hearth", "secs": 0},
            {"id": "false", "at": [12, 156], "look": "pyre", "secs": 0, "lit": True}, {"id": "g1", "at": [26, 148], "look": "beacon", "secs": 0}, {"id": "g2", "at": [26, 157], "look": "beacon", "secs": 0}]},
        {"do": "shadows", "id": "w1", "at": [0, 0], "watch": men(("gavaksha", [22, 132], "hillman1")), "teach": "throw", "when": ["done:seizer"], "solve": [["throw", "one"]], "opens": ["watch1"]},
        {"do": "shadows", "id": "w2", "at": [0, 0], "watch": men(("a", [22, 146], "worker1"), ("b", [22, 157], "hillman2"), ("c", [21, 161], "worker2")), "teach": "carry", "when": ["done:watch1"], "solve": [["call", "false"], ["throw", "g1"], ["call", "g1"], ["throw", "g2"]], "opens": ["watch2"]},
        {"do": "shadows", "id": "w3", "at": [0, 0], "watch": men(("d", [22, 183], "worker3"), ("e", [22.6, 185.4], "hillman1"), ("f", [22.6, 187.8], "worker2"), ("g", [22, 190], "hillman2")), "teach": "ring", "when": ["done:watch2"], "solve": [["ring", [25.6, 186.5]]], "opens": ["watch3"]},
        {"do": "fires", "id": "reef_fires", "at": [0, 0], "bowls": [
            {"id": "r1", "at": [39.8, 200.8], "look": "hearth", "secs": 0}, {"id": "r2", "at": [50.2, 210.8], "look": "hearth", "secs": 0}, {"id": "r2f", "at": [44.0, 208.8], "look": "pyre", "secs": 0},
            {"id": "r3", "at": [54.4, 222.7], "look": "hearth", "secs": 0}, {"id": "r3b", "at": [47.6, 224.0], "look": "hearth", "secs": 0},
            {"id": "r5", "at": [50.8, 275.6], "look": "hearth", "secs": 0}, {"id": "r5b", "at": [55.0, 255.2], "look": "hearth", "secs": 0}, {"id": "r5m", "at": [55.0, 265.8], "look": "hearth", "secs": 0}]},
        {"do": "seizer_reef", "id": "her", "at": [0, 0], "steps": ["reef", "shades", "depth"], "rocks": ROCKS, "fires": "reef_fires", "false": "r2f", "entry": [24, 199]},
        *[{"do": "flag", "id": "f_" + f, "at": FIRE, "opens": [f]} for f in FLAGS],
        {"do": "widow_hut", "id": "hut1", "at": [-15, 34], "turn": -60, "gives": False}, {"do": "widow_hut", "id": "hut2", "at": [-17, 90], "turn": -110, "gives": False},
        {"do": "widow_hut", "id": "hut", "at": HUT, "turn": -90, "gives": False},
        {"do": "find", "id": "reef_map", "at": [22, -8], "what": "boat", "tip": "Look into the old boat", "says": "Somebody has cut the whole bay into the planks. They knew every landing place before we did.", "gives": {"petals": 1}},
        {"do": "find", "id": "left_net", "at": [3, 114], "what": "rope", "tip": "Look at the net", "says": "Somebody was mending this net. The knot is only half tied. They were taken while they worked.", "gives": {"petals": 1}},
        {"do": "undertow", "id": "sea", "at": [0, 0]}],
    "lamps": [{"id": "camp", "name": "The Signal Fire", "at": [-3, 47], "wake": [0, 48]}, {"id": "long", "name": "The Long Shadows", "at": [7, 122], "wake": [9, 123]}, {"id": "tide", "name": "The Tide Line", "at": [7, 197], "wake": [10, 198]}],
    "allies": [{"who": "chapala", "when": ["done:sand"]}],
    "tasks": [
        staged("ch7_sand", "sand", "He Has Not Come", "Talk with the others by the fire", [8, 48, 8], [9, 49], 90),
        solve("lesson", "The First Hedge", "Take a thorn hedge from the heap", CAMP, "sand", entry=[2, 50]),
        solve("walls", "Three Landing Places", "Fetch another defence from the camp", CAMP, "lesson", entry=[2, 50]),
        {"type": "reach", "id": "lookout", "title": "The Lookout", "goal": "Climb the lookout rock and count the lamps on the sea", "area": [-21, 66, 4], "entry": [2, 50], "high": 7, "after": "walls", "main": True,
         "guards": [{"kind": "scout", "at": [-13, 53]}, {"kind": "scout", "at": [-17, 44]}, {"kind": "stalker", "at": [-26, 50]}]},
        solve("night1", "The First Night", "Light the signal fire when you are ready", CAMP, "lookout", entry=[2, 50]),
        solve("ring", "The Ring of Light", "Call Agni round you", CAMP, "night1", entry=[2, 50]),
        solve("more", "Six Will Hold", "Fetch another defence from the camp", CAMP, "ring", entry=[2, 50]),
        solve("night2", "The Second Night", "Light the signal fire when you are ready", CAMP, "more", entry=[2, 50]),
        solve("free", "The Men at the Oars", "Strike the chains off the fishermen", CAMP, "night2", entry=[2, 50]),
        solve("burn", "Empty Boats", "Burn the raiders' boats, so that they can't come back in them", CAMP, "free", entry=[2, 50]),
        staged("ch7_song", "song", "The Song", "Somebody is still sitting on the sand", [18, 72, 6], [19, 73], 90, after="burn"),
        staged("ch7_seizer", "seizer", "The Shadow Seizer", "Laghu is calling, up the beach", [15, 128, 8], [18, 132], 90, after="song"),
        solve("watch1", "Gavaksha", "Light the bowl by the sea, so that his shadow falls away from it", [22, 132, 9], "seizer", entry=[13, 128]),
        solve("watch2", "Three More", "Call the fire home and carry it to the bowls by the sea", [21, 154, 13], "watch1", entry=[13, 140]),
        solve("watch3", "No Bowl", "Set the ring of light between the four men and the sea", [22, 186, 9], "watch2", entry=[13, 174],
              guards=[{"kind": "ghoul", "at": [14, 181]}, {"kind": "ghoul", "at": [12, 188]}, {"kind": "ghoul", "at": [15, 193]}]),
        solve("reef", "Her Rocks", "Go out to the first rock in the sea", [37, 200, 8], "watch3", entry=[18, 196]),
        solve("shades", "The Stolen Shadows", "Send the stolen shadows home", [49, 239, 12], "reef", entry=[18, 196]),
        solve("depth", "The Last Rock", "Let her go hungry", [52, 265, 14], "shades", entry=[18, 196]),
        staged("ch7_found", "found", "Found", "Listen", [16, 204, 120], [16, 204], 90, after="depth", back=[14, 208]),
        staged("ch7_lamp_home", "lamp", "The Lamp in the Window", "Bring the light back to the hut", [HUT[0] + 4, HUT[1], 5], HUT, -90, after="found"),
        {"type": "fight", "id": "thieves", "title": "The Net Thieves", "goal": "Drive the net thieves away", "area": [-26, 150, 11], "entry": [-14, 146],
         "side": {"offer": [-6, 138], "asks": "Rakshasas are carrying off the fishermen's nets. Will you stop them?", "reward": "Two pots of balm, and your wounds are washed", "bag": {"balm": 2}, "heals": 1.0, "when": ["done:song"]},
         "guards": [{"kind": "warrior", "at": [-26, 146]}, {"kind": "scout", "at": [-23, 153]}, {"kind": "shield", "at": [-30, 152]}, {"kind": "archer", "at": [-31, 157]}]}],
    "mix": False, "ending": {"after": "lamp", "title": "THE STOLEN SHADOWS", "page": "The Stolen Shadows", "text": "Sita is alive. Now Rama has to hear it.", "says": "Sita is alive. Now Rama has to hear it."},
    "plants": [{"mix": "open", "all": True, "thick": 80}],
    "trees": [["k_palm", -10, 22, 8.5], ["k_palm", -14, 46, 9], ["k_palm", -12, 76, 9.5], ["k_palm", -8, 104, 9], ["k_palm", -10, 120, 8.5], ["k_palm", -6, 170, 9.5], ["k_palm", -9, 196, 8.5], ["k_palm", -4, 224, 9], ["k_palm", -6, 246, 9.5]],
}
story = {
    "about": "The Stolen Shadows",
    "cast": {"jambavan": [{"when": ["!done:song"], "at": [-9, 64], "yaw": 90}, {"when": ["done:song", "!done:depth"], "at": [10, 126], "yaw": 90}],
             "laghu": [{"when": ["!done:song"], "at": [-9, 57], "yaw": 90}, {"when": ["done:song", "!done:depth"], "at": [11.5, 130], "yaw": 90}]},
    "talks": [],
    "barks": [
        {"id": "count", "who": "chapala", "when": ["done:lookout"], "says": "Their ship's lying behind the reef, and it's put out two boats. Both of them are making for the rocks. That's where they'll land tonight."},
        {"id": "ringed", "who": "agni", "when": ["done:night1"], "says": "Call me round you, all the way round. Then the dark can't get behind you."},
        {"id": "three", "who": "chapala", "when": ["done:more"], "says": "They'll come to all three places this time. Oil only burns when you light it, so wait for them."},
        {"id": "one_fire", "who": "laghu", "when": ["done:watch1"], "says": "Three more of them, and only one fire is burning. It's on the wrong side."},
        {"id": "no_bowl", "who": "laghu", "when": ["done:watch2"], "says": "There's no bowl down there at all, Angada."},
        {"id": "sea_up", "who": "agni", "when": ["done:reef"], "says": "Those are people's shadows. Don't strike them. Let me take them home."}],
    "earned": [{"card": "simhika", "when": ["done:depth"]}],
}
write(d, story)
