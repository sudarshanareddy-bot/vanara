"""Chapter 1, Kishkindha: a prince loses his father and serves the people he blames for it."""
from kit import level, Level, PAMPA, KISHKINDHA, RISHYAMUKHA, PRASRAVANA


@level
def border():
    L = Level("c1_06_border", 6, 1, "Rishyamukha Border", [(0, 0, 6), (9, 17, 0), (4, 34, 8), (-14, 50, 6), (-6, 68, 8.5), (14, 80, 6), (10, 102, 9)],
              realm="hills", sky=("evening", "mist"), source="Valmiki, Kishkindha Kanda 11, and a side story",
              intro="Before sunrise, at the foot of the one hill King Vali can never enter.", goal="Climb Rishyamukha",
              country={"hills": 1.2, "places": [KISHKINDHA, PAMPA, PRASRAVANA]})
    L.film("opening",
           ("search", [0.24, 0.6, 0.48], [0.6, 0.6, 0.6], "Valmiki, Aranya Kanda 69 to 75", "Rama and Lakshmana have come far south, asking everyone for Sita. A dying voice sent them to a lake called Pampa, and to a hill beside it."),
           ("hanuman", [0.36, 0.52, 0.66], [0.55, 0.52, 0.86], "Valmiki, Kishkindha Kanda 2 to 5", "There a vanara in the dress of a holy man came down to meet them. His name was Hanuman. He carried both of them up the hill to his king, Sugriva."),
           ("council", [0.5, 0.5, 0.6], [0.5, 0.45, 0.9], "Valmiki, Kishkindha Kanda 15", "Angada's own spies brought the news home: Vali's banished brother has made friends with two strange archers."))
    L.rise(6, 6, 26, 7)
    L.build("gopuram_old", 2, 13, 7, 0.8, 0.75)
    for q in [(1, -4, 3), (3, -7, 2), (5, 7, -3)]:
        L.build("pillar", *q, 0.7, 0.85)
    L.build("nandi", 4, -9, 4, 1.2, 0.9)
    L.lamp("foot", "The Foot of the Hill", 2, 6, -3)
    L.lamp("ledge", "The Pilgrim's Rest", 4, 6, 3)
    L.talk("asks", "tara", 0, [
        ("tara", "This stone is the border, Angada. Your father must never pass it."),
        ("angada", "He is afraid of nothing. Why should he fear a hill?"),
        ("tara", "He once threw a dead demon, big as a house, and its blood fell on the hut of the sage Matanga. If Vali ever sets foot on this hill, he dies. That is why your uncle hides here."),
        ("?", [["Uncle Sugriva stole Father's throne.", "tara", "That is what your father believes. I was there. I believe it less every year."],
               ["Do you want me to fight him?", "tara", "I want you to look. That is harder."]]),
        ("tara", "See who his new friends are. Then come home and tell me, before you tell the king."),
    ], calls="Angada. Come here, quietly.", stay=False)
    L.card("matanga", "The Hill Vali Could Not Enter", "Valmiki", "Kishkindha Kanda 11", "Vali fought Dundubhi, a demon in the shape of a buffalo, and flung the body a whole league. Drops of its blood fell on the hermitage of the sage Matanga. The sage cursed whoever had done it: if he came to this wood again, he would die.\n\nSo Rishyamukha became the one safe place on earth for Sugriva.", "council", [0.5, 0.5, 0.6])
    L.step("reach", "look", "The Broken Gate", 2, "Climb the old gate and look at the hill", up=5.0, area=[L.at(2, 13, 7)[0], L.at(2, 13, 7)[1], 7], entry=L.at(2, 5, 3),
           done=("Somebody is awake up there", "Lamplight moves on the path. And in the rocks beside it, something without a lamp."))
    L.escort("pilgrim", "The Old Pilgrim", 2, 4, "Bring the pilgrim up the hill", "pilgrim",
             waves=[(0.3, 3, "scout warrior"), (0.75, 4, "warrior scout archer")], sky={"time": "morning", "weather": "mist"},
             intro="He climbs every day to greet the sun. Today somebody does not want him to arrive.",
             asks="Good morning, young one. Give an old man your arm. The sun does not wait.", thanks="Here. From here you can see it come.",
             done=("The pilgrim is safe", "He sits down facing east, as if nothing had happened."))
    L.step("carry", "water", "Water for the Sun", 4, "Carry water from the spring to the altar", items=[L.at(3, -5, 3)], to=[L.at(4, 0, 3) + [0]], what="water", name="Bowl of water", pace=0.7,
           done=("An offering", "Cupped hands, clear water, and the first light falling through it."))
    L.step("gift", "sun", "The Rising Sun", 4, "Offer the water to the sun", area=L.at(4, 0, 3) + [5], gives="surya",
           says="You have been taught to hate my son. Look for yourself, then. I will give you light to look by.", sky={"time": "morning", "weather": "clear"},
           done=("Surya's sunlight", "The sun is Sugriva's father. He lent his light to Vali's son all the same."))
    L.card("suryason", "Son of the Sun", "Valmiki", "Kishkindha Kanda and Uttara Kanda", "Vali is the son of Indra, lord of storms. Sugriva, his brother, is the son of Surya, the sun. That is why the poem so often calls Sugriva the sun's son.\n\nPouring water towards the rising sun is still a morning prayer in India today.", "hanuman", [0.4, 0.3, 0.6])
    L.step("marks", "watchers", "The Hidden Watchers", 5, "Turn the sunlight on Shuka's banners", what="black_banner", by="surya", area=L.at(5) + [12],
           marks=[L.at(5, -4, -3), L.at(5, 5, 3), L.at(5, -3, 7)], guards=L.foes(5, "scout archer sorcerer warrior", 6.5), clear=[L.at(5) + [9]],
           intro="They stand in plain sight, wrapped in Shuka's spells. The beam tears them open.",
           done=("Nobody watches this hill now", "Shuka's eyes are shut, for today."))
    L.fight("summit", "The Last of the Watch", 6, "warrior warrior archer brute", "Clear the summit",
            done=("The summit is quiet", "Across the valley four vanaras stand on a rock. One of them is looking straight at you."))
    L.d["folk"] += [{"at": L.at(6, 9, 13), "yaw": 210, "look": "king", "tint": "f2d2a4", "clip": "Idle", "when": ["done:sun"]},
                    {"at": L.at(6, 12, 11), "yaw": 220, "look": "hanuman", "clip": "Idle", "when": ["done:sun"]}]
    L.step("talk", "afar", "The Brother", 6, "Look across to Sugriva", area=L.at(6, 0, 4) + [7], lines=[
        ["angada", "That is him. He has my father's shoulders."], ["sugriva", "You there! Whose son are you?"], ["angada", "Vali's."],
        ["sugriva", "Then you are the boy I used to carry on my back. Go home, Angada. Please. Go home before the gates are shut."], ["angada", "He was crying. Why would he be crying?"]])
    L.ending("The Sun Is Up", "Angada runs home with sunlight in his hand and a question he cannot ask his father.")
    L.film("ending",
           ("hanuman", [0.62, 0.4, 0.5], [0.5, 0.45, 0.9], "Valmiki, Kishkindha Kanda 11 and 12", "Sugriva could not believe that anyone was strong enough to face Vali. So Rama set one arrow to his bow. It went through seven sala trees and the hill behind them, and came back to him."),
           ("search", [0.7, 0.55, 0.5], [0.5, 0.55, 0.8], "Side story", "Angada saw it from the hiding place of a boy who was told to go home. He understood it before anyone else in the palace. His father could die."))
    L.temples((1, "lion_seated"), (2, "mandapa_ruin"), (4, "hill_shrine"), (6, "rock_peak"), (3, "doorway"))
    return L


