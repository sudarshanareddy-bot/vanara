class_name SliceChapters
## The eleven chapters of the journey and their 35 levels, in order: name, tale, the god
## whose gift belongs to it, its real place on the map (ui/india.gd). This is the one place
## that says which level belongs where; neither the chapter nor the name nor the number in
## a level's file counts. A level is known by its chapter and its NAME, never by a number.
## "parts": the files that are played one after the other under that name; none: the level
## is not made yet and shows as still to come. How sure each place is: the Story document.

const WORDS := ["", "ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX", "SEVEN", "EIGHT", "NINE", "TEN", "ELEVEN"]

## lore: what the Ramayana tells of the place, how far it can be trusted (SliceLoreLeaf.TAG) and where it stands; taken from the checked cards in stories/cards.json.
## at: longitude and latitude. look: what stands in the middle instead. wide: how many degrees are seen.
const ALL := [
	{"name": "The Burning Grove", "place": "Kishkindha, today Hampi on the Tungabhadra", "at": [76.4972, 15.359], "wide": 2.0, "sign": "lotus",
		"tale": "Ravana has carried Sita away. His spy hunts everyone who saw it, and the hunt leads into Kishkindha, the kingdom of the vanaras.",
		"sure": "Valmiki names Kishkindha. Tradition finds it at Hampi, and shows the forbidden hill there too, Matanga hill.",
		"lore": [
			["Valmiki's Ramayana", "Kishkindha Kanda 6", "Carried through the sky, Sita sees five vanaras on a hill here. She lets her jewels fall among them, wrapped in golden silk."],
			["Valmiki's Ramayana", "Kishkindha Kanda 11", "Vali flings a dead demon a whole league, and its blood falls on Matanga's hermitage. Since the sage's curse he may not set foot on that hill, so his brother Sugriva is safe there."],
			["Side story", "An invention of this game", "Shuka the spy sets fire to the sacred grove."]],
		"levels": [
			{"name": "Fire in the Sacred Grove", "parts": ["rw_fire_grove_1", "rw_fire_grove"], "at": [76.5081, 15.3525]},
			{"name": "The First Lamp of Harvest", "parts": ["rw_harvest_lamp"], "at": [76.5089, 15.368]},
			{"name": "The Forbidden Hill", "parts": ["rw_forbidden_hill"], "at": [76.5175, 15.345]}]},
	{"name": "The Two Brothers", "place": "The ash mound of Nimbapuram, Hampi", "at": [76.4675, 15.3269], "wide": 2.0, "god": "ashvins", "gift": "the Ashvins, the divine twins", "shrine": ["the Sister Stones", 76.4775, 15.3385],
		"tale": "Rama comes to the vanaras for help. It costs Angada his father.",
		"sure": "Tradition says that Vali's body was burned here. The Sister Stones are our choice for the twin gods.",
		"lore": [
			["Valmiki's Ramayana", "Kishkindha Kanda 15", "Angada's scouts bring word that two princes of Ayodhya have come. His mother Tara begs Vali to make peace. He does not listen."],
			["Valmiki's Ramayana", "Kishkindha Kanda 17 and 18", "Rama shoots Vali from hiding. Dying, Vali asks if that was just, and Rama answers him. Readers have argued about it for two thousand years."]],
		"levels": [
			{"name": "The Hall of Two Doors", "parts": ["rw_two_doors"], "at": [76.4613, 15.3379]},
			{"name": "Brother Against Brother", "parts": ["c1_08_duel"], "at": [76.4808, 15.3322]},
			{"name": "Farewell to Vali", "parts": ["c1_09_grief"], "at": [76.4769, 15.3171]}]},
	{"name": "The Long Rain", "place": "Malyavanta hill, Hampi", "at": [76.5222, 15.3284], "wide": 2.0, "god": "indra", "gift": "Indra, lord of storms",
		"tale": "For four months of rain no army can march. Rama waits on his hill, and the river rises.",
		"sure": "Tradition says that Rama waited out the rains on this hill.",
		"lore": [
			["Valmiki's Ramayana", "Kishkindha Kanda 27 and 28", "Rama and Lakshmana live in a cave on Prasravana hill for the four months of rain. Rama describes it: clouds like stairs to the sun, frogs like drums."],
			["Later tradition", "Hampi, to this day", "People show the place on Malyavanta hill, where a temple of Rama stands."]],
		"levels": [
			{"name": "Four Months of Rain", "parts": ["rw_four_months"], "at": [76.5136, 15.3148]},
			{"name": "The Drowned Fort", "parts": ["rw_drowned_fort"], "at": [76.5047, 15.3213]},
			{"name": "A Stranger in the Palace", "parts": ["rw_stranger"], "at": [76.5378, 15.3344]}]},
	{"name": "The Gathering Host", "place": "Anjanadri hill, Anegundi", "at": [76.4511, 15.351], "wide": 2.0, "god": "vayu", "gift": "Vayu, the Wind",
		"tale": "Vanaras come from every mountain. Four armies will search the four quarters of the world, and Angada leads the one that goes south.",
		"sure": "Local tradition: here Hanuman was born, the son of the Wind.",
		"lore": [
			["Valmiki's Ramayana", "Kishkindha Kanda 37 and 39", "Vanaras come from the whole earth, gold, white, dark as eye-black and red as the morning. Jambavan brings his bears."],
			["Valmiki's Ramayana", "Kishkindha Kanda 44", "Rama gives Hanuman a ring with his own name on it, as a sign for Sita. Angada leads the party that goes south."],
			["Later tradition", "Anegundi, to this day", "On this hill, people say, Anjana gave birth to Hanuman."]],
		"levels": [
			{"name": "The March of the Bears", "parts": ["rw_march"], "at": [76.4448, 15.3605]},
			{"name": "The River of Sails", "parts": ["rw_river_sails"], "at": [76.4394, 15.3409]},
			{"name": "The Smoke Captain", "parts": ["rw_smoke_captain"], "at": [76.4667, 15.3611]}]},
	{"name": "The Dead Forest", "place": "Hogenakkal falls on the Kaveri", "at": [77.78, 12.12], "wide": 3.0, "god": "varuna", "gift": "Varuna, lord of the waters",
		"tale": "A sage's curse has killed a whole forest. The search party goes through it without water, and one month is all they have.",
		"sure": "Valmiki names the Kaveri on the road south. The falls are our choice; his dead forest lies nearer the Vindhya hills.",
		"lore": [
			["Valmiki's Ramayana", "Kishkindha Kanda 48", "The searchers cross a land where trees have neither leaves nor fruit. The sage Kandu lost his ten year old son there, and in his anger he cursed the forest."],
			["Side story", "An invention of this game", "In Valmiki's Ramayana nobody lifts the curse. Here Angada brings the water back."]],
		"levels": [
			{"name": "The Sage's Curse", "parts": ["c2_19_cursed"], "at": [77.35, 12.65]},
			{"name": "The Falling Water", "parts": ["c2_195_falling_water"], "at": [77.78, 12.12]},
			{"name": "The Sleeping Asura", "parts": ["c2_20_asura"], "at": [78.35, 11.65]}]},
	{"name": "The Golden Cave", "place": "Krishnapuram, at the foot of the southern hills", "at": [77.55, 9.2], "wide": 2.6, "god": "surya", "gift": "Surya, the Sun", "shrine": ["Suryanar temple, near Kumbakonam", 79.4778, 11.0297],
		"tale": "A cave without light, and a golden palace inside it. Whoever goes in does not find the way out alone.",
		"sure": "Local tradition shows the cave here. In Valmiki's Ramayana it lies near the Vindhya hills. The house of the Sun is our invention.",
		"lore": [
			["Valmiki's Ramayana", "Kishkindha Kanda 50", "Birds come out of a dark cave, dripping wet. The thirsty vanaras go in, holding on to one another, for a whole league."],
			["Valmiki's Ramayana", "Kishkindha Kanda 51 and 52", "Inside lies a golden palace. Svayamprabha, \"she who shines by herself\", feeds them and leads them out with their eyes covered."]],
		"levels": [
			{"name": "The Lightless Cave", "parts": ["rw_c2_25_cave"], "at": [77.42, 9.28]},
			{"name": "The House of the Sun", "parts": ["c2_27_house_of_the_sun"], "at": [77.85, 9.42]},
			{"name": "The Palace of Maya", "parts": ["c2_26_golden", "c2_28_guardian"], "at": [77.8, 9.02]}]},
	{"name": "The Edge of the Sea", "place": "Mahendra mountain and Kanyakumari", "at": [77.6, 8.35], "wide": 2.6, "god": "agni", "gift": "Agni, the Fire", "shrine": ["Arunachala, the hill of fire", 79.07, 12.23],
		"tale": "The land ends here. Hanuman leaps for Lanka, and Angada must keep the others alive until he returns.",
		"sure": "Valmiki names Mahendra as the mountain of the leap. The fires on the shore are our invention.",
		"lore": [
			["Valmiki's Ramayana", "Kishkindha Kanda 53 to 63", "The month is over and Sita is not found. Angada sits down on the shore to fast until death. Then Sampati, the old vulture, tells them where she is, and his burned wings grow again."],
			["Valmiki's Ramayana", "Sundara Kanda 1", "Hanuman presses down on Mount Mahendra. Water bursts from the rock, the trees drop all their flowers, and he leaps for Lanka."]],
		"levels": [
			{"name": "Hanuman's Leap", "parts": ["c2_31_sampati", "c2_32_leap", "c3_33_mahendra"], "at": [77.42, 8.62]},
			{"name": "The Waiting Fires", "parts": ["rw_waiting_fires_1", "rw_waiting_fires_2", "rw_waiting_fires_3", "rw_waiting_fires_4"], "at": [77.62, 8.1]},
			{"name": "The Stolen Shadows", "parts": ["c3_34_camp", "c3_37_boats", "c3_39_seizer"], "at": [77.95, 8.62]},
			{"name": "The Honey Grove", "parts": ["c3_44_feast"], "at": [77.72, 8.42]}]},
	{"name": "The Bridge to Lanka", "place": "Rameswaram and Dhanushkodi", "at": [79.5, 9.145], "wide": 1.5, "god": "ocean", "gift": "Saagara, the Ocean", "shrine": ["Thiruppullani", 78.82, 9.28],
		"tale": "A hundred yojanas of sea lie between Rama and Sita. The vanaras build a road across it.",
		"sure": "Valmiki tells of the bridge. Its line of shoals is still there today.",
		"lore": [
			["Valmiki's Ramayana", "Yuddha Kanda 21 and 22", "Three nights Rama waits for the sea to let him pass. When he strings his bow, Saagara, the Ocean, rises and promises to bear a bridge."],
			["Valmiki's Ramayana", "Yuddha Kanda 22", "Nala builds it in five days, a hundred yojanas long. Angada carries Lakshmana across."],
			["Later tradition", "Told all over India", "The stones floated because Rama's name was written on them."]],
		"levels": [
			{"name": "Rama and the Ocean", "parts": ["c4_50_message", "c4_52_anger"], "at": [79.22, 9.3]},
			{"name": "The Smallest Builder", "parts": ["c4_53_quarry", "c4_54_plan", "c4_56_squirrel"], "at": [79.42, 9.17]},
			{"name": "The Chained Sea Beasts", "parts": ["c4_57_sea_beasts", "c4_58_whirlpool"], "at": [79.58, 9.12]},
			{"name": "The Far Shore", "parts": ["c4_60_shore"], "at": [79.8, 9.07]}]},
	{"name": "The Siege of Lanka", "place": "Sigiriya, the lion rock", "at": [80.76, 7.96], "look": [80.6, 7.95], "wide": 2.6, "god": "garuda", "gift": "Garuda, king of the birds", "shrine": ["Nainativu, the serpent island", 79.77, 9.62],
		"tale": "Angada carries one last offer of peace to Ravana. Then the gates open.",
		"sure": "Valmiki names Lanka. That Ravana sat on this rock is a story of our own time.",
		"lore": [
			["Valmiki's Ramayana", "Yuddha Kanda 41", "Angada goes over the wall alone with Rama's last message: give back Sita, or fight. Ravana orders his men to seize him."],
			["Later tradition", "Ramcharitmanas, Lanka Kanda", "He sets down his foot in Ravana's court, and no champion can move it."],
			["Valmiki's Ramayana", "Yuddha Kanda 50", "Serpent arrows bind Rama and Lakshmana until Garuda comes."]],
		"levels": [
			{"name": "Ravana's Court", "parts": ["rw_ravanas_court"], "at": [80.76, 7.96]},
			{"name": "The Gates of Lanka", "parts": ["rw_gates_of_lanka", "c5_68_serpents"], "at": [80.35, 8.25]},
			{"name": "The Serpent Towers", "parts": ["c5_69_wings"], "at": [80.25, 7.75]},
			{"name": "The Stealer of Faces", "parts": ["c5_71_vajra"], "at": [80.65, 7.55]}]},
	{"name": "The Last Battle", "place": "Ritigala hill and the field before Lanka", "at": [80.65, 8.11], "look": [80.95, 7.95], "wide": 2.6, "god": "vishvakarma", "gift": "Vishvakarma, builder of the gods. In the last battle all nine",
		"tale": "Ravana wakes his brother Kumbhakarna, and the earth shakes under his feet. When he has fallen, only Indrajit and Ravana are left.",
		"sure": "Later tradition: this hill is a piece of the mountain of herbs that Hanuman carried.",
		"lore": [
			["Valmiki's Ramayana", "Yuddha Kanda 66", "The vanaras run from the giant. Angada stops them: have you forgotten who you are? In the end they stand."],
			["Valmiki's Ramayana", "Yuddha Kanda 107 and 108", "Rama's arrow goes through Ravana's heart. \"Enmity ends with death,\" he says, and lets Vibhishana mourn his brother."]],
		"levels": [
			{"name": "The Waking Giant", "parts": ["c5_76_rally", "c5_78_kumbha"], "at": [81.2, 7.42]},
			{"name": "The Road of the Wounded", "parts": ["c5_79_narantaka"], "at": [81.15, 8.3]},
			{"name": "Indrajit's Last Rite", "parts": ["c5_85_falsesita", "c5_86_nikumbhila"], "at": [80.75, 8.5]},
			{"name": "Rama and Ravana", "parts": ["c5_87_mahaparshva", "c5_90_final", "c6_94_raiders", "c6_95_laststand"], "at": [80.98, 7.95]}]},
	{"name": "The Way Home", "place": "Ayodhya, and home to Kishkindha", "at": [82.2, 26.8], "wide": 4.0, "sign": "diya",
		"tale": "The war is over. Now everyone must be brought home: Rama to Ayodhya, and Angada to Kishkindha.",
		"sure": "Valmiki tells of the flight home, over the bridge and Kishkindha to Ayodhya.",
		"lore": [
			["Valmiki's Ramayana", "Yuddha Kanda 128", "Rama is crowned in Ayodhya. He gives Angada a pair of armlets, set with cat's-eyes and jewels like moonbeams."],
			["Valmiki's Ramayana", "Uttara Kanda 108", "Years later Sugriva makes Angada king of Kishkindha."]],
		"levels": [
			{"name": "The Lamps of Ayodhya", "parts": ["c6_99_coronation", "c6_100_home"], "at": [82.2, 26.8]}]},
]

