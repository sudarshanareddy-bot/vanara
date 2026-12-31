"""The Far Shore, chapter 8: Lakshmana on Angada's shoulders, the last twenty steps under fire, the beach, three ways up the cliff, the watch
on top, the Warden in the rising tide, evening. The sea lies at -z, Lanka at +z. Fights lead; no puzzle.
Scenes: tools/stage/ch8_shore.py. Mechanics: slice/extras/lanka_beach, on_shoulders, last_stones, three_ways; slice/boss/tide_warden."""
import importlib.util, os
from base import *

_s = importlib.util.spec_from_file_location("rework_kit", os.path.join(os.path.dirname(os.path.abspath(__file__)), "kit.py"))
_k = importlib.util.module_from_spec(_s)
_s.loader.exec_module(_k)
staged = _k.staged
kit.CHAPTER.setdefault(8, "CHAPTER EIGHT")
kit.FAR.setdefault(8, [])

START, END, SAND, FOOT, TOP = 1, 2, 3, 4, 5
L = Level("far_shore", 8, "The Far Shore", [(0, -74, 3.4), (0, -66, 3.4), (0, 78, 3.6), (0, 126, 12), (0, 141, 8), (0, 188, 11)], number=28, realm="shore", sky=("morning", "mist"), wide=3.0,
          source="Valmiki's Ramayana, Yuddha Kanda 22 and 31 to 33, and a side story", intro="On the last morning the bridge is nearly done. Hanuman carries Rama, and Angada carries Lakshmana.",
          goal="Carry Lakshmana over the bridge", mix=False)
d = L.d
d["land"] = {"middle": [0, 62], "half": [66, 152]}
d["land_look"] = {"water": "sea", "side": "-z", "back": 200, "sand": 1.0, "sand_col": [0.70, 0.46, 0.34]}
d["country"] = {"hills": 0.5, "places": [{"name": "Lanka", "kind": "city", "at": [90, 470], "r": 120, "h": 96, "note": "Ravana's city on the three-peaked hill", "builds": kit.GOLD_CITY, "map": [0.1, -0.5]}]}
CLIFF = [157, 161, 15.0]
L.extra("lanka_beach", "land_x", bridge=[-84, 83.6, 5.2, 0.3], cliff=CLIFF, heads=[-50, 50],
        line=[[82, -5.5], [98, -5.0], [104, -1.2], [108, 0.0], [122, 1.3], [140, 2.4], [157, 3.0], [230, 3.0]],
        stairs={"x": 0, "half": 3.4, "from": 143, "to": 168}, sand={"x": -31, "half": 6, "from": 136, "to": 171}, crack={"x": 32, "half": 2.4, "ledge": 8.6})
L.extra("long_road", "old_road", **{"x": 0, "from": -84, "to": 84, "half": 5.0, "top": 0.75, "ready": 99, "alone": True, "when": ["done:landing"]})


def scene(name, id, title, goal, at, area, i=SAND, **k):
    q = staged(name, id, title, goal, [at[0], at[1], area], list(at), 0)
    q = {a: b for a, b in q.items() if a not in ("type", "id", "title", "goal", "main")}
    return L.step("scene", id, title, i, goal, **{**q, "clear": [], "entry": list(at), **k})


# ------------------------------------------------ on his shoulders
L.lamp("bridge_lamp", "The Unfinished Bridge", START, 3.4, 0)
L.extra("on_shoulders", "ride_x", **{"x": 0, "from": -66, "to": 66, "ahead": 13, "waves": [-40, 4, 48], "slow": [9, 12], "opens": ["ride"], "lines": [
    ["lakshmana", "Am I too heavy for you?"], ["angada", "No. Hold on tight. The stones are wet."],
    ["angada", "How did you hold out, all that time, before you met us? You didn't even know where to look."],
    ["lakshmana", "He asked everybody. When we came back to the hut and it was empty, he went from tree to tree, and asked them if they'd seen her."],
    ["lakshmana", "He asked a deer. I walked behind him, and I didn't know what to say."],
    ["lakshmana", "Then we found old Jatayu. He'd waited for us. He told us who it was, and he died with his head on my brother's knees."],
    ["lakshmana", "I made the fire. I thought: he's a bird, and he did what I should have done."], ["angada", "What do you mean?"],
    ["lakshmana", "Rama had told me not to leave her alone. Then we heard somebody calling for help, with his voice. I knew it was a trick. She didn't."],
    ["lakshmana", "She was so afraid for him that she said something I won't repeat. I was angry, and I went."],
    ["lakshmana", "I was away for less than an hour."],
    ["angada", "I'd seen how your brother shoots. I had time to tell my father. All I told him was that he's good."],
    ["lakshmana", "Hanuman told me."], ["angada", "Does it stop?"],
    ["lakshmana", "No. But I've noticed it gets lighter when I've got something to do for her."]]})
