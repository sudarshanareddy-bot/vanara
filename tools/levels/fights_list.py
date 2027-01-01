"""What fights.py adds, level by level."""
from fights import PARRY, camp, champ, fight, g, key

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
                  more=[[1, [["warrior", 8, 133], ["scout", -8, 133], ["scout", 0, 135]], "More of the guard come up the stairs!", 0.25]], how=[PARRY]),
            fight("bell_guard", "The Bell Has Gone Silent", "Defeat those who come to see why the bell is silent", (47, 228), "tower",
                  [g("shield", 52, 231, 230), g("warrior", 53, 227, 270), g("stalker", 50, 232, 220)], r=7, entry=[47, 226], late=True, awake=True, top=20.4,
                  more=[[0, [["captain", 52, 230], ["scout", 53, 227]], "Their captain comes over the roof!", 0.3]], how=[PARRY]),
        ],
    },
    "rw_serpent_towers": {
        "steps": [
            # The vanaras shout for joy, Ravana hears it and sends Dhumraksha out (Yuddha 50 and 51). Hanuman kills him there; Angada meets only those who run ahead of him (ours)
            fight("vanguard", "They Heard Us Shout", "Drive back those who have come out of the city", (4, 2), "t_nights",
                  [g("captain", 8, 10, 200), g("shield", 4, 11, 190), g("warrior", 12, 7, 220), g("stalker", 0, 11, 170), g("archer", 13, 13, 220)], r=10, entry=[2, -3], late=True, awake=True,
                  intro="Rama and Lakshmana are on their feet, and the whole army shouted for joy. In the city they heard it.",
                  more=[[1, [["brute", 9, 12], ["sorcerer", 13, 10], ["warrior", 3, 13]], "More of them come from the gate!", 0.3]], how=[PARRY]),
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
