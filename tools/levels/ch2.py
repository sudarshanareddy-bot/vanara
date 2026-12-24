"""Chapter 2, The Search: a month runs out in the south."""
from kit import level, Level, VINDHYA


@level
def cursed():
    L = Level("c2_19_cursed", 19, 2, "The Cursed Forest", [(0, 0, 7), (12, 18, 0), (4, 36, 9), (-14, 48, 7), (-4, 68, 8), (14, 80, 7), (6, 102, 9)],
              realm="cursed", sky=("day", "clouds"), source="Valmiki, Kishkindha Kanda 48, and a side story",
              intro="No leaf, no fruit, no bird. A sage lost his son here, and the forest has been in mourning ever since.", goal="Find a way through the dead forest")
    L.film("opening",
           ("hanuman", [0.5, 0.5, 0.6], [0.5, 0.45, 0.9], "Valmiki, Kishkindha Kanda 48", "They searched the Vindhya hills, cave by cave and ravine by ravine. Laghu counted the days with knots in a string. Eighteen knots. Nineteen. Nothing."))
    for q in [(2, 9, 6), (4, -9, 4), (6, 8, -6)]:
        L.build("pillar", *q, 0.6, 0.8)
    L.build("hut", 4, 10, 5, -1.3, 0.9)
    L.lamp("edge", "The Edge of the Dead Wood", 0, 5, 2)
    L.lamp("hearth", "The Cold Hearth", 3, 5, -4)
    L.lamp("thorn", "Before the Thorns", 5, 5, -4)
    L.talk("knots", "laghu", 0, [
        ("laghu", "Twenty knots. That is ten left, prince. I tied them small, so it looks like less."),
        ("jambavan", "The sage Kandu lived here. His boy was ten years old when the forest took him. So he took the forest."),
        ("angada", "A father cursed all of this?"),
        ("jambavan", "Every tree, child. Grief is a big thing to leave lying about."),
        ("?", [["Then we walk quietly.", "jambavan", "Yes. That is the right way to walk here."], ["Can it be undone?", "jambavan", "Not by us. But one could light a fire in it."]]),
    ], calls="Angada, look at the trees. There is something wrong with the trees.", others=[("jambavan", -2.4, 2.2)])
    L.leave("jambavan")
    L.card("kandu", "Kandu's Curse", "Valmiki", "Kishkindha Kanda 48", "South of the Vindhya the searchers come to a land without water, where trees have neither leaves nor fruit, and no deer, elephant or bird can live. Valmiki tells why: the great sage Kandu lost his ten year old son in that forest, and in his anger he cursed it.\n\nNobody in the poem lifts the curse. The hearth in this level is ours.", "search", [0.3, 0.5, 0.6])
    L.ally("laghu")
    L.step("reach", "hut", "Somebody Lived Here", 4, "Look for shelter among the dead trees", done=("A hearth", "Clean stones, a broom, a very small bow leaning at the door. Nobody has touched them for years. Around the ashes, things are sleeping."))
    L.fight("sleepers", "The Hungry Ones", 4, "ghoul ghoul ghoul ghoul", "Drive the ghouls from the hearth", done=("They crawl back under the roots", "They do not like the hearth, even cold."))
    L.step("carry", "wood", "Dry Wood", 4, "Gather dry wood for the sage's hearth", items=[L.at(3, -3, 3), L.at(3, 4, 0), L.at(5, -3, -2), L.at(5, 2, 4)], to=[L.at(4, 0, 3) + [0]], what="timber", name="Dry wood", makes="pyre", pace=0.75,
           done=("Four arms full", "There is no shortage of dead wood here."))
    L.step("defend", "guard_fire", "The First Spark", 4, "Keep the ghouls off while the wood catches", at=L.at(4, 0, 3), what="hut", name="The hearth", hp=260, every=18, begin="Strike a spark",
           waves=[L.wave(4, "ghoul ghoul", 10, 40), L.wave(4, "ghoul ghoul ghoul", 10, 100), L.wave(4, "ghoul ghoul warrior ghoul", 10, 10)], lost="The hearth is scattered. Pile it up again",
           done=("A thread of smoke", "Then a little light, about as big as a boy's hand."))
    L.stand("nila", 4, 4, 1)
    L.step("gift", "agni", "The Fire in the Wood", 4, "Pray at the hearth", area=L.at(4, 0, 4.5) + [5], gives="agni", says="Nobody has asked me in for a very long time. I had almost forgotten this house.", sky={"time": "dusk", "weather": "clouds"},
           done=("Agni's fire", "Nila, the fire god's own son, is so proud that he forgets to boast."))
    L.leave("nila")
    L.step("marks", "thorns", "The Wall of Thorns", 5, "Burn the thorns off the path", what="thorns", by="agni", marks=[L.at(5, -2, 4), L.at(5, 2, 7), L.at(5, 5, 2)], guards=L.foes(5, "ghoul ghoul ghoul", 6), clear=[L.at(5) + [8]],
           intro="They have grown over the road like fingers over a face.", done=("The road is open", "Behind the thorns there are tracks, each as long as a boat."))
    L.fight("clearing", "Fire in the Dark", 6, "ghoul ghoul ghoul ghoul ghoul brute", "Beat back the ghouls with your burning weapon", sky={"time": "night", "weather": "mist"},
            done=("Then it is quiet", "Too quiet. Even the ghouls are running, and not from you."))
    L.ending("One Lit Window", "Behind them, for the first time in years, there is a light in the dead forest. In front of them something very large turns over in its sleep.")
    L.temples((2, "court_wall_broken"), (3, "round_ruin", 0.8), (4, "hero_stone", 1.2), (6, "temple_red"), (1, "doorway"))
    return L


