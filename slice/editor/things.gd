class_name SliceThings
extends RefCounted
## What the level editor can place, and how each thing is written in a level's
## file (plan.gd): where its place stands, what can be changed about it, and
## what a new one looks like. The editor itself knows no kinds. To teach it
## something new, add it to TOOLS, to things() and to add().

const TOOLS := [
	["Start and finish", [["start", "Start here"], ["finish", "Finish here"], ["lamp", "Lamp shrine"]]],
	["Notes", [["jot", "Note on the map"]]],
	["Shape and smooth", [["shape:raise", "Raise"], ["shape:lower", "Lower"], ["shape:flat", "Flatten"], ["shape:smooth", "Smooth"], ["shape:cliff", "Cliff"], ["shape:gorge", "Gorge"], ["hill", "Hill"], ["burnt", "Scorched ground"]]],
	["Roads", [["line:path", "Earth road"], ["line:stone", "Stone road"], ["clearing", "Clearing"]]],
	["Rivers and ponds", [["line:river", "River, point by point"], ["shape:river", "River, drawn by hand"], ["pond", "Pond"]]],
	["Sea", [["sea:beach", "Sea with a beach"], ["sea:cliff", "Sea below cliffs"], ["sea:isle", "Sea all round"], ["sea:none", "No sea"], ["stack", "Rock in the sea"], ["tide", "The water rises or falls"]]],
	["Rocks", [["boulder", "Great boulder"], ["rock", "Mossy rocks"], ["building:rock_peak", "Rocky hill"]]],
	["Caves", [["piece:cave", "Cave to walk into"], ["building:cave", "Cave entrance"], ["building:cave_column", "Cave column"], ["building:dripstone", "Dripstone"]]],
	["Paint plants", [["plants:jungle", "Deep jungle"], ["plants:light", "Light forest"], ["plants:river", "Riverside"], ["plants:mango", "Mango grove"], ["plants:open", "Open grass"], ["plants:clear", "Clear plants away"]]],
	["Single plants", [["tree:k_mango", "Mango tree"], ["tree:k_banyan", "Banyan"], ["tree:k_banyan_old", "Old banyan"], ["tree:k_peepal", "Peepal"], ["tree:k_bamboo", "Bamboo"],
		["tree:island_tree", "Rain tree"], ["tree:k_arecanut1", "Areca palm"], ["tree:k_neem", "Neem"], ["tree:k_banana", "Banana plant"], ["meadow", "Flower meadow"], ["palm", "Young palm"], ["great", "Great palm"], ["hide", "Hiding ferns"], ["burning", "Burning tree"]]],
	["Village", [["building:hut", "Hut"], ["building:house_a", "House, small"], ["building:house_b", "House, long"], ["building:house_c", "House, tall"], ["building:well", "Well"], ["garland", "Garland across a street"], ["lookout", "Lookout with a flag"], ["court", "Paved court"]]],
	["Goods", [["prop:sack", "Sacks"], ["prop:jar", "Jar"], ["prop:timber", "Timber"], ["prop:rope", "Coil of rope"], ["prop:sledge", "Sledge"], ["prop:meal", "A meal in a cloth"], ["prop:post", "Mooring post"], ["prop:diya", "Small lamp"], ["prop:altar", "Altar"], ["prop:nest", "Nest"], ["prop:block", "Cut stone"]]],
	["Ruins and walls", [["building:gopuram_old", "Old tower"], ["building:arch", "Stone gate"], ["building:wall", "Broken wall"], ["building:pillar", "Pillar"], ["building:mandapa_ruin", "Ruined hall"], ["building:terrace_ruin", "Ruined terrace"], ["building:court_wall_broken", "Broken temple wall"]]],
	["Battle remains", [["stake", "War banner"], ["fallen", "Fallen vanara"], ["prop:banner", "Rama's banner"], ["prop:black_banner", "Black banner of Lanka"], ["prop:arrows", "Spent arrows"], ["prop:chariot", "Broken chariot"], ["prop:wreck", "Wreck"], ["prop:siege_ladder", "Siege ladder"], ["prop:siege_ladder_broken", "Broken siege ladder"], ["prop:lances", "Planted lances"], ["prop:embers", "Burnt siege engine"], ["prop:boat", "Raiding boat"], ["prop:drum", "War drum"], ["prop:black_altar", "Black altar"], ["prop:thorns", "Thorns"]]],
	["Temples", [["building:hall", "Temple hall"], ["building:gopuram", "Temple tower"], ["building:nandi", "Nandi"], ["building:elephant_stone", "Stone elephant"], ["building:mandapa", "Pillared hall"], ["building:hill_shrine", "Hill shrine"], ["building:lamp_tower", "Lamp tower"], ["building:balance_gate", "Tall gate"],
		["building:steps", "River steps"], ["building:tank", "Temple tank"], ["building:court_wall", "Temple wall"], ["building:shrine_carved", "Carved shrine"],
		["building:royal_platform", "Royal platform"], ["building:temple_red", "Red stone temple"], ["building:stone_chariot", "Stone chariot"], ["building:narasimha", "Narasimha"], ["building:tower_a", "Temple tower a"], ["building:tower_b", "Temple tower b"],
		["building:tower_c", "Temple tower c"], ["building:relief_wall", "Carved wall"], ["building:pillar_carved", "Carved pillar"], ["building:stone_temple", "Tall stone temple"],
		["building:doorway", "Carved doorway"], ["building:carved_base", "Carved temple base"], ["building:pillar_yali", "Lion-beast pillar"], ["building:lion_seated", "Seated lion"], ["building:hero_stone", "Hero stone"]]],
	["Lanka", [["building:round_ruin", "Round ruin"], ["building:guardian", "Gate guardian"], ["building:split_gate", "Split gateway"], ["building:lanka_wall", "City wall"], ["building:lanka_gate", "City gate"], ["building:lanka_tower", "Seven-storey palace"],
		["building:lanka_house_a", "Lanka house, small"], ["building:lanka_house_b", "Lanka house, long"], ["building:lanka_house_c", "Lanka house, tall"], ["building:lanka_hall", "Pillared hall"], ["building:lion_guard", "Lion guard"], ["building:naga", "Serpent rail"], ["building:palace_tower", "Palace tower"], ["building:lanka_temple", "Great temple"]]],
	["Puzzle pieces", [["piece:plate", "Stone plate to stand on"], ["piece:lever", "Lever"], ["piece:mirror", "Mirror"], ["piece:sunstone", "Sun stone"], ["piece:pillar", "Bronze pillar for lightning"], ["piece:mill", "Windmill"], ["piece:basin", "Dry basin"], ["piece:bed", "Dry stream"], ["piece:root", "Dry root"], ["piece:bay", "Bay the sea can leave"], ["piece:beast", "Chained sea beast"],
		["piece:gate", "Gate"], ["piece:door", "Stone door"], ["piece:veil", "False wall"], ["piece:spring", "Black spring"], ["piece:smoke", "Bank of smoke"], ["piece:block", "Stone block"], ["piece:sign", "Signpost"], ["piece:dark", "Dark place"]]],
	["Camera areas", [["view:side", "From the side, 2D"], ["view:above", "From above"], ["view:behind", "Low behind him"]]],
	["Chests", [["piece:chest", "Chest"]]],
	["Fires", [["piece:fire:campfire", "Campfire"], ["piece:fire:torch", "Torch"], ["piece:fire:basket", "Fire basket"]]],
	["Boats", [["piece:boat", "Boat with a sail"]]],
	["Camps", [["camp", "New camp"]]],
	["Rakshasas", [["foe:warrior", "Warrior"], ["foe:scout", "Scout"], ["foe:archer", "Archer"], ["foe:brute", "Brute"], ["foe:sorcerer", "Sorcerer"], ["foe:ghoul", "Ghoul"]]],
	["Bosses", [["boss", "Boss battle"]]],
	["Traps", [["trap:pit", "Pit"], ["trap:snare", "Net snare"], ["trap:log", "Rolling log"], ["trap:darts", "Dart face"], ["trap:fire", "Fire line"], ["trap:rocks", "Hanging rocks"], ["hazard:rocks", "Rocks fall here"], ["hazard:lightning", "Lightning strikes here"], ["hazard:arrows", "Arrows rain here"], ["hazard:fire", "Fire falls here"]]],
	["Things to throw", [["loose:stone", "Stone"], ["loose:boulder", "Boulder"], ["loose:log", "Log"], ["loose:pot", "Clay pot"], ["loose:firepot", "Fire pot"]]],
	["Companions", [["ally:chapala", "Chapala, spear"], ["ally:laghu", "Laghu, sling"], ["ally:hanuman", "Hanuman, mace"], ["ally:jambavan", "Jambavan, claws"]]],
	["People", [["friend:rama", "Rama"], ["friend:lakshmana", "Lakshmana"], ["friend:sita", "Sita"], ["friend:sugriva", "Sugriva"], ["friend:tara", "Tara"], ["friend:vibhishana", "Vibhishana"], ["friend:nala", "Nala"], ["friend:nila", "Nila"],
		["friend:sushena", "Sushena, healer"], ["friend:soldier", "Vanara soldier"], ["friend:scout", "Vanara scout"], ["friend:elder", "Elder"], ["friend:mother", "Mother"], ["friend:child", "Child"], ["friend:hermit", "Hermit"],
		["friend:citizen1", "Man"], ["friend:woman1", "Woman"]]],
	["Animals", [["animal:chital", "Spotted deer"], ["animal:blackbuck", "Blackbuck"], ["animal:peacock", "Peacock"], ["animal:macaque", "Monkey"], ["animal:elephant", "Elephant"],
		["animal:dhole", "Wild dog"], ["animal:myna", "Myna"], ["animal:kite", "Kite"]]],
	["Story steps", [["stone", "Name stone"], ["step:reach", "Go somewhere"], ["step:fight", "Clear a place"], ["step:gather", "Gather things"], ["step:run", "Timed run"],
		["step:chase", "Chase"], ["step:escort", "Escort"], ["step:defend", "Defend"], ["step:sneak", "Free captives"], ["step:solve", "Solve a puzzle"],
		["step:talk", "Talk to somebody"], ["step:carry", "Carry things"], ["step:strike", "Strike, or use a power"], ["step:alike", "Find the real one"], ["step:line", "Battle line"], ["step:stand", "Hold your ground"],
		["step:remedy", "Mend with herbs"], ["step:gift", "A god's gift"], ["step:span", "Cross the broken bridge"], ["step:surge", "Part the sea"], ["step:flight", "Fly with Garuda"]]],
]
## How the list on the left is laid out: branches, and what each opens into (names from TOOLS).
const TREE := [
	["Land", ["Shape and smooth", "Roads", "Rivers and ponds", "Sea", "Rocks", "Caves"]],
	["Nature", ["Paint plants", "Single plants", "Animals"]],
	["Buildings", ["Village", "Goods", "Temples", "Ruins and walls", "Lanka", "Fires", "Boats"]],
	["Enemies", ["Camps", "Rakshasas", "Bosses", "Traps", "Battle remains"]],
	["Friends", ["Companions", "People"]],
	["Goals and puzzles", ["Start and finish", "Story steps", "Puzzle pieces", "Camera areas", "Chests", "Things to throw", "Notes"]],
]
const FOES := [["warrior", "Warrior"], ["scout", "Scout"], ["archer", "Archer"], ["brute", "Brute"], ["sorcerer", "Sorcerer"], ["ghoul", "Ghoul"], ["shield", "Shield bearer"], ["captain", "Captain"], ["stalker", "Stalker"]]
const STEP_NAMES := {"reach": "Go somewhere", "fight": "Clear a place", "champion": "A foe with a name", "marks": "Gather or run", "chase": "Chase", "escort": "Escort", "defend": "Defend", "sneak": "Free captives", "solve": "Solve a puzzle",
	"talk": "Talk to somebody", "carry": "Carry things", "alike": "Find the real one", "line": "Battle line", "stand": "Hold your ground", "remedy": "Mend with herbs", "gift": "A god's gift", "span": "Cross the broken bridge", "surge": "Part the sea", "flight": "Fly with Garuda"}
