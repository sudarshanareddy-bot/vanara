"""Brother Against Brother: the gate hall, the streets under the brothers' fight, the bowstring, the field."""
from kishkindha import *

L = Level("brothers", 2, "Brother Against Brother", [(0, 0, 7), (0, 26, 6), (0, 50, 7), (0, 96, 7), (0, 118, 6), (0, 146, 9), (0, 178, 0), (0, 200, 10)], number=8, realm="garden", sky=("evening", "clouds"),
          source="Valmiki's Ramayana, Kishkindha Kanda 14 to 24", intro="Sugriva has come back to the gate, and he is shouting for a fight.", goal="Reach your father", grown={"ashvins": 3})
land(L)
houses(L, -1, [12, 21, 30, 52, 61, 70, 79, 88, 97, 118, 127], 1)
houses(L, 1, [12, 21, 30, 52, 61, 70, 79, 88, 97, 118, 127], 6)
L.extra("brothers", "fight", CRAG, face=[0, 40], until=["done:gatehouse"])
L.lamp("palace", "The Palace Steps", 0, 5, 3)
L.view("behind", (0, 70), (9, 88), yaw=0, shows=15, tilt=3, high=3.2)
L.step("reach", "x", "x", 5, "Go")
L.ending("The King Is Dead", "", quiet=True)
L.done()