@level
def great_asura():
    L = Level("c2_20_asura", 20, 2, "The Great Asura", [(0, 0, 7), (-10, 18, 6), (4, 34, 8), (12, 52, 6), (0, 78, 13)],
              realm="cursed", sky=("evening", "clouds"), source="Valmiki, Kishkindha Kanda 48", gift="agni",
              intro="It sleeps among the dead trees like a hill that somebody forgot.", goal="Find out what lives here")
    L.lamp("camp", "The Dead Camp", 0, 5, 2)
    L.lamp("before", "Among the Uprooted Trees", 3, 5, -3)
    L.d["fallen"] += [L.at(2, -6, 4), L.at(3, -5, 3), L.at(1, 5, 2)]
    L.d["stakes"] = [L.at(2, 5, 5), L.at(3, 5, 4)]
    L.talk("ravana_q", "chapala", 0, [
        ("chapala", "Something taller than a house. It pulled up nine trees to make its bed."),
        ("laghu", "Is it him? Is it Ravana?"),
        ("angada", "..."),
        ("chapala", "Prince? You have gone very quiet."),
        ("?", [["If it is him, he is mine.", "chapala", "I was afraid that you would say that."], ["Keep Laghu back.", "chapala", "I will sit on him if I have to."]]),
    ], calls="Angada. Come and see the tracks.", others=[("laghu", -2, 2.4)])
    L.ally("chapala")
    L.leave("laghu")
    L.fight("servants", "What Follows the Giant", 1, "ghoul ghoul scout ghoul", "Clear the way", done=("They live on what he leaves", "It is not much."))
    L.step("marks", "deadwood", "His Bed of Trees", 2, "Burn the fallen trees out of the way", what="timber", by="agni", marks=[L.at(2, -2, 3), L.at(2, 3, 4), L.at(2, 1, -1)], guards=L.foes(2, "ghoul ghoul brute", 6), clear=[L.at(2) + [9]],
           done=("The bed is burning", "And the sleeper has noticed."))
    L.hazard("rocks", 3, 10, 1.8, 13, when=["done:deadwood", "!done:run"])
    L.step("reach", "run", "It Gets Up", 3, "Go towards it", area=L.at(3, -1, 4) + [5], done=("It stands", "And goes on standing up, for quite some time."))
    L.boss("asura", 4, "Bring down the great asura", lamp="before", ring=14.5)
    L.card("asura", "The Wrong Enemy", "Valmiki", "Kishkindha Kanda 48", "In the dead forest the searchers meet a huge asura, as big as a mountain, who cries \"You are all lost!\" and comes at them with his fist raised. Angada takes him for Ravana and strikes him with the flat of his hand. Blood runs from the asura's mouth, and he falls like a hill.\n\nIt was not Ravana. The poem says that the vanaras searched the forest once more and then sat down under a tree, tired and without hope.", "ravana", [0.4, 0.4, 0.6], when=["stage:won"])
    L.ending("It Was Not Ravana", "Nobody cheers. Laghu ties a knot.")
    L.film("ending",
           ("search", [0.4, 0.5, 0.6], [0.5, 0.5, 0.9], "Valmiki, Kishkindha Kanda 49 and 50", "They went on. The fire left Angada's hands. There were villages without lamps, and rivers full of teeth, and then days without any water at all."),
           ("hanuman", [0.6, 0.3, 0.5], [0.5, 0.4, 0.8], "Valmiki, Kishkindha Kanda 50", "Then birds flew out of a crack in the hill. Hanuman looked at them for a while. Their wings were wet."))
    L.temples((1, "hero_stone"), (2, "terrace_ruin"), (3, "tower_c"), (4, "temple_red"))
    return L