const LIFTED := [["sack", "Sacks"], ["jar", "Jars"], ["water", "Water jars"], ["honey", "Honey"], ["flower", "Flowers"], ["sandalwood", "Sandalwood"], ["timber", "Timber"], ["block", "Stone blocks"], ["weight", "Golden weights"], ["rope", "Coils of rope"], ["jewel", "Jewels"], ["nest", "Nests"], ["chick", "Eagle chicks"], ["turtle", "Turtles"], ["diya", "Small lamps"], ["flame", "Flames"]]
const TOUCHED := [["garland", "Garlands"], ["mango", "Mango baskets"], ["flower", "Flowers"], ["herb", "Herbs"], ["honeycomb", "Honeycombs"], ["scared", "Frightened vanaras"], ["sleepers", "Sleeping vanaras"], ["dolphin", "Dolphins in nets"], ["cage", "Cages"], ["pen", "Animal pens"],
	["post", "Mooring posts"], ["wedge", "Wedges"], ["timber", "Timber"], ["chain", "Chains"], ["thorns", "Thorns"], ["thread", "Cords of shadow"], ["seal", "Golden seals"], ["black_altar", "Black altars"], ["drum", "War drums"], ["pool", "Black pools"], ["dry_spring", "Dry springs"], ["pit", "Pits"], ["boat", "Raiding boats"], ["siege_ladder", "Siege ladders"], ["diya", "Small lamps"], ["brazier", "Fire bowls"], ["campfire", "Cold campfires"]]
## Places of a step that are only points: list in the file -> [what one is called, where its x stands, colour]
const STEP_POINTS := {"items": ["Thing to lift", 0, "story"], "to": ["Where it belongs", 0, "piece"], "rings": ["Ring in the air", 0, "piece"], "hurt": ["Somebody wounded", 0, "story"], "plants": ["Herb to gather", 1, "plant"]}
const COLOURS := {"land": Color("c9a26a"), "water": Color("63c7e8"), "plant": Color("7ddc6b"), "stone": Color("d9d2c4"), "foe": Color("ff5a40"), "animal": Color("ffd98a"), "story": Color("ffc24a"), "burnt": Color("b06a50"), "note": Color("fff4dc"), "piece": Color("ff9ad0"), "view": Color("b9a4ff")}


## One thing that can be picked up. `arr[i]` and `arr[i + 1]` are its x and z.
class Thing:
	var key := "" ## the same after a change elsewhere, so that it stays chosen
	var says := ""
	var look := "land" ## COLOURS
	var small := false ## a point of something else: drawn smaller
	var arr: Array
	var i := 0
	var list: Variant = null ## what it is taken out of when deleted; null: it cannot be
	var item: Variant
	var along: Array = [] ## [[array, index], ...]: what moves with it
	var props: Array = []
	var ring := -1.0 ## how wide it is, drawn on the ground
	var turn: Array = [] ## [holder, key]: what R turns
	var builds := true ## the land must be built again after a change
	var owner := "" ## key of what it belongs to
	var tip := ""

	func at() -> Vector2:
		return Vector2(arr[i], arr[i + 1])

	func move(to: Vector2) -> void:
		var by := to - at()
		for a in [[arr, i]] + along:
			a[0][a[1]] = snappedf(a[0][a[1]] + by.x, 0.1)
			a[0][a[1] + 1] = snappedf(a[0][a[1] + 1] + by.y, 0.1)


# ------------------------------------------------------------------ what can be changed
static func num(says: String, of: Variant, at: Variant, lo: float, hi: float, step := 0.5, unit := "") -> Dictionary:
	return {"type": "num", "says": says, "of": of, "at": at, "lo": lo, "hi": hi, "step": step, "unit": unit}


static func pick(says: String, of: Variant, at: Variant, options: Array) -> Dictionary:
	return {"type": "pick", "says": says, "of": of, "at": at, "options": options}


static func text(says: String, of: Variant, at: Variant, long := false) -> Dictionary:
	return {"type": "text", "says": says, "of": of, "at": at, "long": long}


static func tick(says: String, of: Variant, at: Variant) -> Dictionary:
	return {"type": "tick", "says": says, "of": of, "at": at}


## A row of buttons, one of them on: options are [name, value]. take(value) does it, now() says which is on.
static func choice(says: String, options: Array, take: Callable, now: Callable) -> Dictionary:
	return {"type": "choice", "says": says, "options": options, "take": take, "now": now}


## Writes a setting's new value where it belongs.
static func give(p: Dictionary, v: Variant) -> void:
	if p.type == "choice":
		p.take.call(v)
	else:
		p.of[p.at] = v
	if p.has("then"):
		p.then.call()


## The settings that all of these lists of settings have, each of them changing all at once ("with").
static func together(lists: Array) -> Array:
	var out := []
	for p in lists[0] if lists else []:
		if p.type in ["text", "more"]:
			continue
		var same := [p]
		for l in lists.slice(1):
			for q in l:
				if q.type == p.type and q.says == p.says and q.get("options") == p.get("options"):
					same.append(q)
					break
		if same.size() == lists.size():
			var one: Dictionary = p.duplicate()
			one.erase("then")
			one["with"] = same
			out.append(one)
	return out


# ------------------------------------------------------------------ how strong a rakshasa is
const MIGHT := [["Easy", {"health": 0.6, "damage": 0.6, "speed": 0.9}], ["Normal", {}], ["Hard", {"health": 1.6, "damage": 1.5, "speed": 1.1}], ["Very hard", {"health": 2.5, "damage": 2.0, "speed": 1.2}]]
const MIGHTS := [["Health", "health", 10.0, 500.0], ["Damage", "damage", 10.0, 400.0], ["Speed", "speed", 50.0, 160.0]]


## `g` holds "health", "damage" and "speed" as so many times what is usual; left out: 1.
static func might(g: Dictionary) -> Array:
	var out := [choice("How hard", MIGHT,
		func(v: Dictionary) -> void:
			for q in MIGHTS:
				if v.has(q[1]):
					g[q[1]] = v[q[1]]
				else:
					g.erase(q[1]),
		func() -> String:
			for m in MIGHT:
				if MIGHTS.all(func(q): return is_equal_approx(float(g.get(q[1], 1.0)), float(m[1].get(q[1], 1.0)))):
					return m[0]
			return "")]
	for q in MIGHTS:
		var now := {"v": roundf(float(g.get(q[1], 1.0)) * 100.0)}
		var p := num(q[0], now, "v", q[2], q[3], 5.0, " %")
		p.then = func():
			if is_equal_approx(now.v, 100.0):
				g.erase(q[1])
			else:
				g[q[1]] = snappedf(now.v / 100.0, 0.01)
		out.append(p)
	return out


## What is usual for his kind, in words.
static func usual(g: Dictionary) -> String:
	var k: Dictionary = SliceRakshasa.KINDS.get(SlicePlan.rakshasa(g.kind), {})
	if k.is_empty():
		return ""
	var kind := SlicePlan.rakshasa(g.kind)
	return "Now %d health, a blow takes %d" % [roundi(k.hp * SliceMoves.strength(kind, "health") * g.get("health", 1.0)), roundi(k.dmg * SliceMoves.strength(kind, "damage") * g.get("damage", 1.0))]


# ------------------------------------------------------------------ many at once
## Every place that moves with these things, each of them once: [array, index].
static func places_in(list: Array) -> Array:
	var out := []
	for t: Thing in list:
		for q in [[t.arr, t.i]] + t.along:
			if not out.any(func(o): return o[1] == q[1] and is_same(o[0], q[0])):
				out.append(q)
	return out


## Things with the same answer are of one kind. "": it is one of its own.
static func kind_of(t: Thing) -> String:
	var root := t.key.get_slice("/", 0)
	if t.small or root in ["start", "boss", "lines"]:
		return ""
	if "/guards/" in t.key:
		return "foe:" + t.says
	if t.key.count("/") > 1 or root == "tasks":
		return ""
	return root + ":" + t.says if root in ["pieces", "views", "trees", "buildings", "animals", "traps", "loose", "folk", "allies", "plants", "shape"] else root


## A button: `what` is handed to add_to().
static func more(says: String, what: String) -> Dictionary:
	return {"type": "more", "says": says, "what": what}


static func _name(group: String, id: String) -> String:
	for g in TOOLS:
		for t in g[1]:
			if t[0] == group + ":" + id:
				return t[1]
	return id.trim_prefix("k_").replace("_", " ").capitalize()


static func _options(group: String) -> Array:
	var out := []
	for g in TOOLS:
		for t in g[1]:
			if t[0].begins_with(group + ":"):
				out.append([t[0].get_slice(":", 1), t[1]])
	return out


static func _make(out: Array, key: String, says: String, look: String, arr: Array, i: int, list: Variant, item: Variant, props := []) -> Thing:
	var t := Thing.new()
	t.key = key
	t.says = says
	t.look = look
	t.arr = arr
	t.i = i
	t.list = list
	t.item = item
	t.props = props
	out.append(t)
	return t


