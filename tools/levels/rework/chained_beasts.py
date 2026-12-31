"""The Chained Sea Beasts, chapter 8: a bay with the torn bridge, roads through the sea, a timingila, a mother and her calf, the Makara.
What happens: slice/extras/chained.gd, makara.gd, ocean.gd; the animals: slice/sea_beast.gd."""
from base import *

kit.CHAPTER.setdefault(8, "CHAPTER EIGHT")
kit.FAR.setdefault(8, [])
kit.LIFE["shore"] = [] # no deer on a sandbank in the sea
BEACH, A, B, T, C = range(1, 6)
L = Level("chained_beasts", 8, "The Chained Sea Beasts", [(-26, -34, 7), (-26, 0, 9), (-26, 66, 0), (26, 78, 0), (20, 126, 0), (-39, 128, 0)], number=27, realm="shore", sky=("morning", "mist"),
          source="Valmiki's Ramayana, Yuddha Kanda 22, and our own", intro="The bridge lacks one more day. In the night something has torn it apart, for the third time.",
          goal="Find out what tears the bridge apart", gift="ocean", grown={"ocean": 1}, mix=False)
L.d["animals"] = [{"kind": "macaque", "at": [-45.7, -30]}, {"kind": "peacock", "at": [-35.3, -42]}, {"kind": "kite", "at": [-26, 0], "up": -1}, {"kind": "myna", "at": [26, 78], "up": -1}, {"kind": "kite", "at": [-39, 128], "up": -1}]
L.d["trail"] = [t for t in L.d["trail"] if t[3] <= 8]
L.d["land"] = {"middle": [-6, 70], "half": [76, 130]}
L.d["land_look"] = {"water": "sea", "side": "z", "back": 188, "sand_col": [0.62, 0.54, 0.42]}
# two headlands hold the bay
L.mount((-74, -20), 34, 24, to=(-78, 44), flat=6, step=6)
L.mount((58, -24), 36, 28, to=(66, 40), flat=6, step=6)
L.mount((8, -52), 30, 14, flat=5, step=5)

L.extra("shoals", "banks", list=[[-26, 66, 13, 12, 1.0], [26, 78, 11, 9, 1.0], [20, 126, 12, 11, 1.1], [-39, 128, 12, 12, 1.0]],
        free=[[-26, 66, 8], [26, 78, 6], [20, 122, 5], [-37, 122, 7]])
L.extra("ocean", "sea", tether=5.0, floats=[{"id": "sh", "kind": "shell", "at": [-44, 60], "yaw": 40}])
L.extra("long_road", "near_x", **{"from": 0.5}, to=57, x=-26, half=5.0, ready=999, when=["stage:never"])
L.extra("long_road", "far_x", **{"from": 77.0}, to=122.5, x=-26, half=5.0, ready=0, alone=True, when=["done:makara"], opens=["cross"])
L.extra("chained", "first_x", (0.1, 77.3), part="first", yaw=192, anchors=[[3.2, 70.6], [-5.4, 84.6]], out=[-0.35, 1], when=["done:dark"], grows=[["done:dark", 2], ["done:breath", 3]],
        ways=[["one", [-20, 69], [24, 78.2], ["done:dark"]], ["two", [22, 81], [-14, 86], ["done:dark"]]], opens=["first"])
L.extra("chained", "horn_x", (23, 100), part="horn", kinds=["scout", "warrior", "archer", "warrior", "captain"], ways=[["keepers", [26, 80], [21, 124], ["done:first"]]], when=["done:first"], opens=["horn"],
        anchors=[[24.6, 97.5], [23.6, 107.5]], pulls={"at": [28.2, 102.0], "yaw": 262, "size": 0.7}, out=[1, -0.25])
L.extra("chained", "calf_x", (-5.0, 127.6), part="calf", yaw=278, size=0.36, ways=[["temple", [17, 126.4], [-36, 128], ["done:breath"]]], opens=["calf"])
L.extra("chained", "mother_x", (-19.6, 131.8), part="mother", yaw=184, size=1.0, anchors=[[-15.6, 124.2], [-23.6, 124.4]], out=[0.1, 1], opens=["mother"])
L.extra("makara", "makara_x", (-26, 96), shore=[-34, 117.2], anchor=[-32.2, 103.4], wreck=[-36.6, 113.4], way=["deep", [-37, 124], [-27.4, 70], ["done:mother"]], back=[-26, 97], when=["done:mother"], opens=["makara"])