@level
def duel():
    L = Level("c1_08_duel", 8, 1, "The Duel", [(0, 0, 9), (-7, 21, 0), (2, 40, 10), (13, 58, 6), (4, 76, 8), (-9, 92, 0), (-6, 112, 13)],
              realm="garden", sky=("evening", "clouds"), source="Valmiki, Kishkindha Kanda 14 to 22",
              intro="A roar at the gates of Kishkindha. The whole city knows the voice.", goal="Reach your father")
    L.build("mandapa", 0, 2, -14, 0, 1.2)
    L.build("hut", 1, -9, 2, 1.4, 0.95)
    L.build("hut", 2, -14, 3, 1.5, 0.95)
    L.build("hut", 2, 15, -6, -1.3, 0.9)
    L.build("gopuram", 3, 15, 4, -0.9, 0.85)
    L.build("balance_gate", 5, 0, 0, 0.6, 1.4)
    for q in [(2, -8, 9), (2, 9, 9), (4, -9, 3), (4, 9, -2)]:
        L.build("pillar", *q, 0.4, 0.9)
    L.lamp("palace", "The Palace Steps", 0, 6, 2)
    L.lamp("well", "The Well Square", 2, -7, -6)
    L.lamp("gate", "The Outer Gate", 4, 6, 4)
    L.talk("begs", "tara", 0, [
        ("tara", "Do not go, my lord. He ran from you this morning, beaten. Now he is back within the hour, and shouting. Who stands behind him?"),
        ("vali", "Let him bring whoever he likes."),
        ("tara", "Angada saw them. Two brothers, archers. Tell him, Angada."),
        ("?", [["Father, one arrow went through seven trees.", "vali", "Then he is a great archer. And a man of dharma, they say. Such a man does not shoot from hiding."],
               ["Father, please. Listen to her.", "vali", "I have listened to her every day of my life. Today my brother is calling me a coward at my own door."]]),
        ("vali", "I will not kill him. I will break his pride and send him back. Keep the boy here."),
    ], calls="Angada, here! He will not hear me. Help me.", others=[("vali", -2.2, 1.5)], stay=False)
    L.card("tarawarns", "Tara Knew", "Valmiki", "Kishkindha Kanda 15", "In Valmiki it is Tara who sees the danger. Angada's spies told him that Sugriva had made friends with two princes of Ayodhya, and he told his mother. She begs Vali to make peace.\n\nVali thanks her for her love, and goes. The poem calls her wise again and again; Vali's last words to Sugriva are to do whatever Tara says.", "kishkindha", [0.5, 0.4, 0.6])
    L.hazard("rocks", 2, 16, 1.5, 12, when=["done:t_begs", "!done:gate_run"])
    L.hazard("rocks", 4, 13, 1.3, 14, when=["done:t_begs", "!done:gate_run"])
    L.step("marks", "square", "Boulders over the City", 2, "Get the townspeople out of the square", what="scared", hold=0.5, verb="Send them to the cellars",
           marks=[L.at(2, -6, 2), L.at(2, 5, 5), L.at(2, 1, -7), L.at(2, 8, -2), L.at(2, -3, 8)], clear=[L.at(2) + [11]],
           intro="Two kings are fighting outside the walls, and the hills are their stones.",
           done=("The square is empty", "Behind you a roof falls in. Nobody is under it."))
    L.escort("grandmother", "The Last House", 2, 4, "Bring the mother to the gatehouse", "mother",
             waves=[(0.45, 3, "warrior scout")], asks="Prince! My legs are shaking. Take me to the gatehouse, it is stone.", thanks="Go on, child. Go to your father.", danger="What are they? They are inside the walls!",
             done=("She is under the arch", "Rakshasas, here, today. Someone was waiting for this."))
    L.fight("looters", "Shuka's Chance", 4, "warrior warrior scout archer", "Throw the raiders out of the city", sky={"time": "dusk", "weather": "clouds"},
            intro="Shuka's raiders came in over the wall while the whole city was looking the other way.",
            done=("The gate is free", "The roaring has stopped."))
    L.step("reach", "gate_run", "The Silence", 5, "Run to your father", area=L.at(6, 0, -9) + [6],
           done=("An arrow", "You heard the string. You did not see who held it."))
    here = ["done:gate_run"]
    c = L.at(6)
    L.d["folk"] += [{"at": [c[0], c[1] + 1], "yaw": 180, "look": "king", "tint": "fff0cc", "when": here, "lies": True},
                    {"at": [c[0] - 2.4, c[1] + 1.4], "yaw": 110, "look": "queen", "when": ["done:gate_run"], "clip": "Fixing_Kneeling"},
                    {"at": [c[0] + 3.2, c[1] + 2.6], "yaw": 230, "look": "king", "tint": "f2d2a4", "when": here},
                    {"at": [c[0] + 1.2, c[1] + 6.5], "yaw": 185, "look": "prince", "tint": "7f93a8", "when": here},
                    {"at": [c[0] + 3.4, c[1] + 7.4], "yaw": 195, "look": "prince", "when": here},
                    {"at": [c[0] - 3.4, c[1] + 6.6], "yaw": 160, "look": "hanuman", "when": here}]
    L.step("talk", "words", "Vali's Last Words", 6, "Stay with your father", area=c + [8], sky={"time": "evening", "weather": "clear"}, lines=[
        ["vali", "You shot me while I was fighting another. They told me that you were just, Rama.", 6],
        ["rama", "You drove out your brother and took his wife. This land is under my family's law, and I gave him my word.", 6.5],
        ["vali", "Words. And yet I cannot find the hole in them. Forgive my anger. Look after my son."],
        ["rama", "He will be to you, King Sugriva, what he was to Vali."],
        ["vali", "Brother. We could have had the kingdom and each other. It was not written so."],
        ["vali", "Take this garland. Indra gave it to me. Take it while I still live, or its light goes with me."],
        ["vali", "And take my boy. He is your equal in courage. Be his father now."],
        ["vali", "Angada. Come close. Four things, and then I am done."],
        ["vali", "Know the time and the place, and act as they ask."],
        ["vali", "Bear what is sweet and what is bitter with the same heart."],
        ["vali", "Be true to Sugriva. Never stand with his enemies."],
        ["vali", "Do not cling to anyone. Do not scorn anyone. Walk in the middle."],
        ["angada", "Father. I am here. Father?", 4]])
    L.card("fourwords", "Four Things", "Valmiki", "Kishkindha Kanda 22", "Dying, Vali gives Sugriva the golden garland of Indra and asks him to treat Angada as his own son. Then he turns to Angada. Look to time and place. Bear pleasure and pain. Obey Sugriva and do not side with those who are against him. Be neither too fond nor without affection: keep to the middle.\n\nEverything Angada does afterwards can be read as an answer to those words.", "kishkindha", [0.45, 0.5, 0.5])
    L.card("ramaanswer", "Was It Just?", "Valmiki", "Kishkindha Kanda 17 and 18", "Vali accuses Rama for almost a whole chapter: you hid, I had no quarrel with you, what will good people say? Rama answers that a younger brother's wife is like a daughter, and that Vali broke that law.\n\nVali accepts the answer. Readers have argued about it for two thousand years, and the poem lets both of them speak.", "search", [0.5, 0.5, 0.6])
    L.ending("The King Is Dead", "He was still holding your hand.")
    L.temples((2, "lamp_tower"), (2, "tank"), (3, "tower_b"), (4, "court_wall"), (1, "lion_seated"), (6, "tower_a"))
    return L


