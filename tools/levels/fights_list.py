"""What fights.py adds, level by level."""
from fights import PARRY, band, camp, champ, fight, g, key, party, siege


def line(id, title, goal, at, before, frm, to, kinds, need, r=10, entry=None, most=4, wide=12, **k):
    """Two sides push against each other; each foe he brings down moves the front on (slice/tasks/line.gd)."""
    return {"type": "line", "id": id, "title": title, "goal": goal, "area": [*at, r], "entry": list(entry or frm), "main": True, "before": before, "from": list(frm), "to": list(to), "wide": wide, "kinds": kinds.split(), "most": most, "need": need, **k}


PARTY = ["soldier", "scout", "hillman1", "hillman2", "bear"]


def troop(id, x, z, yaw, files, rows, when, does="stand", then=(), **k):
    """Some dozens of the search party, only to be seen (slice/extras/host.gd)."""
    return {"id": id, "at": [x, z], "yaw": yaw, "files": files, "rows": rows, "gap": 2.0, "loose": 1, "who": PARTY, "when": when, "does": does, "then": list(then), **k}


# The Honey Grove is written as its screen shows it, right and up in metres from the gate
def S(u, v):
    return [round((v - u) * 0.70710678, 2), round((v + u) * 0.70710678, 2)]



def host(troops, plain, clear=()):
    """An army, only to be seen (docs/MAKING-LEVELS.md, "A whole army")."""
    return {"do": "host", "id": "army", "at": [0, 0], "plain": plain, "clear": [list(c) for c in clear], "flights": [], "troops": troops}


def block(id, x, z, yaw, does="stand", files=16, rows=8, when=(), then=(), **k):
    return {"id": id, "at": [x, z], "yaw": yaw, "files": files, "rows": rows, "gap": 1.5, "loose": 0.6, "flags": 1, "does": does, "when": list(when), "then": [dict(t) for t in then], **k}


WAVE = "[s_gift]  Send a wave along the sand. It sweeps away everybody in its path"
FOES = ["r_warrior", "r_shield", "r_pike"]

# Why each leader stands there: what he calls when Angada comes near. fights.py writes it into the story of the level.
CALLS = {
    "lane_post": ("rw_fire_grove", "leader", "There's the boy who put our fire out! Don't let him through!"),
    "foot_post": ("rw_harvest_lamp", "leader", "Nobody goes up to that lamp tonight. Let them all think the city has fallen."),
    "quay_men": ("rw_river_sails", "leader", "No boat leaves this quay without paying us. And you don't look like you're going to pay."),
    "road_raid": ("rw_march", "leader", "Tails and no armour! That's the prince's army? Send them home!"),
    "steps_men": ("rw_brothers", "leader", "The king's outside and the guards are on the wall. Take whatever you can carry!"),
    "wheel_men": ("rw_two_doors", "leader", "Who's turning those wheels? Get away from there! That gold is ours!"),
    "bell_men": ("rw_two_doors", "leader", "He's through the second court! Everybody, over here!"),
    "gate_hill": ("rw_four_months", "leader", "There they are, and all their rice with them. Up the hill, before the water takes it!"),
    "raft_men": ("rw_four_months", "leader", "We've got the only dry ground on this side. Go and swim somewhere else!"),
    "second_watch": ("rw_drowned_fort", "leader", "He made lightning hit the pillar! Don't let him get to the next two!"),
    "last_wall": ("rw_drowned_fort", "leader", "This is the last gate. If he opens it, the whole valley comes in!"),
    "paid_men": ("rw_stranger", "leader", "We were paid to keep the door behind him shut. So that's what we'll do."),
    "bear_raid": ("rw_march", "leader", "The bears are behind him. Get past the prince and take them back!"),
    "summit_raid": ("rw_march", "leader", "If that fire burns, every army in the south comes here. Put out his torch!"),
    "bar_men": ("rw_two_doors", "leader", "This road is closed. Nobody goes near that temple until we've carried the gold out."),
    "tower_watch": ("rw_drowned_fort", "leader", "Keep him off the tower! As long as that gate stays shut, nobody can throw us out."),
    "gorge_post": ("rw_march", "leader", "So you're the one who opened our cages. Those bears were worth a lot of gold."),
    "landing_camp": ("rw_river_sails", "leader", "That was our chain you broke. Nobody takes a boat down this river without paying us."),
    "spring_guard": ("rw_falling_water", "r_captain", "If this river runs again, they'll all live to reach the sea. Stop him!"),
    "cliff_low": ("rw_hanumans_leap", "r_captain", "The king wants that old bird dead. It sees too much from up there."),
    "signal_camp": ("rw_hanumans_leap", "r_captain", "Look how big he is! Light the signal! They have to know in Lanka!"),
    "rope_cutters": ("rw_waiting_fires_1", "r_captain", "Cut every rope on this cliff. Nothing may burn here tonight."),
    "cove_post": ("rw_waiting_fires_1", "r_captain", "There he is, the one with the torch! Into the water with him!"),
    "palm_camp": ("rw_stolen_shadows", "r_captain", "We'll wait here until it's dark, and then we open the beach from behind."),
    "tide_guard": ("rw_stolen_shadows", "r_captain", "She's feeding. Nobody goes near the water."),
    "dune_post": ("rw_waiting_fires_1", "r_captain", "The king wants this coast dark. Put that light out!"),
    "dune_guard": ("rw_waiting_fires_4", "r_captain", "The one who burned our city is flying home. He isn't going to find a light here."),
    "beach_watch": ("rw_stolen_shadows", "r_captain", "You burned our boats! How are we supposed to get home now?"),
}