# Low along each parted way: from the usual picture the wall of water hides him (seen on film, 31 Dec).
for a, b, when in (((-13, 70), (16, 76.5), ["done:dark", "!done:first"]), ((17, 81.7), (-14, 86), ["done:dark", "!done:first"]), ((25, 87), (22, 116), ["done:first", "!done:horn"]), ((9, 126.6), (-28, 127.8), ["done:breath", "!done:mother"])):
    d = math.dist(a, b)
    L.view("behind", ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2), (4.2, d / 2 - 7.5), yaw=round(math.degrees(math.atan2(b[0] - a[0], b[1] - a[1]))), shows=13, tilt=12, high=1.8, when=when)

L.view("behind", (-36, 119), (11, 9), yaw=165, shows=20, tilt=12, high=3.0, when=["done:mother", "!done:makara"])
L.view("behind", (-31, 97.5), (4.4, 11), yaw=165, shows=20, tilt=12, high=2.4, when=["done:mother", "!done:makara"])

# ------------------------------------------------ the end of the bridge at dawn
L.lamp("beach", "The Beach", BEACH, -9, -5)
L.lamp("torn", "The Torn End", A, -7, -3)
ME = {"look": "runner", "at": [0.9, 0.2], "face": [9, 1.2], "clip": "Idle"}
PLACE = [-17.4, 66.6]
L.step("scene", "dark", "Something in the Dark", A, "Go out to the end of the bridge", area=[-26, 62, 9], entry=[-26, 48], at=PLACE, sky={"time": "morning", "weather": "clear"},
       cast=kit.players({"nila": {"at": [-1.9, -0.9], "face": "angada", "clip": "Idle"}, "nala": {"at": [-2.6, 1.0], "face": "angada", "clip": "Idle"}, "angada": ME}),
       shots=[
           shot(5.6, [1.9, 1.75, 3.0], [-1.7, 1.45, -0.6], to=[1.6, 1.75, 2.8], fov=42, says=("Nila", "That's the third time! He promised to carry it! So much for the word of an ocean!"), speaker="nila", do={"nila": {"clip": "Talk_Loud", "eyes": "angada"}, "nala": {"eyes": [9, -1, 1]}, "angada": {"face": "nila", "eyes": "nila"}}),
           shot(4.2, [-1.1, 1.7, 1.5], [0.9, 1.55, 0.2], to=[-0.9, 1.7, 1.4], fov=36, says=("Angada", "Rama trusted him. Let's look first."), speaker="angada", do={"angada": {"clip": "Talk_1", "face": "nila", "eyes": "nila"}, "nila": {"clip": "Hear_1"}}),
           shot(5.0, [5.0, 0.9, -2.2], [1.6, 0.6, 0.4], to=[4.4, 0.8, -1.9], fov=42, do={"angada": {"from": [1.9, 0, 0.45], "face": [9, 0, 1.4], "clip": "Kneel_Down", "blend": 0, "eyes": [4, -0.6, 0.7]}, "nila": {"clip": "Idle", "eyes": "angada"}}),
           shot(4.2, [3.7, 0.75, 1.9], [1.95, 0.95, 0.45], to=[3.5, 0.75, 1.8], fov=34, says=("Angada", "Something's hurting you, isn't it?"), speaker="angada", do={"angada": {"eyes": [5, -0.8, 1.0]}}),
           shot(9.5, [-2.6, 2.1, -1.2], [9, -0.6, 2.2], to=[-1.6, 2.6, -1.0], fov=50, says=("The Ocean", "Ravana's people have put chains on my children, and driven them against your bridge."), do={"nila": {"from": [-3.4, 0, 1.4], "eyes": [9, 0, 2]}, "nala": {"from": [-4.6, 0, 2.2]}}, cues=[[5.2, "says", "The Ocean", "I have promised to carry it. And I will not hurt them."]]),
           shot(3.6, [3.7, 0.75, 1.9], [1.95, 0.95, 0.45], to=[3.6, 0.75, 1.9], fov=34, says=("Angada", "Then let me go down to them."), speaker="angada", do={"angada": {"eyes": [9, 0, 2]}}),
           shot(9.5, [1.0, 1.9, -3.2], [7, -0.8, 3.0], to=[1.4, 1.5, -2.8], fov=48, says=("The Ocean", "I have never opened for anybody."), do={"angada": {"eyes": [6, -0.6, 1.4]}}, cues=[[4.0, "says", "The Ocean", "The forefathers of Rama dug the bed that I lie in, and I did not open for them."]]),
           shot(5.0, [4.9, 0.55, -0.9], [2.1, 0.55, 0.5], to=[4.5, 0.5, -0.7], fov=36, do={"angada": {"eyes": [4, -0.8, 0.8]}}),
           shot(4.6, [-1.8, 2.0, -0.6], [9, 0.0, 2.0], to=[-2.6, 2.3, -0.9], fov=52, says=("The Ocean", "Walk."), do={"angada": {"eyes": [9, 0, 2]}}),
       ])
