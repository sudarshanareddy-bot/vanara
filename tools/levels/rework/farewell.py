"""Farewell to Vali: the morning, three places he loved, the log for two bearers, the fire on the sandy isle, the lamps, the plate."""
from kishkindha import *

HILL = (31, 211)  # the mango hill beside the field
LOG = (13, 192)
WATER = STEPS[1] + 12.6  # the lowest dry step
L = Level("farewell", 2, "Farewell to Vali", [(0, 2, 7), (10, 41, 5), (0, 164, 0), HILL + (8,), LOG + (6,), (ISLE[0] + 5, ISLE[1] + 2, 11), STEPS + (8,)], number=9, realm="garden", sky=("first_light", "mist"),
          source="Valmiki's Ramayana, Kishkindha Kanda 25 and 26", intro="Vali is dead. His son has to light the fire.", goal="Say goodbye to your father", grown={"ashvins": 3})
land(L, gaps=True)
L.d["start"] = [0, 0]
streets(L)
# the mango hill: a way winds up to it
L.mount(HILL, 13, 8.5, flat=7, step=5)
L.climb((10, 200, 0.3, 4), (19, 203, 2.2, 2.6), (24, 207, 5.5, 2.6), HILL + (8.4, 7), trail=1.4, bank=2)
L.extra("twin_grows", "silent", ends=["!camp:none"])
L.lamp("palace", "The Palace Steps", 0, 5, 3)
L.lamp("field", "The Field", 4, 5, -3)
L.lamp("river", "The River Steps", 6, 6.3, 2.4)
L.view("behind", HILL, (7, 7), yaw=-72, shows=15, tilt=15, high=2.8, climb=True)  # over the field to the river and the isle
L.view("behind", (-24, 214), (34, 26), yaw=-48, shows=17, tilt=9, high=2.6, when=["done:sandalwood"])
L.view("behind", (STEPS[0], STEPS[1] + 6), (8, 8.5), yaw=-14, shows=13, tilt=16, high=2.4, when=["done:fire"])
L.d["allies"] = [{"who": "chapala", "when": ["done:morning"], "until": ["done:sandalwood"]}]

L.step("scene", "morning", "The Morning", 0, "Go to your mother", plays=["morning"], area=[0, 0, 9])

# ------------------------------------------------ three places
L.extra("flower_place", "yard", (11.5, 41), kind="marigold", thing="post", opens=["flowers"], lines=[
    ["Angada", "I was small. He used to make me stand here while he tried to push me over. He never let me win.", 6.5],
    ["Angada", "He broke this post on the day I was born. My mother says he was so happy that he had to hit something.", 6.8],
    ["Chapala", "He gave me my first spear here. Everybody else told me to go home and help my mother.", 6.0]])
L.extra("flower_place", "roof", (2.6, 164.5), up="floor", kind="jasmine", opens=["flowers"], lines=[
    ["Angada", "We used to race from here to the river. I never beat him.", 4.6],
    ["Angada", "I always thought there'd be another time.", 4.0]])
L.extra("flower_place", "hill", (HILL[0] + 2, HILL[1] + 1), kind="mango", opens=["flowers"], lines=[
    ["Angada", "He carried me up here on his shoulders to watch the sun go down.", 4.8],
    ["Angada", "He'd fall asleep under this tree, and the deer would come and lie down next to him.", 5.4],
    ["Chapala", "Did you tell him about the seven trees?", 3.6],
    ["Angada", "Yes. I told him.", 3.4]])
L.step("solve", "flowers", "Flowers From His Places", 1, "Gather flowers from three places he loved", area=[0, 110, 200], entry=[0, 12])

