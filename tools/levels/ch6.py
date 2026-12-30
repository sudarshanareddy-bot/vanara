"""Chapter 6, Home: what kind of man he is when nobody needs him to fight."""
import math
from kit import level, shot, Level, KISHKINDHA, RISHYAMUKHA


@level
def raiders():
    L = Level("c6_94_raiders", 94, 6, "The Treasures of a Hundred Cities", [(0, 0, 8), (14, 14, 7), (4, 34, 9), (-14, 46, 8), (-2, 66, 8), (12, 80, 9)], realm="hills", sky=("morning", "rain"),
              source="Side story, and Valmiki's Ramayana, Uttara Kanda 15", intro="Ravana is dead, but some of his captains have fled into the hills with the treasures of a hundred cities.", goal="Recover the stolen treasures")
    L.film("opening",
           ("ravana", [0.5, 0.5, 0.6], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 109 to 112", "They burned Ravana on sandalwood, with the honours of a king. Vibhishana lit the fire with his own hand. Angada stood beside Vibhishana until it was out. He knew what it was to light such a fire."),
           ("search", [0.5, 0.45, 0.5], [0.5, 0.4, 0.8], "Valmiki's Ramayana, Yuddha Kanda 114 to 118", "Sita came to Rama. So that no one on earth might ever doubt her, she walked into the fire before gods and men, and Agni himself bore her out of it, unhurt, and gave her back to him. The flowers in her hair had not withered."),
           ("grove", [0.5, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 120", "\"Ask what you will,\" said Indra to Rama. \"Let those who died for me live again,\" said Rama. A rain fell from heaven. All over the field the vanaras rose, as if from sleep. And by the southern gate, Laghu opened his eyes."))
    L.d["sky"] = {"time": "morning", "weather": "rain", "changes": []}
    L.build("gopuram_old", 2, -14, -6, 1.2, 0.8)
    L.build("pillar_carved", 3, -8, 3, 0.4, 0.9)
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
    L.card("boon", "Indra's Gift", "Valmiki's Ramayana", "Yuddha Kanda 120", "After the victory Indra offers Rama a wish. Rama asks for the vanaras and bears who died for him: let them stand up again, whole and without wounds, and let there be roots, fruit and clear rivers wherever they live, even out of season.\n\nIndra says that it is a great thing to ask. And then they rise, astonished, like people who have slept.", "grove", [0.5, 0.45, 0.7])
    L.fight("captain1", "The First Captain", 1, "warrior scout warrior archer", "Defeat the captain on the road", done=("The captain flees", "Let him go. He has no king to fight for any more."))
    L.step("marks", "scared", "The Young Raiders", 2, "Speak with the frightened raiders", what="scared", people="rakshasa", stays=5.0, marks=[L.at(2, -4, 2), L.at(2, 4, 3), L.at(2, 0, 5)], each=[["Young raider", "Kill me quickly, prince. I will not beg."], ["Young raider", "Is it true? Vibhishana is king, and there is no more war?"], ["Laghu", "The war is over. No one will hurt you. Go home to your mothers."]], done=("Three more who will live", "The best victory is the one in which no one falls. His father never told him that. He knows it now."))
    L.fight("captain2", "The Last Captain", 3, "brute brute sorcerer archer warrior", "Defeat the last captain", done=("It is finished", "You wait for the next enemy to come out of the trees. None comes. The war is over."))
    L.step("carry", "treasure", "The Stolen Treasures", 4, "Gather the stolen treasures", items=[L.at(3, -3, 3), L.at(3, 3, 3), L.at(4, -4, -3), L.at(4, 4, -3)], to=[L.at(4, -2, 3) + [0], L.at(4, 0, 4) + [0], L.at(4, 2, 3) + [0], L.at(4, 4, 2) + [0]], what="chest", name="A stolen chest", pace=0.7,
           each=[["laghu", "It bears the seal of Kubera, Ravana's own brother. Ravana robbed his own house first."], ["chapala", "These were a bride's. She was taken on her wedding day."], ["laghu", "Cups and lamps. Somebody's home."]], done=("All of it is returned", "All but one clay cup. A green bird has taken it, and flown out over the sea."))
    L.step("talk", "kubera", "The Lord of Treasures", 5, "Listen to the lord of treasures", area=L.at(5, 0, 3) + [5], lines=[["Kubera", "All this my brother took from me, and you give it back without asking for a reward. I am Kubera.", 6.0], ["Kubera", "Take my chariot, Pushpaka, for this one evening. It goes where your heart goes.", 6.0]], sky={"time": "evening", "weather": "clear"}, done=("Kubera's chariot", "It is made of flowers and gold, and it waits for you like a living thing."))
    L.card("pushpaka", "The Flying Chariot", "Valmiki's Ramayana", "Uttara Kanda 15", "Pushpaka, \"the flowery one\", was made by Vishvakarma and belonged to Kubera, lord of treasures. Kubera was Ravana's elder half-brother and the first king of Lanka. Ravana drove him out and took the city and the chariot from him.\n\nAfter the war Rama flies home in it, and then sends it back to its owner.", "council", [0.5, 0.35, 0.5])
    L.ending("The Clay Cup", "\"That was Shuka,\" says Laghu. \"He was a man of prayer once. Where will he go now, prince?\"")
    L.temples((1, "well"), (2, "mandapa_ruin"), (4, "lamp_tower"), (5, "hill_shrine"))
    return L


@level
def laststand():
    L = Level("c6_95_laststand", 95, 6, "Shuka Remembers", [(0, 0, 9), (14, 26, 6), (-10, 50, 6), (0, 78, 14)], realm="isle", sky=("evening", "clear"),
              source="Later tradition, the Adhyatma Ramayana, and a side story", gift="vishvakarma", intro="The curse is breaking. A rakshasa could forget what he had done. A man must remember all of it.", goal="Follow Shuka")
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
    L.step("flight", "chase", "Through the Clouds", 0, "Catch Shuka in the sky", begin="Mount the chariot", tint="ffd27a", bolts=3.5,
           rings=[L.at(0, 6, 10) + [7], a + [13], L.at(1, 4, 14) + [19], b + [15], L.at(2, -8, -10) + [10], L.at(1, 12, -8) + [16], L.at(0, -10, 14) + [20], b + [22], L.at(2, 8, 12) + [12], L.at(3, -6, -8) + [8]],
           foe={"name": "Shuka", "body": "scout", "blows": 3, "says": ["You should have let them kill me on the shore!", "What life is there for one who has done what I have done?", "Leave me as I am! A rakshasa does not have to remember!"]}, done=("They fall together", "Out of the golden clouds, on to a bare rock in the sea."))
    L.boss("shuka", 3, "Hold Shuka back", lamp="last", ring=15.0)
    L.card("shukafree", "Neither Cling nor Scorn", "Later tradition", "Adhyatma Ramayana, Yuddha Kanda", "In the Adhyatma Ramayana Shuka goes back to Ravana, tells him the truth and praises Rama before him. With that the curse ends. He becomes a sage again and goes back to his forest.\n\nThis game lets it take longer. Vali's last advice to Angada was: do not cling too much, and do not love too little. Both are great faults. Keep to the middle.", "shuka", [0.5, 0.5, 0.5], when=["stage:won"])
    L.ending("The Curse Is Ended", "\"Vajradamshtra is dead,\" said Angada, and laid down his mace. \"I will not kill you, Shuka. Live, and plant again what you burned.\" In the morning an old man in a robe of bark stood on the rock, and he was weeping. \"Say my name again,\" he asked.")
    L.temples((1, "relief_wall"), (2, "round_ruin", 0.8), (3, "rock_peak"))
    return L


@level
def coronation():
    L = Level("c6_99_coronation", 99, 6, "The Lamps of Ayodhya", [(0, 0, 7), (15, 17, 5), (0, 37, 6), (-17, 49, 5.5), (0, 68, 11)], realm="garden", paved=1, wide=5.2, slab=[0.62, 0.56, 0.47], sky=("evening", "clear"),
              source="Valmiki's Ramayana, Yuddha Kanda 121 to 128", intro="After fourteen years the king has come home. All Ayodhya is waiting for him, with its lamps unlit.", goal="Prepare the crowning of Rama")
    L.film("opening",
           ("search", [0.5, 0.5, 0.6], [0.5, 0.4, 0.95], "Valmiki's Ramayana, Yuddha Kanda 121 to 123", "They flew home in Kubera's chariot, and Rama showed Sita the bridge, and the hill where he had waited for the rains to end. At Kishkindha she asked that Tara and all the vanara queens should come with them. Tara held her son's face between her hands, and did not speak."),
           ("council", [0.5, 0.5, 0.5], [0.5, 0.45, 0.9], "Valmiki's Ramayana, Yuddha Kanda 125 to 127", "For fourteen years Bharata had refused the throne, and set Rama's sandals upon it, and slept upon the ground. Now he ran to meet his brother. Angada saw them embrace. He looked at Sugriva, and Sugriva was weeping. He, too, had had a brother."))
    L.d["country"] = {"hills": 0.4, "places": [dict(KISHKINDHA, name="Ayodhya", note="Ayodhya, the city that no enemy has ever conquered")]}
    L.d["halls"] = [{"at": L.at(4), "deep": 12, "wide": 9, "cloth": "c4700c", "stone": "a89878", "face": False}]
    L.d["trail"].append([0, 58, 0, 80, 9])
    L.keep.append([0, 68, 16])
    L.build("hall", 4, 0, 31, 3.14, 1.0)
    L.build("gopuram", 0, 0, -14, 0.0, 1.2)
    L.lamp("gate", "The Gate of Ayodhya", 0, 6, 1)
    L.lamp("street", "The Street of Lamps", 2, 6, -4)
    crowd = "prince:f0d8c0 lady:f0d8c0 prince:d8b898 lady:e8c8a8 prince:fff0e0 lady"
    L.folk(0, "prince:f0d8c0 lady:f0d8c0 runner:c0a070", 5.6, turn=150, arc=100)
    L.folk(4, crowd + " jambavan hanuman@soldier king:f2d2a4@mainda", 9.4, turn=60, arc=250)
    L.talk("shoes", "chapala", 0, [
        ("chapala", "The people touch our hands in the street, my prince. They call us the ones who brought her home."),
        ("angada", "Where is Laghu?"),
        ("chapala", "In the king's kitchens. The cooks have heard his story, and will not let him go hungry again."),
        ("angada", "He has earned it."),
        ("chapala", "We all have. But the king is not crowned yet."),
        ("angada", "What is still wanting?"),
        ("chapala", "The water of the four seas and of five hundred rivers. Hanuman and Jambavan have brought it in golden jars. It was asked that you should carry it, my prince."),
    ], calls="My prince! Is this not a wonder?")
    L.step("carry", "water", "Five Hundred Rivers", 1, "Carry the sacred water through the crowd", items=[L.at(1, -4, 2), L.at(2, 3, -2)], to=[L.at(4, 0, 3) + [0]], what="jar", name="A jar of sacred water", pace=0.7, sky={"time": "dusk", "weather": "clear"}, each=[["Priest", "The water of the Ganga. The blessing of heaven on you, prince."], ["Priest", "The water of the eastern sea. The road is open for you."]],
           done=("Not one drop is lost", "The people bow as the water passes, and then as the son of Vali passes."))
    L.step("marks", "lamps", "Lamps for the Road", 2, "Light the lamps along the street", what="diya", hold=0.6, verb="Light the lamp", marks=[L.at(2, -0.2, 5), L.at(2, -4.8, -1.6), L.at(2, -7.5, 10.3), L.at(2, -12.1, 3.7), L.at(3, 1.7, 7.9)], sky={"time": "night", "weather": "clear"}, done=("The street is shining", "A lamp burns in every window of Ayodhya. For fourteen years there was none."))
    L.step("alike", "laghu_find", "In the Kitchens", 3, "Find Laghu in the kitchens", look="runner", verb="Put a hand on his shoulder", right="My prince! They asked me to tell them how we found her. I told them all of it.", wrong="My lord? I am only the cook.", rounds=[{"at": [L.at(3, -3, 2), L.at(3, 0, 4), L.at(3, 3, 2), L.at(3, 4, -1)], "sign": "eyes", "foes": []}], intro="The king is about to be crowned, and one who deserves to see it is still among the cooks.", done=("Found", "They have written his name in the book of the house, beside the names of the great."))
    L.d["windows"] = "lamps"
    here = ["!entered:gift"]  # the king sits there before a word is said
    L.d["folk"] += [{"at": L.at(4, 0, 9.45), "yaw": 180, "up": 1.17, "look": "prince", "who": "rama_king", "clip": "Sitting_Idle", "when": here},
                    {"at": L.at(4, -3.0, 8.6), "yaw": 180, "up": 0.32, "look": "lady", "who": "sita", "when": here},
                    {"at": L.at(4, 3.0, 8.6), "yaw": 180, "up": 0.32, "look": "prince", "who": "lakshmana", "when": here}]
    L.d["folk"] += [{**f, "when": ["done:gift"]} for f in L.d["folk"][-3:]]  # and after it
    L.stand("sugriva", 4, -4.6, 1.5)
    L.stand("tara", 4, 4.6, 1.5)
    L.talk("armlets", "sugriva", 4, [
        ("sugriva", "Stand by me, Angada. They are pouring the waters over him."),
        ("angada", "Fourteen years, uncle. And he has not once spoken of the throne."),
        ("sugriva", "A man who does not hunger for it may be trusted with it. I learned that late. Listen. He is calling a name."),
    ], place=False, title="The King Is Crowned", calls="Angada. Come and stand among the kings.")
    # Yuddha Kanda 128: the gifts of the king on the day he is crowned
    L.scene("gift", "The Gift of Rama", 4, {
        "rama": {"at": [0, 1.17, 9.45], "face": [0, 0], "crown": True, "clip": "Sitting_Idle"},
        "sita": {"at": [-3.0, 0.32, 8.6], "face": [0, 0]}, "lakshmana": {"at": [3.0, 0.32, 8.6], "face": [0, 0], "bow": True},
        "sugriva": {"at": [-4.4, 3.6], "face": [0, 3.6]}, "tara": {"at": [4.4, 3.2], "face": [0, 3.2]},
        "hanuman": {"at": [-4.6, 5.4], "face": [0, 5]}, "jambavan": {"at": [4.8, 5.2], "face": [0, 5]},
        "p1": {"look": "prince", "tint": "f0d8c0", "at": [-4.6, 0.8], "face": [0, 3]}, "p2": {"look": "lady", "tint": "f0d8c0", "at": [4.7, 1.0], "face": [0, 3]},
        "p3": {"look": "chapala", "at": [-3.2, -2.4], "face": [0, 4]}, "p4": {"look": "runner", "at": [3.0, -2.6], "face": [0, 4]},
        "angada": {"at": [-1.2, -3.2], "face": [0, 8]},
        "gift": {"look": "armlet", "at": [0, -30, 0], "hidden": True},
    }, [
        shot(6.5, [0.0, 1.6, -6.0], [0, 2.4, 9], to=[0.0, 1.9, -1.0], till=[0, 2.2, 9], fov=42, do={"angada": {"show": True}}, fx=[[0.1, "petals"], [0.3, "sound:conch", -3.0, 1.0], [2.4, "sound:bell", -6.0, 0.8]], says=("", "They poured over him the water of four seas and of five hundred rivers, and the son of Dasharatha was king.")),
        shot(6.5, ["rama", 0.9, 1.0, 2.6], ["rama", 0, 1.0, 0], to=["rama", 0.6, 1.0, 2.1], fov=36, speaker="rama", do={"rama": {"clip": "Sitting_Talking", "eyes": "angada"}}, says=("Rama", "I have given to Sugriva a garland of gold, bright as the sun. Where is Angada, son of Vali?")),
        shot(4.5, ["angada", 1.0, 1.4, 2.6], ["angada", 0, 1.3, 0], to=["angada", 0.8, 1.4, 2.2], fov=40, do={"rama": {"clip": "Sitting_Idle"}, "angada": {"go": [0, 0, 4.4], "clip": "Walk", "over": 4.5, "ease": False, "face": [0, 9], "eyes": "rama"}}, says=("Angada", "I am here, my lord.")),
        shot(5.5, [3.4, 1.5, 3.4], [0, 1.2, 5.6], to=[2.8, 1.4, 3.8], fov=44, do={"rama": {"go": [0, 0, 5.75], "over": 0.01, "clip": "Idle", "face": "angada", "eyes": "angada"}, "angada": {"clip": "Idle", "kneel": 1, "face": "rama"}}, says=("", "The king came down from his throne, before all the kings of the earth, and stood before him.")),
        shot(9.0, [3.3, 1.45, 4.5], [0.1, 1.38, 5.1], to=[2.8, 1.4, 4.6], fov=42, speaker="rama", do={"rama": {"clip": "Idle_Talking", "bend": 0.35, "hands": {"R": ["angada", 0.3, 1.0, 0.16], "L": ["angada", 0.42, 0.95, 0.06]}}, "gift": {"show": True, "on": ["angada", "L", 0.8], "size": 1.2}, "angada": {"clip": "Idle", "kneel": 1, "eyes": "rama"}}, fx=[[4.0, "sound:bell", -4.0, 1.2]],
             says=("Rama", "These were made for the kings of my house. In our tongue such an armlet is called angada. I give you your own name, son of Vali. You have carried it with more honour than any king.")),
        shot(6.0, ["angada", 0.75, 1.15, 1.5], ["angada", 0, 1.05, 0], to=["angada", 0.55, 1.1, 1.25], fov=34, do={"rama": {"clip": "Idle", "bend": 0.0, "hands": {}, "go": [1.3, 0, 6.5], "over": 1.5}, "angada": {"clip": "Idle", "kneel": 1, "eyes": "rama"}}, says=("", "Neither of them spoke of Vali. Both of them were thinking of him.")),
        shot(8.0, ["sita", 0.8, 1.5, 1.9], ["sita", 0, 1.45, 0], to=["sita", 0.6, 1.5, 1.6], fov=36, speaker="sita", do={"sita": {"clip": "Idle_Talking", "eyes": "angada"}}, says=("Sita", "You sat down upon the shore to die, sooner than fail me. I did not know your name then. I shall never forget it.")),
        shot(4.5, ["tara", 1.0, 1.6, 1.9], ["tara", 0, 1.5, 0], to=["tara", 0.8, 1.6, 1.6], fov=36, do={"sita": {"clip": "Idle"}, "tara": {"eyes": "angada"}, "angada": {"kneel": 0, "clip": "Idle", "face": [0, -4]}}),
        shot(6.5, [0.6, 1.0, 1.2], ["angada", 0, 1.5, 0], to=[0.9, 2.6, -4.4], till=[0, 1.7, 6], fov=44, do={"angada": {"kneel": 0, "clip": "Idle", "face": [0, -4]}, "rama": {"clip": "Idle", "face": [0, -4]}, "sugriva": {"eyes": "angada"}}, fx=[[0.4, "sound:conch", -3.0, 1.1]], says=("The people of Ayodhya", "Glory to Rama! Glory to the son of Vali!")),
    ], goal="Go to Rama")
    L.card("armlets", "Angada's Angadas", "Valmiki's Ramayana", "Yuddha Kanda 128", "Rama is crowned with water brought from the four seas and five hundred rivers. Then he gives gifts. Sugriva receives a golden garland, shining like the rays of the sun, and Angada a pair of armlets, set with cat's-eyes and jewels like moonbeams.\n\nThe Sanskrit word for an armlet worn on the upper arm is angada. Sita gives her own pearls to Hanuman.", "council", [0.5, 0.5, 0.55])
    L.ending("His Own Name", "Tara turns the golden armlet to the light, and reads her son's name in it. \"Your father sees this,\" she says.")
    doors = L.street(0, 4, rows=2, people="prince:f0d8c0 lady:f0d8c0 lady prince:d8b898 lady:e8c8a8 prince:fff0e0 lady:f0d8c0 prince".split())
    shine = [d["front"] for d in reversed(doors) if d["seen"]]  # a lamp before each door that he sees, from the throne back to the gate
    next(t for t in L.d["tasks"] if t["id"] == "lamps")["marks"] = shine[:6]
    L.temples((2, "tank"), (4, "lion_seated", 1.3), (0, "tower_a"))
    return L


@level
def homecoming():
    L = Level("c6_100_home", 100, 6, "Home to Kishkindha", [(0, 0, 10), (16, 16, 9), (2, 36, 9), (-16, 48, 9), (-4, 70, 9), (12, 84, 8), (2, 104, 9)], realm="jungle", sky=("morning", "clear"),
              source="Valmiki's Ramayana, Yuddha Kanda 128 and Uttara Kanda 108, and a side story", intro="Kishkindha holds the games of victory, in honour of the living and of the dead.", goal="Celebrate with your people")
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
    L.step("carry", "stones", "The Trial of Nala", 1, "Place the three stones in order", items=[L.at(1, -4, 2), L.at(1, 4, 2), L.at(1, 0, -3)], to=[L.at(1, 0, 4.4), L.at(1, 0, 4.4), L.at(1, 0, 4.4)], what="block", name="Contest stone", makes="stack", in_order=True, pace=0.75, done=("It rings", "Nala shuts his eyes, and hears a bridge a hundred yojanas long."))
    L.step("marks", "trees", "The Trial of Nila", 2, "Race Nila through the trees", what="garland", secs=40, begin="Race", rival={"name": "Nila", "look": "chapala", "tint": "e8703c"}, marks=[L.at(2, 4, 3), L.at(2, -3, 5), L.at(3, 2.5, -6), L.at(3, 0, 2), L.at(3, -3, -4), L.at(2, 0, -3)], late="Nila was faster. Run again?", done=("You have won", "\"No one has outrun me since the race for the south,\" says Nila, and embraces you."))
    L.step("stand", "hanuman", "The Trial of Hanuman", 3, "Stand firm against Hanuman", tries=4, quick=1.1, begin="Plant your foot", who=[["Hanuman", "hanuman", "I shall not spare you, my prince. It would not be an honour."], ["Hanuman", "hanuman", "So Ravana's champions pulled, and failed. Now feel the hand that carried a mountain."], ["Hanuman", "hanuman", "You stand as your father stood!"], ["Hanuman", "hanuman", "I have carried mountains, my prince. I cannot move you. No one in the three worlds will ever move you now."]], lost="The son of the Wind is strong. Stand again", done=("You have not been moved", "Hanuman bows to him. Then the whole of Kishkindha rises to its feet."))
    L.stand("jambavan", 3, 4, 4)
    L.talk("bearsaid", "jambavan", 3, [
        ("jambavan", "I saw the ocean churned, child. I saw the gods in their youth. I did not think that anything new would come before I died."),
        ("jambavan", "Your father was the strongest of all vanaras, and strength was all that he had. You have learned to bear, and to forgive, and to wait. You are greater than he was."),
        ("angada", "All that I am, I have from him."),
        ("jambavan", "And from her. And from Sugriva, and from Rama. That is what it is to be a king. Go now. In the grove of lamps someone is waiting for you."),
    ], place=False, title="What Jambavan Saw", calls="Son of Vali. Sit with me once more.")
    L.stand("old_shuka", 4, 2, 3)
    for a in range(5):  # the young trees that he has planted, row by row
        for b in range(5):
            x, z = -10 + a * 4.6 + 0.5 * (b % 2), -9 + b * 4.4 + 0.4 * (a % 2)
            if math.hypot(x - 2, z - 3) > 3.4 and abs(x) > 2.4: L.d["trees"].append([["k_mango", "k_peepal", "k_neem"][(a + 2 * b) % 3]] + L.at(4, x, z) + [1.7 + 0.22 * ((a * 3 + b * 5) % 5)])
    L.talk("saplings", "old_shuka", 4, [
        ("old_shuka", "One tree for every one that burned. I have planted them all."),
        ("angada", "This was the grove of lamps."),
        ("old_shuka", "I showed them the way to it. I hear it burning every night. By day I plant."),
        ("angada", "..."),
        ("old_shuka", "I shall not live to sit in their shade. Others will."),
        ("angada", "They will not know who burned it. They will know that someone planted it. Go in peace, Shuka."),
        ("old_shuka", "Would you say my name once more? As you said it then."),
        ("angada", "Shuka."),
        ("old_shuka", "I thank you, son of Vali."),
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
    L.card("kingangada", "What Came After", "Valmiki's Ramayana", "Uttara Kanda 108", "Years later, when Rama's time on earth came to its end, Sugriva wished to go with him. Before he left he made Angada king of Kishkindha.\n\nThat is the last that Valmiki tells of him: the boy whose father was shot from behind a tree, who sat down on a beach to die, whose foot nobody could move. He became king, and he was given the kingdom by the uncle he had once feared the most.", "kishkindha", [0.5, 0.45, 0.8])
    L.step("marks", "last_run", "The Race to the River", 5, "Run!", what="garland", secs=45, begin="Race the children to the river", rival={"name": "The children", "look": "runner", "tint": "e0b070"}, marks=[L.at(5, 3, 5), L.at(5, -4, 8), L.at(6, 5, -6), L.at(6, 0, 0), L.at(6, -4, 1), L.at(6, 0, 2.5)], late="They were faster. Run again", done=("You are the first at the river", "He is laughing, and he is weeping, and the children are all round him."))
    L.d["ponds"] = [L.at(6, 0, 11) + [8, 0.9]]
    L.ending("Home", "The road is open to you. Every place can be visited again.", kicker="Son of Vali")
    lamps = {"d%d" % k: {"look": "lamp", "at": [x, -30, z], "hidden": True, "size": 2.0} for k, (x, z) in enumerate([(-1.0, 8.6), (1.4, 9.4), (-2.6, 10.6), (3.2, 11.0), (0.4, 11.6), (-4.0, 12.6), (2.0, 13.2), (-1.6, 14.0), (-3.4, 9.4), (4.4, 13.0), (-0.4, 10.2), (1.0, 12.6), (-5.2, 11.2), (2.6, 9.8), (-2.8, 12.8)])}
    afloat = {k: {"show": True, "go": [v["at"][0], -0.05, v["at"][2]], "over": 0.01} for k, v in lamps.items()}
    L.epilogue(6, {
        "angada": {"at": [0, 3.0], "face": [0, 12]},
        "lamp": {"look": "lamp", "at": [0, -30, 0], "hidden": True},
        "small": {"look": "runner", "tint": "e8c890", "size": 0.62, "at": [1.05, 3.3], "face": "angada"},
        "small2": {"look": "chapala", "size": 0.66, "at": [-1.1, 2.9], "face": "angada"},
        "small3": {"look": "runner", "tint": "b8a0c8", "size": 0.58, "at": [0.3, 1.9], "face": "angada"},
        "tara": {"at": [-3.0, 1.6], "face": [0, 10]}, "sugriva": {"at": [2.4, -0.4], "face": [0, 10]},
        "hanuman": {"at": [4.2, -0.6], "face": [0, 10]}, "jambavan": {"at": [-4.6, 0.4], "face": [0, 10]},
        "chapala": {"at": [-1.9, -0.4], "face": [0, 10]}, "laghu": {"at": [1.2, -1.0], "face": [0, 10]},
        "nala": {"at": [0.0, -1.2], "face": [0, 10]},
        **lamps,
    }, [
        shot(6.0, [-6.5, 3.4, 13.5], [0, 1.0, 3], to=[-4.6, 1.9, 11.5], fov=44, sky=["dusk", "clear"], do={"angada": {"eyes": [0, 0, 9]}}, fx=[[0.2, "sound:koel", -8.0, 1.0]], says=("", "He stood at the river, where he had once lit his father's pyre.")),
        shot(4.5, ["small", 2.1, 1.6, 1.15], ["small", 0.1, 1.42, 0.12], to=["small", 1.8, 1.6, 1.05], fov=40, speaker="small", do={"small": {"clip": "Idle_Talking", "eyes": "angada"}}, says=("The smallest of them", "Prince Angada, was King Vali truly your father?")),
        shot(5.0, [1.9, 1.2, 6.8], [0, 1.15, 3.6], to=[1.5, 0.9, 6.2], till=[0, 0.8, 3.6], fov=40, do={"small": {"clip": "Idle"}, "angada": {"go": [0, 0, 3.4], "over": 0.8, "hands": {"R": ["angada", -0.08, 0.9, 0.44], "L": ["angada", 0.08, 0.9, 0.44]}, "slowly": 1, "clip": "Idle", "kneel": 1}, "lamp": {"show": True, "go": ["angada", 0.0, 0.92, 0.5], "over": 0.01}}, says=("Angada", "He was. Come close, all of you.")),
        shot(7.0, [1.9, 0.75, 8.2], [0, 0.72, 4.4], to=[1.7, 0.95, 10.4], till=[0, 0.6, 5.2], fov=46, do={"lamp": {"go": [0, -0.1, 7.6], "over": 6.0, "wait": 0.6}, "angada": {"clip": "Idle", "kneel": 1, "hands": {}, "eyes": "lamp"}}, fx=[[0.6, "sound:bell", -8.0, 0.7]], says=("", "And he set a lamp upon the water, for Vali, son of Indra, king of Kishkindha.")),
        shot(9.0, ["angada", 0.9, 1.05, 1.9], ["angada", 0, 1.0, 0], to=["angada", 0.7, 1.05, 1.6], fov=36, speaker="angada", do={"angada": {"clip": "Idle", "kneel": 1, "eyes": "small"}}, says=("Angada", "He said to me: know the time and the place. Bear what is dear and what is bitter with the same heart. Love no one too much, and no one too little.")),
        shot(5.5, ["tara", 0.9, 1.5, 1.9], ["tara", 0, 1.4, 0], to=["tara", 0.7, 1.5, 1.6], fov=38, do={"tara": {"eyes": "angada"}, "sugriva": {"eyes": "angada"}}, says=("Angada", "I was a boy, and I thought them the words of a dying man. They were a kingdom.")),
        shot(6.0, [-4.8, 1.0, 10.8], [0.5, 0.6, 6], to=[-3.6, 1.4, 12.4], fov=46, sky=["night", "clear", 4.0], do={**afloat, "angada": {"clip": "Idle", "kneel": 1, "eyes": "lamp"}}, fx=[[0.4, "sound:bell", -8.0, 0.9], [2.0, "sound:bell", -9.0, 1.05]], says=("", "One after another they set their lamps beside his: for Jatayu, for the dead of Lanka, for all who had not come home.")),
        shot(5.0, ["angada", -1.1, 1.05, 1.5], ["angada", 0, 1.0, 0], to=["angada", -0.9, 1.05, 1.3], fov=36, speaker="angada", do={"angada": {"eyes": "small"}}, says=("Angada", "Now sit by me. I will tell you who he was.")),
        shot(9.0, [1.5, 1.6, 13.5], [0, 0.8, 4], to=[1.0, 6.5, 17.5], till=[0, 1.5, 0], fov=48, do={"angada": {"clip": "Idle", "kneel": 1}}, fx=[[0.3, "sound:conch", -6.0, 0.8]]),
    ])
    L.temples((0, "stone_chariot"), (1, "tank"), (2, "royal_platform", 0.8), (3, "mandapa"), (4, "lamp_tower"), (5, "well"), (6, "tower_b"))
    return L
