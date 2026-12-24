"""The feedback checklist page: python3 tools/feedback/checklist.py <version> <picture.jpg> <out.html>
Each question: (id, words, what to look at). Ids must stay, answers are kept under them."""
import base64, json, sys, html

GO = 'Title screen, Chapters, then the level'
QUICK = [
 ("q_start", "The first five minutes", "Start a new game. Is it clear what to do, and can you see everybody you must find?"),
 ("q_talk", "The dialogue", "Any level. Does it sound like the Ramayana, with the world in the balance?"),
 ("q_vikata", "Vikata", "The boss of the prologue. He vanishes, then strikes from behind. Fair? Exciting?"),
 ("q_boss", "How hard the bosses are", "Try two or three others: The Great Asura, Mahaparshva, Rama and Ravana."),
 ("q_giant", "Climbing the giant", "Chapter 5, Kumbhakarna. Climb from his hand to the wound, hold left click, let go."),
 ("q_court", "Ravana's court", "Chapter 5, Ravana's Court. Does the moment land now?"),
 ("q_end", "The last fight", "Chapter 5, Rama and Ravana. The duel overhead, the masks, the arrow of Brahma."),
 ("q_home", "The coronation and the homecoming", "Chapter 6, Coronation, then Homecoming."),
]
# what is new in this version, shown under the question
NEW = {
 "q_start": "tall plants no longer grow in front of anybody you must find, in every level",
 "q_talk": "every line of the main story is written anew",
 "q_vikata": "he is truly gone in his smoke and comes back behind you, already striking. He opens the fight with it",
 "q_boss": "every boss has more moves, hits harder and is less easy to read",
 "q_giant": "the camera comes close behind him, he climbs hand over hand on the giant's skin, and draws back before each blow",
 "q_court": "the court, the talk and the planted foot are staged again, close to Valmiki",
 "q_end": "Rama and Ravana fight in their chariots while you fight below, and Ravana's fall is played out in the game",
 "q_home": "Rama gives Angada his own armlet, and lamps go down the river for Vali",
}
WAS = {"q_talk": "st_talk", "q_boss": "df_boss", "q_home": "q_end"} # asked under another name before
TOPICS = [
("Moving about", [
 ("mv_run", "Running and turning", "Smooth, quick to answer, no sliding feet"),
 ("mv_jump", "Jump, double jump, landing", ""),
 ("mv_climb", "Climbing trees, cliffs and temples", "Anywhere he sticks, shakes or falls through"),
 ("mv_tail", "Hanging and swinging by the tail (C)", ""),
 ("mv_leap", "The great leap", "Crouch, then jump. Earned in the story"),
 ("mv_water", "Swimming, wading and moving water", "Boats, currents, the whirlpool"),
 ("mv_cam", "The camera", "Distance, walls in the way, big bosses"),
 ("mv_stuck", "Places where you got stuck", "Press F8 on the spot, it keeps the place"),
]),
("Fighting", [
 ("ft_light", "Light and heavy combos", "Gada first, then the spear and the sling"),
 ("ft_dodge", "The dodge", "Does it save you when you think it should?"),
 ("ft_marks", "Red marks on the ground", "Can you read them in time and in every light?"),
 ("ft_crowd", "Fighting many at once", ""),
 ("ft_foes", "The kinds of rakshasas", "Do they fight differently enough?"),
 ("ft_finish", "Finishing blows and sparing", "E beside a stunned one, or one who kneels"),
 ("ft_ally", "Companions in a fight", "Chapala, Laghu, Hanuman: a help or in the way?"),
 ("ft_line", "Battle lines in the war", "Chapter 5. Does it feel like an army?"),
 ("ft_fists", "Bare hands", "Narantaka's last stage and the last mask"),
]),
("Gifts of the gods (X)", [
 ("gf_surya", "Surya: sunbeam", "Rishyamukha Border"), ("gf_indra", "Indra: lightning", "Monsoon on Prasravana, Spy in the Rain"),
 ("gf_vayu", "Vayu: wind", "Calling the Armies, The Valley Trial"), ("gf_agni", "Agni: burning weapon", "The Cursed Forest, The Great Asura"),
 ("gf_ashvins", "The Ashvins: golden twin", "Rikshabila Cave, The Golden Grove"), ("gf_varuna", "Varuna: ice", "Shore Camp, Rakshasa Boats"),
 ("gf_vishva", "Vishvakarma: raising stone", "The Quarry Mountains, Nala's Plan"), ("gf_ocean", "The Ocean's Hold", "The Squirrel, The Whirlpool. New idea: do you like it?"),
 ("gf_garuda", "Garuda: wings", "Serpent Arrows, Garuda's Wings"), ("gf_kubera", "Kubera: golden rush", "The Last Raiders, Shuka's Last Stand"),
 ("gf_weave", "Do the gifts feel part of the story?", "The prayer, how each is earned, what it is for"),
]),
("Objectives and map", [
 ("ob_clear", "You always know what to do next", ""), ("ob_marks", "Coloured marks and pointers", ""),
 ("ob_map", "The map: drag, zoom, descriptions", ""), ("ob_hidden", "Hidden things stay hidden until found", "Does it make you explore?"),
 ("ob_variety", "Levels feel different from each other", "Name any two that feel the same"),
]),
("Story", [
 ("st_talk", "Conversations", "Length, tone, camera, easy to read"), ("st_true", "True to Valmiki", "Anything that feels wrong"),
 ("st_angada", "Angada as a person", "His father, Sugriva, his doubts"), ("st_shuka", "Shuka the spy", "Does his thread hold together to the end?"),
 ("st_laghu", "Laghu", "His death in Mahaparshva and his return"), ("st_leaves", "Leaves of lore", ""),
]),
("Birds, animals and people", [
 ("an_myna", "Mynas", "Wingbeat, glide, folded wings"), ("an_kite", "Kites in the sky", ""), ("an_deer", "Deer and blackbuck", "Grazing, walking, fleeing"),
 ("an_monkey", "Small monkeys", ""), ("an_people", "Vanaras and princes", "Walk, idle, faces in talks"), ("an_foes", "Rakshasas", "Any stiff or broken move"), ("an_angada", "Angada", ""),
]),
("How it looks", [
 ("lk_jungle", "Kishkindha", "Meadows, trees, paths, temples"), ("lk_sea", "The shore and the bridge", ""), ("lk_lanka", "Lanka", "White stone and gold"),
 ("lk_light", "Light and weather", "Morning, dusk, night, rain, mist"), ("lk_dark", "Land fading near rakshasas", "Too grey, or right?"),
 ("lk_fx", "Fire, water and magic", ""), ("lk_odd", "Anything floating, sunk or cut through", "F8 on the spot is best"),
]),
("Speed on your PC", [
 ("sp_smooth", "Smooth in the jungle", ""), ("sp_war", "Smooth in the big battles", "First Day of Battle, The Giant Walks"), ("sp_load", "Loading times", ""), ("sp_crash", "Crashes or freezes", "Which level, and what you did last"),
]),
("Difficulty", [
 ("df_early", "Chapter 1", ""), ("df_mid", "Chapters 2 to 4", ""), ("df_war", "Chapter 5", ""), ("df_boss", "Bosses in general", ""), ("df_stealth", "Sneaking", ""), ("df_fall", "What happens when you fall", "Do you start again too far back?"),
]),
("Menus, controls and sound", [
 ("mn_menu", "Menus and settings", ""), ("mn_keys", "The keys", "Any that sit badly under the hand"), ("mn_f8", "The F8 feedback note", "Quick enough to use while playing?"), ("mn_sound", "Sound so far", "Stand-in sound, real music comes later"),
]),
]
CH = ["Prologue and practice", "Chapter 1: Kishkindha", "Chapter 2: The Search South", "Chapter 3: The Shore", "Chapter 4: The Bridge", "Chapter 5: The War of Lanka", "Chapter 6: The Return"]
LV = [
(0,"prologue","The Burned Grove",1,"Both camps, freeing the scouts, Vikata, and how he slips away at the end"),
(1,"mango_groves","The Mango Groves",0,"Baskets, the thief, walking with Dadhimukha, guarding the lamp"),
(1,"c1_06_border","Rishyamukha Border",0,"Climbing to the lookout, the pilgrim, carrying water, Surya's gift"),
(1,"c1_08_duel","The Duel",0,"Watching Vali and Sugriva, the quiet after the arrow"),
(1,"c1_09_grief","Tara's Grief",0,"Flowers, sandalwood, the pyre, lamps on the water. A level without a fight: too slow, or right?"),
(1,"c1_11_monsoon","Monsoon on Prasravana",0,"Rain, the flood, the elder and the child, Indra's gift"),
(1,"c1_12_spy","Spy in the Rain",0,"Finding who is false, the chase, lightning on wet foes"),
(1,"c1_14_armies","Calling the Armies",0,"Vayu's gift, Jambavan, the signal fire"),
(1,"c1_15_valley","The Valley Trial",1,"Vikata again, crowned. Different enough from the first time?"),
(1,"c1_16_directions","The Four Directions",0,"Sugriva sends the search parties. Do you feel the size of the task?"),
(2,"c2_19_cursed","The Cursed Forest",0,"The dead wood, guarding the hearth, Agni's gift"),
(2,"c2_20_asura","The Great Asura",1,"He throws trees; his bark must burn"),
(2,"c2_25_cave","Rikshabila Cave",0,"Carrying the only light, the twin"),
(2,"c2_26_golden","The Golden Grove",0,"Spotting what is not real, the golden weight"),
(2,"c2_28_guardian","The Golden Guardian",1,"Mirrors and light; using the twin"),
(2,"c2_31_sampati","Sampati's Cliff",0,"The climb, the old vulture, where Sita is"),
(2,"c2_32_leap","Who Can Leap?",0,"The talk on the shore, Hanuman remembers"),
(3,"c3_33_mahendra","Mahendra Hill",0,"Clearing the hill, Hanuman's leap"),
(3,"c3_34_camp","Shore Camp",0,"Building the camp, the night attack, Varuna's gift"),
(3,"c3_37_boats","Rakshasa Boats",0,"Ice paths on the water, sneaking aboard"),
(3,"c3_39_seizer","The Shadow Seizer",1,"She pulls you by your shadow. Freeze her"),
(3,"c3_44_feast","Madhuvana: The Feast",0,"Honey, and a happy level. Does it make you smile?"),
(4,"c4_50_message","Shuka's Message",0,"The chase, then protecting the spy you caught"),
(4,"c4_52_anger","Rama's Anger",0,"The sea draws back, the turtles, the Ocean rises"),
(4,"c4_53_quarry","The Quarry Mountains",0,"Carrying stone, raising stone"),
(4,"c4_54_plan","Nala's Plan",0,"Building the first piers"),
(4,"c4_56_squirrel","The Squirrel",0,"The small helper, sand for the cracks, the Ocean's Hold"),
(4,"c4_58_whirlpool","The Whirlpool",1,"The makara: climb its neck, break the chains"),
(4,"c4_60_shore","Lanka's Shore",0,"The last stretch with Lakshmana, the banner"),
(5,"c5_65_court","Ravana's Court",0,"The message, the foot nobody can move"),
(5,"c5_66_roof","The Broken Roof",0,"Breaking the palace roof and getting out"),
(5,"c5_67_firstday","First Day of Battle",1,"The battle line, then Indrajit"),
(5,"c5_68_serpents","Serpent Arrows",0,"Rama and Lakshmana struck down, Garuda's nest"),
(5,"c5_69_wings","Garuda's Wings",0,"Flying. Easy to steer?"),
(5,"c5_71_vajra","Vajradamshtra",1,"The crystal lord who ruined Shuka"),
(5,"c5_76_rally","The Giant Walks",0,"Turning the fleeing army round"),
(5,"c5_78_kumbha","Kumbhakarna",1,"Ropes, then the climb"),
(5,"c5_79_narantaka","Narantaka",1,"The rider with the lance, then bare fists"),
(5,"c5_85_falsesita","The False Sita",0,"The trick, and seeing through it"),
(5,"c5_86_nikumbhila","Nikumbhila Grove",1,"Sneaking in, stopping the rite, Indrajit's end"),
(5,"c5_87_mahaparshva","Mahaparshva",1,"The breach, Laghu, the big mace"),
(5,"c5_90_final","Rama and Ravana",1,"Ten masks, a god for each, the last face"),
(6,"c6_94_raiders","The Last Raiders",0,"The stolen treasure, Kubera's gift"),
(6,"c6_95_laststand","Shuka's Last Stand",1,"Four borrowed shapes, then mercy"),
(6,"c6_99_coronation","Coronation",0,"Water from the rivers, the crown"),
(6,"c6_100_home","Homecoming",0,"The contest stone again, and goodbyes"),
]

def main(version, picture, out):
    pic = base64.b64encode(open(picture, "rb").read()).decode()
    data = {"v": version, "quick": QUICK, "topics": TOPICS, "ch": CH, "lv": LV, "new": NEW, "was": WAS}
    page = open(__file__.replace("checklist.py", "page.html"), encoding="utf-8").read()
    page = page.replace("@PIC@", pic).replace("@DATA@", json.dumps(data, ensure_ascii=False).replace("<", "\\u003c")).replace("@V@", html.escape(version))
    open(out, "w", encoding="utf-8").write(page)
    print(len(QUICK) + sum(len(t[1]) for t in TOPICS) + len(LV), "questions,", len(page) // 1024, "KB")

main(*sys.argv[1:4])