@level
def cave():
    L = Level("c2_25_cave", 25, 2, "Rikshabila Cave", [(0, 0, 6), (8, 16, 0), (0, 32, 7), (-14, 44, 6), (-6, 62, 8), (12, 72, 6), (6, 92, 8)],
              realm="cave", sky=("night", "clear"), source="Valmiki, Kishkindha Kanda 50, and a side story", wide=3.6,
              intro="They walk in a line and hold hands. Nobody says who began it.", goal="Find water in the dark")
    for q in [(2, 7, 4), (2, -7, -2), (4, 8, -4), (4, -8, 3), (6, 7, 5)]:
        L.build("pillar", *q, 0.4, 0.95)
    L.lamp("mouth", "The Mouth of the Cave", 0, 4.5, 2)
    L.lamp("fall", "Where the Roof Came Down", 3, 4.5, -3)
    L.lamp("drip", "The Dripping Hall", 5, 4.5, -3)
    L.talk("wet", "hanuman", 0, [
        ("hanuman", "Those birds were wet, Angada. There is water in there."),
        ("laghu", "There is also dark in there."),
        ("hanuman", "Yes. Quite a lot of it."),
        ("angada", "Take hands. I go first, with the light. If it goes out, stand still and I will come back."),
    ], calls="Here, Angada. Feel the air. It is cool.", others=[("laghu", -2, 2)])
    L.leave("laghu", "hanuman")
    L.card("rikshabila", "The Bear's Hole", "Valmiki", "Kishkindha Kanda 50", "The thirsty searchers see swans, cranes and ducks come out of a cave, dripping wet and red with lotus dust. Hanuman says that there must be water inside. The cave is called Rikshabila, the bear's hole, and it is so dark that they walk holding on to one another for a whole league.", "hanuman", [0.5, 0.5, 0.7])
    L.step("carry", "light1", "The Only Light", 2, "Carry the flame to the first brazier", items=[L.at(0, -2, 4)], to=[L.at(2, 0, 3) + [0]], what="flame", name="The light", makes="flames", fades=26.0, pace=0.95,
           done=("Light", "It is a big room. It would have been better not to know how big."))
    L.fight("eyes", "Things That Live Here", 2, "ghoul ghoul ghoul", "Keep them out of the light", done=("They only come when it burns low", "So it must not burn low."))
    L.step("carry", "light2", "Deeper", 3, "Carry the flame on, before it dies", items=[L.at(2, 0, 1.2)], to=[L.at(3, 0, 3) + [0]], what="flame", name="The light", makes="flames", fades=20.0, pace=0.95,
           done=("The ground shakes", "Behind you somebody shouts two names."))
    L.hazard("rocks", 4, 10, 1.4, 12, when=["done:light2", "!done:stones"])
    L.d["folk"] += [{"at": L.at(4, -1.2, 0.6), "yaw": 80, "look": "runner", "tint": "f0d890", "when": ["done:light2", "!done:twins"], "lies": True},
                    {"at": L.at(4, 1.4, 1.2), "yaw": 250, "look": "runner", "tint": "f0d890", "when": ["done:light2", "!done:twins"], "lies": True}]
    L.step("marks", "stones", "Under the Rock", 4, "Break the fallen rocks off the brothers", what="stone", by="blow", blows=2, marks=[L.at(4, -2, 2), L.at(4, 2, 3), L.at(4, 0, -2)],
           intro="The roof came down on Mainda and Dvivida.", done=("They are alive", "Only just. They are still arguing about who pushed whom."))
    L.step("carry", "herbs", "Sap and Leaf", 4, "Bring healing herbs to the brothers", items=[L.at(5, 3, 2), L.at(5, -3, 3)], to=[L.at(4, 0, 1) + [0]], what="herb", name="Healing herb", pace=0.9,
           each=[["dvivida", "Do him first."], ["mainda", "No. Do him first."]], done=("Both of them, at the same time", "It was the only way to stop the discussion."))
    L.step("defend", "wait", "I Will Not Go Without Them", 4, "Guard the brothers in the dark", at=L.at(4, 0, 1), what="hut", name="Mainda and Dvivida", hp=300, every=18, begin="Stand by them",
           waves=[L.wave(4, "ghoul ghoul ghoul", 9, 30), L.wave(4, "ghoul ghoul ghoul ghoul", 9, 70), L.wave(4, "ghoul brute ghoul", 9, 0)], lost="They are dragged into the dark. You pull them back. Again",
           done=("Mainda opens his eyes", "He frowns. \"Why are there two of you?\""))
    L.step("gift", "twins", "The Riders of the Dawn", 4, "Give thanks", area=L.at(4, 0, 4.5) + [5], gives="ashvins", says="You would not leave our sons. Then you shall not be left alone either.",
           done=("The Ashvins' twin", "The heavenly twins are healers, and the fathers of Mainda and Dvivida."))
    L.card("ashvins", "Two Pairs of Twins", "Valmiki", "Bala Kanda 17", "When the gods sent sons to help Rama, the Ashvins, twin gods who heal and ride before the dawn, became the fathers of Mainda and Dvivida. In the war these two fight side by side in almost every battle.\n\nThe rockfall, and the second Angada, are inventions of this game.", "council", [0.4, 0.5, 0.6])
    L.stand("mainda", 5, 3, 3)
    L.stand("dvivida", 5, 4.6, 1.6)
    L.fight("last", "The Last of the Dark", 6, "ghoul ghoul brute ghoul ghoul", "Fight your way through, two against many", done=("A glow", "At the end of the cave, where there should be nothing at all, there is a golden light."))
    L.ending("Gold", "It is not the sun. It is trees.")
    L.temples((2, "relief_wall"), (4, "carved_base"), (6, "doorway", 1.2), (5, "lion_seated"))
    return L


