"""Chapter 4, The Bridge: an army builds a road across the sea in five days."""
from kit import level, Level, MAHENDRA, LANKA

PIER = [(0, 0, 8), (0, 20, 6), (3, 38, 8), (-3, 56, 7), (0, 76, 9)]


def span(L, wide=17, more=22):
    """The bridge: a long, narrow road of stones with the sea on every side."""
    zs = [w[1] for w in L.way]
    L.d["land"] = {"middle": [0, (min(zs) + max(zs)) / 2], "half": [wide, (max(zs) - min(zs)) / 2 + more]}
    L.d["scatter_hills"] = False


@level
def message():
    L = Level("c4_50_message", 50, 4, "Shuka's Message", [(0, 0, 9), (14, 16, 7), (2, 34, 9), (-14, 46, 7), (4, 62, 8)],
              realm="shore", sky=("day", "clear"), source="Valmiki, Yuddha Kanda 20 and 24, and later tradition",
              intro="The army has reached the sea. A green bird is flying over it in circles, and it is making a speech.", goal="Catch the bird")
    L.film("opening",
           ("kishkindha", [0.5, 0.5, 0.6], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 4", "The army marched south. Rama rode on Hanuman's shoulders and Lakshmana on Angada's. For days Angada carried the brother of the man who had killed his father. Nobody could say who was more careful of the other."),
           ("council", [0.55, 0.45, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 17 to 19", "On the shore a stranger came to them out of the sky: Vibhishana, Ravana's own brother, asking for shelter. Test him first, said Angada. \"Whoever comes to me for refuge is safe,\" said Rama. \"Even if it were Ravana.\""))
    L.build("hut", 0, 12, 5, -1.8, 0.95)
    L.build("hut", 2, -13, 5, 1.6, 0.95)
    L.build("hut", 4, 12, 3, -1.6, 0.95)
    L.lamp("camp", "The Army's Camp", 0, 6, 1)
    L.lamp("ropes", "The Guard Post", 3, 5, -4)
    L.folk(0, "runner:c0a070 chapala:e8703c jambavan:c8a080 runner:f0d890", 7, turn=200, arc=230)
    L.folk(2, "runner chapala runner:d8b080 jambavan runner:b8a0c8", 7.6, turn=40, arc=250)
    L.talk("bird", "sugriva", 0, [
        ("sugriva", "Listen to it. It has been up there since breakfast."),
        ("shuka", "Great king Sugriva! Ravana has no quarrel with you! He is a brother to you! Go home!"),
        ("sugriva", "It says that I should go home. It is really a very well spoken bird."),
        ("angada", "That is no envoy. That is a spy. I know that voice."),
        ("sugriva", "Then fetch him down, will you? Gently. No. Do it any way you like."),
    ], calls="Nephew! Come and hear this!")
    L.leave("sugriva")
    L.card("envoy", "No Envoy, but a Spy", "Valmiki", "Yuddha Kanda 20 and 24", "Ravana sends Shuka in the shape of a bird to win Sugriva over. The vanaras leap up, pull him from the sky and beat him. He cries out that an envoy may not be killed, and Rama has them stop.\n\nLater it is Angada who says that this is no envoy: he has been counting the army. So he stays tied up until the bridge is finished, and then Rama lets him go.", "shuka", [0.5, 0.5, 0.6])
    L.step("chase", "bird", "A Green Bird", 1, "Pull the bird out of the air", at=L.at(1), kind="scout", bird=True, who="Shuka", pace=5.2, blows=3, path=L.road(1, 4)[1:] + L.road(4, 0), says="I am an envoy! Envoys are sacred!",
           away="It circles, and comes back to finish its speech", done=("Feathers everywhere", "And in the middle of them somebody you know."))
    L.stand("shuka", 2, 0, 3)
    L.step("defend", "crowd", "Not Like This", 2, "Keep Shuka alive", at=L.at(2, 0, 3), what="hut", name="Shuka", hp=300, every=20, begin="Stand in front of him",
           intro="Everybody wants a feather. And his own side would rather have him dead than talking.", waves=[L.wave(2, "scout scout archer", 9.5, 40), L.wave(2, "archer warrior scout archer", 9.5, 80), L.wave(2, "warrior sorcerer archer", 9.5, 10)], lost="He is hurt. You pull him behind you. Again",
           done=("They came to silence him", "He looks at the arrows in the sand, and at who shot them."))
    L.stand("rama", 2, -3, 4)
    L.talk("mercy", "rama", 2, [
        ("rama", "Is he hurt?"),
        ("angada", "He burned the grove. He counted us for Ravana. He has earned a good deal more than he got."),
        ("rama", "I am sure of it. Untie his feet. Keep him until we have crossed, and see that he eats."),
        ("angada", "Why?"),
        ("rama", "Because he is here, and he is afraid, and that is all I need to know about him today."),
    ], place=False, title="Rama")
    L.leave("rama")
    L.step("carry", "bread", "A Prisoner's Supper", 3, "Bring food and water to the guard post", items=[L.at(2, 4, -3), L.at(4, -3, -3)], to=[L.at(3, 0, 2) + [0]], what="jar", name="Food and water", pace=0.85, sky={"time": "night", "weather": "clear"}, done=("He eats slowly", "Like somebody who once had good manners."))
    L.stand("shuka", 3, 1.5, 3.5)
    L.talk("night", "shuka", 3, [
        ("shuka", "You could have let them, you know."),
        ("angada", "I know."),
        ("shuka", "I had a house in a forest once. A wife who sang. A great sage came to dinner, and something that wore my wife's face put meat into his food. He cursed me before I could speak."),
        ("angada", "Something that wore a face?"),
        ("shuka", "With teeth like diamonds. I have never told that to anybody. It must be the lentils."),
        ("shuka", "Some day I shall meet Rama, the old man said, and then it will be over. And I met him today, and I am still this."),
        ("?", [["Perhaps meeting him takes longer than a day.", "shuka", "...Perhaps it does."], ["Eat your lentils.", "shuka", "That is what she used to say."]]),
    ], place=False, title="What the Spy Said at Night")
    L.card("shukacurse", "The Meal That Went Wrong", "Later tradition", "Adhyatma Ramayana, Yuddha Kanda", "Shuka, the story goes, was a forest sage. The rakshasa Vajradamshtra hated him. When the sage Agastya came to eat, the rakshasa took on a false shape and had meat put into the food. Agastya cursed his host to become a rakshasa, and then, learning the truth, set an end to it: when he had seen Rama and spoken well of him to Ravana, he would be free.", "shuka", [0.3, 0.5, 0.5])
    L.ending("Ropes and Lentils", "Angada sits outside the hut until morning. He tells himself that it is because he is the guard.")
    L.temples((0, "lamp_tower"), (1, "shrine_carved"), (2, "relief_wall"), (3, "terrace_ruin"))
    return L


@level
def anger():
    L = Level("c4_52_anger", 52, 4, "Rama's Anger", [(-6, 0, 8), (-8, 20, 7), (4, 36, 8), (16, 50, 7), (10, 68, 8), (22, 84, 10)],
              realm="shore", sky=("evening", "clouds"), source="Valmiki, Yuddha Kanda 21 and 22",
              intro="For three days Rama has lain on the grass and asked the sea politely. The sea has not answered.", goal="Get the camp away from the water")
    L.film("opening", ("search", [0.5, 0.6, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 21", "One day. Two days. Three. He lay on a bed of grass with his head on his arm and asked the sea to let them pass. Angada kept the watch. On the fourth morning Rama stood up."))
    L.rise(5, 3.6, 20, 8) # an island at the end: the water stands all round it
    L.rise(3, 4, 26, 6)
    L.build("hut", 1, 11, 3, -1.5, 0.9)
    L.build("hut", 2, -11, 5, 1.4, 0.9)
    L.lamp("grass", "The Bed of Grass", 0, 6, 1)
    L.lamp("dune", "The High Dune", 3, 5, -4)
    L.stand("lakshmana", 0, -2.5, 2.5)
    L.talk("bow", "rama", 0, [
        ("rama", "Lakshmana. My bow."),
        ("lakshmana", "Brother..."),
        ("rama", "Patience, they say, looks like weakness to those who have none. I will dry it up. The army can walk."),
        ("angada", "My lord, there are children in the camp. Down there, by the water."),
        ("rama", "Then you have as long as it takes me to string this."),
    ], calls="Stand back from me, Angada.")
    L.tide(-0.6, 25, when=["said:bow"])
    L.tide(0.7, 40, when=["done:huts"])
    L.tide(2.6, 40, when=["done:down"])
    L.hazard("lightning", 1, 18, 2.4, 12, when=["said:bow", "!done:top"])
    L.hazard("lightning", 3, 16, 2.4, 12, when=["done:huts", "!done:top"])
    L.step("marks", "huts", "Everybody Out!", 1, "Warn the sleepers", what="scared", marks=[L.at(1, -3, 3), L.at(1, 4, 0), L.at(2, -3, 3), L.at(2, 3, 2)], sky={"time": "dusk", "weather": "monsoon"}, each=[["Sleeper", "Whose turn is it to... oh!"], ["Cook", "The sea is boiling. Is it meant to boil?"], ["Old bear", "Wake my brother!"], ["Laghu", "Which way is up?"]],
           done=("They run", "Behind them the water stands up, and looks for them."))
    L.escort("down", "The Healer and His Herbs", 2, 3, "Bring old Sushena up the dune", "healer", hp=190, pace=3.0, waves=[(0.5, 3, "scout warrior scout")], intro="Your mother's father will not leave without his herbs.", asks="I am ready. I was ready an hour ago. Carry this. And this.", thanks="Forty kinds of root, all dry. Good boy. You have Tara's elbows.", danger="Raiders! In this weather!",
             done=("Grandfather is on dry land", "He is already telling somebody that they are standing wrongly."))
    L.step("carry", "whales", "What the Sea Threw Out", 4, "Carry the stranded turtles to the pool", items=[L.at(4, -4, 1), L.at(4, 4, 2), L.at(4, 0, -3)], to=[L.at(4, 0, 5) + [0]], what="turtle", name="A sea turtle", pace=0.7, done=("They are not afraid of you", "Whales and serpents and turtles, all of them running from the same bow."))
    L.step("reach", "top", "Higher!", 5, "Run to the top of the dune", sky={"time": "morning", "weather": "clear"}, done=("The sea parts", "And somebody comes up out of it, slowly, hung with weeds and pearls."))
    L.stand("ocean", 5, 8.5, 13.5, size=3.4)
    L.stand("rama", 5, -3, 3)
    L.talk("ocean", "ocean", 5, [
        ("ocean", "Put it away, son of Raghu. I beg you."),
        ("rama", "Three days I asked you."),
        ("ocean", "Earth is hard, wind moves, fire burns, and I am deep. None of us can be otherwise. If I let one army walk over my floor, what am I?"),
        ("ocean", "But I can carry. Among your people is a son of the builder of the gods. Whatever Nala lays on me I will hold up."),
        ("nala", "Me?"),
        ("ocean", "He never told you, did he?"),
        ("nala", "Nobody asked."),
    ], place=False, title="The Ocean", calls="Enough! Enough. I am here.", others=[("nala", 3.4, 2.4)])
    L.d["tasks"][-1]["clear"] += [[29, 95, 8], [33, 103, 7]] # no trees between them and the sea
    L.card("ocean", "The Ocean Speaks", "Valmiki", "Yuddha Kanda 21 and 22", "For three nights Rama waits on a bed of grass. Then he strings his bow, and the sea begins to smoke and boil. The Ocean himself rises, dark as a beryl, wearing red garlands and jewels. It is my nature, he says, to be deep and not to be crossed.\n\nHe tells Rama about Nala, son of Vishvakarma, who has his father's gift, and promises to bear what Nala builds. Nala says modestly that it is all true, but that nobody had asked him.", "council", [0.4, 0.5, 0.6])
    L.ending("Nobody Asked", "Everybody looks at Nala. Nala looks at the sea, and holds up his thumb, and shuts one eye.")
    L.temples((2, "tower_a"), (3, "hero_stone", 1.2), (4, "steps"), (0, "temple_red"))
    return L


@level
def quarry():
    L = Level("c4_53_quarry", 53, 4, "The Quarry Mountains", [(0, 0, 8), (14, 16, 7), (4, 34, 9), (-14, 46, 8), (-4, 66, 8), (12, 78, 9)],
              realm="quarry", sky=("morning", "clear"), source="Valmiki, Yuddha Kanda 22, and a side story", intro="Nala wants stones. Big ones, flat ones, ten thousand of each. He has made a list.", goal="Bring stones for the bridge")
    L.build("pillar", 4, -6, 4, 0.2, 0.9)
    L.build("pillar", 4, 6, 5, 0.6, 0.9)
    L.build("arch", 1, 0, 0, 0.6, 1.1)
    L.build("wall", 2, 11, 4, 1.3, 0.8)
    L.lamp("quarry", "The Quarry Gate", 0, 6, 2)
    L.lamp("shrine", "The Fallen Shrine", 4, 5, -5)
    L.folk(0, "jambavan:c8a080 runner:c0a070 runner:c8b088", 6.4, turn=220, arc=170)
    L.talk("list", "nala", 0, [
        ("nala", "Flat ones for the road. Long ones for the piers. No round ones. Nila brought me a round one."),
        ("nila", "It was a beautiful stone."),
        ("nala", "It is halfway to Lanka, Nila. By itself."),
        ("angada", "Where do I begin?"),
        ("nala", "Anywhere. It is a mountain. We need all of it."),
    ], calls="Prince? If you have a moment. I have a list.", others=[("nila", -2.4, 2.2)])
    L.leave("nila", "nala")
    L.card("quarrying", "Trees and Mountain Tops", "Valmiki", "Yuddha Kanda 22", "The vanaras tear up whole trees and hilltops, sal and ashvakarna, bamboo and coconut palms, and carry them to the shore. Some hold measuring cords, some measuring rods. Rocks as big as elephants fall into the water with a great noise.\n\nIn this account of a building site, told more than two thousand years ago, somebody is even checking that the line is straight.", "kishkindha", [0.5, 0.5, 0.7])
    L.step("marks", "break", "Break the Face", 1, "Break blocks out of the rock", what="stone", by="blow", blows=3, marks=[L.at(1, -4, 2), L.at(1, 0, 4), L.at(1, 4, 1)], done=("Three good ones", "And one round one. You kick it aside before Nila sees it."))
    L.step("carry", "roll", "Down the Hill", 2, "Bring the blocks to the sledge", items=[L.at(1, -2, 4), L.at(2, 5, -3), L.at(2, -5, -3)], to=[L.at(2, 0, 3) + [0]], what="block", name="Building stone", pace=0.55, done=("The sledge is full", "Three bears lean on it. It begins to think about moving."))
    L.fight("raid", "Somebody Does Not Want a Bridge", 2, "warrior brute scout archer warrior", "Drive the raiders out of the quarry", done=("They broke the sledge", "Not the stones. Nobody can break those stones. You have tried."))
    L.fight("hold", "The Upper Ledge", 3, "archer archer brute scout sorcerer", "Clear the upper ledge", done=("There is something behind the ledge", "A roof on the ground. Pillars leaning on each other like old men."))
    L.stand("nala", 4, 4, 0)
    L.talk("rubble", "nala", 4, [
        ("nala", "Good cut stone. All squared already. It would save us half a day."),
        ("angada", "It is a shrine."),
        ("nala", "It was a shrine. There is no name on it. Nobody would know."),
        ("?", [["We would.", "nala", "...Yes. We would. I hoped you would say that. I did not like to."], ["Whose hands made it?", "nala", "My father's. I knew it as soon as I saw the joints. I did not like to say."]]),
    ], place=False, title="Good Cut Stone")
    L.step("carry", "mend", "Stone on Stone", 4, "Put the shrine back together", items=[L.at(3, -3, 3), L.at(4, -5, -2), L.at(5, -3, -2), L.at(5, 3, 0)], to=[L.at(4, -1.4, 3.4) + [0.6], L.at(4, 1.4, 3.4) + [0.6], L.at(4, -1.4, 5.8) + [0.6], L.at(4, 1.4, 5.8) + [0.6]], what="block", name="Shrine stone", makes="steps", pace=0.6,
           each=[["nala", "Left. A little. No, my left."], ["nala", "That one goes underneath. They always look as if they go on top."]], done=("It stands", "You can hardly see where it was broken."))
    L.step("gift", "builder", "The Builder of the Gods", 4, "Pray at the mended shrine", area=L.at(4, 5, 1) + [5], gives="vishvakarma", says="You could have used it and nobody would have known. Give me your hands. I will show you something.", done=("Vishvakarma's hand", "Where you point, stone rises. Nala watches with his mouth open."))
    L.card("vishvakarma", "The Builder of the Gods", "Valmiki", "Yuddha Kanda 22 and Bala Kanda 17", "Vishvakarma is the architect of the gods. He built Lanka, long before Ravana took it. Nala is his son, and has his skill by a promise that Vishvakarma gave to Nala's mother.\n\nSo the bridge to Lanka is built by the son of the one who built Lanka.", "council", [0.6, 0.5, 0.5])
    L.fight("test", "Try It", 5, "warrior brute warrior archer brute scout", "Use your walls: raise stone between you and them", done=("They run into it", "Several of them twice."))
    L.ending("Good Hands", "Nala has written a new list. It says only: Angada.")
    L.temples((0, "tower_c"), (2, "court_wall_broken"), (3, "rock_peak"), (4, "carved_base"), (4, "shrine_carved"))
    return L


@level
def plan():
    L = Level("c4_54_plan", 54, 4, "Nala's Plan", PIER, realm="bridge", sky=("day", "clear"), source="Valmiki, Yuddha Kanda 22", gift="vishvakarma",
              intro="Nala has drawn it on a palm leaf. It is one line. On one side it says: here. On the other side it says: Lanka.", goal="Lay the first piers")
    span(L)
    L.lamp("shore", "Where the Bridge Begins", 0, 5, 1)
    L.lamp("second", "The Second Pier", 3, 4.5, -3)
    L.folk(0, "runner:c0a070 jambavan:c8a080 chapala:e8703c runner:b8a0c8", 6.6, turn=150, arc=200)
    L.talk("leaf", "nala", 0, [
        ("nala", "The order matters. One, two, three. If you put three before two, everything leans, and then I cannot sleep."),
        ("rama", "And if it is right?"),
        ("nala", "Then it rings, my lord. The whole thing. Like a bell. You will hear it in your feet."),
        ("rama", "Then we will all be very quiet, and listen."),
    ], calls="Prince! The first pier is yours, if you like.", others=[("rama", -2.6, 2.6)])
    L.leave("rama", "nala")
    L.card("floating", "Stones That Float", "Later tradition", "The Ocean's promise, and Rama's name", "In Valmiki the bridge holds because the Ocean promised to bear it, and because Nala knows his trade. Later tradition tells it with more tenderness: the stones floated because Rama's name was written on every one of them.\n\nPeople still write the name on bricks and stones today. Both stories are about the same thing. A stone alone sinks.", "search", [0.5, 0.5, 0.7])
    L.step("carry", "pier1", "The First Pier", 1, "Set the stones in Nala's order", items=[L.at(0, -4, 4), L.at(0, 4, 4), L.at(0, 0, 6)], to=[L.at(1, -2.6, 0) + [0.8], L.at(1, 0, 1.6) + [1.4], L.at(1, 2.6, 0) + [0.8]], what="block", name="Pier stone", makes="steps", in_order=True, pace=0.65,
           each=[["nala", "One."], ["nala", "Two. Oh, that is good."], ["nala", "Three!"]], done=("It holds", "Nala jumps on it. Then he apologises to it."))
    L.fight("divers", "Out of the Water", 2, "scout warrior scout archer warrior", "Beat the rakshasas who climb the pier", done=("Wet, and gone", "They had chisels in their belts, not swords."))
    L.step("carry", "pier2", "The Second Pier", 2, "Set the tall stones, and climb what you built", items=[L.at(1, -3, 5), L.at(1, 3, 5), L.at(2, 4, -4), L.at(2, -4, -4)], to=[L.at(2, -3, 1) + [0.9], L.at(2, -1, 3) + [1.7], L.at(2, 1, 3) + [2.5], L.at(2, 3, 1) + [3.2]], what="block", name="Tall stone", makes="steps", in_order=True, pace=0.65, done=("A stair of stone", "From the top you can see where it is meant to go. It is very far."))
    L.step("marks", "wedges", "Drive the Wedges", 3, "Drive the wedges home", what="timber", by="blow", blows=2, marks=[L.at(3, -3, 0), L.at(3, 3, 1), L.at(3, 0, 3)], guards=L.foes(3, "scout archer", 5), done=("Tight", "Not a hair would go between them. Laghu tries it with one of his."))
    L.step("defend", "keystone", "The Keystone", 4, "Protect the keystone while it settles", at=L.at(4, 0, 2), what="stone", name="The keystone", hp=340, every=20, begin="Lower the keystone", waves=[L.wave(4, "scout scout warrior", 8, 180, 180), L.wave(4, "archer brute scout warrior", 8, 150, 240), L.wave(4, "brute warrior warrior sorcerer", 8, 180, 200)], lost="It slips. Lower it again",
           done=("It rings", "Everybody hears it. Everybody feels it in their feet. Nobody says a word for a long time."))
    L.ending("Like a Bell", "Then Nala says, very quietly, \"Well. That is one.\"")
    L.film("ending", ("search", [0.5, 0.45, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 22", "On the first day they built fourteen yojanas. Sea serpents came up beside them with bronze collars round their necks and riders on their backs. When the collars were broken the serpents swam along with the bridge for a while, just to look."))
    return L


@level
def squirrel():
    L = Level("c4_56_squirrel", 56, 4, "The Squirrel", [(0, 0, 8), (12, 16, 7), (0, 32, 8), (-14, 44, 8), (2, 60, 9)],
              realm="isle", sky=("morning", "clear"), source="Later tradition, the Ranganatha Ramayana, and a side story",
              intro="The bridge has cut off a lagoon. On the wrong side of it, things are lying in the sand that ought to be swimming.", goal="Help those the bridge has stranded")
    L.d["scatter_hills"] = False
    L.d["ponds"] = [L.at(2, 10, 2) + [5, 0.8], L.at(3, -10, 2) + [5, 0.8]]
    L.lamp("bar", "The Sand Bar", 0, 5, 2)
    L.lamp("lagoon", "The Lagoon", 3, 4, -5)
    L.talk("busy", "laghu", 0, [
        ("laghu", "There are turtles, prince. And the water is going away from them."),
        ("angada", "Did you tell Nala?"),
        ("laghu", "He said, \"After the seventeenth course.\" I do not think that turtles know about courses."),
        ("angada", "No. Come on."),
    ], calls="Prince, are you very busy?")
    L.ally("laghu")
    L.step("carry", "turtles", "The Slow Ones", 1, "Carry the turtles to the open water", items=[L.at(1, -3, 2), L.at(1, 3, 3), L.at(2, 0, -3)], to=[L.at(2, 4, 3) + [0]], what="turtle", name="A turtle", pace=0.7, done=("Three", "The oldest looks back, and nods. Or perhaps that is only how turtles swim."))
    L.fight("hunters", "Easy Meat", 2, "warrior scout archer scout warrior", "Drive the raiders off the stranded animals", done=("Not today", "The dolphins have stopped crying. They were listening."))
    L.step("marks", "nets", "Cut the Nets", 3, "Tear the nets off the dolphins", what="thorns", by="blow", blows=1, marks=[L.at(3, -3, 3), L.at(3, 3, 3), L.at(3, 0, 0), L.at(3, -4, -2)], done=("Gone like arrows", "They jump three times for the joy of it."))
    L.step("carry", "sand", "Somebody Is Helping", 4, "Bring sand and small stones, like the squirrel", items=[L.at(3, 3, -1), L.at(4, -4, -2), L.at(4, 4, -2)], to=[L.at(4, 0, 2) + [0]], what="sack", name="Sand for the cracks", pace=0.9,
           intro="A squirrel rolls in the sand, runs up the bridge, shakes itself, and runs back. Over and over. It is out of breath.", each=[["laghu", "It has done more trips than you, prince."]], done=("The cracks are full", "The big stones do not rock any more. Nobody else had noticed that they did."))
    L.d["folk"].append({"at": L.at(4, -4.5, 3), "yaw": 90, "look": "jambavan", "tint": "c8a080", "when": ["done:nets"]})
    L.stand("rama", 4, 2, 4)
    L.talk("stripes", "rama", 4, [
        ("bear", "Ha! Look at it! It thinks that it is building a bridge!"),
        ("rama", "It is building a bridge."),
        ("bear", "My lord, it carries a spoonful!"),
        ("rama", "How much do you carry, compared with what you are able to? It carries all it can. Come here, little one."),
        ("angada", "He is... he is thanking it."),
        ("rama", "I could not do this without you. I thought that somebody ought to say so."),
        ("angada", "(Three stripes, where his fingers were. He shot my father from behind a tree. And he bends down for a squirrel. I do not know what to do with that.)"),
    ], place=False, title="Three Stripes", calls="Wait. Do not laugh.")
    L.card("squirrel", "The Squirrel's Stripes", "Later tradition", "Ranganatha Ramayana (Telugu), and folk tales all over India", "Valmiki does not tell this story. It appears in the Telugu Ranganatha Ramayana and lives on in every Indian language: a squirrel rolls in the sand and shakes it out on the bridge to fill the cracks. When the vanaras laugh, Rama strokes its back, and his fingers leave the stripes that the palm squirrel wears to this day.\n\nPeople still say \"a squirrel's service\" for a small thing given with a whole heart.", "grove", [0.5, 0.6, 0.5])
    L.step("gift", "hold", "The Ocean Remembers", 4, "Thank the sea for bearing the bridge", area=L.at(4, 0, -5) + [5], gives="ocean", says="You carried mine, when you had your own to carry. Take a drop of me. Whatever it touches, I will hold up, for a little while.", done=("The Ocean's Hold", "One drop of the sea hangs over your palm, perfectly round."))
    L.fight("try", "Hold Them Up", 4, "warrior brute warrior scout brute archer", "Use the Ocean's Hold", done=("They hang in the air", "They look very surprised. Then they fall."))
    L.ending("Something Came Open", "Something in him has been closed since the duel. He notices it only now, because it has come open.")
    L.temples((1, "relief_wall"), (3, "lamp_tower"), (0, "hill_shrine"))
    return L


@level
def whirlpool():
    L = Level("c4_58_whirlpool", 58, 4, "The Whirlpool", [(0, 0, 7), (2, 20, 6), (-2, 38, 7), (2, 54, 6), (0, 78, 14)], realm="bridge", sky=("evening", "clouds"), source="Side story", gift="ocean",
              intro="On the third day the sea opens like a mouth, and begins to eat the bridge.", goal="Reach the broken span")
    span(L, 19, 26)
    L.film("opening", ("search", [0.6, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 22", "On the second day, twenty yojanas. A storm broke the work apart, and they tied it together again. On the third day the water ahead of them began to turn."))
    L.lamp("span", "The Third Day's Span", 0, 5, 1)
    L.lamp("edge", "The Edge of the Whirl", 3, 4.5, -2)
    L.talk("turning", "nala", 0, [
        ("nala", "Eleven stones. It took eleven stones, all from the same pier, and it chewed them."),
        ("nila", "I threw a rock at it. A round one."),
        ("nala", "It has chains on it, prince. I saw them when it turned over. Old iron, sunk right into the hide. Something is pulling it."),
        ("angada", "It is not hungry, then. It is hurting."),
    ], calls="Do not go any further! Not that way!", others=[("nila", -2.4, 2)])
    L.leave("nala", "nila")
    L.hazard("rocks", 2, 14, 1.8, 12, when=["done:t_turning", "!done:run"])
    L.step("marks", "ropes", "Tie It Down", 1, "Drive the mooring posts", what="timber", by="blow", blows=2, marks=[L.at(1, -3, 1), L.at(1, 3, 1), L.at(1, 0, 4)], guards=L.foes(1, "scout scout", 5), done=("It holds, for now", "The ropes sing like the strings of a veena."))
    L.fight("sorcerers", "Those Who Hold the Chain", 2, "sorcerer warrior archer sorcerer scout", "Beat the sorcerers who drive the beast", done=("The chain goes slack", "But the hooks are still in."))
    L.step("reach", "run", "Towards the Whirl", 3, "Cross the broken span", done=("It looks at you", "One eye, as big as a door, and quite mad with pain."))
    L.boss("makara", 4, "Break the chains of the makara", lamp="edge", ring=15.5, burnt=0)
    L.card("makara", "The Beast That Varuna Rides", "Side story", "Indian art and temple carving", "The makara is part crocodile, part elephant, part fish. Varuna rides one, and so does the river goddess Ganga. You can find it carved over the doors of temples all over India, with garlands pouring out of its mouth.\n\nThis makara, and its rescue, are ours. In Valmiki the Ocean keeps his promise and sends nobody against the bridge.", "ravana", [0.5, 0.6, 0.5], when=["stage:won"])
    L.ending("It Holds the Bridge", "It sinks without a sound. Then the sagging span rises, a hand's breadth at a time, and stays up. Something very large is underneath, and it means to be useful.")
    return L


@level
def shore():
    L = Level("c4_60_shore", 60, 4, "Lanka's Shore", [(0, 0, 7), (2, 24, 6), (-2, 48, 7), (2, 72, 7), (0, 96, 10), (4, 118, 9)], realm="bridge", sky=("dusk", "mist"), source="Valmiki, Yuddha Kanda 22 and 24, and a side story", gift="ocean",
              intro="The last stones are laid in fog. Then the fog lifts.", goal="Be the first across")
    span(L, 21, 24)
    L.d["sky"] = {"time": "morning", "weather": "mist", "changes": []}
    L.lamp("fog", "The Fifth Day", 0, 5, 1)
    L.lamp("beach", "The Last Stone", 3, 4.5, -3)
    for i in (0, 1, 2, 3):
        L.folk(i, "runner:c0a070 jambavan:c8a080 chapala:e8703c runner:f0d890", 6, turn=60, arc=300)
    L.d["stakes"] = [L.at(4, -6, -3), L.at(4, 6, -2), L.at(5, -5, 2)]
    L.talk("ride", "lakshmana", 0, [
        ("lakshmana", "Can you see it?"),
        ("angada", "Gold. On a mountain. It looks like a lamp that somebody left burning."),
        ("lakshmana", "Rama goes on Hanuman's shoulders. I thought... if you would not mind it again."),
        ("angada", "You are heavier than you were."),
        ("lakshmana", "It is the arrows."),
        ("angada", "Hold on to my crown. Not the ears."),
    ], calls="Angada. The fog is lifting.")
    L.leave("lakshmana")
    L.escort("across", "A Hundred Yojanas", 0, 4, "Run to the end of the bridge with Lakshmana", "lakshmana", rides=True, begin="Take Lakshmana on your shoulders", waves=[(0.4, 2, "scout scout warrior"), (0.72, 3, "archer warrior scout archer")],
             asks="Whenever you are ready.", thanks="Put me down here. I would like to walk the last step.", danger="On the left! I have him.", sky={"time": "morning", "weather": "clear"}, done=("Everybody who built it saw you run on it", "They are shouting your name. You had not known that they knew it."))
    L.stand("lakshmana", 4, 4, 0)
    L.fight("landing", "The First to Jump", 4, "warrior warrior brute archer scout warrior", "Take the beach", done=("One foot on Lanka", "The sand here is red."))
    L.step("defend", "banner", "The Banner on the Beach", 5, "Hold the banner until the army has crossed", at=L.at(5, 0, 1), what="lamp", name="Rama's banner", hp=360, every=22, begin="Plant the banner",
           waves=[L.wave(5, "warrior scout archer warrior", 8.4, 0), L.wave(5, "brute brute archer scout", 8.4, 40), L.wave(5, "warrior sorcerer brute archer warrior", 8.4, 70)], lost="The banner falls. Plant it again", done=("They come out of the fog", "And they do not stop coming until night."))
    L.stand("shuka", 5, 2, 5)
    L.stand("rama", 5, -2.6, 5)
    L.talk("free", "shuka", 5, [
        ("rama", "The bridge is finished. Untie him."),
        ("shuka", "You are letting me go? I have seen all of it. I know every number. I shall have to tell him."),
        ("rama", "Tell him everything. Do not make it smaller, and do not make it bigger."),
        ("shuka", "You should have let them have me, Angada. That first day. It would have been so much simpler."),
        ("angada", "I know. Go on. Your lentils are getting cold."),
    ], place=False, title="Set Him Free")
    L.leave("shuka")
    L.card("fivedays", "Five Days", "Valmiki", "Yuddha Kanda 22", "Fourteen yojanas on the first day, twenty on the second, twenty-one on the third, twenty-two on the fourth and twenty-three on the fifth: a hundred yojanas long and ten wide. It shone in the sea, says Valmiki, like the parting in a woman's hair, or like the Milky Way in the sky.\n\nHanuman carried Rama across it, and Angada carried Lakshmana.", "search", [0.5, 0.45, 0.8])
    L.ending("More Fires Than Stars", "That night the army lights its fires round Lanka, and there are more of them than stars.", kicker="End of Chapter Four")
    L.film("ending",
           ("shuka", [0.5, 0.45, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 25 to 29", "Shuka told Ravana everything, no smaller and no bigger. He even said, \"Give her back.\" Ravana called him a coward and drove him out of the hall. It was the first honest report that he had made in years."),
           ("ravana", [0.45, 0.4, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 38 to 41", "From the top of Suvela hill Sugriva saw Ravana on his tower, and before anybody could speak he had leapt over, torn off his crown and wrestled him on his own roof. Rama scolded him. Angada scolded him for longer."))
    L.temples((5, "split_gate"), (4, "guardian"))
    return L
