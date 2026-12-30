"""Chapter 3, The Shore: keeping a camp alive while somebody else is the hero."""
from kit import level, Level, MAHENDRA
import moments


@level
def mahendra():
    L = Level("c3_33_mahendra", 33, 3, "Hanuman's Leap", [(0, 0, 8), (14, 16, 6), (8, 34, 8), (-12, 46, 7), (-6, 64, 8), (8, 76, 7), (-6, 96, 9)],
              realm="cliffs", sky=("morning", "clear"), source="Valmiki's Ramayana, Sundara Kanda 1, and a side story",
              intro="Hanuman is gathering his strength to leap. The mountain is breaking beneath his feet.", goal="Clear the mountain before Hanuman leaps")
    L.d["country"] = {"hills": 1, "places": [dict(MAHENDRA, at=[150, 230], h=130)]}
    L.rise(6, 9, 30, 8)
    L.coast(-23)  # the summit is bare rock, and falls straight into the sea
    L.stacks((-13.5, 97.5, 6.0, 13.6), (-19, 104, 4.2, 9.5), (-19.5, 91, 4.4, 8.5), (-24, 98, 3.4, 4.0), (-31, 88, 2.6, 1.6), (-34, 107, 3.2, 3.0), (-46, 95, 3.0, 5.0), (-27, 74, 2.6, 2.0), (-30, 56, 3.0, 3.4), (-26, 38, 2.4, 1.4))
    L.build("hut", 2, 11, 2, -1.4, 0.9)
    L.build("pillar_carved", 4, -8, 3, 0.5, 0.85)
    L.build("arch", 5, 0, 0, 0.4, 1.1)
    L.lamp("foot", "The Foot of the Hill", 0, 6, 2)
    L.lamp("hermitage", "The Hermits' Ledge", 2, 6, -4)
    L.lamp("shoulder", "The Shoulder of Mahendra", 4, 6, -4)
    L.talk("shake", "jambavan", 0, [
        ("jambavan", "Do you feel it, child?"),
        ("angada", "The mountain is shaking."),
        ("jambavan", "It cannot bear him. The strength that he forgot has come back to him all at once. When he leaps, the peak will fall."),
        ("angada", "There are hermits up there, and children, and the deer."),
        ("jambavan", "Then he must not leap until they are safe. Go, prince. That is your part."),
    ], calls="Angada! Away from the rocks!")
    L.card("mahendra", "The Mountain That Groaned", "Valmiki's Ramayana", "Sundara Kanda 1", "Before his great leap Hanuman pressed down on Mount Mahendra with his feet. Water burst from the rock, the trees dropped all their flowers, and snakes came spitting fire out of their holes. The hermits and heavenly singers who lived there fled into the sky.\n\nThe rescue in this level is ours. In Valmiki's Ramayana the hermits are quite able to fly.", "hanuman", [0.5, 0.5, 0.6])
    for i, r, e in [(1, 9, 1.7), (2, 11, 1.8), (4, 11, 1.6), (5, 9, 1.4)]:
        L.hazard("rocks", i, r, e, 12, when=["done:t_shake", "!done:summit"])
    L.folk(2, "runner:e6e0d4 runner:d8d2c8", 4, when=["!done:hermits"], clip="Crouch_Idle")
    L.escort("hermits", "The Hermits", 2, 0, "Guide the hermit down the mountain", "hermit", hp=150, pace=3.0, waves=[(0.4, 1, "scout warrior scout")],
             intro="The hermits have prayed on this mountain all their lives. They will not leave it without help.", asks="Is this the end of the age, my son?", thanks="Then it is not the end. It is the servant of Rama. Tell him that our prayers go with him.", danger="Rakshasas! They would stop the messenger!",
             done=("The hermits are safe", "At the foot of the mountain they sit down again, and take up their prayer for Hanuman."))
    L.step("marks", "deer", "Those Who Cannot Flee", 4, "Free the caged deer", what="pen", inside=["chital", 1], by="blow", blows=1, marks=[L.at(3, -3, 2), L.at(3, 3, 3), L.at(4, -4, 3), L.at(4, 4, 2)], guards=L.foes(3, "warrior scout archer", 5),
           intro="Hunters left their cages on this mountain, and fled.", done=("They run free", "They stream down past you, into the shelter of the trees."))
    L.escort("child", "The Child on the Mountain", 5, 3, "Take the child down the mountain", "child", rides=False, hp=130, pace=3.4, waves=[(0.35, 4, "scout scout warrior")],
             asks="I climbed up to see him. He is going to save the queen.", thanks="I saw him! He was praying, and the whole mountain shook!", danger="Rakshasas! Hold me tight, prince!", done=("The mountain is empty", "Only one still stands upon it."))
    L.step("reach", "summit", "A Last Look", 6, "Return to Hanuman on the summit", done=("The last upon the mountain", "He is looking south. He turns, and bends his head to you, as one does to a king."))
    L.stand("hanuman", 6, 0, 5)
    L.talk("bye", "hanuman", 6, [
        ("hanuman", "Is everyone safe, my prince?"),
        ("angada", "All of them. No one is left on the mountain but you."),
        ("hanuman", "Then I can go. I would not have it said that one life was lost for the sake of my leap."),
        ("angada", "And what is left for us to do?"),
        ("hanuman", "The harder part, my prince. Keep them alive. I only have to cross the sea. You have to keep hope on this shore."),
    ], place=False, title="Hanuman", calls="Angada. Come up to me.")
    L.leave("hanuman")
    L.ending("He Has Gone", "They look south until there is nothing left to see. Then, one after another, they turn to Angada.")
    L.film("ending",
           ("search", [0.35, 0.45, 0.6], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Sundara Kanda 1", "Mainaka, the golden mountain, rose from the waves so that he might rest. He touched it with his hand, and flew on. \"There is no rest for me,\" he said, \"until Rama's work is done.\""))
    L.temples((2, "rock_peak"), (4, "hill_shrine"), (6, "mandapa_ruin"), (3, "well"))
    moments.leap(lambda cast, shots, **k: L.epilogue(6, cast, shots, turn=-90, dx=-8.6, dz=1.5, **k))
    return L