# ------------------------------------------------------------------ everything there is
static func things(d: Dictionary) -> Array:
	var out := []
	_make(out, "start", "Start", "story", d.start, 0, null, null).tip = "Angada wakes here"
	for k in d.shape.size():
		var s: Dictionary = d.shape[k]
		var props := [num("How wide", s, "wide", 2.0, 24.0, 0.5, " m")]
		if s.do != "flat":
			props.append(num("How deep the water is" if s.do == "river" else "How deep" if s.do in ["lower", "gorge"] else "How high", s, "high", 0.5, 4.0 if s.do == "river" else 16.0, 0.25, " m"))
		var t := _make(out, "shape/%d" % k, SliceShape.KINDS[s.do].says, "water" if s.do == "river" else "land", s.way[s.way.size() / 2], 0, d.shape, s, props)
		t.along = _places(s.way).filter(func(q): return not is_same(q[0], t.arr))
		t.tip = {"flat": "As high as the place where you began to draw", "river": "It is dug down to the water. How high the water stands is set under Surroundings", "cliff": "Angada climbs it. Rakshasas must walk round", "gorge": "Dig deeper than the water stands, and there is a river in it"}.get(s.do, "")
	for k in d.lines.size():
		var s: Dictionary = d.lines[k]
		var kind: String = SliceLines.KINDS[s.do].says
		for i in s.way.size():
			var q: Array = s.way[i]
			if q.size() < 3:
				q.append(100.0)
			var props := [num("How wide, all of it", s, "wide", 2.0, 30.0, 0.5, " m"), num("Width just here", q, 2, 30.0, 300.0, 5.0, " %")]
			if s.do == "river":
				props.append(num("How deep the water is", s, "deep", 0.5, 4.0, 0.25, " m"))
			else:
				props.append(pick("What it is made of", s, "do", [["path", "Earth"], ["stone", "Stone"]]))
			props += [more("One more point after this", "point"), more("Take all of it away", "no_line")]
			var t := _make(out, "lines/%d/%d" % [k, i], kind, "water" if s.do == "river" else "land", q, 0, s.way, q, props)
			t.small = true
			t.tip = "Drag the points. A small + between two of them makes a new one. Delete takes one point away." + (" How high the water stands is set under Surroundings" if s.do == "river" else " Where it meets a river it goes through by a ford")
		var on := SliceLines.curve(s)
		for i in s.way.size() - 1: # a + halfway: dragging it makes a point
			var mid := (Vector2(s.way[i][0], s.way[i][1]) + Vector2(s.way[i + 1][0], s.way[i + 1][1])) * 0.5
			var best := mid
			var least := INF
			for q in on:
				if Vector2(q.x, q.y).distance_to(mid) < least:
					least = Vector2(q.x, q.y).distance_to(mid)
					best = Vector2(q.x, q.y)
			var t := _make(out, "lines/%d/plus/%d" % [k, i], "New point", "water" if s.do == "river" else "land", _p(best), 0, null, null)
			t.small = true
			t.owner = "lines/%d/" % k
	for k in d.plants.size():
		var s: Dictionary = d.plants[k]
		var name_: String = SlicePlants.MIXES[s.mix].says
		var all: bool = s.get("all", false)
		var props := [pick("What grows here", s, "mix", SlicePlants.MIXES.keys().map(func(m): return [m, SlicePlants.MIXES[m].says]))]
		if not all:
			props.append(num("How wide", s, "wide", 2.0, 24.0, 0.5, " m"))
		if s.mix != "clear":
			props.append(num("How thick", s, "thick", 20.0, 200.0, 5.0, " %"))
			props.append(more("Grow it differently", "again"))
		var t := _make(out, "plants/%d" % k, name_ + (", the whole land" if all else ""), "plant", s.way[s.way.size() / 2] if s.has("way") else [d.land.middle[0], d.land.middle[1]], 0, d.plants, s, props) # "all" may stand without a way
		t.along = _places(s.get("way", [])).filter(func(q): return not is_same(q[0], t.arr))
		t.tip = "Keeps off water, cliffs, paths and whatever you placed"
	for k in d.jots.size():
		var j: Dictionary = d.jots[k]
		var t := _make(out, "jots/%d" % k, j.says if j.says != "" else "Note", "note", j.at, 0, d.jots, j, [text("What should be here, or happen here", j, "says", true)])
		t.tip = "Seen here and while you play. Use it for anything the builder cannot do"
		t.builds = false
	for k in d.boulders.size():
		_make(out, "boulders/%d" % k, "Great boulder", "stone", d.boulders[k], 0, d.boulders, d.boulders[k], [num("Size", d.boulders[k], 2, 0.8, 7.0, 0.1)])
	for k in d.folk.size():
		var f: Dictionary = d.folk[k]
		var t := _make(out, "folk/%d" % k, _name("friend", f.get("who", "somebody")), "story", f.at, 0, d.folk, f, [pick("Who", f, "who", _options("friend"))] if f.has("who") else [])
		t.tip = "Only stands here. Companions, in the list above, come along and fight"
		t.builds = false
		if f.has("yaw"):
			t.turn = [f, "yaw"]
	for k in d.trail.size():
		var s: Array = d.trail[k]
		var wide := [num("How wide", s, 4, 1.5, 18.0)]
		if Vector2(s[0] - s[2], s[1] - s[3]).length() < 0.3:
			var c := _make(out, "trail/%d" % k, "Clearing", "land", s, 0, d.trail, s, wide)
			c.along = [[s, 2]]
			c.ring = s[4]
		else:
			for e in 2:
				var p := _make(out, "trail/%d/%d" % [k, e], "Path", "land", s, e * 2, d.trail, s, wide)
				p.small = true
				p.ring = s[4]
				for other: Array in d.trail: # paths that meet here stay together
					for f in [0, 2]:
						if other != s and Vector2(other[f] - s[e * 2], other[f + 1] - s[e * 2 + 1]).length() < 0.3:
							p.along.append([other, f])
	_rows(out, d, "hills", "Hill", "stone", 0, func(h): return [num("How wide", h, 2, 2.5, 16.0), num("How high", h, 3, 2.0, 10.0)], 2)
	_rows(out, d, "ponds", "Pond", "water", 0, func(p): return [num("How wide", p, 2, 2.5, 12.0), num("How deep", p, 3, 0.3, 1.2, 0.05)], 2)
	_rows(out, d, "burnt", "Scorched ground", "burnt", 0, func(b): return [num("How wide", b, 2, 4.0, 24.0)], 2)
	for k in d.trees.size():
		var t: Array = d.trees[k]
		_make(out, "trees/%d" % k, _name("tree", t[0]), "plant", t, 1, d.trees, t, [pick("Kind", t, 0, _options("tree")), num("How tall", t, 3, 3.0, 24.0)]).turn = [t, 4]
	for k in d.boughs.size():
		var b: Array = d.boughs[k]
		var t := _make(out, "boughs/%d" % k, _name("tree", b[0]) + " over a guard", "plant", b, 1, d.boughs, b, [pick("Kind", b, 0, _options("tree"))])
		t.along = [[b, 3]]
		t.tip = "A bough grows over this spot, to hang from"
	_rows(out, d, "palms", "Young palm", "plant", 0)
	_rows(out, d, "great", "Great palm", "plant", 0)
	for k in d.stones.size():
		_make(out, "stones/%d" % k, "Name stone", "story", d.stones[k].at, 0, d.stones, d.stones[k]).tip = "Angada kneels and chants here. Its face looks to the camera"
	for k in d.allies.size():
		if d.allies[k].has("at"): # the others come by themselves, when the story is ready for them
			var l: Dictionary = d.allies[k]
			var t := _make(out, "allies/%d" % k, _name("ally", l.who).get_slice(",", 0), "story", l.at, 0, d.allies, l, [pick("Who", l, "who", _options("ally"))])
			t.tip = "Waits here and comes along once Angada walks up"
			if l.has("yaw"):
				t.turn = [l, "yaw"]
			t.builds = false
	_rows(out, d, "hides", "Hiding ferns", "plant", 0, func(h): return [num("How wide", h, 2, 1.0, 3.0, 0.1)], 2)
	_rows(out, d, "burning", "Burning tree", "burnt", 0)
	for k in d.rocks.size():
		_make(out, "rocks/%d" % k, "Mossy rocks", "stone", d.rocks[k], 1, d.rocks, d.rocks[k], [num("Size", d.rocks[k], 3, 0.4, 5.0, 0.1)]).turn = [d.rocks[k], 4]
	for k in d.buildings.size():
		var b: Array = d.buildings[k]
		var t := _make(out, "buildings/%d" % k, _name("building", b[0]), "stone", b, 1, d.buildings, b, [pick("Kind", b, 0, _options("building")), num("Size", b, 4, 0.3, 3.0, 0.05)])
		t.turn = [b, 3]
	for k in d.ruins.size():
		_make(out, "ruins/%d" % k, "Ruined house", "stone", d.ruins[k].at, 0, d.ruins, d.ruins[k]).turn = [d.ruins[k], "turn"]
	for k in d.props.size():
		var b: Array = d.props[k]
		_make(out, "props/%d" % k, _name("prop", b[0]), "stone", b, 1, d.props, b, [pick("Kind", b, 0, _options("prop")), num("Size", b, 4, 0.4, 3.0, 0.1)]).turn = [b, 3]
	_rows(out, d, "stacks", "Rock in the sea", "stone", 0, func(b): return [num("How wide", b, 2, 1.0, 8.0, 0.5, " m"), num("How high above the water", b, 3, 0.5, 12.0, 0.5, " m")])
	_rows(out, d, "meadows", "Flower meadow", "plant", 0, func(b): return [num("How wide", b, 2, 3.0, 24.0)], 2)
	_rows(out, d, "courts", "Paved court", "stone", 0, func(b): return [num("Half its width", b, 2, 2.0, 30.0, 0.5, " m"), num("Half its length", b, 3, 2.0, 30.0, 0.5, " m")], 2)
	for k in d.garlands.size():
		if d.garlands[k] is Dictionary: # those of the game's own levels are only numbers
			var g: Dictionary = d.garlands[k]
			var t := _make(out, "garlands/%d" % k, "Garland", "plant", g.at, 0, d.garlands, g, [num("How high up", g, "up", 2.0, 14.0, 0.2, " m")])
			t.along = [[g.to, 0]]
			var e := _make(out, "garlands/%d/to" % k, "Its other end", "plant", g.to, 0, null, null)
			e.small = true
			e.owner = t.key
	for k in d.lookouts.size():
		var l: Dictionary = d.lookouts[k]
		_make(out, "lookouts/%d" % k, "Lookout", "story", l.at, 0, d.lookouts, l, [text("Name", l, "name"), text("What Angada sees", l, "says", true)]).tip = "The view opens wide when he stands here. Best on top of a hill"
	for k in d.tides.size():
		var w: Dictionary = d.tides[k]
		if w.has("at"):
			var t := _make(out, "tides/%d" % k, "The water rises or falls", "water", w.at, 0, d.tides, w, [_when(d, w, "It happens once"), num("How high the water stands then", w, "level", -10.0, 3.0, 0.1, " m"), num("Seconds until it is there", w, "secs", 1.0, 60.0, 1.0)])
			t.tip = "For the whole level. 0 is level with the paths. The place of this sign does not matter. If several hold, the last one counts"
			t.builds = false
	for k in d.hazards.size():
		var h: Dictionary = d.hazards[k]
		var t := _make(out, "hazards/%d" % k, _name("hazard", h.kind), "foe", h.area, 0, d.hazards, h, [_when(d, h, "It begins once"), num("How wide", h.area, 2, 3.0, 30.0, 0.5, " m"), num("Seconds between two", h, "every", 0.4, 8.0, 0.1), num("Damage", h, "dmg", 2.0, 60.0, 1.0)])
		t.ring = h.area[2]
		t.builds = false
		t.tip = "A ring on the ground warns of each one"
	_rows(out, d, "stakes", "War banner", "burnt", 0)
	_rows(out, d, "fallen", "Fallen vanara", "burnt", 0)
	for k in d.animals.size():
		var a: Dictionary = d.animals[k]
		_make(out, "animals/%d" % k, _name("animal", a.kind), "animal", a.at, 0, d.animals, a, [pick("Kind", a, "kind", _options("animal"))])
	for k in d.traps.size():
		_trap(out, d, k)
	for k in d.loose.size():
		var l: Array = d.loose[k]
		_make(out, "loose/%d" % k, _name("loose", l[0]), "stone", l, 1, d.loose, l, [pick("Kind", l, 0, _options("loose"))]).tip = "Angada can lift it and throw it"
	for k in d.lamps.size():
		var l: Dictionary = d.lamps[k]
		var t := _make(out, "lamps/%d" % k, l.name, "story", l.at, 0, d.lamps, l, [text("Name", l, "name"), tick("Great shrine", l, "great")])
		t.along = [[l.wake, 0]]
		t.tip = "He wakes here after a fall"
		var w := _make(out, "lamps/%d/wake" % k, "Where he wakes", "story", l.wake, 0, null, null)
		w.small = true
		w.owner = t.key
		w.builds = false
	for k in d.pieces.size():
		_piece(out, d, k)
	for k in d.views.size():
		_view(out, d, k)
	for k in d.camps.size():
		_camp(out, d, k)
	if not d.boss.is_empty():
		var t := _make(out, "boss", SliceBossPage.name_of(d.boss.file), "foe", d.boss.at, 0, null, d.boss)
		t.tip = "The fight begins when Angada comes near. \"Fight now\" goes straight to it"
		t.ring = d.boss.ring
	for k in d.tasks.size():
		_step(out, d, k)
	return out


