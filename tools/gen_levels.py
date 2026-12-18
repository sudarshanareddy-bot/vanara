#!/usr/bin/env python3
"""Makes the first draft of all 100 level files from the design doc's level list.

Run from the project folder:   python3 tools/gen_levels.py

Each level gets a layout from a template (trail, lake, forest, cave, city, shore,
bridge, battlefield, arena...), enemies from its chapter, its story steps, its
cutscenes and its lore card. Level 15 (The Valley Trial) is hand-built from the
browser prototype instead.

These are DRAFTS to refine in the in-game level editor. A level that has been
edited by hand is marked "handmade": true and this tool will not overwrite it
(use --force to overwrite anyway).
"""
import json, math, os, random, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LEVELS = os.path.join(ROOT, "levels")

# ------------------------------------------------------------------ level list
# num, name, what you do, source, template, goal, extras
# goal: explore | fight | boss | collect | light | defend | talk | swing | stealth
L = [
 # Chapter 1: Kishkindha
 (1, "Prince of Kishkindha", "Run and jump through King Vali's palace gardens", "Side story", "garden", "explore", {}),
 (2, "Vali's Training Ground", "Learn the gada combo and dodge roll from your father's warriors", "Side story", "arena", "fight", {"enemies": ["illusion"] * 4, "npc": "vali"}),
 (3, "The Mango Groves", "Shake trees for fruit, light your first shrine diya", "Side story", "forest", "collect", {"trees": ["mango"] * 6}),
 (4, "The Banyan Woods", "Hide in canopies from wild boars, swing on hanging roots", "Side story", "forest", "boss", {"trees": ["banyan"] * 5, "enemies": ["boar"] * 3, "boss": "boar_alpha_enemy", "swing": True}),
 (5, "Pampa Lake", "Leap across the lake stones and spot two strangers in bark clothes: Rama and Lakshmana", "Valmiki", "lake", "talk", {"npc2": ["rama", "lakshmana"]}),
 (6, "Rishyamukha Border", "Scout the hill your father cannot enter because of sage Matanga's curse", "Valmiki", "climb", "explore", {"enemies": ["snake"] * 3}),
 (7, "The Seven Sala Trees", "Watch from hiding as Rama pierces seven sala trees with one arrow", "Valmiki", "forest", "stealth", {"trees": ["sal"] * 7, "enemies": ["scout"] * 2}),
 (8, "The Duel", "Race through the chaos of Vali and Sugriva's duel; Vali falls to Rama's arrow", "Valmiki", "trail", "explore", {"enemies": ["boar"] * 2}),
 (9, "Tara's Grief", "Perform your father's funeral rites and light the lamps", "Valmiki", "city", "light", {"npc": "tara", "shrines": 3}),
 (10, "The Crown Prince", "Sugriva is crowned and names you yuvaraja (crown prince); run errands in the city", "Valmiki", "city", "collect", {"npc": "sugriva", "bench": True}),
 (11, "Monsoon on Prasravana", "Carry supplies to Rama's cave through four months of flooding rain", "Valmiki", "river", "explore", {"biome": "night", "npc_end": "rama"}),
 (12, "Spy in the Rain", "Chase a stranger across rooftops at night: Shuka, Ravana's spy, escapes", "Side story", "city", "fight", {"biome": "night", "enemies": ["shapeshifter", "spy", "spy"]}),
 (13, "Lakshmana's Anger", "Lakshmana arrives furious that Sugriva forgot his promise; race to warn the king", "Valmiki", "trail", "explore", {"traps": 6, "npc_end": "sugriva"}),
 (14, "Calling the Armies", "Summon Vanara and bear tribes from distant mountains, Jambavan's bears among them", "Valmiki", "trail", "talk", {"npc2": ["bear", "vanara_soldier"], "enemies": ["boar"] * 2}),
 (15, "The Valley Trial", "Slide, leap and climb to the old temple to prove you can lead", "Side story", "valley", "boss", {}),
 (16, "The Four Directions", "Sugriva sends four search parties with a one-month deadline; pick your southern team", "Valmiki", "city", "talk", {"npc": "sugriva", "npc2": ["hanuman", "jambavan", "nila"], "power": "tree_club"}),
 # Chapter 2: The Search South
 (17, "Leaving Kishkindha", "March out with Hanuman, Jambavan, Nila, Tara, Gandhamadana, Mainda and Dvivida", "Valmiki", "trail", "explore", {"allies": ["hanuman", "jambavan"], "enemies": ["boar"] * 2}),
 (18, "Vindhya Foothills", "Search the caves and ravines of the Vindhya hills", "Valmiki", "climb", "fight", {"enemies": ["scout", "scout", "dart_scout"]}),
 (19, "The Cursed Forest", "Cross sage Kandu's forest, left with no fruit or water by his curse", "Valmiki", "forest", "explore", {"biome": "night", "trees": ["khair"] * 6, "enemies": ["pishacha"] * 4}),
 (20, "The Great Asura", "A huge asura attacks; you strike him down, thinking he is Ravana", "Valmiki", "arena", "boss", {"boss": "forest_asura", "biome": "forest"}),
 (21, "Bamboo Thickets", "Slip through bamboo groves and gather poles", "Side story", "forest", "collect", {"trees": ["bamboo"] * 8, "bench": True, "collect": "bamboo"}),
 (22, "River of Crocodiles", "Swing on arjuna trees over a crocodile river", "Side story", "river", "swing", {"trees": ["arjuna"] * 4, "enemies": ["croc"] * 3}),
 (23, "Villages of the South", "Help villagers against raiders, ask if anyone has seen Sita", "Side story", "city", "fight", {"npc": "villager", "enemies": ["raider", "scout", "scout"]}),
 (24, "Thirst", "The party is exhausted; follow wet-winged birds to a hidden cave", "Valmiki", "trail", "explore", {"biome": "golden", "end_decor": "cave"}),
 (25, "Rikshabila Cave", "Enter the pitch-dark cave holding each other's hands", "Valmiki", "cave", "explore", {"enemies": ["snake"] * 3, "traps": 4}),
 (26, "The Golden Grove", "Explore golden trees and a palace built by the asura architect Maya", "Valmiki", "forest", "fight", {"biome": "golden", "enemies": ["illusion"] * 4}),
 (27, "Swayamprabha's Hall", "The ascetic Swayamprabha feeds the party and tells Maya's story", "Valmiki", "city", "talk", {"biome": "golden", "npc": "swayamprabha", "scrolls": 3}),
 (28, "The Golden Guardian", "A golden statue left by Maya wakes as you leave", "Side story", "arena", "boss", {"biome": "golden", "boss": "golden_guardian", "power": "boulder"}),
 (29, "Eyes Closed", "Swayamprabha carries you out if you close your eyes; move by sound alone", "Valmiki", "cave", "explore", {"biome": "night"}),
 (30, "The Deadline Passes", "The month is over; you resolve to fast to death rather than face Sugriva", "Valmiki", "shore", "talk", {"npc": "hanuman", "npc2": ["jambavan"]}),
 (31, "Sampati's Cliff", "Climb to the old vulture Sampati, tell him of his brother Jatayu's death, and watch his wings grow back", "Valmiki", "climb", "talk", {"npc_top": "sampati"}),
 (32, "Who Can Leap?", "Every Vanara says how far he can leap; you claim 100 yojanas, but the leader must stay; Jambavan wakes Hanuman's power", "Valmiki", "shore", "talk", {"npc": "jambavan", "npc2": ["hanuman"], "power": "leap"}),
 # Chapter 3: The Shore
 (33, "Mahendra Hill", "Clear the hilltop as Hanuman grows huge and leaps across the sea", "Valmiki", "climb", "fight", {"enemies": ["boar", "boar", "snake"], "npc_top": "hanuman"}),
 (34, "Shore Camp", "Build the waiting camp: shelters, workbench, watch fires", "Side story", "shore", "collect", {"bench": True, "trees": ["palm"] * 5, "collect": "fibre"}),
 (35, "Palm Coast", "Scout the coast, drop coconuts on crabs, collect palm-leaf scrolls", "Side story", "shore", "collect", {"trees": ["palm"] * 6, "enemies": ["crab"] * 3, "scrolls": 3, "collect": "scroll"}),
 (36, "Salt Marshes", "Cross marshes full of rakshasa snares", "Side story", "river", "explore", {"traps": 8, "enemies": ["raider"]}),
 (37, "Rakshasa Boats", "Ravana's scouts land at night; Shuka leads them and escapes again", "Side story", "shore", "fight", {"biome": "night", "enemies": ["raider", "scout", "scout", "shapeshifter"], "boats": True}),
 (38, "Night Tide", "Fight on rocks as the tide rises and falls", "Side story", "lake", "fight", {"biome": "night", "enemies": ["crab", "sea_serpent", "raider"]}),
 (39, "The Shadow Seizer", "A sea rakshasi grabs Vanaras by their shadows, like Simhika did to Hanuman", "Side story", "arena", "boss", {"biome": "shore", "boss": "chhayagrahi", "trees": ["palm"] * 4}),
 (40, "Fire on the Horizon", "Lanka burns far away; fleeing rakshasa boats hit the shore", "Valmiki (burning) / Side story (boats)", "shore", "defend", {"enemies": ["raider", "scout", "scout", "raider", "soldier"], "boats": True}),
 (41, "Hanuman Returns", "Hanuman lands with a great roar; the camp celebrates", "Valmiki", "shore", "talk", {"npc": "hanuman"}),
 (42, "The March North", "Hurry home with the news", "Valmiki", "trail", "explore", {"enemies": ["boar"] * 3, "traps": 3}),
 (43, "Madhuvana: Sneaking In", "You let the party enjoy Sugriva's royal honey grove", "Valmiki", "forest", "stealth", {"enemies": ["guard"] * 3}),
 (44, "Madhuvana: The Feast", "Grab honey while guards chase the party", "Valmiki", "forest", "collect", {"enemies": ["guard"] * 4, "collect": "honey", "honey": 5}),
 (45, "Dadhimukha's Chase", "Old Dadhimukha, Sugriva's uncle, chases you out; beat him with tossed fruit, never hurt him", "Valmiki", "arena", "boss", {"boss": "dadhimukha", "biome": "forest", "pebbles": 8}),
 (46, "Vali's Memory", "Sugriva knows the search succeeded; you visit your father's resting place and face his spirit's trial", "Valmiki (news) / Side story (trial)", "arena", "fight", {"npc": "vali", "enemies": ["illusion"] * 5, "power": "grip"}),
 # Chapter 4: Rama Setu
 (47, "Carrying Lakshmana", "March south with Lakshmana riding on your shoulders, as Rama rides on Hanuman", "Valmiki", "trail", "explore", {"allies": ["lakshmana"], "enemies": ["scout"] * 2}),
 (48, "Feeding the Army", "Forage fruit and medicine for a huge army on the march", "Side story", "forest", "collect", {"trees": ["mango", "mango", "bael", "amla", "neem", "banyan"], "collect": "mango"}),
 (49, "Vibhishana Arrives", "Ravana's brother flies in asking for refuge; hold your fire while Rama decides", "Valmiki", "shore", "talk", {"npc": "vibhishana", "npc2": ["rama", "sugriva"]}),
 (50, "Shuka's Message", "Shuka flies in as a bird with Ravana's threats; catch him, then Rama lets him go", "Valmiki", "shore", "fight", {"enemies": ["shapeshifter"], "npc_end": "rama"}),
 (51, "Three Days of Prayer", "Guard Rama while he prays to the ocean for three days", "Valmiki", "shore", "defend", {"npc": "rama", "enemies": ["crab", "crab", "sea_serpent", "raider"]}),
 (52, "Rama's Anger", "Rama's arrows boil the sea; escape the waves and fleeing sea creatures", "Valmiki", "shore", "explore", {"enemies": ["crab"] * 3, "traps": 4}),
 (53, "The Quarry Mountains", "Uproot trees and rocks from the hills for the bridge", "Valmiki", "climb", "collect", {"collect": "pebble_count", "pebbles": 8, "boulders": 4}),
 (54, "Nala's Plan", "Place stones to the design of Nala, son of the divine architect Vishwakarma", "Valmiki", "bridge", "explore", {"npc": "nala"}),
 (55, "Day 1: Fourteen Yojanas", "Build the first stretch while sea serpents strike", "Valmiki", "bridge", "defend", {"enemies": ["sea_serpent"] * 3, "npc": "nala"}),
 (56, "The Squirrel", "Help a little squirrel carry sand; Rama strokes its back, leaving three stripes", "Later tradition", "bridge", "talk", {"npc": "squirrel", "npc2": ["rama"], "bhakti": 30}),
 (57, "Day 2: Twenty Yojanas", "Storm winds; swing between floating stones", "Valmiki", "bridge", "swing", {"biome": "night", "enemies": ["sea_serpent"] * 2}),
 (58, "Day 3: The Whirlpool", "A great makara drags stones under with whirlpools", "Side story", "arena", "boss", {"biome": "sea", "boss": "makara"}),
 (59, "Day 4: Sea Fog", "Build blind in thick fog with sea raiders hiding in it", "Side story", "bridge", "fight", {"biome": "night", "enemies": ["raider"] * 4}),
 (60, "Day 5: Lanka's Shore", "The bridge is done; the first Vanaras land on Lanka", "Valmiki", "bridge", "explore", {"biome": "lanka", "allies": ["vanara_soldier", "bear"]}),
 (61, "The Spies in Camp", "Shuka and Sarana sneak in disguised as Vanaras; find them by how they act", "Valmiki", "city", "fight", {"biome": "lanka", "npc2": ["vanara_soldier", "vanara_soldier", "bear"], "enemies": ["shapeshifter", "shapeshifter"]}),
 (62, "Suvela Peak", "Climb Suvela; Sugriva leaps onto Ravana's tower and wrestles him, then you bring him back", "Valmiki", "climb", "talk", {"biome": "lanka", "npc_top": "sugriva", "enemies": ["soldier", "archer"]}),
 # Chapter 5: The War of Lanka
 (63, "Siege Lines", "Take your post at Lanka's southern gate as the army surrounds the city", "Valmiki", "battle", "fight", {"enemies": ["soldier", "archer", "soldier"], "allies": ["vanara_soldier", "bear"]}),
 (64, "The Envoy", "Rama sends you as his envoy; leap over Lanka's walls", "Valmiki", "city", "explore", {"biome": "lanka", "enemies": ["soldier", "archer"], "traps": 3}),
 (65, "Ravana's Court", "Deliver Rama's message; Ravana tempts you with revenge for Vali; plant your foot that no one can move", "Valmiki (message) / Later tradition (foot)", "city", "defend", {"biome": "lanka", "enemies": ["soldier"] * 4, "palace": True}),
 (66, "The Broken Roof", "Four rakshasas seize you; leap onto the palace roof, shake them off, break its peak and fly back", "Valmiki", "city", "fight", {"biome": "lanka", "enemies": ["soldier"] * 4, "power": "stance", "palace": True}),
 (67, "First Day of Battle", "Duel Indrajit and smash his chariot; he vanishes into the sky", "Valmiki", "battle", "fight", {"enemies": ["chariot", "archer", "soldier"]}),
 (68, "Serpent Arrows", "The invisible Indrajit binds Rama and Lakshmana with serpent arrows; guard them", "Valmiki", "battle", "defend", {"npc2": ["rama", "lakshmana"], "enemies": ["naga"] * 4}),
 (69, "Garuda's Wings", "Garuda arrives and the serpents flee", "Valmiki", "battle", "talk", {"npc": "garuda", "enemies": ["naga"] * 2, "power": "feather"}),
 (70, "Dhumraksha", "Hold the line as Hanuman fights the general Dhumraksha", "Valmiki", "battle", "defend", {"allies": ["hanuman"], "enemies": ["soldier"] * 3 + ["drummer"]}),
 (71, "Vajradamshtra", "Duel the diamond-fanged general", "Valmiki", "arena", "boss", {"biome": "battle", "boss": "vajradamshtra"}),
 (72, "Akampana", "Protect the wounded while Hanuman fights Akampana", "Valmiki", "battle", "defend", {"npc2": ["vanara_soldier", "bear"], "enemies": ["soldier", "archer", "archer"]}),
 (73, "Prahasta's Charge", "Fight beside Nila against Ravana's commander-in-chief", "Valmiki", "arena", "boss", {"biome": "battle", "boss": "prahasta", "allies": ["nila"], "banners": True}),
 (74, "Ravana Takes the Field", "Survive Ravana's storm of arrows; Rama defeats him and lets him go to rest", "Valmiki", "battle", "survive", {"enemies": ["archer"] * 4}),
 (75, "Waking the Giant", "Sneak into Lanka as rakshasas wake Kumbhakarna with drums, elephants and mountains of food", "Valmiki (waking) / Side story (sneaking)", "city", "stealth", {"biome": "lanka", "enemies": ["drummer", "soldier", "elephant"]}),
 (76, "The Giant Walks", "The army flees in terror; turn them back", "Valmiki", "battle", "talk", {"npc2": ["vanara_soldier", "vanara_soldier", "bear"], "power": "rally"}),
 (77, "Kumbhakarna", "Slow the giant so Rama can strike", "Valmiki", "arena", "boss", {"biome": "battle", "boss": "kumbhakarna", "size": [3200, 2400]}),
 (78, "Sugriva Captured", "Chase Kumbhakarna as he carries off the king", "Valmiki", "trail", "explore", {"biome": "lanka", "enemies": ["soldier"] * 3, "npc_end": "sugriva"}),
 (79, "Narantaka", "Duel Ravana's son on his flying horse", "Valmiki", "arena", "boss", {"biome": "battle", "boss": "narantaka"}),
 (80, "Sons of Ravana", "Hold the field as Hanuman, Nila and Lakshmana face Devantaka, Trishira, Mahodara and Atikaya", "Valmiki", "battle", "defend", {"allies": ["hanuman", "nila"], "enemies": ["soldier"] * 4 + ["chariot"]}),
 (81, "Kumbha and Nikumbha", "Kumbhakarna's sons attack; Kumbha wounds you before Sugriva arrives", "Valmiki", "battle", "fight", {"enemies": ["soldier"] * 3 + ["elephant"], "npc_end": "sugriva"}),
 (82, "Makaraksha", "Guard Rama's flank against the son of Khara", "Valmiki", "battle", "defend", {"enemies": ["chariot", "archer", "sorcerer"]}),
 (83, "The Brahmastra Night", "Indrajit's weapon fells the army; search the dark field with Jambavan and Vibhishana", "Valmiki", "battle", "talk", {"biome": "night", "npc_end": "jambavan", "npc2": ["vibhishana"]}),
 (84, "Hanuman's Mountain", "Hold the camp till dawn while Hanuman fetches the herb mountain", "Valmiki", "battle", "survive", {"biome": "night", "enemies": ["pishacha"] * 4 + ["sorcerer"], "power": "sanjeevani"}),
 (85, "The False Sita", "Indrajit kills an illusion of Sita; see through his lies", "Valmiki", "city", "fight", {"biome": "lanka", "enemies": ["illusion"] * 4 + ["sorcerer"]}),
 (86, "Nikumbhila Grove", "Stop Indrajit's secret sacrifice beside Lakshmana and Vibhishana", "Valmiki", "arena", "boss", {"biome": "lanka", "boss": "indrajit", "allies": ["lakshmana"]}),
 (87, "Mahaparshva", "Duel Ravana's general with his great axe", "Valmiki", "arena", "boss", {"biome": "battle", "boss": "mahaparshva"}),
 (88, "Lakshmana Struck", "Ravana's spear fells Lakshmana; protect him while the healer Sushena works", "Valmiki", "battle", "defend", {"npc2": ["sushena", "lakshmana"], "enemies": ["soldier", "soldier", "archer", "sorcerer"]}),
 (89, "Indra's Chariot", "Matali brings Indra's chariot for Rama; clear its path across the field", "Valmiki", "trail", "fight", {"biome": "battle", "npc": "matali", "enemies": ["soldier"] * 3 + ["chariot"]}),
 (90, "Rama and Ravana", "Hold the flanks against Ravana's elite while Rama fights Ravana", "Valmiki", "arena", "boss", {"biome": "lanka", "boss": "ten_faced"}),
 # Chapter 6: Return
 (91, "Mourning in Lanka", "Vibhishana performs Ravana's funeral; you, who also lost a father, stand with him", "Valmiki", "city", "light", {"biome": "lanka", "npc": "vibhishana", "shrines": 3}),
 (92, "Vibhishana Crowned", "Help Lanka rebuild as Vibhishana becomes king", "Valmiki", "city", "collect", {"biome": "lanka", "npc": "vibhishana", "collect": "softwood", "trees": ["mango"] * 4, "bench": True}),
 (93, "Indra's Boon", "Indra restores the fallen Vanaras to life; lead your old friends again", "Valmiki", "battle", "talk", {"npc2": ["vanara_soldier", "bear", "nila"]}),
 (94, "The Last Raiders", "Rakshasas who refuse peace gather in the hills", "Side story", "climb", "fight", {"biome": "lanka", "enemies": ["soldier", "archer", "sorcerer", "raider"]}),
 (95, "Shuka's Last Stand", "Shuka makes his final attack; beaten, his curse breaks and he is a sage again", "Later tradition (Adhyatma Ramayana)", "arena", "boss", {"biome": "lanka", "boss": "shuka"}),
 (96, "Pushpaka Vimana", "Fly home in the flying chariot as Rama points out the bridge and places of the war", "Valmiki", "bridge", "explore", {"biome": "sea", "npc_end": "rama"}),
 (97, "Kishkindha Stop", "The chariot lands at Kishkindha to bring Tara and the Vanara queens to Ayodhya", "Valmiki", "garden", "talk", {"npc": "tara"}),
 (98, "Nandigram", "Rama meets his brother Bharata, who ruled in his name", "Valmiki", "city", "talk", {"biome": "city", "npc": "bharata", "npc2": ["rama"]}),
 (99, "Coronation", "Rama is crowned king; he gives you gifts of honour", "Valmiki", "city", "talk", {"biome": "city", "npc": "rama", "npc2": ["sita", "lakshmana", "hanuman"]}),
 (100, "Homecoming", "Return to Kishkindha as a true crown prince; festival games: stone toss contest, tree race", "Valmiki", "garden", "collect", {"npc": "sugriva", "pebbles": 6, "collect": "mango", "trees": ["mango"] * 5}),
]

