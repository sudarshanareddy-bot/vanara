"""The Road of the Wounded, first part: the worst night, and Hanuman's leap to the mountain of herbs.  python3 tools/levels/rework/road_1.py
Scene: tools/stage/ch10_road.py road_alive. The flight: slice/extras/herb_flight.gd. Valmiki's Ramayana, Yuddha Kanda 74."""
from kit import *

ID = "rw_road_1"


def raid(id, title, goal, at, after, guards, more, r=10, **k):
    return {"type": "fight", "id": id, "title": title, "goal": goal, "area": [*at, r], "entry": list(at), "main": True, "awake": True, "late": bool(after), "clear": [[*at, r]], **({"after": after} if after else {}),
            "guards": [{"kind": g, "at": [x, z], "lookout": False, "strolls": False} for g, x, z in guards], "more": more, **k}


def champ(id, file, title, goal, at, before, lore, ring, lamp):
    """As in tools/levels/fights.py."""
    return {"type": "champion", "id": id, "title": title, "goal": goal, "area": [*at, 8], "entry": list(at), "main": True, "clear": [[*at, ring + 1]], "boss": {"file": file, "at": list(at), "ring": ring, "wake": 9.0, "burnt": 0, "lamp": lamp}, "done": {"title": "", "lore": lore}}
AT = [20, 6]
d = {"format": 1, "id": ID, "name": "The Road of the Wounded", "kicker": "CHAPTER TEN", "chapter": 10, "number": 85, "seed": 1084, "mix": False, "realm": "shore",
     "intro": "Indrajit has shot from the empty sky with the weapon of Brahma. Only two are still walking.", "goal": "Find Jambavan among the fallen",
     "source": "Valmiki's Ramayana, Yuddha Kanda 73 and 74", "land": {"middle": [2, -42], "half": [38, 82]}, "start": [0, -104], "player": "hanuman", "trail": trail([[0, -107, 0, 2], [4, -84, 0, 2], [-4, -58, 0, 2], [3, -30, 0, 2], [0, -6, 0, 3], AT + [0, 3]], half=2.4),
     "meadows": [[4, -84, 11], [-5, -58, 13], [3, -30, 13], [0, 2, 14], AT + [9]], "land_look": {"water": "sea", "level": -1.9, "bed": -7.0, "deep": [0.01, 0.055, 0.085], "shallow": [0.05, 0.2, 0.2], "side": "x", "sand": 0.35, "dread": 0.4, "grass": 0.5, "thin": 0.6, "dead": 0.3},
     "sky": {"time": "night", "weather": "clear"},
     "lamps": [{"id": "watch", "name": "The Last Watch", "at": [-3.5, -102], "wake": [-1.5, -101]}, {"id": "mid", "name": "Among the Fallen", "at": [-9, -44], "wake": [-7, -44]}, {"id": "field", "name": "The Silent Field", "at": [-5, -6], "wake": [-3, -5]}],
     "pieces": [{"kind": "fire", "id": "t%d" % i, "look": look, "lit": True, "at": at} for i, (look, at) in enumerate([("torch", [3.5, -96]), ("basket", [10, -88]), ("torch", [-1, -72]), ("basket", [-14, -62]), ("basket", [4, -52]), ("torch", [-3, -42]), ("basket", [12, -36]), ("basket", [-8, -24])])],
     "extras": [{"do": "battlefield", "id": "war", "at": [0, -56], "far": 48.0, "tall": 14, "low": 70, "bare": [[4, -84, 9], [-5, -58, 10], [3, -30, 11.5], [0, 2, 12], [0, -104, 5]]},
                {"do": "herb_flight", "id": "flight", "at": AT, "yaw": 90, "who": "hanuman", "when": ["done:alive"], "size": 4.0, "opens": ["leap"], "says": {}}],
     "tasks": [
               raid("robbers", "Torches That Don't Belong to Us", "Drive them away from the wounded", [4, -84], None, [("warrior", 6, -80), ("scout", 1, -81), ("scout", 8, -85)],
                    [[1, [["shield", 4, -76], ["warrior", 9, -78], ["ghoul", -2, -78]], "More torches are coming across the field!", 0.25]], intro="Nobody else can stand up. Hanuman walks over the field with Vibhishana to see who is still breathing. Others are walking there too."),
               raid("bow", "They Are Looking for Rama", "Protect the sleeping brothers", [-5, -58], "robbers", [("captain", -6, -53), ("archer", -12, -52), ("shield", 0, -54), ("ghoul", -10, -60)],
                    [[1, [["stalker", -12, -64], ["stalker", 3, -62], ["warrior", -5, -48]], "They come out of the dark on both sides!", 0.25], [1, [["brute", -5, -48], ["ghoul", 2, -52], ["ghoul", -11, -54]], "He is as big as a door, and he goes straight for the wounded", 0.25]], intro="They turn over one fallen man after another and hold a torch to his face.", r=11),
               champ("counter", "s_shavaka", "Who Counts the Dead", "Defeat Shavaka before he finds Rama", (3, -30), "alive", "Ravana will hear nothing tonight. And somewhere in the dark an old voice is calling.", ring=10.5, lamp="mid") | {"after": "bow"},
               staged("road_alive", "alive", "Is Hanuman Alive", "Go to the torch", [0, 2, 9], [0, 0], 0, entry=[0, -3], clear=[[0, 4, 10]]) | {"after": "counter"},
               {"type": "solve", "id": "leap", "title": "To the North", "kicker": "CHAPTER TEN", "goal": "Leap to the north", "area": AT + [7], "entry": AT, "after": "alive", "main": True, "player": "hanuman",
                "intro": "There is time until sunrise.", "clear": [AT + [8]]}],
     "allies": [], "folk": []}
for t in d["tasks"]:
    t.pop("before", None), t.setdefault("kicker", "CHAPTER TEN")
d["ending"] = {"title": "THE MOUNTAIN OF HERBS", "text": "He takes the whole mountain with him.", "page": "The Road of the Wounded", "kicker": "The Road of the Wounded", "says": "He takes the whole mountain with him."}
story = {"about": d["name"], "cast": {}, "talks": [], "barks": []}

if __name__ == "__main__":
    write(d, story)
    print(ID)