@level
def golden_grove():
    L = Level("c2_26_golden", 26, 2, "The Golden Grove", [(0, 0, 7), (-10, 16, 6), (2, 34, 8), (16, 46, 7), (4, 64, 8), (-12, 78, 7), (0, 98, 9)],
              realm="golden", sky=("day", "clear"), source="Valmiki, Kishkindha Kanda 50 and 51, and a side story", gift="ashvins", wide=3.4,
              intro="Trees of gold, fish of gold, a palace with nobody in it. Maya built it, and Maya loved tricks.", goal="Find who lives here")
    L.d["ponds"] = [L.at(2, -11, 3) + [5, 0.7], L.at(5, 9, 6) + [5, 0.7]]
    L.build("mandapa", 6, 0, 17, 3.14, 1.2)
    for q in [(1, -6, 3), (3, 7, 3), (4, -8, 2), (4, 8, 2)]:
        L.build("pillar", *q, 0.4, 0.95)
    L.build("elephant_stone", 2, 8, 5, -2.0, 0.9)
    L.lamp("gate", "The Golden Gate", 0, 5, 2)
    L.lamp("pond", "The Pond of Golden Fish", 3, 5, -4)
    L.lamp("steps", "The Steps of the Palace", 5, 5, -4)
    L.talk("maya", "jambavan", 0, [
        ("jambavan", "Do not eat the fruit. It is metal. I have already tried."),
        ("angada", "Who makes a forest out of gold?"),
        ("jambavan", "Maya, the builder of the asuras. He could make water look like floor and floor look like water. He thought that was very funny."),
        ("laghu", "Prince? A moment ago there were two of me."),
    ], calls="Child, come and look at this. Touch nothing.", others=[("laghu", -2, 2)])
    L.leave("laghu", "jambavan")
    L.card("maya", "Maya the Builder", "Valmiki", "Kishkindha Kanda 51", "Inside the cave the searchers find golden trees, lotus pools with golden fish, and palaces of gold and silver. They were made by Maya, the great architect of the asuras. When he fell in love with the nymph Hema, Indra struck him down with his thunderbolt, and the gods gave the place to her.", "kishkindha", [0.5, 0.4, 0.7])
    L.step("alike", "friends", "Which One Is Laghu?", 1, "Find the real Laghu", look="runner", verb="Take his hand", right="His hand is warm, and sticky", wrong="Cold as metal. It was never him!",
           rounds=[{"at": [L.at(1, -3, 2), L.at(1, 0, 4), L.at(1, 3, 2)], "sign": "shadow", "foes": [["ghoul"] + L.at(1, -4, 4), ["ghoul"] + L.at(1, 4, 4)]},
                   {"at": [L.at(1, -4, 0), L.at(1, -2, 4), L.at(1, 2, 4), L.at(1, 4, 0)], "sign": "eyes", "foes": [["warrior"] + L.at(1, -4, 4), ["ghoul"] + L.at(1, 4, 4)]}],
           intro="Three Laghus are waving at you. In this light everything shines. Not everything throws a shadow.", done=("Two found", "\"I told him he was not me,\" says Laghu. \"He told me the same.\""))
    L.step("carry", "plates1", "Two Stones", 2, "Set the golden weights on the plates", items=[L.at(2, -5, -2), L.at(3, 2, 2)], to=[L.at(2, -2, 4) + [0.1], L.at(2, 3, 4) + [0.1]], what="block", name="Golden weight", pace=0.65,
           intro="Two plates in the floor. The door only listens when both of them are pressed.", done=("The door opens", "It opens towards you, which nobody expected."))
    L.fight("guards", "Hollow Guards", 3, "warrior archer warrior warrior", "Break the hollow guards", done=("There is nobody inside the armour", "There never was."))
    L.step("marks", "leaves", "The Bridge That Hides", 4, "Collect the golden leaves", what="plate", marks=[L.at(4, -4, 2), L.at(4, 4, 2), L.at(4, 0, 5), L.at(5, 2, -3), L.at(5, -3, 2)], done=("Five leaves, five notes", "Together they are a tune. Somewhere a stone slides."))
    L.step("alike", "door", "The Right Door", 5, "Choose the real chest", look="chest", verb="Open it", right="It opens, and it is full of maps", wrong="Teeth!", rounds=[{"at": [L.at(5, -3, 3), L.at(5, 0, 4), L.at(5, 3, 3)], "sign": "shadow", "foes": [["ghoul"] + L.at(5, -4, 1), ["brute"] + L.at(5, 4, 1)]}],
           done=("A drawing of the palace", "At its heart sits a statue, with a crown and no eyes."))
    L.stand("svayamprabha", 6, 0, 4)
    L.talk("host", "svayamprabha", 6, [
        ("svayamprabha", "Sit down. All of you. When did you last eat?"),
        ("angada", "Who are you?"),
        ("svayamprabha", "Svayamprabha. I keep this house for my friend Hema. And who are you, that you carry two shadows?"),
        ("angada", "I am the son of Vali. He was king of Kishkindha. He is dead. He was shot from behind a tree while he was fighting his brother, and I serve the men who did it."),
        ("svayamprabha", "Have you ever said that aloud before?"),
        ("angada", "No."),
        ("svayamprabha", "Then eat something first. It weighs a great deal."),
    ], place=False, title="The Keeper of the House", calls="Come closer. I do not bite, and the food is real.")
    L.card("svayamprabha", "Svayamprabha", "Valmiki", "Kishkindha Kanda 51 and 52", "Her name means \"she who shines by herself\". She is an ascetic dressed in deerskin, bright with the power of her long prayers. She feeds the starving vanaras and asks for their story.\n\nNobody who enters this cave can leave it alive by his own strength. She takes them out, with their eyes covered.", "search", [0.6, 0.5, 0.5])
    L.ending("The Keeper of the House", "She feeds them all. When they thank her, she says that there is just one difficulty about leaving.")
    L.temples((1, "doorway"), (2, "tank"), (3, "carved_base"), (4, "tower_a"), (5, "lion_seated", 1.2), (6, "stone_temple"))
    return L


