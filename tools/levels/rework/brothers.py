"""Brother Against Brother: the gate hall, a mother and her child under the brothers' fight, the bowstring, the field."""
from kishkindha import *

L = Level("brothers", 2, "Brother Against Brother", [(0, 2, 7), (0, 22, 6), (0, 50, 7), (0, 98, 7), (0, 120, 6), (0, 146, 9), (0, 156, 4), (0, 178, 0), FIELD + (10,)], number=8, realm="garden", sky=("evening", "clear"),
          source="Valmiki's Ramayana, Kishkindha Kanda 14 to 24", intro="Sugriva has come back to the gate, and he is shouting for a fight.", goal="Reach your father", grown={"ashvins": 3})
land(L, slick=True)
L.d["start"] = [0, 0]
for side in (-1, 1):
    houses(L, side, [-15, -6, 3], 3 + side)
    houses(L, side, [36.5, 45.5, 103.5, 112.5], 2, off=18.5)  # the back of the side lanes
houses(L, -1, [12, 21, 30, 52, 61, 70, 79, 88, 97, 119, 128, 137, 146], 1)
houses(L, 1, [12, 21, 30, 52, 61, 70, 79, 88, 97, 119, 128], 6)
houses(L, 1, [137], 4, off=17)
L.d["buildings"].append(["pillared_hall", 13, 147, math.pi / 2, 1.0, {"bays": [2, 2], "high": 4.4, "stone": "granite"}])
L.keep.append([13, 147, 7])
L.extra("brothers", "fight", CRAG, face=[0, 40], until=["done:gatehouse"])
L.extra("twin_grows", "ends", ends=["done:twin_goes"])
L.lamp("palace", "The Palace Steps", 0, 5, 3)
L.lamp("cart", "The Street of the Carts", 2, 4.6, 5)
L.lamp("gate", "The Gate Square", 4, 4.6, 2)
L.view("behind", (0, 70), (9.5, 92), yaw=0, shows=16, tilt=4.5, high=3.0)
L.view("behind", (0, 184), (12, 22), yaw=0, shows=15, tilt=6, high=2.6, when=["done:twin_goes"])

L.step("scene", "hall", "The Gate Hall", 0, "Speak with your father", plays=["gate_hall_1", "gate_hall_ask", "gate_hall_2"], area=[0, 0, 9])

# ------------------------------------------------ the streets
L.extra("fallen_beam", "beam", (0, 42), wide=10)
L.extra("shelter_cart", "cart", (0, 62), to=[0, 86], every=1.0, wide=5)
L.extra("street_gate", "inner_gate", (0, 108), wide=14, waves=[[0.25, [["scout", -9, 103], ["scout", 9, 103], ["warrior", -9, 105]]], [0.8, [["warrior", 9, 104], ["archer", 9, 102]]]])
L.extra("wedged_rock", "rock", (0, 131), wide=13, rolls=13)
way = [[0, 30], [0, 38], [0, 46], [0, 58], [0, 91], [0, 101], [0, 113.5], [0, 126], [0, 137], [3, 144], [6.2, 147]]
L.gone("mother", "entered:gatehouse")
L.step("escort", "gatehouse", "The House of Stone", 1, "Take the mother and her child to the gatehouse", name="Mother", look="chapala", tint="d0a878", at=[0, 22], path=way, pace=2.9, child=True, hp=140.0,
       asks="Please, help us! I can't run fast enough with him.", answer="The gatehouse is made of stone, you'll be safe there. Stay close to me.", begin="Take them with you", danger="Rakshasas! Behind us!", waits="Wait, please! I can't keep up!",
       thanks="Thank you. Now go, your father's still out there.",
       stops=[{"at": 2, "by": "beam"}, {"at": 4, "by": "cart"}, {"at": 6, "by": "inner_gate"}, {"at": 8, "by": "rock"}],
       waves=[{"at": 2, "guards": [["scout", -2, 54], ["scout", 3, 56]]}, {"at": 5, "guards": [["warrior", -3, 100], ["archer", 4, 103]]},
              {"at": 8, "guards": [["warrior", -1.5, 143], ["brute", 1, 145], ["warrior", 2.5, 142]]}, {"at": 9, "guards": [["scout", -10, 144], ["warrior", -11, 147], ["archer", 9, 139], ["warrior", 10, 141]]}],
       clear=[[0, z, 7] for z in range(20, 152, 9)], sky={"time": "dusk", "weather": "clouds"})
L.step("scene", "twin_goes", "Only His Son", 6, "Go to the city gate", plays=["twin_goes"], area=[0, 156, 5])
L.d["pieces"].append({"kind": "gate", "id": "city", "at": [0, GATE + 3.4], "yaw": 180, "wide": 6.4, "tall": 7, "when": ["done:twin_goes"], "stay": -1})
L.d["limits"] = [{"at": [0, 66], "half": [60, 84], "yaw": 0, "off": ["climb", "double", "trees"], "why": "The whole city shakes under the brothers. No wall gives a hold", "until": ["done:twin_goes"]},
                 {"at": [0, 160], "half": [32, 11], "yaw": 0, "off": ["climb", "double", "trees", "power"], "why": "The stone of the city gate is polished smooth", "until": ["done:twin_goes"]}]
L.d["keeps"] = [{"id": "gatehouse", "at": [0, 186]}]
L.step("reach", "silence", "The Silence", 7, "Run to your father", area=[0, 186, 5], entry=[0, 170])
L.step("scene", "words", "The Field", 8, "Go to your father", plays=["the_reason", "garland_1", "garland_walk", "garland_2", "the_goodbye"], at=list(FIELD), turn=-90, area=list(FIELD) + [15])
L.card("tarawarns", "Tara Knew", "Valmiki's Ramayana", "Kishkindha Kanda 15", "In Valmiki's Ramayana it is Tara who sees the danger. Angada's scouts had told him that Sugriva had made friends with two princes of Ayodhya, and he told his mother. She begs Vali to make peace.\n\nVali trusts Rama's good name, and goes. He only wants to break his brother's pride.", "kishkindha", [0.5, 0.4, 0.6], when=["done:hall"])
L.card("ramaanswer", "Was It Just?", "Valmiki's Ramayana", "Kishkindha Kanda 17 and 18", "Vali asks Rama what wrong he ever did to him, and says that he would have brought Sita home in a day. Rama answers that Vali drove out his brother and took his brother's wife while he was still alive.\n\nVali accepts the answer. Readers have argued about it for two thousand years, and the poem lets both of them speak.", "search", [0.5, 0.5, 0.6], when=["done:words"])
L.ending("The King Is Dead", "He asked for nothing for himself. He asked them to be good to his son.", quiet=True)
L.done()
