"""The Hall of Two Doors: a valley closed by a cliff, a great door with three bars, three courts cut into the rock."""
from base import *

L = Level("two_doors", 2, "The Hall of Two Doors", [(0, 0, 6), (0, 24, 7), (0, 46, 0), (0, 80, 0), (0, 112, 11), (0, 124, 0)], number=7, realm="hills", sky=("morning", "clear"),
          source="Side story: this house of the Ashvins is our invention", intro="Chapala and Laghu went into the house of the twin gods. The door fell shut behind them.",
          goal="Free Chapala and Laghu", grown={"ashvins": 1})
L.d["land"] = {"middle": [0, 74], "half": [74, 96]}
A, B, C = (38, 40), (40, 88), (-38, 84)
a, b, c = screen(A), screen(B), screen(C)
Y225 = 225  # a door that looks at the camera

# ------------------------------------------------ the land: two ridges, and the cliff that joins them
L.mount((60, 4), 40, 26, to=(62, 122), flat=8)
L.mount((-60, 4), 38, 22, to=(-62, 122), flat=8)
L.mount((-30, 154), 34, 38, to=(30, 154), flat=12, step=7)
L.climb((0, -14, 0, 9), (0, 24, 0.8, 9), (0, 46, 1.6, 6), (0, 80, 3.0, 6), (0, 106, 4.6, 12), (0, 126, 5.0, 11))
L.climb((0, 40, 1.4, 4), (20, 40, 1.6, 4), A + (1.8, 17), trail=2.2)
L.climb((0, 88, 3.4, 4), (20, 88, 3.6, 4), B + (3.8, 18), trail=2.2)
L.climb((0, 84, 3.2, 4), (-20, 84, 4.0, 4), C + (4.4, 17), trail=2.2)
ledge = b(14, -5)
L.climb(ledge + (8.6, 6.2), bank=1.2, path=False)
for x, z, r in (A + (13,), B + (13,), C + (13,)):
    L.d["trail"].append([x, z, x, z, r])
    L.keep.append([x, z, 20])
L.d["land_look"] = {"paved": 1.0, "grass": 0.75}

# ------------------------------------------------ cameras
# The road has the usual picture; only the three courts are seen whole, from higher up and in the same direction, and the galleries from the side.
for m, step in ((A, "waiting"), (B, "changing"), (C, "moment")):  # a court that is solved no longer changes the picture
    L.view("above", m, (21, 14.5), yaw=45, tilt=57, shows=41, cut=False, line=False, secs=1.4, when=["!done:" + step])

L.extra("twin_court", "courtA", A, wall=[-17, 17], sides=[[-1, -6, 12], [1, 0, 12]])
L.extra("twin_court", "courtB", B, wall=[-17, 17], sides=[[-1, -6, 12]])
L.extra("twin_court", "courtC", C, wall=[-5, 17], sides=[[1, -8, 12], [-1, -8, 6]])

# ------------------------------------------------ the keeper, the altar
L.lamp("steps", "The Steps of the Twins", 0, 4, 1)
L.lamp("court", "The Door of Two", 4, -8, -4)
L.says("closed", "elder", 0, """
elder: Angada, wait! Robbers have broken into the temple. Your two scouts went in after them, and the great door shut behind them.
angada: Then open it.
elder: I can't. The bars are on this side, so they can't lift them from in there. And every bar needs two people.
elder: It was built for the Ashvins, the twin gods. They never went anywhere without each other.
angada: Well, there's only me.
elder: Go in anyway. They've helped people before, if they came for somebody else and not for themselves.
elder: Is it true, what they're saying? That the king nearly killed his brother this morning?
angada: Sugriva came to our gate and wanted a fight. He got one.
angada: They look so alike that nobody could tell one from the other until it was over.
elder: They used to play in here when they were boys. Those two could open every door in the place.
""", goal="Speak with the old keeper", dx=1.5, dz=4)
L.fight("watch", "The Temple Robbers", 1, "warrior scout scout", "Defeat the robbers before the altar", late=True)
L.step("gift", "altar", "The Altar of the Twins", 1, "Pray to the Ashvins", gives="ashvins", area=L.at(1, 0, 3) + [4], talk=[
    ["Angada", "There's only me. I'm sorry. I don't know who else to ask."],
    ["The First", "We heard you at the door."],
    ["The Second", "You did not ask for yourself."],
    ["The First", "We have two sons among your people."],
    ["The First", "In all their lives, neither of them has had to open a door alone."],
    ["Angada", "Mainda and Dvivida."],
    ["The Second", "Nor will you."]])