LEVELS = {
    # ------------------------------------------------------------ Chapter 1
    "rw_fire_grove": {
        "steps": [
            fight("lane_post", "The Lane Guards", "Defeat the leader and his men on the lane", (-14, 107), "t_wall",
                  [g("captain", -15, 108, 60, 100), g("warrior", -13, 111, 90), g("scout", -13, 103, 90)], r=7, entry=[-4, 106], how=[PARRY],
                  more=[[1, [["warrior", -18, 105], ["archer", -19, 110]], "Two more come down the lane!", 0.15]]),
            champ("gate_guard", "s_bhara", "The Gate Guard", "Defeat Bhara, who holds the gate", (0, 157), "t_gate", "The biggest of the hunters gives up. One of them still has the key."),
            key("gate_key", "The Key of the Gate", "Take their leader's key", (0, 158), "t_gate", "The gate is open", "The key turns, and the great leaves swing back."),
        ],
        # no "keeps": the river is 40 m wide and deep, who swims far round gets past the gate; nothing begins there before the key's step
        "pieces": [{"kind": "gate", "id": "grove_gate", "at": [0, 175.5], "yaw": 180, "stay": -1, "tall": 7, "wide": 4.4, "when": ["done:gate_key"]},
                   {"kind": "block", "id": "grove_wall_a", "at": [6.7, 176], "yaw": 180, "wide": 7.6, "deep": 1.4, "high": 7},
                   {"kind": "block", "id": "grove_wall_b", "at": [-6.7, 176], "yaw": 180, "wide": 7.6, "deep": 1.4, "high": 7}],
        "mounts": [{"at": [s * 17, 176], "to": [s * 95, 180], "wide": 8, "high": 13, "flat": 2, "step": 0, "rough": 0.8, "slick": True} for s in (1, -1)],
        "limits": [{"at": [0, 176], "half": [14, 4], "off": ["climb"], "why": "The wall is polished smooth"}],
        "waves": {"road": [[1, [["warrior", 0, 38], ["scout", 4, 37], ["shield", -4, 37]], "More hunters come out of the smoke!", 0.2]], "torches": [[1, [["warrior", -16, 42], ["scout", -22, 42], ["warrior", -19, 44]], "Two more with torches!", 0.2]]},
        "change": {"gate": {"goal": "Defeat the leader who keeps the key of the gate", "guards": [g("warrior", -4, 153), g("scout", 5, 155), g("captain", 0, 162, 180, 220), g("archer", 6, 164), g("brute", -6, 161)],
                            "more": [[2, [["warrior", -7, 166], ["scout", 7, 166], ["shield", 3, 168]], "More of them come from the gate!", 0.2]]}},
    },
    "rw_harvest_lamp": {
        "waves": {"lane_b": [[1, [["captain", 14, 108], ["warrior", 16, 107], ["scout", 12.5, 106]], "Their leader comes down the lane!", 0.25]]},
        "steps": [
            fight("foot_post", "The Men at the Foot of the Hill", "Defeat the leader and his men who bar the way up", (3, 112), "keeper",
                  [g("captain", 4, 117, 180), g("warrior", 0, 114, 180), g("warrior", 7, 113, 180), g("archer", 5, 121, 180)], r=9, entry=[1, 100], how=[PARRY],
                  more=[[2, [["shield", 2, 121], ["scout", 8, 119]], "They call down the rest of their men!", 0.2]]),
            champ("oil_chief", "s_kanka", "The Chief of the Oil Thieves", "Defeat Kanka before he puts the lamp out", (30, 196), "lights", "Nobody is left on this hill who wants it dark.", ring=10, wake=12.0),
        ],
        "lamps": [{"id": "lane_end", "name": "The end of the street", "at": [-3.5, 96], "wake": [0, 96]}],
    },
    "rw_forbidden_hill": {"waves": {"cutters": [[2, [["captain", 41, 65], ["shield", 39, 66], ["scout", 42, 62]], "The leader of the woodcutters comes with his own axe!", 0.25]]}, "steps": [champ("snare_setter", "s_jalaka", "The Snare Setter", "Defeat Jalaka, who set the snares", (38, 64), "crossing", "Nobody on this side of the gorge can stop you now.", ring=10)], "lamps": [{"id": "sala", "name": "Below the woodcutters' camp", "at": [21, 41], "wake": [23, 39]}]},
    # ------------------------------------------------------------ Chapter 2
    "rw_brothers": {
        "steps": [
            fight("steps_men", "Looters on the Palace Steps", "Drive the looters away from the palace", (0, 8), "gatehouse",
                  [g("captain", 0, 12, 180), g("warrior", -4, 10, 180), g("warrior", 4, 10, 180), g("scout", -2, 15, 180), g("archer", 4, 17, 180)], r=9, entry=[0, 0], late=True, awake=True, how=[PARRY],
                  more=[[2, [["warrior", -5, 20], ["shield", 0, 21], ["scout", 5, 20]], "More of them come running up the street!", 0.25], [1, [["brute", 0, 21], ["scout", -4, 20], ["scout", 4, 20]], "The biggest one has the king's own door on his back!", 0.25]]),
            fight("gate_square", "The Square before the Gate", "Drive the looters off the square", (0, 151), "twin_goes",
                  [g("captain", 0, 155, 180), g("shield", -4, 154, 180), g("warrior", 4, 154, 180), g("scout", 6, 151, 200), g("archer", -4, 157, 160)], r=9, entry=[1, 145], late=True, awake=True,
                  more=[[2, [["warrior", -5, 156], ["warrior", 5, 156], ["stalker", 0, 158]], "They drop their sacks and come all at once!", 0.25]]),
            champ("looter_king", "s_grasa", "The King of the Looters", "Defeat Grasa, who leads the looters", (0, 152), "twin_goes", "Without him they drop what they stole and run.", ring=7.5, wake=9.5),
        ],
        "change": {"gatehouse": {"hp": 190.0, "waves": [
            {"at": 1, "guards": [["warrior", -3, 46], ["scout", 3, 47]]},
            {"at": 2, "guards": [["scout", -2, 54], ["scout", 3, 56], ["warrior", 0, 57]]},
            {"at": 5, "guards": [["captain", -3, 101], ["warrior", 1, 103], ["scout", 3, 101], ["archer", 4, 103]]},
            {"at": 8, "guards": [["warrior", -1.5, 143], ["brute", 1, 145], ["warrior", 2.5, 142]]},
            {"at": 9, "guards": [["scout", -5.5, 145], ["warrior", -6, 148], ["archer", 7, 139], ["warrior", 7, 141], ["captain", -3, 149]]}]}},
    },
    "rw_two_doors": {
        "steps": [
            fight("wheel_men", "They Heard the Wheels", "Drive the robbers out of the first court", (0, 38), "galleries",
                  [g("captain", 1, 42, 180), g("warrior", -3, 41, 180), g("scout", 4, 39, 180), g("shield", -1, 44, 180), g("archer", 4, 46, 180)], r=8, entry=[0, 30], late=True, awake=True,
                  more=[[2, [["warrior", -3, 46], ["stalker", 3, 46], ["scout", 0, 47]], "Three more come down the temple road!", 0.25], [1, [["brute", 0, 47], ["warrior", -3, 46], ["scout", 4, 45]], "They send the strongest one!", 0.25]]),
            fight("bell_men", "The Robbers of the Second Court", "Drive the robbers out of the second court", (0, 88), "guards",
                  [g("brute", 0, 92, 180), g("warrior", -4, 90, 180), g("warrior", 4, 90, 180), g("scout", -6, 94, 180), g("archer", 5, 96, 180)], r=9, entry=[-3, 91], late=True, awake=True,
                  more=[[2, [["captain", 0, 98], ["shield", -4, 98], ["scout", 4, 98]], "Their leader brings the men from the great door!", 0.25], [1, [["stalker", -4, 98], ["stalker", 4, 98], ["warrior", 0, 99]], "The last ones jump down from the gallery!", 0.25]]),
            fight("bar_men", "The Camp on the Temple Road", "Defeat the leader who has the key of the second court", (-9, 70), "changing",
                  [g("captain", -10, 74, 180), g("shield", -6, 71, 180), g("warrior", -13, 70, 180), g("archer", -11, 77, 180)], r=8, entry=[0, 66], how=[PARRY], late=True,
                  more=[[1, [["warrior", -12, 76], ["scout", -7, 76]], "Two more come running from the camp!", 0.2]]),
            key("court_key", "The Key of the Second Court", "Take their leader's key", (-9, 70), "changing", "The second court is open", "The bronze bars sink into the ground."),
            champ("robber", "s_dhala", "The Temple Robber", "Defeat Dhala, the leader of the robbers", (0, 112), "door", "The robbers run down the temple road and don't look back.", ring=11),
        ],
        "lamps": [{"id": "road", "name": "The temple road", "at": [-4.5, 57], "wake": [-1, 57]}],
        "change": {"barsB": {"when": ["done:court_key"], "why": "This gate is locked. The leader of the men on the temple road has the key."},
                   "galleries": {"done": {"title": "The galleries are passed", "lore": "One opened the way, the other went. Then the other way round."}}},
    },
    # ------------------------------------------------------------ Chapter 3
    "rw_four_months": {
        "steps": [
            camp("grain_camp", "The Grain Thieves", "Free the three villagers from the thieves' camp", (1, 29), 19, "way_up",
                 [{"name": "road", "kind": "warrior", "beat": [[6, 20], [-4, 21]]}, {"name": "watch", "kind": "archer", "at": [9, 25], "looks": [200, 290, 250], "lookout": True}, {"name": "fire", "kind": "captain", "at": [0, 31], "looks": [180, 90], "strolls": False},
                  {"name": "sacks", "kind": "shield", "at": [-3, 36], "looks": [200, 90]}, {"name": "drummer", "kind": "warrior", "at": [6, 37], "looks": [200, 280]}, {"name": "west", "kind": "scout", "beat": [[-13, 24], [-12, 36]]},
                  {"name": "back", "kind": "brute", "beat": [[-8, 42], [3, 43]]}, {"name": "bank", "kind": "scout", "beat": [[10, 31], [11, 40]]}],
                 [(-9, 30, 90, "They took the rice. All of it, for the whole winter!"), (3.5, 41, 180, "There are more of them up the valley, in our own houses!"), (11, 35, 250, "My grandfather's up by the road. Please, tell him I'm alive.")],
                 (4.5, 34), [[["warrior", -14, 40], ["scout", -12, 42]], [["warrior", 12, 20], ["scout", 10, 18]]],
                 hides=[(6, 15, 1.7), (-6, 18, 1.6), (-10, 26, 1.6), (-5, 32, 1.5), (4, 27, 1.5), (8, 30, 1.6), (-3, 40, 1.6), (8, 43, 1.6)], entry=(8, 8), fires=[[1, 33]],
                 trees=[["k_mango", -3, 23, 0.9], ["k_mango", 8, 41, 0.9], ["k_mango", -14, 32, 0.9]],
                 intro="The thieves have tied up three villagers beside their own rice.", done="The Villagers Are Free", lore="They pick up the sacks and carry them up the hill, away from the water."),
            fight("gate_hill", "They Want the High Ground", "Keep the looters off the hill", (62, 55), "roof",
                  [g("captain", 54, 51, 60), g("warrior", 52, 54, 60), g("warrior", 56, 48, 40), g("scout", 51, 50, 60), g("archer", 50, 47, 50)], r=10, entry=[60, 56], late=True, awake=True,
                  more=[[2, [["shield", 53, 51], ["scout", 51, 53], ["warrior", 55, 48]], "More of them come up from the village!", 0.25], [1, [["brute", 52, 51], ["stalker", 50, 50], ["scout", 54, 48]], "The last of them. The biggest one carries a door for a shield!", 0.25]]),
            fight("raft_men", "The Men on the Dry Bank", "Drive them off the bank", (116, 109), "puddles",
                  [g("shield", 117, 110, 220), g("warrior", 120, 108, 220), g("archer", 122, 110, 230), g("scout", 118, 112, 220)], r=7, entry=[113, 109], more=[[1, [["warrior", 122, 109], ["scout", 121, 111]], "Two more come down from the ridge!", 0.2]]),
            champ("log_man", "s_kharaka", "The Man with the Logs", "Defeat Kharaka. He is standing in wet ground", (124, 120), "path", "The way to Rama's cave is free.", ring=10.5)],
        "change": {"looters": {"more": [[1, [["captain", 47, 42], ["scout", 44, 45], ["archer", 50, 45]], "Their leader comes down the hill!", 0.25]]}},
    },
    "rw_drowned_fort": {
        "steps": [
            fight("second_watch", "The Watch of the Second Court", "Defeat the watch of the second court", (0, 22), "s_gb",
                  [g("captain", 0, 26, 180), g("shield", -4, 24, 180), g("warrior", 4, 24, 180), g("scout", -2, 28, 180), g("archer", 5, 28, 180)], r=9, entry=[0, 17], late=True,
                  more=[[2, [["warrior", -6, 30], ["stalker", 6, 30], ["scout", 0, 31]], "The men from the third court come to help!", 0.25]]),
            fight("last_wall", "The Last Wall", "Defeat the men before the iron gate", (0, 110), "s_lock",
                  [g("brute", 0, 113, 180), g("shield", -5, 112, 180), g("warrior", 5, 112, 180), g("stalker", 3, 115, 180), g("archer", -7, 120, 180), g("archer", 7, 120, 180)], r=10, entry=[0, 106], late=True,
                  more=[[2, [["captain", 0, 124], ["scout", -4, 124], ["scout", 4, 124]], "Their leader jumps down from the wall!", 0.25]]),
            fight("tower_watch", "The Watch on the Bell Tower", "Defeat the leader and his archers on the tower", (10, 92), "roof",
                  [g("captain", 11, 95, 180), g("shield", 7, 93, 180), g("archer", 15, 96, 200), g("stalker", 14, 88, 180)], r=8, entry=[9, 86], how=[PARRY], late=True),
            key("tower_key", "The Key under the Bells", "Take their leader's key", (10, 91), "roof", "The lower gate is unlocked", "Only the bronze heart keeps it shut now. It wants lightning."),
            champ("fort_captain", "s_kota", "The Captain of the Fort", "Defeat Kota in his bronze armour", (0, 118), "gate_falls", "The men on the walls throw down their bows and climb out over the back.", ring=10),
        ],
        "change": {"gd": {"when": ["done:tower_key"]}},
    },
    "rw_stranger": {
        "steps": [
            fight("paid_men", "The Spy's Paid Men", "Get past the men who cover the spy", (0, 46), "roofs",
                  [g("captain", 0, 50, 180), g("shield", -4, 49, 180), g("warrior", 5, 48, 180), g("stalker", -7, 51, 180), g("archer", 7, 53, 180), g("scout", 2, 52, 180)], r=10, entry=[-8, 41], late=True, awake=True,
                  more=[[2, [["warrior", -12, 52], ["warrior", 12, 52], ["scout", 0, 55]], "Three more climb over the garden wall!", 0.25], [1, [["brute", 0, 54], ["stalker", -8, 54], ["scout", 8, 54]], "And the one who carried the ladder!", 0.25]]),
            champ("wall_climber", "s_sandhi", "The Wall Climber", "Defeat Sandhi, who let the spy in", (0, 46), "roofs", "The spy is already on the roof. He has no one left to hide behind.", ring=10),
        ],
    },
    # ------------------------------------------------------------ Chapter 4
    "rw_march": {
        "waves": {"snarers": [[1, [["brute", 30, 50], ["warrior", 17, 50], ["stalker", 24, 54]], "The last men run down from the cages!", 0.25]], "walls": [[1, [["brute", 113, 184], ["warrior", 109, 181], ["scout", 117, 182]], "One more band, straight for the bears!", 0.25]]},
        "change": {"snarers": {"more": [[1, [["captain", 28, 50], ["scout", 31, 45], ["shield", 18, 48], ["archer", 33, 52]], "Their leader comes. The key of the cages hangs at his belt!", 0.25]]},
                   "cages": {"by": "", "verb": "Unlock the cage", "hold": 0.5}},
        "steps": [
            key("cage_key", "The Key of the Cages", "Take their leader's key", (25, 46), "cages", "The key fits every cage", "They only had one lock for all of them."),
            fight("road_raid", "They Wait on the Road", "Drive the hunters off the army's road", (0, 10), "t_silent",
                  [g("captain", 2, 15, 180), g("warrior", -4, 13, 180), g("warrior", 6, 13, 180), g("scout", -7, 16, 170), g("shield", 0, 18, 180), g("archer", 8, 19, 190), g("archer", -8, 20, 170)], r=11, entry=[1, 3], awake=True,
                  more=[[3, [["scout", -12, 20], ["scout", 14, 20], ["warrior", 0, 24]], "More of them run out of the wood!", 0.25], [1, [["brute", 2, 24], ["stalker", -6, 22], ["warrior", 8, 22]], "They send the one who carries the cages!", 0.25]]),
            fight("bear_raid", "They Come for the Bears", "Keep the trappers away from the bears", (62, 92), "bridge_a",
                  [g("captain", 60, 86, 20), g("warrior", 57, 85, 20), g("warrior", 63, 84, 10), g("scout", 59, 83, 10), g("shield", 62, 87, 10), g("archer", 60, 82, 10)], r=9, entry=[61, 95], late=True, awake=True,
                  more=[[2, [["brute", 60, 83], ["stalker", 63, 84], ["scout", 57, 84]], "They brought the big one with the net!", 0.25]]),
            fight("summit_raid", "The Last of the Trappers", "Defend the place of the beacon", (99, 250), "beacon",
                  [g("captain", 99, 255, 180), g("shield", 95, 254, 180), g("warrior", 103, 254, 180), g("stalker", 106, 251, 200), g("archer", 92, 252, 160), g("brute", 99, 258, 180)], r=9, entry=[99, 245], late=True, awake=True,
                  more=[[3, [["warrior", 92, 258], ["warrior", 106, 258], ["scout", 99, 260]], "More of them climb over the edge!", 0.25], [1, [["captain", 99, 260], ["shield", 95, 259], ["stalker", 104, 259]], "These are the last. After them the hill is quiet!", 0.25]]),
            fight("gorge_post", "The Trappers' Post", "Defeat the men who hold the road to the mill", (67, 141), "walls",
                  [g("shield", 65, 138, 180), g("warrior", 70, 140, 180), g("scout", 62, 137, 180), g("archer", 76, 147, 200), g("brute", 71, 144, 180)], r=9, entry=[62, 131]),
            champ("beast_catcher", "s_mriga", "The Beast Catcher", "Defeat Mriga, who wants his bears back", (112, 168), "bridge_c", "The bears walk past him, one after another. Not one of them looks at him.", ring=10),
        ],
    },
    "rw_river_sails": {
        "steps": [
            fight("quay_men", "The Robbers at the Quay", "Drive the robbers off the quay", (-28, -6), "t_boat",
                  [g("captain", -26, -10, 300), g("shield", -24, -6, 270), g("warrior", -24, -2, 270), g("scout", -28, -13, 340), g("archer", -25, -16, 320)], r=10, entry=[-29, -2], awake=True, how=[PARRY],
                  more=[[2, [["warrior", -26, -20], ["stalker", -23, -19], ["scout", -29, -20]], "More of them come down to the water!", 0.25], [1, [["brute", -26, -20], ["warrior", -29, -21], ["archer", -23, -20]], "The one who pulls their chain tight comes himself!", 0.25]]),
            fight("landing_camp", "The Camp at the Landing", "Defeat the leader of the camp and his men", (114, 444), "t_end",
                  [g("captain", 111, 446, 90), g("shield", 114, 449, 100), g("warrior", 112, 441, 90), g("scout", 109, 443, 90), g("archer", 107, 448, 90)], r=9, entry=[113, 443.5], how=[PARRY]),
            champ("river_captain", "s_nauka", "The River Robbers' Captain", "Defeat Nauka. Use the wind against his shield", (113, 445), "t_end", "Upriver they are already taking the chains down.", ring=10),
        ],
        "waves": {"fight_c": [[1, [["brute", 53.3, 234.2], ["scout", 56.5, 235.4], ["warrior", 52.8, 237.1]], "The men from the huts come too!", 0.25]],
                  "fight_e": [[2, [["brute", 92, 350.4], ["scout", 90, 353.1], ["stalker", 93, 354]], "More of them come along the bank!", 0.25], [1, [["captain", 91.9, 350.4], ["warrior", 90, 353.1], ["shield", 93, 354]], "Their leader has had enough. He comes himself!", 0.25]]},
    },
    "rw_smoke_captain": {
        "waves": {"archers": [[2, [["captain", 0, 243], ["shield", -4, 243], ["stalker", 4, 243]], "Their leader comes out from behind the bowmen!", 0.25]]},
        "steps": [
            key("wall_key", "The Key of the Road Wall", "Take their leader's key", (24, 73), "first_pit", "The road wall is open", "The key turns. Behind the wall the smoke is thick."),
            champ("smoke_knife", "s_churika", "The Knife in the Smoke", "Defeat Churika, who hides in the smoke", (1, 150), "two_pits", "The smoke is only smoke again.", ring=10.5),
        ],
        "pieces": [{"kind": "gate", "id": "road_gate", "at": [0, 103], "yaw": 180, "stay": -1, "tall": 10, "wide": 4.4, "when": ["done:wall_key"]},
                   {"kind": "block", "id": "road_wall_a", "at": [9.4, 103], "yaw": 180, "wide": 13, "deep": 1.4, "high": 15},
                   {"kind": "block", "id": "road_wall_b", "at": [-9.4, 103], "yaw": 180, "wide": 13, "deep": 1.4, "high": 15}],
        # no "keeps": far out at 50, 105 the ridge can still be climbed; nothing begins behind it before he has the key
        # rock from the wall's ends to the two ridges behind it, else he walks round it
        "mounts": [{"at": [s * 20, 103], "to": [s * 25, 112], "wide": 9, "high": 16, "flat": 3, "step": 0, "rough": 0.8, "slick": True} for s in (1, -1)],
        "limits": [{"at": [0, 106], "half": [110, 16], "off": ["climb", "trees"], "why": "The wall is smooth, and the scorched trees do not bear him"}],
    },
    # ------------------------------------------------------------ Chapter 5: from here on rakshasas
    "rw_sages_curse": {
        "extras": party(  # dozens of them: at the rim, round the well, at the head of the canyon
            band("rim", (2, -9), 45, ["!entered:rim_hunters", "!done:rim_hunters"], files=8, rows=4, gap=1.4),
            band("rim_fight", (-13, -2), 225, ["entered:rim_hunters", "!done:rim_hunters"], "fight", files=5, rows=2, gap=2.4, foes=True),
            band("rim_fight2", (-3, -14), 225, ["entered:rim_hunters", "!done:rim_hunters"], "fight", files=5, rows=2, gap=2.4, foes=True),
            band("rim_after", (-8, -6), 45, ["done:rim_hunters", "!done:river"], "cheer", files=8, rows=4, gap=1.4),
            band("well", (101, 104), 210, ["done:breakers", "!done:old_ones"], files=6, rows=5, gap=1.4, then=[{"when": ["entered:well_siege", "!done:well_siege"], "does": "ready"}, {"when": ["done:well_siege"], "does": "cheer"}]),
            band("well_fight", (82, 103), 200, ["entered:well_siege", "!done:well_siege"], "fight", files=4, rows=2, gap=2.3, foes=True),
            band("head", (94, 189), 0, ["extra:stairs"], files=8, rows=3, gap=1.5, then=[{"when": ["done:well_drinker"], "does": "cheer"}]),
            band("head_fight", (84, 204), 20, ["extra:stairs", "!done:terraces"], "fight", files=3, rows=3, gap=2.4, foes=True),
            band("head_fight2", (104, 204), -20, ["extra:stairs", "!done:terraces"], "fight", files=3, rows=3, gap=2.4, foes=True)),
        "steps": [
            fight("rim_hunters", "Followed", "Defeat the hunters who followed you", (-6, -6), "river",
                  [g("captain", -9, -9), g("warrior", -11, -6), g("warrior", -6, -11), g("scout", -12, -12)], r=9, entry=[-2, -2], how=[PARRY], late=True, awake=True,
                  intro="Rakshasas have followed your tracks for days. They want to know where you are going.",
                  more=[[1, [["shield", -12, -9], ["scout", -9, -12], ["warrior", -11, -11]], "More hunters on your trail!", 0.15], [1, [["brute", -11, -11], ["archer", -13, -9], ["scout", -9, -13]], "The last of them come over the rim!", 0.2]]),
            siege("well_siege", "The Only Water", "Keep them away from the well", (88.5, 101.5), "old_ones", "The well", "Stand guard at the well",
                  "They smell the water. Every rakshasa in this dry country will come for it.",
                  [[["warrior", 84, 92], ["scout", 88, 88], ["warrior", 103, 88]],
                   [["ghoul", 82, 96], ["ghoul", 84, 92], ["ghoul", 88, 88], ["stalker", 103, 90], ["shield", 100, 86]],
                   [["captain", 84, 90], ["warrior", 82, 96], ["scout", 103, 88], ["archer", 104, 92]],
                   [["brute", 84, 92], ["brute", 102, 88], ["scout", 88, 87], ["warrior", 82, 97]],
                   [["captain", 88, 87], ["shield", 84, 91], ["shield", 103, 88], ["stalker", 82, 97], ["stalker", 104, 93]]], hp=480, every=34.0),
            fight("stair_watch", "The Watch on the Stair", "Defeat the rakshasas on the river stair", (94, 125), "", [g("shield", 90, 126, 180), g("warrior", 98, 126, 180), g("scout", 94, 127, 180)], r=8, entry=[94, 124], late=True, beside="old_ones",
                  intro="They sit on the old stair and wait for somebody with water.",
                  more=[[1, [["captain", 94, 128], ["warrior", 88, 127], ["scout", 100, 127]], "More of them jump down from the next lock!", 0.2], [1, [["brute", 94, 128], ["stalker", 89, 126]], "One who is too heavy for the stair!", 0.2]]),
            fight("stair_bridge", "Halfway Up", "Defeat the rakshasas on the landing", (94, 152), "", [g("captain", 94, 155, 180), g("shield", 89, 154, 180), g("shield", 99, 154, 180), g("sorcerer", 94, 156, 180)], r=9, entry=[94, 150], late=True, beside="old_ones", how=[PARRY],
                  intro="The old ones cannot climb past while these stand here.",
                  more=[[1, [["warrior", 88, 155], ["warrior", 100, 155], ["stalker", 94, 156]], "They come down the stair from above!", 0.2], [1, [["brute", 91, 155], ["brute", 97, 155]], "Two big ones!", 0.25]]),
            champ("well_drinker", "s_shosha", "The Drinker of Wells", "Defeat Shosha, who drank the wells dry", (94, 203), "", "", ring=11)],
        "change": {"breakers": {"more": [[1, [["captain", 82, 80], ["stalker", 79, 84], ["warrior", 84, 77]], "Their captain comes!", 0.25], [1, [["shield", 82, 80], ["sorcerer", 84, 77], ["ghoul", 79, 84], ["ghoul", 80, 80]], "They won't give up the last water!", 0.2]]},
                   "terraces": {"more": [[2, [["captain", 94, 212], ["sorcerer", 98, 210], ["warrior", 90, 210]], "Their captain comes!", 0.25], [1, [["brute", 94, 212], ["stalker", 88, 208], ["stalker", 100, 208], ["archer", 94, 214]], "They climb up behind the terraces!", 0.25]]}},
    },
    "rw_falling_water": {
        "extras": party(
            band("camp", (-9, 32), 150, ["!entered:pool_hunters"], files=5, rows=4, gap=1.4),
            band("camp2", (9, 32), 210, [], files=5, rows=4, gap=1.4, then=[{"when": ["entered:pool_hunters", "!done:pool_hunters"], "does": "ready"}, {"when": ["extra:river"], "does": "cheer"}]),
            band("left", (-11, 17), 180, ["entered:pool_hunters", "!done:pool_hunters"], "fight", files=3, rows=5, gap=2.3, foes=True),
            band("right", (11, 17), 180, ["entered:pool_hunters", "!done:pool_hunters"], "fight", files=3, rows=5, gap=2.3, foes=True),
            band("after", (-9, 32), 150, ["done:pool_hunters"], "cheer", files=5, rows=4, gap=1.4, then=[{"when": ["done:up1", "!extra:river"], "does": "stand"}])),
        "steps": [
            fight("pool_hunters", "The Dry Pool", "Defeat the hunters who want your camp", (0, 17), "up1",
                  [g("captain", 0, 8), g("warrior", -5, 9), g("warrior", 5, 9), g("scout", -8, 12), g("scout", 8, 12)], r=10, entry=[0, 20], how=[PARRY], late=True, awake=True,
                  intro="The hunters have caught up. Your people are too thirsty to run, so you stand here.",
                  more=[[2, [["shield", -4, 7], ["shield", 4, 7], ["archer", 0, 5]], "A second band!", 0.15], [1, [["brute", 0, 6], ["stalker", -7, 9], ["stalker", 7, 9]], "And the last of them!", 0.25]]),
            fight("spring_guard", "The Watch at the Spring", "Defeat the captain and his watch on the plateau", (0, 114), "home",
                  [g("captain", 0, 118, 180), g("shield", -4, 116, 180), g("stalker", 5, 115, 180), g("archer", -7, 121, 180), g("sorcerer", 6, 121, 180)], r=10, entry=[0, 106]),
            champ("baked_one", "s_kathora", "The Baked One", "Defeat Kathora. Rain softens his hide", (0, 114), "home", "The clay washes away, and the plateau is quiet.", ring=10.5),
        ],
        "change": {"fouled": {"ledge": 4.0}},
    },
    "rw_sleeping_asura": {
        "extras": party(
            band("march", (0, -2), 0, ["!done:trackers"], files=5, rows=5, gap=1.4),
            band("pass", (0, 17), 0, ["entered:trackers", "!done:trackers"], "ready", files=7, rows=2, gap=1.4, loose=0.3),
            band("after", (0, 12), 0, ["done:trackers", "!done:tracks"], "cheer", files=6, rows=5, gap=1.4)),
        "steps": [
            fight("trackers", "Hunters in the Ravine", "Defeat the hunters in the ravine", (0, 24), "feeders",
                  [g("captain", 0, 30, 180), g("shield", -3, 28, 180), g("warrior", 3, 28, 180), g("scout", 0, 33, 180)], r=9, entry=[0, 20], how=[PARRY],
                  intro="The same hunters, and now they wait in front of you. They want nobody to reach the south alive.",
                  more=[[1, [["warrior", -3, 32], ["scout", 3, 32], ["shield", 0, 34]], "More of them come down the ravine!", 0.2], [1, [["brute", 0, 34], ["stalker", -3, 31], ["stalker", 3, 31]], "Something heavy is coming!", 0.25]]),
        ],
    },
    # ------------------------------------------------------------ Chapter 6
    "rw_c2_25_cave": {
        "extras": party(  # the cave is narrow: most of them wait at its mouth, Jambavan says so
            band("mouth", (60, -38), -45, ["!done:s_over2"], files=7, rows=3, gap=1.25, then=[{"when": ["entered:mouth_watch", "!done:mouth_watch"], "does": "ready"}])),
        "steps": [
            fight("mouth_watch", "The Last of the Hunters", "Hold the mouth of the cave", (57, -28), "s_water",
                  [g("captain", 60, -34), g("warrior", 62, -30), g("warrior", 57, -36), g("scout", 61, -26)], r=9, entry=[57, -28], how=[PARRY], late=True, awake=True,
                  intro="The hunters have found you. Nobody goes down into the dark with rakshasas at his back.",
                  more=[[1, [["shield", 60, -34], ["warrior", 62, -30], ["scout", 61, -26]], "More of them come over the hill!", 0.15], [1, [["brute", 60, -33], ["archer", 62, -30], ["scout", 57, -36]], "These are the last of them!", 0.25]]),
            fight("bank", "The First Eyes", "Drive the crawlers from the edge", (15, 5), "s_over2",
                  [g("stalker", 18, 8), g("stalker", 12, 1), g("warrior", 13, 4)], r=7, entry=[17, 4], late=True, awake=True,
                  intro="Somebody else has been using this hole in the ground. They don't like visitors.",
                  more=[[1, [["stalker", 18, 8], ["scout", 12, 1], ["warrior", 13, 4]], "More eyes in the dark!", 0.2]]),
            fight("crawlers", "Something in the Dark", "Drive the crawlers off. Light turns the ghouls to stone", (-15, 33), "s_up",
                  [g("stalker", -18, 37), g("stalker", -12, 30), g("ghoul", -20, 34), g("ghoul", -16, 39)], r=8, entry=[-14, 31], late=True, awake=True,
                  intro="They live down here, and they have heard all those feet.",
                  more=[[1, [["stalker", -19, 36], ["stalker", -13, 38], ["ghoul", -21, 33]], "They come out of the walls!", 0.2], [1, [["brute", -18, 37], ["stalker", -20, 33], ["stalker", -12, 38]], "A big one!", 0.2]]),
            fight("rear_guard", "Torches behind You", "Defeat the rakshasas who came in after you", (-27, 9), "s_over4",
                  [g("captain", -33, 14), g("warrior", -35, 12), g("shield", -32, 17), g("archer", -35, 15)], r=10, entry=[-28, 9], how=[PARRY], late=True, awake=True,
                  intro="Some of the hunters were brave enough to follow you down.",
                  more=[[1, [["warrior", -33, 14], ["scout", -35, 12], ["sorcerer", -34, 16]], "More torches on the way down!", 0.2], [1, [["brute", -33, 14], ["shield", -35, 12], ["scout", -32, 16]], "Their last ones!", 0.25]]),
            champ("eldest", "s_andha", "The Eldest of the Crawlers", "Defeat Andha in the long hall", (33.2, -58.7), "gold", "Nothing crawls in the hall any more.", ring=10)],
        "change": {"hall": {"more": [[2, [["stalker", 37, -64], ["stalker", 28, -64], ["ghoul", 33, -66], ["ghoul", 40, -58]], "More of them crawl out of the dark!", 0.25], [2, [["brute", 37, -64], ["stalker", 30, -66], ["stalker", 40, -60]], "The hall is full of them!", 0.25]]}},
    },
    "rw_c2_26_sun": {
        "extras": party(
            band("spring", (-3, 7), 135, [], files=8, rows=2, gap=1.3, then=[{"when": ["done:s_spring"], "does": "cheer"}])),
        "steps": [
            siege("sleepers", "Too Weak to Fight", "Protect your people at the spring", (-2, 1), "s_climb", "Your people", "Stand before your people",
                  "They are too thirsty to lift an arm. What lives in the cave has smelled them.",
                  [[["stalker", -12, 5], ["stalker", -8, -6], ["warrior", 3, 9]],
                   [["warrior", -12, 5], ["scout", 3, 9], ["scout", 8, -3], ["stalker", -6, 10]],
                   [["brute", -12, 5], ["warrior", 8, -3], ["warrior", 3, 9], ["stalker", -8, -6]]], hp=420, every=34.0),
            fight("court_guard", "The Court of the Sun", "Drive the watchers out of the court", (33.5, -17), "s_court",
                  [g("captain", 36, -14), g("shield", 31, -14), g("warrior", 37, -19), g("archer", 38, -15)], r=8, entry=[32, -18], how=[PARRY], late=True, awake=True,
                  intro="Somebody turned all the mirrors to the wall. They are still here to keep it dark.",
                  more=[[1, [["warrior", 36, -14], ["sorcerer", 38, -16], ["scout", 31, -14]], "More of them step out of the dark!", 0.2], [1, [["brute", 36, -14], ["scout", 38, -18], ["shield", 32, -13]], "The biggest of them keeps the door!", 0.2]]),
            fight("lamp_haters", "The Ones Who Hate the Light", "Clear the gallery", (36, 36), "s_turning",
                  [g("captain", 33, 39), g("warrior", 32, 36), g("scout", 36, 40)], r=7, entry=[38, 34], late=True, awake=True,
                  intro="You have brought light into their house. They want it out again.",
                  more=[[1, [["shield", 33, 39], ["warrior", 36, 40], ["stalker", 32, 36]], "More of them!", 0.2], [1, [["brute", 33, 39], ["stalker", 36, 40]], "One more, and he is big!", 0.2]]),
            champ("borrowed", "s_chhadma", "The Borrowed Shape", "Defeat Chhadma. Only the living one has a shadow", (0, 0), "s_spring", "The last shadow in the hall belongs to you.", ring=11)],
        "change": {"ray": {"keeps": ["done:s_wheels"]}, "hall": {"fight": "borrowed"}, "shadows": {"entry": [0, 0], "more": [[2, [["brute", -7, 4], ["stalker", 4, -7]], "Two more shadows rise from the floor!", 0.25]]}},
    },
    "rw_c2_27_maya": {
        "extras": party(
            band("court", (66, 62), 90, ["done:t_hurry"], files=6, rows=3, gap=1.4, then=[{"when": ["entered:golden_guard", "!done:golden_guard"], "does": "ready"}, {"when": ["done:golden_guard", "!done:s_noon"], "does": "stand"}, {"when": ["entered:last_gold", "!done:last_gold"], "does": "ready"}, {"when": ["done:last_gold"], "does": "cheer"}])),
        "steps": [
            fight("followers", "Out of the Cave", "Defeat the ghouls who followed you from the cave", (0, 2), "s_front",
                  [g("ghoul", -3, 4, 270), g("ghoul", 3, 6, 270), g("ghoul", -2, -4, 270), g("ghoul", 3, -2, 270), g("stalker", 4, 2, 270)], r=7, entry=[-9, 2]),
            fight("golden_guard", "Maya's Golden Guard", "Break the golden guards of the court", (80, 56), "s_noon",
                  [g("warrior", 88, 52), g("warrior", 88, 60), g("shield", 90, 56), g("archer", 94, 56)], r=12, entry=[74, 56], late=True, awake=True, gold=True,
                  intro="Maya left his palace to golden guards. They were told to let nobody reach the temple.",
                  more=[[1, [["captain", 92, 56], ["shield", 88, 50], ["shield", 88, 62], ["warrior", 90, 56]], "More golden guards step down from the temple!", 0.2], [1, [["brute", 90, 52], ["brute", 90, 60], ["archer", 94, 56], ["scout", 86, 50]], "The great ones wake!", 0.25]]),
            fight("last_gold", "The Temple Wakes", "Break the last of the golden guards", (84, 56), "t_guardian",
                  [g("captain", 92, 56), g("shield", 90, 52), g("shield", 90, 60), g("stalker", 88, 64), g("stalker", 88, 48)], r=12, entry=[86, 56], late=True, awake=True, gold=True,
                  intro="Sunlight has touched the temple for the first time in a thousand years. Everything made of gold opens its eyes.",
                  more=[[1, [["brute", 94, 56], ["warrior", 90, 50], ["warrior", 90, 62], ["archer", 96, 52]], "They come down the temple steps!", 0.25], [1, [["brute", 92, 52], ["captain", 92, 60], ["scout", 86, 48], ["scout", 86, 64]], "The last of Maya's guards!", 0.25]]),
        ],
    },
    # ------------------------------------------------------------ Chapter 7
    "rw_hanumans_leap": {
        "steps": [
            # Ours. He has just told them all the truth, and Laghu has pulled him to his feet: now they get up with him
            line("shore_watch", "They Get Up", "Drive the rakshasas back into the sea", (19, 4), "voice", (13, 3), (27, 6), "scout warrior scout shield warrior archer captain", 12, entry=(15, 4),
                 intro="Ravana's watch on this coast sees a hundred vanaras sitting on the sand, and thinks that they have given up.",
                 cries=["Get up! All of you, get up!", "Angada is standing! Stand with him!", "Back into the sea with them!"], lost="They push you back to the camp. Rally, and push again!", done={"title": "Nobody is sitting any more", "lore": "An hour ago they wanted to die here."}),
            # Sampati saw who flew over this sea with Sita, and so they want him silenced (ours)
            fight("cliff_low", "The Way to the Old Bird", "Defeat the captain and his men on the lower ledge", (-27, 53), "brother",
                  [g("captain", -28, 57, 180), g("shield", -28, 53, 150), g("scout", -24, 48, 120), g("archer", -21, 60, 200)], r=7, entry=[-22, 46], how=[PARRY],
                  more=[[1, [["warrior", -24, 59], ["scout", -20, 60]], "Two more come down the cliff!", 0.2]]),
            fight("cliff_high", "Under the Old Bird's Ledge", "Clear the upper ledge", (14, 73), "brother",
                  [g("warrior", 10, 67, 250), g("shield", 15, 70, 220), g("stalker", 16, 75, 200), g("archer", 12, 79, 190)], r=8, entry=[6, 66],
                  more=[[1, [["brute", 12, 79], ["scout", 9, 80]], "Something heavy comes down from above!", 0.25]]),
            champ("coast_warden", "s_velaka", "The Warden of the Coast", "Defeat Velaka. Jump when the sand rises", (21, 20), "leagues", "The sea lies still, and nobody guards this shore any more.", ring=10, wake=11.0,
                  how=[{"say": "[s_jump]  Jump over the waves he sends through the sand"}, {"say": "Strike while he pulls his pike out again"}]),
            # In Lanka they must not hear of Hanuman before he is there; nobody in the epic says that they were warned (ours)
            fight("signal_camp", "The Signal on the Mountain", "Stop them before they light the signal", (2, 144), "farewell",
                  [g("captain", 0, 147, 130), g("warrior", 5, 146, 120), g("shield", 4, 141, 100), g("sorcerer", -4, 146, 110), g("archer", -3, 140, 100)], r=9, entry=[11, 142.5], how=[PARRY, "The sorcerer guards one of the others. Strike the sorcerer first"],
                  intro="They have built a great pile of wood up there. If it burns, Lanka knows that Hanuman is coming.",
                  more=[[2, [["brute", -4, 143], ["stalker", 2, 149], ["warrior", -2, 149]], "More of them come round the mountain!", 0.25], [1, [["warrior", -3, 146], ["scout", 3, 149], ["scout", -5, 141]], "They won't give up that fire!", 0.35]]),
            champ("signal_keeper", "s_ulka", "The Keeper of the Signal", "Defeat Ulka before he lights the signal", (1.5, 144), "farewell", "The wood stays cold. Nobody in Lanka will know before he is there.", ring=8, wake=12.0),
        ],
        "climbs": [{"id": "signal", "way": [[12, 143, 42, 3.2], [2, 143.5, 42, 9], [1, 144.5, 42, 9]], "bank": 2.2}],
        "extras": [{"do": "fires", "id": "signal_wood", "at": [0, 0], "bowls": [{"id": "signal", "at": [-5, 148.5], "look": "pyre", "secs": 0}]},
                   {"do": "host", "id": "party", "at": [0, 0], "troops": [
            troop("north", 11, -12, 90, 6, 5, [], then=[{"when": ["done:road_end"], "gone": True}, {"when": ["done:morning"], "does": "ready"}, {"when": ["done:shore_watch"], "does": "cheer"}, {"when": ["done:voice"], "does": "stand"}, {"when": ["done:raiders"], "does": "cheer"}, {"when": ["done:leagues"], "does": "stand"}, {"when": ["done:remembers"], "does": "cheer"}]),
            troop("north_line", 19, -8, 90, 6, 2, ["done:morning", "!done:shore_watch"], "fight", foes=["r_warrior", "r_shield", "r_pike"]),
            troop("south_line", 20, 16, 90, 5, 2, ["done:morning", "!done:shore_watch"], "fight", foes=["r_warrior", "r_shield", "r_pike"])]}],
        "change": {"raiders": {"more": [[1, [["captain", 31, 24], ["shield", 28, 26]], "Their captain wades ashore!", 0.3], [1, [["brute", 30, 18], ["stalker", 29, 24], ["scout", 31, 21]], "The sea throws out more of them!", 0.25]]}},
        "cast": {
            "chapala": [{"when": ["done:night", "!done:morning"], "at": [13.6, 6.3], "yaw": 98, "sits": True}, {"when": ["done:morning", "!done:off"], "at": [13.6, 6.3], "yaw": 98}, {"when": ["done:off"], "at": [-17.4, 98.0], "yaw": 70}],
            "laghu": [{"when": ["done:night", "!done:morning"], "at": [13.0, 7.4], "yaw": 99, "sits": True}, {"when": ["done:morning", "!done:off"], "at": [13.0, 7.4], "yaw": 99}, {"when": ["done:off"], "at": [-18.6, 97.0], "yaw": 69}],
            "jambavan": [{"when": ["done:night", "!done:morning"], "at": [12.6, -1.8], "yaw": 88, "sits": True}, {"when": ["done:morning"], "at": [12.6, -1.8], "yaw": 88}],
            "hanuman": [{"when": ["done:night", "!done:morning"], "at": [8.6, -4.2], "yaw": 85, "sits": True}, {"when": ["done:morning", "!done:remembers"], "at": [8.6, -4.2], "yaw": 85}],
            "nila": [{"when": ["done:night", "!done:morning"], "at": [9.2, 1.8], "yaw": 92, "sits": True}, {"when": ["done:morning"], "at": [9.2, 1.8], "yaw": 92}],
            "mainda": [{"when": ["done:night", "!done:morning"], "at": [7.4, -0.6], "yaw": 89, "sits": True}, {"when": ["done:morning"], "at": [7.4, -0.6], "yaw": 89}],
            "dvivida": [{"when": ["done:night", "!done:morning"], "at": [8.6, 3.8], "yaw": 94, "sits": True}, {"when": ["done:morning"], "at": [8.6, 3.8], "yaw": 94}]},
    },
    "rw_waiting_fires_1": {
        "steps": [
            fight("rope_cutters", "The Rope Cutters", "Defeat the captain and his men at the ropes", (14, 58), "first",
                  [g("captain", 15, 62, 200), g("warrior", 11, 60, 180), g("shield", 17, 58, 200), g("scout", 11, 56, 180), g("archer", 15, 67, 190)], r=8, entry=[11, 46], how=[PARRY, "[s_gift]  Throw Agni's fire where they stand close together"],
                  more=[[2, [["scout", 11, 67], ["warrior", 17, 68], ["stalker", 9, 64]], "The fog lets three more out!", 0.25]]),
            fight("cove_post", "Out of the Surf", "Hold the cove", (14, 100), "wet",
                  [g("warrior", 20, 97, 270), g("scout", 20, 103, 270), g("stalker", 17, 107, 230), g("captain", 21, 100, 270)], r=10, entry=[12, 92],
                  more=[[2, [["brute", 22, 99], ["shield", 21, 105], ["archer", 22, 94]], "The next ones wade ashore!", 0.25], [1, [["captain", 21, 100], ["scout", 21, 96], ["scout", 21, 104]], "The last of them come out of the fog!", 0.25]]),
            fight("dune_post", "The Watch on the Dunes", "Defeat the captain and his men on the dunes", (11, 126), "wreckers",
                  [g("captain", 11, 130, 180), g("shield", 14, 128, 180), g("scout", 8, 127, 180), g("archer", 13, 134, 180)], r=8, entry=[12, 115]),
            {**key("dune_oil", "The Oil of the Watch", "Take the jar of oil from their camp", (11, 130), "pair", "Now both bowls have oil", "They had taken it out of the bowls, so that no fire could burn there."),
             "what": "jar", "verb": "Take the oil", "how": [{"say": "Go to the jar of oil in their camp"}, {"say": "Hold [s_interact]  Take the oil"}], "entry": [11, 128]},
            champ("lamp_eater", "s_tamasa", "He Puts Out Lamps", "Defeat Tamasa. Fire gets through to him", (1, 178), "head", "Two fires burn on the sea, and nobody is left to put them out.", ring=10, wake=12.0, entry=[8, 176],
                  how=[{"say": "[s_gift]  Throw Agni's fire at him, and the dark falls off him"}, {"say": "Strike while nothing covers him"}]),
        ],
    },
    "rw_waiting_fires_4": {
        "steps": [
            fight("dune_guard", "The Last Watch", "Defeat the captain and his men on the dunes", (11, 128), "beacons",
                  [g("captain", 11, 132, 180), g("shield", 14, 130, 180), g("stalker", 8, 129, 180), g("sorcerer", 12, 137, 180), g("archer", 7, 135, 180)], r=9, entry=[12, 117]),
            # the fishermen's huts are saved; now the whole shore fights for the beacons (ours)
            line("landing", "Everybody to the Beach", "Push them back along the beach", (14, 101), "dune_guard", (12, 92), (15, 112), "warrior scout shield warrior archer captain scout brute", 14, entry=(15, 96), r=12, wide=11,
                 intro="The false fires are out. Their ships have nothing left to steer by, and now all of them come ashore.",
                 cries=["For Hanuman! Hold the beach!", "He can't land while they're here!", "Push them back!"], done={"title": "The beach is free", "lore": "Now up to the ropes, before the moon goes down."}),
            champ("ship_breaker", "s_bhanga", "The Breaker of Ships", "Defeat Bhanga before he puts out the fires", (1, 180), "seen", "All three are burning, and they go on burning.", ring=10, wake=13.0, entry=[8, 176],
                  how=[{"say": "[s_gift]  Burn the wet planks off him"}, {"say": "Strike while nothing covers him"}]),
        ],
        "extras": [{"do": "host", "id": "party", "at": [0, 0], "troops": [
            troop("up", 5, 84, 20, 6, 3, ["done:reef", "!done:landing"], "fight", foes=["r_warrior", "r_shield", "r_pike"]),
            troop("cliff", 2, 146, 90, 8, 3, ["done:landing"], "cheer", then=[{"when": ["done:dune_guard"], "does": "stand"}, {"when": ["done:beacons"], "does": "cheer"}])]}],
    },
    "rw_stolen_shadows": {
        "steps": [
            fight("palm_camp", "The Camp in the Palms", "Break the camp they have hidden in the palms", (-19, 118), "ring",
                  [g("captain", -22, 121, 130), g("warrior", -16, 121, 120), g("scout", -15, 114, 90), g("shield", -20, 115, 90), g("archer", -25, 117, 90), g("sorcerer", -24, 124, 120)], r=9, entry=[-8, 110], how=["They look towards the beach. You can come from behind, from above, or straight at them", PARRY],
                  intro="Some of last night's raiders never went back to their boats.",
                  more=[[2, [["brute", -26, 122], ["stalker", -21, 126], ["warrior", -27, 118]], "The rest of them were asleep in the palms!", 0.25]]),
            champ("night_captain", "s_ratrika", "The Captain of the Night Boats", "Defeat Ratrika. Her shield is made of tarred wood", (16, 62), "free", "Her boats lie on the sand, and the men at the oars are still chained.", ring=10, wake=12.0, entry=[8, 60],
                  how=[{"say": "[s_gift]  Set Agni's fire on her shield"}, {"say": "Strike while nothing covers her"}]),
            fight("boat_guard", "They Want Their Boats Back", "Keep them away from the boats", (16, 84), "burn",
                  [g("captain", 20, 88, 200), g("shield", 16, 90, 180), g("warrior", 12, 88, 170), g("scout", 22, 84, 220), g("archer", 18, 94, 180)], r=9, entry=[10, 76], late=True, awake=True,
                  more=[[2, [["brute", 20, 92], ["stalker", 12, 92], ["warrior", 16, 94]], "More of them come along the beach!", 0.25], [1, [["captain", 18, 93], ["scout", 14, 94], ["scout", 22, 91]], "The last of them run for the boats!", 0.25]]),
            fight("beach_watch", "The Watch on the Long Beach", "Defeat the captain and his watch", (7, 100), "seizer",
                  [g("captain", 8, 105, 180), g("shield", 4, 103, 180), g("stalker", 10, 101, 180), g("archer", 3, 109, 180), g("warrior", 8, 99, 180)], r=9, entry=[4, 88]),
            # those who crawl after her and live on what she leaves (ours)
            fight("leavings", "What She Leaves Behind", "Drive the ghouls away from the three men", (12, 148), "watch2",
                  [g("ghoul", 11, 145, 200), g("ghoul", 14, 148, 200), g("ghoul", 9, 149, 180), g("ghoul", 13, 152, 200), g("stalker", 10, 153, 180)], r=9, entry=[13, 138],
                  more=[[2, [["ghoul", 8, 156], ["ghoul", 15, 156], ["brute", 11, 158]], "More of them crawl out of the sand!", 0.25]]),
            fight("tide_guard", "Her Servants", "Defeat those who guard the way to her rocks", (14, 190), "reef",
                  [g("captain", 17, 194, 200), g("sorcerer", 13, 197, 180), g("shield", 11, 191, 180), g("stalker", 18, 189, 210), g("ghoul", 14, 187, 180), g("ghoul", 10, 195, 180)], r=9, entry=[13, 178], how=[PARRY, "The sorcerer guards one of the others. Strike the sorcerer first"],
                  more=[[2, [["brute", 18, 198], ["ghoul", 20, 194], ["ghoul", 12, 199], ["archer", 9, 198]], "She calls, and more of them come!", 0.25]]),
        ],
    },
    "rw_honey_grove": {
        "steps": [
            # Valmiki's Ramayana, Sundara Kanda 62: the keepers run up and try to stop them, and are thrown about. Ours: among friends, and nobody is hurt
            {"type": "bout", "id": "young_keeper", "title": "The Keeper in the Combs", "call": "One of the keepers has seen you. Go to him", "goal": "Throw the young keeper twice", "falls": 2, "who": "worker1", "name": "The young keeper", "sits": True,
             "rounds": [["stick"], ["arms", "twice"]], "area": [*S(-1, 77), 4], "entry": S(-1, 76), "from": S(4, 88), "before": "one_bear", "main": True, "says": {
                 "begin": ["The young keeper", "Put that honey back! Do you know whose trees these are?"], "blow": ["Angada", "No mace. He's only doing his work."],
                 "fall": [["The young keeper", "That was luck!"], ["Angada", "Sit down and have some. There's enough for the king, too."]]}},
            {"type": "bout", "id": "strong_keeper", "title": "The Strongest of the Keepers", "call": "The strongest of the keepers is waiting for you", "goal": "Throw the strongest keeper three times", "falls": 3, "who": "hillman1", "name": "The strong keeper", "sits": True,
             "rounds": [["arms", "stick"], ["twice", "arms"], ["twice", "stick", "arms"]], "area": [*S(-5, 100), 4], "entry": S(-4, 99), "from": S(-9, 110), "before": "two_bears", "main": True, "says": {
                 "begin": ["The strong keeper", "You threw my little brother. Now try me."], "blow": ["Angada", "No mace. Come on, arms only."],
                 "fall": [["The strong keeper", "Hah! Again!"], ["The strong keeper", "Nobody has ever done that twice."], ["The strong keeper", "All right! I'm sitting down. Give me that comb."]]}},
        ],
    },
    # ------------------------------------------------------------ Chapter 8
    # All fights are ours; the epic tells of none between the army's coming to the sea and the siege.
    "rw_rama_ocean": {
        "steps": [
            fight("dune_watch", "Eyes on the Last Dune", "Defeat the scouts who are counting the army", (0, -66), "crest",
                  [g("captain", 2, -61, 180, 220), g("scout", -5, -63, 90, 180), g("archer", 6, -60, 200), g("stalker", -2, -58, 0, 180)], r=9, entry=[0, -76],
                  intro="Ravana's scouts lie on the last dune and count everybody who comes.",
                  more=[[1, [["shield", 4, -55], ["warrior", -5, -56], ["scout", 0, -54]], "More of them come up from the other side!", 0.2]], how=[{"say": "They are looking at the army, not at you. Come from the side and take the first one quietly"}, {"say": PARRY}]),
            fight("sky_hunters", "Those Who Came After Him", "Defeat those who have followed Vibhishana", (0, 36), "bird_comes",
                  [g("warrior", -5, 42, 180), g("shield", 4, 43, 180), g("scout", 9, 40, 200), g("archer", -10, 44, 160)], r=10, entry=[0, 30], late=True, awake=True,
                  intro="Ravana has sent them after his own brother. They land on the beach, in the middle of the camp.",
                  more=[[1, [["captain", 0, 45], ["sorcerer", 6, 46], ["warrior", -7, 45]], "Their captain wants Vibhishana's head!", 0.25], [1, [["brute", 0, 46], ["scout", 10, 44], ["scout", -10, 44]], "The last of them drop out of the sky!", 0.3]], how=[PARRY, "The sorcerer guards one of the others. Strike the sorcerer first"]),
            # Shuka came to turn Sugriva away from Rama (Yuddha 20); these waited for his sign among the palms (ours)
            fight("spies", "The Camp in the Palms", "Drive the spies out of their camp", (32, 7), "evening1",
                  [g("captain", 34, 7, 90, 200), g("shield", 36, 4, 270), g("scout", 31, 12, 300, 60), g("scout", 35, 1, 200), g("stalker", 38, 10, 0)], r=8, entry=[24, 6],
                  intro="Shuka did not come alone. The others have their camp among the palms and wait for his sign.",
                  more=[[1, [["sorcerer", 40, 8], ["archer", 41, 4], ["warrior", 38, 11]], "The rest of them break cover!", 0.25], [1, [["brute", 41, 7], ["warrior", 39, 3], ["scout", 37, 13]], "Somebody big has been asleep behind the palms!", 0.25]],
                  how=[{"say": "Nobody has seen you. Come along the beach, over the dune behind them, or through the palms"}, {"say": PARRY}]),
            champ("night_walker", "s_nishachara", "The Night Walker", "Defeat Nishachara before he reaches Rama", (-34, 12), "third", "Rama has not turned his head. The sea is as quiet as before.", ring=10, wake=10.0, lamp="watch_lamp",
                  how=[{"say": "He vanishes and comes back beside you. Roll when the ground turns red"}, {"say": "[s_parry]  Parry his blades, and he stands open"}]),
        ],
        "extras": [host([block("w%d" % n, x, z, yaw, files=16, rows=8, loose=1.0) for n, (x, z, yaw) in enumerate([(-50, -18, 20), (-52, -38, 20), (48, -22, -20), (50, -42, -20), (-36, -58, 10), (36, -62, -10), (-76, -24, 20), (76, -28, -20), (-78, -50, 20), (78, -54, -20)])],
                        [-110, -90, 110, 20], [[0, -66, 14], [-34, 12, 16], [32, 7, 14], [-27, -50, 4], [27, -46, 4]])],
    },
    "rw_smallest_builder": {
        "steps": [
            fight("stone_breakers", "The Camp Below the Quarry", "Clear the camp of those who smash the stones", (-10, 27), "first_stone",
                  [g("captain", -14, 30, 90, 200), g("warrior", -8, 31, 0, 120), g("scout", -6, 23, 60, 180), g("archer", -16, 24, 90), g("brute", -11, 34, 180)], r=10, entry=[-1, 16],
                  intro="They have come over the sea by night, and they smash every good stone that lies ready for Nala.",
                  more=[[1, [["shield", -15, 35], ["warrior", -5, 34], ["stalker", -18, 28]], "The others come running with their hammers!", 0.2], [1, [["brute", -12, 36], ["scout", -4, 30], ["scout", -18, 24]], "These are the last of them!", 0.3]],
                  how=[{"say": "Come from above, from the quarry, or along the trees. The one by the path walks alone"}, {"say": PARRY}]),
            champ("breaker", "s_bhedaka", "The Bridge Breaker", "Defeat Bhedaka, who tears the bridge apart", (0, 87), "torn", "The sea closes over him. Six stones are gone, but the bank still holds.", ring=10, wake=10.0, lamp="shoal",
                  how=[{"say": "[s_gift]  Send a wave at him. Nothing else moves him"}, {"say": "Strike while he is down"}]),
            # only Nala can build it (Yuddha 22): without him the bridge ends here. That they come for him is ours
            fight("nala_hunt", "They Want Nala", "Keep them away from Nala", (0, 121), "last_gap",
                  [g("stalker", 9, 124, 270), g("stalker", -9, 118, 90), g("shield", 12, 120, 270), g("scout", 13, 124, 270)], r=9, entry=[0, 118], late=True, awake=True,
                  intro="Stones can be laid again. But nobody else can build this bridge, and now they know it.",
                  more=[[1, [["captain", 12, 122], ["sorcerer", 15, 119], ["warrior", 10, 118]], "Their captain comes out of the water!", 0.25], [1, [["brute", -12, 121], ["warrior", 13, 119], ["warrior", -10, 124]], "They come from both sides. Use the sea!", 0.3]],
                  how=[WAVE, PARRY, "The sorcerer guards one of the others. Strike the sorcerer first"]),
            fight("reef", "They Climb Out of the Sea", "Clear the third sandbank", (0, 147), "road",
                  [g("warrior", -6, 149, 180), g("scout", 6, 149, 180), g("shield", 0, 150, 180)], r=8, entry=[0, 144], late=True, awake=True, clear=[],
                  intro="One more day's work lies ahead, and they want to end it here.",
                  more=[[1, [["captain", 0, 150], ["warrior", -10, 147], ["archer", 11, 147]], "Their captain climbs out of the water!", 0.25], [1, [["brute", -9, 148], ["warrior", 9, 148], ["scout", 0, 150], ["sorcerer", 12, 146]], "One last time! Sweep them back into the sea!", 0.35]], how=[WAVE, PARRY]),
        ],
        "facts": {"done:raid2": "done:breaker", "!done:raid2": "!done:breaker"},
        "change": {"raid": {"more": [[1, [["captain", 12, 93], ["shield", -12, 88], ["scout", 15, 88]], "More of them come out of the water!", 0.2]], "how": [{"say": WAVE}, {"say": PARRY}]},
                   "raid2": {"more": [[1, [["warrior", 13, 90], ["shield", -13, 90], ["scout", 0, 97]], "They go for the stones! Sweep them off the bank!", 0.25]], "how": [{"say": WAVE}]}},
        "extras": [host([block("s%d" % n, x, z, yaw, then=[{"when": ["done:first_stone", "!done:first_days"], "at": [x, z], "does": "cheer"}]) for n, (x, z, yaw) in enumerate([(-30, 47, 10), (32, 47, -10), (-32, 33, 10), (34, 33, -10)])]
                        + [block("run%d" % n, x, 150, 0, "run", files=2, rows=16, loose=0.3, stream=128, up=-1.15, flags=0, when=["done:road"]) for n, x in enumerate((-2.6, 2.6))],
                        [-46, 16, 46, 60], [[-10, 27, 14], [-14, 47, 5]])],
    },
    "rw_chained_beasts": {
        "steps": [
            fight("wreckers", "Smoke on the Beach", "Defeat those who are burning Nala's timber", (-26, -8), "dark",
                  [g("warrior", -30, -4, 180, 90), g("scout", -21, -5, 200, 60), g("captain", -26, 0, 180, 240), g("archer", -18, 0, 200)], r=10, entry=[-26, -20],
                  intro="Something tears at the bridge from below, and these burn what is left on the beach.",
                  more=[[1, [["shield", -30, 6], ["warrior", -22, 7], ["stalker", -35, 0]], "The others leave the fire and come for you!", 0.2], [1, [["brute", -26, 10], ["scout", -32, 8], ["scout", -20, 9]], "One of them carries a whole beam as a club!", 0.25]], how=[PARRY]),
            fight("temple_guard", "The Keepers of the Temple", "Take the temple bank", (20, 126), "breath",
                  [g("shield", 22, 131, 180), g("warrior", 16, 129, 160), g("archer", 27, 129, 220), g("stalker", 13, 125, 90)], r=8, entry=[20, 122], late=True, awake=True,
                  intro="Two more beasts lie on chains beside the drowned temple, and their keepers have heard the horn fall silent.",
                  more=[[1, [["captain", 20, 133], ["sorcerer", 24, 132], ["scout", 14, 131]], "Their captain comes from the tower!", 0.25], [1, [["brute", 20, 133], ["warrior", 27, 126], ["warrior", 12, 129]], "The last keepers of the temple!", 0.3]], how=[WAVE, PARRY]),
            champ("chain_master", "s_nigada", "The Master of the Chains", "Defeat Nigada, who forged the chains", (-39, 128), "makara", "Nobody is left who could forge them again.", ring=9.5, wake=10.0, lamp="third", late=True,
                  how=[{"say": "[s_gift]  Send a wave at him. It tears the chains from him"}, {"say": "Strike while he stands without them"}]),
            fight("last_try", "They Come for the Bridge", "Defend the bridge with Nila", (-26, 66), "bears",
                  [g("warrior", -19, 70, 230), g("shield", -33, 69, 130), g("scout", -17, 65, 270), g("archer", -35, 64, 90)], r=9, entry=[-26, 116], late=True, awake=True, clear=[],
                  intro="Without their beasts they have to do it with their own hands.",
                  more=[[1, [["captain", -26, 58], ["warrior", -16, 68], ["sorcerer", -35, 67]], "Their captain comes up behind you!", 0.25], [1, [["brute", -18, 62], ["brute", -34, 62], ["scout", -26, 57]], "Two big ones climb out of the water. Send the sea at them!", 0.35]], how=[WAVE, PARRY]),
        ],
        "change": {"smiths": {"main": True, "after": "first", "title": "The Camp of the Chain Smiths", "goal": "Defeat the chain smiths before they chain it again", "intro": "They have seen that one of their beasts is free.",
                              "guards": [g("warrior", 25, 74), g("scout", 29, 80), g("brute", 30, 76), g("shield", 24, 80)], "how": [{"say": WAVE}, {"say": PARRY}],
                              "more": [[1, [["warrior", 31, 80], ["stalker", 28, 73], ["scout", 22, 76]], "More come out from behind the forge!", 0.25], [1, [["captain", 30, 81], ["warrior", 32, 76], ["shield", 26, 82]], "The chief smith puts down his hammer and takes his sword!", 0.3]]},
                   "horn": {"after": "smiths"}, "bears": {"goal": "Go to Nila and Nala", "entry": [-26, 70]}},
        "extras": [host([block("b%d" % n, x, z, yaw) for n, (x, z, yaw) in enumerate([(-52, 22, 0), (0, 24, 0), (24, 22, 0), (-52, 8, 0), (6, 8, 0)])]
                        + [block("run%d" % n, x, 10, 0, "run", files=2, rows=16, loose=0.3, stream=46, up=-1.15, flags=0, when=["done:last_try"]) for n, x in enumerate((-28.6, -23.4))],
                        [-76, 0, 60, 34], [[-26, -8, 16], [-26, 40, 6]])],
    },
    "rw_far_shore": {
        "steps": [
            {"type": "line", "id": "army_line", "title": "The Army Comes Over the Bridge", "goal": "Push their line back from the water with the army", "area": [0, 124, 15], "entry": [0, 118], "main": True, "before": "toy", "clear": [[0, 126, 16]],
             "from": [0, 116], "to": [0, 138], "wide": 18, "most": 5, "need": 16, "begin": 0.3, "kinds": ["warrior", "shield", "scout", "warrior", "archer", "captain", "stalker", "warrior", "brute", "sorcerer"],
             "intro": "Thousands pour off the bridge behind you. Ravana's men have to throw them back now, or never.", "done": {"title": "Nobody can throw them back", "lore": "The whole beach is full of vanaras and bears, and still more come."},
             "how": [{"say": "[s_gift]  Call the sea. It breaks a whole row of them"}, {"say": "Stay close to the standard and push it forward"}]},
            champ("stake_setter", "s_shanku", "The Man Who Set the Stakes", "Defeat Shanku, who holds their line together", (0, 130), "toy", "Their line breaks. They run for the stairs in the cliff.", ring=11, wake=11.0, lamp="beach_lamp",
                  how=[{"say": "[s_gift]  Call the sea. It tears his stakes out"}, {"say": "Strike while nothing covers him"}]),
        ],
        "extras": [host([block("bridge%d" % n, x, 20, 0, "run", files=2, rows=40, gap=1.7, loose=0.4, stream=66, up=-1.15, flags=0, when=["done:sand"], then=[{"when": ["done:false_news"], "at": [x, 20], "does": "stand"}]) for n, x in enumerate((-3.2, 3.2))]
                        + [block("f%d" % n, x, z, 0, "fight", files=16, rows=8, gap=1.7, foes=FOES, when=["done:landing"], then=[{"when": ["done:stake_setter"], "at": [x, z], "does": "cheer"}]) for n, (x, z) in enumerate([(-34, 124), (34, 124), (-36, 110), (36, 110), (58, 120), (-58, 120)])]
                        + [block("top%d" % n, x, z, 0, "cheer", when=["done:watch"]) for n, (x, z) in enumerate([(-34, 190), (34, 190), (-36, 206), (36, 206)])],
                        [-66, 100, 66, 214], [[-43, 122, 4], [43, 126, 4], [-39, 114, 9], [0, 125, 20], [0, 188, 16]])],
    },
    # ------------------------------------------------------------ Chapter 9
    "rw_ravanas_court": {
        "steps": [
            # he has just called out his name over the city (Yuddha 41), and he is no envoy any more
            fight("roof_guard", "The Guard of the Palace", "Defeat the captain of the palace guard", (0, 123), "ring_a",
                  [g("captain", 4, 131, 200), g("shield", -3, 132, 180), g("warrior", 9, 127, 230), g("stalker", -9, 128, 130)], r=11, entry=[0, 121], late=True, awake=True, top=13.2,
                  intro="The whole city has heard his name. Now they may strike at him, and he at them.",
                  more=[[1, [["warrior", 8, 133], ["scout", -8, 133], ["scout", 0, 135]], "More of the guard come up the stairs!", 0.25], [1, [["brute", 0, 134], ["shield", -8, 131], ["archer", 8, 134]], "The biggest man in the palace guard!", 0.25]], how=[PARRY]),
            fight("bell_guard", "The Bell Has Gone Silent", "Defeat those who come to see why the bell is silent", (47, 228), "tower",
                  [g("shield", 52, 231, 230), g("warrior", 53, 227, 270), g("stalker", 50, 232, 220)], r=7, entry=[47, 226], late=True, awake=True, top=20.4,
                  more=[[1, [["captain", 52, 230], ["scout", 53, 227]], "Their captain comes over the roof!", 0.3]], how=[PARRY]),
            champ("night_captain", "s_prahari", "The Captain of the Night Watch", "Defeat Prahari, captain of the night watch", (85, 232), "ring_c", "Nobody in the city gives orders any more tonight.", ring=10.5,
                  how=[{"say": "Keep moving while he throws fire"}, {"say": "He waits behind his spear. Strike when he lowers it"}]),
        ],
    },
    "rw_serpent_towers": {
        "steps": [
            # The vanaras shout for joy, Ravana hears it and sends Dhumraksha out (Yuddha 50 and 51). Hanuman kills him there; Angada meets only those who run ahead of him (ours)
            fight("vanguard", "They Heard Us Shout", "Drive back those who have come out of the city", (4, 2), "charge",
                  [g("captain", 8, 10, 200), g("shield", 4, 11, 190), g("warrior", 12, 7, 220), g("stalker", 0, 11, 170), g("archer", 13, 13, 220)], r=10, entry=[2, -3], late=True, awake=True,
                  intro="Rama and Lakshmana are on their feet, and the whole army shouted for joy. In the city they heard it.",
                  more=[[1, [["brute", 9, 12], ["sorcerer", 13, 10], ["warrior", 3, 13]], "More of them come from the gate!", 0.3]], how=[PARRY]),
            champ("nagapala", "s_nagapala", "The Keeper of the Serpents", "Defeat Nagapala, who kept Indrajit's serpents", (22, 10), "t_nights", "Nobody in Lanka will ever throw serpents at them again.", ring=11, wake=11.0, lamp="field",
                  how=[{"say": "[s_gift]  Open the wings close to him. The serpents let go"}, {"say": "Strike while nothing covers him"}]),
        ],
        "mix": False,
    },
    "rw_stealer_of_faces": {
        "steps": [
            champ("machines", "s_yantri", "The Master of the War Machines", "Defeat Yantri, who built the machines on the walls", (2, 62), "polite", "No more stones come over the wall today.", ring=10.5,
                  how=[{"say": "[s_gift]  Garuda's storm tears his shields away"}, {"say": "Run from the mark on the ground. That is where his stone comes down"}]),
        ],
    },
    # ------------------------------------------------------------ Chapter 10
    "rw_waking_1": {
        "steps": [
            # they come through the gap behind those who run (ours)
            fight("hounds", "Who Runs Behind Them", "Defeat those who chase the army", (0, 58), "s_gap",
                  [g("scout", -4, 64, 180), g("scout", 4, 64, 180), g("warrior", 0, 66, 180), g("archer", 3, 69, 180)], r=9, entry=[0, 50], late=True, awake=True, mix=False,
                  intro="It isn't only the giant that frightens them. Somebody is chasing them, and laughing.",
                  more=[[1, [["captain", 0, 68], ["shield", -4, 67], ["warrior", 4, 67]], "Their captain comes through the gap!", 0.2], [1, [["stalker", -5, 66], ["stalker", 5, 66], ["brute", 0, 69]], "The last of the hunters!", 0.25]], how=[PARRY]),
            champ("drummer", "s_bheri", "The One Who Woke Him", "Defeat Bheri, the war drummer", (0, 114), "stays", "The drum is quiet. Only the steps behind the wall go on.", ring=11, lamp="hill",
                  how=[{"say": "[s_jump]  Jump over the ring that runs along the ground"}, {"say": "Strike when he has to catch his breath"}]),
        ],
        "change": {"gap": {"when": ["done:hounds"]}, "hill": {"when": ["done:drummer"]},
                   "hunted": {"more": [[2, [["captain", 0, 123], ["shield", -4, 122], ["scout", 4, 122]], "Their captain wants the ones who cannot run!", 0.2], [1, [["brute", 0, 123], ["warrior", -5, 121], ["warrior", 5, 121], ["archer", 0, 125]], "They come down from both sides of the ridge!", 0.25]]},
                   "wall": {"need": 15, "most": 5, "kinds": ["warrior", "shield", "warrior", "archer", "captain", "scout", "brute", "warrior", "stalker", "sorcerer"]}},
        "extras": [{"do": "host", "id": "host", "at": [0, 0], "plain": [], "troops": [
            {"id": "b%d" % i, "at": [x, 158], "yaw": 0, "files": 8, "rows": 8, "gap": 1.5, "loose": 0.3, "flags": 1, "does": "ready", "when": ["done:s_hill"], "then": [{"when": ["entered:wall"], "at": [x * 1.2, 174], "does": "cheer"}]} for i, x in enumerate([-24, -12, 12, 24])]
            + [{"id": "f%d" % i, "at": [x, z], "yaw": 0, "files": 8, "rows": 8, "gap": 1.8, "loose": 0.6, "does": "fight", "foes": ["r_warrior", "r_shield", "r_pike"], "when": ["done:s_hill"]} for i, (x, z) in enumerate([(-19, 188), (19, 188), (-20, 203), (20, 203)])]}],
    },
    "rw_waking_2": {
        "steps": [
            fight("wagon_raid", "They Want the Ropes", "Keep them away from the ropes", (2, 30), "t_ropes",
                  [g("warrior", -3, 36, 180), g("shield", 3, 38, 180), g("scout", 7, 35, 180), g("archer", 0, 43, 180)], r=10, entry=[1, 26], late=True, awake=True,
                  intro="Somebody on the wall has understood what the ropes are for.",
                  more=[[1, [["captain", 2, 40], ["stalker", -5, 36], ["scout", 8, 38]], "Their captain has a torch in his hand. He wants to burn the ropes!", 0.25]], how=[PARRY]),
            {"type": "line", "id": "before_him", "title": "Those Who Run Before Him", "goal": "Hold the line until he comes", "area": [0, 62, 12], "entry": [0, 56], "main": True, "before": "mountain", "clear": [[0, 62, 13]],
             "from": [0, 52], "to": [0, 76], "wide": 18, "most": 5, "need": 14, "begin": 0.35, "kinds": ["warrior", "shield", "warrior", "archer", "captain", "scout", "brute", "stalker", "warrior", "sorcerer"],
             "intro": "First come the rakshasas who still dare to fight in front of him.", "cries": ["Stand with Angada!", "Hold them!", "For Rama!"], "done": {"title": "They make room", "lore": "All at once they run to both sides. Nobody wants to stand under his feet."}},
        ],
        "extras": [{"do": "host", "id": "host", "at": [0, 0], "plain": [], "troops": [
            {"id": "f%d" % i, "at": [x, z], "yaw": 0, "files": 8, "rows": 8, "gap": 1.8, "loose": 0.6, "flags": 1, "does": "fight", "foes": ["r_warrior", "r_shield", "r_pike"], "when": ["done:t_ropes"], "then": [{"when": ["done:before_him"], "gone": True}]}
            for i, (x, z) in enumerate([(-20, 60), (20, 60), (-34, 62), (34, 62), (-20, 78), (20, 78), (-34, 80), (34, 80)])]}],
        "views": [{"look": "behind", "climb": True, "at": [0, 62], "half": [30, 15], "lies": 0, "yaw": 0, "tilt": 13, "high": 2.2, "shows": 18, "line": False, "cut": False, "follow": True, "when": ["done:wagon_raid", "!done:before_him"]}],
    },
    "rw_rite_1": {
        "steps": [
            fight("smoke_line", "Nobody Is to See the Smoke", "Defeat the guards on the way to the grove", (-8, 101), "grovers",
                  [g("captain", -8, 107, 180), g("shield", -12, 104, 180), g("stalker", -3, 104, 180), g("archer", -9, 111, 180)], r=9, entry=[-11, 93], late=True,
                  intro="Black smoke rises over the trees. Somebody has been burning something there since noon.",
                  more=[[1, [["sorcerer", -7, 110], ["warrior", -12, 107], ["warrior", -3, 108]], "A sorcerer guards them. Strike him first!", 0.25]], how=[PARRY]),
            champ("keeper", "s_vanapala", "The Keeper of the Grove", "Defeat Vanapala, who keeps everybody out of the wood", (8, 128), "edge", "The roots lie still. The way into the dark wood is open.", ring=10.5, lamp="way",
                  how=[{"say": "[s_gift]  Raise a stone beneath him. The roots tear"}, {"say": "Strike while nothing covers him"}]),
        ],
        "change": {"riders": {"more": [[1, [["stalker", -22, 80], ["scout", -10, 86], ["warrior", -16, 89]], "More of them turn back to fight!", 0.2], [1, [["brute", -15, 89], ["shield", -20, 86], ["archer", -9, 88]], "The last of the rear guard!", 0.25]]},
                   "grovers": {"more": [[1, [["stalker", 3, 133], ["stalker", 14, 126], ["shield", 8, 137]], "Something moves between the trunks!", 0.25]]}},
    },
    "rw_rite_2": {
        "steps": [
            fight("wood_1", "Eyes Among the Trunks", "Defeat those who wait in the dark", (3, 50), "r_circle",
                  [g("stalker", -1, 54, 180), g("stalker", 7, 53, 180), g("warrior", 4, 57, 180), g("shield", 1, 57, 180)], r=8, entry=[0, 43], late=True, awake=True,
                  more=[[1, [["captain", 4, 58], ["scout", -2, 56], ["archer", 7, 59]], "Their captain steps out from behind a tree!", 0.2]], how=["[s_gift]  A raised stone stops an arrow, and whoever runs into it falls", PARRY]),
            fight("wood_2", "They Bring More Wood", "Stop those who feed the fires", (2, 89), "r_wheel",
                  [g("brute", 3, 95, 180), g("warrior", -2, 94, 180), g("warrior", 7, 93, 180), g("archer", 2, 98, 180)], r=8, entry=[3, 82], late=True, awake=True,
                  more=[[1, [["shield", -2, 96], ["shield", 6, 96], ["sorcerer", 2, 99]], "Two shields and a sorcerer behind them!", 0.25]]),
            fight("wood_3", "The Watch Before the Altar", "Defeat the watch before the last ring", (-2, 124), "r_altar",
                  [g("captain", -2, 130, 180), g("stalker", -7, 127, 180), g("stalker", 3, 127, 180), g("ghoul", -4, 131, 180), g("ghoul", 1, 131, 180)], r=8, entry=[0, 117], late=True, awake=True,
                  more=[[1, [["brute", -2, 131], ["warrior", -7, 129], ["scout", 3, 129]], "The ground shakes between the roots!", 0.25]], how=[PARRY]),
            fight("wood_4", "Only a Few More Words", "Break through to the altar", (1, 171), "uncle",
                  [g("captain", -2, 176, 180), g("captain", 4, 176, 180), g("shield", 1, 178, 180), g("archer", 1, 181, 180)], r=9, entry=[1, 163], late=True, awake=True,
                  intro="One can hear him already. He is speaking faster now.",
                  more=[[1, [["sorcerer", 1, 180], ["stalker", -5, 176], ["warrior", 6, 176]], "The last who still stand between Lakshmana and the altar!", 0.25]], how=[PARRY]),
        ],
    },
    "rw_last_1": {
        "steps": [
            fight("barricade", "The Barricade at Dawn", "Break through the barricade", (7, 22), "steps",
                  [g("shield", 4, 27, 180), g("shield", 10, 27, 180), g("captain", 7, 29, 180), g("archer", 9, 32, 180)], r=9, entry=[4, 13], late=True,
                  intro="Morning. All along the causeway the army is already fighting.",
                  more=[[1, [["warrior", 3, 29], ["warrior", 11, 29], ["scout", 7, 31]], "More of them jump down from the causeway!", 0.2], [1, [["brute", 7, 31], ["stalker", 2, 27]], "He carries half a gate as his shield!", 0.25]], how=[PARRY]),
        ],
        "change": {"steps": {"more": [[1, [["scout", 0, 56], ["warrior", 6, 56], ["archer", 3, 58]], "More of them come down from the gate. Parry them, one after the other", 0.2],
                                      [1, [["captain", 3, 56], ["shield", -1, 55], ["shield", 7, 55], ["sorcerer", 3, 59]], "Ravana's own men. Strike the sorcerer first!", 0.25]]}},
        "extras": [{"do": "host", "id": "host", "at": [0, 0], "plain": [], "troops": [
            {"id": "f%d" % i, "at": [x, z], "yaw": 0, "files": 8, "rows": 8, "gap": 1.8, "loose": 0.6, "flags": 1, "does": "fight", "foes": ["r_warrior", "r_shield", "r_pike"], "when": ["done:promise"], "then": [{"when": ["done:gate_fight"], "gone": True}]}
            for i, (x, z) in enumerate([(-13, 26), (26, 30), (-16, 44), (-18, 62), (22, 82), (-22, 82)])]}],
    },
    "rw_last_2": {
        "steps": [
            champ("bearer", "s_dhvaja", "The Bearer of the Black Standard", "Defeat Dhvaja, who holds Ravana's army together", (-6, 98), "stand", "The black standard falls, and all along the field they begin to run. The way to Ravana is open.", ring=11.5, lamp="line",
                  how=[{"say": "[s_gift]  Burn his darkness away: fire, sunlight or lightning"}, {"say": "Later he hides in dust: wind, wings or water"}]),
        ],
        "change": {"front": {"need": 18, "most": 5, "kinds": ["warrior", "shield", "scout", "captain", "warrior", "archer", "brute", "shield", "stalker", "warrior", "sorcerer", "scout"]}},
        "extras": [{"do": "host", "id": "host", "at": [0, 0], "plain": [], "troops": [
            {"id": "f%d" % i, "at": [x, z], "yaw": 0, "files": 8 if abs(x) < 30 else 16, "rows": 8, "gap": 1.8, "loose": 0.6, "flags": 1, "does": "fight", "foes": ["r_warrior", "r_shield", "r_pike"], "when": ["done:gold"], "then": [{"when": ["done:stand"], "gone": True}]}
            for i, (x, z) in enumerate([(-22, 52), (21, 52), (40, 62), (-42, 84), (19, 76), (-27, 88), (16, 98), (34, 92), (-30, 112), (18, 116)])]
            + [{"id": "s%d" % i, "at": [x, 34], "yaw": 0, "files": 8, "rows": 8, "gap": 1.5, "loose": 0.2, "flags": 1, "does": "cheer", "when": ["done:gold"], "then": [{"when": ["done:front"], "at": [x * 1.3, 62], "does": "ready"}, {"when": ["done:stand"], "gone": True}]} for i, x in enumerate([-12, 15])]}],
        "views": [{"look": "behind", "climb": True, "at": [-2, 76], "half": [34, 37], "lies": 0, "yaw": 0, "tilt": 13, "high": 2.2, "shows": 18, "line": False, "cut": False, "follow": True, "when": ["done:gold", "!done:bearer"]}],
    },
    "rw_last_3": {
        "steps": [
            # the war is over, and not everybody has heard it (ours). Nobody is hunted down: their leader gives up
            fight("last_guards", "It Is Over", "Stop the men who still fight for Ravana", (5, 19), "to_garden",
                  [g("warrior", 2, 24, 180), g("shield", 8, 24, 180), g("scout", 11, 21, 180), g("archer", 6, 29, 180)], r=9, entry=[5, 12], late=True, awake=True,
                  intro="The fire burns low. Behind the palace somebody is still blowing a war horn.",
                  more=[[1, [["captain", 6, 28], ["shield", 1, 26], ["warrior", 11, 26]], "They don't want to hear that he is dead!", 0.25]], how=[PARRY]),
            champ("gatekeeper", "s_argala", "The Last Gatekeeper", "Make Argala understand that the war is over", (6, 22), "to_garden", "He lays his spear down beside the gate, very carefully, as if he might need it again.", ring=10, lamp="field",
                  how=[{"say": "He waits behind his spear. Let him wait, and strike when he lowers it"}]),
            fight("robbers", "Ravana's Own Men", "Protect the people of Lanka from the robbers", (2, 170), "stones",
                  [g("captain", 2, 176, 180), g("warrior", -3, 174, 180), g("warrior", 7, 174, 180), g("archer", 2, 180, 180)], r=9, entry=[2, 164], late=True, awake=True,
                  intro="They fought for this city until yesterday. Today they break open its doors. Angada has come to help, and there is only one side to stand on.",
                  more=[[1, [["brute", 2, 178], ["scout", -4, 176], ["stalker", 8, 176]], "They won't let go of what they have taken!", 0.25]], how=[PARRY]),
        ],
    },
}


