"""Chapter 6, Home: what kind of man he is when nobody needs him to fight."""
from kit import level, Level, KISHKINDHA, RISHYAMUKHA


@level
def raiders():
    L = Level("c6_94_raiders", 94, 6, "The Last Raiders", [(0, 0, 8), (14, 14, 7), (4, 34, 9), (-14, 46, 8), (-2, 66, 8), (12, 80, 9)], realm="hills", sky=("morning", "rain"),
              source="Side story, and Valmiki, Uttara Kanda 15", intro="Three friends, a few thieves and a pile of stolen treasure. It is almost like the beginning.", goal="Bring back what was stolen")
    L.film("opening",
           ("ravana", [0.5, 0.5, 0.6], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 109 to 112", "They burned Ravana on sandalwood, like a king. Angada stood beside Vibhishana until the fire was out, because somebody had once done that for him. Then Lanka had a new king, and vanaras and rakshasas carried the same beams."),
           ("search", [0.5, 0.45, 0.5], [0.5, 0.4, 0.8], "Valmiki, Yuddha Kanda 114 to 118", "Sita came to Rama. She walked through the fire, and Agni himself gave her back, and not one flower in her hair was singed."),
           ("grove", [0.5, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 120", "\"Ask for anything,\" said Indra to Rama. \"The vanaras who died for me,\" said Rama. \"Let them live.\" It began to rain. All over the field they sat up, as if from sleep. The last of them, by the southern gate, asked how many knots he had missed."))
    L.d["sky"] = {"time": "morning", "weather": "rain", "changes": []}
    L.build("gopuram_old", 2, -14, -6, 1.2, 0.8)
    L.build("pillar", 3, -8, 3, 0.4, 0.9)
    L.build("hut", 4, 11, 3, -1.5, 0.95)
    L.lamp("road", "The Hill Road", 0, 6, 1)
    L.lamp("cache", "The Thieves' Camp", 3, 5, -4)
    L.talk("again", "laghu", 0, [
        ("laghu", "So Indra gives everybody back, and what do I get? Forty-one knots behind."),
        ("chapala", "He has not stopped talking since he woke up."),
        ("angada", "Good."),
        ("laghu", "Prince, you have been looking at me like that for three days."),
        ("angada", "Like what?"),
        ("laghu", "As if I might run out."),
        ("chapala", "Some of Ravana's captains are in these hills, with everything that they could carry. It is only the three of us. The army is asleep."),
        ("angada", "Three was enough the first time."),
    ], calls="Prince! Tell her that I am NOT too thin!", others=[("chapala", -2.2, 2)])
    L.ally("laghu")
    L.ally("chapala")
    L.card("boon", "Indra's Gift", "Valmiki", "Yuddha Kanda 120", "After the victory Indra offers Rama a wish. Rama asks for the vanaras and bears who died for him: let them stand up again, whole and without wounds, and let there be roots, fruit and clear rivers wherever they live, even out of season.\n\nIndra says that it is a great thing to ask. And then they rise, astonished, like people who have slept.", "grove", [0.5, 0.45, 0.7])
    L.fight("captain1", "The First Captain", 1, "warrior scout warrior archer", "Beat the captain on the road", done=("He drops the sack and runs", "Let him run. He is only frightened."))
    L.step("marks", "scared", "They Are Only Boys", 2, "Tell the frightened ones to go home", what="scared", marks=[L.at(2, -4, 2), L.at(2, 4, 3), L.at(2, 0, 5)], each=[["Young raider", "You are not going to... no? Really?"], ["Young raider", "Is it true that Vibhishana is king?"], ["Laghu", "Go home. Your mothers will want to know how tall you are."]], done=("Three less", "It is much quicker than fighting. Why did nobody tell you?"))
    L.fight("captain2", "The Last Captain", 3, "brute brute sorcerer archer warrior", "Beat those who will not stop", done=("Now it is over", "You wait for somebody else to come out of the trees. Nobody does."))
    L.step("carry", "treasure", "Stolen Twice", 4, "Bring the treasures to the carts of their owners", items=[L.at(3, -3, 3), L.at(3, 3, 3), L.at(4, -4, -3), L.at(4, 4, -3)], to=[L.at(4, -2, 3) + [0], L.at(4, 0, 4) + [0], L.at(4, 2, 3) + [0], L.at(4, 4, 2) + [0]], what="chest", name="A stolen chest", pace=0.7,
           each=[["laghu", "\"Property of Kubera.\" It is written on the bottom. Ravana never looked at the bottom."], ["chapala", "This one is somebody's wedding."], ["laghu", "This is just spoons."]], done=("Everything is back", "Except for one piece. Somebody small and green has just flown away with it."))
    L.step("gift", "kubera", "The Lord of Treasures", 5, "Give thanks", area=L.at(5, 0, 3) + [5], gives="kubera", says="My brother took it from me, and you give it back without counting it. Then borrow it, for one evening. She is called Pushpaka. She goes where you think.", sky={"time": "evening", "weather": "clear"}, done=("Kubera's chariot", "It is made of flowers and gold, and it hums."))
    L.card("pushpaka", "The Flying Chariot", "Valmiki", "Uttara Kanda 15", "Pushpaka, \"the flowery one\", was made by Vishvakarma and belonged to Kubera, lord of treasures. Kubera was Ravana's elder half-brother and the first king of Lanka. Ravana drove him out and took the city and the chariot from him.\n\nAfter the war Rama flies home in it, and then sends it back to its owner.", "council", [0.5, 0.35, 0.5])
    L.ending("One Piece Missing", "\"That was Shuka,\" says Laghu. \"Wasn't it? He looked back.\"")
    L.temples((1, "well"), (2, "mandapa_ruin"), (4, "lamp_tower"), (5, "hill_shrine"))
    return L


@level
def laststand():
    L = Level("c6_95_laststand", 95, 6, "Shuka's Last Stand", [(0, 0, 9), (14, 26, 6), (-10, 50, 6), (0, 78, 14)], realm="isle", sky=("evening", "clear"),
              source="Later tradition, the Adhyatma Ramayana, and a side story", gift="kubera", intro="The curse is coming loose. As a rakshasa he could forget what he had done. As a man he will have to remember.", goal="Catch Shuka")
    L.d["scatter_hills"] = False
    L.lamp("rock", "The Landing Rock", 0, 5, 2)
    L.lamp("last", "The Bare Island", 3, -11, -9)
    a, b = L.at(1), L.at(2)
    L.talk("reins", "laghu", 0, [
        ("laghu", "He took a cup. A clay cup, prince. All that gold, and he took a cup."),
        ("angada", "Then it is his."),
        ("laghu", "Are you going to kill him?"),
        ("angada", "I do not know."),
        ("laghu", "You always know."),
        ("angada", "Yes. That is what worries me."),
    ], calls="Prince, can I drive? No? All right.")
    L.leave("laghu")
    L.step("flight", "chase", "Through the Evening Clouds", 0, "Chase Shuka through the sky", begin="Take the reins", tint="ffd27a", bolts=3.5,
           rings=[L.at(0, 6, 10) + [7], a + [13], L.at(1, 4, 14) + [19], b + [15], L.at(2, -8, -10) + [10], L.at(1, 12, -8) + [16], L.at(0, -10, 14) + [20], b + [22], L.at(2, 8, 12) + [12], L.at(3, -6, -8) + [8]],
           foe={"name": "Shuka", "body": "scout", "blows": 3, "says": ["You should have let them have me!", "Why do you never do the simple thing?", "Let me go. Let me stay what I am!"]}, done=("They fall together", "Out of the gold, down on to a bare rock in the sea."))
    L.boss("shuka", 3, "Stop Shuka", lamp="last", ring=15.0)
    L.card("shukafree", "Neither Cling nor Scorn", "Later tradition", "Adhyatma Ramayana, Yuddha Kanda", "In the Adhyatma Ramayana Shuka goes back to Ravana, tells him the truth and praises Rama before him. With that the curse ends. He becomes a sage again and goes back to his forest.\n\nThis game lets it take longer. Vali's last advice to Angada was: do not cling too much, and do not love too little. Both are great faults. Keep to the middle.", "shuka", [0.5, 0.5, 0.5], when=["stage:won"])
    L.ending("Use My Name", "\"Vajradamshtra is dead,\" said Angada. \"And a hut can be built again.\" In the morning an old man in bark clothes asked him to use his name. He had missed hearing it.")
    L.temples((1, "relief_wall"), (2, "round_ruin", 0.8), (3, "rock_peak"))
    return L


@level
def coronation():
    L = Level("c6_99_coronation", 99, 6, "Coronation", [(0, 0, 9), (14, 16, 8), (0, 36, 10), (-16, 48, 8), (0, 68, 11)], realm="garden", paved=1, slab=[0.62, 0.56, 0.47], sky=("evening", "clear"),
              source="Valmiki, Yuddha Kanda 121 to 128", intro="Ayodhya, from its rooftops to its river, is lamps.", goal="Help to crown Rama")
    L.film("opening",
           ("search", [0.5, 0.5, 0.6], [0.5, 0.4, 0.95], "Valmiki, Yuddha Kanda 121 to 123", "They all flew home in one chariot. \"There is the bridge,\" said Rama to Sita. \"There is the cave where I waited for the rain to stop.\" She asked for one more stop, in Kishkindha. She would not go home without the vanara women. Tara did not ask about the war. She asked Angada what he had eaten."),
           ("council", [0.5, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 125 to 127", "For fourteen years Bharata had ruled from a hut, with his brother's sandals on the throne. Angada stood in the crowd and watched two brothers run towards each other. He looked across at Sugriva. Some brothers get this, and some do not."))
    L.d["country"] = {"hills": 0.4, "places": [dict(KISHKINDHA, name="Ayodhya", note="The city that nobody can conquer")]}
    L.d["halls"] = [{"at": L.at(4), "deep": 12, "wide": 9, "cloth": "c4700c", "stone": "a89878"}]
    L.d["trail"].append([0, 58, 0, 80, 9])
    L.keep.append([0, 68, 16])
    L.build("hall", 4, 0, 31, 3.14, 1.0)
    L.build("gopuram", 0, 0, -14, 0.0, 1.2)
    for q in [(1, 12, 3, -1.5), (2, -14, 4, 1.4), (3, 2, 15, 3.0)]:
        L.build("mandapa", *q, 1.0)
    for q in [(2, -8, -5), (2, 8, -5)]:
        L.build("pillar", *q, 0.0, 1.0)
    L.lamp("gate", "The Gate of Ayodhya", 0, 6, 1)
    L.lamp("street", "The Street of Lamps", 2, 6, -4)
    crowd = "prince:f0d8c0 lady:f0d8c0 prince:d8b898 lady:e8c8a8 prince:fff0e0 lady"
    L.folk(0, "prince:f0d8c0 lady:f0d8c0 prince:d8b898 lady runner:c0a070", 7.4, turn=40, arc=280)
    L.folk(2, crowd, 8.4, turn=30, arc=310)
    L.folk(4, crowd + " jambavan hanuman king:f2d2a4", 9.4, turn=60, arc=250)
    L.talk("shoes", "chapala", 0, [
        ("chapala", "They asked us to wear shoes, prince. Out of politeness. I have fallen over four times."),
        ("angada", "Where is Laghu?"),
        ("chapala", "He went to thank the cooks."),
        ("angada", "When?"),
        ("chapala", "This morning."),
        ("angada", "I see. And the water? They cannot begin without the water of the four seas and five hundred rivers."),
        ("chapala", "The jars are standing by the well. Everybody was afraid of spilling them."),
    ], calls="Prince! Do I look like a person?")
    L.step("carry", "water", "Five Hundred Rivers", 1, "Carry the sacred water through the crowd", items=[L.at(1, -4, 2), L.at(1, 4, 2), L.at(1, 0, 4)], to=[L.at(4, 0, 3) + [0]], what="jar", name="A jar of river water", pace=0.7, each=[["Priest", "The Ganga! Thank you. Mind the step."], ["Priest", "The eastern sea. It is still a little cross."]],
           done=("Not a drop", "Somebody in the crowd claps. Then all of them do."))
    L.step("marks", "lamps", "Lamps for the Road", 2, "Light the lamps along the street", what="diya", hold=0.6, verb="Light it", marks=[L.at(2, -5, 2), L.at(2, 5, 2), L.at(2, 0, 6), L.at(3, 4, -2), L.at(3, -3, 3)], sky={"time": "night", "weather": "clear"}, done=("The whole street", "From above it must look as if the sky had come down to have a look."))
    L.step("alike", "laghu_find", "In the Kitchens", 3, "Find Laghu among the cooks", look="runner", verb="Tap him on the shoulder", right="Mmf! Prince! I can explain!", wrong="I am only the cook, sir!", rounds=[{"at": [L.at(3, -3, 2), L.at(3, 0, 4), L.at(3, 3, 2), L.at(3, 4, -1)], "sign": "eyes", "foes": []}], done=("Found", "He has promised the cooks to marry all of them."))
    L.stand("rama", 4, 0, 4.6, size=1.0)
    L.stand("sita", 4, 1.7, 4.9)
    L.stand("lakshmana", 4, -1.9, 4.9)
    L.stand("tara", 4, 5, 3)
    L.talk("armlets", "rama", 4, [
        ("rama", "Pearls for Hanuman. And for Sugriva a garland like the sun. Where is Angada?"),
        ("angada", "Here, my lord."),
        ("rama", "Hold out your arms."),
        ("rama", "These are called angadas. Armlets. So I am giving you your own name. It seemed to me that you had carried it a long way."),
        ("angada", "..."),
        ("rama", "(He fastens them himself. He takes some time over the second one.)"),
        ("angada", "(Neither of them says anything about Vali. Both of them know.)"),
        ("sita", "Thank you for sitting down on that beach, prince. If you had not, the vulture would never have looked."),
    ], place=False, title="A Pair of Armlets", calls="Is Angada here? Let him through, please.")
    L.card("armlets", "Angada's Angadas", "Valmiki", "Yuddha Kanda 128", "Rama is crowned with water brought from the four seas and five hundred rivers. Then he gives gifts. Sugriva receives a golden garland, shining like the rays of the sun, and Angada a pair of armlets, set with cat's-eyes and jewels like moonbeams.\n\nThe Sanskrit word for an armlet worn on the upper arm is angada. Sita gives her own pearls to Hanuman.", "council", [0.5, 0.5, 0.55])
    L.ending("His Own Name", "On the way out Tara takes hold of his arm, and turns the armlet to the light, and says that it suits him. And has he eaten?")
    L.temples((1, "mandapa"), (2, "tank"), (2, "lamp_tower"), (3, "tower_b"), (4, "lion_seated", 1.3), (4, "pillar_yali"), (0, "tower_a"))
    return L


@level
def homecoming():
    L = Level("c6_100_home", 100, 6, "Homecoming", [(0, 0, 10), (16, 16, 9), (2, 36, 9), (-16, 48, 9), (-4, 70, 9), (12, 84, 8), (2, 104, 9)], realm="jungle", sky=("morning", "clear"),
              source="Valmiki, Yuddha Kanda 128 and Uttara Kanda 108, and a side story", intro="Kishkindha holds games, in honour of the living and of the dead.", goal="Go home")
    L.d["country"] = {"hills": 1, "places": [dict(KISHKINDHA, at=[190, 150]), RISHYAMUKHA]}
    L.build("hall", 0, 0, -18, 0.0, 0.9)
    L.build("hut", 1, 13, 3, -1.5, 1.0)
    L.build("hut", 3, -12, 3, 1.5, 1.0)
    L.build("arch", 5, 0, 0, 0.5, 1.1)
    L.lamp("square", "The Festival Ground", 0, 7, 1)
    L.lamp("ring", "The Wrestling Ring", 3, 6, -4)
    L.lamp("grove", "The Burned Grove", 4, 6, -4)
    L.folk(0, "runner:c0a070 chapala:e8703c runner:f0d890 jambavan:c8a080 queen runner:d8b080 chapala", 8, turn=40, arc=290)
    L.folk(1, "runner:c8b088 jambavan runner chapala:e8703c", 7.6, turn=60, arc=220)
    L.folk(3, "runner:f0d890 runner:b8a0c8 chapala jambavan:c8a080 runner", 7.6, turn=200, arc=240)
    L.stand("mainda", 0, 4, 5)
    L.stand("dvivida", 0, 5.4, 4)
    L.talk("games", "nala", 0, [
        ("nala", "The rules are simple. Three stones, in order. If it rings, you win."),
        ("angada", "And if it does not ring?"),
        ("nala", "Then I shall be polite about it."),
        ("mainda", "We have bet on you, prince."),
        ("dvivida", "I have bet on Nala."),
        ("mainda", "WHAT?"),
    ], calls="Prince! You are first!")
    L.step("carry", "stones", "Against Nala", 1, "Set three stones, in order", items=[L.at(1, -4, 2), L.at(1, 4, 2), L.at(1, 0, -3)], to=[L.at(1, -2, 4) + [0.8], L.at(1, 0, 4.6) + [1.5], L.at(1, 2, 4) + [0.8]], what="block", name="Contest stone", makes="steps", in_order=True, pace=0.75, done=("It rings", "\"A little flat,\" says Nala. He is smiling so much that he has to turn away."))
    L.step("marks", "trees", "Against Nila", 2, "Race Nila through the trees", what="garland", secs=40, begin="Race", rival={"name": "Nila", "look": "chapala", "tint": "e8703c"}, marks=[L.at(2, 4, 3), L.at(2, -3, 5), L.at(3, 5, -4), L.at(3, 0, 2), L.at(3, -3, -4), L.at(2, 0, -3)], late="Nila is there already, eating. Again?", done=("By a tail", "\"I had honey on my feet,\" says Nila. \"I want that written down.\""))
    L.step("stand", "hanuman", "Against Hanuman", 3, "Stand firm against Hanuman", tries=4, quick=1.1, begin="Plant your foot", who=[["Hanuman", "hanuman", "Ready? I shall be gentle."], ["Hanuman", "hanuman", "That was gentle. Now a little less."], ["Hanuman", "hanuman", "Hm! Who taught you that?"], ["Hanuman", "hanuman", "Very well, prince. A draw. I do not say that to many people. I have never said it, in fact."]], lost="He lets nobody win. Try again", done=("A draw", "The whole of Kishkindha falls out of the trees shouting."))
    L.stand("jambavan", 3, 4, 4)
    L.talk("bearsaid", "jambavan", 3, [
        ("jambavan", "I walked round the world once, when it was new. I thought that I had seen everything."),
        ("jambavan", "Your father was the strongest vanara I ever knew. He never learned to wait. You did."),
        ("angada", "It took me long enough."),
        ("jambavan", "It takes everybody long enough, child. Go on. There is somebody watering trees up there."),
    ], place=False, title="What the Old Bear Said", calls="Child. Sit with me for a moment.")
    L.stand("shuka", 4, 2, 3)
    L.talk("saplings", "shuka", 4, [
        ("shuka", "Forty-three. I lost two to the deer."),
        ("angada", "This was the grove of lamps."),
        ("shuka", "I know what it was. I pointed at it."),
        ("angada", "..."),
        ("shuka", "It will take sixty years. I am in no hurry. My wife used to say that I had no patience at all."),
        ("angada", "They are good trees, Shuka."),
        ("shuka", "Say it again. Not the trees. The other thing."),
        ("angada", "Shuka."),
        ("shuka", "Thank you."),
    ], place=False, title="The Saplings", calls="Mind where you put your feet, prince.", sky={"time": "evening", "weather": "clear"})
    L.stand("sugriva", 5, 2, 3)
    L.talk("honey", "sugriva", 5, [
        ("sugriva", "I brought two cups. The bees say it is a good year."),
        ("angada", "Uncle, are you nervous?"),
        ("sugriva", "I took your father's kingdom. I have been trying for two years to work out how to say something about that."),
        ("angada", "You came to look for me with a lamp. You asked me to go and stop Narantaka. You laughed about the honey. You have been saying it all the time."),
        ("sugriva", "...It will be yours one day. All of it. I only wanted you to know that I know whose it is."),
        ("angada", "Drink your honey, uncle."),
        ("sugriva", "The roof race is a tradition, you know. Somebody has to hold the record."),
    ], place=False, title="Two Cups of Honey", calls="Angada. Up here.")
    L.card("kingangada", "What Came After", "Valmiki", "Uttara Kanda 108", "Years later, when Rama's time on earth came to its end, Sugriva wished to go with him. Before he left he made Angada king of Kishkindha.\n\nThat is the last that Valmiki tells of him: the boy whose father was shot from behind a tree, who sat down on a beach to die, whose foot nobody could move. He became king, and he was given the kingdom by the uncle he had once feared the most.", "kishkindha", [0.5, 0.45, 0.8])
    L.step("marks", "last_run", "Somebody Must Hold the Record", 5, "Run!", what="garland", secs=45, begin="Run, with every small vanara in Kishkindha behind you", rival={"name": "The little ones", "look": "runner", "tint": "e0b070"}, marks=[L.at(5, 3, 5), L.at(5, -4, 8), L.at(6, 5, -6), L.at(6, 0, 0), L.at(6, -4, 4), L.at(6, 0, 7)], late="They have beaten you! They will never let you forget it. Again", done=("The record stands", "For once, they nearly won."))
    L.ending("Home", "Kishkindha is yours to roam. Every level can be played again.", kicker="The End")
    L.film("ending",
           ("kishkindha", [0.5, 0.45, 0.45], [0.5, 0.45, 0.95], "Side story, the end", "He stood on the roof at the end of the race, out of breath, with forty small vanaras hanging on to him. The lamps were being lit. Down there somebody was laughing exactly like his father."),
           ("angada", [0.5, 0.4, 0.45], [0.5, 0.5, 0.9], "Valmiki, Kishkindha Kanda 22", "Know the time and the place. Bear what is pleasant and what is not. Do not love too much, or too little. He had it all by heart now. He looked round, to see who wanted to hear it."))
    L.temples((0, "stone_chariot"), (1, "tank"), (2, "royal_platform", 0.8), (3, "mandapa"), (4, "lamp_tower"), (5, "well"), (6, "tower_b"))
    return L