@level
def guardian():
    L = Level("c2_28_guardian", 28, 2, "The Golden Guardian", [(0, 0, 8), (10, 18, 6), (-2, 34, 8), (-12, 50, 6), (0, 76, 13)],
              realm="golden", sky=("evening", "clear"), source="Side story, around Valmiki, Kishkindha Kanda 51", gift="ashvins", wide=3.4,
              intro="As the party leaves, the last statue turns its head. It is looking at Angada.", goal="Leave the golden palace")
    for q in [(0, -7, 4), (0, 7, 4), (2, 8, 2), (2, -8, 2), (3, -6, 3)]:
        L.build("pillar", *q, 0.4, 0.95)
    L.lamp("hall", "Svayamprabha's Hall", 0, 5, 2)
    L.lamp("door", "The Door Without a Handle", 3, 5, -3)
    L.talk("indra", "svayamprabha", 0, [
        ("svayamprabha", "The difficulty is Maya's last statue. He made it on the day he died."),
        ("angada", "What does it guard?"),
        ("svayamprabha", "Nothing. It waits. Indra killed its maker with a thunderbolt, and it has been waiting ever since for somebody of Indra's blood."),
        ("?", [["Then I will stay behind.", "svayamprabha", "It would follow you. Better here, where nobody else can be hurt."], ["Good. I am tired of walking.", "svayamprabha", "You are your father's son. That was not only praise."]]),
    ], calls="Son of Vali. Before you go, a word.")
    L.step("marks", "seals", "Maya's Seals", 1, "Break the four seals on the door", what="jar", by="blow", blows=1, marks=[L.at(1, -3, 1), L.at(1, 3, 1), L.at(1, -1, 4), L.at(1, 2, -3)], guards=L.foes(1, "warrior scout", 5), done=("Gold dust", "Inside every jar there was a small golden bird, asleep."))
    L.fight("court", "The Hollow Court", 2, "warrior warrior archer brute archer", "Break the hollow court. Use your twin", done=("They fall like pans", "The echo goes on much longer than it should."))
    L.step("carry", "boulders", "Something Heavy", 3, "Roll the stones clear of the door", items=[L.at(3, -3, 2), L.at(3, 3, 1)], to=[L.at(2, -5, 5) + [0], L.at(2, 5, 5) + [0]], what="stone", name="Great stone", pace=0.55, done=("Heavier than anything you have lifted", "And yet you lifted it. Interesting."))
    L.boss("guardian", 4, "Bring down the Golden Guardian", lamp="door", ring=14.5, burnt=0)
    L.card("mayadeath", "The Thunderbolt", "Valmiki", "Kishkindha Kanda 51", "Svayamprabha tells the vanaras why the golden palace stands empty. Maya loved the nymph Hema, who belonged to the court of Indra. Indra came with his thunderbolt and killed him. Brahma then gave the forest, the palace and all its gold to Hema.\n\nThe statue that waited for Indra's grandson is an invention of this game.", "council", [0.5, 0.3, 0.5], when=["stage:won"])
    L.ending("Two Angadas Bow", "The twin bows to him, and fades. Angada lifts the statue's fallen head over his own and throws it as far as he can. He did not know that he could do that.")
    L.film("ending",
           ("search", [0.6, 0.4, 0.5], [0.5, 0.5, 0.9], "Valmiki, Kishkindha Kanda 52 and 53", "They covered their eyes, and Svayamprabha led them out. When they looked again they saw the southern ocean. And the trees were in flower. The month was long over."),
           ("angada", [0.5, 0.45, 0.4], [0.5, 0.5, 0.8], "Valmiki, Kishkindha Kanda 53 to 55", "Angada sat down on the shore. Sugriva would never spare a son of Vali who came home with empty hands, he said. He would rather fast to death here. One by one, weeping, the others sat down beside him."))
    L.temples((0, "doorway"), (1, "lion_seated", 1.2), (2, "stone_temple"), (3, "carved_base"), (4, "tower_b"))
    return L


