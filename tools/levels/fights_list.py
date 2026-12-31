"""What fights.py adds, level by level."""
from fights import PARRY, fight, g, key

# Why each leader stands there: what he calls when Angada comes near. fights.py writes it into the story of the level.
CALLS = {
    "lane_post": ("rw_fire_grove", "leader", "There's the boy who put our fire out! Don't let him through!"),
    "foot_post": ("rw_harvest_lamp", "leader", "Nobody goes up to that lamp tonight. Let them all think the city has fallen."),
    "bar_men": ("rw_two_doors", "leader", "This road is closed. Nobody goes near that temple until we've carried the gold out."),
    "tower_watch": ("rw_drowned_fort", "leader", "Keep him off the tower! As long as that gate stays shut, nobody can throw us out."),
    "gorge_post": ("rw_march", "leader", "So you're the one who opened our cages. Those bears were worth a lot of gold."),
    "landing_camp": ("rw_river_sails", "leader", "That was our chain you broke. Nobody takes a boat down this river without paying us."),
    "spring_guard": ("rw_falling_water", "r_captain", "If this river runs again, they'll all live to reach the sea. Stop him!"),
    "dune_post": ("rw_waiting_fires_1", "r_captain", "The king wants this coast dark. Put that light out!"),
    "dune_guard": ("rw_waiting_fires_4", "r_captain", "The one who burned our city is flying home. He isn't going to find a light here."),
    "beach_watch": ("rw_stolen_shadows", "r_captain", "You burned our boats! How are we supposed to get home now?"),
}