# ------------------------------------------------ one log, two bearers
L.extra("long_log", "log", LOG, yaw=100, to=[ISLE[0] + 5.5, ISLE[1] + 3.5], opens=["sandalwood"], **{"from": [LOG[0] - 9, LOG[1] - 5]}, before=["done:flowers"], lines=[
    ["Sugriva", "That's too heavy for one person. Let me take the other end.", 4.6],
    ["Angada", "You wanted him dead.", 3.0],
    ["Sugriva", "Yes, I did, for years. And now I'd give anything to hear him shout at me again.", 6.4],
    ["", "", 2.6],
    ["Angada", "Take that end, then.", 3.0]])
L.step("solve", "sandalwood", "Sandalwood", 4, "Carry the sandalwood to the sandy isle", area=list(LOG) + [60], entry=list(LOG))

# ------------------------------------------------ the fire
at = lambda dx, dz: [ISLE[0] + dx, ISLE[1] + dz]
L.extra("kings_pyre", "pyre", ISLE, bowl=at(5.2, -1.2), opens=["fire"], laid=["entered:laid"], gone=["done:lamps"], people=[
    ["tara", "queen", "ffffff"] + at(-1.7, -6.6), ["sugriva", "king", "ffffff"] + at(-0.2, -7.4), ["chapala", "chapala", "ffffff"] + at(1.5, -7.1), ["one", "runner", "c89a70"] + at(-3.4, -6.4),
    ["two", "runner", "a87850"] + at(-4.7, -5.4), ["three", "runner", "d8b088"] + at(3.1, -7.6), ["four", "runner", "b88860"] + at(-3.9, -7.9), ["five", "runner", "c0a080"] + at(0.6, -8.8)])
L.step("scene", "laid", "The Pyre", 5, "Go to your father", plays=["the_pyre"], at=list(ISLE), area=at(5, 2) + [8])
L.step("solve", "fire", "The Fire", 5, "Light the fire", area=at(5, 2) + [12])

# ------------------------------------------------ the river at dusk
L.extra("river_lamps", "four", (STEPS[0], WATER), places=[[STEPS[0] + x, WATER] for x in (-5.4, -3.2, -1.0, 1.2)], out=[-1, 0.35], last="Good night, Father.", before=["done:fire"], opens=["lamps"])
L.step("solve", "lamps", "Four Lamps", 6, "Set the lamps on the river", area=list(STEPS) + [16])
L.step("scene", "four_months", "Four Months", 6, "Go up the steps", plays=["four_months"], at=list(STEPS), area=list(STEPS) + [5])
L.step("scene", "plate", "The Plate", 6, "Sit down by the river", plays=["the_plate"], at=list(STEPS), area=list(STEPS) + [9])
L.d["sky"]["changes"] = [{"after": "morning", "time": "morning", "weather": "clear"}, {"after": "flowers", "time": "day", "weather": "clouds"}, {"after": "fire", "time": "dusk", "weather": "clear"}, {"after": "lamps", "time": "dusk", "weather": "clouds"}]
L.d["animals"] = [["deer", HILL[0] - 3, HILL[1] + 4, 2]] if False else []
L.card("sandyisle", "The Pyre on the Sand", "Valmiki's Ramayana", "Kishkindha Kanda 25", "In Valmiki's Ramayana Vali is carried out of the city on a litter, and the pyre is built on a sandy bank of the mountain river. Angada lights it and walks round his father, against the way of the sun, as one does for the dead. Then they all go down to the water and offer some of it to him.\n\nThe log, the lamps on the river and the memories are ours.", "kishkindha", [0.5, 0.5, 0.6], when=["done:fire"])
L.card("crownprince", "The Crown Prince", "Valmiki's Ramayana", "Kishkindha Kanda 26", "Sugriva is crowned king, and at Rama's word he makes Angada crown prince. Rama himself doesn't enter the city: he has promised his father to live in the forest for fourteen years. He waits in a cave until the rains have ended.\n\nTara and the covered plate are ours.", "kishkindha", [0.5, 0.4, 0.6], when=["done:plate"])
L.ending("The First Rain", "Four months of rain. The plate stayed where it was.", quiet=True)
L.done()