@level
def sampati():
    L = Level("c2_31_sampati", 31, 2, "Sampati's Cliff", [(0, 0, 8), (12, 16, 0), (18, 34, 7), (4, 48, 7), (10, 68, 9), (-6, 82, 7), (-14, 60, 8)],
              realm="shore", sky=("evening", "clouds"), source="Valmiki, Kishkindha Kanda 56 to 63, and a side story",
              intro="They have sat down to die. Something very old looks down at them from the cliff, and sees dinner.", goal="Speak with the old vulture")
    L.d["hills"] += [L.at(4, 3, 16) + [11, 7.5], L.at(4, 4, 18) + [6.5, 5]]
    L.keep.append(L.at(4, 3, 17) + [11])
    L.build("pillar", 2, 7, 2, 0.5, 0.85)
    L.build("wall", 3, -9, -3, 0.9, 0.7)
    L.lamp("fast", "The Fasting Ground", 0, 5, 2)
    L.lamp("cliff", "The Foot of the Cliff", 4, 6, -5)
    L.folk(0, "runner:c0a070 chapala:e8703c runner:f0d890 runner:d8b080", 5.2, turn=200, arc=150, when=["!done:cliff_top"])
    L.talk("fast", "hanuman", 0, [
        ("hanuman", "Get up, Angada."),
        ("angada", "Sugriva sealed his own brother in a cave. What will he do to me? I was only named prince because Rama asked."),
        ("hanuman", "You think he will kill you. I think he will be ashamed all his life if he loses you as well."),
        ("angada", "Then tell him that I sat here. Tell my mother gently. She has nobody else."),
        ("?", [["Jatayu was luckier. He died fighting for Sita.", "hanuman", "Hush. Did you hear that? Somebody up there cried out."], ["Even an old vulture did more for Rama than I did.", "hanuman", "Hush. Did you hear that? Somebody up there cried out."]]),
    ], calls="Angada. You have been sitting for two days.")
    L.card("fasting", "Angada Sits Down", "Valmiki", "Kishkindha Kanda 53 to 55", "When the month is over, it is Angada who loses hope. He says that Sugriva is cruel and has never forgiven him for being Vali's son. Hanuman argues with him, praises Sugriva and even tries to divide the others from him. It does not help.\n\nThey all sit down on the darbha grass facing east, resolved to fast to death. It is the lowest point of Angada's story, and Valmiki does not hide it.", "angada", [0.5, 0.5, 0.6])
    L.step("reach", "cliff_top", "The Voice on the Cliff", 4, "Climb the cliff to the voice", high=7.0, area=L.at(4, 3, 17) + [9], entry=L.at(4, 0, 5),
           done=("Sampati", "He is as old as the hills he sits on, and he has no wings. Only what the sun left of them."))
    L.stand("sampati", 4, 1, 2)
    L.talk("brother", "sampati", 4, [
        ("sampati", "Say that name again. Who spoke of Jatayu?"),
        ("angada", "I did. He fought Ravana to save Sita. He died for it."),
        ("sampati", "He was my little brother. We flew at the sun together once, two young fools. When he fainted I spread my wings over him. That is where they went, my wings."),
        ("angada", "I am sorry. He was brave to the end."),
        ("sampati", "He was always the brave one. Give me your shoulder, vanara. I must go down to the water and mourn him, and I cannot fly."),
    ], place=False, title="Jatayu's Brother")
    L.escort("down", "Down to the Water", 4, 6, "Bring Sampati down to the sea", "sampati", hp=170, pace=2.4, waves=[(0.25, 5, "warrior scout scout"), (0.65, 6, "warrior archer brute")],
             intro="Raiders have seen the old bird. A vulture king's feathers fetch a price, even burnt.", asks="Slowly. My feet were never meant for this.", thanks="Water for my brother. Now let me look at the sea.", danger="Thieves! In my day I would have eaten you!",
             sky={"time": "dusk", "weather": "clear"}, done=("He pours the water himself", "He says his brother's name into the sea, the way one says it to somebody asleep."))
    L.step("defend", "stand_up", "They Get Up Again", 6, "Defend Sampati with your people", at=L.at(6, 0, 2), what="stone", name="Sampati's rock", hp=300, every=20, begin="Call the others to their feet",
           waves=[L.wave(6, "warrior scout archer", 11, 30), L.wave(6, "brute scout warrior scout", 11, 80), L.wave(6, "warrior warrior brute archer archer", 11, 10)], lost="They reach the rock. You throw them back. Again",
           done=("The starving have won a battle", "They look at one another as if they had just woken up."))
    L.stand("sampati", 6, 2, 3)
    L.talk("sees", "sampati", 6, [
        ("sampati", "Now I will do something for my brother. I can no longer fly. But vultures see. Be quiet, all of you."),
        ("sampati", "Water. A hundred yojanas of water. An island. A city of gold on a hill. A garden of ashoka trees."),
        ("sampati", "And a woman under one of them, in yellow silk, thin as the new moon. She is alive."),
        ("laghu", "Your wings! Look at your wings!"),
        ("sampati", "Ah. He told me, the sage, long ago. When you have helped Rama's messengers, he said, they will grow again."),
    ], place=False, title="A Hundred Yojanas", others=[("laghu", -2, 2)], sky={"time": "morning", "weather": "clear"})
    L.card("sampati", "Wings Near the Sun", "Valmiki", "Kishkindha Kanda 58 to 63", "Sampati and Jatayu once raced to the sun. Jatayu grew weak, and Sampati covered him with his own wings, which burned away. He fell on the Vindhya and lived there for ages without flying.\n\nA sage had promised him that his wings would grow again on the day he told Rama's messengers where Sita was. In the middle of his story, while the vanaras watch, red feathers begin to sprout.", "jatayu", [0.6, 0.5, 0.7])
    L.ending("She Is Alive", "Alive. Nobody fasts any more. There is only one difficulty, and it is a hundred yojanas wide.")
    L.temples((2, "shrine_carved"), (3, "hero_stone"), (5, "terrace_ruin"), (0, "rock_peak"))
    return L