CHAPTER_OF = lambda n: 1 if n <= 16 else 2 if n <= 32 else 3 if n <= 46 else 4 if n <= 62 else 5 if n <= 90 else 6
CH_BIOME = {1: "kishkindha", 2: "forest", 3: "shore", 4: "sea", 5: "battle", 6: "kishkindha"}
CH_TREES = {1: ["mango", "banyan", "neem", "sal", "bamboo", "peepal"], 2: ["sal", "teak", "bamboo", "neem", "banyan", "amla"],
            3: ["palm", "palm", "arjuna", "neem", "bael"], 4: ["palm", "neem", "banyan", "bael"],
            5: ["ashoka", "ashoka", "palm", "bael", "khair"], 6: ["mango", "banyan", "ashoka", "peepal", "neem"]}
CH_TRAPS = {1: ["spike", "snare"], 2: ["spike", "snare", "log"], 3: ["snare", "spike", "darts"], 4: ["snare", "darts"], 5: ["fire", "darts", "illusion"], 6: ["spike", "fire"]}
CH_MENTOR = {1: "jambavan", 2: "jambavan", 3: "jambavan", 4: "nala", 5: "jambavan", 6: "hanuman"}

# Cutscenes (data/cutscenes.json): which level they play before / after
CUT_BEFORE = {1: "opening", 7: "alliance", 16: "four_directions", 33: "hanumans_leap", 40: "burning_lanka", 65: "court"}
CUT_AFTER = {31: "sampati", 37: "ashoka_grove", 49: "vibhishana", 52: "ocean_god", 90: "ravana_falls", 100: "ending"}