# ------------------------------------------------ the first court: he stands and holds
def works(kind, id, at, **k): L.extra("twin_works", id, at, kind=kind, yaw=k.pop("yaw", Y225), **k)


works("plate", "a1", a(-14, -2))
works("shrine", "as1", a(-9, 5), held=["a1"])
works("wheel", "aw1", a(-9, 5.7), opens=["waiting"])
works("plate", "a2", a(0, -5))
works("shrine", "as2", a(3, 4), held=["a2"])
works("plate", "a3", a(3, 4))
works("shrine", "as3", a(13, 3), held=["a3"])
works("wheel", "aw2", a(13, 3.7), opens=["waiting"])
L.step("solve", "waiting", "The Court of Waiting", 2, "Turn both wheels in the first court", area=list(A) + [16], entry=list(a(-6, -8)), clear=[list(A) + [15]],
       intro="Send the twin where somebody has to stay.", done=("The first bar is free", "He does not grow tired of waiting."))
# ------------------------------------------------ the two galleries: one above, one below, hand over hand
# They stand on the east side of the road and their open front looks west, at the road and at the usual camera: who
# comes up the road sees both floors, the steps and the way in, and the picture turns only 45 degrees (Reddy, 30 Dec:
# from behind, the back wall hid him and nobody found the stair).
G = (12, 67.5)  # its middle; one comes in at z 47.5 and out at z 87.5, before the gate of the second court
FOOT = (6.6, 50.5)  # the foot of the broad steps


def place(u): return (G[0], G[1] - 20 + u)


L.extra("twin_gallery", "gallery", G, yaw=-90, flip=True, base=2.8, gates=[
    {"u": 21, "storey": 1, "held": ["pl1", "gw"], "vein": [[10, 4.35, 10, 7.0], [10, 7.0, 21, 7.0], [21, 7.0, 21, 11.5]]},
    {"u": 21, "storey": 0, "held": ["pu1", "gw"], "vein": [[24.5, 8.3, 24.5, 11.0], [24.5, 11.0, 21.6, 11.0], [21.6, 11.0, 21.6, 4.4]]},
    {"u": 29.5, "storey": 1, "held": ["pl2", "gw"], "vein": [[27, 4.35, 27, 7.0], [27, 7.0, 29.5, 7.0], [29.5, 7.0, 29.5, 11.5]]},
    {"u": 36, "storey": 1, "held": ["gw"], "back": False, "vein": [[33, 9.8, 36, 9.8]]}])
works("plate", "pl1", place(10), yaw=-90, up=4.2)
works("plate", "pu1", place(24.5), yaw=-90, up=8.2)
works("plate", "pl2", place(27), yaw=-90, up=4.2)
works("wheel", "gw", place(33), yaw=-90, up=8.2, opens=["galleries"])
L.view("stage", G, (21, 3), yaw=90, ends=7, between=[4.0, 40], shows=26, tall=14, high=2.0, off=["climb"], why="The carved stone is polished smooth")
L.d["limits"] = [{"at": [G[0], G[1] + 2], "half": [25, 9], "yaw": 90, "off": ["climb", "ledges"], "why": "The carved stone is polished smooth"}]
L.d["keeps"] = [{"id": "galleries", "at": [r1(q) for q in place(33)]}]
L.d["trail"] += [[0, 44, FOOT[0] - 1, FOOT[1] - 1.5, 2.6], [FOOT[0] - 1, FOOT[1] - 1.5, FOOT[0] + 4, FOOT[1] - 4.5, 2.6], [G[0], 88.5, 14, 88, 2.2]]  # paving from the road to the steps, and from the way out to the next gate
L.step("solve", "galleries", "The Galleries of the Twins", 2, "Pass through both galleries and turn the wheel at their end", area=[G[0], G[1], 21], entry=list(FOOT), lead=True, clear=[[G[0] - 3, G[1], 8], [FOOT[0], FOOT[1], 7]],
       intro="One above, one below. Neither gets through without the other.", done=("The second bar is free", "One opened the way, the other went. Then the other way round."))
