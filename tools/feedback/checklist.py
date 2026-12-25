"""The feedback checklist page: python3 tools/feedback/checklist.py <version> <picture.jpg> <out.html>
Each question: (id, words, what to look at). Ids must stay, answers are kept under them."""
import base64, json, sys, html

GO = 'Title screen, Chapters, then the level'
QUICK = [
 ("q_giant", "Climbing Kumbhakarna", "Levels, Chapter 5, Kumbhakarna. Can you find the place to climb, and get to his neck?"),
 ("q_pad", "The Xbox controller", "Move, strike, dodge, jump, powers, heal, crouch. Any button under the wrong finger?"),
 ("q_boss", "Boss fights", "Vikata first, then the Great Asura or Mahaparshva. Entrance, moves, last blow."),
 ("q_gifts", "The gifts of the gods", "Vayu in The Gathering of the Host, the Ocean in The Smallest Builder. Do you see what each does, and when to use it?"),
 ("q_hide", "Hiding in the ferns", "Any camp. Is there enough cover, and do you know when you are hidden?"),
 ("q_phys", "Bodies, water and things", "Run into people, wade, throw jars, drop from a height. Anything unreal or stuck?"),
 ("q_cast", "The bad and the good, close up", "Rakshasas big and small, Vibhishana, Hanuman, Jambavan, in fights and in talks."),
 ("q_court", "Ravana's court", "Chapter 5. His sword stays away until he means it."),
 ("q_end", "The last fight and Rama's thanks", "Chapter 5, Rama and Ravana, to the end of the scene."),
 ("q_start", "The first five minutes", "Start a new game. Is it clear what to do?"),
]
# what is new in this version, shown under the question
NEW = {
 "q_giant": "he is 11 m tall, the places to climb are marked, he climbs with hands and feet, and the grip is mended",
 "q_pad": "your own list is mapped, the rest is filled in, and the pad is drawn on a page in the menu",
 "q_boss": "every boss has an entrance, new moves, a moment of rage and a close film of the last blow. The camera is lower. You cannot push a boss any more",
 "q_gifts": "every effect is redone, and the levels teach them: a safe place first, then a harder one, then a fight",
 "q_hide": "tall fern round every camp, he ducks by himself, and a clear sign when he is hidden. Ferns bend aside when he stands and fights",
 "q_phys": "steps, dust, splashes and wading are new, and what he hits falls, rolls and breaks",
 "q_cast": "every figure is new, with Indian jewellery, dress and weapons, shorter chins and flatter brows",
 "q_court": "camera beside the king, a new throne, and the sword drawn only when it is serious",
 "q_end": "both faces are seen when Rama thanks Angada",
 "q_start": "menu with four words: Play, Levels, Settings, More",
}
WAS = {"q_gifts": "gf_weave", "q_boss": "df_boss", "q_cast": "an_foes"} # asked under another name before
TOPICS = [
("Things I decided for you, say no to any", [
 ("my_cam", "The camera in boss fights", "42 degrees instead of 49, so he looks as tall as he is"),
 ("my_spare", "Who is not slain", "Angada does not slay the Makara or Shuka, and Kumbhakarna falls to Rama, as in Valmiki"),
 ("my_duck", "He ducks by himself in tall fern", "Only when guards are near"),
 ("my_flash", "A struck enemy lights up along his edges", "Before, all of him turned pale"),
 ("my_glow", "Angada glows through what hides him", "A gold shape behind pillars and trunks"),
 ("my_med", "Making medicine for somebody sick", "Gathering, making, and a word on the plant. Enough, or more of it?"),
 ("my_look", "The combo look for the whole game", "Blocky people in the old world. Is this the one?"),
]),
("Moving about", [
 ("mv_run", "Running and turning", "Smooth, quick to answer, no sliding feet"),
 ("mv_jump", "Jump, double jump, landing", ""),
 ("mv_climb", "Climbing trees, cliffs and temples", "Anywhere he sticks, shakes or falls through"),
 ("mv_tail", "Hanging and swinging by the tail (C)", ""),
 ("mv_leap", "The great leap", "Crouch, then jump. Earned in the story"),
 ("mv_water", "Swimming, wading and moving water", "Boats, currents, the whirlpool"),
 ("mv_cam", "The camera", "Distance, walls in the way, big bosses"),
 ("mv_push", "Bumping into people, animals and bosses", ""),
 ("mv_steps", "Footsteps, dust and splashes", ""),
 ("mv_stuck", "Places where you got stuck", "Press F8 on the spot, it keeps the place"),
]),
("Fighting", [
 ("ft_impact", "The weight of a blow", "Sparks, cracks, dust, the short stop when it lands"),
 ("ft_last", "The film of a boss's last blow", "Too long, too short, or right?"),
 ("ft_rage", "The moment a boss grows angry", ""),
 ("ft_block", "Leaves and pillars in the way of a fight", ""),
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
 ("gf_surya", "Surya: sunbeam", "The Forbidden Hill"), ("gf_indra", "Indra: lightning", "Four Months of Rain, A Stranger in the Palace"),
 ("gf_vayu", "Vayu: wind", "The Gathering of the Host, The Smoke Captain"), ("gf_agni", "Agni: burning weapon", "The Sage's Curse, The Sleeping Asura"),
 ("gf_ashvins", "The Ashvins: golden twin", "The Lightless Cave, The Palace of Maya"), ("gf_varuna", "Varuna: ice", "Waiting for Hanuman, Boats Without Lamps"),
 ("gf_vishva", "Vishvakarma: raising stone", "Mountains for the Bridge, The First Stone"), ("gf_ocean", "The Ocean's Hold", "The Smallest Builder, The Mouth of the Sea. New idea: do you like it?"),
 ("gf_garuda", "Garuda: wings", "Bound by Serpents, The Coming of Garuda"), ("gf_kubera", "Kubera: golden rush", "The Treasures of a Hundred Cities, Shuka Remembers"),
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
 ("sp_smooth", "Smooth in the jungle", ""), ("sp_war", "Smooth in the big battles", "The Gates of Lanka Open, Kumbhakarna Awakes"), ("sp_load", "Loading times", ""), ("sp_crash", "Crashes or freezes", "Which level, and what you did last"),
]),
("Difficulty", [
 ("df_early", "Chapter 1", ""), ("df_mid", "Chapters 2 to 4", ""), ("df_war", "Chapter 5", ""), ("df_boss", "Bosses in general", ""), ("df_stealth", "Sneaking", ""), ("df_fall", "What happens when you fall", "Do you start again too far back?"),
]),
("Menus, controls and sound", [
 ("mn_menu", "Menus and settings", ""), ("mn_pad", "The controller, button by button", "Sticks, RB, RT, B, A, d-pad, Y, X, press left stick"), ("mn_keys", "The keys", "Any that sit badly under the hand"), ("mn_f8", "The F8 feedback note", "Quick enough to use while playing?"), ("mn_sound", "Sound so far", "Stand-in sound, real music comes later"),
]),
]
CH = ["Prologue and practice", "Chapter 1: Kishkindha", "Chapter 2: The Search South", "Chapter 3: The Shore", "Chapter 4: The Bridge", "Chapter 5: The War of Lanka", "Chapter 6: The Return"]
LV = [
(0,"prologue","Fire in the Sacred Grove",1,"Both camps, freeing the scouts, Vikata, and how he slips away at the end"),
(1,"mango_groves","The First Lamp of Harvest",0,"Baskets, the thief, walking with Dadhimukha, guarding the lamp"),
(1,"c1_06_border","The Forbidden Hill",0,"Climbing to the lookout, the pilgrim, carrying water, Surya's gift"),
(1,"c1_08_duel","Brother Against Brother",0,"Watching Vali and Sugriva, the quiet after the arrow"),
(1,"c1_09_grief","Farewell to Vali",0,"Flowers, sandalwood, the pyre, lamps on the water. A level without a fight: too slow, or right?"),
(1,"c1_11_monsoon","Four Months of Rain",0,"Rain, the flood, the elder and the child, Indra's gift"),
(1,"c1_12_spy","A Stranger in the Palace",0,"Finding who is false, the chase, lightning on wet foes"),
(1,"c1_14_armies","The Gathering of the Host",0,"Vayu's gift, Jambavan, the signal fire"),
(1,"c1_15_valley","The Smoke Captain",1,"Vikata again, crowned. Different enough from the first time?"),
(1,"c1_16_directions","The Ring of Rama",0,"Sugriva sends the search parties. Do you feel the size of the task?"),
(2,"c2_19_cursed","The Sage's Curse",0,"The dead wood, guarding the hearth, Agni's gift"),
(2,"c2_20_asura","The Sleeping Asura",1,"He throws trees; his bark must burn"),
(2,"c2_25_cave","The Lightless Cave",0,"Carrying the only light, the twin"),
(2,"c2_26_golden","The Palace of Maya",0,"Spotting what is not real, the golden weight"),
(2,"c2_28_guardian","The Golden Guardian",1,"Mirrors and light; using the twin"),
(2,"c2_31_sampati","The Wingless Vulture",0,"The climb, the old vulture, where Sita is"),
(2,"c2_32_leap","A Hundred Yojanas",0,"The talk on the shore, Hanuman remembers"),
(3,"c3_33_mahendra","Hanuman's Leap",0,"Clearing the hill, Hanuman's leap"),
(3,"c3_34_camp","Waiting for Hanuman",0,"Building the camp, the night attack, Varuna's gift"),
(3,"c3_37_boats","Boats Without Lamps",0,"Ice paths on the water, sneaking aboard"),
(3,"c3_39_seizer","The Stolen Shadows",1,"She pulls you by your shadow. Freeze her"),
(3,"c3_44_feast","The Honey Grove",0,"Honey, and a happy level. Does it make you smile?"),
(4,"c4_50_message","Ravana's Messenger",0,"The chase, then protecting the spy you caught"),
(4,"c4_52_anger","Rama and the Ocean",0,"The sea draws back, the turtles, the Ocean rises"),
(4,"c4_53_quarry","Mountains for the Bridge",0,"Carrying stone, raising stone"),
(4,"c4_54_plan","The First Stone",0,"Building the first piers"),
(4,"c4_56_squirrel","The Smallest Builder",0,"The small helper, sand for the cracks, the Ocean's Hold"),
(4,"c4_58_whirlpool","The Mouth of the Sea",1,"The makara: climb its neck, break the chains"),
(4,"c4_60_shore","The Far Shore",0,"The last stretch with Lakshmana, the banner"),
(5,"c5_65_court","Ravana's Court",0,"The message, the foot nobody can move"),
(5,"c5_66_roof","Escape from Ravana's Palace",0,"Breaking the palace roof and getting out"),
(5,"c5_67_firstday","The Gates of Lanka Open",1,"The battle line, then Indrajit"),
(5,"c5_68_serpents","Bound by Serpents",0,"Rama and Lakshmana struck down, Garuda's nest"),
(5,"c5_69_wings","The Coming of Garuda",0,"Flying. Easy to steer?"),
(5,"c5_71_vajra","The Stealer of Faces",1,"The crystal lord who ruined Shuka"),
(5,"c5_76_rally","Kumbhakarna Awakes",0,"Turning the fleeing army round"),
(5,"c5_78_kumbha","The Fall of Kumbhakarna",1,"Ropes, then the climb"),
(5,"c5_79_narantaka","Narantaka's Charge",1,"The rider with the lance, then bare fists"),
(5,"c5_85_falsesita","The War Falls Silent",0,"The trick, and seeing through it"),
(5,"c5_86_nikumbhila","Indrajit's Last Rite",1,"Sneaking in, stopping the rite, Indrajit's end"),
(5,"c5_87_mahaparshva","The Last General",1,"The breach, Laghu, the big mace"),
(5,"c5_90_final","Rama and Ravana",1,"Ten masks, a god for each, the last face"),
(6,"c6_94_raiders","The Treasures of a Hundred Cities",0,"The stolen treasure, Kubera's gift"),
(6,"c6_95_laststand","Shuka Remembers",1,"Four borrowed shapes, then mercy"),
(6,"c6_99_coronation","The Lamps of Ayodhya",0,"Water from the rivers, the crown"),
(6,"c6_100_home","Home to Kishkindha",0,"The contest stone again, and goodbyes"),
]

def main(version, picture, out):
    pic = base64.b64encode(open(picture, "rb").read()).decode()
    data = {"v": version, "quick": QUICK, "topics": TOPICS, "ch": CH, "lv": LV, "new": NEW, "was": WAS}
    page = open(__file__.replace("checklist.py", "page.html"), encoding="utf-8").read()
    page = page.replace("@PIC@", pic).replace("@DATA@", json.dumps(data, ensure_ascii=False).replace("<", "\\u003c")).replace("@V@", html.escape(version))
    open(out, "w", encoding="utf-8").write(page)
    print(len(QUICK) + sum(len(t[1]) for t in TOPICS) + len(LV), "questions,", len(page) // 1024, "KB")

main(*sys.argv[1:4])