LORE = {
 1: "Kishkindha was the forest kingdom of the Vanaras, near the Pampa lake and the Tungabhadra river in today's Karnataka (around Hampi). Angada was the son of King Vali and Queen Tara.",
 2: "Vali was a son of Indra, king of the gods, and so strong that no one in Kishkindha could match him in a duel.",
 3: "Mango trees are native to India and appear often in its old stories. In the game a mango restores one health petal.",
 4: "The banyan is India's national tree. Its hanging aerial roots grow down to become new trunks, so one tree can become a small forest.",
 5: "In the Kishkindha Kanda, Rama and Lakshmana reach the Pampa lake while searching for Sita. Sugriva sees them from the hill and sends Hanuman, disguised, to find out who they are.",
 6: "Vali could not set foot on Rishyamukha hill because the sage Matanga cursed him after Vali threw the body of the demon Dundubhi near his hermitage. That is why Sugriva hid there.",
 7: "To prove his strength to Sugriva, Rama shot one arrow that pierced seven sala trees standing in a row. He also kicked away the huge skeleton of Dundubhi.",
 8: "At their second duel Sugriva wore a garland of flowers so Rama could tell the two brothers apart. Rama shot Vali from hiding, an act the epic itself debates.",
 9: "Tara, Angada's mother, was famed for her wisdom. Before he died, Vali asked Sugriva to care for Angada as his own son.",
 10: "After Vali's death Sugriva was crowned king of Kishkindha and Angada was made yuvaraja, the crown prince, in the same ceremony.",
 11: "Rama and Lakshmana spent the four months of the monsoon (chaturmasa) in a cave on Prasravana hill, waiting for the rains to end before the search could begin.",
 12: "Shuka was one of Ravana's spies. In Valmiki he later spies on Rama's army at the sea; the game brings him in earlier as a recurring foe.",
 13: "When Sugriva forgot his promise while enjoying his new kingdom, Lakshmana came to Kishkindha in fury. Tara calmed him with wise words before he reached the king.",
 14: "Sugriva summoned millions of Vanaras and bears from the mountains of India. Jambavan, king of the bears, was the oldest and wisest of them.",
 15: "This trial is invented for the game, but young Vanara warriors really did prove themselves in feats of strength and leaping.",
 16: "Sugriva sent search parties east, west, north and south, each with one month to find Sita. The southern party was led by Angada, with Hanuman and Jambavan.",
 17: "The southern party included Hanuman, Jambavan, Nila, Tara (a Vanara chief, not the queen), Gandhamadana, Mainda and Dvivida.",
 18: "The Vindhya range runs across central India and divides the north from the south. The search party combed its caves and forests.",
 19: "Sage Kandu cursed this forest after his young son died there, so it had no fruit, water, birds or animals.",
 20: "In the cursed forest a mighty asura attacked the party. Angada struck him down with one blow, at first thinking he might be Ravana.",
 21: "Bamboo is really a giant grass. It can grow almost a metre in a single day.",
 22: "The arjuna tree grows along Indian rivers. Its bark has long been used in Ayurveda as a heart tonic.",
 23: "The search party asked everyone they met for news of Sita, but no one had seen her in the south.",
 24: "Exhausted and thirsty, the party saw birds flying out of a cave with wet wings and knew there must be water inside.",
 25: "The cave was called Rikshabila. It was so dark that the Vanaras held on to each other as they walked.",
 26: "Inside the cave the party found golden trees and a palace made by Maya, the great architect of the asuras.",
 27: "Swayamprabha, a holy ascetic woman, guarded Maya's palace for her friend Hema. She fed the hungry Vanaras.",
 28: "The Golden Guardian is invented for the game, inspired by Maya's magical palace.",
 29: "Swayamprabha used her power to carry the party out of the cave, but only if they closed their eyes.",
 30: "When the month passed, Angada feared Sugriva's punishment and decided to fast to death. Hanuman tried to persuade him to return.",
 31: "Sampati was the elder brother of Jatayu, the vulture who died trying to save Sita. His wings had burned when he flew too close to the sun. When he heard the news, his wings grew back and he told them Sita was in Lanka.",
 32: "Each Vanara said how far he could leap. Angada said 100 yojanas, but Jambavan said the leader must not go. Jambavan then reminded Hanuman of his forgotten powers.",
 33: "Hanuman climbed Mahendra hill, grew to a huge size and leapt across the ocean to Lanka.",
 34: "While Hanuman was in Lanka, the party waited on the northern shore. The camp is a side story.",
 35: "The palmyra palm is the state tree of Tamil Nadu. Its leaves were dried and used as paper for old manuscripts, including copies of the Ramayana.",
 36: "Salt marshes line much of India's southern coast near Rameswaram.",
 37: "This raid is invented for the game. In the epic, Lanka's spies watch Rama's army later, at the sea.",
 38: "The coast near Dhanushkodi has strong tides and shifting sandbanks.",
 39: "On his leap Hanuman met Simhika, a sea demoness who caught flyers by their shadows. He entered her body and tore his way out. Chhayagrahi is a game boss inspired by her.",
 40: "In Lanka, Hanuman let himself be captured. When Ravana set his tail on fire, he leapt from roof to roof and burned the city.",
 41: "Hanuman returned with a roar so loud the waiting Vanaras knew he had succeeded.",
 42: "The party hurried back to Kishkindha with the news that Sita was alive in Lanka.",
 43: "Madhuvana was Sugriva's royal honey grove. Angada let the joyful Vanaras feast there.",
 44: "The Vanaras drank the honey wine and ate the fruit, ignoring the guards.",
 45: "Dadhimukha, Sugriva's uncle, guarded Madhuvana. When he complained, Sugriva laughed: the feast meant the search had succeeded.",
 46: "The spirit trial is invented for the game, a moment for Angada to make peace with his father's memory.",
 47: "On the march south, Rama rode on Hanuman's shoulders and Lakshmana on Angada's.",
 48: "The army that marched south was said to be vast, and the Vanaras lived on fruit, roots and honey.",
 49: "Vibhishana, Ravana's younger brother, told Ravana to return Sita. Ravana insulted him, so he flew to Rama and asked for refuge. Rama accepted him.",
 50: "Ravana sent Shuka to tempt Sugriva to leave Rama. The Vanaras seized him, but Rama ordered him released, because an envoy must not be harmed.",
 51: "Rama lay on kusha grass on the shore for three days, praying to the ocean god to let the army cross.",
 52: "When the ocean did not answer, Rama took up his bow in anger. The sea boiled and its creatures fled, until the ocean god appeared.",
 53: "The Vanaras tore up trees and rocks from the hills and carried them to the sea.",
 54: "Nala was a son of Vishwakarma, the architect of the gods. The ocean god said Nala could build the bridge.",
 55: "Valmiki says the bridge was built in five days: 14 yojanas on the first day.",
 56: "The squirrel story is not in Valmiki. In later retellings Rama strokes a helpful squirrel, leaving three stripes on its back.",
 57: "On the second day the Vanaras built 20 more yojanas of the bridge.",
 58: "The Makara is a sea creature from Indian art, the mount of the river goddess Ganga and of Varuna. This fight is invented for the game.",
 59: "The fog level is invented for the game, set during the bridge's building.",
 60: "On the fifth day the bridge reached Lanka. The bridge is called Rama Setu (also Adam's Bridge), a chain of shoals between India and Sri Lanka.",
 61: "Shuka and Sarana entered the camp disguised as Vanaras. Vibhishana recognised them, and Rama let them go after letting them see everything.",
 62: "From Suvela hill, Sugriva saw Ravana on his tower, leapt across, wrestled him and came back.",
 63: "The army surrounded Lanka. Angada guarded the southern gate.",
 64: "Before the war Rama sent Angada to Ravana as his envoy, to give Ravana one last chance to return Sita.",
 65: "Valmiki tells of Angada's message. The famous scene where no one can lift Angada's foot comes from the later Ramcharitmanas.",
 66: "Four rakshasas grabbed Angada. He leapt onto the palace roof, shook them off, broke the roof's peak and returned to Rama.",
 67: "On the first day of the war Angada fought Indrajit, killed his charioteer and horses and smashed his chariot.",
 68: "Indrajit, invisible in the sky, bound Rama and Lakshmana with serpent arrows.",
 69: "Garuda, king of birds and enemy of serpents, arrived and the snakes fled. Rama and Lakshmana were healed.",
 70: "Hanuman killed the general Dhumraksha, whose name means 'smoke-eyed'.",
 71: "Angada killed Vajradamshtra, 'the one with diamond fangs', in a long duel.",
 72: "Hanuman killed the general Akampana.",
 73: "Prahasta, Ravana's commander-in-chief, was killed by Nila.",
 74: "When Ravana first entered the battle, Rama defeated him and, seeing him exhausted, let him go home to rest.",
 75: "Kumbhakarna slept for months at a time. To wake him the rakshasas beat drums, blew conches and drove elephants over him.",
 76: "When Kumbhakarna entered the battle the Vanaras fled. Angada rallied them to turn back and fight.",
 77: "Kumbhakarna was a giant who ate everything in his path. Rama cut him down with his arrows.",
 78: "Kumbhakarna carried off the unconscious Sugriva, who woke up, bit the giant's ears and nose and escaped.",
 79: "Narantaka, a son of Ravana, rode a swift horse. Angada killed him with a blow of his fist.",
 80: "Hanuman, Nila and Lakshmana killed Ravana's sons Devantaka, Trishira, Mahodara and Atikaya.",
 81: "Kumbha, Kumbhakarna's son, wounded Angada before Sugriva killed him.",
 82: "Makaraksha, son of the demon Khara whom Rama had killed in the forest, came to avenge his father.",
 83: "Indrajit's Brahmastra laid the army low. Vibhishana and Hanuman searched the field at night and found the wise old Jambavan.",
 84: "Jambavan sent Hanuman to fetch healing herbs from the Himalayas. Unable to choose, Hanuman brought the whole mountain.",
 85: "Indrajit made an illusion of Sita and killed it before the Vanaras to break their spirit.",
 86: "Lakshmana, guided by Vibhishana, stopped Indrajit's sacrifice at the Nikumbhila grove and killed him.",
 87: "Angada killed Mahaparshva in battle.",
 88: "Ravana's spear struck Lakshmana down. The healer Sushena revived him with herbs.",
 89: "Indra sent his charioteer Matali with his chariot so Rama could fight Ravana as an equal.",
 90: "Rama killed Ravana with the Brahmastra, the arrow of Brahma. The Ten-Faced Guard is a game boss inspired by Ravana's ten heads.",
 91: "Rama told Vibhishana to give his brother a king's funeral: 'Enmity ends at death.'",
 92: "Vibhishana was crowned king of Lanka.",
 93: "Indra granted Rama a boon, and the Vanaras who died in the war returned to life.",
 94: "This clean-up battle is invented for the game.",
 95: "In the Adhyatma Ramayana, Shuka was once a sage cursed to become a rakshasa; meeting Rama freed him.",
 96: "Rama, Sita and the heroes flew home in the Pushpaka Vimana, the flying chariot, and Rama pointed out the places of the war.",
 97: "The chariot stopped at Kishkindha so Tara and the Vanara women could join the journey to Ayodhya.",
 98: "Bharata had ruled from the village of Nandigram for fourteen years with Rama's sandals on the throne.",
 99: "Rama was crowned king of Ayodhya. He gave gifts to his allies, and Angada received honours from him.",
 100: "Rama's rule, Rama Rajya, became a symbol of a just kingdom. Angada returned to Kishkindha as its crown prince.",
}

