"""The Road of the Wounded, first part: the worst night, and Hanuman's leap to the mountain of herbs.  python3 tools/levels/rework/road_1.py
Scene: tools/stage/ch10_road.py road_alive. The flight: slice/extras/herb_flight.gd. Valmiki's Ramayana, Yuddha Kanda 74."""
from kit import *

ID = "rw_road_1"
AT = [20, 6]
d = {"format": 1, "id": ID, "name": "The Road of the Wounded", "kicker": "CHAPTER TEN", "chapter": 10, "number": 85, "seed": 1084, "mix": False, "realm": "shore",
     "intro": "Indrajit has shot from the empty sky with the weapon of Brahma. Only two are still walking.", "goal": "Leap to the mountain of herbs",
     "source": "Valmiki's Ramayana, Yuddha Kanda 73 and 74", "land": {"middle": [2, 2], "half": [38, 38]}, "start": [0, -3], "trail": trail([[0, -6, 0, 3], AT + [0, 3]], half=2.4),
     "meadows": [[0, 2, 14], AT + [9]], "land_look": {"water": "sea", "level": -1.9, "bed": -7.0, "deep": [0.01, 0.055, 0.085], "shallow": [0.05, 0.2, 0.2], "side": "x", "sand": 0.35, "dread": 0.4, "grass": 0.5, "thin": 0.6, "dead": 0.3},
     "sky": {"time": "night", "weather": "clear"},
     "lamps": [{"id": "field", "name": "The Silent Field", "at": [-5, -6], "wake": [-3, -5]}],
     "extras": [{"do": "herb_flight", "id": "flight", "at": AT, "yaw": 90, "who": "hanuman", "when": ["done:alive"], "size": 4.0, "opens": ["leap"], "says": {}}],
     "tasks": [staged("road_alive", "alive", "Is Hanuman Alive", "Go to the torch", [0, 2, 9], [0, 0], 0, entry=[0, -3], clear=[[0, 4, 10]]),
               {"type": "solve", "id": "leap", "title": "To the North", "kicker": "CHAPTER TEN", "goal": "Leap to the north", "area": AT + [7], "entry": AT, "after": "alive", "main": True, "player": "hanuman",
                "intro": "There is time until sunrise.", "clear": [AT + [8]]}],
     "allies": [], "folk": []}
d["ending"] = {"title": "THE MOUNTAIN OF HERBS", "text": "He takes the whole mountain with him.", "page": "The Road of the Wounded", "kicker": "The Road of the Wounded", "says": "He takes the whole mountain with him."}
story = {"about": d["name"], "cast": {}, "talks": [], "barks": []}

if __name__ == "__main__":
    write(d, story)
    print(ID)