## When something happens: from the beginning, or once a step, a camp or a puzzle piece is done.
static func _when(d: Dictionary, of: Dictionary, says: String) -> Dictionary:
	var all := [["At all times", ""]]
	for k in d.camps.size():
		all.append(["Camp %d is beaten" % (k + 1), "camp:" + d.camps[k].id])
	for s in d.tasks:
		if s is Dictionary:
			all.append([step_name(s) + " is done", "done:" + s.id])
	for k in d.pieces.size():
		if d.pieces[k].kind in SlicePieces.SIGNS:
			all.append(["%s %d is on" % [_piece_name(d.pieces[k]), k + 1], "piece:" + d.pieces[k].id])
	return choice(says, all, func(v): of.when = [v] if v != "" else [], func(): return of.when[0] if of.when else "")


## A plain list of [x, z, ...].
static func _rows(out: Array, d: Dictionary, name_: String, says: String, look: String, i: int, props := Callable(), ring := -1) -> void:
	for k in d[name_].size():
		var r: Array = d[name_][k]
		var t := _make(out, "%s/%d" % [name_, k], says, look, r, i, d[name_], r, props.call(r) if props.is_valid() else [])
		if ring >= 0:
			t.ring = r[ring]


## The points that belong to each kind of trap: [key, what it is].
const TRAP_POINTS := {"log": [["to", "Where the log stops"]], "darts": [["plate", "The stone he steps on"]], "fire": [["to", "Where the fire ends"]], "rocks": [["peg", "Where the rope is tied"]]}


static func _trap(out: Array, d: Dictionary, k: int) -> void:
	var r: Dictionary = d.traps[k]
	var key := "traps/%d" % k
	var props := []
	if r.has("open"):
		props = [tick("Open, so that all can see it", r, "open")]
	var t := _make(out, key, _name("trap", r.kind), "foe", r.from if r.kind == "log" else r.at, 0, d.traps, r, props)
	t.tip = "It catches whoever comes, rakshasas too"
	if r.has("turn"):
		t.turn = [r, "turn"]
	var points: Array = TRAP_POINTS.get(r.kind, []).filter(func(p): return r.get(p[0], [])).map(func(p): return [r[p[0]], p[1], p[0]])
	for e in r.get("wire", []).size():
		points.append([r.wire[e], "Trip line, end %d" % (e + 1), "wire%d" % e])
	for p in points:
		t.along.append([p[0], 0])
		var q := _make(out, "%s/%s" % [key, p[2]], p[1], "foe", p[0], 0, null, null)
		q.small = true
		q.owner = key


static func _guards(out: Array, list: Array, key: String, owner: String) -> void:
	for k in list.size():
		var g: Dictionary = list[k]
		var beat: Array = g.get("beat", [])
		var says := "Rakshasa"
		for f in FOES:
			if SlicePlan.rakshasa(f[0]) == SlicePlan.rakshasa(g.kind):
				says = f[1]
		var t := _make(out, "%s/%d" % [key, k], says, "foe", beat[0] if beat else g.at, 0, list, g, [pick("Kind", g, "kind", FOES)] + might(g) + [_sight(g)] + ([more("Add a point to his round", "beat"), more("Let him stand still", "stay")] if beat else [more("Let him walk a round", "beat")]))
		t.owner = owner
		t.builds = false
		t.tip = usual(g)
		if not beat:
			t.turn = [g, "looks"]
		for b in range(1, beat.size()):
			t.along.append([beat[b], 0])
			var q := _make(out, "%s/%d/beat/%d" % [key, k, b], "Where he walks", "foe", beat[b], 0, beat, beat[b])
			q.small = true
			q.owner = t.key
			q.builds = false


## How far a guard notices Angada: as his kind does until it is changed here.
static func _sight(g: Dictionary) -> Dictionary:
	var now := {"sees": sees(g)}
	var p := num("How far he notices you", now, "sees", 2.0, 40.0, 0.5, " m")
	p.then = func(): g.sees = now.sees
	return p


static func sees(g: Dictionary) -> float:
	return float(g.get("sees", SliceSenses.KINDS.get(SlicePlan.rakshasa(g.kind), {"far": 13.0}).far))


## The step that ends a level: be there.
static func finish(at: Array) -> Dictionary:
	return {"type": "reach", "id": "finish", "title": "The finish", "goal": "Reach the finish", "area": [at[0], at[1], 3.0], "entry": at, "main": true}


static func _places(list: Array, i := 0) -> Array:
	return list.map(func(p): return [p, i])


static func _guard_places(list: Array) -> Array:
	var out := []
	for g in list:
		if g.get("beat", []):
			out.append_array(_places(g.beat))
		if g.has("at"):
			out.append([g.at, 0])
	return out


static func _camp(out: Array, d: Dictionary, k: int) -> void:
	var c: Dictionary = d.camps[k]
	var t := _make(out, "camps/%d" % k, "Camp", "foe", c.at, 0, d.camps, c, [num("Scorched ground", c, "burnt", 0.0, 20.0), text("Told when it is beaten", c, "beaten"), more("Add a rakshasa", "guard"), more("Opens…", "opens")])
	t.along = _guard_places(c.guards) + _guard_places(c.returns) + (_guard_places(c.more.guards) if c.has("more") else [])
	t.ring = maxf(c.burnt, 3.0)
	t.tip = "Drag it to move the whole camp. How hard its rakshasas are is set here for all of them"
	t.props.append_array(together(c.guards.map(might)))
	_guards(out, c.guards, t.key + "/guards", t.key)


# ------------------------------------------------------------------ puzzle pieces and camera areas
const STAYS := [[0.0, "Only as long as it is done"], [5.0, "5 seconds more"], [10.0, "10 seconds more"], [25.0, "25 seconds more"], [60.0, "One minute more"], [-1.0, "For good"]]

static func _needs(of: Dictionary) -> Dictionary:
	return choice("What opens it", [["All that lead to it", "all"], ["One is enough", "one"]], func(v): of.needs = v, func(): return of.get("needs", "all"))


static func _piece_name(p: Dictionary) -> String:
	return _name("piece", p.kind + (":" + p.look if p.kind == "fire" else ""))


static func _new_piece(d: Dictionary, kind: String, look: String, at: Vector2) -> Dictionary:
	var p := {"kind": kind, "id": _free_id(d, "piece"), "at": _p(at), "yaw": 180.0}
	p.merge(SlicePieces.FIRST[kind].duplicate(true))
	if kind in SlicePieces.SIGNS:
		p.opens = []
	if kind in SlicePieces.OPENED:
		p.needs = "all"
	if kind in ["boat", "bed", "root"]:
		p.to = _p(at, 0, 20 if kind == "boat" else 9)
	if look != "":
		p.look = look
		p.lit = true
	return p


const PIECE_TIPS := {
	"lift": "A stone that rises with whoever stands on it, and sinks again when he is gone",
	"plate": "Angada, or his twin, stands on it. Use Opens to choose what it opens", "lever": "He pulls it with E. Use Opens to choose what it opens", "mirror": "Turn it with the ring: the arrow is where the light leaves it. He turns it with E",
	"bay": "Saagara empties it, and brings the sea back as a wave. Place it at the middle of the shore, the arrow pointing from the sea to the land", "beast": "Place it on the sea floor inside a bay. Its rings are broken while the sea is away, and the wave sets it free",
	"sunstone": "Surya's light wakes it, straight or over mirrors", "basin": "Varuna's rain fills it. Full, it runs over and fills or opens what it leads to", "bed": "Dry until it rains there, or until a basin leads to it. Then it is a stream to its other end", "root": "Dry until it rains there. Then it grows to its other end, and he can walk up it", "pillar": "Indra's lightning charges it. Through water one stroke reaches every pillar that stands in the same water", "mill": "Vayu's wind turns it",
	"gate": "It sinks into the ground when what leads to it is done", "door": "It sinks into the ground when what leads to it is done", "veil": "Surya's light shows that it is not there", "spring": "Surya's light clears it. If something leads to it, a stone lid lies on it until that is done",
	"smoke": "Vayu's wind blows it away", "block": "To climb and stand on. Raise it, and it hangs over the ground", "sign": "It points where the arrow does", "dark": "Night inside this ring, so that Surya's light is needed", "boat": "Put it on water. Vayu's wind drives it to its other end",
	"chest": "Without a link it opens at once. From a camp, use Opens: then it opens when the camp is beaten", "fire": "Agni's fire lights it when it is out. Burning, it can open something", "cave": "Its hill melts away when he walks in. It stands best on flat ground",
}