# ------------------------------------------------------------------ helpers
R = random.Random(7)


def brush(pts, r):
    return {"kind": "low", "r": r, "points": [[int(x), int(y)] for x, y in pts]}


def stroke(kind, r, pts):
    return {"kind": kind, "r": int(r), "points": [[int(x), int(y)] for x, y in pts]}


def lerp(a, b, t):
    return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)


def along(path, t):
    """Point at fraction t along a polyline."""
    segs = []
    total = 0
    for i in range(len(path) - 1):
        d = math.dist(path[i], path[i + 1])
        segs.append(d)
        total += d
    want = t * total
    for i, d in enumerate(segs):
        if want <= d or i == len(segs) - 1:
            return lerp(path[i], path[i + 1], min(1, want / d if d else 0))
        want -= d
    return path[-1]


def ent(t, x, y, **kw):
    e = {"type": t, "x": int(x), "y": int(y)}
    e.update(kw)
    return e


def jitter(p, r):
    a = R.random() * math.tau
    d = R.random() * r
    return (p[0] + math.cos(a) * d, p[1] + math.sin(a) * d)


# ------------------------------------------------------------------ layouts
def layout(template, size):
    """Returns (terrain strokes, path points, rooms [(x,y,r)], base kind, extra entities)."""
    W, H = size
    terr, extra = [], []
    base = "cliff"
    if template in ("trail", "garden", "forest", "climb", "river", "cave", "valley_like"):
        n = 6
        path = [(260 + i * (W - 520) / (n - 1), H / 2 + math.sin(i * 1.3 + R.random()) * H * 0.22) for i in range(n)]
        pw = {"cave": 90, "garden": 170, "forest": 200}.get(template, 130)
        terr.append(stroke("low", pw, path))
        rooms = []
        for i, t in enumerate([0.0, 0.3, 0.55, 0.8, 1.0]):
            p = along(path, t)
            rr = {"cave": 170, "forest": 330, "garden": 300}.get(template, 250)
            rooms.append((p[0], p[1], rr))
            terr.append(stroke("low", rr, [p]))
        terr.append(stroke("path", 30, path))
        if template == "river":
            mid = along(path, 0.42)
            terr.append(stroke("water", 90, [(mid[0] - 40, -50), (mid[0] + 30, H / 2), (mid[0] - 20, H + 50)]))
            extra.append(("river", mid))
        if template == "climb":
            top = rooms[3]
            terr.append(stroke("high", 230, [(top[0] + 40, top[1] - 120)]))
            terr.append({"kind": "vine", "r": 0, "shape": "rect", "points": [[int(top[0] - 50), int(top[1] - 20)], [int(top[0] + 50), int(top[1] + 110)]]})
            extra.append(("plateau", (top[0] + 40, top[1] - 150)))
        if template == "garden":
            terr.append(stroke("water", 80, [along(path, 0.42)]))
        return terr, path, rooms, base, extra
    if template == "lake":
        path = [(260, H / 2), (W - 260, H / 2)]
        terr.append(stroke("low", 380, [(400, H / 2)]))
        terr.append(stroke("low", 380, [(W - 400, H / 2)]))
        terr.append(stroke("low", 260, path))
        terr.append(stroke("water", 300, [(W / 2 - 200, H / 2), (W / 2 + 200, H / 2)]))
        rooms = [(400, H / 2, 300), (W / 2 - 520, H / 2 + 200, 160), (W / 2, H / 2, 200), (W / 2 + 520, H / 2 - 200, 160), (W - 400, H / 2, 300)]
        for i in range(-3, 4):
            extra.append(("stone", (W / 2 + i * 130, H / 2 + math.sin(i) * 40)))
        return terr, path, rooms, base, extra
    if template in ("city", "battle", "shore"):
        base = {"city": "stone", "battle": "low", "shore": "low"}[template]
        if template == "shore":
            terr.append(stroke("path", 220, [(0, H * 0.55), (W, H * 0.6)]))
            terr.append(stroke("water", 420, [(-100, H + 260), (W + 100, H + 200)]))
        if template == "battle":
            terr.append(stroke("path", 160, [(0, H / 2), (W, H / 2)]))
            for i in range(5):
                terr.append(stroke("cliff", 70, [(R.uniform(400, W - 400), R.choice([R.uniform(150, H * 0.3), R.uniform(H * 0.7, H - 150)]))]))
        path = [(260, H * 0.5), (W - 260, H * 0.5)]
        rooms = [(300 + i * (W - 600) / 4, H * (0.45 if template == "shore" else 0.5), 260) for i in range(5)]
        terr.append(stroke("cliff", 60, [(0, 0), (W, 0)]))
        terr.append(stroke("cliff", 60, [(0, H), (W, H)]))
        terr.append(stroke("cliff", 60, [(0, 0), (0, H)]))
        terr.append(stroke("cliff", 60, [(W, 0), (W, H)]))
        return terr, path, rooms, base, extra
    if template == "bridge":
        base = "water"
        path = [(200, H / 2), (W - 200, H / 2)]
        terr.append(stroke("low", 260, [(250, H / 2)]))
        terr.append(stroke("low", 260, [(W - 250, H / 2)]))
        gaps = [0.35, 0.62]
        x0 = 400
        segs = []
        for g in gaps + [1.0]:
            x1 = 400 + (W - 800) * g
            segs.append((x0, x1))
            x0 = x1 + 260
        for a, b in segs:
            terr.append(stroke("stone", 85, [(a, H / 2), (min(b, W - 300), H / 2)]))
        for g in gaps:
            gx = 400 + (W - 800) * g
            extra.append(("stone", (gx + 130, H / 2)))
        rooms = [(300, H / 2, 200), (W * 0.3, H / 2, 90), (W * 0.5, H / 2, 90), (W * 0.72, H / 2, 90), (W - 300, H / 2, 200)]
        return terr, path, rooms, base, extra
    # arena
    path = [(300, H / 2), (W / 2, H / 2)]
    terr.append(stroke("low", 260, [(300, H / 2)]))
    terr.append(stroke("low", 180, path))
    terr.append(stroke("low", min(W, H) * 0.42, [(W * 0.6, H / 2)]))
    terr.append(stroke("path", 40, path))
    rooms = [(300, H / 2, 220), (W * 0.42, H / 2, 120), (W * 0.6, H / 2, 300), (W * 0.6, H / 2, 300), (W * 0.82, H / 2, 160)]
    return terr, path, rooms, base, extra


def kind_at(terr, base, p):
    """Ground kind at a point: the last stroke that covers it wins (like the game)."""
    k = base
    for st in terr:
        pts = st["points"]
        if st.get("shape") == "rect":
            (ax, ay), (bx, by) = pts
            if min(ax, bx) <= p[0] <= max(ax, bx) and min(ay, by) <= p[1] <= max(ay, by):
                k = st["kind"]
            continue
        r = st["r"]
        hit = math.dist(pts[0], p) <= r
        for i in range(len(pts) - 1):
            a, b = pts[i], pts[i + 1]
            ab = (b[0] - a[0], b[1] - a[1])
            L2 = ab[0] ** 2 + ab[1] ** 2 or 1
            t = max(0, min(1, ((p[0] - a[0]) * ab[0] + (p[1] - a[1]) * ab[1]) / L2))
            if math.dist((a[0] + ab[0] * t, a[1] + ab[1] * t), p) <= r:
                hit = True
        if hit:
            k = st["kind"]
    return k


GROUNDED = ("enemy", "boss", "npc", "shrine", "pebble", "pickup", "bench", "player_start", "sacred_rock", "ally", "tree", "rock", "boulder")


def fix_placement(terr, base, ents, path):
    for e in ents:
        if e["type"] not in GROUNDED or e.get("on_cliff"):
            continue
        p = (e["x"], e["y"])
        ok = lambda q: all(kind_at(terr, base, (q[0] + dx, q[1] + dy)) in ("low", "stone", "path", "high") for dx, dy in ((0, 0), (16, 0), (-16, 0), (0, 16), (0, -16)))
        if ok(p):
            continue
        # spiral out until we find walkable ground
        found = None
        for rad in range(20, 600, 20):
            for k in range(12):
                a = k * math.tau / 12
                q = (p[0] + math.cos(a) * rad, p[1] + math.sin(a) * rad)
                if ok(q):
                    found = q
                    break
            if found:
                break
        if found:
            e["x"], e["y"] = int(found[0]), int(found[1])


