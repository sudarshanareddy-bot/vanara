class_name SliceChapters
## The eleven chapters of the journey and their 35 levels, in order: name, tale, the god
## whose gift belongs to it, its real place on the map (ui/india.gd). This is the one place
## that says which level belongs where; neither the chapter nor the name nor the number in
## a level's file counts. A level is known by its chapter and its NAME, never by a number.
## "parts": the files that are played one after the other under that name; none: the level
## is not made yet and shows as still to come. How sure each place is: the Story document.

## What gives him a god's power in the middle of a level: these extras, or a step that "gives" one.
const GIVERS := ["dry_well", "wind_speaks", "widow_hut", "small_sun", "wounded_road"]

const WORDS := ["", "ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX", "SEVEN", "EIGHT", "NINE", "TEN", "ELEVEN"]

## lore: what the Ramayana tells of the place, how far it can be trusted (SliceLoreLeaf.TAG) and where it stands; taken from the checked cards in stories/cards.json.
## tale and lore are read BEFORE the chapter is played: they never tell how it ends, who dies or what somebody finds out.
## at: longitude and latitude. look: what stands in the middle instead. wide: how many degrees are seen.
const ALL := [
	{"name": "The Burning Grove", "place": "Kishkindha, today Hampi on the Tungabhadra", "at": [76.4972, 15.359], "wide": 2.0, "sign": "lotus",
		"tale": "Ravana carries Sita away through the sky. The next morning the sacred grove of Kishkindha is on fire, and nobody knows who would want that.",
		"sure": "Valmiki names Kishkindha. Tradition finds it at Hampi, and shows the forbidden hill there too, Matanga hill.",
		"lore": [
			["Valmiki's Ramayana", "Kishkindha Kanda 6", "Sugriva and four companions sit on a hill here when Ravana flies over them with Sita. They hear her cry out, and cannot help her."],
			["Valmiki's Ramayana", "Kishkindha Kanda 11", "Vali flings a dead demon a whole league, and its blood falls on Matanga's hermitage. Since the sage's curse he may not set foot on that hill, so his brother Sugriva is safe there."],
			["Side story", "An invention of this game", "Hunters come over the border and set fire to the sacred grove. In Valmiki's Ramayana there is no such fire."]],
		"levels": [
			{"name": "Fire in the Sacred Grove", "parts": ["rw_fire_grove_1", "rw_fire_grove"], "at": [76.5081, 15.3525]},
			{"name": "The First Lamp of Harvest", "parts": ["rw_harvest_lamp"], "at": [76.5089, 15.368]},
			{"name": "The Forbidden Hill", "parts": ["rw_forbidden_hill"], "at": [76.5175, 15.345]}]},
	{"name": "The Two Brothers", "place": "The ash mound of Nimbapuram, Hampi", "at": [76.4675, 15.3269], "wide": 2.0, "god": "ashvins", "gift": "the Ashvins, the divine twins", "shrine": ["the Sister Stones", 76.4775, 15.3385],
		"tale": "King Vali and his brother Sugriva have become enemies. Now Sugriva has found a new friend, and Angada stands between the two.",
		"sure": "Local tradition ties this mound of ash to King Vali. The Sister Stones are our choice for the twin gods.",
		"lore": [
			["Valmiki's Ramayana", "Kishkindha Kanda 15", "Angada's scouts bring word that two princes of Ayodhya have come. His mother Tara begs Vali to make peace with his brother."],
			["Valmiki's Ramayana", "Kishkindha Kanda 9 and 10", "Vali followed a demon into a cave and did not come out for a year. Sugriva thought he was dead, closed the cave and became king. When Vali came back, he drove his brother out."]],
		"levels": [
			{"name": "The Hall of Two Doors", "parts": ["rw_two_doors"], "at": [76.4613, 15.3379]},
			{"name": "Brother Against Brother", "parts": ["rw_brothers"], "at": [76.4808, 15.3322]},
			{"name": "Farewell to Vali", "parts": ["rw_farewell"], "at": [76.4769, 15.3171]}]},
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
		"tale": "Vanaras come from every mountain to look for a woman whom none of them has ever seen. Only the bears of the southern mountains are missing.",
		"sure": "Local tradition: here Hanuman was born, the son of the Wind.",
		"lore": [
			["Valmiki's Ramayana", "Kishkindha Kanda 37 and 39", "Vanaras come from the whole earth, gold, white, dark as eye-black and red as the morning. Jambavan brings his bears."],
			["Valmiki's Ramayana", "Kishkindha Kanda 40 to 43", "Sugriva sends his people to the four quarters of the world, and tells each party about the lands it will cross. They have one month."],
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
			["Side story", "An invention of this game", "In Valmiki's Ramayana nobody lifts the curse. Here Angada looks for a way to bring the water back."]],
		"levels": [
			{"name": "The Sage's Curse", "parts": ["rw_sages_curse"], "at": [77.35, 12.65]},
			{"name": "The Falling Water", "parts": ["rw_falling_water"], "at": [77.78, 12.12]},
			{"name": "The Sleeping Asura", "parts": ["rw_sleeping_asura"], "at": [78.35, 11.65]}]},
	{"name": "The Golden Cave", "place": "Krishnapuram, at the foot of the southern hills", "at": [77.55, 9.2], "wide": 2.6, "god": "surya", "gift": "Surya, the Sun", "shrine": ["Suryanar temple, near Kumbakonam", 79.4778, 11.0297],
		"tale": "A cave without light, and a golden palace inside it. Whoever goes in does not find the way out alone.",
		"sure": "Local tradition shows the cave here. In Valmiki's Ramayana it lies near the Vindhya hills. The house of the Sun is our invention.",
		"lore": [
			["Valmiki's Ramayana", "Kishkindha Kanda 50", "Birds come out of a dark cave, dripping wet. The thirsty vanaras go in, holding on to one another, for a whole league."],
			["Valmiki's Ramayana", "Kishkindha Kanda 51 and 52", "Inside lies a golden palace. Svayamprabha, \"she who shines by herself\", guards it for her friend Hema."]],
		"levels": [
			{"name": "The Lightless Cave", "parts": ["rw_c2_25_cave"], "at": [77.42, 9.28]},
			{"name": "The House of the Sun", "parts": ["rw_c2_26_sun"], "at": [77.85, 9.42]},
			{"name": "The Palace of Maya", "parts": ["rw_c2_27_maya"], "at": [77.8, 9.02]}]},
	{"name": "The Edge of the Sea", "place": "Mahendra mountain and Kanyakumari", "at": [77.6, 8.35], "wide": 2.6, "god": "agni", "gift": "Agni, the Fire", "shrine": ["Arunachala, the hill of fire", 79.07, 12.23],
		"tale": "The land ends here. The month is over, and nobody has found Sita. Before them lies only the sea.",
		"sure": "Valmiki names Mahendra as the mountain of the leap. The fires on the shore are our invention.",
		"lore": [
			["Valmiki's Ramayana", "Kishkindha Kanda 53 to 56", "The month is over and Sita is not found. Nobody dares to go home without her. On the rock above them sits Sampati, an old vulture who can no longer fly."],
			["Valmiki's Ramayana", "Kishkindha Kanda 65", "The vanaras tell one another how far each of them can leap: ten yojanas, twenty, ninety. Lanka is a hundred yojanas away."]],
		"levels": [
			{"name": "Hanuman's Leap", "parts": ["rw_hanumans_leap"], "at": [77.42, 8.62]},
			{"name": "The Waiting Fires", "parts": ["rw_waiting_fires_1", "rw_waiting_fires_2", "rw_waiting_fires_3", "rw_waiting_fires_4"], "at": [77.62, 8.1]},
			{"name": "The Stolen Shadows", "parts": ["rw_stolen_shadows"], "at": [77.95, 8.62]},
			{"name": "The Honey Grove", "parts": ["rw_honey_grove"], "at": [77.72, 8.42]}]},
	{"name": "The Bridge to Lanka", "place": "Rameswaram and Dhanushkodi", "at": [79.5, 9.145], "wide": 1.5, "god": "ocean", "gift": "Saagara, the Ocean", "shrine": ["Thiruppullani", 78.82, 9.28],
		"tale": "A hundred yojanas of sea lie between Rama and Sita. The vanaras build a road across it.",
		"sure": "Valmiki tells of the bridge. Its line of shoals is still there today.",
		"lore": [
			["Valmiki's Ramayana", "Yuddha Kanda 21", "For three nights Rama lies on the shore and asks the sea to let him pass. The sea does not answer."],
			["Valmiki's Ramayana", "Yuddha Kanda 22", "Nala, the son of the gods' builder, leads the work. The bridge is a hundred yojanas long, and it takes five days."],
			["Later tradition", "Told all over India", "The stones floated because Rama's name was written on them."]],
		"levels": [
			{"name": "Rama and the Ocean", "parts": ["rw_rama_ocean"], "at": [79.22, 9.3]},
			{"name": "The Smallest Builder", "parts": ["rw_smallest_builder"], "at": [79.42, 9.17]},
			{"name": "The Chained Sea Beasts", "parts": ["rw_chained_beasts"], "at": [79.58, 9.12]},
			{"name": "The Far Shore", "parts": ["rw_far_shore"], "at": [79.8, 9.07]}]},
	{"name": "The Siege of Lanka", "place": "Sigiriya, the lion rock", "at": [80.76, 7.96], "look": [80.6, 7.95], "wide": 2.6, "god": "garuda", "gift": "Garuda, king of the birds", "shrine": ["Nainativu, the serpent island", 79.77, 9.62],
		"tale": "Angada carries one last offer of peace to Ravana. Then the gates open.",
		"sure": "Valmiki names Lanka. That Ravana sat on this rock is a story of our own time.",
		"lore": [
			["Valmiki's Ramayana", "Yuddha Kanda 41", "Angada goes over the wall alone with Rama's last message: give back Sita, or fight."],
			["Later tradition", "Ramcharitmanas, Lanka Kanda", "Here the visit to Ravana's court is told at length, with a trial of strength that everybody in India knows."],
			["Valmiki's Ramayana", "Yuddha Kanda 44", "The battle goes on after sunset. It is so dark that friends ask one another: are you a vanara, or a rakshasa?"]],
		"levels": [
			{"name": "Ravana's Court", "parts": ["rw_ravanas_court"], "at": [80.76, 7.96]},
			{"name": "The Gates of Lanka", "parts": ["rw_gates_of_lanka"], "at": [80.35, 8.25]},
			{"name": "The Serpent Towers", "parts": ["rw_serpent_towers"], "at": [80.25, 7.75]},
			{"name": "The Stealer of Faces", "parts": ["rw_stealer_of_faces"], "at": [80.65, 7.55]}]},
	{"name": "The Last Battle", "place": "Ritigala hill and the field before Lanka", "at": [80.65, 8.11], "look": [80.95, 7.95], "wide": 2.6, "god": "vishvakarma", "gift": "Vishvakarma, builder of the gods. In the last battle all nine",
		"tale": "Ravana wakes his brother Kumbhakarna, and the earth shakes under his feet. Everything that began in the forest will be decided on this field.",
		"sure": "Later tradition ties this hill to Hanuman and to the war.",
		"lore": [
			["Valmiki's Ramayana", "Yuddha Kanda 66", "The vanaras run from the giant. Angada stops them: have you forgotten who you are?"],
			["Valmiki's Ramayana", "Yuddha Kanda 60", "Kumbhakarna sleeps for months at a time. They beat drums, blow conches and drive elephants over him to wake him."]],
		"levels": [
			{"name": "The Waking Giant", "parts": ["rw_waking_1", "rw_waking_2"], "at": [81.2, 7.42]},
			{"name": "The Road of the Wounded", "parts": ["rw_road_1", "rw_road_2"], "at": [81.15, 8.3]},
			{"name": "Indrajit's Last Rite", "parts": ["rw_rite_1", "rw_rite_2"], "at": [80.75, 8.5]},
			{"name": "Rama and Ravana", "parts": ["rw_last_1", "rw_last_2", "rw_last_3"], "at": [80.98, 7.95]}]},
	{"name": "The Way Home", "place": "Ayodhya, and home to Kishkindha", "at": [82.2, 26.8], "wide": 4.0, "sign": "diya",
		"tale": "The war is over. Now everyone must be brought home: Rama to Ayodhya, and Angada to Kishkindha.",
		"sure": "Valmiki tells of the flight home, over the bridge and Kishkindha to Ayodhya.",
		"lore": [
			["Valmiki's Ramayana", "Ayodhya Kanda 115", "For fourteen years Bharata has not sat on his brother's throne. He set Rama's sandals there, and rules only in his name."],
			["Valmiki's Ramayana", "Yuddha Kanda 123", "From the flying palace Rama shows Sita the places of their long way: the field of battle, the bridge, Kishkindha."]],
		"levels": [
			{"name": "The Lamps of Ayodhya", "parts": ["rw_home_1", "rw_home_2", "rw_home_3", "rw_home_4", "rw_home_5"], "at": [82.2, 26.8]}]},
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


