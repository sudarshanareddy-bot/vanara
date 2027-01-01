"""What fights.py adds, level by level."""
from fights import PARRY, champ, fight, g, key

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
    "rw_rama_ocean": {
        # was a side goal. Shuka came to turn Sugriva away from Rama (Yuddha 20); these waited for his sign among the palms (ours)
        "steps": [
            fight("spies", "The Others Who Came", "Drive the spies out of the palms", (32, 7), "evening1",
                  [g("captain", 34, 7), g("shield", 36, 4), g("scout", 32, 11), g("scout", 35, 3), g("stalker", 37, 9)], r=8, entry=[24, 6],
                  intro="Shuka did not come alone. The others have been waiting among the palms for his sign.",
                  more=[[1, [["sorcerer", 40, 8], ["archer", 41, 4], ["warrior", 38, 11]], "The rest of them break cover!", 0.25]], how=[PARRY]),
        ],
    },
    "rw_smallest_builder": {
        "steps": [
            # only Nala can build it (Yuddha 22): without him the bridge ends here. That they come for him is ours
            fight("nala_hunt", "They Want Nala", "Keep them away from Nala", (0, 121), "last_gap",
                  [g("stalker", 9, 124, 270), g("stalker", -9, 118, 90), g("shield", 12, 120, 270), g("scout", 13, 124, 270)], r=9, entry=[0, 118], late=True, awake=True,
                  intro="Stones can be laid again. But nobody else can build this bridge, and now they know it.",
                  more=[[1, [["captain", 12, 122], ["sorcerer", 15, 119], ["warrior", 10, 118]], "Their captain comes out of the water!", 0.25]], how=[PARRY, "The sorcerer guards one of the others. Strike the sorcerer first"]),
        ],
    },
    "rw_chained_beasts": {
        "steps": [
            fight("chain_master", "The Master of the Chains", "Defeat the master of the chains and his men", (-38, 128), "makara",
                  [g("captain", -40, 132, 180), g("brute", -44, 128, 120), g("shield", -36, 132, 180), g("archer", -45, 133, 130), g("sorcerer", -41, 135, 180)], r=9, entry=[-36, 124], late=True, awake=True,
                  intro="He forged the chains, and he drove the beasts against the bridge.", how=[PARRY, "The sorcerer guards one of the others. Strike the sorcerer first"]),
        ],
        "change": {"smiths": {"main": True, "after": "first", "goal": "Defeat the chain smiths before they chain it again", "intro": "They have seen that one of their beasts is free.",
                              "guards": [g("warrior", 25, 74), g("scout", 29, 80), g("brute", 30, 76), g("shield", 24, 80)],
                              "more": [[1, [["warrior", 31, 80], ["stalker", 28, 73]], "Two more come out from behind the forge!", 0.25]]},
                   "horn": {"after": "smiths"}},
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
    ("rw_c2_27_maya", "followers"): (1, "brute ghoul ghoul", "Something heavy comes out of the tunnel behind them!", 0.25),
}