# ------------------------------------------------------------------ build one level
def build(num, name, summary, source, template, goal, ex):
    ch = CHAPTER_OF(num)
    size = ex.get("size", [3000 if template not in ("arena",) else 2600, 1800])
    terr, path, rooms, base, extra = layout(template, size)
    ents, story = [], []
    biome = ex.get("biome", {"cave": "cave", "battle": "battle", "shore": "shore", "bridge": "sea", "city": "city" if ch < 5 else "lanka"}.get(template, CH_BIOME[ch]))
    sx, sy, _ = rooms[0]
    ents.append(ent("player_start", sx - 40, sy))
    mentor = ex.get("npc", CH_MENTOR[ch])
    ents.append(ent("npc", sx + 90, sy - 40, variant=mentor, tag="mentor", lines=[summary + ".", "Go now, Angada. Rama's cause needs you."]))
    for i, n2 in enumerate(ex.get("npc2", [])):
        r = rooms[2]
        ents.append(ent("npc", r[0] - 80 + i * 70, r[1] - 60, variant=n2, tag="witness" if i == 0 else "", lines=["Angada! " + summary + "."]))
    for a in ex.get("allies", []):
        ents.append(ent("ally", sx - 60, sy + 60, variant=a, follow=True))
    # extra features from the layout
    for kind, p in extra:
        if kind == "stone":
            ents.append(ent("stepstone", p[0], p[1]))
        if kind == "river":
            ents.append(ent("swing", p[0] - 160, p[1], dx=320, dy=0))
        if kind == "plateau":
            ents.append(ent("shrine", p[0], p[1] + 40))
    # trees along the path
    species = ex.get("trees", []) + CH_TREES[ch]
    tcount = 18 if template in ("forest", "garden") else 0 if template == "bridge" else 2 if template == "cave" else 9
    for i in range(tcount):
        t = (i + 0.5) / tcount
        p = along(path, t)
        side = 1 if i % 2 else -1
        off = {"forest": 170, "garden": 140}.get(template, 95)
        q = (p[0] + R.uniform(-60, 60), p[1] + side * R.uniform(off * 0.6, off))
        v = species[i % len(species)] if i < len(ex.get("trees", [])) else R.choice(species)
        ents.append(ent("tree", q[0], q[1], variant=v, scale=round(R.uniform(1.3, 1.6), 2)))
    # rocks and stones
    for i in range(ex.get("pebbles", 3)):
        p = along(path, R.uniform(0.1, 0.9))
        ents.append(ent("pebble", p[0] + R.uniform(-50, 50), p[1] + R.uniform(-40, 40)))
    for i in range(ex.get("boulders", 0)):
        p = along(path, R.uniform(0.2, 0.9))
        ents.append(ent("boulder", p[0] + R.uniform(-80, 80), p[1] + R.choice([-120, 120])))
    # shrine (checkpoint) mid-way, sacred rock now and then
    mid = rooms[2]
    for i in range(ex.get("shrines", 1)):
        r = rooms[1 + i % 3]
        ents.append(ent("shrine", r[0] + 60, r[1] + 70, tag="lamp"))
    if num % 3 == 0 and template not in ("bridge",):
        r = rooms[1]
        ents.append(ent("sacred_rock", r[0] - 90, r[1] + 60))
    if ex.get("bench") or num % 5 == 0:
        r = rooms[1]
        ents.append(ent("bench", r[0] - 40, r[1] - 90))
    for i in range(ex.get("scrolls", 1 if num % 4 == 0 else 0)):
        p = along(path, R.uniform(0.2, 0.9))
        ents.append(ent("pickup", p[0], p[1] + R.uniform(-60, 60), variant="scroll", text=LORE.get(num, "")))
    if num % 8 == 0:
        p = along(path, 0.7)
        ents.append(ent("pickup", p[0] + 40, p[1] + 50, variant="blessing"))
    for i in range(ex.get("honey", 0)):
        p = along(path, R.uniform(0.2, 0.9))
        ents.append(ent("pickup", p[0], p[1] + R.uniform(-60, 60), variant="honey"))
    # traps
    for i in range(ex.get("traps", 2 if ch > 1 or num > 4 else 0)):
        p = along(path, 0.2 + 0.6 * (i + 0.5) / max(1, ex.get("traps", 2)))
        kind = R.choice(CH_TRAPS[ch])
        e = ent("trap", p[0], p[1] + R.uniform(-30, 30), variant=kind, w=80, h=50)
        if kind == "darts":
            e.update({"y": int(p[1] - 120), "dx": 0, "dy": 1})
        if kind == "log":
            e.update({"length": 300})
        ents.append(e)
    if ex.get("boats"):
        ents.append(ent("decor", size[0] * 0.6, size[1] * 0.85, variant="boat"))
        ents.append(ent("decor", size[0] * 0.3, size[1] * 0.88, variant="boat"))
    if ex.get("palace"):
        ents.append(ent("decor", size[0] * 0.75, size[1] * 0.22, variant="palace"))
    if ex.get("banners"):
        for i in range(3):
            ents.append(ent("decor", size[0] * 0.55 + i * 120, size[1] * 0.35, variant="banner", breakable=True, tag="banner"))
    if template == "city":
        for i in range(4):
            ents.append(ent("decor", 300 + i * (size[0] - 600) / 3, size[1] * 0.2, variant="hut" if ch < 5 else "wall"))
    if ex.get("end_decor"):
        r = rooms[4]
        ents.append(ent("decor", r[0] + 60, r[1] - 120, variant=ex["end_decor"]))
    # enemies spread over rooms 1..3
    enemies = ex.get("enemies", [])
    for i, v in enumerate(enemies):
        r = rooms[1 + i % 3]
        p = jitter((r[0], r[1]), r[2] * 0.5)
        ents.append(ent("enemy", p[0], p[1], variant=v, tag="foes"))
    # boss
    boss = ex.get("boss")
    if boss:
        r = rooms[3]
        if boss == "boar_alpha_enemy":
            ents.append(ent("enemy", r[0] + 60, r[1], variant="boar_alpha", tag="boss", asleep=True))
        else:
            ents.append(ent("boss", r[0] + 80, r[1], variant=boss, tag="boss", asleep=True))
        ents.append(ent("zone", r[0] - 120, r[1], w=160, h=400, tag="arena"))
    exit_r = rooms[4]
    ents.append(ent("exit", exit_r[0] + (0 if template != "arena" else 60), exit_r[1], w=140, h=140, tag="exit"))

    # story steps
    story.append({"objective": name, "hint": "Talk to %s  [E]" % mentor.replace("_npc", "").capitalize(), "when": "talk:mentor"})
    if goal == "fight" and enemies:
        story.append({"objective": "Fight!", "hint": "Defeat or spare the enemies", "when": "defeat:foes", "then": ["say:The way is clear."]})
    elif goal == "defend" and enemies:
        story.append({"objective": "Hold the line", "hint": "Defeat every attacker", "when": "defeat:foes", "then": ["say:They are driven back!"]})
    elif goal == "collect":
        item = ex.get("collect", "mango")
        need = 3
        if item == "pebble_count":
            story.append({"objective": "Gather stones for the bridge", "hint": "Light the shrine on the way", "when": "light:1"})
        else:
            if item in ("bamboo", "softwood", "fibre"):
                story.append({"objective": "Gather materials", "hint": "Gather from trees with E (%s)" % item, "when": "collect:%s:2" % item})
            else:
                story.append({"objective": "Collect %s" % item, "hint": "Shake trees or find them along the way", "when": "collect:%s:%d" % (item, need)})
    elif goal == "light":
        story.append({"objective": "Light the lamps", "hint": "Light every diya  [E]", "when": "light:%d" % ex.get("shrines", 1)})
    elif goal == "talk" and ex.get("npc2"):
        story.append({"objective": "Find them", "hint": "Talk to %s" % ex["npc2"][0].replace("_", " ").capitalize(), "when": "talk:witness"})
    elif goal == "survive":
        story.append({"objective": "Survive!", "hint": "Stay alive until dawn", "when": "survive:45"})
    elif goal == "stealth":
        story.append({"objective": "Stay hidden", "hint": "Jump into trees to hide; reach the far side", "when": "reach:exit"})
    if ex.get("npc_end"):
        r = rooms[4]
        ents.append(ent("npc", r[0] - 120, r[1] + 60, variant=ex["npc_end"], tag="ending", lines=["You made it, Angada. " + LORE.get(num, "")[:160]]))
        story.append({"objective": "Report", "hint": "Talk to %s" % ex["npc_end"].capitalize(), "when": "talk:ending"})
    if ex.get("npc_top"):
        p = [e for e in ents if e["type"] == "shrine"]
        top = rooms[3]
        ents.append(ent("npc", top[0] + 60, top[1] - 160, variant=ex["npc_top"], tag="summit", lines=[summary + "."]))
        story.append({"objective": "Climb up", "hint": "Climb the vines and talk to %s" % ex["npc_top"].capitalize(), "when": "talk:summit"})
    if boss:
        then = ["say:The arena awaits!"]
        story.append({"objective": "Onward", "hint": "Enter the clearing", "when": "reach:arena", "then": ["wake:boss"]})
        bname = boss.replace("_", " ").title() if boss != "boar_alpha_enemy" else "Boar alpha"
        bthen = []
        if ex.get("power"):
            bthen.append("power:" + ex["power"])
        story.append({"objective": "Boss: " + bname, "hint": "Watch its attacks, strike when it is open", "when": "defeat:boss", "then": bthen + ["say:Victory!"]})
    then_final = []
    if ex.get("power") and not boss:
        then_final.append("power:" + ex["power"])
    if ex.get("bhakti"):
        then_final.append("bhakti:%d" % ex["bhakti"])
    story.append({"objective": "Move on", "hint": "Reach the flag", "when": "reach:exit", "then": then_final + ["win"]})

    fix_placement(terr, base, ents, path)
    lv = {
        "format": 1, "id": "ch%d_%02d" % (ch, num), "number": num, "chapter": ch, "name": name,
        "summary": summary, "source": source, "unlocks": "", "biome": biome,
        "size": size, "cliff_height": 48, "base": base,
        "intro": summary + ".",
        "cutscene_before": CUT_BEFORE.get(num, ""), "cutscene_after": CUT_AFTER.get(num, ""),
        "lore": {"title": name, "text": LORE.get(num, "")},
        "handmade": False, "revision": 0,
        "terrain": terr, "entities": ents, "story": story,
    }
    return lv


# ------------------------------------------------------------------ level design v2 (18 Dec playtest)
# Each level is a chain of "beats" (rooms with one idea each) joined by
# corridors: a clearing to start, a grove to gather in, a river to leap, a mud
# slide, a vine climb to a plateau, an ambush, a trap corridor with a side
# pocket, a boss arena, the exit. The cliff tops between them are dressed
# with dense forest (or rocks, huts, palms... by biome), so the playable path
# is always clear and the screen is never an empty field.