static var _of := {}


## Where a level's file stands: chapter from 1, level and part from 0. Zero: not in the journey.
static func find(id: String) -> Vector3i:
	if _of.is_empty():
		for i in ALL.size():
			for j in ALL[i].levels.size():
				for k in ALL[i].levels[j].parts.size():
					_of[ALL[i].levels[j].parts[k]] = Vector3i(i + 1, j, k)
	return _of.get(id, Vector3i.ZERO)


## The chapter a level belongs to, from 1. 0: none.
static func of(id: String) -> int:
	return find(id).x


## Is the second one the same level going on?
static func goes_on(id: String, next: String) -> bool:
	var a := find(id)
	var b := find(next)
	return a.x > 0 and a.x == b.x and a.y == b.y and b.z == a.z + 1


## Chapters 1 to 4 are known from the start; the others keep their names until the story comes there (Reddy, 29 Dec).
const SEEN := 4
const HIDDEN := "Not discovered yet"

static func known(n: int, reached: int) -> bool:
	return n <= maxi(SEEN, reached)


static func called(n: int) -> String:
	return "Chapter %d" % n


## A level's file says what the first plan had; here it learns its true chapter and name.
static func mark(d: Dictionary, id: String) -> void:
	var at := find(id)
	var n := at.x
	if n == 0:
		return
	var parts: Array = ALL[n - 1].levels[at.y].parts
	d.chapter = n
	d.name = ALL[n - 1].levels[at.y].name
	_mend(d, "CHAPTER " + WORDS[n])
	d.kicker = "CHAPTER " + WORDS[n] if at.z == 0 else ""
	var end: Variant = d.get("ending")
	if end is Dictionary and str(end.get("kicker", "")).begins_with("End of "):
		var last: bool = at.y == ALL[n - 1].levels.size() - 1 and at.z == parts.size() - 1
		end.kicker = "End of Chapter " + WORDS[n].capitalize() if last else str(d.name)


static func _mend(v: Variant, word: String) -> void:
	if v is Dictionary:
		var k: Variant = v.get("kicker")
		if k is String and (k.begins_with("CHAPTER ") or k == "PROLOGUE"):
			v.kicker = word
		for x in v.values():
			_mend(x, word)
	elif v is Array:
		for x in v:
			_mend(x, word)