static func _piece(out: Array, d: Dictionary, k: int) -> void:
	var p: Dictionary = d.pieces[k]
	if not SlicePieces.FIRST.has(p.kind):
		return
	p.merge(SlicePieces.FIRST[p.kind].duplicate(true)) # an older file says nothing of what is new
	p.merge(SlicePieces.ALL.duplicate(true))
	var props := []
	if p.kind in SlicePieces.SIGNS:
		props.append(more("Opens…", "opens"))
	match p.kind:
		"mirror": props.append(pick("Each turn", p, "step", [[15.0, "15 degrees"], [30.0, "30 degrees"], [45.0, "45 degrees"], [90.0, "90 degrees"]]))
		"fire": props += [pick("Kind", p, "look", [["campfire", "Campfire"], ["torch", "Torch"], ["basket", "Fire basket"]]), tick("It burns from the beginning", p, "lit")]
		"veil", "gate", "door": props.append(num("How wide", p, "wide", 2.0, 14.0, 0.5, " m"))
		"smoke": props += [num("How wide, each way", p, "wide", 2.0, 14.0, 0.5, " m"), num("How deep, each way", p, "deep", 1.0, 14.0, 0.5, " m")]
		"block": props += [num("How wide", p, "wide", 0.5, 40.0, 0.5, " m"), num("How deep", p, "deep", 0.5, 40.0, 0.5, " m"), num("How high", p, "high", 0.2, 14.0, 0.1, " m"), num("Raised above the ground", p, "up", 0.0, 20.0, 0.1, " m"), tick("A roof: not drawn while he is under it", p, "roof")]
		"bay": props += [num("How far out", p, "far", 15.0, 60.0, 1.0, " m"), num("How wide", p, "wide", 15.0, 70.0, 1.0, " m"), num("How deep the sea sinks", p, "low", -9.0, -3.0, 0.1, " m"), num("How long it stays away", p, "secs", 8.0, 60.0, 1.0, " s")]
		"beast": props += [num("How large", p, "size", 0.6, 2.5, 0.1), num("Rings", p, "rings", 1, 6, 1), num("Blows for each ring", p, "blows", 1, 8, 1)]
		"dark": props.append(num("How wide", p, "wide", 3.0, 40.0, 0.5, " m"))
		"cave": props += [num("How wide", p, "wide", 8.0, 24.0, 0.5, " m"), num("How high", p, "high", 6.0, 16.0, 0.5, " m"), num("Width of its mouth", p, "door", 3.0, 9.0, 0.5, " m")]
		"basin": props += [num("Clouds it takes to fill", p, "pours", 1, 8, 1), tick("Rain alone is lost here", p, "thirsty")]
		"bed": props += [num("How wide", p, "wide", 1.0, 10.0, 0.5, " m"), num("How fast the water runs", p, "pace", 1.0, 12.0, 0.5, " m/s"), tick("Rain alone is lost here", p, "thirsty")]
		"root": props.append(num("How high its other end is", p, "high", 0.0, 14.0, 0.5, " m"))
		"sign": props.append(text("What it says", p, "says"))
		"chest":
			var book: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SliceBag.FILE)).goods if _goods.is_empty() else _goods
			_goods = book
			for g in book:
				if not p.holds.has(g):
					p.holds[g] = 0
				props.append(num(book[g].name, p.holds, g, 0, 12, 1))
	if p.kind in SlicePieces.OPENED:
		props.append(_needs(p))
	if p.has("stay"):
		var says: String = {"gate": "How long it stays open", "door": "How long it stays open", "smoke": "How long the smoke stays away", "veil": "How long the wall is gone"}.get(p.kind, "How long it stays on")
		props.append(pick(says, p, "stay", [[0.0, "Until he pulls it again"]] + STAYS.slice(1) if p.kind == "lever" else STAYS))
	var t := _make(out, "pieces/%d" % k, _piece_name(p), "piece", p.at, 0, d.pieces, p, props)
	t.tip = PIECE_TIPS[p.kind]
	if not p.kind in ["plate", "sunstone", "pillar", "spring", "dark", "boat", "fire", "basin", "bed", "root"]:
		t.turn = [p, "yaw"]
	if p.kind in ["dark", "smoke", "cave"]:
		t.ring = p.wide
	if p.kind in ["boat", "bed", "root"]:
		t.along = [[p.to, 0]]
		var q := _make(out, "pieces/%d/to" % k, "Where it sails to" if p.kind == "boat" else "Its other end", "piece", p.to, 0, null, null)
		q.small = true
		q.owner = t.key


static var _goods := {}


static func _view(out: Array, d: Dictionary, k: int) -> void:
	var v: Dictionary = d.views[k]
	v.merge(SliceViews.FIRST.duplicate(true))
	var looks := []
	for l in SliceViews.LOOKS:
		looks.append([SliceViews.LOOKS[l].says, l])
	var take := func(l: String) -> void:
		v.merge(SliceViews.LOOKS[l], true)
		v.erase("says")
		v.look = l
	var props := [more("Look through it", "peek"), choice("The picture", looks, take, func(): return v.look),
		num("How wide, each way", v.half, 0, 3.0, 40.0, 0.5, " m"), num("How deep, each way", v.half, 1, 1.0, 40.0, 0.5, " m"),
		num("How much it shows (0: all of it)", v, "shows", 0.0, 80.0, 1.0, " m"), num("How steep it looks down", v, "tilt", 0.0, 88.0, 1.0, " °"), num("How high it looks", v, "high", -5.0, 25.0, 0.5, " m"),
		tick("Angada keeps to one line (2D)", v, "line"), tick("It moves along with him", v, "follow"), tick("Cut away what stands before it", v, "cut"), num("Seconds until it is there", v, "secs", 0.0, 4.0, 0.1)]
	var t := _make(out, "views/%d" % k, "Camera: " + String(SliceViews.LOOKS[v.look].says), "view", v.at, 0, d.views, v, props)
	t.turn = [v, "yaw"]
	t.builds = false
	t.tip = "While he is inside, the player sees this picture. The arrow is where the camera looks. The keys follow the picture"


## Ties two things together, or takes the tie away: `a` opens `b`. Says why not, or "".
static func link(a: Thing, b: Thing) -> String:
	if not b.item is Dictionary or not b.item.has("id") or b.small or a.item == b.item:
		return "Click the thing it should open"
	var fits: bool = b.key.begins_with("pieces/") and b.item.kind in SlicePieces.OPENED or b.key.count("/") == 1 and (b.key.begins_with("camps/") or b.key.begins_with("tasks/") and b.item.type == "solve")
	if not fits:
		return "That cannot be opened. Gates, doors, fires, springs, chests, camps and puzzle steps can"
	if not a.item.has("opens"):
		a.item.opens = []
	if b.item.id in a.item.opens:
		a.item.opens.erase(b.item.id)
	else:
		a.item.opens.append(b.item.id)
	return ""


# ------------------------------------------------------------------ steps
## Every place a step names, so that all of it moves together.
static func places_of(s: Dictionary) -> Array:
	var out := []
	for k in ["area", "entry", "at", "drum", "ends", "from", "to"]:
		if s.get(k) is Array and s[k].size() >= 2 and not s[k][0] is Array:
			out.append([s[k], 0])
	for k in ["clear", "hides", "fires", "stakes", "marks", "path", "items", "rings", "hurt"]:
		out.append_array(_places(s.get(k, [])))
	if s.type == "carry":
		out.append_array(_places(s.to))
	for r in s.get("rounds", []).filter(func(q): return q is Dictionary): # some steps of their own count rounds differently
		out.append_array(_places(r.get("at", [])))
		out.append_array(_places(r.get("foes", []), 1))
	for k in ["trees", "rocks", "boughs", "plants"]:
		out.append_array(_places(s.get(k, []), 1))
	for b in s.get("boughs", []):
		out.append([b, 3])
	out.append_array(_guard_places(s.get("guards", [])))
	out.append_array(_guard_places(s.get("captives", [])))
	out.append_array(_places(s.get("ambush", []), 2))
	for w in s.get("reinforce", []):
		out.append_array(_places(w, 1))
	for w in s.get("waves", []):
		out.append_array(_places(w.guards if w is Dictionary else w, 1))
	return out


static func step_name(s: Dictionary) -> String:
	return s.title if s.title != "" else STEP_NAMES.get(s.type, "Step")


static func _gods() -> Array:
	return SliceGifts.book().keys().filter(func(g): return g != "about").map(func(g): return [g, SliceGifts.title(g)])


static func _called(list: Array, id: String) -> String:
	for q in list:
		if q[0] == id:
			return q[1]
	return id.replace("_", " ").capitalize()