BEATS = {
    "trail":  ["start", "traps", "grove", "river", "ambush", "exit"],
    "garden": ["start", "grove", "pond", "shrine", "grove", "exit"],
    "forest": ["start", "grove", "ambush", "shrine", "grove", "exit"],
    "climb":  ["start", "traps", "climb", "ambush", "exit"],
    "river":  ["start", "river", "mud", "swingriver", "exit"],
    "cave":   ["start", "traps", "ambush", "shrine", "exit"],
    "lake":   ["start", "lake", "grove", "exit"],
    "arena":  ["start", "grove", "traps", "arena", "exit"],
    "city":   ["start", "plaza", "ambush", "shrine", "plaza", "exit"],
    "battle": ["start", "field", "ambush", "field", "exit"],
    "shore":  ["start", "beach", "grove", "ambush", "beach", "exit"],
}
ROOM_R = {"start": 230, "grove": 290, "traps": 170, "river": 210, "swingriver": 210, "mud": 150, "climb": 210, "ambush": 280,
          "shrine": 200, "pond": 250, "lake": 220, "arena": 370, "plaza": 300, "field": 330, "beach": 290, "exit": 220}
DRESS = {  # what stands on the cliff tops, by biome
    "kishkindha": ("trees", None), "forest": ("trees", None), "night": ("trees", None), "golden": ("trees", None),
    "cave": ("rocks", None), "city": ("huts", "trees"), "lanka": ("walls", "rocks"), "battle": ("camp", "rocks"),
    "shore": ("palms", "rocks"), "sea": ("palms", "rocks"),
}


def dist_seg(p, a, b):
    ab = (b[0] - a[0], b[1] - a[1])
    L2 = ab[0] ** 2 + ab[1] ** 2 or 1
    t = max(0, min(1, ((p[0] - a[0]) * ab[0] + (p[1] - a[1]) * ab[1]) / L2))
    return math.dist((a[0] + ab[0] * t, a[1] + ab[1] * t), p)


