"""Chapter 3, The Shore: keeping a camp alive while somebody else is the hero."""
from kit import level, Level, MAHENDRA


@level
def mahendra():
    L = Level("c3_33_mahendra", 33, 3, "Mahendra Hill", [(0, 0, 8), (14, 16, 6), (8, 34, 8), (-12, 46, 7), (-6, 64, 8), (12, 76, 7), (4, 96, 10)],
              realm="hills", sky=("morning", "clear"), source="Valmiki, Sundara Kanda 1, and a side story",
              intro="Hanuman is growing. The hill under him was not built for this.", goal="Get everybody off the hill")
    L.d["country"] = {"hills": 1, "places": [dict(MAHENDRA, at=[150, 230], h=130)]}
    L.rise(6, 9, 30, 8)
    L.build("hut", 2, 11, 2, -1.4, 0.9)
    L.build("pillar", 4, -8, 3, 0.5, 0.85)
    L.build("arch", 5, 0, 0, 0.4, 1.1)
    L.lamp("foot", "The Foot of the Hill", 0, 6, 2)
    L.lamp("hermitage", "The Hermits' Ledge", 2, 6, -4)
    L.lamp("shoulder", "The Shoulder of Mahendra", 4, 6, -4)
    L.talk("shake", "jambavan", 0, [
        ("jambavan", "Do you feel that?"),
        ("angada", "The hill is moving."),
        ("jambavan", "No. The hill is trying to stay where it is. It is Hanuman who is moving. He is as tall as a palm tree already, and he has not finished."),
        ("angada", "There are people up there. Hermits. Deer."),
        ("jambavan", "Then you had better be quick, child."),
    ], calls="Angada! Off the rocks!")
    L.card("mahendra", "The Hill That Groaned", "Valmiki", "Sundara Kanda 1", "Before his great leap Hanuman pressed down on Mount Mahendra with his feet. Water burst from the rock, the trees dropped all their flowers, and snakes came spitting fire out of their holes. The hermits and heavenly singers who lived there fled into the sky.\n\nThe rescue in this level is ours. In Valmiki the hermits are quite able to fly.", "hanuman", [0.5, 0.5, 0.6])
    for i, r, e in [(1, 9, 1.7), (2, 11, 1.8), (4, 11, 1.6), (5, 9, 1.4)]:
        L.hazard("rocks", i, r, e, 12, when=["done:t_shake", "!done:summit"])
    L.folk(2, "runner:e6e0d4 runner:d8d2c8", 4, when=["!done:hermits"], clip="Crouch_Idle")
    L.escort("hermits", "Two Old Men and a Goat", 2, 0, "Lead the hermit down the hill", "elder", hp=150, pace=3.0, waves=[(0.4, 1, "scout warrior scout")],
             intro="They were praying. They thought that it was working.", asks="Is it the end of the world?", thanks="Not the end of the world, then. Good. I had not finished my beans.", danger="Demons too? On the same day?",
             done=("The hermits are safe", "The goat came down by itself, much faster."))
    L.step("marks", "deer", "Frightened Ones", 4, "Free the trapped animals", what="cage", by="blow", blows=1, marks=[L.at(3, -3, 2), L.at(3, 3, 3), L.at(4, -4, 3), L.at(4, 4, 2)], guards=L.foes(3, "warrior scout archer", 5),
           intro="Hunters set cages here. Nobody is coming back for them.", done=("They run", "Down through your legs and over your head, down to the trees."))
    L.escort("child", "One Small Vanara", 5, 3, "Carry the child off the shoulder of the hill", "child", rides=False, hp=130, pace=3.4, waves=[(0.35, 4, "scout scout warrior")],
             asks="I wanted to see him jump.", thanks="Can I see from here? I can see from here!", danger="They are ugly!", done=("Nobody else is up there", "Except one."))
    L.step("reach", "summit", "A Last Look", 6, "Run to the summit", done=("He fills the sky", "His tail is up like a banner. He looks down at you, from very high, and winks."))
    L.stand("hanuman", 6, 0, 5, size=2.6)
    L.talk("bye", "hanuman", 6, [
        ("hanuman", "Is everybody down?"),
        ("angada", "Everybody. And one goat."),
        ("hanuman", "Good. I did not like to ask while I was doing this. How is the hill?"),
        ("angada", "Angry. Hanuman, what if you do not find her?"),
        ("hanuman", "Then I will bring back the island, and we will look through it together."),
        ("hanuman", "Keep them alive, prince. That is the harder half."),
    ], place=False, title="Hanuman", calls="Angada. Up here. No, further up.")
    L.leave("hanuman")
    L.ending("The Beach Is Very Quiet", "The trees on the hill lean after him and are pulled into the sea.")
    L.film("ending",
           ("hanuman", [0.5, 0.5, 0.5], [0.55, 0.4, 0.95], "Valmiki, Sundara Kanda 1", "He leapt. Flowers and whole trees flew after him, like friends seeing somebody off a little of the way, and then dropped one by one into the sea."),
           ("search", [0.35, 0.45, 0.6], [0.5, 0.45, 0.9], "Valmiki, Sundara Kanda 1", "A mountain rose from the water to let him rest. He touched it with his hand, politely, and flew on. A mother of serpents opened her mouth to swallow him. He flew in at the mouth, made himself as small as a thumb, and flew out again."))
    L.temples((2, "rock_peak"), (4, "hill_shrine"), (6, "mandapa_ruin"), (3, "well"))
    return L


