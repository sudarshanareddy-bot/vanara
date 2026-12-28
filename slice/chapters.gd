class_name SliceChapters
## The eleven chapters of the journey: name, tale, the god whose gift belongs to
## it, its real place on the map (ui/india.gd) and its levels in order. This is
## the one place that says which level belongs where; the number of a chapter in
## a level's file is only what the first plan had. A level written as words, not
## as an id, is not made yet and is shown as still to come: when it is made, put
## its id there. How sure each place is: the Story document, page "The story".

const WORDS := ["", "ONE", "TWO", "THREE", "FOUR", "FIVE", "SIX", "SEVEN", "EIGHT", "NINE", "TEN", "ELEVEN"]

## at: longitude and latitude. look: what stands in the middle instead. picture, wide: which map, and how many degrees of it are seen.
const ALL := [
	{"name": "The Burning Grove", "place": "Kishkindha, today Hampi on the Tungabhadra", "at": [76.4935, 15.3565], "picture": "kishkindha", "sign": "lotus",
		"tale": "Ravana has carried Sita away. His spy hunts everyone who saw it, and the hunt leads into Kishkindha, the kingdom of the vanaras.",
		"sure": "Valmiki names Kishkindha. Tradition finds it at Hampi.",
		"levels": ["prologue", "mango_groves"]},
	{"name": "The Two Brothers", "place": "Matanga hill, Hampi", "at": [76.4665, 15.3335], "picture": "kishkindha", "god": "surya", "gift": "Surya, the Sun",
		"tale": "Rama comes to the vanaras for help. It costs Angada his father.",
		"sure": "The hill that Vali may not enter, because of the sage Matanga's curse. Tradition shows it at Hampi.",
		"levels": ["c1_06_border", "The House of the Sun", "c1_08_duel", "c1_09_grief"]},
	{"name": "The Long Rain", "place": "Malyavanta hill, Hampi", "at": [76.4905, 15.3283], "picture": "kishkindha", "god": "indra", "gift": "Indra, lord of storms",
		"tale": "For four months of rain no army can march. Rama waits on his hill, and the river rises.",
		"sure": "Tradition says that Rama waited out the rains on this hill.",
		"levels": ["c1_11_monsoon", "The Drowned Fort", "c1_12_spy"]},
	{"name": "The Gathering Host", "place": "Anjanadri hill, Anegundi", "at": [76.4755, 15.3527], "picture": "kishkindha", "god": "vayu", "gift": "Vayu, the Wind",
		"tale": "Vanaras come from every mountain. Four armies will search the four quarters of the world, and Angada leads the one that goes south.",
		"sure": "Local tradition: here Hanuman was born, the son of the Wind.",
		"levels": ["c1_14_armies", "River of Sails", "c1_15_valley", "c1_16_directions"]},
	{"name": "The Dead Forest", "place": "Hogenakkal falls on the Kaveri", "at": [77.78, 12.12], "picture": "south", "wide": 11.0, "god": "varuna", "gift": "Varuna, lord of the waters",
		"tale": "A sage's curse has killed a whole forest. The search party goes through it without water, and one month is all they have.",
		"sure": "Valmiki names the Kaveri on the road south. The falls are our choice; his dead forest lies nearer the Vindhya hills.",
		"levels": ["c2_19_cursed", "Falling Water", "c2_20_asura"]},
	{"name": "The Golden Cave", "place": "Krishnapuram, at the foot of the southern hills", "at": [77.35, 9.07], "picture": "south", "wide": 11.0, "god": "agni", "gift": "Agni, the Fire", "shrine": ["Arunachala, the fire hill", 79.07, 12.23], "off": [-34, -22],
		"tale": "A cave without light, and a golden palace inside it. Whoever goes in does not find the way out alone.",
		"sure": "Local tradition shows the cave here. In Valmiki it lies near the Vindhya hills. The fire hill is our choice.",
		"levels": ["c2_25_cave", "The Root Under the Earth", "c2_26_golden", "c2_28_guardian", "c2_31_sampati"]},
	{"name": "The Edge of the Sea", "place": "Mahendra mountain and Kanyakumari", "at": [77.55, 8.08], "picture": "south", "wide": 9.0, "god": "ashvins", "gift": "the Ashvins, the twin healers", "shrine": ["The hill of healing herbs", 77.51, 8.13], "off": [0, 34],
		"tale": "The land ends here. Hanuman leaps for Lanka, and Angada must keep the others alive until he returns.",
		"sure": "Valmiki names Mahendra as the mountain of the leap. The herb hill is our choice for the healers.",
		"levels": ["c2_32_leap", "c3_33_mahendra", "The Hall of Two Doors", "c3_34_camp", "c3_37_boats", "c3_39_seizer", "c3_44_feast"]},
	{"name": "The Bridge to Lanka", "place": "Rameswaram and Dhanushkodi", "at": [79.44, 9.165], "picture": "bridge", "wide": 1.6, "god": "ocean", "gift": "Saagara, the Ocean", "shrine": ["Thiruppullani", 78.82, 9.28], "off": [0, -34],
		"tale": "A hundred yojanas of sea lie between Rama and Sita. The vanaras build a road across it.",
		"sure": "Valmiki tells of the bridge. Its line of shoals is still there today.",
		"levels": ["c4_50_message", "c4_52_anger", "c4_53_quarry", "c4_54_plan", "c4_56_squirrel", "The Chained Beasts", "c4_58_whirlpool", "c4_60_shore"]},
	{"name": "The Siege of Lanka", "place": "Sigiriya, the lion rock", "at": [80.76, 7.96], "picture": "south", "wide": 9.6, "look": [80.3, 8.35], "god": "garuda", "gift": "Garuda, king of the birds", "shrine": ["Nainativu, the serpent island", 79.77, 9.62], "off": [30, 20],
		"tale": "Angada carries one last offer of peace to Ravana. Then the gates open.",
		"sure": "Valmiki names Lanka. That Ravana sat on this rock is a story of our own time.",
		"levels": ["c5_65_court", "c5_66_roof", "c5_67_firstday", "c5_68_serpents", "c5_69_wings", "The Serpent Towers", "c5_71_vajra"]},
	{"name": "The Waking Giant", "place": "Ritigala hill, Lanka", "at": [80.65, 8.11], "picture": "south", "wide": 9.6, "look": [80.3, 8.35], "god": "vishvakarma", "gift": "Vishvakarma, builder of the gods", "off": [-26, -24],
		"tale": "Ravana wakes his brother Kumbhakarna, and the earth shakes under his feet.",
		"sure": "Later tradition: this hill is a piece of the mountain of herbs that Hanuman carried.",
		"levels": ["c5_76_rally", "The Road of the Wounded", "c5_78_kumbha", "c5_79_narantaka", "c5_85_falsesita"]},
	{"name": "The Last Battle and the Way Home", "place": "Lanka, Ayodhya, and home to Kishkindha", "at": [82.2, 26.8], "picture": "india", "sign": "diya", "gift": "All nine gifts, and then none",
		"tale": "The war must end. Then everyone must be brought home: Rama to Ayodhya, and Angada to Kishkindha.",
		"sure": "Valmiki tells of the flight home, over the bridge and Kishkindha to Ayodhya.",
		"levels": ["c5_86_nikumbhila", "c5_87_mahaparshva", "c5_90_final", "c6_94_raiders", "c6_95_laststand", "c6_99_coronation", "c6_100_home"]},
]

static var _of := {}


## The chapter a level belongs to, from 1. 0: none.
static func of(id: String) -> int:
	if _of.is_empty():
		for i in ALL.size():
			for l in ALL[i].levels:
				_of[l] = i + 1
	return _of.get(id, 0)


static func called(n: int) -> String:
	return "Chapter %d" % n


## A level's file says what the first plan had; here it learns its true chapter.
static func mark(d: Dictionary, id: String) -> void:
	var n := of(id)
	if n == 0:
		return
	d.chapter = n
	_mend(d, "CHAPTER " + WORDS[n])
	var end: Variant = d.get("ending")
	if end is Dictionary and str(end.get("kicker", "")).begins_with("End of "):
		end.kicker = "End of Chapter " + WORDS[n].capitalize() if ALL[n - 1].levels.back() == id else str(d.get("name", ""))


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