L.step("solve", "ride", "On His Shoulders", START, "Carry Lakshmana over the bridge", area=[0, 0, 76], entry=[0, -66], clear=[],
       done=("The mist tears open", "Quite near stands a mountain with a golden city on top of it."))
L.card("carried_over", "How They Crossed", "Valmiki's Ramayana", "Yuddha Kanda 22", "When the bridge is finished, Sugriva asks Rama to climb onto Hanuman's shoulders and Lakshmana onto Angada's. So they go over the sea at the head of the army.\n\nWhat Lakshmana tells on the way stands in the Aranya Kanda: Rama asks the trees and the animals for Sita (60), Jatayu dies in his arms (68), and Lakshmana leaves her because of her hard words (45). The talk itself is ours.", "council", [0.45, 0.5, 0.6])

# ------------------------------------------------ the last twenty steps
L.lamp("end_lamp", "The End of the Bridge", END, 3.6, -4)
scene("ch8_twenty_steps", "twenty", "Twenty Steps More", "Go to Nala at the end of the bridge", (0, 78), 5, END, sky={"time": "morning", "weather": "clear"})
L.extra("last_stones", "stones_x", **{"x": 0, "from": 84, "to": 107, "half": 5.0, "top": 0.75, "when": ["done:twenty"], "opens": ["landing"], "each": 6.0,
        "archers": [[-9, 116], [8, 118], [0, 121]], "waves": [[2, ["scout", "scout"]], [5, ["warrior", "scout", "scout"]], [8, ["captain", "warrior", "scout"]]]})
L.step("solve", "landing", "The Landing", END, "Guard Nala until the bridge is finished", area=[0, 92, 18], entry=[0, 76], clear=[], intro="Arrows come from the beach. He lays the stones, and you keep them away from him.",
       done=("The bridge is finished", "From one end of the sea to the other they are shouting."))

# ------------------------------------------------ the beach
L.fight("sand", "The First on the Sand", SAND, "shield warrior scout scout", "Drive them off the beach", late=True, awake=True, area=[0, 126, 15], entry=[0, 110], clear=[[0, 126, 15]],
        intro="Now nobody turns back any more.", done=("The beach is taken", "Behind you the army comes over the bridge."),
        more=[[1, [["captain", -14, 138], ["warrior", -18, 132], ["stalker", 14, 138], ["archer", 18, 141]], "A captain leads them. Parry all three of his blows, and he falls!"],
              [1, [["warrior", -20, 124], ["warrior", 20, 124], ["shield", 0, 142], ["archer", -9, 144], ["archer", 9, 144]], "They come from both sides at once. The sea is behind you: call it!", 0.2],
              [1, [["brute", 0, 146], ["shield", -8, 143], ["shield", 8, 143], ["scout", -16, 128], ["scout", 16, 128]], "Chapala brings you water. The last of them come down from the cliff!", 0.45]])
d["tasks"][-1]["guards"] = [{"kind": k, "at": p} for k, p in (("shield", [0, 128]), ("warrior", [-7, 130]), ("scout", [7, 127]), ("scout", [11, 132]))]
L.lamp("beach_lamp", "The First Lamp in Lanka", SAND, 9, -10, great=True)
scene("ch8_toy_boat", "toy", "Among the Broken Spears", "Something small lies in the sand. Look at it", (3, 119), 4)
L.ally("chapala")