L.step("solve", "first", "The Eye in the Water", A, "Stand at the water's edge and open the sea along the chain", area=[0, 74, 22], entry=[-17, 67], clear=[],
       intro="The road stays open while you are inside. Break the ring at its neck, then the one at its tail from the second sandbank.", done=("The first of them is free", "It has not once tried to bite him."), sky={"time": "day", "weather": "clear"})
L.stand("nila", A, -3, -6, face=(-26, 96), there=True)

# ------------------------------------------------ the second sandbank and the keepers
L.lamp("second", "The Second Sandbank", B, 6, -3)
L.fight("smiths", "The Chain Smiths", B, "warrior scout brute", "Drive the chain smiths off the sandbank", late=True, clear=[], area=[26, 78, 9], after="dark", main=False)
L.d["tasks"][-1]["guards"] = [{"kind": k, "at": p} for k, p in (("warrior", [25, 74]), ("scout", [29, 80]), ("brute", [30, 76]))]
L.step("solve", "horn", "The Keepers' Horn", B, "Open the sea towards the temple tower", area=[26, 82, 14], entry=[26, 77], clear=[], after="first", intro="The keepers have another one on their chains. At their horn it must pull, and the sea stands back so as not to hurt it. Silence the horn.", done=("The keepers are gone", "The sea has taken them, and it has not touched him."))

# ------------------------------------------------ the drowned temple
L.lamp("temple", "The Drowned Temple", T, 5, -5)
L.step("scene", "breath", "The Drowned Temple", T, "Go to the western edge of the temple bank", area=[14, 126, 7], entry=[20, 122], at=[11.6, 126.6], clear=[], cast=kit.players({"angada": {"look": "runner", "at": [0, 0], "face": [-9, 0.4], "clip": "Idle"}}),
       shots=[
           shot(5.0, [2.6, 2.3, -2.2], [-9, -1.0, 1.0], to=[2.2, 2.2, -1.9], fov=48, do={"angada": {"eyes": [-14, -2, 1]}}),
           shot(7.0, [-2.6, 1.6, 1.6], [0, 1.5, 0], to=[-2.4, 1.6, 1.4], fov=36, says=("The Ocean", "I breathe in, and I breathe out."), do={"angada": {"eyes": [-9, 0, 0.6]}}, cues=[[4.0, "says", "The Ocean", "Tell me when."]]),
       ])
L.step("solve", "calf", "The Calf", T, "Free the calf from under the slab", area=[-5, 127, 18], entry=[13, 126], clear=[], intro="Raise the water under the high end of the slab. While it is up, let the sea close towards the mother.", done=("The calf is with its mother", "She has stopped pulling at her chains."))
L.step("solve", "mother", "The Mother", T, "Raise the mother and break her chains", area=[-19, 127, 18], entry=[13, 126], clear=[], done=("Both of them are free", "Far out, two backs rise side by side."), sky={"time": "evening", "weather": "clear"})

