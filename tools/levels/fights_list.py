"""What fights.py adds, level by level."""
from fights import PARRY, champ, fight, g, key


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
        "change": {"gate": {"goal": "Defeat the leader who keeps the key of the gate", "guards": [g("warrior", -4, 153), g("scout", 5, 155), g("captain", 0, 162, 180, 220), g("archer", 6, 164), g("brute", -6, 161)],
                            "more": [[2, [["warrior", -7, 166], ["scout", 7, 166], ["shield", 3, 168]], "More of them come from the gate!", 0.2]]}},
    },
    "rw_harvest_lamp": {
        "steps": [
            fight("foot_post", "The Men at the Foot of the Hill", "Defeat the leader and his men who bar the way up", (3, 112), "keeper",
                  [g("captain", 4, 117, 180), g("warrior", 0, 114, 180), g("warrior", 7, 113, 180), g("archer", 5, 121, 180)], r=9, entry=[1, 100], how=[PARRY],
                  more=[[2, [["shield", 2, 121], ["scout", 8, 119]], "They call down the rest of their men!", 0.2]]),
            champ("oil_chief", "s_kanka", "The Chief of the Oil Thieves", "Defeat Kanka before he puts the lamp out", (30, 196), "lights", "Nobody is left on this hill who wants it dark.", ring=10, wake=12.0),
        ],
        "lamps": [{"id": "lane_end", "name": "The end of the street", "at": [-3.5, 96], "wake": [0, 96]}],
    },
    "rw_forbidden_hill": {"steps": [champ("snare_setter", "s_jalaka", "The Snare Setter", "Defeat Jalaka, who set the snares", (38, 64), "crossing", "Nobody on this side of the gorge can stop you now.", ring=10)], "lamps": [{"id": "sala", "name": "Below the woodcutters' camp", "at": [21, 41], "wake": [23, 39]}]},
    # ------------------------------------------------------------ Chapter 2
    "rw_two_doors": {
        "steps": [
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
        "steps": [champ("log_man", "s_kharaka", "The Man with the Logs", "Defeat Kharaka. He is standing in wet ground", (124, 120), "path", "The way to Rama's cave is free.", ring=10.5)],
        "change": {"looters": {"more": [[1, [["captain", 47, 42], ["scout", 44, 45], ["archer", 50, 45]], "Their leader comes down the hill!", 0.25]]}},
    },
    "rw_drowned_fort": {
        "steps": [
            fight("tower_watch", "The Watch on the Bell Tower", "Defeat the leader and his archers on the tower", (10, 92), "roof",
                  [g("captain", 11, 95, 180), g("shield", 7, 93, 180), g("archer", 15, 96, 200), g("stalker", 14, 88, 180)], r=8, entry=[9, 86], how=[PARRY], late=True),
            key("tower_key", "The Key under the Bells", "Take their leader's key", (10, 91), "roof", "The lower gate is unlocked", "Only the bronze heart keeps it shut now. It wants lightning."),
            champ("fort_captain", "s_kota", "The Captain of the Fort", "Defeat Kota in his bronze armour", (0, 118), "gate_falls", "The men on the walls throw down their bows and climb out over the back.", ring=10),
        ],
        "change": {"gd": {"when": ["done:tower_key"]}},
    },
    # ------------------------------------------------------------ Chapter 4
    "rw_march": {
        "change": {"snarers": {"more": [[1, [["captain", 28, 50], ["scout", 31, 45], ["shield", 18, 48], ["archer", 33, 52]], "Their leader comes. The key of the cages hangs at his belt!", 0.25]]},
                   "cages": {"by": "", "verb": "Unlock the cage", "hold": 0.5}},
        "steps": [
            key("cage_key", "The Key of the Cages", "Take their leader's key", (25, 46), "cages", "The key fits every cage", "They only had one lock for all of them."),
            fight("gorge_post", "The Trappers' Post", "Defeat the men who hold the road to the mill", (67, 141), "walls",
                  [g("shield", 65, 138, 180), g("warrior", 70, 140, 180), g("scout", 62, 137, 180), g("archer", 76, 147, 200), g("brute", 71, 144, 180)], r=9, entry=[62, 131]),
            champ("beast_catcher", "s_mriga", "The Beast Catcher", "Defeat Mriga, who wants his bears back", (112, 168), "bridge_c", "The bears walk past him, one after another. Not one of them looks at him.", ring=10),
        ],
    },
    "rw_river_sails": {
        "steps": [
            fight("landing_camp", "The Camp at the Landing", "Defeat the leader of the camp and his men", (114, 444), "t_end",
                  [g("captain", 111, 446, 90), g("shield", 114, 449, 100), g("warrior", 112, 441, 90), g("scout", 109, 443, 90), g("archer", 107, 448, 90)], r=9, entry=[113, 443.5], how=[PARRY]),
            champ("river_captain", "s_nauka", "The River Robbers' Captain", "Defeat Nauka. Use the wind against his shield", (113, 445), "t_end", "Upriver they are already taking the chains down.", ring=10),
        ],
    },
    "rw_smoke_captain": {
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
        "steps": [champ("well_drinker", "s_shosha", "The Drinker of Wells", "Defeat Shosha, who drank the wells dry", (94, 203), "", "", ring=11)],
        "change": {"breakers": {"more": [[1, [["captain", 82, 80], ["stalker", 79, 84], ["warrior", 84, 77]], "Their captain comes!", 0.25]]},
                   "terraces": {"more": [[2, [["captain", 94, 212], ["sorcerer", 98, 210]], "Their captain comes!", 0.25]]}},
    },
    "rw_falling_water": {
        "steps": [
            fight("spring_guard", "The Watch at the Spring", "Defeat the captain and his watch on the plateau", (0, 114), "home",
                  [g("captain", 0, 118, 180), g("shield", -4, 116, 180), g("stalker", 5, 115, 180), g("archer", -7, 121, 180), g("sorcerer", 6, 121, 180)], r=10, entry=[0, 106]),
            champ("baked_one", "s_kathora", "The Baked One", "Defeat Kathora. Rain softens his hide", (0, 114), "home", "The clay washes away, and the plateau is quiet.", ring=10.5),
        ],
    },
    # ------------------------------------------------------------ Chapter 6
    "rw_c2_25_cave": {
        "steps": [champ("eldest", "s_andha", "The Eldest of the Crawlers", "Defeat Andha in the long hall", (33.2, -58.7), "gold", "Nothing crawls in the hall any more.", ring=10)],
        "change": {"hall": {"more": [[2, [["stalker", 37, -64], ["stalker", 28, -64], ["ghoul", 33, -66], ["ghoul", 40, -58]], "More of them crawl out of the dark!", 0.25]]}},
    },
    "rw_c2_26_sun": {
        "steps": [champ("borrowed", "s_chhadma", "The Borrowed Shape", "Defeat Chhadma. Only the living one has a shadow", (0, 0), "s_spring", "The last shadow in the hall belongs to you.", ring=11)],
        "change": {"ray": {"keeps": ["done:s_wheels"]}, "hall": {"fight": "borrowed"}, "shadows": {"entry": [0, 0], "more": [[2, [["brute", -7, 4], ["stalker", 4, -7]], "Two more shadows rise from the floor!", 0.25]]}},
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
            {**key("dune_oil", "The Oil of the Watch", "Take the jar of oil from their camp", (11, 130), "pair", "Now both bowls have oil", "They had taken it out of the bowls, so that no fire could burn there."),
             "what": "jar", "verb": "Take the oil", "how": [{"say": "Go to the jar of oil in their camp"}, {"say": "Hold [s_interact]  Take the oil"}], "entry": [11, 128]},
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
                  more=[[1, [["warrior", 8, 133], ["scout", -8, 133], ["scout", 0, 135]], "More of the guard come up the stairs!", 0.25]], how=[PARRY]),
            fight("bell_guard", "The Bell Has Gone Silent", "Defeat those who come to see why the bell is silent", (47, 228), "tower",
                  [g("shield", 52, 231, 230), g("warrior", 53, 227, 270), g("stalker", 50, 232, 220)], r=7, entry=[47, 226], late=True, awake=True, top=20.4,
                  more=[[0, [["captain", 52, 230], ["scout", 53, 227]], "Their captain comes over the roof!", 0.3]], how=[PARRY]),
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
    ("rw_c2_27_maya", "followers"): (1, "brute ghoul ghoul", "Something heavy comes out of the tunnel behind them!", 0.25),
}