@level
def grief():
    L = Level("c1_09_grief", 9, 1, "Tara's Grief", [(0, 0, 8), (10, 18, 0), (18, 34, 8), (4, 48, 6), (-14, 58, 9), (6, 78, 8), (-6, 98, 10)],
              realm="garden", sky=("morning", "mist"), source="Valmiki, Kishkindha Kanda 25",
              intro="No drums. No enemies. There is wood to gather.", goal="Build your father's pyre")
    L.build("hall", 0, 4, -14, 0.1, 0.85)
    L.build("gopuram", 2, 13, 4, -1.0, 0.8)
    L.build("pillar", 2, -7, 3, 0.2, 0.9)
    L.build("pillar", 2, 3, 9, 0.9, 0.9)
    L.build("hut", 3, -12, -4, 1.2, 0.95)
    L.build("elephant_stone", 5, 8, 4, -2.0, 0.9)
    L.d["trees"] += [["k_mango"] + L.at(5, -6, 6) + [10], ["k_mango"] + L.at(5, 7, -6) + [9], ["k_banyan"] + L.at(4, -10, 6) + [12]]
    L.lamp("palace", "The Palace Steps", 0, 6, 2)
    L.lamp("river", "The River Steps", 6, 7, -6)
    L.talk("mother", "tara", 0, [
        ("tara", "They have washed him. They have put his arm rings on. He looks as if he were going to say something rude about breakfast."),
        ("angada", "..."),
        ("tara", "It has to be sandalwood, Angada. And flowers from the places he loved. You know where they are. Nobody else does."),
        ("?", [["I will bring all of it.", "tara", "Do not hurry. Today nothing is late any more."],
               ["Why do we let Sugriva near him?", "tara", "Because your father asked it. And because Sugriva has not stopped weeping either."]]),
    ], calls="Come and sit with me first.", dx=-1.6)
    L.ally("chapala")
    L.bark("chapala", "I will not talk, unless you want me to.")
    L.step("marks", "yard", "The Training Yard", 2, "Gather flowers in the training yard", what="flower", hold=0.7, verb="Pick them",
           marks=[L.at(2, 4, 3), L.at(2, -4, 5), L.at(2, 1, -5)], each=[["angada", "Here he let me win. Once. I knew, and he knew that I knew."], ["angada", "He broke this post the day I was born."], ["chapala", "He taught me to hold a spear here. Me, a gatekeeper's girl."]],
           done=("Three flowers", "The post still stands at an angle."))
    L.step("marks", "roof", "The Race Roof", 2, "Climb the race roof", what="flower", hold=0.7, verb="Pick it",
           marks=[L.at(2, 13, 4) + [10.9]], area=L.at(2, 9, 2) + [10], entry=L.at(2, 5, 1),
           each=[["angada", "From here to the river and back. I nearly had him that day. Nearly."]], done=("The race roof", "From up here the city looks the same as ever."))
    L.step("marks", "hill", "The Mango Hill", 5, "Gather flowers on the mango hill", what="flower", hold=0.7, verb="Pick them", marks=[L.at(5, -5, 4), L.at(5, 5, -4), L.at(5, 1, 6)],
           each=[["angada", "He could eat forty. He said a king stops at thirty nine."], ["angada", "He fell asleep under this one and a peacock sat on him."], ["chapala", "My mother sent these every harvest. He always sent back the basket, full of something else."]],
           done=("The flowers are gathered", "Now the wood."))
    L.stand("sugriva", 4, 2, 3)
    L.step("carry", "wood", "Sandalwood", 4, "Carry sandalwood to the river", items=[L.at(4, -4, 2), L.at(4, 0, 5), L.at(4, 4, -3), L.at(4, -3, -5)], to=[L.at(6, 0, 1) + [0]], what="sandalwood", name="Sandalwood", makes="pyre", pace=0.62,
           each=[["sugriva", "Let me take the other end. Please."], ["sugriva", "He carried me home on his shoulders once, when I broke my foot. It was four days' walk."], ["angada", "You wanted this."], ["sugriva", "I wanted my brother back. I asked for the wrong thing, and I got it."]],
           done=("The pyre is built", "Two people built it, one on each side."))
    L.stand("tara", 6, -4, -3)
    L.stand("sugriva", 6, 4, -3)
    L.step("carry", "fire", "The Son's Fire", 6, "Bring the flame and light the pyre", items=[L.at(6, 7, -4)], to=[L.at(6, 0, 1) + [0]], what="flame", name="Flame", makes="fire", pace=0.6, sky={"time": "dusk", "weather": "clear"},
           done=("It burns", "It is the eldest son who lights it. There is only one."))
    L.step("carry", "lamps", "Lamps on the Water", 6, "Set a lamp on the water for each memory", items=[L.at(6, 5, -5)], more=True, to=[L.at(6, -8, k * 3 - 3) + [0] for k in range(4)], what="diya", name="Clay lamp", pace=0.8, sky={"time": "night", "weather": "clear"},
           each=[["angada", "For the race."], ["angada", "For the post in the yard."], ["angada", "For thirty nine mangoes."], ["angada", "For the last one, that I have no name for."]],
           done=("Four lamps", "They go down the river together and nobody can say any more which is which."))
    L.talk("after", "tara", 6, [
        ("tara", "He told you to be true to Sugriva."),
        ("?", [["I will do it. I do not have to like it.", "tara", "No. Liking comes later, or it does not. Do it anyway."], ["I do not know if I can.", "tara", "Nobody knew if you could carry that wood, either."]]),
        ("tara", "Now come home. You have not eaten."),
    ], dx=-4, dz=-3, title="Home")
    L.card("pyre", "The King's Pyre", "Valmiki", "Kishkindha Kanda 25", "Sugriva, Tara and Angada bring Vali to the river on a litter, and the whole city walks behind. Angada, weeping, lights the fire with Sugriva beside him, and walks round it. Then they all go down to the river and offer water.\n\nThe painting shows this day. It was made in the hills of Kangra about 1780.", "kishkindha", [0.5, 0.5, 0.8])
    L.ending("Lamps on the River", "In the morning Sugriva is crowned. At Rama's wish, Angada is named crown prince. The city cheers, and he hears it from very far away.")
    L.film("ending", ("kishkindha", [0.4, 0.4, 0.5], [0.5, 0.5, 0.9], "Valmiki, Kishkindha Kanda 26", "Sugriva was crowned king with water from the rivers and the seas. Rama asked for one thing: that Vali's son be named crown prince. Then the clouds came up from the south, and it began to rain."))
    L.temples((6, "steps", 1.2), (6, "lamp_tower"), (4, "hero_stone", 1.2), (2, "shrine_carved"), (3, "tower_a"), (5, "well"))
    return L


