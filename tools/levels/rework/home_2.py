"""The Lamps of Ayodhya, part 2: home through the air. The deck of the flying chariot (slice/extras/sky_deck.gd): he walks about,
leans over the rail and finds the places of the whole game again, very small. Three short scenes at the rail in front."""
from kit import *

ALL = []


def one(who, x, z, face, clip="Idle", **more):
    ALL.append({"who": who, "at": [x, z], "face": face, "clip": clip, **more})


one("rama", 0.5, 6.2, 0, "Rail"); one("sita", -0.5, 6.2, 0, "Rail"); one("lakshmana", 2.0, 5.5, 0); one("nala", -2.1, 5.9, 0)
one("hanuman", 3.3, 5.6, 0); one("sugriva", -3.5, 4.4, -90); one("vibhishana", 3.6, 1.6, 90); one("laghu_lame", -3.3, 1.0, -90)
one("jambavan", 2.6, -3.6, 200, "Sit"); one("chapala", -2.6, -4.2, 160, "Idle")

FRONT = [-0.9, 3.4, 1.9]
sights = [
    {"at": 0, "who": "vibhishana", "name": "Vibhishana", "says": "From up here one can't see what is broken. I'll remember it like this, and then I'll go back and mend it.", "secs": 5.8},
    {"at": 330, "call": "Angada, come and look at it from up here!", "who": "nala", "name": "Nala", "says": "Look how thin it is! And the whole army walked over that.", "secs": 4.2},
    {"at": 990, "x": 14, "call": "The shore! Look, there it is!", "who": "laghu_lame", "name": "Laghu", "says": "That's our camp. You can still see where the fires were.", "secs": 4.0},
    {"at": 1150, "x": 70, "call": "Come over here, my boy. There is a mountain you should see.", "who": "jambavan", "name": "Jambavan", "says": "That's the mountain Hanuman leapt from. It has been a little lower ever since.", "secs": 4.8},
    {"at": 1400, "x": -90, "call": "Angada! On this side!", "who": "chapala", "name": "Chapala", "says": "Somewhere under those hills there's a golden garden, and nobody would ever guess it.", "secs": 4.8},
    {"at": 2020, "x": -95, "call": "There it is. Come and stand here with me.", "who": "sugriva", "name": "Sugriva", "says": "That's my hill. I used to sit up there in the evening and count the lights in the city.", "secs": 5.0},
    {"at": 2250, "x": 6, "call": "I can see lights! No, roofs!", "who": "laghu_lame", "name": "Laghu", "says": "I can see our roof! No, wait. That's the palace.", "secs": 4.0},
]


def above(id_, title, goal, after):
    return staged("ch11_above_" + id_, "above_" + id_, title, goal, FRONT, [0, 0], 0, after=after, room=14.0)


def fly(id_, title, goal, after):
    return {"type": "solve", "id": id_, "title": title, "goal": goal, "area": [0, 0, 9], "entry": [0, 3], "main": True, **({"after": after} if after else {})}


d = {"id": "rw_home_2", "number": 100, "name": "The Lamps of Ayodhya", "kicker": "CHAPTER ELEVEN", "intro": "The flying chariot, over the sea. There is room in it for everybody.", "goal": "Look down over the rail",
     "chapter": -1, "seed": 29, "realm": "garden", "source": "Valmiki's Ramayana, Yuddha Kanda 123",
     "land": {"middle": [0, 0], "half": [30, 34]}, "country": {"hills": 0.0, "places": []}, "scatter_hills": False,
     "land_look": {"dread": 0.0, "life": False, "thin": 0.0}, "town": True, "at_rest": True, "courts": [[0, 0, 30, 34]],
     "start": [0, -4.5], "passage": {"walk": False}, "trail": [[0, -5, 0, 5, 3.0]],
     "limits": [{"off": ["double", "dash", "climb", "trees"], "why": "The chariot flies high, and the rail is low"}],
     "sky": {"time": "morning", "weather": "clear", "changes": []},
     "buildings": [],
     "extras": [{"do": "sky_deck", "id": "deck", "at": [0, 0], "sights": sights, "stops": [
                    {"at": 480, "after": [], "opens": "fly_1"},
                    {"at": 1658, "after": ["done:above_bridge"], "opens": "fly_2"},
                    {"at": 2158, "after": ["done:above_cave"], "opens": "fly_3"}]},
                {"do": "street_life", "id": "life", "at": [0, 0], "people": ALL}],
     "tasks": [fly("fly_1", "Over the sea", "Look down over the rail", ""), above("bridge", "From above", "Go forward to Rama and Sita", "fly_1"),
               fly("fly_2", "Over the hills", "Look down over the rail", "above_bridge"), above("cave", "The cave of the rains", "Go forward to Rama and Sita", "fly_2"),
               fly("fly_3", "Nearly home", "Look down over the rail", "above_cave"), above("home", "Kishkindha", "Go forward to Rama and Sita", "fly_3")]}
write(d)