def build2(num, name, summary, source, template, goal, ex):
    R.seed(num * 7919)
    ch = CHAPTER_OF(num)
    beats = list(BEATS.get(template, BEATS["trail"]))
    if goal == "boss" and "arena" not in beats:
        beats.insert(-1, "arena")
    if ex.get("swing") and not any(b in beats for b in ("river", "swingriver")):
        beats.insert(2, "swingriver")
    if ex.get("npc_top") and "climb" not in beats:
        beats.insert(2, "climb")
    if goal in ("fight", "defend", "survive") and not any(b in beats for b in ("ambush", "field", "plaza", "arena")):
        beats.insert(-1, "ambush")
    if ex.get("shrines", 1) > 1 and beats.count("shrine") < ex["shrines"]:
        for i in range(ex["shrines"] - beats.count("shrine")):
            beats.insert(-1 - i, "shrine")
    biome = ex.get("biome", {"cave": "cave", "battle": "battle", "shore": "shore", "city": "city" if ch < 5 else "lanka"}.get(template, CH_BIOME[ch]))
    H = 1400
    STEP = 660
    W = int(320 * 2 + STEP * (len(beats) - 1))
    size = [W, H]
    terr, ents, story = [], [], []
    path_pts = []
    rooms = []  # dicts: kind, c, r, a(entry), b(exit)
    y = H / 2
    for i, bk in enumerate(beats):
        x = 320 + i * STEP
        if bk == "climb":
            y = H * 0.72
        elif bk == "mud":
            y = H * 0.5
        elif i > 0:
            y = max(380, min(H - 380, y + R.choice([-1, 1]) * R.uniform(120, 260)))
        c = (x, y)
        r = ROOM_R.get(bk, 240)
        a = b = c
        if bk == "mud":
            a, b = (x, H * 0.24), (x, H * 0.78)
        rooms.append({"kind": bk, "c": c, "r": r, "a": a, "b": b, "i": i})
    # ground: rooms and corridors
    for i, rm in enumerate(rooms):
        if rm["kind"] == "mud":
            terr.append(stroke("low", 150, [rm["a"], rm["b"]]))
        elif rm["kind"] == "climb":
            terr.append(stroke("low", rm["r"], [(rm["c"][0], rm["c"][1] + 60)]))
        else:
            terr.append(stroke("low", rm["r"], [rm["c"]]))
        if i > 0:
            prev = rooms[i - 1]
            mid = ((prev["b"][0] + rm["a"][0]) / 2 + R.uniform(-40, 40), (prev["b"][1] + rm["a"][1]) / 2 + R.uniform(-60, 60))
            seg = [prev["b"], mid, rm["a"]]
            terr.append(stroke("low", 105, seg))
            path_pts += seg if not path_pts else seg[1:]
    terr.append(stroke("path", 30, path_pts))
    # features that change the ground (drawn last so they win)
    for rm in rooms:
        cx, cy = rm["c"]
        k = rm["kind"]
        if k == "river" or k == "swingriver":
            terr.append(stroke("water", 82, [(cx + R.uniform(-30, 30), -60), (cx + R.uniform(-30, 30), cy), (cx + R.uniform(-30, 30), H + 60)]))
        if k == "pond":
            terr.append(stroke("water", 120, [(cx, cy + 40)]))
        if k == "lake":
            terr.append(stroke("water", 260, [(cx, -40), (cx, H + 40)]))
        if k == "mud":
            terr.append(stroke("mud", 96, [(rm["a"][0], rm["a"][1] + 70), (rm["b"][0], rm["b"][1] - 90)]))
        if k == "climb":
            terr.append(stroke("high", 140, [(cx, cy - 250)]))
            terr.append(stroke("high", 190, [(cx + 90, cy - 420)]))
            terr.append({"kind": "vine", "r": 0, "shape": "rect", "points": [[int(cx - 50), int(cy - 140)], [int(cx + 50), int(cy - 10)]]})
        if k == "beach":
            terr.append(stroke("water", 200, [(cx - 400, H + 120), (cx + 400, H + 120)]))
    base = "cliff"

    def free_spot(p, spread, tries=30):
        for _ in range(tries):
            q = jitter(p, spread)
            if kind_at(terr, base, q) in ("low", "path", "stone") and all(math.dist(q, (e["x"], e["y"])) > 46 for e in ents if e["type"] in ("tree", "rock", "boulder", "shrine", "bench", "npc", "stepstone")):
                return q
        return p

    def side_pocket(rm, reward):
        cx, cy = rm["c"]
        dy = -1 if cy > H / 2 else 1
        pc = (cx + R.uniform(-60, 60), cy + dy * (rm["r"] + 150))
        terr.insert(len(terr) - 1, stroke("low", 95, [pc]))
        terr.insert(len(terr) - 1, stroke("low", 62, [rm["c"], pc]))
        ents.append(ent(*reward[:1], pc[0], pc[1], **reward[1]))
        return pc

    species = ex.get("trees", []) + CH_TREES[ch]
    enemies = list(ex.get("enemies", []))
    fight_rooms = [rm for rm in rooms if rm["kind"] in ("ambush", "field", "plaza")]
    if not fight_rooms:
        fight_rooms = [rm for rm in rooms if rm["kind"] in ("grove", "traps", "river", "shrine")] or rooms[1:-1]
    mentor = ex.get("npc", CH_MENTOR[ch])
    tags_story = []
    lamp_count = 0
    gate_tag = None
    for rm in rooms:
        cx, cy = rm["c"]
        k = rm["kind"]
        rr = rm["r"]
        if k == "start":
            ents.append(ent("player_start", cx - 110, cy + 20))
            ents.append(ent("npc", cx + 40, cy - 70, variant=mentor, tag="mentor", lines=[summary + ".", "Go now, Angada. Rama's cause needs you."]))
            for a in ex.get("allies", []):
                ents.append(ent("ally", cx - 150, cy + 80, variant=a, follow=True))
            if ex.get("bench") or num % 5 == 0:
                ents.append(ent("bench", cx - 20, cy + 120))
            for j in range(2):
                q = free_spot((cx + R.choice([-1, 1]) * rr * 0.65, cy + R.choice([-1, 1]) * rr * 0.55), 30)
                ents.append(ent("tree", q[0], q[1], variant=R.choice(species), scale=round(R.uniform(1.3, 1.5), 2)))
        elif k in ("grove", "beach"):
            n = 5 if k == "grove" else 3
            for j in range(n):
                ang = [0.9, 2.2, 3.9, 5.4, 1.57][j] + R.uniform(-0.2, 0.2)
                q = free_spot((cx + math.cos(ang) * rr * 0.62, cy + math.sin(ang) * rr * 0.62), 25)
                v = species[j % len(species)] if k == "grove" else "palm"
                ents.append(ent("tree", q[0], q[1], variant=v, scale=round(R.uniform(1.35, 1.6), 2)))
            q = free_spot((cx, cy + rr * 0.25), 60)
            ents.append(ent("pebble", q[0], q[1]))
            if ex.get("honey"):
                q = free_spot((cx, cy - rr * 0.3), 60)
                ents.append(ent("pickup", q[0], q[1], variant="honey"))
        elif k == "traps":
            prev = rooms[rm["i"] - 1]
            kinds = CH_TRAPS[ch]
            for j in range(2 + (1 if ch > 2 else 0)):
                t = 0.35 + 0.3 * j / 2
                p = lerp(prev["b"], rm["a"], t)
                kind = kinds[j % len(kinds)]
                e = ent("trap", p[0], p[1], variant=kind, w=90, h=60)
                if kind == "darts":
                    e.update({"y": int(p[1] - 130), "dx": 0, "dy": 1})
                if kind == "log":
                    e.update({"length": 260})
                ents.append(e)
            reward = ("pickup", {"variant": "blessing"}) if num % 3 == 0 else ("pickup", {"variant": "scroll", "text": LORE.get(num, "")})
            side_pocket(rm, reward)
            for j in range(3):
                q = free_spot((cx, cy), rr * 0.6)
                ents.append(ent("rock", q[0], q[1], scale=round(R.uniform(0.8, 1.2), 2)))
        elif k in ("river", "swingriver"):
            if k == "river" and not ex.get("swing"):
                for j, dx in enumerate((-58, 0, 58)):
                    ents.append(ent("stepstone", cx + dx, cy + R.uniform(-14, 14)))
            else:
                ents.append(ent("swing", cx - 170, cy, dx=340, dy=0))
            ents.append(ent("zone", cx - rr * 0.7, cy, w=140, h=300, tag="crossing"))
        elif k == "pond":
            for j, dx in enumerate((-70, 0, 70)):
                ents.append(ent("stepstone", cx + dx, cy + 40 + R.uniform(-10, 10)))
            ents.append(ent("sacred_rock", cx - rr * 0.6, cy - rr * 0.45))
        elif k == "lake":
            for j in range(-2, 3):
                ents.append(ent("stepstone", cx + j * 105, cy + math.sin(j * 1.3) * 30))
            ents.append(ent("zone", cx - 330, cy, w=120, h=320, tag="crossing"))
        elif k == "mud":
            ents.append(ent("zone", rm["a"][0], rm["a"][1] + 10, w=240, h=120, tag="slope"))
            for j in range(3):
                ents.append(ent("rock", rm["a"][0] + R.choice([-1, 1]) * 115, rm["a"][1] + 160 + j * 170, scale=0.9))
        elif k == "climb":
            top = (cx + 90, cy - 430)
            ents.append(ent("shrine", top[0] - 40, top[1] + 30, tag="lamp"))
            lamp_count += 1
            ents.append(ent("pickup", top[0] + 70, top[1] - 20, variant="scroll", text=LORE.get(num, "")))
            ents.append(ent("tree", top[0] + 120, top[1] + 60, variant=R.choice(species), scale=1.4))
            ents.append(ent("zone", cx, cy - 330, w=200, h=120, tag="summit_zone"))
            if ex.get("npc_top"):
                ents.append(ent("npc", top[0] + 20, top[1] - 70, variant=ex["npc_top"], tag="summit", lines=[summary + "."]))
        elif k == "shrine":
            pc = side_pocket(rm, ("shrine", {"tag": "lamp"}))
            lamp_count += 1
            ents.append(ent("tree", pc[0] + 55, pc[1] - 45, variant="peepal" if ch < 5 else R.choice(species), scale=1.5))
            if num % 2 == 0:
                ents.append(ent("pickup", cx + 60, cy, variant="scroll", text=LORE.get(num, "")))
        elif k == "plaza":
            for j in range(4):
                ang = j * math.pi / 2 + 0.78
                q = (cx + math.cos(ang) * rr * 0.62, cy + math.sin(ang) * rr * 0.5)
                ents.append(ent("decor", q[0], q[1], variant="banner" if j % 2 else "fire"))
        elif k == "field":
            for j in range(4):
                q = free_spot((cx, cy), rr * 0.7)
                ents.append(ent("boulder", q[0], q[1]))
        elif k == "arena":
            for j in range(4):
                ang = j * math.pi / 2 + 0.78
                ents.append(ent("rock", cx + math.cos(ang) * rr * 0.62, cy + math.sin(ang) * rr * 0.62, scale=1.6))
            ents.append(ent("zone", cx - rr * 0.55, cy, w=140, h=rr * 1.2, tag="arena"))
        elif k == "exit":
            ents.append(ent("exit", cx + 60, cy, w=150, h=150, tag="exit"))
            if ex.get("end_decor"):
                ents.append(ent("decor", cx + 80, cy - 150, variant=ex["end_decor"]))
            elif template in ("arena", "climb", "cave"):
                ents.append(ent("decor", cx + 90, cy - 170, variant="temple" if template != "cave" else "cave"))
            if ex.get("npc_end"):
                ents.append(ent("npc", cx - 90, cy + 70, variant=ex["npc_end"], tag="ending", lines=["You made it, Angada. " + LORE.get(num, "")[:160]]))
    # enemies into the fight rooms; gate the way out of the first fight room for fight levels
    for j, v in enumerate(enemies):
        rm = fight_rooms[j % len(fight_rooms)]
        q = free_spot(rm["c"], rm["r"] * 0.55)
        ents.append(ent("enemy", q[0], q[1], variant=v, tag="foes"))
    if goal in ("fight", "defend") and enemies:
        rm = fight_rooms[0]
        if rm["i"] + 1 < len(rooms):
            nxt = rooms[rm["i"] + 1]
            d = (nxt["a"][0] - rm["c"][0], nxt["a"][1] - rm["c"][1])
            L = math.hypot(*d) or 1
            gp = (rm["c"][0] + d[0] / L * (rm["r"] + 40), rm["c"][1] + d[1] / L * (rm["r"] + 40))
            ents.append(ent("barrier", gp[0], gp[1], w=44, h=340, tag="gate"))
            gate_tag = "gate"
    for i, n2 in enumerate(ex.get("npc2", [])):
        rm = rooms[len(rooms) // 2]
        q = free_spot((rm["c"][0] - 60 + i * 80, rm["c"][1] - 50), 30)
        ents.append(ent("npc", q[0], q[1], variant=n2, tag="witness" if i == 0 else "", lines=["Angada! " + summary + "."]))
    boss = ex.get("boss")
    if boss:
        rm = [r for r in rooms if r["kind"] == "arena"][0]
        if boss == "boar_alpha_enemy":
            ents.append(ent("enemy", rm["c"][0] + 80, rm["c"][1], variant="boar_alpha", tag="boss", asleep=True))
        else:
            ents.append(ent("boss", rm["c"][0] + 90, rm["c"][1], variant=boss, tag="boss", asleep=True))
    if num % 8 == 0:
        rm = rooms[-2]
        q = free_spot(rm["c"], rm["r"] * 0.5)
        ents.append(ent("pickup", q[0], q[1], variant="blessing"))
    if num % 3 == 0 and not any(e["type"] == "sacred_rock" for e in ents):
        q = free_spot(rooms[0]["c"], 150)
        ents.append(ent("sacred_rock", q[0], q[1]))
    for kname in ("boats",):
        if ex.get(kname):
            ents.append(ent("decor", W * 0.6, H - 90, variant="boat"))
    if ex.get("palace"):
        ents.append(ent("decor", rooms[-1]["c"][0] - 60, rooms[-1]["c"][1] - 230, variant="palace"))
    if ex.get("banners"):
        rm = fight_rooms[0]
        for i in range(3):
            ents.append(ent("decor", rm["c"][0] - 100 + i * 100, rm["c"][1] - rm["r"] * 0.5, variant="banner", breakable=True, tag="banner"))
    for i in range(ex.get("pebbles", 0)):
        q = free_spot(rooms[1 + i % (len(rooms) - 2)]["c"], 120)
        ents.append(ent("pebble", q[0], q[1]))

    # ---- story: one clear goal at a time, with hints that teach the moves
    talk_first = goal == "talk" and not ex.get("npc2") or ex.get("npc") or num in (1, 17, 33, 47, 63, 91)
    hint_name = mentor.replace("_npc", "").replace("_", " ").title()
    if talk_first:
        story.append({"objective": name, "hint": "Talk to %s  [E]" % hint_name, "when": "talk:mentor"})
    if goal == "explore" or goal == "swing":
        for rm in rooms:
            k = rm["kind"]
            if k in ("river", "swingriver", "lake") and any(e.get("tag") == "crossing" for e in ents):
                story.append({"objective": "Cross the water", "hint": "Run at the stepping stones to leap across" if k != "swingriver" else "Jump [Space] near the branch to swing by your tail", "when": "reach:crossing"})
                break
        if any(e.get("tag") == "slope" for e in ents):
            story.append({"objective": "Down the slope", "hint": "Slide down the mud; steer left and right", "when": "reach:slope"})
        if any(e.get("tag") == "summit_zone" for e in ents) and not ex.get("npc_top"):
            story.append({"objective": "Climb the cliff", "hint": "Climb the vines up to the shrine", "when": "reach:summit_zone"})
    if goal == "fight" and enemies:
        st = {"objective": "Fight!", "hint": "Defeat or spare the enemies", "when": "defeat:foes", "then": ["say:The way is clear."]}
        if gate_tag:
            st["then"] = ["open:gate", "say:The gate opens. The way is clear."]
        story.append(st)
    elif goal == "defend" and enemies:
        st = {"objective": "Hold the line", "hint": "Defeat every attacker", "when": "defeat:foes", "then": ["say:They are driven back!"]}
        if gate_tag:
            st["then"] = ["open:gate", "say:They are driven back! Move on."]
        story.append(st)
    elif goal == "collect":
        item = ex.get("collect", "mango")
        if item == "pebble_count":
            story.append({"objective": "Bless the stones", "hint": "Light the shrine diya  [E]", "when": "light:1"})
        elif item in ("bamboo", "softwood", "fibre"):
            story.append({"objective": "Gather materials", "hint": "Stand by trees and press E to gather (%s)" % item, "when": "collect:%s:2" % item})
        else:
            story.append({"objective": "Collect %s" % item, "hint": "Shake fruit trees with E, or find them along the way", "when": "collect:%s:3" % item})
    elif goal == "light":
        story.append({"objective": "Light the lamps", "hint": "Light every diya  [E]", "when": "light:%d" % max(1, lamp_count)})
    elif goal == "talk" and ex.get("npc2"):
        story.append({"objective": "Find them", "hint": "Talk to %s" % ex["npc2"][0].replace("_", " ").title(), "when": "talk:witness"})
    elif goal == "survive":
        story.append({"objective": "Survive!", "hint": "Stay alive until dawn", "when": "survive:45"})
    elif goal == "stealth":
        story.append({"objective": "Stay hidden", "hint": "Jump into trees to hide; slip past to the far side", "when": "reach:exit"})
    if gate_tag and not any(s.get("when") == "defeat:foes" for s in story):
        story.append({"objective": "Clear the way", "hint": "Defeat or spare the enemies to open the gate", "when": "defeat:foes", "then": ["open:gate"]})
    if ex.get("npc_top"):
        story.append({"objective": "Climb up", "hint": "Climb the vines and talk to %s" % ex["npc_top"].replace("_", " ").title(), "when": "talk:summit"})
    if boss:
        story.append({"objective": "Onward", "hint": "Enter the arena", "when": "reach:arena", "then": ["wake:boss"]})
        bname = boss.replace("_", " ").title() if boss != "boar_alpha_enemy" else "Boar alpha"
        bthen = ["power:" + ex["power"]] if ex.get("power") else []
        story.append({"objective": "Boss: " + bname, "hint": "Watch its attacks, strike when it is open", "when": "defeat:boss", "then": bthen + ["say:Victory!"]})
    if ex.get("npc_end"):
        story.append({"objective": "Report", "hint": "Talk to %s" % ex["npc_end"].replace("_", " ").title(), "when": "talk:ending"})
    then_final = []
    if ex.get("power") and not boss:
        then_final.append("power:" + ex["power"])
    if ex.get("bhakti"):
        then_final.append("bhakti:%d" % ex["bhakti"])
    if not story or story[-1].get("when") != "reach:exit":
        story.append({"objective": "Move on", "hint": "Reach the flag", "when": "reach:exit", "then": then_final + ["win"]})
    else:
        story[-1]["then"] = then_final + ["win"]

    fix_placement(terr, base, ents, path_pts)
    dress(terr, base, ents, size, biome, species)
    return {
        "format": 1, "id": "ch%d_%02d" % (ch, num), "number": num, "chapter": ch, "name": name,
        "summary": summary, "source": source, "unlocks": "", "biome": biome,
        "size": size, "cliff_height": 48, "base": base,
        "intro": summary + ".",
        "cutscene_before": CUT_BEFORE.get(num, ""), "cutscene_after": CUT_AFTER.get(num, ""),
        "lore": {"title": name, "text": LORE.get(num, "")},
        "handmade": False, "revision": 0, "design": 2,
        "terrain": terr, "entities": ents, "story": story,
    }


def dress(terr, base, ents, size, biome, species):
    """Scenery on the cliff tops around the playable ground (not reachable)."""
    W, H = size
    main_kind, extra_kind = DRESS.get(biome, ("trees", None))
    rng = random.Random(W * 31 + len(ents))
    step = 120
    for gy in range(40, H + 60, step):
        for gx in range(30, W + 40, step):
            p = (gx + rng.uniform(-45, 45), gy + rng.uniform(-45, 45))
            here = kind_at(terr, base, p)
            if here != "cliff":
                continue
            # keep the trunk on the cliff top, clear of the walkable edge (tops are drawn 48px up)
            if any(kind_at(terr, base, (p[0] + dx, p[1] + dy)) != "cliff" for dx, dy in ((0, 60), (40, 30), (-40, 30), (0, -20), (55, 0), (-55, 0))):
                continue
            # a tall tree just below walkable ground would hide it: keep a clear band above trunks
            clear_above = all(kind_at(terr, base, (p[0] + dx, p[1] + dy)) == "cliff" for dx, dy in ((0, -120), (0, -200), (0, -270), (70, -170), (-70, -170), (60, -250), (-60, -250)))
            near = any(kind_at(terr, base, (p[0] + dx, p[1] + dy)) != "cliff" for dx, dy in ((0, 260), (200, 0), (-200, 0), (0, -200), (150, 150), (-150, 150)))
            if not near and rng.random() < 0.55:
                continue
            kind = main_kind if (extra_kind is None or rng.random() < 0.75) else extra_kind
            if not clear_above and kind in ("trees", "palms", "huts", "walls", "camp"):
                if rng.random() < 0.82:
                    continue
                kind = "rocks"
            if kind == "trees":
                ents.append(ent("tree", p[0], p[1], variant=rng.choice(species[:4] + ["banyan", "sal", "neem"]), scale=round(rng.uniform(1.4, 1.9), 2), on_cliff=True))
            elif kind == "palms":
                ents.append(ent("tree", p[0], p[1], variant="palm", scale=round(rng.uniform(1.3, 1.7), 2), on_cliff=True))
            elif kind == "rocks":
                if main_kind != "rocks" and rng.random() < 0.5:
                    continue
                ents.append(ent("rock", p[0], p[1], scale=round(rng.uniform(1.0, 1.6), 2), on_cliff=True))
            elif kind == "huts":
                if rng.random() < 0.5:
                    ents.append(ent("decor", p[0], p[1], variant="hut", on_cliff=True))
                else:
                    ents.append(ent("tree", p[0], p[1], variant=rng.choice(["mango", "neem", "peepal"]), scale=1.5, on_cliff=True))
            elif kind == "walls":
                ents.append(ent("decor", p[0], p[1], variant=rng.choice(["wall", "wall", "banner"]), on_cliff=True))
            elif kind == "camp":
                ents.append(ent("decor", p[0], p[1], variant=rng.choice(["fire", "banner", "bones", "hut"]), on_cliff=True))


# ------------------------------------------------------------------ level 15 from the prototype
def valley_trial():
    def b(pts, r, kind="low"):
        return {"kind": kind, "r": r, "points": [[x, y] for x, y in pts]}
    terr = [
        b([(320, 330)], 250), b([(620, 300)], 120),
        b([(320, 330), (560, 470), (720, 640)], 125),
        b([(720, 640), (770, 1010)], 140),
        b([(770, 1010), (840, 1110), (880, 1420), (1200, 1520)], 135),
        b([(1200, 1520)], 330),
        b([(1200, 1520), (1760, 1530), (2000, 1500)], 125),
        b([(725, 690), (770, 1000)], 105, "mud"),
        b([(-100, 1260), (500, 1230), (900, 1262), (1300, 1236), (1700, 1250)], 105, "water"),
        {"kind": "water", "r": 0, "shape": "rect", "points": [[1660, 1330], [1880, 1720]]},
        b([(300, 360), (560, 470), (720, 640)], 34, "path"),
        b([(790, 1050), (840, 1110), (870, 1180)], 34, "path"),
        b([(880, 1360), (900, 1420), (1100, 1500)], 34, "path"),
        b([(1350, 1530), (1640, 1530)], 34, "path"), b([(1890, 1520), (1990, 1500)], 34, "path"),
        b([(2000, 1180)], 140, "high"), b([(2130, 900)], 310, "high"), b([(2260, 700)], 190, "high"),
        {"kind": "vine", "r": 0, "shape": "rect", "points": [[1950, 1290], [2050, 1420]]},
    ]
    E = []
    E.append(ent("player_start", 330, 380))
    E.append(ent("npc", 430, 300, variant="jambavan", tag="jambavan", lines=[
        "Angada! Rama has come to Kishkindha, and Sugriva has sworn to help him find Sita.",
        "Only the strongest Vanaras will join the search. Your trial lies in the valley below.",
        "Follow the trail down: the mud slope, the river, and beyond the clearing, the old temple.",
        "The forest provides for us. Stand by a tree and press E to gather. Banyan, neem, sal and bamboo each give wood or medicine.",
        "At the camp by the river there is a workbench. Vanaras fight with clubs, maces and stones, never swords. Craft yours there.",
        "And keep your devotion strong. Light the diyas, pray under the sacred peepal, and spare any foe who surrenders. Bhakti makes a Vanara strong.",
        "Beware the wild boars in this valley. Dodge their charge, and let them crash into a tree. J to strike, Space to jump, Shift to roll. Go!"]))
    for ty, x, y, s in [("peepal", 165, 265, 1.6), ("sal", 420, 525, 1.5), ("sal", 565, 585, 1.5), ("bamboo", 285, 545, 1.4), ("banyan", 650, 245, 1.5), ("neem", 500, 225, 1.4), ("mango", 200, 430, 1.5)]:
        E.append(ent("tree", x, y, variant=ty, scale=s))
    for x, y, v in [(640, 760, "banyan"), (900, 1080, "neem"), (960, 1150, "mango"), (1000, 1420, "sal"), (1320, 1380, "banyan"), (1050, 1640, "neem"), (1450, 1660, "mango"), (1250, 1700, "bamboo"), (2060, 1050, "sal"), (2240, 900, "banyan"), (2340, 1000, "neem"), (2080, 760, "ashoka")]:
        E.append(ent("tree", x, y, variant=v, scale=1.45))
    E.append(ent("bench", 915, 1065))
    for x, y in [(700, 760), (800, 850), (730, 930)]:
        E.append(ent("rock", x, y, scale=1.1))
    for x, y in [(868, 1196), (876, 1290)]:
        E.append(ent("stepstone", x, y))
    E.append(ent("swing", 1610, 1525, dx=340, dy=-10))
    for x, y in [(330, 420), (820, 1080), (930, 1440), (2010, 1210)]:
        E.append(ent("shrine", x + 50, y - 10, tag="diya"))
    E.append(ent("sacred_rock", 230, 300))
    for x, y in [(450, 420), (1150, 1560), (1400, 1500), (2100, 1100), (800, 1020)]:
        E.append(ent("pebble", x, y))
    for k, x, y, w, h in [("spike", 610, 530, 90, 44), ("spike", 1430, 1528, 46, 120), ("spike", 2090, 1040, 130, 40)]:
        E.append(ent("trap", x, y, variant=k, w=w, h=h))
    for x, y in [(885, 1462), (1260, 1410), (2050, 1110)]:
        E.append(ent("trap", x, y, variant="snare", w=30, h=30))
    for x, y in [(560, 470), (790, 1120)]:
        E.append(ent("enemy", x, y, variant="boar", tag="boars"))
    for x, y in [(905, 1345), (1010, 1475)]:
        E.append(ent("enemy", x, y, variant="snake"))
    for x, y in [(1120, 1420), (1320, 1460), (1180, 1640), (1340, 1620)]:
        E.append(ent("enemy", x, y, variant="spy", tag="spies", asleep=True))
    E.append(ent("zone", 1000, 1500, w=260, h=260, tag="clearing"))
    E.append(ent("barrier", 1560, 1530, w=40, h=280, tag="gate"))
    E.append(ent("decor", 2230, 640, variant="temple"))
    E.append(ent("decor", 250, 140, variant="cave"))
    E.append(ent("zone", 2150, 980, w=420, h=200, tag="temple_yard"))
    E.append(ent("boss", 2150, 860, variant="vikata", tag="boss", asleep=True))
    E.append(ent("pickup", 1480, 1580, variant="blessing"))
    E.append(ent("exit", 2230, 760, w=160, h=120, tag="exit", asleep=True))
    story = [
        {"objective": "The trial begins", "hint": "Talk to Jambavan  [E]", "when": "talk:jambavan"},
        {"objective": "Down the valley", "hint": "Slide down the mud, leap the river stones", "when": "reach:clearing", "then": ["wake:spies", "say:Spies of Ravana! Drive them out of Kishkindha!"]},
        {"objective": "Rakshasa spies!", "hint": "Defeat or spare the spies of Ravana", "when": "defeat:spies", "then": ["open:gate", "say:The spies are gone! The way east is open."]},
        {"objective": "The old temple", "hint": "Swing over the ravine, climb the vines", "when": "reach:temple_yard", "then": ["wake:boss", "say:Vikata the Smoke Captain guards the temple!"]},
        {"objective": "Vikata the Smoke Captain", "hint": "Jump his shockwave; strike right after his slam, when he is solid", "when": "defeat:boss", "then": ["wake:exit", "say:\"Well fought, Angada. Sugriva will hear of this!\""]},
        {"objective": "Victory", "hint": "Step through the temple gate", "when": "reach:exit", "then": ["win"]},
    ]
    return {
        "format": 1, "id": "ch1_15", "number": 15, "chapter": 1, "name": "The Valley Trial",
        "summary": "Slide, leap and climb to the old temple to prove you can lead", "source": "Side story",
        "unlocks": "Boss: Vikata the Smoke Captain", "biome": "kishkindha",
        "size": [2800, 2240], "cliff_height": 48, "base": "cliff",
        "intro": "The Valley Trial: prove you can lead the search.",
        "cutscene_before": "", "cutscene_after": "",
        "lore": {"title": "The Valley Trial", "text": LORE[15]},
        "handmade": True, "revision": 0,
        "terrain": terr, "entities": E, "story": story,
    }


def write(lv, force):
    ch = lv["chapter"]
    slug = "".join(c if c.isalnum() else "_" for c in lv["name"].lower()).strip("_")
    while "__" in slug:
        slug = slug.replace("__", "_")
    rel = "chapter%d/%03d_%s.json" % (ch, lv["number"], slug)
    path = os.path.join(LEVELS, rel)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if os.path.exists(path) and not force:
        old = json.load(open(path))
        if old.get("handmade") or int(old.get("revision", 0)) > 0:
            return rel  # edited in the editor: keep it
    with open(path, "w") as f:
        f.write("{\n")
        keys = list(lv.keys())
        for i, k in enumerate(keys):
            v = lv[k]
            if k in ("terrain", "entities", "story"):
                f.write('  "%s": [\n' % k)
                f.write(",\n".join("    " + json.dumps(x, ensure_ascii=False) for x in v))
                f.write("\n  ]")
            else:
                f.write('  "%s": %s' % (k, json.dumps(v, ensure_ascii=False)))
            f.write(",\n" if i < len(keys) - 1 else "\n")
        f.write("}\n")
    return rel


def main():
    force = "--force" in sys.argv
    files = []
    for row in L:
        num = row[0]
        if num == 15:
            lv = valley_trial()
        elif row[4] == "bridge":
            lv = build(*row)
            dress(lv["terrain"], lv["base"], lv["entities"], lv["size"], lv["biome"], CH_TREES[lv["chapter"]])
        else:
            lv = build2(*row)
        files.append(write(lv, force))
    files.sort()
    json.dump(files, open(os.path.join(LEVELS, "index.json"), "w"), indent=1)
    print("Wrote %d levels" % len(files))


if __name__ == "__main__":
    main()