LEVELS = {
    # ------------------------------------------------------------ Chapter 1
    "rw_fire_grove": {
        "steps": [
            fight("lane_post", "The Lane Guards", "Defeat the leader and his men on the lane", (-14, 107), "t_wall",
                  [g("captain", -15, 108, 60, 100), g("warrior", -13, 111, 90), g("scout", -13, 103, 90)], r=7, entry=[-4, 106], how=[PARRY]),
            key("gate_key", "The Key of the Gate", "Take their leader's key", (0, 158), "t_gate", "The gate is open", "The key turns, and the great leaves swing back."),
        ],
        # no "keeps": who wades down the river gets past the gate (never by accident), but nothing begins there: the talk and the boss wait for the key's step
        "pieces": [{"kind": "gate", "id": "grove_gate", "at": [0, 175.5], "yaw": 180, "stay": -1, "tall": 7, "wide": 4.4, "when": ["done:gate_key"]},
                   {"kind": "block", "id": "grove_wall_a", "at": [6.7, 176], "yaw": 180, "wide": 7.6, "deep": 1.4, "high": 7},
                   {"kind": "block", "id": "grove_wall_b", "at": [-6.7, 176], "yaw": 180, "wide": 7.6, "deep": 1.4, "high": 7}],
        "mounts": [{"at": [s * 17, 176], "to": [s * 95, 180], "wide": 8, "high": 13, "flat": 2, "step": 0, "rough": 0.8, "slick": True} for s in (1, -1)],
        "limits": [{"at": [0, 176], "half": [14, 4], "off": ["climb"], "why": "The wall is polished smooth"}],
        "change": {"gate": {"goal": "Defeat the leader who keeps the key of the gate", "guards": [g("warrior", -4, 153), g("scout", 5, 155), g("captain", 0, 162, 180, 220), g("archer", 6, 164), g("brute", -6, 161)]}},
    },
    "rw_harvest_lamp": {
        "steps": [
            fight("foot_post", "The Men at the Foot of the Hill", "Defeat the leader and his men who bar the way up", (3, 112), "keeper",
                  [g("captain", 4, 117, 180), g("warrior", 0, 114, 180), g("warrior", 7, 113, 180), g("archer", 5, 121, 180)], r=9, entry=[1, 100], how=[PARRY]),
        ],
        "lamps": [{"id": "lane_end", "name": "The end of the street", "at": [-3.5, 96], "wake": [0, 96]}],
    },
    "rw_forbidden_hill": {"lamps": [{"id": "sala", "name": "Below the woodcutters' camp", "at": [21, 41], "wake": [23, 39]}]},
    # ------------------------------------------------------------ Chapter 2
    "rw_two_doors": {
        "steps": [
            fight("bar_men", "The Camp on the Temple Road", "Defeat the leader who has the key of the second court", (-9, 70), "changing",
                  [g("captain", -10, 74, 180), g("shield", -6, 71, 180), g("warrior", -13, 70, 180), g("archer", -11, 77, 180)], r=8, entry=[0, 66], how=[PARRY], late=True),
            key("court_key", "The Key of the Second Court", "Take their leader's key", (-9, 70), "changing", "The second court is open", "The bronze bars sink into the ground."),
        ],
        "lamps": [{"id": "road", "name": "The temple road", "at": [-4.5, 57], "wake": [-1, 57]}],
        "change": {"barsB": {"when": ["done:court_key"], "why": "This gate is locked. The leader of the men on the temple road has the key."},
                   "galleries": {"done": {"title": "The galleries are passed", "lore": "One opened the way, the other went. Then the other way round."}}},
    },
    # ------------------------------------------------------------ Chapter 3
    "rw_four_months": {
        "change": {"looters": {"more": [[1, [["captain", 47, 42], ["scout", 44, 45], ["archer", 50, 45]], "Their leader comes down the hill!", 0.25]]}},
    },
    "rw_drowned_fort": {
        "steps": [
            fight("tower_watch", "The Watch on the Bell Tower", "Defeat the leader and his archers on the tower", (10, 92), "roof",
                  [g("captain", 11, 95, 180), g("shield", 7, 93, 180), g("archer", 15, 96, 200), g("stalker", 14, 88, 180)], r=8, entry=[9, 86], how=[PARRY], late=True),
            key("tower_key", "The Key under the Bells", "Take their leader's key", (10, 91), "roof", "The lower gate is unlocked", "Only the bronze heart keeps it shut now. It wants lightning."),
        ],
        "change": {"gd": {"when": ["done:tower_key"]}},
    },
    # ------------------------------------------------------------ Chapter 4
    "rw_march": {
        "steps": [
            fight("gorge_post", "The Trappers' Post", "Defeat the men who hold the road to the mill", (67, 141), "walls",
                  [g("shield", 65, 138, 180), g("warrior", 70, 140, 180), g("scout", 62, 137, 180), g("archer", 76, 147, 200), g("brute", 71, 144, 180)], r=9, entry=[62, 131]),
        ],
    },
    "rw_river_sails": {
        "steps": [
            fight("landing_camp", "The Camp at the Landing", "Defeat the leader of the camp and his men", (114, 444), "t_end",
                  [g("captain", 111, 446, 90), g("shield", 114, 449, 100), g("warrior", 112, 441, 90), g("scout", 109, 443, 90), g("archer", 107, 448, 90)], r=9, entry=[113, 443.5], how=[PARRY]),
        ],
    },
    "rw_smoke_captain": {
        "steps": [
            key("wall_key", "The Key of the Road Wall", "Take their leader's key", (24, 73), "first_pit", "The road wall is open", "The key turns. Behind the wall the smoke is thick."),
        ],
        # no "keeps": the shoulders of the rock can be climbed round; the smoke behind waits for the key's step all the same
        "pieces": [{"kind": "gate", "id": "road_gate", "at": [0, 103], "yaw": 180, "stay": -1, "tall": 10, "wide": 4.4, "when": ["done:wall_key"]},
                   {"kind": "block", "id": "road_wall_a", "at": [9.4, 103], "yaw": 180, "wide": 13, "deep": 1.4, "high": 15},
                   {"kind": "block", "id": "road_wall_b", "at": [-9.4, 103], "yaw": 180, "wide": 13, "deep": 1.4, "high": 15}],
        "limits": [{"at": [0, 103], "half": [30, 14], "off": ["climb", "trees"], "why": "The wall is smooth, and the scorched trees do not bear him"}],
    },
    # ------------------------------------------------------------ Chapter 5: from here on rakshasas
    "rw_sages_curse": {
        "change": {"breakers": {"more": [[1, [["captain", 82, 80], ["stalker", 79, 84], ["warrior", 84, 77]], "Their captain comes!", 0.25]]},
                   "terraces": {"more": [[2, [["captain", 94, 212], ["sorcerer", 98, 210]], "Their captain comes!", 0.25]]}},
    },
    "rw_falling_water": {
        "steps": [
            fight("spring_guard", "The Watch at the Spring", "Defeat the captain and his watch on the plateau", (0, 114), "home",
                  [g("captain", 0, 118, 180), g("shield", -4, 116, 180), g("stalker", 5, 115, 180), g("archer", -7, 121, 180), g("sorcerer", 6, 121, 180)], r=10, entry=[0, 106]),
        ],
    },
    # ------------------------------------------------------------ Chapter 6
    "rw_c2_25_cave": {
        "change": {"hall": {"more": [[2, [["stalker", 37, -64], ["stalker", 28, -64], ["ghoul", 33, -66], ["ghoul", 40, -58]], "More of them crawl out of the dark!", 0.25]]}},
    },
    "rw_c2_26_sun": {
        "change": {"shadows": {"entry": [0, 0], "more": [[2, [["brute", -7, 4], ["stalker", 4, -7]], "Two more shadows rise from the floor!", 0.25]]}},
    },
    "rw_c2_27_maya": {
        "steps": [
            fight("followers", "Out of the Cave", "Defeat the ghouls who followed you from the cave", (0, 2), "s_front",
                  [g("ghoul", -3, 4, 270), g("ghoul", 3, 6, 270), g("ghoul", -2, -4, 270), g("ghoul", 3, -2, 270), g("stalker", 4, 2, 270)], r=7, entry=[-9, 2]),
        ],
    },
    # ------------------------------------------------------------ Chapter 7
    "rw_hanumans_leap": {
        "change": {"raiders": {"more": [[1, [["captain", 31, 24], ["shield", 28, 26]], "Their captain wades ashore!", 0.3]]}},
    },
    "rw_waiting_fires_1": {
        "steps": [
            fight("dune_post", "The Watch on the Dunes", "Defeat the captain and his men on the dunes", (11, 126), "wreckers",
                  [g("captain", 11, 130, 180), g("shield", 14, 128, 180), g("scout", 8, 127, 180), g("archer", 13, 134, 180)], r=8, entry=[12, 115]),
        ],
    },
    "rw_waiting_fires_4": {
        "steps": [
            fight("dune_guard", "The Last Watch", "Defeat the captain and his men on the dunes", (11, 128), "beacons",
                  [g("captain", 11, 132, 180), g("shield", 14, 130, 180), g("stalker", 8, 129, 180), g("sorcerer", 12, 137, 180), g("archer", 7, 135, 180)], r=9, entry=[12, 117]),
        ],
    },
    "rw_stolen_shadows": {
        "steps": [
            fight("beach_watch", "The Watch on the Long Beach", "Defeat the captain and his watch", (7, 100), "seizer",
                  [g("captain", 8, 105, 180), g("shield", 4, 103, 180), g("stalker", 10, 101, 180), g("archer", 3, 109, 180), g("warrior", 8, 99, 180)], r=9, entry=[4, 88]),
        ],
    },
}