@level
def leap():
    L = Level("c2_32_leap", 32, 2, "Who Can Leap?", [(0, 0, 9), (14, 16, 7), (6, 36, 8), (-12, 50, 7), (0, 70, 8), (12, 90, 9)],
              realm="shore", sky=("morning", "clear"), source="Valmiki, Kishkindha Kanda 64 to 67",
              intro="The sea has no far side. Each of them says how far he can jump, and each number is too small.", goal="Find out who can cross the sea")
    L.rise(5, 6, 24, 7)
    L.d["hills"] += [L.at(1, 12, 6) + [6, 4.5], L.at(2, 12, 2) + [6, 5], L.at(3, -11, 4) + [6, 5]]
    L.build("arch", 4, 0, 0, 0.2, 1.1)
    L.build("pillar", 2, -8, 2, 0.5, 0.9)
    L.build("pillar", 3, 6, 5, 0.5, 0.9)
    L.lamp("shore", "The Edge of the World", 0, 6, 2)
    L.lamp("cliffs", "The Leaping Stones", 3, 5, -4)
    L.folk(0, "runner:c0a070 chapala:e8703c runner:f0d890 runner:f0d890 chapala", 6.5, turn=190, arc=170)
    L.talk("count", "jambavan", 0, [
        ("jambavan", "Well? How far can each of you jump?"),
        ("nila", "Thirty yojanas. On a good day."),
        ("laghu", "Across that puddle. Twice."),
        ("jambavan", "I walked round the whole world once, when it was new. Now I could do ninety. Ninety is not a hundred."),
        ("angada", "I can do a hundred. I am not sure that I can do it back again."),
        ("jambavan", "Show me."),
    ], calls="Come here, all of you. Let us count.", others=[("nila", -2.4, 2.4), ("laghu", -3.6, 0.4)])
    L.card("howfar", "How Far Can You Leap?", "Valmiki", "Kishkindha Kanda 65", "One after another the heroes name a number. Gaja ten yojanas, Gavaksha twenty, Gandhamadana fifty, Mainda sixty, Dvivida seventy, Sushena eighty. Old Jambavan says ninety.\n\nAngada says a hundred, and then, honestly: \"but whether I have the strength to come back, I do not know.\"", "council", [0.5, 0.5, 0.8])
    L.step("marks", "leaps1", "The First Leaps", 1, "Take the leaping stones in time", what="garland", secs=30, begin="Leap", marks=[L.at(1, 4, 3), L.at(1, 0, 7), L.at(2, 4, -5), L.at(2, -2, 0), L.at(2, 2, 6), L.at(3, 8, -3), L.at(3, 0, 0)],
           late="Too slow. The sea would have you by now. Again", done=("Fifty yojanas, at least", "Laghu has stopped counting. He is only staring."))
    L.step("marks", "leaps2", "The Great Leaps", 3, "Take the high leaps in time", what="garland", secs=34, begin="Leap", marks=[L.at(3, 5, 4), L.at(4, -4, -4), L.at(4, 0, 4), L.at(4, 5, 8), L.at(5, -4, -5), L.at(5, 0, 0), L.at(5, 4, 5)],
           late="Too slow. Again", done=("A hundred", "You could do it. You know now that you could. There, but perhaps not back."))
    L.stand("jambavan", 5, 2, 3)
    L.stand("hanuman", 5, -5, 5)
    L.talk("root", "jambavan", 5, [
        ("jambavan", "Yes. You can do it. And you will not go."),
        ("angada", "What?"),
        ("jambavan", "You are the root of this tree, child. One waters the root. One does not throw it into the sea."),
        ("?", [["Then we have lost.", "jambavan", "No. Look behind you."], ["Who else is there?", "jambavan", "Look behind you."]]),
        ("jambavan", "Hanuman. Why do you sit there and say nothing? You jumped at the sun when you were a baby. You are the Wind's own son."),
        ("hanuman", "I had forgotten."),
        ("jambavan", "I know. That is what old bears are for."),
        ("angada", "Go, Hanuman. We will stand on one leg until you come back, if that helps."),
        ("hanuman", "It will help, prince. More than you think."),
    ], place=False, title="The Root of the Tree", calls="Enough, child. Come here.")
    L.card("root", "The Root of the Tree", "Valmiki", "Kishkindha Kanda 65 and 66", "Jambavan tells Angada that he could leap a thousand yojanas and come back, but that he is their lord, and a lord is to be protected like a wife. \"You are the root of this work. While the root is sound, the fruit will come.\"\n\nThen he goes to Hanuman, who has been sitting apart in silence, and reminds him who he is. Hanuman begins to grow.", "hanuman", [0.5, 0.5, 0.6])
    L.ending("Hanuman Begins to Grow", "Angada steps back. It is the hardest thing that he has done so far.", kicker="End of Chapter Two")
    L.film("ending",
           ("hanuman", [0.5, 0.55, 0.45], [0.5, 0.45, 0.95], "Valmiki, Kishkindha Kanda 67", "He grew until the flowers fell from the trees around him. He climbed Mahendra hill, and the hill groaned. \"I will go,\" he said, \"as an arrow goes from Rama's bow.\""),
           ("search", [0.3, 0.4, 0.5], [0.5, 0.4, 0.8], "Valmiki, Sundara Kanda 1", "And then the rock was empty, and there was a small dark dot over the sea. And there was nothing left for Angada to do but the thing that he was worst at. Wait."))
    L.temples((0, "lamp_tower"), (2, "terrace_ruin"), (3, "rock_peak"), (4, "hill_shrine"))
    return L
