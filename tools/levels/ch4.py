"""Chapter 4, The Bridge: an army builds a road across the sea in five days."""
from kit import level, Level, MAHENDRA, LANKA, r1
import moments

PIER = [(0, 0, 8), (0, 20, 6), (3, 38, 8), (-3, 56, 7), (0, 76, 9)]


def span(L, wide=17, more=22, ends=None, last=1.2, side=0.6, narrow=4.6):
    """The bridge: a road of stones, narrow between the piers, wider where there is fighting,
    with the sea on both sides. ends: what lies at its far end, [[x, z, half as wide], ...]."""
    zs = [w[1] for w in L.way]
    road = [[0, zs[0] - 100, 5.5], [0, zs[0] - 13, 5.5]]
    for a, b in zip(L.way, L.way[1:] + [None]):
        road.append([a[0], a[1], a[2] + (side if b else last)])
        if b:
            road.append([r1((a[0] + b[0]) / 2), r1((a[1] + b[1]) / 2), narrow])
    L.d["land"] = {"middle": [0, (min(zs) + max(zs)) / 2], "half": [wide, (max(zs) - min(zs)) / 2 + more], "road": road + (ends or [])}
    L.d["scatter_hills"] = False


@level
def message():
    L = Level("c4_50_message", 50, 4, "Ravana's Messenger", [(0, 0, 9), (14, 16, 7), (2, 34, 9), (-14, 46, 7), (4, 62, 8)],
              realm="shore", sky=("day", "clear"), source="Valmiki's Ramayana, Yuddha Kanda 20 and 24, and later tradition",
              intro="The host of the vanaras has reached the southern sea. Above it a green bird is circling, and it speaks with the voice of Ravana.", goal="Catch Ravana's messenger")
    L.film("opening",
           ("kishkindha", [0.5, 0.5, 0.6], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 4", "The host marched south, and the earth shook. Rama rode on the shoulders of Hanuman, and Lakshmana on the shoulders of Angada. So the son of Vali carried the brother of the man who had killed his father, and he did not once let him stumble."),
           ("council", [0.55, 0.45, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 17 to 19", "On the shore Vibhishana came to them out of the sky. He had told his brother Ravana to give back Sita, and he had been driven out. Many mistrusted him. \"Whoever comes to me for refuge is safe,\" said Rama. \"Even if it were Ravana himself.\""))
    L.build("hut", 0, 12, 5, -1.8, 0.95)
    L.build("hut", 2, -13, 5, 1.6, 0.95)
    L.build("hut", 4, 12, 3, -1.6, 0.95)
    L.lamp("camp", "The Army's Camp", 0, 6, 1)
    L.lamp("ropes", "The Guard Post", 3, 5, -4)
    L.folk(0, "runner:c0a070 chapala:e8703c jambavan:c8a080 runner:f0d890", 7, turn=200, arc=230)
    L.folk(2, "runner chapala runner:d8b080 jambavan runner:b8a0c8", 7.6, turn=40, arc=250)
    L.talk("bird", "sugriva", 0, [
        ("sugriva", "Hear it, Angada. Ravana sends me his friendship, through the beak of a bird."),
        ("shuka", "Sugriva, king of the vanaras! Ravana has done you no wrong! What is Rama's wife to you? Take your army and go home!"),
        ("sugriva", "Tell your master this. He is no friend of mine, and no kin. He is Rama's enemy, and so he is mine. Neither sea nor sky will hide him."),
        ("angada", "My king, that is no envoy. He has been counting our ranks. I know that voice."),
        ("sugriva", "Then bring him down."),
    ], calls="Angada! Come and hear what Ravana dares to send me!")
    L.leave("sugriva")
    L.card("envoy", "No Envoy, but a Spy", "Valmiki's Ramayana", "Yuddha Kanda 20 and 24", "Ravana sends Shuka in the shape of a bird to win Sugriva over. The vanaras leap up, pull him from the sky and beat him. He cries out that an envoy may not be killed, and Rama has them stop.\n\nLater it is Angada who says that this is no envoy: he has been counting the army. So he stays tied up until the bridge is finished, and then Rama lets him go.", "shuka", [0.5, 0.5, 0.6])
    L.step("chase", "bird", "A Green Bird", 1, "Leap up and bring the green bird down", at=L.at(1), kind="scout", bird=True, who="Shuka", pace=5.2, blows=3, path=L.road(1, 4)[1:] + L.road(4, 0), says="I am an envoy! It is a sin to strike an envoy!",
           away="He circles, and comes back to count the ranks again", done=("The bird falls", "Where it struck the earth, a man is kneeling. You know his face."))
    L.stand("shuka", 2, 0, 3)
    L.step("defend", "crowd", "The Law of Envoys", 2, "Protect Shuka", at=L.at(2, 0, 3), what="hut", name="Shuka", hp=300, every=20, begin="Stand in front of him",
           intro="The army remembers the grove of lamps, and wants his blood. And arrows are flying at him from the side of Lanka.", waves=[L.wave(2, "scout scout archer", 9.5, 40), L.wave(2, "archer warrior scout archer", 9.5, 80), L.wave(2, "warrior sorcerer archer", 9.5, 10)], lost="He is wounded. You pull him behind you. Again",
           done=("His own people came to kill him", "He looks at the arrows in the sand. Every one of them bears Ravana's mark."))
    L.stand("rama", 2, -3, 4)
    L.talk("mercy", "rama", 2, [
        ("rama", "Is he wounded?"),
        ("angada", "He burned the grove of lamps, my lord. He sold our lives to Ravana. The host asks for his death."),
        ("rama", "He came with another's words in his mouth, and such a one is not to be killed. Loose his wings. Keep him under guard until we have crossed, and let him eat what you eat."),
        ("angada", "My lord, he is our enemy."),
        ("rama", "He is, and he is afraid, and he is in my hands. What a man does then, Angada, is the whole of dharma."),
    ], place=False, title="Rama")
    L.leave("rama")
    L.step("carry", "bread", "The Prisoner", 3, "Bring food and water to the guard post", items=[L.at(2, 4, -3), L.at(4, -3, -3)], to=[L.at(3, 0, 2) + [0]], what="meal", name="Food and water", pace=0.85, sky={"time": "night", "weather": "clear"}, done=("He eats", "He gives thanks before he does so, in the words of a priest. Then he seems to remember what he is."))
    L.stand("shuka", 3, 1.5, 3.5)
    L.talk("night", "shuka", 3, [
        ("shuka", "You could have stepped aside today, and let them kill me."),
        ("angada", "I could have."),
        ("shuka", "I was a man of prayer. The sage Agastya came to eat in my house. A rakshasa put on my wife's face, and set forbidden meat before him. For that he cursed me to be what you see."),
        ("angada", "Who was the rakshasa?"),
        ("shuka", "Vajradamshtra. He has teeth like diamonds. He laughed. My wife died that winter, alone. I have never spoken of it to anyone."),
        ("shuka", "The sage took pity on me. When you have seen Rama, he said, the curse will end. Today I saw Rama. And look at me."),
        ("?", [["Perhaps it is not enough to see him.", "shuka", "What else is there?"], ["To do what he would do.", "shuka", "...You are very young, son of Vali, to say such a thing to me."]]),
    ], place=False, title="What Shuka Told by Night")
    L.card("shukacurse", "How Shuka Was Cursed", "Later tradition", "Adhyatma Ramayana, Yuddha Kanda", "Shuka, the story goes, was a forest sage. The rakshasa Vajradamshtra hated him. When the sage Agastya came to eat, the rakshasa took on a false shape and had meat put into the food. Agastya cursed his host to become a rakshasa, and then, learning the truth, set an end to it: when he had seen Rama and spoken well of him to Ravana, he would be free.", "shuka", [0.3, 0.5, 0.5])
    L.ending("The Watch by the Prisoner", "Angada keeps the watch himself until morning. No one, of either army, comes near the hut.")
    L.temples((0, "lamp_tower"), (1, "shrine_carved"), (2, "relief_wall"), (3, "terrace_ruin"))
    return L


@level
def anger():
    L = Level("c4_52_anger", 52, 4, "Rama and the Ocean", [(-6, 0, 8), (-8, 20, 7), (4, 36, 8), (16, 50, 7), (10, 68, 8), (-3, 86, 10)],
              realm="shore", sky=("evening", "clouds"), source="Valmiki's Ramayana, Yuddha Kanda 21 and 22",
              intro="For three days and three nights Rama has lain on the shore, fasting, and prayed to the Ocean to let him pass. The Ocean has not answered.", goal="Move the camp to high ground")
    L.film("opening", ("search", [0.5, 0.6, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 21", "He spread sacred grass on the sand and lay down with his arm beneath his head, facing the sea, and he kept silence. One night passed, and a second, and a third. On the fourth morning Rama stood up, and his eyes were red."))
    L.coast(-20)
    L.rise(5, 3.6, 20, 8) # the last dune stands over the open sea, and the water comes up round it
    L.rise(3, 4, 26, 6)
    L.build("hut", 1, 11, 3, -1.5, 0.9)
    L.build("hut", 2, -11, 5, 1.4, 0.9)
    L.lamp("grass", "The Bed of Grass", 0, 6, 1)
    L.lamp("dune", "The High Dune", 3, 5, -4)
    L.stand("lakshmana", 0, -2.5, 2.5)
    L.talk("bow", "rama", 0, [
        ("rama", "Lakshmana. Bring me my bow."),
        ("lakshmana", "Brother, there is no sea that you could not burn. But think of all that lives in it."),
        ("rama", "The world takes gentleness for weakness. I have asked, and he scorns me. I will dry up this ocean to its bed, and the vanaras shall cross it on foot."),
        ("angada", "My lord! There are children by the water, and the wounded. The waves will take them first."),
        ("rama", "Then go, Angada. I shall not loose while one of them is in danger. But go quickly. My anger is hard to hold."),
    ], calls="Stand back from me, Angada.")
    L.tide(-0.6, 25, when=["said:bow"])
    L.tide(0.7, 40, when=["done:huts"])
    L.tide(2.6, 40, when=["done:down"])
    L.hazard("lightning", 1, 18, 2.4, 12, when=["said:bow", "!done:top"])
    L.hazard("lightning", 3, 16, 2.4, 12, when=["done:huts", "!done:top"])
    L.step("marks", "huts", "The Sleeping Camp", 1, "Wake the sleeping vanaras", what="sleepers", stays=0.8, marks=[L.at(1, -3, 3), L.at(1, 4, 0), L.at(2, -3, 3), L.at(2, 3, 2)], sky={"time": "dusk", "weather": "monsoon"}, each=[["Sleeper", "My prince! What is that light?"], ["Cook", "The sea is burning! Run!"], ["Old bear", "My brother is still asleep! Wake him!"], ["Laghu", "Is it Ravana? Are they upon us?"]],
           done=("They run", "Behind them the sea rises like a wall, and the sky goes dark at noon."))
    L.escort("down", "The Healer and His Herbs", 2, 3, "Escort Sushena up the dune", "healer", hp=190, pace=3.0, waves=[(0.5, 3, "scout warrior scout")], intro="Sushena, Tara's father, will not leave the herbs that may save an army.", asks="I can walk, child of my child. Carry the herbs. There are lives in that basket.", thanks="Not one leaf is wet. Remember this basket, Angada. One day we shall need it.", danger="Raiders! Even now, with the sea on fire!",
             done=("The healer is safe", "He sits down with the basket upon his knees, and begins to count the bandages."))
    L.step("carry", "whales", "Stranded by the Tide", 4, "Carry the stranded turtles to the pool", items=[L.at(4, -4, 1), L.at(4, 4, 2), L.at(4, 0, -3)], to=[L.at(4, 0, 5) + [0]], what="turtle", name="A sea turtle", pace=0.7, intro="The sea is drawing back in fear, and has left its own creatures on the sand.", done=("They let you carry them", "Whales and serpents and all the creatures of the deep are fleeing from one drawn bow."))
    L.step("reach", "top", "Before the Bow", 5, "Run to the top of the dune", done=("The shore is empty", "No one is left beside the water. Rama has kept his word, and waited. Now he lifts his bow."))
    L.stand("rama", 5, -3, 3)
    L.stand("lakshmana", 5, -5, 1.5)
    # the Ocean rises in the closing film, and only there
    L.d["tasks"][-1].setdefault("clear", []).extend([L.at(5, -13, k) + [8] for k in (-12, 0, 12)]) # no trees between them and the sea
    L.card("ocean", "The Ocean Speaks", "Valmiki's Ramayana", "Yuddha Kanda 21 and 22", "For three nights Rama waits on a bed of grass. Then he strings his bow, and the sea begins to smoke and boil. The Ocean himself rises, dark as a beryl, wearing red garlands and jewels. It is my nature, he says, to be deep and not to be crossed.\n\nHe tells Rama about Nala, son of Vishvakarma, who has his father's gift, and promises to bear what Nala builds. Nala says modestly that it is all true, but that nobody had asked him.", "council", [0.4, 0.5, 0.6], when=["stage:won"])
    L.ending("A Bridge to Lanka", "A hundred thousand vanaras run shouting into the forest. They will throw a road across the sea.")
    L.temples((2, "tower_a"), (3, "hero_stone", 1.2), (4, "steps"), (0, "temple_red"))
    moments.ocean(lambda cast, shots, **k: L.epilogue(5, cast, shots, turn=-90, dx=-5, **k))
    return L


@level
def quarry():
    L = Level("c4_53_quarry", 53, 4, "Mountains for the Bridge", [(0, 0, 8), (14, 16, 7), (4, 34, 9), (-14, 46, 8), (-4, 66, 8), (12, 78, 9)],
              realm="quarry", sky=("morning", "clear"), source="Valmiki's Ramayana, Yuddha Kanda 22, and a side story", intro="A hundred yojanas of sea lie before them. The vanaras are tearing up mountains to fill it.", goal="Bring stones for the bridge")
    L.build("pillar_carved", 4, -6, 4, 0.2, 0.9)
    L.build("pillar_carved", 4, 6, 5, 0.6, 0.9)
    L.build("arch", 1, 0, 0, 0.6, 1.1)
    L.build("wall", 2, 11, 4, 1.3, 0.8)
    L.lamp("quarry", "The Quarry Gate", 0, 6, 2)
    L.lamp("shrine", "The Fallen Shrine", 4, 5, -5)
    L.folk(0, "jambavan:c8a080 runner:c0a070 runner:c8b088", 6.4, turn=220, arc=170)
    L.talk("list", "nala", 0, [
        ("nala", "A hundred yojanas, my prince. It must carry the greatest army that ever marched. If one stone is false, thousands will drown."),
        ("angada", "And in all these years you never told us of this gift."),
        ("nala", "I was never asked, my prince. It is not good to praise oneself."),
        ("nila", "My people will bring you whatever you call for, Nala, by day and by night."),
        ("nala", "Bring me the bones of this mountain. The heart of the rock, and not its skin."),
        ("angada", "Tell me where to strike."),
        ("nala", "High on the face, where the stone rings. It has waited since the world was made to become this road."),
    ], calls="My prince. I need your strength.", others=[("nila", -2.4, 2.2)])
    L.leave("nila", "nala")
    L.card("quarrying", "Trees and Mountain Tops", "Valmiki's Ramayana", "Yuddha Kanda 22", "The vanaras tear up whole trees and hilltops, sal and ashvakarna, bamboo and coconut palms, and carry them to the shore. Some hold measuring cords, some measuring rods. Rocks as big as elephants fall into the water with a great noise.\n\nEven in a poem more than two thousand years old, someone is making sure that the line is straight.", "kishkindha", [0.5, 0.5, 0.7])
    L.step("marks", "break", "The Heart of the Mountain", 1, "Break stone from the cliff", what="stone", by="blow", blows=3, marks=[L.at(1, -4, 2), L.at(1, 0, 4), L.at(1, 4, 1)], done=("The rock gives way", "It rings as it falls. Nala lays his hand on it, and nods."))
    L.step("carry", "roll", "Down the Hill", 2, "Carry the stones to the sledge", items=[L.at(1, -2, 4), L.at(2, 5, -3), L.at(2, -5, -3)], to=[L.at(2, 0, 3) + [0]], rests="sledge", what="block", name="Building stone", pace=0.55, done=("The sledge is full", "Three bears of Jambavan's people put their shoulders to it."))
    L.fight("raid", "Those Who Fear the Bridge", 2, "warrior brute scout archer warrior", "Defeat the raiders in the quarry", done=("They broke the sledge", "They could not break the stones. Ravana has begun to be afraid of stones."))
    L.fight("hold", "The Upper Ledge", 3, "archer archer brute scout sorcerer", "Defeat the raiders on the upper ledge", done=("Something stands behind the ledge", "A small roof lies on the ground. Its pillars lean on one another, like the old."))
    L.stand("nala", 4, 4, 0)
    L.talk("rubble", "nala", 4, [
        ("nala", "It is good stone, my prince, and already cut. It would save us half a day. And each day counts for her."),
        ("angada", "It is a shrine, Nala."),
        ("nala", "A shrine without a name. No one has prayed here for a hundred years."),
        ("?", [["We build a road for Rama. Not from the house of a god.", "nala", "I hoped that you would say so. I was ashamed to have thought of it."], ["Do you know whose hands made it?", "nala", "My father's. I knew his work as soon as I touched it. I said nothing, because I wished to know what you would choose."]]),
    ], place=False, title="The House of a God")
    L.step("carry", "mend", "A Roof for a God", 4, "Rebuild the shrine", items=[L.at(3, -3, 3), L.at(4, -5, -2), L.at(5, -3, -2), L.at(5, 3, 0)], to=[L.at(4, 2.4, 1.6)], site=L.at(4, 0, 4.6), what="block", name="Shrine stone", makes="shrine", faces=L.at(4, 5, 1), clear=[L.at(4, 0, 4.6) + [5]], pace=0.6,
           each=[["nala", "Here, my prince. My father turned the grain towards the east."], ["nala", "This one lies beneath. It carries all the others, and no one ever sees it."]], done=("The shrine stands", "There is a lamp in it again, for the first time in a hundred years."))
    L.step("gift", "builder", "The Builder of the Gods", 4, "Pray at the mended shrine", area=L.at(4, 5, 1) + [5], gives="vishvakarma", says="You were in haste, and no eye was watching, and you rebuilt my house. Hold out your hands, son of Vali. I made the palaces of the gods. Now the stone shall hear you.", done=("Vishvakarma's hand", "Where you point, the stone rises. Nala goes down upon his knees before his father's gift."))
    L.card("vishvakarma", "The Builder of the Gods", "Valmiki's Ramayana", "Yuddha Kanda 22 and Bala Kanda 17", "Vishvakarma is the architect of the gods. He built Lanka, long before Ravana took it. Nala is his son, and has his skill by a promise that Vishvakarma gave to Nala's mother.\n\nSo the bridge to Lanka is built by the son of the one who built Lanka.", "council", [0.6, 0.5, 0.5])
    L.fight("test", "The Stone Obeys", 5, "warrior brute warrior archer brute scout", "Raise stone walls against the rakshasas", intro="Raiders have come to break the bridge before it is begun. Hold up your hands, as the Builder told you.", done=("They break upon the stone", "The mountain itself is fighting for Rama."))
    L.ending("The Stones Are Ready", "By evening the road to the shore is full of stone. Tomorrow the first of it goes into the sea.")
    L.temples((0, "tower_c"), (2, "court_wall_broken"), (3, "rock_peak"), (4, "carved_base"), (4, "shrine_carved"))
    return L


@level
def plan():
    L = Level("c4_54_plan", 54, 4, "The First Stone", [(0, 0, 6.5), (0, 20, 5), (2, 38, 6.5), (2, 60, 6), (0, 78, 8)], realm="causeway", sky=("day", "clear"), source="Valmiki's Ramayana, Yuddha Kanda 22", gift="vishvakarma",
              intro="Nala has drawn a line in the sand. At one end of it stands the army of Rama. At the other end is Sita.", goal="Lay the first piers")
    span(L, side=-0.2, narrow=3.4)   # a road in the sea, so narrow that one sees the waves on both sides
    L.d["land"]["grows"] = {"from": [0, 87.4], "to": 98, "half": 4.8, "while": "keystone"}   # behind the last fight the host goes on building
    L.d["land"]["gap"] = [[10.5, 16.8], [46, 54]]   # here it ends, until his stones lie in the sea
    L.lamp("shore", "Where the Bridge Begins", 0, 5, 1)
    L.lamp("second", "The Second Pier", 3, 4.5, -3)
    L.folk(0, "runner:c0a070 jambavan:c8a080 chapala:e8703c runner:b8a0c8", 5.0, turn=150, arc=200)
    L.talk("leaf", "nala", 0, [
        ("nala", "Each stone leans upon the one before it, my lord. The order is everything. One, and two, and three. If one fails, all of them fall."),
        ("rama", "And if all of them stand?"),
        ("nala", "Then the bridge will ring like a bell, my lord, and every one of us will feel it."),
        ("rama", "Then begin, son of Vishvakarma. In the name of all who are waiting for her."),
    ], calls="My prince. The first stone should be laid by your hand.", others=[("rama", -2.6, 2.6)])
    L.leave("rama", "nala")
    L.card("floating", "Stones That Float", "Later tradition", "The Ocean's promise, and Rama's name", "In Valmiki's Ramayana the bridge holds because the Ocean promised to bear it, and because Nala is a master of his craft. Later tradition tells it with more tenderness: the stones floated because Rama's name was written on every one of them.\n\nPeople still write the name on bricks and stones today. Both stories are about the same thing. A stone alone sinks.", "search", [0.5, 0.5, 0.7])
    L.step("carry", "pier1", "The First Pier", 1, "Place the stones in Nala's order", items=[L.at(0, -4, 4), L.at(0, 4, 4), L.at(0, 0, 6)], to=[[0, 9.9], [0, 12.0], [0, 14.1]], site=[0, 10.5, 16.8, 3.8], what="block", name="Pier stone", makes="span", in_order=True, pace=0.65,
           each=[["nala", "The first. Let it lie deep."], ["nala", "The second. The sea is holding it."], ["nala", "The third. Now, my prince!"]], done=("The pier stands", "Nala writes the name of Rama upon the first stone, and the sea does not wash it away."))
    L.fight("divers", "Out of the Sea", 2, "scout warrior scout archer warrior", "Defeat the rakshasas on the pier", done=("The sea takes them back", "They carried chisels in their belts. They came to kill the bridge."))
    L.step("carry", "pier2", "The Second Pier", 2, "Carry the bridge farther into the sea", items=[L.at(2, -3, -3), L.at(2, 3, -4), L.at(2, -3, 1), L.at(2, 3, 1)], to=[[2, 45.4], [2, 47.4], [2, 49.4], [2, 51.4]], site=[2, 46, 54, 4.0], what="block", name="Pier stone", makes="span", in_order=True, pace=0.7, intro="Here the bridge ends again, and the sea is deeper. Every stone you lay carries you one step farther out.",
           each=[["nala", "Good. The host has seen it. They are bringing more."], ["nala", "It floats, my prince. The Ocean keeps his promise."], ["nala", "One more, and we can step across."], ["nala", "It holds!"]], done=("The bridge goes on", "Behind you the shore has grown small. There is no end to the sea before you."))
    L.step("marks", "wedges", "The Keystone", 3, "Drive the wedges home", what="wedge", by="blow", blows=2, marks=[L.at(3, -3, 0), L.at(3, 3, 1), L.at(3, 0, 3)], guards=L.foes(3, "scout archer", 5), intro="Wedges must hold the stones apart until the last one is lowered between them.", done=("The wedges are home", "A hair would not pass between the stones."))
    L.step("defend", "keystone", "The Bridge Is Tested", 4, "Protect the keystone until it settles", at=L.at(4, 0, 5), what="stone", name="The keystone", hp=340, every=20, begin="Lower the keystone", waves=[L.wave(4, "scout scout warrior", 6, 180, 180), L.wave(4, "archer brute scout warrior", 6, 150, 240), L.wave(4, "brute warrior warrior sorcerer", 6, 180, 200)], lost="It slips. Lower it again",
           intro="This stone carries all the others. Until it has settled, one blow could bring down the pier.", done=("The bridge rings", "From shore to shore the whole host hears it, and falls silent."))
    L.ending("The First Day", "\"Fourteen yojanas,\" says Nala, and wipes his eyes. \"Eighty-six are left. Bring me the next mountain.\"")
    L.film("ending", ("search", [0.5, 0.45, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 22", "On the first day they built fourteen yojanas. Serpents of the sea rose up beside the bridge, with bronze collars round their necks and rakshasas on their backs. The vanaras broke the collars, and the serpents bowed their heads and bore the stones."))
    return L


@level
def squirrel():
    L = Level("c4_56_squirrel", 56, 4, "The Smallest Builder", [(0, 0, 8), (12, 16, 7), (0, 32, 8), (-14, 44, 8), (2, 60, 9), (-2, 108, 9)],
              realm="isle", sky=("morning", "clear"), source="Later tradition, the Ranganatha Ramayana, and a side story",
              intro="The bridge has cut off a lagoon, and the creatures of the sea are dying in it.", goal="Save the creatures of the lagoon")
    L.d["scatter_hills"] = False
    L.bay(2, 24, -4, 70)   # two bays of the lagoon: here the turtles go in, there the dolphins lie
    L.bay(3, -14, 3, -70)
    L.lamp("bar", "The Sand Bar", 0, 5, 2)
    L.lamp("lagoon", "The Lagoon", 3, 4, -5)
    L.talk("busy", "laghu", 0, [
        ("laghu", "My prince, the turtles! The water is leaving them, and they cannot reach the sea."),
        ("angada", "Does Nala know?"),
        ("laghu", "He wept, my prince. But if he stops the work now, the whole span will fall. He said that you would know what to do."),
        ("angada", "We came to free one who is held captive. We shall not leave others to die on the way."),
    ], calls="My prince! Come and see!")
    L.ally("laghu")
    L.step("carry", "turtles", "The Slow Ones", 1, "Carry the turtles to the sea", items=[L.at(1, -3, 2), L.at(1, 3, 3), L.at(2, 0, -3)], to=[L.at(2, 16, -3) + [0]], makes="sea", what="turtle", name="A turtle", pace=0.7, done=("Three", "The oldest of them looks back at you for a long moment. Then she is gone into the deep."))
    L.fight("hunters", "The Helpless", 2, "warrior scout archer scout warrior", "Defeat the raiders in the lagoon", done=("None of them is lost", "The dolphins have stopped crying."))
    L.step("marks", "nets", "The Netted Dolphins", 3, "Free the dolphins from the nets", what="dolphin", hold=1.1, verb="Cut the net", marks=[L.at(3, -8, 5), L.at(3, -8, 0), L.at(3, -11, 7), L.at(3, -11, -3)], done=("They are free", "They leap three times into the light, and the vanaras on the bridge shout for joy."))
    L.stand("bear", 4, -1.4, 4.8, there=True, to="rama")   # he is seen when he speaks, turned to Rama
    L.step("carry", "sand", "The Smallest Builder", 4, "Fill the gaps with sand and small stones", items=[L.at(3, 3, -1), L.at(4, -4, -2), L.at(4, 4, -2)], to=[L.at(4, 0, 2) + [0]], what="sack", name="Sand for the cracks", pace=0.9,
           intro="A squirrel rolls in the sand, runs on to the bridge, shakes the sand from its fur and runs back again. It has been doing so since morning.", each=[["laghu", "It has worked as long as any of us, my prince."]], done=("The gaps are filled", "Where the small stones lie, the great ones no longer move."))
    L.stand("rama", 4, 2, 4)
    L.talk("stripes", "rama", 4, [
        ("bear", "Out of the way, little one! Mountains are being carried here!"),
        ("rama", "Let it pass, my friend. It is building the bridge."),
        ("bear", "My lord, it brings only a few grains of sand!"),
        ("rama", "And what more could it bring? It gives all the strength that it has. Who among us can say as much? Come to me, little one."),
        ("angada", "He is thanking it. As he would thank a king."),
        ("rama", "You have come to help me when I had nothing to give you. I shall not forget it, as long as the world lasts."),
        ("angada", "(Three stripes, where his fingers passed. This is the one who took my father from me. And I would follow him to the end of the world. Father, is it wrong that I love him?)"),
    ], place=False, title="Three Stripes", calls="Do not touch it. Do not mock.")
    L.card("squirrel", "The Squirrel's Stripes", "Later tradition", "Ranganatha Ramayana (Telugu), and folk tales all over India", "Valmiki does not tell this story. It appears in the Telugu Ranganatha Ramayana and lives on in every Indian language: a squirrel rolls in the sand and shakes it out on the bridge to fill the cracks. When the vanaras laugh, Rama strokes its back, and his fingers leave the stripes that the palm squirrel wears to this day.\n\nPeople still say \"a squirrel's service\" for a small thing given with a whole heart.", "grove", [0.5, 0.6, 0.5])
    L.step("gift", "hold", "The Ocean Gives Thanks", 4, "Give thanks to the Ocean", area=L.at(4, 0, -5) + [5], gives="ocean", says="You bear a great burden, son of Vali, and still you stooped to bear theirs. Take one drop of me. Whatever it touches I will hold up for you, as I hold up the bridge.", done=("The Ocean's Hold", "One drop of the sea hangs above your palm, round and shining like a pearl."))
    L.surge("parting", "Where the Sea Stands", 4, 5, "Go through the sea", arms=((10, 4), (28, 4)), off=6.0,
            intro="The tide has come back, and two arms of the sea lie across your way. No one can swim against them. Stand at the edge and hold up your hand, as he told you.", done=("The sea has let you pass", "It closes behind you without a sound."))
    L.fight("try", "The Ocean's Grip", 5, "warrior brute warrior scout brute archer", "Defeat the raiders with the Ocean's Hold", intro="Raiders have come in with the tide. The Ocean will hold them, if you ask it.", done=("The sea holds them", "They hang helpless in the air. Then the Ocean lets them fall."))
    L.ending("Peace", "Since the duel, something in him had been shut like a gate. Tonight, beside the sea, he finds it standing open.")
    L.temples((1, "relief_wall"), (3, "lamp_tower"), (0, "hill_shrine"))
    return L


@level
def whirlpool():
    L = Level("c4_58_whirlpool", 58, 4, "The Mouth of the Sea", [(0, 0, 7), (2, 20, 6), (-2, 38, 7), (2, 54, 6), (0, 78, 14)], realm="causeway", sky=("evening", "clouds"), source="Side story", gift="ocean",
              intro="On the third day the sea opens like a mouth, and begins to swallow the bridge.", goal="Reach the broken span")
    span(L, 24, 26, last=4.0)
    L.film("opening", ("search", [0.6, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 22", "On the second day they built twenty yojanas. A storm broke the work, and they bound it together again with their own hands. On the third day the water before them began to turn."))
    L.lamp("span", "The Third Day's Span", 0, 5, 1)
    L.lamp("edge", "The Edge of the Whirl", 3, 4.5, -2)
    L.talk("turning", "nala", 0, [
        ("nala", "Eleven stones, my prince, each of them as large as a house. It has crushed them all."),
        ("nila", "I struck it with a boulder with all my strength. It did not feel it."),
        ("nala", "There are chains on it, my prince. I saw them when it rose. Old iron, sunk into the living flesh. Ravana's men hold the other end."),
        ("angada", "Then it is not our enemy. It is his prisoner."),
    ], calls="Go no further, my prince! The bridge is breaking!", others=[("nila", -2.4, 2)])
    L.leave("nala", "nila")
    L.hazard("rocks", 2, 14, 1.8, 12, when=["done:t_turning", "!done:run"])
    L.step("marks", "ropes", "Bind the Bridge", 1, "Drive in the mooring posts", what="post", by="blow", blows=2, marks=[L.at(1, -3, 1), L.at(1, 3, 1), L.at(1, 0, 4)], guards=L.foes(1, "scout scout", 5), intro="What is left of the bridge must be bound fast, or the whirlpool will swallow that too.", done=("The bridge holds, for now", "The ropes groan like living things."))
    L.fight("sorcerers", "Those Who Hold the Chain", 2, "sorcerer warrior archer sorcerer scout", "Defeat the sorcerers who hold the chain", done=("The chain falls slack", "But the hooks are still deep in its flesh."))
    L.step("reach", "run", "Towards the Whirl", 3, "Cross the broken span", done=("It has seen you", "One eye, as large as a gate, and mad with pain."))
    L.boss("makara", 4, "Break the chains of the makara", lamp="edge", ring=15.5, burnt=0)
    L.card("makara", "The Beast That Varuna Rides", "Side story", "Indian art and temple carving", "The makara is part crocodile, part elephant, part fish. Varuna rides one, and so does the river goddess Ganga. You can find it carved over the doors of temples all over India, with garlands pouring out of its mouth.\n\nThis makara, and its rescue, are ours. In Valmiki's Ramayana the Ocean keeps his promise and sends nobody against the bridge.", "ravana", [0.5, 0.6, 0.5], when=["stage:won"])
    L.ending("The Makara Bears the Bridge", "It sinks without a sound. Then slowly the broken span begins to rise, and does not fall again. The great beast has taken the bridge upon its back.")
    return L


@level
def shore():
    L = Level("c4_60_shore", 60, 4, "The Far Shore", [(0, 0, 7), (2, 24, 6), (-2, 48, 7), (2, 72, 7), (0, 96, 10), (4, 118, 9)], realm="causeway", sky=("dusk", "mist"), source="Valmiki's Ramayana, Yuddha Kanda 22 and 24, and a side story", gift="ocean",
              intro="On the fifth day the last stones are laid, in mist. Then the mist lifts.", goal="Be the first to set foot on Lanka")
    span(L, 60, 24, ends=[[4, 124, 40], [4, 260, 160]])
    L.d["sky"] = {"time": "morning", "weather": "mist", "changes": []}
    L.d["landfall"] = 86.0  # here the bridge ends and the red sand of Lanka begins
    L.lamp("fog", "The Fifth Day", 0, 5, 1)
    L.lamp("beach", "The Last Stone", 3, 4.5, -3)
    for i in (0, 1, 2, 3):
        L.folk(i, "runner:c0a070 jambavan:c8a080 chapala:e8703c runner:f0d890", 6, turn=60, arc=300)
    L.d["stakes"] = [L.at(4, -6, -3), L.at(4, 6, -2), L.at(5, -5, 2)]
    L.talk("ride", "lakshmana", 0, [
        ("lakshmana", "Lanka. So that is where she is."),
        ("angada", "Golden walls, on the peak of a mountain. It burned, and he has built it up again."),
        ("lakshmana", "My brother will cross on Hanuman's shoulders. I would cross on yours, Angada, if you will bear me."),
        ("angada", "I will bear you, son of Dasharatha. It is an honour to my house."),
        ("lakshmana", "You were not always of that mind. I have never thanked you for your patience with me."),
        ("angada", "My father is dead, and you are not to blame. Hold fast. We shall be the first."),
    ], calls="Angada. The mist is lifting.")
    L.leave("lakshmana")
    L.escort("across", "A Hundred Yojanas of Stone", 0, 4, "Run to the end of the bridge with Lakshmana", "lakshmana", rides=True, begin="Take Lakshmana on your shoulders", waves=[(0.4, 2, "scout scout warrior"), (0.72, 3, "archer warrior scout archer")],
             asks="I am ready, son of Vali. Run!", thanks="Set me down here. I will walk on to his land on my own feet.", danger="An archer on the left! I have him!", sky={"time": "morning", "weather": "clear"}, done=("All who built the bridge saw you run", "From one end of the sea to the other they are shouting your name."))
    L.stand("lakshmana", 4, 4, 0)
    L.fight("landing", "The First upon the Shore", 4, "warrior warrior brute archer scout warrior", "Win the beach", done=("You stand upon Lanka", "The sand is red here. Beyond it are the walls, and beyond the walls is Sita."))
    L.step("defend", "banner", "The Banner of Rama", 5, "Protect the banner until the host has crossed", at=L.at(5, 0, 1), what="banner", name="Rama's banner", hp=360, every=22, begin="Plant the banner",
           waves=[L.wave(5, "warrior scout archer warrior", 8.4, 0), L.wave(5, "brute brute archer scout", 8.4, 40), L.wave(5, "warrior sorcerer brute archer warrior", 8.4, 70)], lost="The banner falls. Raise it again", done=("The host comes out of the mist", "All that day, and all that night, it does not cease to come."))
    L.stand("shuka", 5, 2, 5)
    L.stand("rama", 5, -2.6, 5)
    L.talk("free", "shuka", 5, [
        ("rama", "We have crossed. I keep my word. Loose him, Angada."),
        ("shuka", "You set me free, my lord? I have seen your whole army. My king will ask me what I saw."),
        ("rama", "Tell him all of it. Tell him that I have come to the gates of Lanka for Sita. Let him choose while there is still time to choose."),
        ("shuka", "You stood between me and the arrows, son of Vali. No one has ever done that. I do not know how to repay it."),
        ("angada", "Tell Ravana the truth. To his face. That will repay it."),
    ], place=False, title="The Prisoner Is Free")
    L.leave("shuka")
    L.card("fivedays", "Five Days", "Valmiki's Ramayana", "Yuddha Kanda 22", "Fourteen yojanas on the first day, twenty on the second, twenty-one on the third, twenty-two on the fourth and twenty-three on the fifth: a hundred yojanas long and ten wide. It shone in the sea, says Valmiki, like the parting in a woman's hair, or like the Milky Way in the sky.\n\nHanuman carried Rama across it, and Angada carried Lakshmana.", "search", [0.5, 0.45, 0.8])
    L.ending("The Fires of the Host", "That night the host lights its fires round Lanka, and they are more than the stars. High in the ashoka grove someone sees them, and weeps for joy.", kicker="End of Chapter Four")
    L.film("ending",
           ("shuka", [0.5, 0.45, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 25 to 29", "Shuka stood before Ravana and told him the truth. \"Give her back,\" he said, \"or none of us will live.\" Ravana called him a traitor and drove him out. For the first time in many years, Shuka had not lied."),
           ("ravana", [0.45, 0.4, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 38 to 41", "From Mount Suvela, Sugriva saw Ravana standing on his tower. He gave one roar, leapt across, tore the crown from his head, and wrestled with him on the roof of his own palace. Then he sprang back to Rama. All Lanka had seen it."))
    L.temples((5, "split_gate"), (4, "guardian"))
    return L