# ------------------------------------------------ the second: they change places
L.extra("twin_cart", "cart", b(-1.5, -5.5), to=list(b(4.5, -5.5)), high=2.6)
works("wheel", "bt1", b(-16, 4), secs=3.0)
works("shrine", "bs1", b(8, 8), held=["bt1"])
works("wheel", "bw1", b(8, 8.7), opens=["changing"])
works("shrine", "bs2", b(-9, -4), held=["bt2", "bu"])
works("wheel", "bu", b(-9, -3.3), secs=3.4)
works("wheel", "bt2", b(17, -5), secs=3.4)
works("shrine", "bs3", b(12, -4), held=["bu"])
works("wheel", "bw2", b(12, -3.3), opens=["changing"])
L.step("solve", "changing", "The Court of Changing", 3, "Turn both great wheels in the second court", area=list(B) + [16], entry=list(b(-4, -9)), clear=[list(B) + [15]],
       intro="Some doors do not stay open long enough for one who runs. Be there already. And what is too heavy for one, two can push.", done=("The third bar is free", "There, and back again, in one breath."))
# ------------------------------------------------ the third: one blow, struck by two
works("gong", "g1", c(-9, 7), **{"with": "g2"}, opens=["moment"])
works("plate", "cp", c(-6, 4.4))
works("stand", "cb", c(5.5, 7), wide=4.6, high=4.4)
works("gong", "g2", c(5.5, 7.6), up=4.4, **{"with": "g1"}, opens=["moment"])
L.d["pieces"].append({"kind": "lift", "id": "lift", "at": [r1(q) for q in c(1.6, 7)], "yaw": 45, "wide": 2.6, "deep": 2.6, "high": 4.1, "secs": 2.2, "stay": 1.0, "when": ["extra:cp"]})
works("wheel", "ct", c(-14, -4), secs=3.0)
works("gong", "g3", c(-10.6, -4), **{"with": "g4"}, opens=["moment"])
works("shrine", "cs", c(11, -1), held=["ct"])
works("gong", "g4", c(11, -0.2), **{"with": "g3"}, opens=["moment"])
L.step("solve", "moment", "The Court of One Moment", 3, "Let the gongs sound together", area=list(C) + [16], entry=list(c(0, -9)), clear=[list(C) + [15]],
       intro="Now he strikes when you strike.", done=("The last bar is free", "Two strokes, and only one sound."))
# ------------------------------------------------ one court at a time: bronze bars stand round what is not yet his to enter
def ring(m): s = screen(m); q = [s(-19.2, -14.5), s(19.2, -14.5), s(19.2, 15.3), s(-19.2, 15.3)]; return [list(q[i]) + list(q[(i + 1) % 4]) for i in range(4)]