static func _step(out: Array, d: Dictionary, k: int) -> void:
	var s: Dictionary = d.tasks[k]
	var before := [["", "Nothing: at any time"]]
	for c in d.camps.size():
		before.append([d.camps[c].id, "Camp %d is beaten" % (c + 1)])
	for o in d.tasks:
		if o != s:
			before.append([o.id, step_name(o)])
	var props := [text("Title", s, "title"), text("Told when he arrives", s, "intro", true), text("What the player reads", s, "goal"),
		tick("Must be done to finish the level", s, "main"), pick("Comes after", s, "after", before)]
	var end := [text("Title when it is done", s.done, "title"), text("Told when it is done", s.done, "lore", true)]
	var key := "tasks/%d" % k
	match s.type:
		"reach":
			props += [num("How near", s.area, 2, 1.5, 14.0), num("How high up", s, "up", 0.0, 12.0, 0.5, " m")]
		"fight":
			props += [more("Add a rakshasa", "guard")]
		"marks":
			props += [num("Seconds (0: no hurry)", s, "secs", 0.0, 180.0, 1.0), pick("What it is", s, "what", TOUCHED),
				pick("How", s, "by", [["", "Touch it"], ["blow", "Strike it"]] + _gods()), num("Blows for each", s, "blows", 1.0, 8.0, 1.0), num("Seconds of holding E (0: a touch)", s, "hold", 0.0, 5.0, 0.5), more("Add one more", "mark")]
		"chase":
			props += [pick("Who runs", s, "kind", FOES), num("Blows to bring him down", s, "blows", 1.0, 8.0, 1.0), num("How fast he is", s, "pace", 3.5, 5.4, 0.1), text("He shouts", s, "says"), more("Add a point to his way", "path"), more("Somebody bars the way", "ambush")]
		"escort":
			props += [text("Name", s, "name"), pick("Body", s, "look", [["runner", "Young vanara"], ["chapala", "Chapala"]]), text("Says at first", s, "asks", true), text("Says at the end", s, "thanks", true), num("Health", s, "hp", 40.0, 400.0, 10.0), more("Add a point to the way", "path"), more("Rakshasas wait at the last point", "ambush")]
		"defend":
			props += [text("Name of the thing", s, "name"), pick("What it is", s, "what", [["lamp", "A tall lamp"], ["stone", "A holy stone"], ["hut", "Something already there"]]), num("How much it can take", s, "hp", 80.0, 900.0, 20.0), num("Seconds between waves", s, "every", 8.0, 90.0, 1.0), more("Add a wave", "wave")]
		"solve":
			props += [_needs(s)]
		"talk":
			var who: Array = [["angada", "Angada"]]
			for w in SliceStory.read("people"):
				if w != "about" and w != "angada":
					who.append([w, SliceStory.read("people")[w].name])
			for i in s.lines.size():
				props += [pick("%d. Who speaks" % (i + 1), s.lines[i], 0, who), text("What is said", s.lines[i], 1, true)]
			props += [more("One more line", "say"), more("Take the last line away", "unsay")]
		"carry":
			props += [pick("What is carried", s, "what", LIFTED), pick("What becomes of it", s, "makes", [["", "It stays where it was laid"], ["steps", "Stones to climb on"], ["stack", "They lie one on the other"], ["pyre", "A pyre"], ["fire", "A great fire"], ["float", "It drifts away on the pond"], ["sea", "It swims away in the sea"]]),
				tick("One place after the other", s, "in_order"), num("How fast he walks with it", s, "pace", 0.4, 1.0, 0.05), num("Seconds until a flame dies (0: never)", s, "fades", 0.0, 90.0, 1.0), more("One more thing and its place", "load")]
		"alike":
			props += [pick("Who they look like", s, "look", [["runner", "Young vanara"], ["chapala", "Chapala"], ["hanuman", "Hanuman"], ["jambavan", "Jambavan"], ["chest", "Chests"]]), text("What E says", s, "verb"), text("Told when he is right", s, "right"), text("Told when he is wrong", s, "wrong")]
			for i in s.rounds.size():
				props += [pick("Round %d: how the false ones show" % (i + 1), s.rounds[i], "sign", [["shadow", "They throw no shadow"], ["smoke", "Smoke at their feet"], ["eyes", "They never look at him"], ["shy", "Only the right one looks away"]]), more("One more in round %d" % (i + 1), "figure:%d" % i)]
			props.append(more("One more round", "round"))
		"line":
			props += [num("How many must fall", s, "need", 4.0, 40.0, 1.0), num("How many at a time", s, "most", 1.0, 8.0, 1.0), num("How wide", s, "wide", 6.0, 24.0, 1.0, " m"), more("Add a rakshasa", "guard")]
		"stand":
			props += [num("How many tries he must withstand", s, "tries", 1.0, 12.0, 1.0), num("How quick they are", s, "quick", 0.5, 2.0, 0.1)]
			for i in s.who.size():
				props += [text("%d. Name" % (i + 1), s.who[i], 0), pick("Who he is", s.who[i], 1, [["runner", "Vanara"]] + FOES.filter(func(q): return SlicePlan.RAKSHASAS.has(q[0]))), text("What he says", s.who[i], 2)]
			props.append(more("One more who tries", "rival"))
		"remedy":
			props += [text("The healer's name", s, "name"), text("Says at first", s, "says", true), text("Says when it is ground", s, "learns", true), text("Says at the end", s, "thanks", true), more("One more wounded", "wounded")]
		"gift":
			props += [pick("Which god", s, "gives", _gods()), text("What Angada says", s, "says", true)]
		"span":
			for i in s.decks.size():
				props.append(num("Part %d that still stands" % (i + 1), s.decks, i, 3.0, 14.0, 0.5, " m"))
				if i < s.gaps.size():
					props.append(num("Gap %d (more than 7 needs Vayu)" % (i + 1), s.gaps, i, 3.0, 9.0, 0.2, " m"))
			props += [num("How high", s, "high", 1.5, 8.0, 0.2, " m"), num("How wide", s, "wide", 2.5, 7.0, 0.1, " m"), more("One more gap", "gap")]
		"surge":
			for i in s.arms.size():
				props += [num("Water %d: how far along the way" % (i + 1), s.arms[i], 0, 11.0, 80.0, 1.0, " m"), num("Water %d: half its width" % (i + 1), s.arms[i], 1, 2.0, 8.0, 0.5, " m")]
			props.append(more("One more arm of the sea", "arm"))
		"flight":
			props += [num("Seconds between arrows from below (0: none)", s, "bolts", 0.0, 12.0, 0.5), pick("Garuda", s, "guide", [["garuda", "Flies ahead"], ["", "Only his wings"]]), more("One more ring", "ring")]
		"sneak":
			props += [more("Add a guard", "guard"), more("Add a captive", "captive"), more("Add hiding ferns", "hide"), num("Seconds until a guard calls for help", s, "cry", 0.5, 6.0, 0.1)]
	end.append(more("Opens…", "opens"))
	var t := _make(out, key, step_name(s), "story", s.at if s.type in ["defend", "span", "surge"] else s.entry, 0, d.tasks, s, props + end)
	t.along = places_of(s).filter(func(p): return not (is_same(p[0], t.arr) and p[1] == t.i))
	t.ring = s.area[2]
	t.tip = "Drag it to move the whole step"
	var part := func(name_: String, says: String, arr: Array, i: int, list: Variant, look := "story", more_ := []) -> Thing:
		var q := _make(out, "%s/%s" % [key, name_], says, look, arr, i, list, arr, more_)
		q.small = true
		q.owner = key
		q.builds = false
		return q
	for i in s.get("marks", []).size():
		var m: Array = s.marks[i]
		part.call("marks/%d" % i, "%s %d" % [{"garland": "Garland", "mango": "Basket"}.get(s.what, _called(TOUCHED, s.what)), i + 1], m, 0, s.marks, "story", [num("How high up", m, 2, 0.0, 14.0, 0.5, " m")]).builds = true
	for i in s.get("path", []).size():
		part.call("path/%d" % i, "Point %d of the way" % (i + 1), s.path[i], 0, s.path)
	for name_ in STEP_POINTS:
		if s.get(name_) is Array and not s[name_].is_empty() and s[name_][0] is Array:
			for i in s[name_].size():
				var p: Array = s[name_][i]
				var more_ := []
				if name_ == "rings" or name_ == "to":
					more_.append(num("How high up", p, 2, 0.0 if name_ == "to" else 2.0, 30.0, 0.5, " m"))
				part.call("%s/%d" % [name_, i], "%s %d" % [STEP_POINTS[name_][0], i + 1], p, STEP_POINTS[name_][1], s[name_] if name_ != "plants" else null, STEP_POINTS[name_][2], more_).builds = true
	for r in s.get("rounds", []).size() if s.get("rounds", []).all(func(q): return q is Dictionary) else 0:
		for i in s.rounds[r].get("at", []).size():
			part.call("rounds/%d/%d" % [r, i], "Round %d" % (r + 1), s.rounds[r].at[i], 0, s.rounds[r].at if s.rounds[r].at.size() > 2 else null)
	if s.type == "line":
		part.call("from", "Where his side stands", s.from, 0, null)
		part.call("to", "Where theirs stands", s.to, 0, null, "foe")
	if s.type in ["span", "surge"]:
		t.turn = [s, "yaw"]
		t.along += [[s.entry, 0]] if not t.along.any(func(p): return is_same(p[0], s.entry)) else []
		t.tip = "The arrow is the way he goes. Drag it to move all of it"
	if s.type in ["chase", "escort"]:
		part.call("at", "Where he waits", s.at, 0, null).small = false
	for i in s.get("ambush", []).size():
		var a: Array = s.ambush[i]
		part.call("ambush/%d" % i, "Bars the way", a, 2, s.ambush, "foe", [pick("Kind", a, 1, FOES), num("From which point of the way", a, 0, 0.0, 30.0, 1.0)])
	for w in s.get("waves", []).size():
		var one: Array = s.waves[w].guards if s.waves[w] is Dictionary else s.waves[w]
		for i in one.size():
			var p := [pick("Kind", one[i], 0, FOES), {"type": "more", "says": "One more like this", "what": "again"}]
			part.call("waves/%d/%d" % [w, i], "Wave %d" % (w + 1), one[i], 1, one, "foe", p)
	_guards(out, s.guards, key + "/guards", key)
	for i in s.get("captives", []).size():
		var c: Dictionary = s.captives[i]
		var q: Thing = part.call("captives/%d" % i, str(c.get("name", "Captive")), c.at, 0, s.captives, "story", [text("Name", c, "name"), text("Says when freed", c, "says", true)])
		q.item = c
		q.turn = [c, "yaw"]
		q.builds = true
	for i in s.hides.size():
		var q: Thing = part.call("hides/%d" % i, "Hiding ferns", s.hides[i], 0, s.hides, "plant", [num("How wide", s.hides[i], 2, 1.0, 3.0, 0.1)])
		q.ring = s.hides[i][2]
		q.builds = true


# ------------------------------------------------------------------ new things
static func _free_id(d: Dictionary, stem: String) -> String:
	var have: Array = (d.camps + d.lamps + d.stones + d.tasks + d.pieces).map(func(x): return x.id)
	var n := 1
	while "%s%d" % [stem, n] in have:
		n += 1
	return "%s%d" % [stem, n]


static func _p(at: Vector2, x := 0.0, z := 0.0) -> Array:
	return [snappedf(at.x + x, 0.1), snappedf(at.y + z, 0.1)]


