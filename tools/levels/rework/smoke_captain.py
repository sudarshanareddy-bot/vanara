"""The Smoke Captain, chapter 4's last level: the wind's third step, five kinds of fight, Vikata, and the four roads.
Writes slice/levels/rw_smoke_captain.json and its story. Plan: /mnt/project-files/rework/plans-ch3-4.md, 6.

The map. North (+z) is up the way and up the screen; the usual camera stands south-west. Everything tall (crag, temple,
ridges that close a throat) lies north or west of where he walks; east and south stay low (Reddy, 30 and 31 Dec).

  z 300  ===== the crag, the rock temple's front looks south =====
  z 268        THE COURT: pit C under its grate, the mill beside it; two waves; VIKATA   ---- road east ---> THE GREAT FIELD (100, 250)
  z 236        the archers' line on the temple road (a whirlwind takes their arrows)           four roads, the wind goes, the ring
  z 196  ##### throat #####   pits B, 32 m apart, light each other again                        |
  z 184        (-16)  o    o  (16)                                                              v south road (100, 222): packed
  z 148        the haze: a fight in smoke that a gust parts
  z 112  ##### throat #####   pit A: one whirlwind, one cauldron
  z  70        the torch camp under the trees (east of the road): taken from above
  z  34        the burnt field: Vayu's third step, the whirl that stays
  z   6        the elders under their tree;  start (0, -10)
"""
from kit import *

S = lambda who, *words: [[who, w, max(2.6, 1.2 + len(w) * 0.058)] for w in words]
A, C = (lambda *w: S("angada", *w)), (lambda *w: S("chapala", *w))
ROAD = [[0, -12], [0, 30], [6, 60], [2, 96], [0, 128], [0, 170], [0, 200], [0, 240], [0, 258]]
EAST = [[10, 266], [50, 262], [92, 252]]
SOUTH = [[100, 246], [100, 214]]
FIELD = [100, 250]


def throat(z, gap=8):
    """Two slick ridges that leave a gap in the road and run on beyond the land's edge."""
    return [{"at": [-gap - 12, z], "to": [-120, z + 6], "wide": 12, "high": 20, "flat": 3, "step": 0, "rough": 0.8, "slick": True},
            {"at": [gap + 12, z], "to": [150, z - 4], "wide": 12, "high": 15, "flat": 3, "step": 0, "rough": 0.8, "slick": True}]


camp = [[26, 60], [36, 66], [40, 78], [30, 86], [18, 82], [14, 70]]  # crowns in a ring round the torch camp
trees = [["k_peepal", 4, 11, 10]] + [["k_mango" if i % 2 else "k_banyan", x, z, 9 + i % 3] for i, (x, z) in enumerate(camp)] + [["k_peepal", 8, 52, 9]]
tribes = [("runner", "e8c070"), ("runner", "b0563c"), ("chapala", "8a7060"), ("runner", "f0e6d6"), ("chapala", "c87850"), ("runner", "5c4a40")]
folk = []
for i in range(26):  # the host on the great field, in a wide ring that leaves the scenes their floor
    a = i * 0.2417 * math.pi
    q = 11.0 + (i * 7 % 6) * 1.7
    x, z = round(FIELD[0] + q * math.cos(a), 1), round(FIELD[1] + q * math.sin(a) * 0.85, 1)
    folk.append({"at": [x, z], "yaw": round(math.degrees(math.atan2(FIELD[0] - x, FIELD[1] - z))) % 360, "look": tribes[i % 6][0], "tint": tribes[i % 6][1], "clip": ["Idle", "Idle", "Idle_Talking"][i % 3], "when": ["camp:boss"]})