## Has he a god's power in a level of ALL (an entry of "levels")? "start", "comes" (the god gives it on the way) or "".
static func power_in(l: Dictionary) -> String:
	var comes := ""
	for i in l.parts.size():
		var d: Dictionary = SlicePlan.open(l.parts[i]).d
		if str(d.gift) != "":
			return "start" if i == 0 else "comes"
		if d.tasks.any(func(t): return t.get("gives", "") is String and SliceGifts.book().has(t.get("gives", ""))) or d.extras.any(func(x): return x.do in GIVERS):
			if i == 0 and d.extras.any(func(x): return x.do == "small_sun" and "start" in x.get("given", [])): # he still carries it
				return "start"
			comes = "comes"
	return comes


## The same in words, for the chapter map: nobody should miss a power that the story has not given yet.
static func power_words(chapter: int, l: Dictionary) -> String:
	var c: Dictionary = ALL[chapter - 1]
	if not c.has("god") or l.parts.is_empty():
		return ""
	var power: String = SliceGifts.title(c.god)
	match power_in(l):
		"start":
			return "Your power here: " + power + (". In the great fight all nine" if SlicePlan.open(l.parts[mini(1, l.parts.size() - 1)]).d.grown.size() == 9 else "")
		"comes":
			return "Your power here: %s. You are given it on the way" % power
	var n: int = c.levels.find(l)
	for i in range(n + 1, c.levels.size()):
		if power_in(c.levels[i]) != "":
			return "No god's power yet. Later in this chapter: " + power
	return "You need no god's power in this level"