## Puts a new one at this place. `near` is what was chosen before. Returns its key.
static func add(d: Dictionary, tool: String, at: Vector2, near := "") -> String:
	var kind := tool.get_slice(":", 1) if ":" in tool else ""
	var here := _p(at)
	match tool.get_slice(":", 0):
		"clearing":
			d.trail.append(here + here + [8.0])
			return "trail/%d" % (d.trail.size() - 1)
		"hill": return _put(d, "hills", here + [7.0, 5.0])
		"pond": return _put(d, "ponds", here + [5.0, 0.6])
		"burnt": return _put(d, "burnt", here + [9.0])
		"tree": return _put(d, "trees", [kind] + here + [{"k_banyan": 12.0, "k_banyan_old": 13.0, "k_peepal": 10.5, "k_bamboo": 8.0, "k_banana": 3.2}.get(kind, 9.0), snappedf(randf() * TAU, 0.01)])
		"palm": return _put(d, "palms", here)
		"line":
			var s := {"do": kind, "wide": SliceLines.KINDS[kind].wide, "way": [here + [100.0]]}
			if kind == "river":
				s.deep = SliceLines.KINDS.river.deep
			for o in d.lines:
				if o.do == kind:
					s.wide = o.wide
					if kind == "river":
						s.deep = o.deep
			return _put(d, "lines", s) + "/0"
		"plants":
			return _put(d, "plants", {"mix": tool.get_slice(":", 1), "wide": SliceDesk.brush.wide, "thick": SliceDesk.brush.thick, "seed": randi() % 9000 + 1, "way": [_p(at)]})
		"shape": # as wide and as high as the last one of its kind
			var s := {"do": kind, "wide": SliceShape.KINDS[kind].wide, "high": SliceShape.KINDS[kind].high, "way": [here]}
			for o in d.shape:
				if o.do == kind:
					s.wide = o.wide
					s.high = o.high
			return _put(d, "shape", s)
		"jot": return _put(d, "jots", {"at": here, "says": ""})
		"boulder": return _put(d, "boulders", here + [3.0])
		"rock": return _put(d, "rocks", ["rock_moss_set_01"] + here + [1.5, 0.0])
		"friend":
			var card: Dictionary = SliceStory.read("people").get(kind, {})
			return _put(d, "folk", {"who": kind, "at": here, "yaw": 180.0, "look": card.get("look", "runner")})
		"finish":
			for k in d.tasks.size():
				if d.tasks[k].id == "finish":
					d.tasks.remove_at(k)
					break
			var end := SliceTask.open(finish(here))
			d.tasks.append(end.d)
			end.free()
			return "tasks/%d" % (d.tasks.size() - 1)
		"great": return _put(d, "great", here)
		"hide": return _put(d, "hides", here + [1.7])
		"burning": return _put(d, "burning", here)
		"building": return _put(d, "buildings", [kind] + here + [0.0, 0.9])
		"prop": return _put(d, "props", [kind] + here + [0.0, 1.0])
		"stack": return _put(d, "stacks", here + [2.5, 3.0])
		"meadow": return _put(d, "meadows", here + [8.0])
		"court": return _put(d, "courts", here + [8.0, 8.0])
		"garland": return _put(d, "garlands", {"at": here, "to": _p(at, 7, 0), "up": 4.2})
		"lookout": return _put(d, "lookouts", {"id": "view%d" % (randi() % 90000), "name": "The lookout", "at": here, "says": "", "shows": []})
		"tide": return _put(d, "tides", {"at": here, "when": [], "level": -1.0, "secs": 12.0})
		"hazard": return _put(d, "hazards", {"kind": kind, "when": [], "area": here + [8.0], "every": 2.0, "dmg": 12})
		"stake": return _put(d, "stakes", here)
		"fallen": return _put(d, "fallen", here)
		"animal":
			var a := {"kind": kind, "at": here}
			if kind in ["kite", "myna"]:
				a.up = -1
			return _put(d, "animals", a)
		"loose": return _put(d, "loose", [kind] + here)
		"ally": return _put(d, "allies", {"who": kind, "at": here, "yaw": 180.0})
		"trap":
			var r := {"kind": kind, "at": here}
			match kind:
				"log":
					r = {"kind": kind, "from": here, "to": _p(at, 0, -12), "wire": [_p(at, -3, -7), _p(at, 3, -7)]}
				"darts":
					r.plate = _p(at, 0, -4)
				"fire":
					r.to = _p(at, 6, 0)
				"rocks":
					r.peg = _p(at, -3.5, -3)
					r.turn = 0.0
				"pit":
					r.open = false
				"snare":
					r.turn = 0.0
			return _put(d, "traps", r)
		"piece": return _put(d, "pieces", _new_piece(d, kind, tool.get_slice(":", 2) if tool.count(":") > 1 else "", at))
		"view":
			var v := SliceViews.FIRST.duplicate(true)
			v.merge(SliceViews.LOOKS[kind], true)
			v.erase("says")
			v.merge({"look": kind, "at": here}, true)
			if kind == "above":
				v.half = [12.0, 7.0]
			elif kind == "behind":
				v.half = [8.0, 12.0]
			return _put(d, "views", v)
		"start":
			d.start = here
			return "start"
		"lamp":
			return _put(d, "lamps", {"id": _free_id(d, "lamp"), "name": "A lamp shrine", "at": here, "wake": _p(at, -1.8, -0.4), "great": false})
		"stone": return _put(d, "stones", {"id": _free_id(d, "stone"), "at": here})
		"boss":
			d.boss = SlicePlan.filled({"at": here, "goal": "Win the fight"}, SlicePlan.BOSS)
			return "boss"
		"camp":
			_put(d, "camps", SlicePlan.filled({"id": _free_id(d, "camp"), "at": here, "guards": [{"kind": "warrior", "at": _p(at, -2, 1)}, {"kind": "warrior", "at": _p(at, 2.5, 0)}, {"kind": "scout", "at": _p(at, 0, 3.5)}]}, SlicePlan.CAMP))
			return "camps/%d" % (d.camps.size() - 1)
		"foe":
			# he joins the step that is being worked on, else the nearest camp, else a camp of his own
			var home := near.get_slice("/", 0) + "/" + near.get_slice("/", 1)
			var list: Array
			if near.begins_with("tasks/") and d.tasks[int(near.get_slice("/", 1))].type in ["sneak", "fight"]:
				list = d.tasks[int(near.get_slice("/", 1))].guards
			else:
				var best := -1
				for k in d.camps.size():
					var c: Dictionary = d.camps[k]
					var far := Vector2(c.at[0], c.at[1]).distance_to(at)
					if far < 24.0 and (best < 0 or far < Vector2(d.camps[best].at[0], d.camps[best].at[1]).distance_to(at)):
						best = k
				if best < 0:
					d.camps.append(SlicePlan.filled({"id": _free_id(d, "camp"), "at": here, "burnt": 9.0}, SlicePlan.CAMP))
					best = d.camps.size() - 1
				list = d.camps[best].guards
				home = "camps/%d" % best
			list.append({"kind": kind, "at": here})
			return "%s/guards/%d" % [home, list.size() - 1]
		"step":
			return _new_step(d, kind, at)
	return ""


static func _put(d: Dictionary, name_: String, what: Variant) -> String:
	d[name_].append(what)
	return "%s/%d" % [name_, d[name_].size() - 1]


## A step that works as it is, with everything it needs round it.
static func _new_step(d: Dictionary, kind: String, at: Vector2) -> String:
	var s := {"type": kind, "id": _free_id(d, "step"), "area": _p(at) + [10.0], "entry": _p(at), "main": true}
	for o in d.tasks: # one after the other, as they were made
		if o.main and o.id != "finish":
			s.after = o.id
	match kind:
		"reach":
			s.merge({"title": "The way there", "goal": "Find the way there", "area": _p(at) + [4.0]}, true)
		"solve":
			s.merge({"title": "The riddle", "goal": "Find out how it works"}, true)
		"fight":
			s.merge({"title": "Clear the place", "goal": "Drive the rakshasas out", "guards": [{"kind": "warrior", "at": _p(at, -3, 2)}, {"kind": "warrior", "at": _p(at, 3, 2)}, {"kind": "scout", "at": _p(at, 0, 5)}]}, true)
		"gather":
			s.merge({"type": "marks", "what": "mango", "title": "Gather the fruit", "goal": "Gather the mango baskets", "entry": _p(at), "marks": [_p(at, -6, 2), _p(at, 5, 5), _p(at, 1, 9), _p(at, 7, -3)]}, true)
		"run":
			s.merge({"type": "marks", "what": "garland", "secs": 20.0, "main": false, "after": "", "title": "The garland run", "goal": "Run through the garlands", "marks": [_p(at, 0, 9), _p(at, 7, 15), _p(at, 14, 9), _p(at, 9, -2)]}, true)
		"chase":
			s.merge({"title": "After him!", "goal": "Catch the runner", "at": _p(at, 0, 6), "says": "You will never catch me!", "path": [_p(at, 0, 16), _p(at, 12, 20), _p(at, 18, 8), _p(at, 10, -6), _p(at, -6, -8), _p(at, -14, 4), _p(at, -8, 18)]}, true)
		"escort":
			s.merge({"title": "The long way home", "goal": "Bring them home safely", "name": "Vanara", "at": _p(at), "asks": "Will you walk with me? I heard them in the trees.", "thanks": "Safe. I will not forget it.", "path": [_p(at, 0, 9), _p(at, 5, 18), _p(at, 5, 27)], "waves": [{"at": 1, "guards": [["warrior"] + _p(at, 12, 20), ["scout"] + _p(at, -7, 20)]}]}, true)
		"defend":
			s.merge({"title": "Hold the light", "goal": "Defend the lamp", "at": _p(at), "entry": _p(at, 0, -4), "waves": [[["warrior"] + _p(at, -11, 5), ["scout"] + _p(at, 11, 5)], [["warrior"] + _p(at, 11, 3), ["archer"] + _p(at, -10, 8), ["warrior"] + _p(at, 0, 13)]]}, true)
		"sneak":
			s.merge({"title": "Quietly now", "goal": "Free the captives", "entry": _p(at, 0, -12), "area": _p(at) + [11.0], "clear": [_p(at) + [6.0]], "captives": [{"at": _p(at, 0, 2), "yaw": 180, "name": "Vanara", "says": "You came! I knew somebody would."}],
				"guards": [{"kind": "warrior", "beat": [_p(at, -5, -3), _p(at, 5, -3)]}, {"kind": "scout", "beat": [_p(at, 6, 4), _p(at, -5, 6)]}], "hides": [_p(at, -7, -5) + [1.7], _p(at, 7, -5) + [1.7], _p(at, -7, 5) + [1.7], _p(at, 4, 8) + [1.7]]}, true)
		"talk":
			s.merge({"title": "A word", "goal": "Listen", "area": _p(at) + [3.0], "lines": [["soldier", "Prince, the road ahead is watched."], ["angada", "Then we go round it."]]}, true)
		"carry":
			s.merge({"title": "Bring them together", "goal": "Bring them together", "what": "sack", "area": _p(at) + [12.0], "items": [_p(at, -8, 3), _p(at, 8, 4), _p(at, 0, 10)], "to": [_p(at, -1.5, 0) + [0.0], _p(at, 0, 1.5) + [0.0], _p(at, 1.5, 0) + [0.0]]}, true)
		"strike":
			s.merge({"type": "marks", "what": "post", "by": "blow", "blows": 2, "title": "Break them", "goal": "Break the posts", "marks": [_p(at, -5, 4), _p(at, 5, 4), _p(at, 0, 9)]}, true)
		"alike":
			s.merge({"title": "The true face", "goal": "Find the real one", "rounds": [{"at": [_p(at, -3, 4), _p(at, 0, 5), _p(at, 3, 4)], "sign": "shadow", "foes": [["scout"] + _p(at, 0, 12)]}]}, true)
		"line":
			s.merge({"title": "The line", "goal": "Push the enemy line back", "area": _p(at) + [14.0], "from": _p(at, 0, -4), "to": _p(at, 0, 30)}, true)
		"stand":
			s.merge({"title": "Hold your ground", "goal": "Stand firm", "tries": 4, "area": _p(at) + [3.0], "clear": [_p(at) + [8.0]], "who": [["Rakshasa", "warrior", "Out of the way!"], ["Rakshasa", "brute", "I will lift you like a leaf."]]}, true)
		"remedy":
			s.merge({"title": "The healer", "goal": "Help the healer", "area": _p(at, 0, 2) + [5.0], "makes": "salve", "hurt": [_p(at, -4, 3) + [90.0], _p(at, 4, 3) + [270.0]], "plants": [["k_neem"] + _p(at, -12, 8) + [8.0], ["k_banana"] + _p(at, 11, 8) + [3.0]],
				"says": "Bring me neem and a banana leaf, quickly.", "learns": "Neem to clean the wound, the leaf to keep it cool.", "thanks": "They will walk again."}, true)
		"gift":
			s.merge({"title": "The place of prayer", "goal": "Pray", "gives": d.gift if d.get("gift", "") else "vayu", "area": _p(at, 0, 2) + [4.0]}, true)
		"span":
			s.merge({"title": "The broken bridge", "goal": "Cross the broken bridge", "at": _p(at), "yaw": 0.0, "decks": [5.0, 5.0], "gaps": [7.6]}, true)
		"surge":
			s.merge({"title": "Where the sea stands", "goal": "Go through the sea", "at": _p(at), "yaw": 0.0, "arms": [[12.0, 4.0]], "digs": true}, true)
		"flight":
			s.merge({"title": "On Garuda's wings", "goal": "Fly through the rings", "guide": "garuda", "area": _p(at) + [4.0], "clear": [_p(at) + [6.0]], "rings": [_p(at, 0, 12) + [8.0], _p(at, 8, 24) + [11.0], _p(at, 18, 30) + [12.0], _p(at, 26, 22) + [9.0]]}, true)
	for m in s.get("marks", []):
		m.append(0.0) # on the ground
	var made := SliceTask.open(s)
	d.tasks.append(made.d)
	for o in d.tasks: # the finish stays the last
		if o.id == "finish" and made.d.main:
			o.after = made.d.id
	made.free()
	return "tasks/%d" % (d.tasks.size() - 1)