@level
def camp():
    L = Level("c3_34_camp", 34, 3, "Shore Camp", [(0, 0, 9), (16, 14, 7), (6, 34, 8), (-12, 46, 7), (10, 60, 8), (-4, 80, 9)],
              realm="shore", sky=("day", "clear"), source="Side story", intro="No food. No water. No news. Everybody is looking at Angada, and there is nothing to hit.", goal="Build a camp that lasts")
    L.build("hut", 0, 11, 6, -1.8, 0.9)
    L.build("hut", 0, -11, 5, 1.6, 0.9)
    L.build("pillar", 3, -8, 3, 0.5, 0.85)
    L.build("elephant_stone", 4, 9, 4, -2.2, 0.9)
    L.lamp("camp", "Shore Camp", 0, 6, 1)
    L.lamp("spring", "The Choked Spring", 4, 6, -4)
    L.folk(0, "runner:c0a070 chapala:e8703c runner:f0d890 runner:d8b080 runner", 6.6, turn=230, arc=230)
    L.talk("wait", "jambavan", 0, [
        ("angada", "What do we do now?"),
        ("jambavan", "Wait."),
        ("angada", "And after that?"),
        ("jambavan", "Wait some more. Your father told you something about that, I think."),
        ("angada", "Act as the place and the time ask. Bear what is pleasant and what is not."),
        ("jambavan", "And what does this place ask for?"),
        ("angada", "Water. Walls. Something to eat. ...Laghu! Bring everybody who can carry!"),
    ], calls="Sit down, child. You are wearing a ditch in the beach.")
    L.leave("jambavan")
    L.card("waiting", "Vali's Last Advice", "Valmiki", "Kishkindha Kanda 22", "Dying, Vali told his son: know the place and the time now, bear what is pleasant and what is not, meet joy and sorrow as they come, and obey Sugriva. Do not love anybody too much, he said, and do not love anybody too little. Both are faults.\n\nWhile Hanuman was in Lanka the others waited on the northern shore. Valmiki says nothing about how they lived there.", "angada", [0.5, 0.45, 0.6])
    L.step("carry", "wood", "Shelters", 1, "Bring driftwood to the camp", items=[L.at(1, -3, 2), L.at(1, 3, 3), L.at(2, -3, 0), L.at(2, 3, 3)], to=[L.at(0, 0, 5) + [0]], what="timber", name="Driftwood", pace=0.75, makes="pyre",
           each=[["laghu", "That is not a shelter. That is a heap."], ["nila", "Give it to me. I will light it later."]], done=("A watch fire", "It will be seen a long way off. That is a comfort, and also a problem."))
    L.step("carry", "thorn_wall", "A Wall of Thorns", 2, "Bring thorn bundles to the edge of the camp", items=[L.at(2, 4, 4), L.at(2, -4, 4), L.at(3, 0, 3)], to=[L.at(1, -3, 0) + [0], L.at(1, 0, 3) + [0], L.at(1, 3, 1) + [0]], what="thorns", name="Thorn bundle", pace=0.8,
           done=("A wall", "Laghu tests it, and has to be pulled out."))
    L.fight("test1", "They Have Seen the Smoke", 1, "warrior scout archer warrior", "Drive the raiders off the wall", done=("Only a taste", "They wanted to know how many you are. Now they know how good you are."))
    L.step("marks", "stones", "The Spring Under the Rocks", 4, "Clear the stones off the spring", what="stone", by="blow", blows=2, marks=[L.at(4, -2, 3), L.at(4, 2, 3), L.at(4, 0, 0), L.at(4, 3, -1)], intro="Somebody once built a rim round this. It is wet underneath.",
           done=("A trickle", "It is sweet. On a beach, with the salt sea ten steps away, it is sweet."))
    L.step("gift", "varuna", "The Lord of Waters", 4, "Pray at the spring", area=L.at(4, 0, 5) + [5], gives="varuna", says="You dug with your hands and drank last. Your mother's grandfather is pleased with you.",
           done=("Varuna's water", "Varuna is the father of Sushena, and Sushena is the father of Tara. This is family too."))
    L.card("varuna", "A God in the Family", "Valmiki", "Bala Kanda 17", "The gods sent sons among the vanaras. Varuna, lord of waters, was the father of Sushena, the healer. Sushena's daughter was Tara, Angada's mother.\n\nSo Angada has Indra for a grandfather on one side and Varuna for a great-grandfather on the other.", "council", [0.4, 0.5, 0.5])
    L.step("carry", "jars", "Water for Everybody", 5, "Carry water to the camp", items=[L.at(4, -3, 5), L.at(4, 3, 5), L.at(4, 0, 6.5)], to=[L.at(0, 0, 4) + [0]], what="jar", name="Water jar", pace=0.7, done=("Everybody drinks", "Angada last. He did not plan it. He only noticed it afterwards."))
    L.step("defend", "night", "The First Night", 0, "Hold the camp", at=L.at(0, 0, 2), what="lamp", name="The camp fire", hp=340, every=22, begin="Light the camp fire", sky={"time": "dusk", "weather": "clear"},
           waves=[L.wave(0, "warrior scout scout archer", 8.5, 20), L.wave(0, "brute warrior archer scout", 8.5, 70), L.wave(0, "warrior warrior sorcerer brute archer", 8.5, 0)], lost="The fire is trampled. Light it again", done=("Morning", "Nobody was lost. Jambavan opens one eye. \"You see?\" he says. \"Waiting.\""))
    L.ending("He Learned to Wait", "He turns out to be good at it, as long as he is allowed to build something at the same time.")
    L.film("ending", ("hanuman", [0.4, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki, Sundara Kanda 1 and 2", "Far out, something in the sea caught Hanuman by his shadow, and could not hold him. By evening he stood on the far shore, as small as a cat, and looked at Lanka. All of it was gold. All of it was guarded."))
    L.temples((0, "steps"), (2, "relief_wall"), (3, "lamp_tower"), (5, "shrine_carved"))
    return L


@level
def boats():
    L = Level("c3_37_boats", 37, 3, "Rakshasa Boats", [(0, 0, 6), (-12, 14, 6), (0, 30, 8), (-14, 44, 8), (2, 58, 7), (-12, 74, 9)],
              realm="shore", sky=("night", "clear"), source="Side story", gift="varuna", intro="Boats without lights. Somebody is counting us.", goal="Find out who is landing")
    for q in [(2, 8, 3), (3, 8, -4), (5, 9, 3)]:
        L.build("pillar", *q, 0.4, 0.8)
    L.d["hides"] += [L.at(1, 4, 3) + [1.7], L.at(2, 5, -4) + [1.7], L.at(2, -5, 4) + [1.7], L.at(3, 5, 5) + [1.8], L.at(3, -5, -4) + [1.6], L.at(2, 0, 7) + [1.6], L.at(4, 4, -4) + [1.7]]
    L.lamp("dune", "Behind the Dune", 0, 4, 2)
    L.lamp("wreck", "The Old Wreck", 4, 5, -3)
    L.talk("count", "chapala", 0, [
        ("chapala", "Nine boats. Oars wrapped in cloth. And listen: the ones who row are weeping."),
        ("angada", "Rakshasas do not weep."),
        ("chapala", "No. Those are fishermen, chained to the benches."),
        ("angada", "Then quietly, until they are free. After that, not quietly."),
    ], calls="Down. Get down. Look at the water.")
    L.step("marks", "tracks", "Marks in the Sand", 1, "Look at what they have landed", what="chest", marks=[L.at(1, -3, 2), L.at(1, 3, 3)], hold=1.0, verb="Open it", done=("Lists", "How many vanaras. How many bears. How afraid they are, from one to ten. Somebody has written: four."))
    L.step("sneak", "oars", "The Men at the Oars", 2, "Free the fishermen", area=L.at(3, 0, -4) + [16], captive="fisherman", drum=L.at(3, 4, 4), weakens_boss=False,
           guards=[{"name": "watch", "kind": "warrior", "beat": [L.at(2, -4, 2), L.at(2, 4, 3)]}, {"name": "scout", "kind": "scout", "beat": [L.at(3, -5, -5), L.at(3, 5, -2), L.at(3, 0, 5)]}, {"name": "bow", "kind": "archer", "at": L.at(3, 6, 2), "looks": [200, 120]}, {"name": "drummer", "kind": "warrior", "at": L.at(3, 3, 1), "looks": [180, 260]}],
           captives=[{"at": L.at(2, -5, 0), "yaw": 90, "says": "Bless you. My brother is by the wreck.", "tint": "c8a888", "who": "Fisherman"}, {"at": L.at(3, -4, 2), "yaw": 60, "says": "They made us row for three days.", "tint": "b89878", "who": "Fisherman"}, {"at": L.at(3, 1, 6), "yaw": 190, "says": "Quick, the drum!", "tint": "d8b898", "who": "Fisherman"}],
           reinforce=[["scout"] + L.at(4, 0, 2), ["warrior"] + L.at(4, 3, 0)], done=("Three free men", "They do not run home. They ask what they can carry."))
    L.step("marks", "freeze", "Close the Bay", 4, "Freeze the boats in with Varuna's water", what="wreck", by="varuna", marks=[L.at(4, -4, 2), L.at(4, 2, 4), L.at(5, 3, -4), L.at(5, -4, -3)], guards=L.foes(4, "warrior scout archer", 6), done=("White, and still", "Nine boats stand in the bay like toys on a table."))
    L.fight("captain", "Nobody Leaves", 5, "warrior warrior brute archer scout", "Beat the landing party on the ice", done=("One is left", "He is sitting on the side of the last boat, with his hands on his knees."))
    L.stand("shuka", 5, 0, 5)
    L.talk("ice", "shuka", 5, [
        ("shuka", "You froze the sea. I have to say, I did not have a number for that."),
        ("angada", "Call your guards."),
        ("shuka", "I could."),
        ("angada", "Why don't you?"),
        ("shuka", "One of those fishermen sang while he rowed. My wife used to sing that. He was not supposed to know it."),
        ("shuka", "Four out of ten, I wrote. I shall have to correct it."),
    ], place=False, title="On the Ice", calls="Good evening, prince.")
    L.leave("shuka")
    L.ending("He Hesitated", "He could have called. He looked at the freed men instead, and was a bird, and was gone.")
    L.film("ending",
           ("hanuman", [0.55, 0.5, 0.45], [0.5, 0.45, 0.9], "Valmiki, Sundara Kanda 15 to 38", "That night, in Ravana's garden, Hanuman sat in an ashoka tree and saw her. She was thin and proud, and afraid of nothing except hope. He spoke Rama's name, very softly, so as not to frighten her."),
           ("ravana", [0.5, 0.4, 0.5], [0.5, 0.45, 0.9], "Valmiki, Sundara Kanda 36 to 40", "He gave her Rama's ring. She gave him the jewel from her hair. \"Two months,\" she said. \"He has given me two months. Tell them that.\""))
    L.temples((2, "relief_wall"), (3, "tower_c"), (5, "lamp_tower"))
    return L


@level
def seizer():
    L = Level("c3_39_seizer", 39, 3, "The Shadow Seizer", [(0, 0, 8), (-10, 16, 6), (4, 34, 8), (-8, 50, 7), (0, 76, 13)],
              realm="shore", sky=("evening", "clear"), source="Side story, after Valmiki, Sundara Kanda 1", gift="varuna",
              intro="The evening watch has stopped moving. Not one of them has fallen. They stand there as if nailed to the sand.", goal="Find what holds them")
    L.lamp("watch", "The Evening Watch", 0, 5, 2)
    L.lamp("tide", "The Tide Line", 3, 5, -3)
    L.folk(1, "runner:c0a070 runner", 3.4, clip="Idle_Hurt", when=["!done:shade"])
    L.folk(2, "runner:d8b080 chapala:e8703c runner", 4.4, clip="Idle_Hurt", when=["!done:shade2"])
    L.d["palms"] += [L.at(4, -7, 5), L.at(4, 7, 6), L.at(4, 6, -7), L.at(4, -7, -6), L.at(1, 4, 3), L.at(2, 5, 4), L.at(3, -4, 3)]
    L.talk("shadow", "laghu", 0, [
        ("laghu", "Prince, Gavaksha will not answer me. His eyes move. Nothing else moves."),
        ("angada", "Look at his shadow."),
        ("laghu", "It... it goes into the sea."),
        ("jambavan", "Hanuman flies over that water tonight. If one of them is here, her sister is out there."),
    ], calls="Prince! Something is wrong with the watch!", others=[("jambavan", -2.2, 2)])
    L.leave("jambavan", "laghu")
    L.card("simhika", "She Who Catches Shadows", "Valmiki", "Sundara Kanda 1", "Halfway across the sea Hanuman feels himself held, like a ship in a contrary wind. Simhika, a rakshasi in the water, has seized him by his shadow. He remembers that Sugriva once warned him of such a creature, lets himself fall into her mouth, and breaks out again.\n\nChhayagrahi, \"shadow seizer\", is what such beings are called. The one on this beach is ours.", "hanuman", [0.6, 0.6, 0.5])
    L.step("marks", "shade", "Cut the Shadows Loose", 1, "Strike the threads of shadow", what="black_banner", by="blow", blows=1, marks=[L.at(1, -2, 1), L.at(1, 2, 0)], guards=L.foes(1, "scout ghoul", 5), done=("They fall down and breathe", "\"I could hear you,\" one says. \"All the time I could hear you.\""))
    L.step("marks", "shade2", "Three More", 2, "Free the rest of the watch", what="black_banner", by="blow", blows=1, marks=[L.at(2, -3, 1), L.at(2, 3, 1), L.at(2, 0, 3)], guards=L.foes(2, "ghoul ghoul warrior archer", 6), done=("Follow the threads", "They all run to the same place, where the water is darker."))
    L.step("marks", "pools", "Her Pools", 3, "Freeze her pools with Varuna's water", what="water", by="varuna", marks=[L.at(3, -3, 2), L.at(3, 3, 2), L.at(3, 0, -2)], guards=L.foes(3, "ghoul ghoul sorcerer", 6), done=("She has noticed", "The tide goes out all at once, as if somebody had breathed in."))
    L.boss("seizer", 4, "Bring down the Shadow Seizer", lamp="tide", ring=14.5, burnt=0)
    L.ending("The Shadows Run Home", "They run back over the sand to their owners like dogs that have been called. That night the spring goes quiet, and the gift with it.")
    L.film("ending",
           ("ravana", [0.55, 0.5, 0.45], [0.5, 0.45, 0.9], "Valmiki, Sundara Kanda 48 to 54", "They caught Hanuman at last, because he let them, and tied burning cloth to his tail, because they were fools. That night the watchers on the shore saw the southern sky turn orange."),
           ("hanuman", [0.4, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki, Sundara Kanda 57 to 60", "He came back in the morning with a roar that they heard before they saw him. \"Seen,\" he said, \"is Sita.\" Angada wanted to go and fetch her that very hour. Jambavan said no: the finding was theirs, but the rescue was Rama's. This time it was easier to give way."))
    L.temples((0, "temple_red"), (2, "tower_a"), (3, "relief_wall"))
    return L


@level
def feast():
    L = Level("c3_44_feast", 44, 3, "Madhuvana: The Feast", [(0, 0, 9), (14, 14, 7), (4, 32, 9), (-14, 42, 8), (-6, 60, 8), (12, 70, 8)],
              realm="garden", sky=("morning", "clear"), source="Valmiki, Sundara Kanda 61 and 62",
              intro="The king's own honey grove. Nobody may enter it. They have been hungry for a year, they have found Sita, and they all look at Angada.", goal="Give your people their feast")
    L.build("hall", 0, 0, -16, 0.0, 0.7)
    L.build("hut", 3, -11, 4, 1.4, 1.0)
    L.lamp("gate", "The Gate of Madhuvana", 0, 6, 2)
    L.lamp("hives", "Under the Hives", 3, 6, -4)
    L.folk(0, "runner:c0a070 chapala:e8703c runner:f0d890 runner:d8b080 runner chapala", 6.4, turn=30, arc=300, clip="Dance", when=["said:yes"])
    L.folk(2, "runner:f0d890 chapala runner:b8a0c8 runner:e8c050", 6.6, turn=60, arc=260, clip="Dance", when=["said:yes"])
    L.talk("yes", "hanuman", 0, [
        ("hanuman", "It is forbidden, of course."),
        ("laghu", "Very forbidden."),
        ("hanuman", "Only the crown prince could allow it."),
        ("angada", "..."),
        ("laghu", "He is thinking. Oh, please let him be thinking."),
        ("angada", "You came with me to the end of the world. You sat down beside me to die. Drink the honey. All of it."),
    ], calls="Prince. A small question of law.", others=[("laghu", -2, 2)])
    L.leave("laghu", "hanuman")
    L.card("madhuvana", "The Honey Grove", "Valmiki", "Sundara Kanda 61 to 63", "On the way home the searchers come to Madhuvana, Sugriva's own honey grove, guarded by his uncle Dadhimukha. They ask Angada, and he gives them leave. They drink, sing, laugh, wrestle, fall asleep and break down the trees, and when Dadhimukha tries to stop them it goes badly for him.\n\nHe flies to Sugriva to complain. Sugriva is delighted: they would never have dared, he says, if they had not found Sita.", "grove", [0.5, 0.5, 0.7])
    L.step("marks", "jars", "Fill Every Jar", 1, "Gather honey in the grove", what="honey", marks=[L.at(1, -3, 2), L.at(1, 3, 3), L.at(2, -5, 2), L.at(2, 4, 5), L.at(2, 0, -4), L.at(3, 4, 0)], hold=0.6, verb="Fill the jar", done=("Six jars", "And one that you drank on the way. Nobody saw."))
    L.step("carry", "share", "One for Everybody", 2, "Bring honey to your friends", items=[L.at(1, 0, 4), L.at(3, 3, 3), L.at(3, -3, 4)], to=[L.at(2, 0, 2) + [0]], what="honey", name="A jar of honey", pace=0.85,
           each=[["nila", "To Hanuman!"], ["laghu", "To the goat!"], ["jambavan", "To me. Nobody ever says to me."]], done=("They sing", "Jambavan knows forty verses. Each one is ruder than the last."))
    L.escort("sleepy", "A Sleepy Friend", 2, 4, "Take Laghu to a safe branch", "laghu", hp=200, pace=2.2, intro="Laghu is explaining something important to a tree.", asks="Prince, prince. You are the best prince. Did I tell you? The tree says so too.", thanks="This branch is a very good branch. Good night, branch.", done=("He is asleep before he lies down", "The string with the knots is still in his hand. There is no knot for today."))
    L.step("stand", "wrestle", "A Friendly Bout", 4, "Let them try to move you", tries=4, quick=0.9, who=[["Mainda", "runner", "Now, prince! Fair and square!"], ["Dvivida", "runner", "Let me, brother. You are doing it wrong."], ["Nila", "chapala", "I was never beaten by anybody who had honey on his chin!"]], begin="Plant your foot", done=("Nobody moves you", "It turns out to be a useful thing to know."))
    L.stand("dadhimukha", 5, 0, 4)
    L.talk("uncle", "dadhimukha", 5, [
        ("dadhimukha", "My trees! My beautiful trees! Forty years I have kept these bees!"),
        ("angada", "Great-uncle, sit down. Have you ever tasted it?"),
        ("dadhimukha", "Tasted it? It is the king's!"),
        ("angada", "I am the king's son. Both kings'. Here."),
        ("dadhimukha", "...It is rather good."),
        ("dadhimukha", "I shall complain to Sugriva! In a moment."),
    ], place=False, title="The Keeper of the Grove", calls="Who is that? WHO is that in my tree?")
    L.ending("Every Jar", "Sugriva hears the complaint and laughs aloud for joy. They would never have dared, he says, if they had failed.", kicker="End of Chapter Three")
    L.film("ending",
           ("kishkindha", [0.5, 0.4, 0.5], [0.5, 0.45, 0.9], "Side story", "That evening Angada slipped away to the river, where he had once lit a fire for his father. Somebody tall was standing in the mist, with a golden garland. Have you eaten, he asked. Are you well. Are you angry with me?"),
           ("angada", [0.5, 0.4, 0.45], [0.5, 0.5, 0.8], "Side story", "Then he held out his hand, the way he used to. \"Move me,\" he said. And Angada took hold of his father's arm, and turned, and threw him. Vali laughed all the way down. It was the grip that he had always meant to teach him."),
           ("council", [0.5, 0.45, 0.5], [0.5, 0.45, 0.9], "Valmiki, Sundara Kanda 65 and 66", "And Hanuman put the jewel from Sita's hair into Rama's hand. Rama held it for a long time. \"When I look at this,\" he said, \"I see her.\""))
    L.temples((0, "mandapa"), (2, "tank"), (3, "well"), (4, "tower_c"), (5, "lamp_tower"))
    return L