L.extra("twin_bars", "barsG", (5.4, 50.5), runs=[[10.5, 54.6, 5.4, 54.6], [5.4, 54.6, 5.4, 45.9], [5.4, 45.9, 16.0, 45.9], [16.0, 45.9, 16.0, 47.6]], when=["done:waiting"], why="This gate stays shut until the first court is solved.")
L.extra("twin_bars", "barsB", b(14.5, -14.5), runs=ring(B), when=["done:galleries"], why="This gate stays shut until the galleries are passed.")
L.extra("twin_bars", "barsC", c(-15.3, 15.3), runs=ring(C), when=["done:changing"], why="This gate stays shut until the second court is solved.")
L.d["keeps"] += [{"id": "changing", "at": list(B)}, {"id": "moment", "at": list(C)}]
# ------------------------------------------------ the great door
works("door", "great", (0, 129), yaw=180, bars=["waiting", "galleries", "changing", "moment"], opens=["door"])
L.fight("guards", "They Come Out of the Rocks", 4, "brute archer warrior archer brute", "Defeat the guards of the door", late=True, intro="They go for whoever is nearer. Let that be him, and come from behind.")
L.step("solve", "door", "The Great Door", 4, "Open the great door together", area=[0, 125, 7], entry=[0, 118], intro="Two halves. One for each of you.")
L.way.append((0, 121, 0))
L.stand("chapala", 6, 1.4, 1.5, face=(0, 116), look_="chapala")
L.says("found", "laghu", 6, """
laghu: Who was with you? We heard two people.
angada: I think it was one of the gods. He looked just like me.
laghu: What was it like?
angada: It was good. There was always somebody on the other side of the door.
chapala: You've been quiet ever since you came down from that hill. What did you see up there?
angada: An archer. He put one arrow through seven trees.
chapala: Does your father know?
angada: I told my mother that there's an archer.
chapala: And the seven trees?
angada: I'll tell him tonight.
""", goal="Speak with Laghu", dx=-1.2, dz=1.2)
L.bark("ashvin1", "He is over there.", when=["done:waiting"])
L.bark("ashvin2", "So you can be over there too.", when=["done:waiting", "said:b0"])
L.bark("laghu", "Is somebody coming?", when=["done:guards", "entered:door", "!done:door"], now=True)
L.bark("chapala", "Yes. He's always late, but he comes.", when=["said:b2", "!done:door"], now=True)
L.extra("twin_grows", "grows", steps=[
    {"when": ["done:waiting"], "to": 2, "title": "The twin has learned to change places", "says": "Call him a second time while he stands there. Now he does not come back: you and he change places.",
     "news": {"kicker": "THE ASHVINS' GIFT HAS GROWN", "button": "s_gift", "was": "Call him back", "does": "Change places", "how": "Press it again while the twin stands somewhere. You and he change places. Hold it, and you can send him to a new place.", "first": "change_places"}},
    {"when": ["done:changing"], "to": 3, "title": "The twin has learned to strike with you", "says": "Whenever you strike, he strikes at the same moment, wherever he stands.",
     "news": {"kicker": "THE ASHVINS' GIFT HAS GROWN", "button": "s_attack", "does": "The twin strikes with you", "how": "Send him to his place first. When you strike, he strikes at the same moment.", "first": "twin_strike"}}],
    hints=[
    {"until": ["extra:aw1"], "near": list(A) + [19], "says": ["The bars sink while somebody stands on the lotus plate. Somebody has to stay there.", "Aim at the lotus plate and send the twin to it. While he stands on it, walk into the open shrine and turn the wheel."]},
    {"when": ["extra:aw1"], "until": ["done:waiting"], "near": list(A) + [19], "says": ["The second wheel is behind two doors. Each plate opens one of them.", "Stand on the plate in the middle. From there send the twin into the open shrine, onto the plate inside. Then go to the last shrine and turn the wheel."]},
    {"until": ["extra:bw1"], "near": list(B) + [19], "says": ["A wheel in the open holds its door only for a moment, and a line of light shows which door. Nobody runs that fast, but the twin can stand there already.", "Send the twin to stand before the bars of the shrine at the back. Turn the wheel on the left, then call him a second time: you change places and stand before the open door."]},
    {"when": ["extra:bw1"], "until": ["extra:cart"], "near": list(B) + [19], "says": ["The cart is too heavy for one. It has two handles.", "Take one handle and send the twin to the other. Pushed to its end, the cart is the step up to the ledge."]},
    {"when": ["extra:bw1", "extra:cart"], "until": ["done:changing"], "near": list(B) + [19], "says": ["The wheel on the ledge opens the shrine below. The wheel inside that shrine opens the one on the ledge.", "Leave the twin before the bars of the lower shrine. Climb over the cart, turn the wheel on the ledge and change places. Go in, turn the wheel inside, and change places again."]},
    {"until": ["done:moment"], "near": list(C) + [19], "says": ["Two gongs that belong together must sound in the same moment. When you strike, the twin strikes too.", "Send the twin to stand before one gong. Go to the other gong of the pair and strike it."]}])
