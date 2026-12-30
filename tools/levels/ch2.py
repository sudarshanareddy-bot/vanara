"""Chapter 2, The Search: a month runs out in the south."""
from kit import level, shot, Level, VINDHYA


@level
def cursed():
    L = Level("c2_19_cursed", 19, 2, "The Sage's Curse", [(0, 0, 7), (12, 18, 0), (4, 36, 9), (-14, 48, 7), (-4, 68, 8), (14, 80, 7), (6, 102, 9)],
              realm="cursed", sky=("day", "clouds"), source="Valmiki's Ramayana, Kishkindha Kanda 48, and a side story",
              intro="No leaf, no fruit, no water. A sage lost his son in this forest, and in his grief he cursed it. Nothing has lived here since.", goal="Find a way through the dead forest")
    L.film("opening",
           ("hanuman", [0.5, 0.5, 0.6], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Kishkindha Kanda 48", "They searched the Vindhya mountains, cave by cave and ravine by ravine. Laghu tied a knot in a cord for every day that passed. Twenty knots, and no one had seen Sita."))
    for q in [(2, 9, 6), (4, -9, 4), (6, 8, -6)]:
        L.build("pillar_carved", *q, 0.6, 0.8)
    L.build("hut", 4, 10, 5, -1.3, 0.9)
    L.lamp("edge", "The Edge of the Dead Wood", 0, 5, 2)
    L.lamp("hearth", "The Cold Hearth", 3, 5, -4)
    L.lamp("thorn", "Before the Thorns", 5, 5, -4)
    L.talk("knots", "laghu", 0, [
        ("laghu", "Twenty days, my prince. Ten are left to us. We have not found one footprint."),
        ("jambavan", "The great sage Kandu lived here with his son. The boy was ten years old when he was lost in this forest. In his grief the sage cursed every tree of it."),
        ("angada", "One man's grief did all of this?"),
        ("jambavan", "The grief of a father is stronger than any army, child. You know the grief of a son."),
        ("?", [["Then let us walk through it with respect.", "jambavan", "Well said. The dead are listening here."], ["Can such a curse be lifted?", "jambavan", "Not by our hands. But one god enters every house, even a cursed one. Light the hearth, and he will come."]]),
    ], calls="My prince, look at the trees. Even the birds have left this place.", others=[("jambavan", -2.4, 2.2)])
    L.leave("jambavan")
    L.card("kandu", "Kandu's Curse", "Valmiki's Ramayana", "Kishkindha Kanda 48", "South of the Vindhya the searchers come to a land without water, where trees have neither leaves nor fruit, and no deer, elephant or bird can live. Valmiki tells why: the great sage Kandu lost his ten year old son in that forest, and in his anger he cursed it.\n\nNobody in the poem lifts the curse. The hearth in this level is ours.", "search", [0.3, 0.5, 0.6])
    L.ally("laghu")
    L.step("reach", "hut", "The Sage's Hut", 4, "Search the dead forest for shelter", done=("A hearth", "Clean stones, a broom, a child's bow beside the door. The ashes have been cold for many years. Around them, things without names are sleeping."))
    L.fight("sleepers", "What Wakes in the Ashes", 4, "ghoul ghoul ghoul ghoul", "Defeat the ghouls around the hearth", done=("They crawl back under the roots", "They fear this hearth, even when it is cold."))
    L.step("carry", "wood", "Wood for the Hearth", 4, "Gather dry wood for the sage's hearth", items=[L.at(3, -3, 3), L.at(3, 4, 0), L.at(5, -3, -2), L.at(5, 2, 4)], to=[L.at(4, 0, 3) + [0]], what="timber", name="Dry wood", makes="pyre", pace=0.75,
           done=("The wood is gathered", "The whole forest is dead. It has waited a long time for a fire."))
    L.step("defend", "guard_fire", "The First Spark", 4, "Protect the hearth until the fire takes", at=L.at(4, 0, 3), what="hut", name="The hearth", hp=260, every=18, begin="Strike a spark",
           waves=[L.wave(4, "ghoul ghoul", 10, 40), L.wave(4, "ghoul ghoul ghoul", 10, 100), L.wave(4, "ghoul ghoul warrior ghoul", 10, 10)], lost="They have scattered the hearth. Build it again",
           done=("A thread of smoke", "Then a small flame, no larger than a child's hand."))
    L.stand("nila", 4, 4, 1)
    L.step("gift", "agni", "The Fire in the Wood", 4, "Pray at the hearth", area=L.at(4, 0, 4.5) + [5], gives="agni", says="No one has called me into this house since the boy died. I am Agni. I sit at every hearth, and I carry every prayer. I shall go with you, son of Vali.", sky={"time": "dusk", "weather": "clouds"},
           done=("Agni's fire", "Nila, son of the god of fire, bows his head to the flame."))
    L.leave("nila")
    L.step("marks", "thorns", "The Wall of Thorns", 5, "Burn away the thorns", what="thorns", by="agni", marks=[L.at(5, -2, 4), L.at(5, 2, 7), L.at(5, 5, 2)], guards=L.foes(5, "ghoul ghoul ghoul", 6), clear=[L.at(5) + [8]],
           intro="Black thorns have closed the road. No one was ever meant to leave this forest.", done=("The road is open", "Behind the thorns there are footprints. Each is as long as a boat."))
    L.fight("clearing", "Fire in the Dark", 6, "ghoul ghoul ghoul ghoul ghoul brute", "Defeat the ghouls with your burning weapon", sky={"time": "night", "weather": "mist"},
            done=("The dark draws back", "Even the ghouls are fleeing. They are not fleeing from you."))
    L.ending("One Light", "For the first time since the sage's grief, a light burns in the dead forest. Before them, something as large as a hill turns in its sleep.")
    L.temples((2, "court_wall_broken"), (3, "round_ruin", 0.8), (4, "hero_stone", 1.2), (6, "temple_red"), (1, "doorway"))
    return L


@level
def great_asura():
    L = Level("c2_20_asura", 20, 2, "The Sleeping Asura", [(0, 0, 7), (-10, 18, 6), (4, 34, 8), (12, 52, 6), (0, 78, 13)],
              realm="cursed", sky=("evening", "clouds"), source="Valmiki's Ramayana, Kishkindha Kanda 48", gift="agni",
              intro="Among the dead trees sleeps an asura, one of the giants who once made war on the gods. No one has dared to wake it.", goal="Find out what sleeps here")
    L.lamp("camp", "The Dead Camp", 0, 5, 2)
    L.lamp("before", "Among the Uprooted Trees", 3, 5, -3)
    L.d["fallen"] += [L.at(2, -6, 4), L.at(3, -5, 3), L.at(1, 5, 2)]
    L.d["stakes"] = [L.at(2, 5, 5), L.at(3, 5, 4)]
    L.talk("ravana_q", "chapala", 0, [
        ("chapala", "It is taller than a palace gate, my prince. It tore up nine great trees to make its bed."),
        ("laghu", "Is it Ravana? Is Sita here?"),
        ("angada", "..."),
        ("chapala", "My prince, will you wait for the others?"),
        ("?", [["If it is Ravana, no one shall wait. He dies here.", "chapala", "Then my spear goes with you. I would not miss that hour."], ["Guard Laghu. I will go in front.", "chapala", "With my life. But I do not like the look in your eyes, my prince. It was in your father's, that day."]]),
    ], calls="Angada. Come and see these tracks.", others=[("laghu", -2, 2.4)])
    L.ally("chapala")
    L.leave("laghu")
    L.fight("servants", "What Follows the Giant", 1, "ghoul ghoul scout ghoul", "Defeat the ghouls on the path", done=("They follow in his footsteps", "They feed on whatever he leaves alive."))
    L.step("marks", "deadwood", "His Bed of Trees", 2, "Burn through the fallen trees", what="timber", by="agni", marks=[L.at(2, -2, 3), L.at(2, 3, 4), L.at(2, 1, -1)], guards=L.foes(2, "ghoul ghoul brute", 6), clear=[L.at(2) + [9]],
           done=("The bed is burning", "The sleeper opens his eyes."))
    L.hazard("rocks", 3, 10, 1.8, 13, when=["done:deadwood", "!done:run"])
    L.step("reach", "run", "The Sleeper Wakes", 3, "Approach the asura", area=L.at(3, -1, 4) + [5], done=("He rises", "The dead trees break round his shoulders. He has seen you."))
    L.boss("asura", 4, "Defeat the great asura", lamp="before", ring=14.5)
    L.card("asura", "The Wrong Enemy", "Valmiki's Ramayana", "Kishkindha Kanda 48", "In the dead forest the searchers meet a huge asura, as big as a mountain, who cries \"You are all lost!\" and comes at them with his fist raised. Angada takes him for Ravana and strikes him with the flat of his hand. Blood runs from the asura's mouth, and he falls like a hill.\n\nIt was not Ravana. The poem says that the vanaras searched the forest once more and then sat down under a tree, tired and without hope.", "ravana", [0.4, 0.4, 0.6], when=["stage:won"])
    L.ending("It Was Not Ravana", "The asura is dead, and Sita is not here. No one speaks. Laghu ties another knot in the cord.")
    L.film("ending",
           ("search", [0.4, 0.5, 0.6], [0.5, 0.5, 0.9], "Valmiki's Ramayana, Kishkindha Kanda 49 and 50", "They went on. The fire had left Angada's hands. They came to villages where no lamp was burning, and to rivers where no one dared to drink. At last there was no water at all."),
           ("hanuman", [0.6, 0.3, 0.5], [0.5, 0.4, 0.8], "Valmiki's Ramayana, Kishkindha Kanda 50", "Then birds came out of a cleft in the hill. Hanuman watched them for a long time. Their wings were wet."))
    L.temples((1, "hero_stone"), (2, "terrace_ruin"), (3, "tower_c"), (4, "temple_red"))
    return L


@level
def cave():
    L = Level("c2_25_cave", 25, 2, "The Lightless Cave", [(0, 0, 6), (8, 16, 0), (0, 32, 7), (-14, 44, 6), (-6, 62, 8), (12, 72, 6), (6, 92, 8)],
              realm="cave", sky=("cave", "clear"), source="Valmiki's Ramayana, Kishkindha Kanda 50, and a side story", wide=3.6,
              intro="They go down into the earth with their hands joined, so that no one is lost.", goal="Find water in the dark")
    for q in [(2, 7, 4), (2, -7, -2), (4, 8, -4), (4, -8, 3), (6, 7, 5)]:
        L.build("pillar_carved", *q, 0.4, 0.95)
    L.d["ponds"] = [L.at(2, 9, 3) + [4.0, 0.6], L.at(5, -8, 4) + [4.5, 0.7], L.at(6, 10, -3) + [4.0, 0.6], L.at(0, 9, 5) + [3.2, 0.5]]  # it drips from the roof, and stands
    L.lamp("mouth", "The Mouth of the Cave", 0, 4.5, 2)
    L.lamp("fall", "Where the Roof Came Down", 3, 4.5, -3)
    L.lamp("drip", "The Dripping Hall", 5, 4.5, -3)
    L.talk("wet", "hanuman", 0, [
        ("hanuman", "Water dripped from the wings of those birds, my prince. There is a spring within this hill."),
        ("laghu", "There is no light in there. None at all."),
        ("hanuman", "Then we shall bring one. Without water, none of us will see tomorrow."),
        ("angada", "Join hands. I will go first, and carry the light. If it dies, let no one move. I will come back for you."),
    ], calls="Here, my prince. The air that comes from this cave is cool.", others=[("laghu", -2, 2)])
    L.leave("laghu", "hanuman")
    L.card("rikshabila", "The Bear's Hole", "Valmiki's Ramayana", "Kishkindha Kanda 50", "The thirsty searchers see swans, cranes and ducks come out of a cave, dripping wet and red with lotus dust. Hanuman says that there must be water inside. The cave is called Rikshabila, the bear's hole, and it is so dark that they walk holding on to one another for a whole league.", "hanuman", [0.5, 0.5, 0.7])
    L.step("carry", "light1", "The Only Light", 2, "Light the first brazier", items=[L.at(0, -2, 4)], to=[L.at(2, 0, 3) + [0]], what="flame", name="The light", makes="flames", fades=26.0, pace=0.95,
           done=("Light", "The first fire burns. Beyond it the darkness has no walls."))
    L.fight("eyes", "What the Dark Hides", 2, "ghoul ghoul ghoul", "Defeat the creatures of the cave", done=("They come when the fire sinks", "Then it must not sink."))
    L.step("carry", "light2", "Deeper", 3, "Light the next brazier before the flame dies", items=[L.at(2, 0, 1.2)], to=[L.at(3, 0, 3) + [0]], what="flame", name="The light", makes="flames", fades=20.0, pace=0.95,
           done=("The hill shakes", "Stone falls behind you, and voices cry out the names of the twins."))
    L.hazard("rocks", 4, 10, 1.4, 12, when=["done:light2", "!done:stones"])
    L.d["folk"] += [{"at": L.at(4, -1.2, 0.6), "yaw": 80, "look": "runner", "tint": "f0d890", "when": ["done:light2", "!done:twins"], "lies": True},
                    {"at": L.at(4, 1.4, 1.2), "yaw": 250, "look": "runner", "tint": "f0d890", "when": ["done:light2", "!done:twins"], "lies": True}]
    L.step("marks", "stones", "The Fallen Roof", 4, "Break the rocks that trap the twins", what="stone", by="blow", blows=2, marks=[L.at(4, -2, 2), L.at(4, 2, 3), L.at(4, 0, -2)],
           intro="The roof has fallen upon Mainda and Dvivida.", done=("They are alive", "Their breath is faint. They are still holding each other's hands."))
    L.step("carry", "herbs", "Brother for Brother", 4, "Bring healing herbs to the twins", items=[L.at(5, 3, 2), L.at(5, -3, 3)], to=[L.at(4, 0, 1) + [0]], what="herb", name="Healing herb", pace=0.9,
           each=[["dvivida", "Heal my brother first."], ["mainda", "No. Heal my brother."]], done=("They heal together", "Neither would take the leaf before the other had it."))
    L.step("defend", "wait", "No One Left Behind", 4, "Protect the twins", at=L.at(4, 0, 1), what="hut", name="Mainda and Dvivida", hp=300, every=18, begin="Stand by them",
           waves=[L.wave(4, "ghoul ghoul ghoul", 9, 30), L.wave(4, "ghoul ghoul ghoul ghoul", 9, 70), L.wave(4, "ghoul brute ghoul", 8, 20)], lost="They are dragged into the dark. You will not allow it. Stand again",
           intro="Until the herb has done its work, the twins cannot be moved. And something is coming up out of the dark.", done=("Mainda opens his eyes", "\"My prince,\" he says. \"There is someone beside you, made of light.\""))
    L.step("gift", "twins", "The Riders of the Dawn", 4, "Give thanks", area=L.at(4, 0, 4.5) + [5], gives="ashvins", says="You would not leave our sons in the darkness. Then you shall not stand alone in it. Where you fight, one like you shall fight.",
           done=("The Ashvins' twin", "The Ashvins, physicians of the gods, are the fathers of Mainda and Dvivida."))
    L.card("ashvins", "Two Pairs of Twins", "Valmiki's Ramayana", "Bala Kanda 17", "When the gods sent sons to help Rama, the Ashvins, twin gods who heal and ride before the dawn, became the fathers of Mainda and Dvivida. In the war these two fight side by side in almost every battle.\n\nThe rockfall, and the second Angada, are inventions of this game.", "council", [0.4, 0.5, 0.6])
    L.stand("mainda", 5, 3, 3)
    L.stand("dvivida", 5, 4.6, 1.6)
    L.fight("last", "The Last of the Dark", 6, "ghoul ghoul brute ghoul ghoul", "Fight towards the light with your twin", done=("A glow", "Where the cave should end in stone, there is a golden light."))
    L.ending("A Golden Light", "It is not the sun. It comes from trees.")
    L.temples((2, "relief_wall"), (4, "carved_base"), (6, "doorway", 1.2), (5, "lion_seated"))
    return L


@level
def golden_grove():
    L = Level("c2_26_golden", 26, 2, "The Palace of Maya", [(0, 0, 7), (-10, 16, 6), (2, 34, 8), (16, 46, 7), (4, 64, 8), (-12, 78, 7), (0, 98, 9)],
              realm="golden", sky=("day", "clear"), source="Valmiki's Ramayana, Kishkindha Kanda 50 and 51, and a side story", gift="ashvins", wide=3.4,
              intro="Trees of gold, lakes of gold, a palace without a king. Maya, builder of the asuras, made all of it. Nothing here is what it seems.", goal="Find out who lives in the palace")
    L.d["ponds"] = [L.at(2, -11, 3) + [5, 0.7], L.at(5, 9, 6) + [5, 0.7]]
    L.build("mandapa", 6, 0, 17, 3.14, 1.2)
    for q in [(1, -6, 3), (3, 7, 3), (4, -8, 2), (4, 8, 2)]:
        L.build("pillar_carved", *q, 0.4, 0.95)
    L.build("elephant_stone", 2, 8, 5, -2.0, 0.9)
    L.lamp("gate", "The Golden Gate", 0, 5, 2)
    L.lamp("pond", "The Pond of Golden Fish", 3, 5, -4)
    L.lamp("steps", "The Steps of the Palace", 5, 5, -4)
    L.talk("maya", "jambavan", 0, [
        ("jambavan", "Do not touch the fruit, child. It is gold to the core. A starving man could die beneath these trees."),
        ("angada", "Whose hands could make a forest of gold?"),
        ("jambavan", "Maya's, the builder of the asuras. He made floors that seem water, and water that seems floor. Great kings have been shamed in his halls."),
        ("laghu", "My prince. Someone here is wearing my face."),
    ], calls="Come here, child. Trust nothing that you see.", others=[("laghu", -2, 2)])
    L.leave("laghu", "jambavan")
    L.card("maya", "Maya the Builder", "Valmiki's Ramayana", "Kishkindha Kanda 51", "Inside the cave the searchers find golden trees, lotus pools with golden fish, and palaces of gold and silver. They were made by Maya, the great architect of the asuras. When he fell in love with the nymph Hema, Indra struck him down with his thunderbolt, and the gods gave the place to her.", "kishkindha", [0.5, 0.4, 0.7])
    L.step("alike", "friends", "Three Faces of Laghu", 1, "Find the real Laghu", look="runner", verb="Take his hand", right="His hand is warm. This is Laghu", wrong="The hand is as cold as metal!",
           rounds=[{"at": [L.at(1, -3, 2), L.at(1, 0, 4), L.at(1, 3, 2)], "sign": "shadow", "foes": [["ghoul"] + L.at(1, -4, 4), ["ghoul"] + L.at(1, 4, 4)]},
                   {"at": [L.at(1, -4, 0), L.at(1, -2, 4), L.at(1, 2, 4), L.at(1, 4, 0)], "sign": "eyes", "foes": [["warrior"] + L.at(1, -4, 4), ["ghoul"] + L.at(1, 4, 4)]}],
           intro="Three boys call your name with one voice. Gold can copy a face. It cannot cast the shadow of a living child.", done=("You have found Laghu", "\"I called and called,\" says Laghu, \"and only my own voice came back.\""))
    L.step("carry", "plates1", "Two Stones", 2, "Place a golden weight on each plate", items=[L.at(2, -5, -2), L.at(3, 2, 2)], to=[L.at(2, -2, 4) + [0.1], L.at(2, 3, 4) + [0.1]], what="weight", name="Golden weight", pace=0.65,
           intro="Two great plates lie in the floor. The door obeys only when both bear a weight.", done=("The door opens", "Cool air comes through it, and the scent of real flowers."))
    L.fight("guards", "The Hollow Guards", 3, "warrior archer warrior warrior", "Defeat the hollow guards", done=("There is no one inside the armour", "Maya's will still moves them, though he has been dead for an age."))
    L.step("marks", "leaves", "The Hidden Bridge", 4, "Collect the golden leaves", what="gold_leaf", marks=[L.at(4, -4, 2), L.at(4, 4, 2), L.at(4, 0, 5), L.at(5, 2, -3), L.at(5, -3, 2)], intro="The path ends at a blank wall. In the grass lie leaves of gold, and each of them rings when it is touched.", done=("Five leaves, five notes", "Together they are a song that a builder made for the one he loved. A stone slides away."))
    L.step("alike", "door", "The Builder's Chest", 5, "Find the real chest", look="chest", verb="Open it", right="It holds the plan of the palace", wrong="A false chest! It has teeth!", rounds=[{"at": [L.at(5, -3, 3), L.at(5, 0, 4), L.at(5, 3, 3)], "sign": "shadow", "foes": [["ghoul"] + L.at(5, -4, 1), ["brute"] + L.at(5, 4, 1)]}],
           intro="Maya drew a plan of his palace, and locked it away. Beside it he set chests that only seem to be chests.", done=("A drawing of the palace", "At its heart stands one statue, crowned, with no eyes."))
    L.stand("svayamprabha", 6, 0, 4)
    L.talk("host", "svayamprabha", 6, [
        ("svayamprabha", "Peace, travellers. You are starving. Sit, and eat. You need fear nothing while you are in my care."),
        ("angada", "Who are you, Mother, to live alone in such a place?"),
        ("svayamprabha", "I am Svayamprabha. I keep this place for Hema, my friend, whom Maya loved. And who are you, who carry such a grief?"),
        ("angada", "I am Angada. My father was Vali, king of the vanaras. An arrow from hiding killed him as he fought his brother. I serve that brother now, and the one who shot the arrow."),
        ("svayamprabha", "How long have you carried those words, child?"),
        ("angada", "I have never spoken them before."),
        ("svayamprabha", "Then you have set down the first stone. Eat, son of Vali. Rest. No one will ask you to be strong in this house."),
    ], place=False, title="The Keeper of the House", calls="Come near, my children. There is food here, and water.")
    L.card("svayamprabha", "Svayamprabha", "Valmiki's Ramayana", "Kishkindha Kanda 51 and 52", "Her name means \"she who shines by herself\". She is an ascetic dressed in deerskin, bright with the power of her long prayers. She feeds the starving vanaras and asks for their story.\n\nNobody who enters this cave can leave it alive by his own strength. She takes them out, with their eyes covered.", "search", [0.6, 0.5, 0.5])
    L.ending("The Keeper of the House", "She feeds them all, and asks for nothing. But when they wish to leave, her face grows dark. No one leaves Maya's cave alive.")
    L.temples((1, "doorway"), (2, "tank"), (3, "carved_base"), (4, "tower_a"), (5, "lion_seated", 1.2), (6, "stone_temple"))
    return L


@level
def guardian():
    L = Level("c2_28_guardian", 28, 2, "The Golden Guardian", [(0, 0, 8), (10, 18, 6), (-2, 34, 8), (-12, 50, 6), (0, 76, 13)],
              realm="golden", sky=("evening", "clear"), source="Side story, around Valmiki's Ramayana, Kishkindha Kanda 51", gift="ashvins", wide=3.4,
              intro="As they go, the last statue turns its head. It is looking at Angada.", goal="Leave the golden palace")
    for q in [(0, -7, 4), (0, 7, 4), (2, 8, 2), (2, -8, 2), (3, -6, 3)]:
        L.build("pillar_carved", *q, 0.4, 0.95)
    L.lamp("hall", "Svayamprabha's Hall", 0, 5, 2)
    L.lamp("door", "The Door Without a Handle", 3, 5, -3)
    L.talk("indra", "svayamprabha", 0, [
        ("svayamprabha", "My own power can lead you out. But first you must pass the last work of Maya. He made it on the day of his death."),
        ("angada", "What does it guard?"),
        ("svayamprabha", "Its maker's anger. Indra killed Maya with the thunderbolt. Ever since that day it has waited for one of Indra's blood."),
        ("?", [["Then I will stay, and the others shall go free.", "svayamprabha", "It would follow you to the ends of the earth. Face it here, son of Vali, where your people are safe."], ["Then it has waited long enough.", "svayamprabha", "That was Vali's voice. Remember also that Tara is your mother. Strike as he would, and think as she would."]]),
    ], calls="Son of Vali. Before you go, there is something you must know.")
    L.step("marks", "seals", "Maya's Seals", 1, "Break the four seals on the door", what="seal", by="blow", blows=1, marks=[L.at(1, -3, 1), L.at(1, 3, 1), L.at(1, -1, 4), L.at(1, 2, -3)], guards=L.foes(1, "warrior scout", 5), intro="Four seals hold the door shut. In each of them a voice of Maya is still speaking.", done=("The seals are broken", "The last of Maya's voices falls silent."))
    L.fight("court", "The Hollow Court", 2, "warrior warrior archer brute archer", "Defeat the hollow court beside your twin", done=("The hollow court has fallen", "The echo runs through every empty hall of the palace."))
    L.step("carry", "boulders", "The Sealed Way", 3, "Carry the great stones away from the door", items=[L.at(3, -3, 2), L.at(3, 3, 1)], to=[L.at(2, -5, 5) + [0], L.at(2, 5, 5) + [0]], what="stone", name="Great stone", pace=0.55, done=("The door is clear", "These stones were set here by asuras. You have moved them alone."))
    L.boss("guardian", 4, "Defeat the Golden Guardian", lamp="door", ring=14.5, burnt=0)
    L.card("mayadeath", "The Thunderbolt", "Valmiki's Ramayana", "Kishkindha Kanda 51", "Svayamprabha tells the vanaras why the golden palace stands empty. Maya loved the nymph Hema, who belonged to the court of Indra. Indra came with his thunderbolt and killed him. Brahma then gave the forest, the palace and all its gold to Hema.\n\nThe statue that waited for Indra's grandson is an invention of this game.", "council", [0.5, 0.3, 0.5], when=["stage:won"])
    L.ending("The Twin Bows", "The one made of light bows to him, and is gone. Angada lifts the great golden head above his own and hurls it from the hall. He has his father's strength now.")
    L.film("ending",
           ("search", [0.6, 0.4, 0.5], [0.5, 0.5, 0.9], "Valmiki's Ramayana, Kishkindha Kanda 52 and 53", "They closed their eyes, and by the power of her prayers Svayamprabha led them out of the earth. When they opened them they saw the southern ocean. And the trees were in flower. The month was long over."),
           ("angada", [0.5, 0.45, 0.4], [0.5, 0.5, 0.8], "Valmiki's Ramayana, Kishkindha Kanda 53 to 55", "Angada sat down upon the shore. \"We have failed Rama,\" he said, \"and death waits for us at home. I will fast here until I die.\" He touched the earth for his mother. One by one, weeping, the others sat down round him."))
    L.temples((0, "doorway"), (1, "lion_seated", 1.2), (2, "stone_temple"), (3, "carved_base"), (4, "tower_b"))
    return L


@level
def sampati():
    L = Level("c2_31_sampati", 31, 2, "The Wingless Vulture", [(0, 0, 8), (12, 16, 0), (18, 34, 7), (4, 48, 7), (10, 68, 9), (-6, 82, 7), (-14, 60, 8)],
              realm="shore", sky=("evening", "clouds"), source="Valmiki's Ramayana, Kishkindha Kanda 56 to 63, and a side story",
              intro="They have sat down on the shore to die. From the cliff above, something very old is looking down at them.", goal="Speak with the king of the vultures")
    L.d["hills"] += [L.at(4, 3, 16) + [11, 7.5], L.at(4, 4, 18) + [6.5, 5]]
    L.keep.append(L.at(4, 3, 17) + [11])
    L.build("pillar_carved", 2, 7, 2, 0.5, 0.85)
    L.build("wall", 3, -9, -3, 0.9, 0.7)
    L.lamp("fast", "The Fasting Ground", 0, 5, 2)
    L.lamp("cliff", "The Foot of the Cliff", 4, 6, -5)
    L.folk(0, "runner:c0a070 chapala:e8703c runner:f0d890 runner:d8b080", 5.2, turn=200, arc=150, when=["!done:cliff_top"])
    L.talk("fast", "hanuman", 0, [
        ("hanuman", "Rise, Angada. This is not the death of a son of Vali."),
        ("angada", "Sugriva sealed his own brother in a cave. He crowned me because Rama asked it, not because he loves me. What mercy will he show me now?"),
        ("hanuman", "You see only his faults. He gave you the south, prince, because he hoped in you. And Rama is still waiting for Sita."),
        ("angada", "Tell my king that I obeyed him to the end. Comfort my mother. She has lived only for me. I shall not rise."),
        ("?", [["Jatayu was blessed. He died fighting for Sita.", "hanuman", "Be still. Someone cried out upon the cliff."], ["A vulture gave his life for Rama. I have given nothing.", "hanuman", "Be still. Someone cried out upon the cliff."]]),
    ], calls="My prince. For two days you have not spoken.")
    L.card("fasting", "Angada Sits Down", "Valmiki's Ramayana", "Kishkindha Kanda 53 to 55", "When the month is over, it is Angada who loses hope. He says that Sugriva is cruel and has never forgiven him for being Vali's son. Hanuman argues with him, praises Sugriva and even tries to divide the others from him. Nothing moves him.\n\nThey all sit down on the darbha grass facing east, resolved to fast to death. It is Angada's darkest hour, and Valmiki does not hide it.", "angada", [0.5, 0.5, 0.6])
    L.step("reach", "cliff_top", "The Voice on the Cliff", 4, "Climb the cliff to the voice", high=7.0, area=L.at(4, 3, 17) + [9], entry=L.at(4, 0, 5),
           done=("Sampati", "He is as old as the hills, and he has no wings. The sun has burned them away."))
    L.stand("sampati", 4, 1, 2)
    L.talk("brother", "sampati", 4, [
        ("sampati", "Who is it that speaks of Jatayu? Who says that my brother is dead?"),
        ("angada", "I spoke, king of birds. He fought Ravana alone to save Sita. He died in Rama's arms."),
        ("sampati", "He was my younger brother. Once we flew against the sun together. When he fainted I spread my wings above him. He lived, and mine were burned away."),
        ("angada", "All the world shall remember him."),
        ("sampati", "So he died as he lived, and I was not beside him. Help me down to the sea, prince. I would pour out water for my brother, and I cannot fly."),
    ], place=False, title="Jatayu's Brother")
    L.escort("down", "The Last Farewell", 4, 6, "Help Sampati down to the sea", "sampati", hp=170, pace=1.3, waves=[(0.25, 5, "warrior scout scout"), (0.65, 6, "warrior archer brute")],
             intro="Ravana's raiders have seen the brother of Jatayu. They mean to finish what their king began.", asks="Slowly, prince. It is many years since I left this rock.", thanks="Water, for Jatayu. Go in peace, my brother. You flew higher than I did, in the end.", danger="Servants of Ravana! Would you kill two brothers of one house?",
             sky={"time": "dusk", "weather": "clear"}, done=("He pours out the water", "He speaks his brother's name to the sea. No one moves until it is done."))
    L.step("defend", "stand_up", "The Host Rises", 6, "Protect Sampati", at=L.at(6, 0, 2), what="stone", name="Sampati", hp=300, every=20, begin="Call the others to their feet",
           waves=[L.wave(6, "warrior scout archer", 11, 30), L.wave(6, "brute scout warrior scout", 11, 80), L.wave(6, "warrior warrior brute archer archer", 11, 10)], lost="They have reached the rock. Drive them back",
           done=("The dying have risen", "An hour ago they were waiting for death. They look at one another, and at Angada."))
    L.stand("sampati", 6, 2, 3)
    L.talk("sees", "sampati", 6, [
        ("sampati", "You have given me back my brother's name. I cannot fight Ravana. But a vulture's eyes see to the end of the earth. Be silent, all of you, and let me look."),
        ("sampati", "A hundred yojanas of sea, as far as an ox cart goes in a hundred days. Beyond it, an island. A city of gold upon three peaks. A grove of ashoka trees."),
        ("sampati", "And there, among the rakshasa women, one in yellow silk, thin as the new moon. Her lips are moving. She is saying the name of Rama. She lives."),
    ], place=False, title="A Hundred Yojanas", others=[("laghu", -2, 2)], sky={"time": "morning", "weather": "clear"})
    L.card("sampati", "Wings Near the Sun", "Valmiki's Ramayana", "Kishkindha Kanda 58 to 63", "Sampati and Jatayu once raced to the sun. Jatayu grew weak, and Sampati covered him with his own wings, which burned away. He fell on the Vindhya and lived there for ages without flying.\n\nA sage had promised him that his wings would grow again on the day he told Rama's messengers where Sita was. In the middle of his story, while the vanaras watch, red feathers begin to sprout.", "jatayu", [0.6, 0.5, 0.7], when=["stage:won"])
    # his wings grow again before their eyes; the sea lies at +z
    L.epilogue(6, {
        "sampati": {"look": "vulture", "at": [0, 0], "face": [-1.2, -4]},
        "angada": {"at": [-2.1, -3.6], "face": "sampati", "clip": "Idle"},
        "laghu": {"at": [1.7, -3.9], "face": "sampati"},
        "hanuman": {"at": [-4.0, -3.2], "face": "sampati"},
        "jambavan": {"at": [3.4, -3.6], "face": "sampati"},
        "soldier": {"look": "runner", "at": [5.0, -2.6], "face": "sampati"},
    }, [
        shot(4.6, ["sampati", 2.5, 1.25, 1.7], ["sampati", 0.2, 1.25, 0.1], to=["sampati", 2.2, 1.2, 1.5], fov=40, sky=["sunrise", "clear"], do={"sampati": {"pose": ["grow", 0.0, 2.5]}},
             fx=[[1.1, "sound:drone", -6.0, 1.2], [1.6, "gold", ["sampati", 0.55, 1.2, -0.1], 0.35], [1.9, "gold", ["sampati", -0.55, 1.2, -0.1], 0.35]], says=("Laghu", "King of birds! Your wings!")),
        shot(5.0, [-0.5, 0.7, -6.6], [0, 1.9, 0], to=[-0.4, 0.6, -5.8], till=[0, 2.2, 0], fov=52, do={"sampati": {"pose": ["grow", 2.0, 4.5]}, "angada": {"eyes": [0, 2.4, 0]}, "laghu": {"eyes": [0, 2.4, 0]}},
             fx=[[0.6, "sound:wind", 0.0, 0.9], [1.2, "leaves", [0, 1.6, 0], 1.6], [2.6, "sound:conch", -8.0, 1.0], [2.8, "petals"]], says=("", "Red feathers broke out of the old burns, and the wings of his youth opened over them.")),
        shot(6.5, ["sampati", -1.0, 1.75, 2.9], ["sampati", 0, 1.75, 0], to=["sampati", -0.8, 1.75, 2.5], fov=40, do={"sampati": {"clip": "spread"}},
             says=("Sampati", "The sage foretold it. On the day I helped the servants of Rama, he said, my wings would grow again.")),
        shot(4.6, [-2.8, 1.5, -0.9], ["angada", 0, 1.5, 0], to=[-2.6, 1.5, -1.4], fov=38, do={"sampati": {"clip": "spread"}, "angada": {"eyes": [0, 2.2, 0]}, "hanuman": {"eyes": [0, 2.2, 0]}}, says=("Sampati", "Go, my children. You will find her.")),
        shot(5.0, [-0.4, 0.8, -6.4], [0, 2.2, 0], to=[-0.6, 0.9, -7.4], till=[0, 9.0, 22], fov=54, do={"sampati": {"clip": "flap", "face": [0, 20], "go": [0, 11, 30], "over": 5.0}, "angada": {"eyes": [0, 8, 20]}, "laghu": {"eyes": [0, 8, 20]}},
             fx=[[0.1, "dust", [0, 0.2, 0], 2.6], [0.2, "sound:wind", 4.0, 0.8], [0.7, "dust", [0, 0.2, 1.0], 1.6]]),
        shot(6.0, [-0.6, 2.3, -9.6], [0, 5.0, 14], to=[-0.6, 2.9, -11.4], till=[0, 6.0, 20], fov=50, do={"sampati": {"clip": "glide", "go": [-9, 19, 95], "over": 6.0, "ease": False}},
             says=("Angada", "She lives. We have sat on this shore long enough. Up, all of you.")),
    ], turn=-90)
    L.ending("Sita Lives", "Sita is alive, and no one speaks of death any more. Between them and her lie a hundred yojanas of sea.")
    L.temples((2, "shrine_carved"), (3, "hero_stone"), (5, "terrace_ruin"), (0, "rock_peak"))
    return L


@level
def leap():
    L = Level("c2_32_leap", 32, 2, "A Hundred Yojanas", [(6, 0, 9), (-8, 20, 7), (0, 40, 0), (-8, 62, 7), (4, 82, 0), (-5, 100, 9)],
              realm="shore", sky=("morning", "clear"), source="Valmiki's Ramayana, Kishkindha Kanda 64 to 67",
              intro="The sea has no far shore. One after another the mightiest of the vanaras say how far they can leap, and none can leap so far.", goal="Learn who can cross the sea")
    L.coast(-19)
    low = [(-23.5, 25, 2.5, 0.9), (-30, 30, 2.4, 1.3), (-35, 36.5, 2.5, 1.1), (-30, 43, 2.3, 1.7), (-35.5, 49, 2.4, 1.4), (-29, 55, 2.6, 1.2)]
    high = [(-23.5, 67, 2.5, 1.9), (-30, 72, 2.4, 3.0), (-36, 78.5, 2.4, 4.0), (-31, 86, 2.4, 5.0), (-37, 93, 2.5, 6.0), (-31, 101, 2.7, 7.2)]
    L.stacks(*low, *high, (-45, 20, 3.0, 2.2), (-49, 44, 2.6, 4.5), (-46, 62, 2.2, 1.0), (-52, 82, 3.4, 6.5), (-48, 108, 2.8, 3.2), (-27, 12, 1.6, 0.6), (-25, 112, 2.2, 1.6), (-41, 60, 1.5, 0.4))
    L.build("arch", 4, 0, 0, 0.2, 1.1)
    L.build("pillar_carved", 2, 9, 2, 0.5, 0.9)
    L.lamp("shore", "The Edge of the World", 0, 6, 2)
    L.lamp("cliffs", "The Leaping Stones", 3, 5, -3)
    L.folk(0, "runner:c0a070 chapala:e8703c runner:f0d890 runner:f0d890 chapala", 6.5, turn=190, arc=170)
    L.talk("count", "jambavan", 0, [
        ("jambavan", "A hundred yojanas lie between us and Sita. Who among you can cross them?"),
        ("nila", "I can leap thirty yojanas. No more."),
        ("laghu", "I would try, my prince. I would try even if I could not reach it."),
        ("jambavan", "When the world was young I walked round it in a day. I am old now. I can leap ninety, and ninety is not a hundred."),
        ("angada", "I can leap a hundred. I do not know if I would have the strength to return."),
        ("jambavan", "Show me, son of Vali."),
    ], calls="Come, all of you. Let each one speak truly of his strength.", others=[("nila", -2.4, 2.4), ("laghu", -3.6, 0.4)])
    L.card("howfar", "How Far Can You Leap?", "Valmiki's Ramayana", "Kishkindha Kanda 65", "One after another the heroes name a number. Gaja ten yojanas, Gavaksha twenty, Gandhamadana fifty, Mainda sixty, Dvivida seventy, Sushena eighty. Old Jambavan says ninety.\n\nAngada says a hundred, and then, honestly: \"but whether I have the strength to come back, I do not know.\"", "council", [0.5, 0.5, 0.8])
    L.step("marks", "leaps1", "The First Leaps", 1, "Leap from rock to rock across the surf", what="garland", secs=42, begin="Leap", entry=[-13.0, 22.5], marks=[list(q[:2]) for q in low] + [[-14.5, 60.5]],
           late="Too slow. The waves would have taken you. Try again", done=("Fifty yojanas, and more", "The whole host has risen to its feet to watch."))
    L.step("marks", "leaps2", "The Great Leaps", 3, "Leap across the high rocks", what="garland", secs=48, begin="Leap", entry=[-13.0, 65.0], marks=[list(q[:2]) for q in high] + [[-15.5, 100.5]],
           late="Too slow. Try again", done=("A hundred yojanas", "You could reach Lanka. You know it now. You do not know if you would ever come back."))
    L.stand("jambavan", 5, 2, 3)
    L.stand("hanuman", 5, -5, 5)
    L.talk("root", "jambavan", 5, [
        ("jambavan", "You can do it, Angada. A hundred yojanas, and perhaps a thousand. And you shall not go."),
        ("angada", "Sita is waiting! Who else will go, if I do not?"),
        ("jambavan", "You are the root of this tree, prince, and we are its branches. While the root lives, there will be fruit. A servant is sent out. The one who leads is guarded."),
        ("?", [["Then we sit down again to die.", "jambavan", "No. Look behind you."], ["Then who will go?", "jambavan", "Look behind you."]]),
        ("jambavan", "Hanuman! Why do you sit apart, and say nothing? You are the son of the Wind. As a child you leapt at the sun. No one in the three worlds is your equal. Rise!"),
        ("hanuman", "I had forgotten."),
        ("jambavan", "The sages laid it on you, that you should not know your strength until another told you. I have told you. Rise, son of the Wind. The lives of all of us are in you."),
        ("angada", "Go, Hanuman. Until you come back we shall stand here on one foot, as those stand who pray. All our lives go with you."),
        ("hanuman", "I shall see Sita, my prince. I shall come back. My heart tells me so."),
    ], place=False, title="The Root of the Tree", calls="Enough, son of Vali. Come to me.")
    L.card("root", "The Root of the Tree", "Valmiki's Ramayana", "Kishkindha Kanda 65 and 66", "Jambavan tells Angada that he could leap a thousand yojanas and come back, but that he is their lord, and a lord must be protected. \"You are the root of this work. While the root is sound, the fruit will come.\"\n\nThen he goes to Hanuman, who has been sitting apart in silence, and reminds him who he is. Hanuman begins to grow.", "hanuman", [0.5, 0.5, 0.6])
    L.ending("Hanuman Rises", "Angada could have gone, and he steps aside. It is the hardest thing that he has ever done.", kicker="End of Chapter Two")
    L.film("ending",
           ("hanuman", [0.5, 0.55, 0.45], [0.5, 0.45, 0.95], "Valmiki's Ramayana, Kishkindha Kanda 67", "The vanaras shouted for joy, and at the sound of it Hanuman grew, as a fire grows when the wind finds it. \"This shore will not bear my leap,\" he said. \"I shall climb Mahendra, where the peaks are strong.\""))
    L.temples((0, "lamp_tower"), (3, "terrace_ruin"), (5, "hill_shrine"))
    return L