@level
def monsoon():
    L = Level("c1_11_monsoon", 11, 1, "Monsoon on Prasravana", [(0, 0, 6), (-10, 17, 0), (-4, 34, 9), (-12, 52, 7), (4, 66, 7), (20, 80, 8), (14, 102, 9)],
              realm="hills", sky=("day", "rain"), source="Valmiki, Kishkindha Kanda 27 and 28, and a side story",
              intro="Four months of rain. No army can march. Rama waits in a cave on Prasravana hill, and somebody has to bring him rice.", goal="Bring the supplies up the rain hill")
    L.rise(6, 7, 26, 8)
    L.rise(4, 5, 24, 9)
    L.rise(3, 2.6, 20, 7)
    L.rise(5, 3, 20, 7)
    for q in [(2, -9, 4, 1.4), (2, 10, -3, -1.0), (2, 3, 11, 3.0), (3, -9, -1, 1.5), (3, 9, 3, -1.4)]:
        L.build("hut", *q, 0.95)
    L.build("gopuram_old", 4, 12, -4, -0.8, 0.7)
    L.lamp("road", "The Rain Road", 0, 5, 2)
    L.lamp("village", "The Hill Village", 3, 5, -5)
    L.lamp("high", "High Ground", 5, 6, -3)
    L.talk("orders", "sugriva", 0, [
        ("sugriva", "Rice, dried fruit, two blankets. The cave is near the top."),
        ("angada", "You have servants for that."),
        ("sugriva", "Yes. And I am asking my son."),
        ("?", [["I am not your son.", "sugriva", "No. But I promised him I would say it, so I will go on saying it."], ["Then I will go.", "sugriva", "Thank you. The river is rising. Look out for the hill people on your way."]]),
    ], calls="Angada. A word, before you are soaked.", stay=False)
    L.fight("bridge", "Thieves in the Rain", 2, "warrior scout scout archer", "Drive the raiders out of the village", done=("The village is free", "But the water behind the huts was a stream this morning."))
    L.tide(0.8, 30, when=["done:bridge"])
    L.tide(1.9, 40, when=["done:flood1"])
    L.tide(3.4, 40, when=["done:flood2"])
    L.tide(0.0, 40, when=["done:storm"])
    L.escort("flood1", "The Water Is Coming", 2, 4, "Lead the elder to the old gate", "elder", waves=[(0.7, 4, "scout warrior")], sky={"time": "day", "weather": "monsoon"},
             intro="The river has left its bed.", asks="The dam of logs has burst! Up, up, away from the water! I will follow you.", thanks="Now the others. My grandchildren are still down there!", done=("The elder is on dry stone", "The path you came by is gone."))
    L.step("carry", "flood2", "The Little Ones", 3, "Carry the children to the old gate", items=[L.at(3, -4, 2), L.at(3, 3, 4), L.at(3, 1, -4)], to=[L.at(4, 5, 2) + [0]], what="sack", name="A child in a blanket", pace=0.8,
           each=[["child", "Is it always this wet, being a prince?"], ["child", "I was not scared. My brother was scared."], ["child", "Was scared. Am not now."]], done=("All of them", "You count twice. Then a third time."))
    L.step("reach", "roof", "The Last Roof", 4, "Climb the old gate above the flood", up=5.5, area=L.at(4, 12, -4) + [7], entry=L.at(4, 5, 0),
           done=("Nothing left but water and sky", "Say it. Nobody can hear you up here."))
    L.step("gift", "storm", "Grandfather", 4, "Shout at the sky", area=L.at(4, 4, 2) + [5], gives="indra", says="I have watched you since you were born. He was my son. Do you think that only the clouds are weeping?",
           done=("Indra's lightning", "Indra, lord of storms, was Vali's father. The rain does not stop, but it is a different rain."))
    L.card("indravali", "Indra's Grandson", "Valmiki", "Kishkindha Kanda 11 and 22", "Vali was the son of Indra, king of the gods, who sends the rain and carries the thunderbolt. The golden garland that Vali wore in battle was Indra's present.\n\nThat makes Angada Indra's grandson. The poem says it in passing; this scene on the roof is ours.", "council", [0.5, 0.35, 0.5])
    L.fight("ridge", "Lightning on the Ridge", 5, "warrior warrior brute archer scout", "Clear the ridge. Wet ground carries lightning", done=("The way up is open", "The rice is wet. It will do."))
    L.step("carry", "supplies", "The Cave Mouth", 6, "Leave the supplies at the cave", items=[L.at(5, -3, 5)], to=[L.at(6, 0, 3) + [0]], what="sack", name="Rice and blankets", pace=0.7,
           done=("You put it down and turn to go", "You did not mean to be seen."))
    L.stand("rama", 6, 2, 6)
    L.stand("lakshmana", 6, 5, 6)
    L.step("talk", "thanks", "By Name", 6, "Leave quietly", area=L.at(6) + [9], lines=[
        ["rama", "Thank you, Angada."], ["angada", "You know my name?"], ["rama", "I asked your father to forgive me. He asked me to look after you. How could I not know your name?"],
        ["lakshmana", "He has asked about you every day. Every single day. In the rain."], ["rama", "Is the village safe?"], ["angada", "Yes. All of them."], ["rama", "Then you brought more up this hill today than rice."]])
    L.card("rains", "Rama Waits Out the Rain", "Valmiki", "Kishkindha Kanda 27 and 28", "In the four months of the monsoon no army could move. Rama and Lakshmana lived in a cave on Prasravana hill. Valmiki stops the story there and lets Rama describe the rain: clouds like stairs to the sun, frogs like drums, a sky that seems wounded and bandaged with cloud.\n\nMany readers think it is the most beautiful chapter in the book.", "search", [0.4, 0.5, 0.6])
    L.ending("The Rain Hill", "Angada walks home in the rain and is not as angry as he was this morning. It annoys him.")
    L.temples((0, "cave"), (2, "hill_shrine"), (3, "well"), (5, "rock_peak"), (6, "tank"))
    return L