# ------------------------------------------------ three ways up
L.extra("three_ways", "ways_x", (0, 141), when=["done:toy"], opens=["ways"], edge=167, ways=[
    {"id": "stairs", "name": "the stairs", "at": [0, 143], "top": [0, 172], "r": 4.5, "who": ["nila", "soldier"], "tells": "The stairs: straight into their shields. Nila and Chapala's people take the other ways",
     "how": "Up the stairs: parry the shield bearers, or strike them heavily twice", "guards": [["shield", -1.4, 151], ["shield", 1.4, 151], ["archer", 0, 159], ["brute", 0, 164], ["captain", 0, 171], ["warrior", -4, 172], ["warrior", 4, 172], ["scout", 0, 155]]},
    {"id": "dunes", "name": "the great dune", "at": [-31, 138], "top": [-31, 174], "r": 7, "who": ["jambavan", "bear"], "tells": "The dune: much room, much cover, and fire pots lie there. Throw them",
     "how": "Up the dune: lift a fire pot and throw it among them", "guards": [["scout", -34, 146], ["scout", -28, 148], ["stalker", -31, 156], ["archer", -36, 163], ["archer", -26, 164], ["warrior", -31, 168], ["captain", -31, 173], ["warrior", -35, 174], ["shield", -28, 170]]},
    {"id": "crack", "name": "the crack in the rock", "at": [32, 153], "top": [32, 172], "r": 5, "who": ["messenger", "soldier"], "tells": "The crack: nobody watches it. Climb, and fall on their archers from behind",
     "how": "Climb up through the crack: only here the rock holds", "guards": [["scout", 33, 177], ["archer", 26, 170], ["archer", 38, 170], ["archer", 32, 174], ["warrior", 30, 178], ["captain", 35, 178], ["scout", 28, 175], ["warrior", 36, 173]]}])
L.extra("pilgrim_steps", "stair_x", (0, 143), way=[[0, 143.2], [0, 168.2]], wide=6.2, every=0.72)
L.step("solve", "ways", "Three Ways Up", FOOT, "Choose a way up the cliff", area=[0, 158, 40], entry=[0, 134], clear=[], intro="Stairs, a dune, and a crack in the rock. Your friends take the ways that you leave.",
       done=("You are on top", "From here one can see the whole bridge, and no end of those who are coming."))
d["loose"] = [["firepot", -36, 143], ["firepot", -27, 145], ["firepot", -34, 154], ["firepot", -28, 160], ["stone", -24, 140], ["stone", 6, 139], ["stone", -6, 140], ["boulder", 7, 178]]

# ------------------------------------------------ the watch on the cliff
L.lamp("cliff_lamp", "Above the Sea", TOP, -8, -12, great=True)
L.fight("watch", "The Watch on the Cliff", TOP, "warrior warrior archer sorcerer", "Take the camp of the watch", late=True, awake=True, area=[0, 188, 13], entry=[0, 173], clear=[[0, 188, 14]], intro="Their camp lies open before you, and they have seen you.",
        done=("The camp has fallen", "Then a horn sounds from below, from the beach."),
        more=[[1, [["shield", -6, 200], ["shield", 6, 200], ["captain", 0, 201], ["stalker", 12, 196]], "The guard comes out of the tents. Their captain first!"],
              [1, [["brute", -5, 201], ["brute", 5, 201], ["sorcerer", 0, 203], ["scout", -13, 190], ["scout", 13, 190]], "Your friends are up as well, and bring you water. These are the last", 0.5]])
d["tasks"][-1]["guards"] = [{"kind": k, "at": p} for k, p in (("warrior", [-4, 187]), ("warrior", [5, 188]), ("archer", [9, 195]), ("sorcerer", [-2, 197]))]
d["tasks"][-1]["sky"] = None
del d["tasks"][-1]["sky"]
d["sky"]["changes"].append({"after": "watch", "time": "evening", "weather": "clear"})

# ------------------------------------------------ the Warden, between the bridge and the beach
L.d["boss"] = {"file": "tide_warden", "at": [0, 125], "ring": 19.0, "burnt": 0, "lamp": "beach_lamp", "wake": 13.0, "goal": "Go back down to the beach: somebody wants to break the bridge", "when": ["done:watch"]}
L.last = "boss"
d["grown"] = {"ocean": 3}
d["gift"] = "ocean"