# ------------------------------------------------ side goals (slice/side.gd): all on the right of the road as the screen shows it (-x), on open ground, outside every court
L.side("remedy", "pilgrims", "The Beaten Pilgrims", (-14, 22), "Make a salve for the pilgrims", r=5, offer=(-8, 20), when=["done:watch"],
       asks="Two pilgrims lie hurt beside the road. The twin gods are healers.", reward="one more neem salve, and you can make it anywhere now", bag={"salve": 1},
       hurt=[[-16.5, 23.5, 60], [-13, 25.5, 150]], plants=[["k_neem", -23, 26, 7.5], ["k_banana", -20, 28, 2.6], ["k_banana2", -18.5, 29.5, 2.4]], healer="runner", name="Pilgrim",
       says="They beat us when they shut the door. Neem grows over there, and banana leaves beside it. I can't leave these two.", learns="Neem cools a wound and keeps it clean.", thanks="They'll walk home tonight. Thank you, prince.")
L.side("marks", "dawn_lamps", "The Lamps Before Dawn", (-12, 32.5), "Light all five lamps before the first goes out", r=3, offer=(-9.5, 30), when=["said:closed"],
       asks="Five small lamps stand along the foot of the ridge. The twins ride out before the dawn.", reward="one petal of health, for good", gives={"petals": 1},
       what="diya", secs=9.0, begin="Light the first lamp", late="The first lamp went out. Try again from the stone", marks=[[-16, 31], [-22, 33.5], [-29, 31], [-31, 38], [-24, 38.5]])
L.side("fight", "thieves", "The Bell Thieves", (-24, 49), "Drive off the bell thieves", r=7, offer=(-5.2, 45), when=["done:altar"],
       asks="Somebody is hammering at bronze among the rocks.", reward="all your health back", heals=1.0, intro="Send the twin behind them. They turn to whoever is nearer.",
       guards=[{"kind": "warrior", "at": [-25, 50.5]}, {"kind": "scout", "at": [-22.5, 51]}, {"kind": "scout", "at": [-26, 47.5]}])
L.d["buildings"] += [["lamp_tower", -27, 52, 0.8, 0.9]]
L.card("chyavana", "The Old Man Made Young", "Later tradition", "Rigveda 1.116 and Mahabharata, Vana Parva", "The Ashvins are the healers of the gods, twins who ride out before the dawn. The oldest hymns of India thank them for making the old sage Chyavana young again.\n\nThe Mahabharata tells the story whole: his young wife Sukanya had to tell her husband from the twins, for when they rose from the lake all three looked the same.", "kishkindha", [0.5, 0.5, 0.6], when=["done:waiting"])
L.d["buildings"] += [["lamp_tower", -9, 14, 0, 1.0], ["lamp_tower", 9, 14, 0, 1.0], ["lion_seated", -5.5, 32, 3.14, 1.0], ["lion_seated", 5.5, 32, 3.14, 1.0], ["pillar_yali", -7, 100, 0, 1.0], ["pillar_yali", 7, 100, 0, 1.0], ["mandapa", 20, 13, -1.57, 0.9]]  # the mandapa stands on the upper left of the road: on the right its roof hid him beside the hurt pilgrims
L.ending("The Door Made for Two", "It opens as lightly as a leaf, when two people push.")
L.done()
