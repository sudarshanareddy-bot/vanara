"""Chapter 6, Home: what kind of man he is when nobody needs him to fight."""
from kit import level, Level, KISHKINDHA, RISHYAMUKHA


@level
def raiders():
    L = Level("c6_94_raiders", 94, 6, "The Last Raiders", [(0, 0, 8), (14, 14, 7), (4, 34, 9), (-14, 46, 8), (-2, 66, 8), (12, 80, 9)], realm="hills", sky=("morning", "rain"),
              source="Side story, and Valmiki, Uttara Kanda 15", intro="Ravana is dead, but some of his captains have fled into the hills with the treasures of a hundred cities.", goal="Bring back what was stolen")
    L.film("opening",
           ("ravana", [0.5, 0.5, 0.6], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 109 to 112", "They burned Ravana on sandalwood, with the honours of a king. \"Death ends all enmity,\" said Rama. \"He is my brother now, as he is yours.\" Angada stood beside Vibhishana until the fire was out. He knew what it was to light it."),
           ("search", [0.5, 0.45, 0.5], [0.5, 0.4, 0.8], "Valmiki, Yuddha Kanda 114 to 118", "Sita came to Rama. Before gods and men she walked into the fire, and Agni himself bore her out of it, unhurt, and gave her back to him. The flowers in her hair had not withered."),
           ("grove", [0.5, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 120", "\"Ask what you will,\" said Indra to Rama. \"Let those who died for me live again,\" said Rama. A rain fell from heaven. All over the field the vanaras rose, as if from sleep. And by the southern gate, Laghu opened his eyes."))
    L.d["sky"] = {"time": "morning", "weather": "rain", "changes": []}
    L.build("gopuram_old", 2, -14, -6, 1.2, 0.8)
    L.build("pillar", 3, -8, 3, 0.4, 0.9)
    L.build("hut", 4, 11, 3, -1.5, 0.95)
    L.lamp("road", "The Hill Road", 0, 6, 1)
    L.lamp("cache", "The Thieves' Camp", 3, 5, -4)
    L.talk("again", "laghu", 0, [
        ("laghu", "I dreamed that I was in the grove of lamps, my prince, and every one of them was burning."),
        ("chapala", "He was dead. I held him. I do not know how to stop looking at him."),
        ("angada", "Nor do I."),
        ("laghu", "I heard you, prince. When I lay there. You called my name, and I could not answer."),
        ("angada", "You are answering now."),
        ("laghu", "Then I have not missed the end."),
        ("chapala", "Ravana's last captains are in these hills, with all that they could carry. The army is asleep, my prince. Shall I wake them?"),
        ("angada", "Let them sleep. The three of us began this. The three of us shall end it."),
    ], calls="My prince. I am strong enough to walk.", others=[("chapala", -2.2, 2)])
    L.ally("laghu")
    L.ally("chapala")
    L.card("boon", "Indra's Gift", "Valmiki", "Yuddha Kanda 120", "After the victory Indra offers Rama a wish. Rama asks for the vanaras and bears who died for him: let them stand up again, whole and without wounds, and let there be roots, fruit and clear rivers wherever they live, even out of season.\n\nIndra says that it is a great thing to ask. And then they rise, astonished, like people who have slept.", "grove", [0.5, 0.45, 0.7])
    L.fight("captain1", "The First Captain", 1, "warrior scout warrior archer", "Beat the captain on the road", done=("The captain flees", "Let him go. He has no king to fight for any more."))
    L.step("marks", "scared", "They Are Children", 2, "Send the frightened ones home", what="scared", marks=[L.at(2, -4, 2), L.at(2, 4, 3), L.at(2, 0, 5)], each=[["Young raider", "Kill me quickly, prince. I will not beg."], ["Young raider", "Is it true? Vibhishana is king, and there is no more war?"], ["Laghu", "The war is over. No one will hurt you. Go home to your mothers."]], done=("Three more who will live", "The best victory is the one in which no one falls. His father never told him that. He knows it now."))
    L.fight("captain2", "The Last Captain", 3, "brute brute sorcerer archer warrior", "Beat those who will not stop", done=("It is finished", "You wait for the next enemy to come out of the trees. None comes. The war is over."))
    L.step("carry", "treasure", "What Ravana Took", 4, "Bring the treasures back to their owners", items=[L.at(3, -3, 3), L.at(3, 3, 3), L.at(4, -4, -3), L.at(4, 4, -3)], to=[L.at(4, -2, 3) + [0], L.at(4, 0, 4) + [0], L.at(4, 2, 3) + [0], L.at(4, 4, 2) + [0]], what="chest", name="A stolen chest", pace=0.7,
           each=[["laghu", "It bears the seal of Kubera, Ravana's own brother. Ravana robbed his own house first."], ["chapala", "These were a bride's. She was taken on her wedding day."], ["laghu", "Cups and lamps. Somebody's home."]], done=("All of it is returned", "All but one clay cup. A green bird has taken it, and flown out over the sea."))
    L.step("gift", "kubera", "The Lord of Treasures", 5, "Give thanks", area=L.at(5, 0, 3) + [5], gives="kubera", says="All this my brother took from me, and you give it back without asking for a reward. I am Kubera. Take my chariot, Pushpaka, for this one evening. It goes where your heart goes.", sky={"time": "evening", "weather": "clear"}, done=("Kubera's chariot", "It is made of flowers and gold, and it waits for you like a living thing."))
    L.card("pushpaka", "The Flying Chariot", "Valmiki", "Uttara Kanda 15", "Pushpaka, \"the flowery one\", was made by Vishvakarma and belonged to Kubera, lord of treasures. Kubera was Ravana's elder half-brother and the first king of Lanka. Ravana drove him out and took the city and the chariot from him.\n\nAfter the war Rama flies home in it, and then sends it back to its owner.", "council", [0.5, 0.35, 0.5])
    L.ending("The Clay Cup", "\"That was Shuka,\" says Laghu. \"He was a man of prayer once. Where will he go now, prince?\"")
    L.temples((1, "well"), (2, "mandapa_ruin"), (4, "lamp_tower"), (5, "hill_shrine"))
    return L


@level
def laststand():
    L = Level("c6_95_laststand", 95, 6, "Shuka's Last Stand", [(0, 0, 9), (14, 26, 6), (-10, 50, 6), (0, 78, 14)], realm="isle", sky=("evening", "clear"),
              source="Later tradition, the Adhyatma Ramayana, and a side story", gift="kubera", intro="The curse is breaking. A rakshasa could forget what he had done. A man must remember all of it.", goal="Catch Shuka")
    L.d["scatter_hills"] = False
    L.lamp("rock", "The Landing Rock", 0, 5, 2)
    L.lamp("last", "The Bare Island", 3, -11, -9)
    a, b = L.at(1), L.at(2)
    L.talk("reins", "laghu", 0, [
        ("laghu", "Of all that treasure he took one clay cup, my prince. It was his wife's."),
        ("angada", "Then it was never stolen."),
        ("laghu", "He burned the grove, and he sold us to Ravana. Have you come to kill him?"),
        ("angada", "He told Ravana the truth, when it could have cost him his life. I have come to end it. I do not yet know how."),
        ("laghu", "He is afraid of you. He is more afraid of himself."),
        ("angada", "I know. I have seen that look in still water."),
    ], calls="The chariot is ready, my prince. It is listening to you.")
    L.leave("laghu")
    L.step("flight", "chase", "Through the Clouds", 0, "Chase Shuka through the sky", begin="Take the reins", tint="ffd27a", bolts=3.5,
           rings=[L.at(0, 6, 10) + [7], a + [13], L.at(1, 4, 14) + [19], b + [15], L.at(2, -8, -10) + [10], L.at(1, 12, -8) + [16], L.at(0, -10, 14) + [20], b + [22], L.at(2, 8, 12) + [12], L.at(3, -6, -8) + [8]],
           foe={"name": "Shuka", "body": "scout", "blows": 3, "says": ["You should have let them kill me on the shore!", "What life is there for one who has done what I have done?", "Leave me as I am! A rakshasa does not have to remember!"]}, done=("They fall together", "Out of the golden clouds, on to a bare rock in the sea."))
    L.boss("shuka", 3, "Stop Shuka", lamp="last", ring=15.0)
    L.card("shukafree", "Neither Cling nor Scorn", "Later tradition", "Adhyatma Ramayana, Yuddha Kanda", "In the Adhyatma Ramayana Shuka goes back to Ravana, tells him the truth and praises Rama before him. With that the curse ends. He becomes a sage again and goes back to his forest.\n\nThis game lets it take longer. Vali's last advice to Angada was: do not cling too much, and do not love too little. Both are great faults. Keep to the middle.", "shuka", [0.5, 0.5, 0.5], when=["stage:won"])
    L.ending("The Curse Is Ended", "\"Vajradamshtra is dead,\" said Angada, and laid down his mace. \"I will not kill you, Shuka. Live, and plant again what you burned.\" In the morning an old man in a robe of bark stood on the rock, and he was weeping. \"Say my name again,\" he asked.")
    L.temples((1, "relief_wall"), (2, "round_ruin", 0.8), (3, "rock_peak"))
    return L


@level
def coronation():
    L = Level("c6_99_coronation", 99, 6, "Coronation", [(0, 0, 9), (14, 16, 8), (0, 36, 10), (-16, 48, 8), (0, 68, 11)], realm="garden", paved=1, slab=[0.62, 0.56, 0.47], sky=("evening", "clear"),
              source="Valmiki, Yuddha Kanda 121 to 128", intro="After fourteen years the king has come home. All Ayodhya is waiting for him, with its lamps unlit.", goal="Prepare the crowning of Rama")
    L.film("opening",
           ("search", [0.5, 0.5, 0.6], [0.5, 0.4, 0.95], "Valmiki, Yuddha Kanda 121 to 123", "They flew home in Kubera's chariot, and Rama showed Sita the bridge, and the hill where he had waited for the rains to end. At Kishkindha she asked that Tara and all the vanara queens should come with them. Tara held her son's face between her hands, and did not speak."),
           ("council", [0.5, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki, Yuddha Kanda 125 to 127", "For fourteen years Bharata had refused the throne, and set Rama's sandals upon it, and slept upon the ground. Now he ran to meet his brother. Angada saw them embrace. He looked at Sugriva, and Sugriva was weeping. He, too, had had a brother."))
    L.d["country"] = {"hills": 0.4, "places": [dict(KISHKINDHA, name="Ayodhya", note="Ayodhya, the city that no enemy has ever conquered")]}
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
        ("chapala", "The people touch our hands in the street, my prince. They call us the ones who brought her home."),
        ("angada", "Where is Laghu?"),
        ("chapala", "In the king's kitchens. The cooks have heard his story, and will not let him go hungry again."),
        ("angada", "He has earned it."),
        ("chapala", "We all have. But the king is not crowned yet."),
        ("angada", "What is still wanting?"),
        ("chapala", "The water of the four seas and of five hundred rivers. Hanuman and Jambavan have brought it in golden jars. It was asked that you should carry it, my prince."),
    ], calls="My prince! Is this not a wonder?")
    L.step("carry", "water", "Five Hundred Rivers", 1, "Carry the sacred water through the crowd", items=[L.at(1, -4, 2), L.at(1, 4, 2), L.at(1, 0, 4)], to=[L.at(4, 0, 3) + [0]], what="jar", name="A jar of sacred water", pace=0.7, each=[["Priest", "The water of the Ganga. The blessing of heaven on you, prince."], ["Priest", "The water of the eastern sea. The road is open for you."]],
           done=("Not one drop is lost", "The people bow as the water passes, and then as the son of Vali passes."))
    L.step("marks", "lamps", "Lamps for the Road", 2, "Light the lamps along the street", what="diya", hold=0.6, verb="Light it", marks=[L.at(2, -5, 2), L.at(2, 5, 2), L.at(2, 0, 6), L.at(3, 4, -2), L.at(3, -3, 3)], sky={"time": "night", "weather": "clear"}, done=("The street is shining", "A lamp burns in every window of Ayodhya. For fourteen years there was none."))
    L.step("alike", "laghu_find", "In the Kitchens", 3, "Find Laghu among the servants", look="runner", verb="Lay a hand on his shoulder", right="My prince! They asked me to tell them how we found her. I told them all of it, from the beginning.", wrong="My lord? I am only the cook.", rounds=[{"at": [L.at(3, -3, 2), L.at(3, 0, 4), L.at(3, 3, 2), L.at(3, 4, -1)], "sign": "eyes", "foes": []}], done=("Found", "They have written his name in the book of the house, beside the names of the great."))
    L.stand("rama", 4, 0, 4.6, size=1.0)
    L.stand("sita", 4, 1.7, 4.9)
    L.stand("lakshmana", 4, -1.9, 4.9)
    L.stand("tara", 4, 5, 3)
    L.talk("armlets", "rama", 4, [
        ("rama", "To Hanuman, Sita has given her pearls. To Sugriva I give this garland of gold, bright as the sun. Where is Angada, son of Vali?"),
        ("angada", "I am here, my lord."),
        ("rama", "Come to me. Hold out your arms."),
        ("rama", "These were made for the kings of my house. In our tongue they are called angada. I give you your own name, son of Vali. You have carried it with more honour than any king."),
        ("angada", "..."),
        ("rama", "(He fastens them upon Angada's arms with his own hands, before all the kings of the earth.)"),
        ("angada", "(Neither of them speaks of Vali. Both of them are thinking of him.)"),
        ("sita", "You sat down on the shore to die sooner than fail me. I did not know your name then. I shall never forget it."),
    ], place=False, title="The Gift of Rama", calls="Let Angada, son of Vali, come forward.")
    L.card("armlets", "Angada's Angadas", "Valmiki", "Yuddha Kanda 128", "Rama is crowned with water brought from the four seas and five hundred rivers. Then he gives gifts. Sugriva receives a golden garland, shining like the rays of the sun, and Angada a pair of armlets, set with cat's-eyes and jewels like moonbeams.\n\nThe Sanskrit word for an armlet worn on the upper arm is angada. Sita gives her own pearls to Hanuman.", "council", [0.5, 0.5, 0.55])
    L.ending("His Own Name", "Tara turns the golden armlet to the light, and reads her son's name in it. \"Your father sees this,\" she says.")
    L.temples((1, "mandapa"), (2, "tank"), (2, "lamp_tower"), (3, "tower_b"), (4, "lion_seated", 1.3), (4, "pillar_yali"), (0, "tower_a"))
    return L


@level
def homecoming():
    L = Level("c6_100_home", 100, 6, "Homecoming", [(0, 0, 10), (16, 16, 9), (2, 36, 9), (-16, 48, 9), (-4, 70, 9), (12, 84, 8), (2, 104, 9)], realm="jungle", sky=("morning", "clear"),
              source="Valmiki, Yuddha Kanda 128 and Uttara Kanda 108, and a side story", intro="Kishkindha holds the games of victory, in honour of the living and of the dead.", goal="Go home")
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
        ("nala", "Three stones, my prince, as on the first day of the bridge. Let it ring once more for those who did not come home."),
        ("angada", "And if I fail?"),
        ("nala", "You have not failed yet."),
        ("mainda", "All Kishkindha has come to see you, my prince."),
        ("dvivida", "They are singing your name."),
        ("mainda", "As they once sang your father's."),
    ], calls="My prince. The first trial is mine.")
    L.step("carry", "stones", "The Trial of Nala", 1, "Set three stones, in order", items=[L.at(1, -4, 2), L.at(1, 4, 2), L.at(1, 0, -3)], to=[L.at(1, -2, 4) + [0.8], L.at(1, 0, 4.6) + [1.5], L.at(1, 2, 4) + [0.8]], what="block", name="Contest stone", makes="steps", in_order=True, pace=0.75, done=("It rings", "Nala shuts his eyes, and hears a bridge a hundred yojanas long."))
    L.step("marks", "trees", "The Trial of Nila", 2, "Race Nila through the trees", what="garland", secs=40, begin="Race", rival={"name": "Nila", "look": "chapala", "tint": "e8703c"}, marks=[L.at(2, 4, 3), L.at(2, -3, 5), L.at(3, 5, -4), L.at(3, 0, 2), L.at(3, -3, -4), L.at(2, 0, -3)], late="Nila was faster. Run again?", done=("You have won", "\"No one has outrun me since the race for the south,\" says Nila, and embraces you."))
    L.step("stand", "hanuman", "The Trial of Hanuman", 3, "Stand firm against Hanuman", tries=4, quick=1.1, begin="Plant your foot", who=[["Hanuman", "hanuman", "I shall not spare you, my prince. It would not be an honour."], ["Hanuman", "hanuman", "So Ravana's champions pulled, and failed. Now feel the hand that carried a mountain."], ["Hanuman", "hanuman", "You stand as your father stood!"], ["Hanuman", "hanuman", "I have carried mountains, my prince. I cannot move you. No one in the three worlds will ever move you now."]], lost="The son of the Wind is strong. Stand again", done=("You have not been moved", "Hanuman bows to him. Then the whole of Kishkindha rises to its feet."))
    L.stand("jambavan", 3, 4, 4)
    L.talk("bearsaid", "jambavan", 3, [
        ("jambavan", "I saw the ocean churned, child. I saw the gods in their youth. I did not think that anything new would come before I died."),
        ("jambavan", "Your father was the strongest of all vanaras, and strength was all that he had. You have learned to bear, and to forgive, and to wait. You are greater than he was."),
        ("angada", "All that I am, I have from him."),
        ("jambavan", "And from her. And from Sugriva, and from Rama. That is what it is to be a king. Go now. In the grove of lamps someone is waiting for you."),
    ], place=False, title="What Jambavan Saw", calls="Son of Vali. Sit with me once more.")
    L.stand("shuka", 4, 2, 3)
    L.talk("saplings", "shuka", 4, [
        ("shuka", "One tree for every one that burned. I have planted them all."),
        ("angada", "This was the grove of lamps."),
        ("shuka", "I showed them the way to it. I hear it burning every night. By day I plant."),
        ("angada", "..."),
        ("shuka", "I shall not live to sit in their shade. Others will."),
        ("angada", "They will not know who burned it. They will know that someone planted it. Go in peace, Shuka."),
        ("shuka", "Would you say my name once more? As you said it then."),
        ("angada", "Shuka."),
        ("shuka", "I thank you, son of Vali."),
    ], place=False, title="The New Grove", calls="Walk gently, prince. They are very young.", sky={"time": "evening", "weather": "clear"})
    L.stand("sugriva", 5, 2, 3)
    L.talk("honey", "sugriva", 5, [
        ("sugriva", "He loved this honey, your father. I have brought two cups. I did not know if you would come."),
        ("angada", "I have come, uncle."),
        ("sugriva", "I have sat on my brother's throne, and every day I have heard him at the gate. I have no words to ask your pardon, Angada."),
        ("angada", "He forgave you with his last breath. He gave me to you. I was slow to hear it. I hear it now, Father."),
        ("sugriva", "...My son. Kishkindha is yours when I am gone. It was always yours. I have only kept it for you."),
        ("angada", "Then keep it for a long time."),
        ("sugriva", "To Vali."),
    ], place=False, title="Two Brothers, One Son", calls="Angada. Will you sit with me?")
    L.card("kingangada", "What Came After", "Valmiki", "Uttara Kanda 108", "Years later, when Rama's time on earth came to its end, Sugriva wished to go with him. Before he left he made Angada king of Kishkindha.\n\nThat is the last that Valmiki tells of him: the boy whose father was shot from behind a tree, who sat down on a beach to die, whose foot nobody could move. He became king, and he was given the kingdom by the uncle he had once feared the most.", "kishkindha", [0.5, 0.45, 0.8])
    L.step("marks", "last_run", "The Race to the River", 5, "Run!", what="garland", secs=45, begin="Run the race that you ran with your father", rival={"name": "The little ones", "look": "runner", "tint": "e0b070"}, marks=[L.at(5, 3, 5), L.at(5, -4, 8), L.at(6, 5, -6), L.at(6, 0, 0), L.at(6, -4, 4), L.at(6, 0, 7)], late="They were faster. Run again", done=("You are the first at the river", "He is laughing, and he is weeping, and the children are all round him."))
    L.ending("Home", "The road is open to you. Every place can be visited again.", kicker="Son of Vali")
    L.film("ending",
           ("kishkindha", [0.5, 0.45, 0.45], [0.5, 0.45, 0.95], "Side story, the end", "He stood at the river, where he had once lit his father's pyre. The children of Kishkindha were round him, and one after another the lamps were being lit in the city. \"Tell us about King Vali,\" said the smallest."),
           ("angada", [0.5, 0.4, 0.45], [0.5, 0.5, 0.9], "Valmiki, Kishkindha Kanda 22", "\"Know the time and the place,\" said Angada. \"Bear what is dear and what is bitter with the same heart. Love no one too much, and no one too little. My father told me that. Now I will tell you who he was.\""))
    L.temples((0, "stone_chariot"), (1, "tank"), (2, "royal_platform", 0.8), (3, "mandapa"), (4, "lamp_tower"), (5, "well"), (6, "tower_b"))
    return L