@level
def camp():
    L = Level("c3_34_camp", 34, 3, "Waiting for Hanuman", [(-6, 0, 9), (10, 14, 7), (0, 34, 8), (-9, 46, 7), (6, 60, 8), (-7, 80, 9)],
              realm="shore", sky=("day", "clear"), source="Side story", intro="No food, no water and no news. All of them look to Angada, and he can fight none of it.", goal="Build a camp on the shore")
    L.coast(-15.5)  # the sea is in sight from the camp
    L.stacks((-23, 14, 2.4, 1.6), (-29, -6, 3.0, 3.2), (-27, 52, 2.4, 1.2), (-33, 76, 3.2, 4.0))
    L.build("hut", 0, 11, 6, -1.8, 0.9)
    L.build("hut", 0, -3, 12, 2.6, 0.9)
    L.build("pillar_carved", 3, -8, 3, 0.5, 0.85)
    L.build("elephant_stone", 4, 9, 4, -2.2, 0.9)
    L.lamp("camp", "Shore Camp", 0, 6, 1)
    L.lamp("spring", "The Choked Spring", 4, 6, -4)
    L.folk(0, "runner:c0a070 chapala:e8703c runner:f0d890 runner:d8b080 runner", 6.6, turn=230, arc=230)
    L.talk("wait", "jambavan", 0, [
        ("angada", "What must I do now, Jambavan?"),
        ("jambavan", "The hardest work of kings. You must wait."),
        ("angada", "I would rather face an army."),
        ("jambavan", "So would they all. What did your father tell you, at the end?"),
        ("angada", "Know the time and the place, and do what they ask. Bear what is dear and what is bitter."),
        ("jambavan", "And what does this place ask of you?"),
        ("angada", "Water. Walls. Fire, so that he can find us in the dark. Rise, all of you! We build!"),
    ], calls="Sit down, child. You cannot walk to Lanka on this sand.")
    L.leave("jambavan")
    L.card("waiting", "Vali's Last Advice", "Valmiki's Ramayana", "Kishkindha Kanda 22", "Dying, Vali told his son: know the place and the time now, bear what is pleasant and what is not, meet joy and sorrow as they come, and obey Sugriva. Do not love anybody too much, he said, and do not love anybody too little. Both are faults.\n\nWhile Hanuman was in Lanka the others waited on the northern shore. Valmiki says nothing about how they lived there.", "angada", [0.5, 0.45, 0.6])
    L.step("carry", "wood", "Shelters", 1, "Bring driftwood to the camp", items=[L.at(1, -3, 2), L.at(1, 3, 3)], to=[L.at(0, 0, 5) + [0]], what="timber", name="Driftwood", pace=0.75, makes="pyre",
           each=[["laghu", "Let me help, my prince. I can carry as much as Nila."], ["nila", "Give it to me. It will burn tonight."]], done=("A watch fire", "It can be seen far out to sea, by friend and by enemy."))
    L.step("carry", "thorn_wall", "A Wall of Thorns", 2, "Carry thorn bundles to the camp's edge", items=[L.at(2, 4, -4), L.at(2, -4, -3)], to=[L.at(1, -2.5, 1) + [0], L.at(1, 2, 2) + [0]], what="thorns", name="Thorn bundle", pace=0.8,
           done=("The wall stands", "Let them come through that in the dark."))
    L.fight("test1", "They Have Seen the Smoke", 1, "warrior scout archer warrior", "Defeat the raiders at the wall", done=("That was only the first of them", "They came to learn your strength, and will carry the news to Lanka."))
    L.step("marks", "stones", "The Buried Spring", 4, "Clear the stones from the spring", what="stone", by="blow", blows=2, marks=[L.at(4, -2, 3), L.at(4, 2, 3), L.at(4, 0, 0), L.at(4, 3, -1)], stays_as=["-", "-", "spring", "-"], intro="Hands long ago set a rim of stones here. Beneath them the sand is wet.",
           done=("A spring", "The salt sea is ten steps away, and the water is sweet."))
    L.step("gift", "varuna", "The Lord of Waters", 4, "Pray at the spring", area=L.at(4, 0, 5) + [5], gives="varuna", says="You dug with your own hands, and gave to everyone before you drank. So a king does. I am Varuna. The waters know you now.",
           done=("Varuna's water", "Varuna, lord of the waters, was the father of Sushena. Sushena was the father of Tara."))
    L.card("varuna", "Tara's Grandfather", "Valmiki's Ramayana", "Bala Kanda 17", "The gods sent sons among the vanaras. Varuna, lord of waters, was the father of Sushena, the healer. Sushena's daughter was Tara, Angada's mother.\n\nSo Angada has Indra for a grandfather on one side and Varuna for a great-grandfather on the other.", "council", [0.4, 0.5, 0.5])
    L.step("carry", "jars", "Water for the Host", 5, "Carry water to the camp", items=[L.at(4, -3, 5)], to=[L.at(0, 0, 4) + [0]], what="jar", name="Water jar", pace=0.7, sky={"time": "night", "weather": "clear"}, done=("Everyone has drunk", "Angada drinks last. A leader drinks last. Jambavan sees it, and is silent."))
    L.step("defend", "night", "The First Night", 0, "Protect the camp fire until dawn", at=L.at(0, 0, 2), what="campfire", name="The camp fire", hp=340, every=22, begin="Light the camp fire", sky={"time": "sunrise", "weather": "clear"},
           waves=[L.wave(0, "warrior scout scout archer", 8.5, 20), L.wave(0, "brute warrior archer scout", 8.5, 70), L.wave(0, "warrior warrior sorcerer brute archer", 8.5, 0)], lost="They have trampled the fire. Light it again", intro="The raiders will come back in the dark. And if the fire goes out, Hanuman cannot find the shore.", done=("Morning", "The sun rises, and no one is lost. Jambavan bows his white head to the prince."))
    L.ending("The Fire on the Shore", "Every night they kept it burning, so that one who was far away could find them in the dark.")
    L.film("ending", ("hanuman", [0.4, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Sundara Kanda 1 and 2", "Far out, a demon seized Hanuman by his shadow, and he killed her and flew on. At evening he stood on the farther shore, and saw Lanka upon its mountain, golden, vast, and guarded on every side."))
    L.temples((0, "steps"), (2, "relief_wall"), (3, "lamp_tower"), (5, "shrine_carved"))
    return L


@level
def boats():
    L = Level("c3_37_boats", 37, 3, "Boats Without Lamps", [(0, 0, 6), (-12, 14, 6), (0, 30, 8), (-13, 44, 8), (-4, 59, 7), (-13, 75, 9)],
              realm="shore", sky=("night", "clear"), source="Side story", gift="varuna", intro="Boats without lamps are coming in from the sea. Ravana knows that you are here.", goal="Find out who has landed")
    for q in [(2, 8, 3), (3, 8, -4), (5, 9, 3)]:
        L.build("pillar_carved", *q, 0.4, 0.8)
    L.coast(-22.5)
    L.stacks((-31, 30, 2.6, 1.8), (-34, 66, 3.0, 3.0), (-30, 90, 2.4, 1.0))
    L.d["hides"] += [L.at(1, 4, 3) + [1.7], L.at(2, 5, -4) + [1.7], L.at(2, -5, 4) + [1.7], L.at(3, 5, 5) + [1.8], L.at(3, -5, -4) + [1.6], L.at(2, 0, 7) + [1.6], L.at(4, 4, -4) + [1.7]]
    L.lamp("dune", "Behind the Dune", 0, 4, 2)
    L.lamp("wreck", "The Old Wreck", 4, 5, -3)
    L.talk("count", "chapala", 0, [
        ("chapala", "Nine boats, with cloth round their oars. My prince, listen. The rowers are weeping."),
        ("angada", "Rakshasas do not weep."),
        ("chapala", "They are fishermen of this coast. They are chained to the benches."),
        ("angada", "Then not a sound until the last of them is free. After that, let Lanka hear us."),
    ], calls="Down, my prince. Look at the water.")
    L.step("marks", "tracks", "Marks in the Sand", 1, "Search the enemy's cargo", what="chest", marks=[L.at(1, -3, 2), L.at(1, 3, 3)], hold=1.0, verb="Open it", intro="They have carried chests up the sand. What would Lanka bring to a shore where no one lives?", done=("Lists", "The number of the vanaras. The number of the bears. The name of every leader. Someone has counted you, night after night, in a careful hand."))
    L.step("sneak", "oars", "The Men at the Oars", 2, "Free the fishermen", area=L.at(3, 0, -4) + [16], captive="fisherman", drum=L.at(3, 4, 4), weakens_boss=False,
           guards=[{"name": "watch", "kind": "warrior", "beat": [L.at(2, -4, 2), L.at(2, 4, 3)]}, {"name": "scout", "kind": "scout", "beat": [L.at(3, -5, -5), L.at(3, 5, -2), L.at(3, 0, 5)]}, {"name": "bow", "kind": "archer", "at": L.at(3, 6, 2), "looks": [200, 120]}, {"name": "drummer", "kind": "warrior", "at": L.at(3, 3, 1), "looks": [180, 260]}],
           captives=[{"at": L.at(2, -5, 0), "yaw": 90, "says": "The gods bless you, prince! My brother is chained by the wreck!", "tint": "c8a888", "who": "Fisherman"}, {"at": L.at(3, -4, 2), "yaw": 60, "says": "For three days they have beaten us to the oars.", "tint": "b89878", "who": "Fisherman"}, {"at": L.at(3, 1, 6), "yaw": 190, "says": "They have seen us! The drum!", "tint": "d8b898", "who": "Fisherman"}],
           reinforce=[[["scout"] + L.at(4, 0, 2), ["warrior"] + L.at(4, 3, 0)]], done=("The fishermen are free", "They do not flee. They ask for spears."))
    L.step("marks", "freeze", "Close the Bay", 4, "Freeze the boats with Varuna's water", what="boat", by="varuna", marks=[[-20.5, 54], [-21, 61.5], [-21.5, 69], [-21, 77]], guards=L.foes(4, "warrior scout archer", 6), intro="The rowers are free. Now no boat may return to Lanka with what it has seen.", done=("The sea stands still", "Nine boats lie fast in a white bay. No news will reach Lanka tonight."))
    L.fight("captain", "Battle on the Ice", 5, "warrior warrior brute archer scout", "Defeat the landing party", done=("One is left", "He is sitting alone on the last boat, with his hands upon his knees. He makes no move to flee."))
    L.stand("shuka", 5, 0, 5)
    L.talk("ice", "shuka", 5, [
        ("shuka", "So the sea itself obeys you. My king will not believe it."),
        ("angada", "Call your guards, Shuka."),
        ("shuka", "I ought to."),
        ("angada", "Why do you not call?"),
        ("shuka", "One of those fishermen was singing as he rowed. It was my wife's song. I have not heard it since the night that she died."),
        ("shuka", "I came to count your army, prince. Tonight I have lost the number."),
    ], place=False, title="On the Ice", calls="Peace, son of Vali. I am alone.")
    L.leave("shuka")
    L.ending("He Did Not Call", "He could have called for help. He looked for a long time at the men who were free. Then there was only a green bird, flying south.")
    L.film("ending",
           ("hanuman", [0.55, 0.5, 0.45], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Sundara Kanda 15 to 38", "That night in the ashoka grove, Hanuman found her. Rakshasa women sat round her with drawn swords. She was thin with sorrow, and she had not bowed. Softly, from the tree above, he began to tell the story of Rama."),
           ("ravana", [0.5, 0.4, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Sundara Kanda 36 to 40", "He gave her Rama's ring, and she wept over it as if Rama himself had come. She gave him the jewel from her hair. \"Two months are left to me,\" she said. \"Tell him that. After that I shall not be alive.\""))
    L.temples((2, "relief_wall"), (3, "tower_c"), (5, "lamp_tower"))
    return L


@level
def seizer():
    L = Level("c3_39_seizer", 39, 3, "The Stolen Shadows", [(0, 0, 8), (-10, 16, 6), (4, 34, 8), (-8, 50, 7), (0, 76, 13)],
              realm="shore", sky=("evening", "clear"), source="Side story, after Valmiki's Ramayana, Sundara Kanda 1", gift="varuna",
              intro="The watch upon the shore has fallen silent. They stand like stones, and their shadows run down into the sea.", goal="Find what holds them")
    L.lamp("watch", "The Evening Watch", 0, 5, 2)
    L.lamp("tide", "The Tide Line", 3, 5, -3)
    L.folk(1, "runner:c0a070 runner", 3.4, clip="Idle_Hurt", when=["!done:shade"])
    L.folk(2, "runner:d8b080 chapala:e8703c runner", 4.4, clip="Idle_Hurt", when=["!done:shade2"])
    L.d["palms"] += [L.at(4, -7, 5), L.at(4, 7, 6), L.at(4, 6, -7), L.at(4, -7, -6), L.at(1, 4, 3), L.at(2, 5, 4), L.at(3, -4, 3)]
    L.talk("shadow", "laghu", 0, [
        ("laghu", "My prince, Gavaksha does not answer me. His eyes are alive. Nothing else in him can move."),
        ("angada", "Look at his shadow."),
        ("laghu", "Something is holding it. Something under the water."),
        ("jambavan", "Simhika seized by the shadow all who flew over that sea. She has a sister, then. And Hanuman must come back this way."),
    ], calls="My prince! Come! It is the watch!", others=[("jambavan", -2.2, 2)])
    L.leave("jambavan", "laghu")
    L.card("simhika", "She Who Catches Shadows", "Valmiki's Ramayana", "Sundara Kanda 1", "Halfway across the sea Hanuman feels himself held, like a ship in a contrary wind. Simhika, a rakshasi in the water, has seized him by his shadow. He remembers that Sugriva once warned him of such a creature, lets himself fall into her mouth, and breaks out again.\n\nChhayagrahi, \"shadow seizer\", is what such beings are called. The one on this beach is ours.", "hanuman", [0.6, 0.6, 0.5])
    L.step("marks", "shade", "The Bound Shadows", 1, "Cut the threads of shadow", what="thread", by="blow", blows=1, marks=[L.at(1, -2, 1), L.at(1, 2, 0)], guards=L.foes(1, "scout ghoul", 5), intro="A dark thread binds each shadow to the sea. Cut the thread, and the watchman is free.", done=("They fall, and breathe", "\"I heard you call me,\" one of them says. \"I could not answer. I thought that I would never answer again.\""))
    L.step("marks", "shade2", "The Rest of the Watch", 2, "Free the other watchmen", what="thread", by="blow", blows=1, marks=[L.at(2, -3, 1), L.at(2, 3, 1), L.at(2, 0, 3)], guards=L.foes(2, "ghoul ghoul warrior archer", 6), done=("The threads lead to the sea", "They run to one place, where the water is black."))
    L.step("marks", "pools", "Her Pools", 3, "Freeze her pools with Varuna's water", what="pool", by="varuna", marks=[L.at(3, -3, 2), L.at(3, 3, 2), L.at(3, 0, -2)], guards=L.foes(3, "ghoul ghoul sorcerer", 6), intro="She reaches the shore through these dark pools. Close them, and she must come herself.", done=("She has felt it", "All at once the sea draws back from the shore."))
    L.boss("seizer", 4, "Defeat the Shadow Seizer", lamp="tide", ring=14.5, burnt=0)
    L.ending("The Shadows Return", "One by one the shadows come home across the sand. The way over the sea is open for Hanuman. That night the spring falls silent, and Varuna's gift returns to him.")
    L.film("ending",
           ("ravana", [0.55, 0.5, 0.45], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Sundara Kanda 48 to 54", "Hanuman let himself be taken, so that he might stand before Ravana and warn him. They bound his tail in cloth and set it on fire. That night the watchers on the shore saw the southern sky turn red. Lanka was burning."),
           ("hanuman", [0.4, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Sundara Kanda 57 to 60", "At dawn they heard his roar across the sea. \"I have seen Sita!\" Angada would have gone for her that same hour. But Jambavan said that this was Rama's to do, and the prince bowed to him."))
    L.temples((0, "temple_red"), (2, "tower_a"), (3, "relief_wall"))
    return L


@level
def feast():
    L = Level("c3_44_feast", 44, 3, "The Honey Grove", [(0, 0, 9), (14, 14, 7), (4, 32, 9), (-14, 42, 8), (-6, 60, 8), (12, 70, 8)],
              realm="garden", sky=("morning", "clear"), source="Valmiki's Ramayana, Sundara Kanda 61 and 62",
              intro="This is the king's own honey grove, and no one may enter it. But they have found Sita, and all of them look to Angada.", goal="Prepare a feast for your companions")
    L.build("hall", 0, 0, -16, 0.0, 0.7)
    L.build("hut", 3, -11, 4, 1.4, 1.0)
    L.lamp("gate", "The Gate of Madhuvana", 0, 6, 2)
    L.lamp("hives", "Under the Hives", 3, 6, -4)
    L.folk(0, "runner:c0a070 chapala:e8703c runner:f0d890 runner:d8b080 runner chapala", 6.4, turn=30, arc=300, clip="Dance", when=["said:yes"])
    L.folk(2, "runner:f0d890 chapala runner:b8a0c8 runner:e8c050", 6.6, turn=60, arc=260, clip="Dance", when=["said:yes"])
    L.talk("yes", "hanuman", 0, [
        ("hanuman", "This is Madhuvana, my prince. The king himself does not drink here without leave."),
        ("laghu", "We would not ask it. But we have not eaten for so long."),
        ("hanuman", "Only the crown prince can grant it."),
        ("angada", "..."),
        ("laghu", "My prince?"),
        ("angada", "You came with me to the end of the earth. You sat down beside me to die. You have found Sita. Drink, all of you! I will answer to the king."),
    ], calls="My prince. The host has one request, and no one dares to speak it.", others=[("laghu", -2, 2)])
    L.leave("laghu", "hanuman")
    L.card("madhuvana", "The Honey Grove", "Valmiki's Ramayana", "Sundara Kanda 61 to 63", "On the way home the searchers come to Madhuvana, Sugriva's own honey grove, guarded by his uncle Dadhimukha. They ask Angada, and he gives them leave. They drink, sing, laugh, wrestle, fall asleep and break down the trees, and when Dadhimukha tries to stop them it goes badly for him.\n\nHe hurries to Sugriva to complain. Sugriva is delighted: they would never have dared, he says, if they had not found Sita.", "grove", [0.5, 0.5, 0.7])
    L.d["trees"] += [["k_mango", round(q[0] + 1.9, 2), round(q[1] + 1.8, 2), 4.6 + 0.4 * (n % 3)] for n, q in enumerate([L.at(1, -3, 2), L.at(1, 3, 3), L.at(2, -5, 2), L.at(2, 4, 5), L.at(2, 0, -4), L.at(3, 4, 0)])]  # each comb hangs in a tree
    L.step("marks", "jars", "Honey for the Feast", 1, "Gather honey in the grove", what="honeycomb", marks=[L.at(1, -3, 2), L.at(1, 3, 3), L.at(2, -5, 2), L.at(2, 4, 5), L.at(2, 0, -4), L.at(3, 4, 0)], hold=0.6, verb="Fill the jar", done=("The jars are full", "The bees of the king's grove have been generous today."))
    L.step("carry", "share", "Sharing the Honey", 2, "Bring honey to your companions", items=[L.at(1, 0, 4), L.at(3, 3, 3), L.at(3, -3, 4)], to=[L.at(2, 0, 2) + [0]], what="honey", name="A jar of honey", pace=0.85,
           each=[["nila", "To Hanuman, who crossed the sea!"], ["laghu", "To Sita! May she soon be free!"], ["jambavan", "To me? No one has ever drunk to me before."]], done=("They sing", "Jambavan gives them the song that the gods sang when the ocean was churned. The whole grove takes it up."))
    L.escort("sleepy", "Laghu Sleeps", 2, 4, "Take Laghu somewhere quiet to rest", "laghu", hp=200, pace=2.2, intro="Laghu has not slept in peace since the grove of lamps burned.", asks="I told her that we would find her, prince. When she looked down from the sky, I promised it.", thanks="Then I can sleep now.", done=("He is asleep", "The cord with the knots is still in his hand. There will be no knot for today."))
    L.step("stand", "wrestle", "A Trial of Strength", 4, "Stand firm against your companions", tries=4, quick=0.9, who=[["Mainda", "runner", "Stand fast, my prince! Let us see the strength of Vali's son!"], ["Dvivida", "runner", "Together, brother! No one has ever stood against us both!"], ["Nila", "chapala", "Now a son of Fire, my prince! Rock have I moved, and trees. Let me see if I can move you!"]], begin="Plant your foot", done=("You are not moved", "Whoever is moved has already lost. So his father taught him. The day will come when he will need it."))
    L.stand("dadhimukha", 5, 0, 4)
    L.talk("uncle", "dadhimukha", 5, [
        ("dadhimukha", "My trees! For forty years I have guarded this grove, and never once has a hand been laid upon it! Who gave them leave?"),
        ("angada", "I did, great-uncle. Let your anger fall on me. We have found Sita."),
        ("dadhimukha", "Found her? She is alive?"),
        ("angada", "She is alive. Your trees gave their honey for that. Will you not drink to her?"),
        ("dadhimukha", "...Then let them drink. Let them drink all of it."),
        ("dadhimukha", "I must take this word to Sugriva. He will be angry. And then, I think, he will weep for joy."),
    ], place=False, title="The Keeper of the Grove", calls="Who dares? Who has broken into the grove of the king?")
    L.ending("The King Knew", "Sugriva had known it first. When they told him that his grove was laid waste, he raised his tail for joy. \"They have found her,\" he said. \"They would never have dared it otherwise.\"", kicker="End of Chapter Three")
    L.film("ending",
           ("kishkindha", [0.5, 0.4, 0.5], [0.5, 0.45, 0.9], "Side story", "That evening Angada went alone to the river where he had lit his father's pyre. Someone tall stood in the mist, with a golden garland. \"Are you still angry with me, my son?\" he asked. \"No, Father,\" said Angada. \"Not any more.\""),
           ("angada", [0.5, 0.4, 0.45], [0.5, 0.5, 0.8], "Side story", "Vali held out his hand, as he had done in the training yard. Angada took hold of his arm, and turned, and threw him to the earth. \"Now I have nothing left to teach you,\" said Vali, and his face was full of joy. Then there was only the mist."))
    L.temples((0, "mandapa"), (2, "tank"), (3, "well"), (4, "tower_c"), (5, "lamp_tower"))
    moments.seen(lambda cast, shots, **k: L.epilogue(5, cast, shots, **k))
    return L