foe = lambda kind, x, z, **k: {"kind": kind, "at": [x, z], **k}
d = {
    "id": "rw_smoke_captain", "name": "The Smoke Captain", "kicker": "CHAPTER FOUR", "chapter": 4, "number": 0,
    "intro": "A rakshasa called Vikata sits in the hill people's temple. He has killed nine of them.",
    "source": "Valmiki's Ramayana, Kishkindha Kanda 40 to 44, and a side story", "goal": "Drive Vikata out of the temple",
    "seed": 406, "mix": False, "realm": "hills", "land_look": {"water": "none"}, "start": [0, -10],
    "land": {"middle": [20, 150], "half": [120, 190]},
    "sky": {"time": "evening", "weather": "clear", "own": {"mist": 0.2}, "changes": [{"after": "boss", "time": "morning", "weather": "clear"}]},
    "trail": trail(ROAD, half=2.4) + trail(EAST, half=2.2) + trail(SOUTH, half=2.6),
    "mounts": throat(112) + throat(198) + [
        {"at": [-110, 316], "to": [70, 316], "wide": 24, "high": 46, "flat": 6, "step": 8, "rough": 1.2, "slick": True},
        {"at": [-34, 240], "to": [-34, 300], "wide": 12, "high": 22, "flat": 3, "step": 6, "rough": 1.0, "slick": True}],
    "shape": [{"do": "flat", "wide": 19, "high": 0, "way": [[3, 270], [3, 271]]}],  # the court: Vikata's pillars need level ground
    "plants": [{"mix": "light", "all": True, "thick": 55}, {"mix": "clear", "wide": 30, "thick": 0, "way": [[0, 18], [0, 50]]}, {"mix": "open", "wide": 34, "thick": 40, "way": [[70, 250], [130, 250]]},
               {"mix": "clear", "wide": 22, "thick": 0, "way": [[0, 104], [0, 206]]}, {"mix": "clear", "wide": 30, "thick": 0, "way": [[-20, 268], [26, 268]]}],
    "trees": trees,
    "gift": "vayu", "grown": {"vayu": 2},
    "extras": [
        {"do": "wind", "id": "wind", "grows": [{"when": ["extra:vayu"], "step": 3}]},
        {"do": "wind_speaks", "id": "vayu", "at": [0, 34], "r": 9, "when": ["done:elders"], "gives": False, "step": 3, "opens": ["wind_given"],
         "lines": S("vayu", "That one would like to stay with you. Put it down where you need it, and go on. It will manage alone.") + [["hand", "", 0]]},
        {"do": "smoke_pits", "id": "pit_a", "pits": [[0, 112]], "clouds": [[0, 112, 10, 0]], "opens": ["first_pit"]},
        {"do": "smoke_pits", "id": "haze", "clouds": [[-4, 146, 10], [8, 154, 9]], "bite": 1.0, "until": ["done:f_haze"]},
        {"do": "smoke_pits", "id": "pits_b", "pits": [[-16, 184], [16, 184]], "clouds": [[-16, 184, 8.5, 0], [16, 184, 8.5, 1], [0, 198, 9.5]], "opens": ["two_pits"]},
        {"do": "wind_wheel", "id": "mill", "at": [-15, 272], "yaw": 150, "heavy": True},
        {"do": "smoke_pits", "id": "pit_c", "pits": [[-13, 264]], "clouds": [[-13, 264, 8, 0], [3, 270, 11]], "by": "mill", "opens": ["third_pit"]},
        {"do": "find", "id": "nine", "at": [-16, 281], "what": "diya", "tip": "Light the lamp", "says": "I'm sorry we came so late.", "tells": "Nine lamps burn for the nine dead of the hill people", "gives": {"petals": 1}},
        {"do": "overheard", "id": "small", "says": [
            {"when": ["done:first_pit", "!done:two_pits"], "at": [0, 184], "r": 26, "stuck": 60, "lines": C("I saw you put that one out. And now it's burning again.")},
            {"when": ["done:archers", "!done:third_pit"], "at": [-10, 264], "r": 16, "stuck": 60, "lines": C("The chain goes up to the mill, do you see?")}]},
    ],
    "views": [{"at": [0, 229], "half": [15, 25], "yaw": 20, "look": "behind", "shows": 20}],  # the whole temple road and its fight: long enough that the picture rests between its two turns,
    "lamps": [{"id": "slope", "name": "The Burnt Slope", "at": [-5, -8], "wake": [-3, -8]}, {"id": "camp", "name": "The Torch Camp", "at": [-6, 96], "wake": [-4, 96]},
              {"id": "haze", "name": "The Valley of Smoke", "at": [-7, 168], "wake": [-5, 168]}, {"id": "court", "name": "The Temple Road", "at": [-6, 247], "wake": [-4, 247]},
              {"id": "field", "name": "The Great Field", "at": [84, 256], "wake": [86, 255]}],
    "folk": folk,
    "litter": [["fire", 28, 73, 0], ["sack", 31, 70, 30], ["jar", 25, 76, 0], ["sack", 97, 219, 20], ["sack", 98, 220, 80], ["rope", 103, 221, 0], ["jar", 103.6, 219, 0], ["meal", 96, 221.5, 40]],
    "animals": [{"kind": "kite", "at": [0, 40], "up": -1}, {"kind": "myna", "at": [96, 240], "up": -1}, {"kind": "elephant", "at": [124, 262]}],
    "buildings": [["rock_front", 0, 293, 0, 1.0, {"wide": 20, "high": 12, "stone": "granite"}], ["rail", -22, 252, 0, 1.0, {"long": 10}], ["rail", 16, 252, 0, 1.0, {"long": 10}],
                  ["elephant_stone", -11, 287, 0.6, 0.8], ["elephant_stone", 11, 287, -0.6, 0.8], ["pillar_carved", -24, 276, 0.4, 1.0], ["pillar_carved", -24, 262, 0.4, 0.9],
                  ["pillar_carved", 22, 284, 0.4, 1.0], ["hill_shrine", -10, 20, 1.2, 0.6], ["lamp_tower", 6, 240, 0, 0.9]],
    "boss": {"takes": 180, "file": "vikata", "at": [3, 270], "burnt": 0, "ring": 14.5, "wake": 12, "lamp": "court", "goal": "Defeat Vikata", "when": ["done:f_court2"],
             "calls": "Vikata calls the men he has hired", "calls_none": "Vikata calls, and no one is left to answer"},
    "tasks": [
        staged("ch4_elders", "elders", "The Elders", "Speak with the elders", [0, 6, 8], [0, 6], -90),
        {"type": "solve", "id": "wind_given", "title": "Vayu", "goal": "Go down to the whirls of ash", "area": [0, 34, 8], "entry": [0, 26], "main": True, "after": "elders", "takes": 15},
        {"type": "fight", "id": "f_camp", "title": "The Torch Camp", "goal": "Take the torch camp. The trees stand close", "area": [27, 73, 15], "main": True, "after": "wind_given", "guards": [
            foe("captain", 28, 71), foe("warrior", 24, 76), foe("brute", 29, 79), foe("archer", 34, 73), foe("scout", 22, 68, lookout=True)]},
        {"type": "solve", "id": "first_pit", "title": "The First Pit", "goal": "Set a whirlwind on the pit and tip its cauldron", "area": [0, 112, 9], "entry": [0, 98], "main": True, "after": "f_camp", "takes": 40},
        {"type": "fight", "id": "f_haze", "title": "The Valley of Smoke", "goal": "Part the smoke and fight what hides in it", "area": [2, 150, 16], "main": True, "after": "first_pit", "guards": [
            foe("stalker", -6, 144), foe("stalker", 9, 156), foe("warrior", 0, 150), foe("sorcerer", 6, 160), foe("scout", -2, 156), foe("warrior", 10, 148)]},
        {"type": "solve", "id": "two_pits", "title": "Two Pits", "goal": "Put out both pits before one lights the other", "area": [0, 184, 20], "entry": [0, 172], "main": True, "after": "f_haze", "takes": 70},
        {"type": "fight", "id": "archers", "title": "The Temple Road", "goal": "Break the archers' line. A whirlwind takes their arrows", "area": [0, 234, 14], "main": True, "after": "two_pits", "guards": [
            foe("archer", -7, 240), foe("archer", -2.5, 242), foe("archer", 2.5, 242), foe("archer", 7, 240), foe("warrior", -3, 233), foe("warrior", 3, 233), foe("brute", 0, 229)]},
        {"type": "solve", "id": "third_pit", "title": "The Pit under the Grate", "goal": "Turn the mill with a steady wind, then tip the cauldron", "area": [-13, 264, 8], "entry": [-4, 256], "main": True, "after": "archers", "takes": 50},
        {"type": "fight", "id": "f_court", "title": "The Court", "goal": "Clear the temple court", "area": [3, 270, 15], "main": True, "after": "third_pit", "awake": 3.0, "guards": [
            foe("captain", 3, 274), foe("warrior", -2, 271), foe("warrior", 8, 271), foe("ghoul", 0, 278), foe("ghoul", 6, 278)]},
        {"type": "fight", "id": "f_court2", "title": "The Court", "goal": "More come out of the temple", "area": [3, 272, 16], "main": True, "after": "f_court", "late": True, "awake": True, "guards": [
            foe("brute", 0, 284), foe("stalker", -5, 282), foe("sorcerer", 6, 286), foe("archer", -9, 283), foe("archer", 12, 283)]},
        staged("ch4_vikata_beaten", "beaten", "Vikata", "", [3, 270, 14], [3, 270], 0, after="boss"),
        staged("ch4_four_roads", "four_roads", "Four Roads", "Go down to the great field", [*FIELD, 12], FIELD, 180, after="beaten"),
        staged("ch4_wind_goes", "wind_goes", "The Wind Goes Too", "", [*FIELD, 14], FIELD, 180, after="four_roads"),
        staged("ch4_ring", "ring", "The Ring", "", [*FIELD, 14], FIELD, 180, after="wind_goes"),
        staged("ch4_packed", "packed", "Packed for the Road", "Go to the start of the south road", [100, 222, 9], [100, 222], 180, after="ring"),
    ],
    "ending": {"title": "THE SMOKE CAPTAIN", "text": "", "page": "The Smoke Captain", "says": ""},
}
story = {"about": d["name"], "cast": {}, "talks": [], "barks": [
    {"id": "b_vikata", "when": ["stage:boss"], "who": "vikata", "says": "So you're Vali's boy. My man at the gate told you to ask your father about his friends. Did you?", "now": True},
    {"id": "b_answer", "when": ["said:b_vikata"], "who": "angada", "says": "I did. He didn't believe me.", "now": True},
    {"id": "b_heard", "when": ["said:b_answer"], "who": "vikata", "says": "That's what I heard.", "now": True}]}
if __name__ == "__main__":
    write(d, story)