## The buttons in the list of what can be changed. Returns the key of the new part.
static func add_to(d: Dictionary, t: Thing, what: String) -> String:
	var s: Dictionary = t.item if t.item is Dictionary else {}
	var at := t.at()
	if what.begins_with("figure:"):
		var r := int(what.get_slice(":", 1))
		s.rounds[r].at.append(_p(Vector2(s.rounds[r].at.back()[0], s.rounds[r].at.back()[1]), 2.6))
		return "%s/rounds/%d/%d" % [t.key, r, s.rounds[r].at.size() - 1]
	match what:
		"point":
			var k := int(t.key.get_slice("/", 1))
			var way: Array = d.lines[k].way
			var i := int(t.key.get_slice("/", 2))
			var to := Vector2(way[i + 1][0], way[i + 1][1]) if i + 1 < way.size() else t.at() * 2.0 - Vector2(way[i - 1][0], way[i - 1][1]) if i > 0 else t.at() + Vector2(0, 12)
			way.insert(i + 1, _p((t.at() + to) * 0.5) + [t.arr[2]])
			return "lines/%d/%d" % [k, i + 1]
		"no_line":
			d.lines.remove_at(int(t.key.get_slice("/", 1)))
			return ""
		"again":
			s.seed = randi() % 9000 + 1
			return t.key
		"guard":
			var a := at + Vector2.from_angle(s.guards.size() * 2.4) * 4.0
			s.guards.append({"kind": "warrior", "at": _p(a)})
			return "%s/guards/%d" % [t.key, s.guards.size() - 1]
		"stay":
			s.at = s.beat[0]
			s.beat = []
			return t.key
		"beat":
			if not s.get("beat", []):
				s.beat = [s.at.duplicate()]
			var last: Array = s.beat.back()
			s.beat.append(_p(Vector2(last[0], last[1]), 3.0, 1.0))
			return "%s/beat/%d" % [t.key, s.beat.size() - 1]
		"mark", "path":
			var list: Array = s.marks if what == "mark" else s.path
			var last: Vector2 = Vector2(list.back()[0], list.back()[1]) if list else at
			var before: Vector2 = Vector2(list[-2][0], list[-2][1]) if list.size() > 1 else last - Vector2(0, 6)
			list.append(_p(last + ((last - before).normalized() * 6.0 if last != before else Vector2(0, 6))))
			if what == "mark":
				list.back().append(0.0)
			return "%s/%s/%d" % [t.key, "marks" if what == "mark" else "path", list.size() - 1]
		"ambush":
			var last: Array = s.path.back() if s.path else s.at
			var p := _p(Vector2(last[0], last[1]), 6.0, 3.0)
			if s.type == "chase":
				s.ambush.append([maxi(s.path.size() - 2, 0), "warrior"] + p)
				return "%s/ambush/%d" % [t.key, s.ambush.size() - 1]
			s.waves.append({"at": maxi(s.path.size() - 1, 0), "guards": [["warrior"] + p, ["scout"] + _p(Vector2(last[0], last[1]), -6.0, 3.0)]})
			return "%s/waves/%d/0" % [t.key, s.waves.size() - 1]
		"wave":
			var line := []
			for i in 2 + s.waves.size():
				line.append([["warrior", "scout", "archer"][i % 3]] + _p(at + Vector2.from_angle(s.waves.size() + i * 2.1) * 11.0))
			s.waves.append(line)
			return "%s/waves/%d/0" % [t.key, s.waves.size() - 1]
		"again":
			t.list.append([t.arr[0]] + _p(at, 2.0, 1.0))
			return t.key.get_base_dir() + "/%d" % (t.list.size() - 1)
		"say":
			s.lines.append(["angada", "..."])
		"unsay":
			if s.lines.size() > 1:
				s.lines.pop_back()
		"load":
			s.items.append(_p(at, -6.0 + s.items.size() * 2.0, 7.0))
			s.to.append(_p(at, s.to.size() * 1.5 - 3.0, -1.5) + [0.0])
			return "%s/items/%d" % [t.key, s.items.size() - 1]
		"round":
			s.rounds.append({"at": [_p(at, -3, 8), _p(at, 0, 9), _p(at, 3, 8)], "sign": "smoke", "foes": [["scout"] + _p(at, 0, 15)]})
			return "%s/rounds/%d/0" % [t.key, s.rounds.size() - 1]
		"rival":
			s.who.append(["Rakshasa", "warrior", ""])
		"wounded":
			s.hurt.append(_p(at, s.hurt.size() * 2.0 - 4.0, 6.0) + [0.0])
			return "%s/hurt/%d" % [t.key, s.hurt.size() - 1]
		"gap":
			s.gaps.append(7.6)
			s.decks.append(5.0)
		"arm":
			s.arms.append([s.arms.back()[0] + s.arms.back()[1] + 14.0, 4.0])
		"ring":
			var a: Array = s.rings.back()
			var b: Array = s.rings[-2] if s.rings.size() > 1 else [a[0], a[1] - 12.0]
			var on := (Vector2(a[0], a[1]) - Vector2(b[0], b[1])).normalized() * 12.0
			s.rings.append(_p(Vector2(a[0], a[1]) + on) + [a[2]])
			return "%s/rings/%d" % [t.key, s.rings.size() - 1]
		"captive":
			s.captives.append({"at": _p(at, s.captives.size() * 3.0 - 3.0, 14.0), "yaw": 180, "name": "Vanara", "says": "Thank you!"})
			return "%s/captives/%d" % [t.key, s.captives.size() - 1]
		"hide":
			s.hides.append(_p(at, 4.0, 4.0) + [1.7])
			return "%s/hides/%d" % [t.key, s.hides.size() - 1]
	return t.key


## Takes it out. Returns false when it must stay.
static func remove(d: Dictionary, t: Thing) -> bool:
	if t.key == "boss":
		d.boss = {}
		d.sky.changes = d.sky.changes.filter(func(c): return c.get("after", "") != "boss" and c.get("at", "") != "boss")
		return true
	if t.list == null:
		return false
	for k in t.list.size():
		if is_same(t.list[k], t.item):
			t.list.remove_at(k)
			if t.key.begins_with("lines/") and t.list.size() < 2: # one point is no line
				for i in d.lines.size():
					if is_same(d.lines[i].way, t.list):
						d.lines.remove_at(i)
						break
			if t.item is Dictionary and t.item.has("id"): # nobody waits for it any more
				for s in d.tasks + d.camps + d.pieces:
					if s.has("opens"):
						s.opens.erase(t.item.id)
				for s in d.tasks:
					if s.after == t.item.id:
						s.after = t.item.get("after", "")
				d.sky.changes = d.sky.changes.filter(func(c): return c.get("after", "") != t.item.id and c.get("at", "") != t.item.id)
			if "/beat/" in t.key and t.list.size() == 1:
				for x in things(d):
					if x.key == t.owner:
						x.item.at = t.list[0]
						x.item.erase("beat")
						break
			return true
	return false


## Another one like it, a little to the side.
static func twice(d: Dictionary, t: Thing) -> String:
	if t.list == null or t.item == null:
		return ""
	if t.key.begins_with("lines/"):
		return add_to(d, t, "point")
	t.list.append(t.item.duplicate(true))
	var key := t.key.get_base_dir() + "/%d" % (t.list.size() - 1)
	if t.key.begins_with("trail/"):
		key = "trail/%d" % (t.list.size() - 1) + ("/" + t.key.get_slice("/", 2) if t.key.get_slice_count("/") > 2 else "")
	if t.item is Dictionary and t.item.has("id"):
		t.list.back().id = _free_id(d, {"camps": "camp", "lamps": "lamp", "stones": "stone", "pieces": "piece"}.get(t.key.get_slice("/", 0), "step"))
	for x in things(d):
		if x.key == key:
			if t.key.begins_with("trail/"):
				x.along = [[x.arr, 2 - x.i]] if x.i in [0, 2] else []
			x.move(x.at() + Vector2(2.0, 2.0))
	return key