# ------------------------------------------------ the Makara
L.lamp("third", "The Third Sandbank", C, -6, 4)
L.step("reach", "bank3", "The Swallowed Bridge", C, "Walk through the sea to the third sandbank", area=[-37, 125, 8], entry=[13, 126], clear=[])
L.step("solve", "makara", "The Makara", C, "Open his three chains", area=[-34, 112, 20], entry=[-40, 128], clear=[], intro="He is in pain, and he bites at everything that comes near.", done=("Nothing holds him any more", "He stays where he is, and does not understand it."), sky={"time": "dusk", "weather": "clear"})
L.step("solve", "cross", "The Deepest Place", A, "Watch the bridge close over his back", area=[-26, 96, 22], entry=[-37, 122], clear=[], sky={"time": "evening", "weather": "clear"})
L.stand("nala", A, 2.2, 5.6, face=(-26, 96), there=True)
L.step("scene", "bears", "He Came Back", A, "Go back across the bridge to Nila", area=[-26, 73, 7], entry=[-26, 118], at=[-26, 73], floor=True, clear=[], sky={"time": "evening", "weather": "clear"},
       cast=kit.players({"nila": {"at": [-2.0, 0.6], "face": "angada", "clip": "Idle"}, "nala": {"at": [2.2, -0.4], "face": "angada", "clip": "Idle"}, "angada": {"look": "runner", "at": [0.1, 2.0], "face": [0.1, -9], "clip": "Idle"}}),
       shots=[
           shot(3.4, [4.2, 1.7, 4.4], [-0.4, 1.35, 0.8], to=[4.0, 1.7, 4.2], fov=42, do={"nila": {"eyes": "angada"}, "nala": {"eyes": "angada"}, "angada": {"eyes": "nila"}}, fx=[[2.2, "sound:slam"]]),
           shot(3.6, [2.6, 1.7, 5.0], [-1.0, 1.5, 0.9], to=[2.4, 1.7, 4.8], fov=40, do={"nila": {"face": [-9, 0, 24], "clip": "Combat_Idle", "blend": 0.15, "eyes": [-9, 1, 24]}, "nala": {"face": [-9, 0, 24], "eyes": [-9, 1, 24]}, "angada": {"face": [-7, 0, 24], "eyes": [-9, 1, 24]}}),
           shot(6.5, [1.2, 2.9, -4.2], [-7.0, 1.0, 24], to=[0.8, 3.3, -5.0], fov=46, do={"nila": {"clip": "Idle", "blend": 0.8}}),
           shot(4.6, [-2.7, 1.65, 4.6], [0.1, 1.6, 2.0], to=[-2.5, 1.65, 4.3], fov=36, do={"angada": {"clip": "Bow_Head", "blend": 0.6, "eyes": [-9, 1, 24]}}),
       ])

L.d["props"] = [["rope", -20, 60, 20, 1.0], ["timber", -17, 58, 75, 1.0], ["timber", -33, 72, 20, 1.0], ["jar", 31, 74, 0, 1.0], ["campfire", 28, 75, 0, 1.0], ["timber", 32, 82, 40, 1.0]]
# the temple that the sea has taken: its tower still stands out of the water, its halls lie on the sea floor
L.d["buildings"] = [["gopuram_old", 27, 133, 200, 0.8, {"stone": "granite"}], ["mandapa_ruin", -8, 135, 180, 0.8, {"stone": "granite"}], ["mandapa_ruin", 1, 118.5, 0, 0.8, {"stone": "granite"}], ["lamp_tower", -13, 119.5, 0, 0.8, {"stone": "granite"}]]
L.card("timingila", "The Great Fish", "Later tradition", "Mahabharata and Puranas", "The old books know a fish so great that it swallows whales. They call it timingila. The Makara is the beast on which Varuna, lord of the waters, rides.\n\nThe chains, the calf and the freeing of the beasts are told only in this game.", "setu", [0.5, 0.5, 0.6], when=["done:first"])
L.card("sagara", "Why It Is Called Saagara", "Valmiki's Ramayana", "Bala Kanda 39 and 40, Sundara Kanda 1", "Sagara was a forefather of Rama. His sons dug up the earth in search of a lost horse, and later the river Ganga filled what they had dug.\n\nSo the ocean bears the name of Rama's family, and has not forgotten it.", "setu", [0.4, 0.6, 0.6], when=["done:dark"])
L.ending("Nothing Holds Him", "He could have swum away. He came back, and carried it.")
L.done()