@level
def spy():
    L = Level("c1_12_spy", 12, 1, "Spy in the Rain", [(0, 0, 8), (14, 14, 6), (8, 34, 8), (-12, 44, 7), (-10, 66, 8), (12, 76, 7), (4, 98, 11)],
              realm="garden", paved=1, sky=("night", "rain"), source="Side story", gift="indra",
              intro="Somebody in the palace kitchens asks too many questions. And Chapala says he has no smell.", goal="Find the spy")
    L.build("hall", 0, -2, -14, 0.0, 0.9)
    L.build("mandapa", 3, -15, 4, 1.45, 1.0)
    L.build("gopuram", 6, 0, 15, 3.1, 0.85)
    L.build("hut", 1, 9, 3, -1.4, 0.95)
    L.build("hut", 2, 13, 3, -1.5, 0.95)
    L.build("hut", 4, -11, -3, 1.3, 0.95)
    L.build("hut", 5, 11, 3, -1.2, 0.95)
    for q in [(2, -7, 6), (4, 8, 6), (6, -9, -6), (6, 10, -4)]:
        L.build("pillar", *q, 0.4, 0.9)
    L.lamp("kitchen", "The Kitchen Door", 0, 6, 2)
    L.lamp("yard", "The Potters' Yard", 3, 5, -4)
    L.lamp("wall", "Under the North Wall", 5, 5, -4)
    L.talk("nose", "chapala", 0, [
        ("chapala", "There is a new boy in the kitchen. Everybody likes him. He asks how many bears there are, and when the rain stops, and where Rama sleeps."),
        ("angada", "Boys ask things."),
        ("chapala", "Wet fur smells, prince. All of us smell tonight. He does not. He smells of nothing at all."),
    ], calls="Psst. Angada. Do not look at the kitchen.")
    L.ally("chapala")
    L.step("alike", "cooks", "The One Without a Smell", 1, "Find the false kitchen boy", rounds=[
        {"at": [L.at(1, -3, 2), L.at(1, 2, 4), L.at(1, 3, -2)], "sign": "eyes", "foes": [["scout"] + L.at(1, -5, 0)]}],
        look="runner", tint="c8b090", verb="Look him in the face", right="You. Turn round.", wrong="P-prince? I only do the onions!",
        intro="Three boys at the door. One of them never looks at you.", done=("He runs", "And he runs like nobody you ever taught."))
    L.step("chase", "roofs", "Over the Wet Roofs", 2, "Catch the spy", at=L.at(2), kind="scout", who="The kitchen boy", pace=5.0, blows=3, sky={"time": "night", "weather": "monsoon"},
           path=L.road(2, 6)[1:] + L.road(6, 3), ambush=[[4, "warrior"] + L.at(4, 4, 4), [9, "scout"] + L.at(6, -6, 0)],
           says="So many questions, prince! I only wanted soup!", away="Gone. He will come back to the potters' yard; his bag is there",
           done=("Lightning", "For one white moment his shadow on the wall has wings."))
    L.fight("trap", "Friends of the Boy", 4, "warrior sorcerer scout warrior", "Beat the rakshasas in the dark", done=("They were waiting for him", "So he meant to leave tonight, with everything he had counted."))
    L.fight("cornered", "Under the North Wall", 6, "scout warrior archer warrior brute", "Corner the spy", done=("Nowhere left", "He stops. He puts down the bag. He is not even out of breath."))
    L.stand("shuka", 6, 0, 5)
    L.step("talk", "name", "A Name", 6, "Speak to the spy", lines=[
        ["angada", "Shuka."], ["shuka", "You remembered! Most people only remember what I carried."], ["angada", "You burned the grove of lamps."],
        ["shuka", "I pointed at it. Others burned it. That is how I sleep. Badly."], ["angada", "Why do you serve him?"],
        ["shuka", "I used to have a name people were glad to hear. Ask the forest, if you ever go that far south."], ["shuka", "The rains are ending, little prince. Tell your king to look at the calendar."]])
    L.leave("shuka")
    L.card("shukaname", "Who Was Shuka?", "Later tradition", "Adhyatma Ramayana, Yuddha Kanda", "In Valmiki, Shuka is Ravana's messenger and spy. A later book, the Adhyatma Ramayana, tells what he was before: a gentle sage in the forest, a friend of the gods. A rakshasa tricked him, a curse fell on him, and he had to live as a rakshasa himself until he met Rama.\n\nThis game follows him along that road.", "shuka", [0.72, 0.52, 0.5])
    L.ending("A Green Bird", "Then there is only a green bird, going south through the rain.")
    L.film("ending",
           ("council", [0.5, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki, Kishkindha Kanda 31 to 35", "The rain stopped, and Sugriva had forgotten his promise. Lakshmana came through the city with his bowstring humming. Angada was the first to meet him. It was Tara who walked up to that anger and calmed it with nothing but words."),
           ("kishkindha", [0.6, 0.3, 0.5], [0.5, 0.4, 0.8], "Valmiki, Kishkindha Kanda 37", "And Sugriva, ashamed, sent out the call: to every mountain, every forest, every shore. Come."))
    L.temples((0, "pillar_yali"), (1, "tank"), (2, "mandapa"), (3, "tower_c"), (4, "lamp_tower"), (5, "court_wall"), (6, "lion_seated", 1.2))
    return L


@level
def armies():
    L = Level("c1_14_armies", 14, 1, "Calling the Armies", [(0, 0, 7), (12, 16, 0), (6, 34, 9), (-14, 46, 8), (-8, 66, 7), (12, 78, 9), (4, 100, 10)],
              realm="hills", sky=("morning", "clear"), source="Valmiki, Kishkindha Kanda 37 and 39, and a side story",
              intro="The call went out ten days ago. The far tribes have not answered. No bird has come back, either.", goal="Bring the last bands in")
    L.rise(6, 7, 26, 8)
    L.build("gopuram_old", 3, -12, 4, 1.2, 0.75)
    L.build("wall", 2, 11, 3, 1.4, 0.7)
    L.build("arch", 4, 0, 0, 0.2, 1.1)
    L.build("pillar", 5, 9, 3, 0.5, 0.9)
    L.lamp("camp", "The Gathering Ground", 0, 5, 2)
    L.lamp("birds", "The Silent Wood", 3, 6, -4)
    L.lamp("beacon", "Below the Beacon", 5, 6, -4)
    L.d["folk"] += [{"at": L.at(0, -5, 3), "yaw": 60, "look": "runner", "tint": "c0a070"}, {"at": L.at(0, -6, -1), "yaw": 80, "look": "runner", "tint": "a88060"}, {"at": L.at(0, 4, -5), "yaw": 330, "look": "chapala", "tint": "d0b080"}]
    L.talk("count", "chapala", 0, [
        ("chapala", "The red ones from Himavat are here. The black ones from the sunset hills. But nobody from the south ridge, and no bears."),
        ("angada", "Did our birds get there?"),
        ("chapala", "That is the thing. Listen."),
        ("angada", "I hear nothing."),
        ("chapala", "Yes. When did you last hear no birds in a forest?"),
    ], calls="We have a problem, prince.")
    L.ally("chapala")
    L.card("tribes", "An Army of Every Colour", "Valmiki", "Kishkindha Kanda 37 and 39", "Hanuman calls the vanaras from the whole earth: from the Himalaya and the Vindhya, from Mount Kailasa, from the hills where the sun goes down and the shores where it comes up. Valmiki counts them in millions and paints them in colours: gold, white, dark as eye-black, red as the morning.\n\nJambavan comes with his bears, and Tara's father Sushena with his own host.", "council", [0.5, 0.55, 0.7])
    L.fight("snarers", "The Snare Wood", 2, "scout scout archer warrior", "Drive off the bird-catcher's hunters", done=("Lime on the branches, nets between the trees", "They were not hunting to eat."))
    L.trap("snare", 1, 0, 0, turn=0)
    L.trap("pit", 3, -5, -4, open=True)
    L.step("marks", "cages", "The Cages", 3, "Break the cages open", what="cage", by="blow", blows=2, marks=[L.at(3, -4, 2), L.at(3, 3, 5), L.at(3, 5, -2), L.at(3, -2, -5)], guards=L.foes(3, "warrior brute scout archer", 6),
           clear=[L.at(3) + [9.5]], intro="Forty cages, and in every cage a letter that never arrived.", done=("They rise", "A thousand wings at once. The leaves lie flat, and the wind goes round you like a cat."))
    L.step("gift", "wind", "The Wind", 3, "Stand in the wind", area=L.at(3, 0, 4) + [5], gives="vayu", says="You opened my roads. Take a little of the road with you.",
           done=("Vayu's wind", "Lord of breath. In the air it carries you, on the ground it clears your way."))
    L.stand("hanuman", 4, 3, 3)
    L.bark("hanuman", "I know that wind. It used to rock my cradle.")
    L.card("vayuson", "Son of the Wind", "Valmiki", "Kishkindha Kanda 66", "Hanuman's mother was Anjana. The Wind saw her on a mountain top, and Hanuman was born with his father's speed and strength. As a small child he saw the rising sun, thought that it was a fruit, and jumped for it.\n\nHe has forgotten how strong he is. Jambavan will remind him, soon.", "hanuman", [0.5, 0.5, 0.6])
    L.escort("bears", "The Old Bear", 4, 6, "Lead Jambavan and his bears in", "jambavan", hp=260, waves=[(0.3, 5, "warrior archer scout"), (0.7, 6, "brute warrior scout")],
             asks="You will be Vali's boy. You have his ears. Walk ahead, child, my bears are hungry and I am slow.", thanks="I have seen this hill when it was flat. Good place for a fire.", danger="Ha. Visitors.", begin="",
             done=("The bears are here", "Jambavan was old when the oceans were churned. He says so about once an hour."))
    L.step("carry", "beacon_fire", "The Signal Fire", 6, "Carry the flame to the beacon before the wind takes it", items=[L.at(5, 5, 2)], to=[L.at(6, 0, 4) + [0]], what="flame", name="Flame", makes="fire", fades=40.0, pace=0.85, sky={"time": "dusk", "weather": "clear"},
           done=("The beacon burns", "Then one on the next hill. Then one behind it. Then so many that you stop counting."))
    L.stand("jambavan", 6, 3, -2)
    L.talk("answer", "hanuman", 6, [
        ("hanuman", "Every one of those is a village on its way to us."),
        ("angada", "They come for Sugriva."),
        ("hanuman", "They come because somebody opened the cages. That story will be here before they are."),
    ], dx=-3, dz=-2, title="Fires on Every Hill")
    L.ending("Fires on Every Hill", "By morning the valley is full. Nobody has ever seen so many vanaras in one place, or heard so much quarrelling about breakfast.")
    L.temples((2, "terrace_ruin"), (3, "well"), (5, "hill_shrine"), (6, "lamp_tower"), (4, "rock_peak"), (1, "hero_stone"))
    return L


@level
def valley():
    L = Level("c1_15_valley", 15, 1, "The Valley Trial", [(0, 0, 7), (-12, 18, 6), (-2, 36, 7), (14, 48, 7), (8, 68, 8), (-8, 80, 6), (-4, 106, 13)],
              realm="hills", sky=("evening", "clouds"), source="Side story", gift="vayu",
              intro="Smoke stands over the old temple in the valley, and it is laughing.", goal="Go down to the old temple")
    L.build("gopuram_old", 3, 12, 5, -0.9, 0.8)
    L.build("arch", 5, 1, 9, -0.1, 1.3)
    L.build("wall", 2, -10, 3, 0.4, 0.7)
    for q in [(4, -8, 4), (4, 9, -3), (5, -7, 2)]:
        L.build("pillar", *q, 0.5, 0.85)
    L.d["burnt"] = [L.at(4) + [9], L.at(5) + [8]]
    L.d["burning"] = [L.at(4, -9, 9), L.at(5, 9, 0)]
    L.lamp("rim", "The Valley Rim", 0, 5, 2)
    L.lamp("steps", "The Broken Steps", 3, 5, -5)
    L.lamp("smoke", "The Temple Gate", 5, 5, -2)
    L.talk("elders", "elder", 0, [
        ("elder", "Vali would have gone down there laughing."),
        ("angada", "I know."),
        ("elder", "We do not say that you are not brave, prince. We say that you are young, and that he is dead. An army goes south in three days. Who will walk in front?"),
        ("?", [["I will. Watch me.", "elder", "We will. From here. My knees are bad."], ["Ask me when I come back.", "elder", "Hm. That is a better answer than the one I expected."]]),
    ], calls="Son of Vali. The elders would speak with you.", others=[("chapala", -2.5, 2)])
    L.leave("chapala")
    L.hazard("rocks", 1, 10, 1.6, 12, when=["done:t_elders", "!done:slide"])
    L.step("reach", "slide", "The Mud Slide", 2, "Get down past the sliding hill", done=("The hill has moved", "There is no way back up. Good."))
    L.trap("pit", 2, -3, 3, open=False)
    L.trap("rocks", 3, -4, 3, turn=40, peg=L.at(3, -3.5, -2))
    L.trap("snare", 4, 0, -5, turn=20)
    L.trap("fire", 4, 5, 6, to=L.at(4, -4, 7))
    L.fight("steps_f", "The Broken Steps", 3, "warrior archer warrior scout", "Take the broken steps. A gust blows them off", done=("The steps are yours", "Down there somebody is counting his men, and he is not happy."))
    L.fight("court", "The Burned Court", 4, "brute warrior sorcerer archer warrior", "Break the smoke captain's guard", sky={"time": "dusk", "weather": "clouds"}, done=("The last of his guard", "On the broken wall sits a green bird. It tilts its head."))
    L.boss("vikata2", 6, "Bring down Vikata", lamp="smoke", ring=14.6)
    L.card("smokecaptain", "Smoke and Wind", "Side story", "Made up for this game", "Vikata is a common name for rakshasas in the Ramayana; it means huge or ugly. The Smoke Captain is ours.\n\nShape-changing is not. Again and again Valmiki's rakshasas fight unseen, take other forms or fill the air with darkness, and again and again somebody has to find the one thing in all that smoke that can be hit.", "ravana", [0.5, 0.4, 0.7], when=["stage:won"])
    L.ending("The Road South Is Open", "This time there was no laughing. The elders say nothing when he comes back up the hill. They only stand up.")
    L.temples((1, "shrine_carved"), (2, "court_wall_broken"), (3, "narasimha", 1.2), (4, "mandapa_ruin"), (5, "terrace_ruin"))
    return L


@level
def directions():
    L = Level("c1_16_directions", 16, 1, "The Four Directions", [(0, 0, 10), (14, 16, 7), (0, 32, 9), (-18, 44, 7), (-4, 62, 8), (14, 74, 8), (2, 94, 10)],
              realm="garden", sky=("morning", "clear"), source="Valmiki, Kishkindha Kanda 40 to 44",
              intro="Four armies, four roads, one month.", goal="Pick your party")
    L.build("hall", 0, 0, -16, 0.0, 0.9)
    L.build("gopuram", 6, 0, 15, 3.14, 0.85)
    L.build("hut", 1, 10, 0, -1.4, 0.95)
    L.build("hut", 3, -10, 2, 1.5, 0.95)
    L.build("hut", 5, 11, 4, -1.6, 0.95)
    L.build("nandi", 2, -8, 6, 0.8, 0.9)
    L.lamp("court", "The King's Court", 0, 8, 3)
    L.lamp("camp", "The Camp of the Four Armies", 4, 6, -4)
    L.folk(1, "runner:c0a070 runner:a88060 runner:d8b080 chapala:c09868", 6.0)
    L.folk(3, "runner:b07850 runner:d8c8a0 jambavan:a08070", 6.0)
    L.folk(5, "runner:806050 runner:c8a878 chapala:e0c090 runner:a07048", 6.5)
    L.talk("ring", "sugriva", 0, [
        ("sugriva", "East to Vinata. West to Sushena. North to Shatabali. And the south, where Ravana's chariot was seen, to Angada."),
        ("angada", "To me?"),
        ("sugriva", "One month. Search every cave. Whoever comes later than a month will answer to me."),
        ("rama", "Hanuman. Take this ring. My name is on it. If you find her, she will know you by it."),
        ("hanuman", "I take it on my head, lord."),
        ("angada", "..."),
        ("?", [["Say nothing.", "rama", "You were about to speak, Angada?"], ["Why him, and not the leader?", "rama", "Because my heart said so, Angada. It did not say anything against you."]]),
        ("angada", "It is nothing. The south, then. I will choose my own people."),
    ], calls="Crown prince. Take your place.", others=[("rama", -2, 3.2), ("lakshmana", -4, 2.6), ("hanuman", -4.5, 0)], dx=0.6, dz=3.6)
    L.card("ring", "The Ring", "Valmiki", "Kishkindha Kanda 44", "Sugriva describes the whole world to his searchers, land by land. Then he speaks to Hanuman alone, because he trusts him most. Rama sees it, and gives Hanuman a ring with his own name on it, as a sign for Sita.\n\nThe leader of that party was Angada. What he thought at that moment the poem does not say.", "hanuman", [0.45, 0.5, 0.5])
    L.stand("nila", 1, 2, 3)
    L.step("marks", "race", "A Race with Nila", 1, "Beat Nila round the camp", what="garland", secs=34, rival={"name": "Nila", "look": "chapala", "tint": "e8703c"}, begin="Race Nila",
           marks=[L.at(2, 6, -5), L.at(2, 0, 3), L.at(3, 6, 0), L.at(3, 0, 5), L.at(4, -4, 0), L.at(4, 4, 4), L.at(5, -4, -3), L.at(2, 8, 2)],
           intro="Nila is the son of the fire god and has never lost a race. He mentions it.", done=("Nila joins you", "\"Fine. But I was carrying a stone in my shoe.\""))
    L.leave("nila")
    L.talk("jam", "jambavan", 3, [
        ("jambavan", "Sit. A question, for your party's sake. You are thirsty, your men are thirsty, and there is one cup of water. Who drinks?"),
        ("?", [["The youngest.", "jambavan", "Kind. And the scout who finds the next spring falls down on the way."],
               ["The scout who can find more.", "jambavan", "Ha! So somebody has been thinking in there. I am coming with you."],
               ["I do. I lead.", "jambavan", "Your father's answer. He was right about half the time. I had better come along for the other half."]]),
        ("jambavan", "One month is short, child. It was never meant to be long enough. Remember that when it is over."),
    ], title="The Old Bear's Question", calls="Child! Over here, in the shade.")
    L.step("fight", "bout", "A Friendly Bout", 5, "Win a bout with the twins Mainda and Dvivida", guards=[{"kind": "sparrer", "at": L.at(5, -3, 3)}, {"kind": "sparrer", "at": L.at(5, 3, 3)}], clear=[L.at(5) + [9]],
           intro="Sons of the heavenly twins. They finish each other's sentences, and each other's fights.", done=("Mainda and Dvivida join you", "\"Good\", says one. \"Fight\", says the other."))
    L.stand("chapala", 6, 3, 1)
    L.stand("laghu", 6, -3, 1)
    L.step("marks", "packs", "Packs for the Road", 4, "Gather the packs", what="sack", hold=0.5, verb="Shoulder it", marks=[L.at(4, -4, 3), L.at(4, 4, 4), L.at(4, 0, -5), L.at(5, 5, -5)], done=("Everything is ready", "Rope, dried mango, a drum nobody admits to packing."))
    L.talk("go", "chapala", 6, [
        ("chapala", "Everyone is here. Nila, the twins, Gandhamadana, the bear. And Hanuman."),
        ("laghu", "And me!"),
        ("chapala", "And him. I could not stop him."),
        ("angada", "Then we have a month. South."),
    ], title="The South Road", dx=3, dz=1)
    L.ending("Four Roads", "Four armies leave Kishkindha by four roads. The one that goes south sings the loudest, and has the least idea where it is going.", kicker="End of Chapter One")
    L.film("ending",
           ("council", [0.5, 0.55, 0.6], [0.5, 0.45, 0.95], "Valmiki, Kishkindha Kanda 45 to 47", "East, west and north they searched, mountain by mountain, until the month was over. Three armies came home with empty hands. The fourth did not come home."),
           ("hanuman", [0.5, 0.5, 0.5], [0.5, 0.5, 0.9], "Valmiki, Kishkindha Kanda 48", "It had gone south, into the Vindhya hills, and into a forest where nothing grew."))
    L.temples((0, "lion_seated", 1.2), (1, "tower_a"), (2, "mandapa"), (3, "tower_b"), (4, "tank"), (5, "lamp_tower"))
    return L