# ------------------------------------------------ evening
scene("ch8_where_sea_ends", "gift_home", "Where the Sea Ends", "Go to the edge of the water", (-9, 111.5), 5)
d["tasks"][-1]["after"] = "boss"
scene("ch8_rama_in_lanka", "in_lanka", "Rama Stands in Lanka", "Go up the stairs to Rama", (0, 176), 6, TOP, sky={"time": "dusk", "weather": "clear"})
scene("ch8_false_news", "false_news", "The False News", "Look at the city", (0, 184), 9, TOP, main=True)
L.card("false_head", "The False News", "Valmiki's Ramayana", "Yuddha Kanda 31 to 33", "Ravana has a sorcerer make a false head of Rama and a bow, and tells Sita that the army was killed while it slept. She wants to die beside Rama. Then Ravana is called away, and the false things vanish.\n\nSarama, one of her guards, is kind to her. She has heard everything and tells her the truth, and one hears the drums of the army. We do not show the false head.", "council", [0.35, 0.35, 0.5], when=["done:false_news"])

# ------------------------------------------------ off the path
L.extra("find", "swing", (-43, 122), what="swing", tip="Touch the swing", near=2.4, says="A swing, low enough for somebody very small. The ropes are new.", tells="Somebody here made this for a child", gives={"petals": 1})
L.extra("find", "offering", (43, 126), what="jar", tip="Look", near=2.4, says="Rice and flowers for the sea, so that it brings the fishermen home. We do the same.", tells="They ask the same sea", gives={"mend": 0.2})
L.extra("find", "ledge", (32, 164.6), what="nest", tip="Look", near=2.2, says="A sea eagle's nest. Nobody has ever climbed up here.", tells="She looks at you, and stays where she is", gives={"petals": 1})
L.side("fight", "sheds", "The Boat Sheds", (-39, 114), "Drive them away from the boats", r=8, offer=(-22, 121), asks="Rakshasas are setting fire to the fishing boats, so that nobody can use them. The boats belong to people who live here.", reward="all your health back", heals=1.0, when=["done:toy", "!done:watch"],
       intro="They would rather burn everything than leave it to you.", guards=[{"kind": "captain", "at": [-40, 115]}, {"kind": "stalker", "at": [-36, 111]}, {"kind": "warrior", "at": [-42, 118]}, {"kind": "scout", "at": [-35, 118]}])

# ------------------------------------------------ one steady camera; only the walk looks along the bridge, for Rama ahead and the first sight of Lanka
L.view("behind", (0, -6), (12, 79), yaw=0, shows=15, tilt=13, high=2.6, when=["!done:ride"], climb=True)
L.no_life = [[0, 10, 98]]
d["passage"] = {"walk": False} # he carries Lakshmana from the first moment

# ------------------------------------------------ what stands about
d["props"] = [["boat", -44, 110, 20, 1.0], ["boat", -48, 114, 50, 1.0], ["wreck", 22, 112, 110, 1.0], ["jar", 44.5, 127, 0, 1.0], ["campfire", 6, 194, 0, 1.0], ["campfire", -8, 192, 0, 1.0], ["sack", 9, 199, 20, 1.0], ["drum", -11, 198, 0, 1.0]]
d["litter"] = [["arrows", 5, 117, 30], ["arrows", -6, 121, 100], ["black_banner", -12, 134, 40], ["black_banner", 12, 134, 200], ["black_banner", -7, 176, 0], ["black_banner", 7, 176, 0], ["arrows", 9, 126, 200]]
d["stakes"] = d.get("stakes", [])
TINT = ("b89060", "c8a878", "a87850", "d0b890")
for n, (x, z, yaw, clip) in enumerate([(-6, 110, 10, "Idle"), (7, 112, 350, "Idle_1"), (12, 118, 300, "Cheer"), (-13, 119, 60, "Idle"), (4, 131, 180, "Cheer")]):
    d["folk"].append({"at": [x, z], "yaw": yaw, "look": "runner", "tint": TINT[n % 4], "clip": clip, "when": ["done:toy", "!done:watch"]})
for n, (x, z) in enumerate([(-3, 60), (3, 52), (-3, 44), (3, 36), (-3, 28), (3, 20)]):
    d["folk"].append({"at": [x, z], "yaw": 0, "look": "runner", "tint": TINT[n % 4], "clip": "Cheer", "when": ["done:landing", "!done:toy"]})
L.bark("chapala", "He's going for the bridge! If it breaks, the others are cut off from us!", when=["done:watch"])
L.ending("He Has Come", "That night the fires of the army burn from the cliff down to the sea.")
L.done()