# "Increase the resistance" (Reddy, 1 January): a second wave for fights that had only one. (level, step): (how few are left, kinds, what is told, health given back).
# They come from where the first ones stood, farthest from the way in.
WAVES = {
    ("rw_harvest_lamp", "looters"): (1, "shield warrior scout", "More thieves drop out of the trees!", 0.2),
    ("rw_forbidden_hill", "ambush"): (1, "warrior scout archer", "More torches between the trees!", 0.2),
    ("rw_forbidden_hill", "axe_men"): (2, "shield captain", "Their leader comes up the path!", 0.25),
    ("rw_two_doors", "watch"): (1, "shield scout warrior", "More of them come out from behind the pillars!", 0.2),
    ("rw_two_doors", "guards"): (2, "shield scout scout", "Three more, from both sides!", 0.25),
    ("rw_drowned_fort", "first"): (1, "shield scout archer", "The next watch comes running!", 0.25),
    ("rw_drowned_fort", "tower_watch"): (1, "warrior scout", "Two more come up the stairs!", 0.2),
    ("rw_march", "gorge_post"): (2, "captain stalker", "Their leader steps out of the hut!", 0.25),
    ("rw_march", "walls"): (2, "scout scout warrior", "The last of them come down the pass!", 0.25),
    ("rw_river_sails", "fight_c"): (2, "captain stalker", "Their leader jumps down from the weir!", 0.25),
    ("rw_river_sails", "landing_camp"): (1, "warrior stalker", "Two more crawl out of the tents!", 0.2),
    ("rw_smoke_captain", "f_camp"): (1, "shield stalker archer", "The smoke lets three more out!", 0.25),
    ("rw_sages_curse", "thieves"): (1, "shield stalker ghoul ghoul", "More of them climb out of the cistern!", 0.25),
    ("rw_falling_water", "fouled"): (2, "captain sorcerer ghoul ghoul", "Their captain rises out of the mud!", 0.25),
    ("rw_falling_water", "spring_guard"): (2, "brute ghoul ghoul", "The ground moves. More of them!", 0.25),
    ("rw_sleeping_asura", "feeders"): (2, "brute stalker ghoul ghoul ghoul", "Something bigger smelled the food!", 0.3),
    ("rw_waiting_fires_1", "dune_post"): (1, "warrior stalker scout", "Three more run down from the hill!", 0.25),
    ("rw_waiting_fires_1", "wreckers"): (1, "captain brute scout", "Their captain comes with the biggest of them!", 0.25),
    ("rw_waiting_fires_4", "huts"): (1, "captain scout shield warrior", "More torches come along the beach!", 0.25),
    ("rw_waiting_fires_4", "reef"): (1, "warrior stalker scout", "They climb onto the rocks behind you!", 0.25),
    ("rw_waiting_fires_4", "dune_guard"): (2, "brute warrior scout", "The rest of the watch comes!", 0.25),
    ("rw_stolen_shadows", "beach_watch"): (2, "captain sorcerer scout scout", "The other watch has heard them!", 0.25),
    ("rw_stolen_shadows", "thieves"): (1, "captain scout warrior", "Their captain wants the nets back!", 0.2),
    ("rw_c2_27_maya", "followers"): (1, "brute ghoul ghoul", "Something heavy comes out of the tunnel behind them!", 0.25),
}
