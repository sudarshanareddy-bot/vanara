class_name SlicePlan
extends RefCounted
## One level, read from its file: slice/levels/<id>.json for the levels of the
## game, user://levels/<id>.json for those made in the editor. This is the only
## place that knows how the file is written; everybody else asks for `plan.x`.
## Whatever a file leaves out gets the value in FIRST, so a level can start as
## a few lines. How to write one: docs/MAKING-LEVELS.md.

const DIR := "res://slice/levels/"
const FORMAT := 1

## Every part of a file and what it is when it is left out.
const FIRST := {
	"format": 1, "id": "", "name": "A new level", "kicker": "", "intro": "", "chapter": -1, "number": 0, "source": "", "goal": "Find the way",
	"seed": 1, "land": {"middle": [0, 40], "half": [46, 60]}, "start": [0, 0],
	"trail": [], "hills": [], "rises": [], "mounts": [], "climbs": [], "slick": [], "limits": [], "keeps": [], "extras": [], "grown": {}, "stone_heights": [], "stacks": [], "channels": [], "ponds": [], "burnt": [], "meadows": [], "groves": [],
	"trees": [], "boughs": [], "hides": [], "rocks": [], "burning": [], "palms": [], "great": [],
	"buildings": [], "ruins": [], "fallen": [], "stakes": [],
	"lamps": [], "stones": [], "allies": [], "camps": [], "tasks": [], "boss": {}, "ending": {}, "animals": [], "story": "", "places": [],
	"country": {}, "town": false, "at_rest": false, "boulders": [], "lookouts": [],
	"tides": [], "props": [], "silt": false, "hazards": [], "folk": [], "looms": {}, "rout": {}, "haulers": {}, "garlands": [], "courts": [], "playground": false, "open_sky": [], "player": "angada", "pieces": [], "views": [], "windows": "", "realm": "jungle", "gift": "", "powers": [], "film": "", "epilogue": {}, "passage": {}, "duel": [],
	"traps": [], "loose": [], "journey": [], "shape": [], "jots": [], "plants": [], "lines": [], "might": {}, "notebook": {}, "sky": {"time": "day", "weather": "clear", "changes": [], "own": {}},
}
const GROVES := [{"trees": [["k_mango", 0.3], ["k_banyan", 0.2], ["k_peepal", 0.2], ["island_tree", 0.3]]}]
const CAMP := {"id": "", "at": [0, 0], "burnt": 12.0, "guards": [], "yields": 2, "returns": [], "beaten": "Camp broken"}
const BOSS := {"file": "vikata", "leafy": false, "at": [0, 0], "burnt": 17.0, "ring": 14.6, "wake": 12.0, "lamp": "", "goal": "Win the fight",
	"calls": "He calls his warband", "calls_none": "He calls, and nobody comes", "returns": []}

## Rakshasas by the names people use, and what the code calls them.
const RAKSHASAS := {"warrior": "grunt", "scout": "scout", "archer": "archer", "brute": "bruiser", "sorcerer": "spy", "ghoul": "ghoul", "sparrer": "sparrer", "shield": "shield", "captain": "captain", "stalker": "stalker"}

static var dir := "user://levels/" ## where the editor keeps levels

var d := {} ## the file as it is written
var own := false ## his own version stands in the place of the game's
var mine := false ## made in the editor
var id := ""
var title := ""
var middle := Vector2.ZERO
var half := Vector2.ZERO
var start := Vector3.ZERO
var roads: Array = [] ## the roads drawn along points (lines.gd)
var paving: Array = [] ## those of them that are laid with stone
var trail: Array = [] ## [from, to, radius]: it shapes the land and the planting; nobody is held to it
var ponds: Array = [] ## Vector4: x, z, how wide, how deep
var burnt: Array = [] ## Vector3: x, z, radius of the ground rakshasas have scorched
var camps := {} ## id -> camp
var boss := {} ## empty when nobody waits at the end
var boss_at := Vector3.ZERO
var ring := 0.0
var groves: Array = [] ## {below, trees: [[kind, chance summed up]]}
var extras: Array = [] ## the mechanics only this level has (extra.gd), once level.gd has made them
var realm := {} ## what kind of land it is (realm.gd)
var trouble := "" ## why it could not be read, in plain words


# ------------------------------------------------------------------ files
static func path_of(name_: String) -> String:
	var own := dir + name_ + ".json"
	return own if name_.begins_with("my_") else DIR + name_ + ".json"


static func exists(name_: String) -> bool:
	return name_ != "" and (FileAccess.file_exists(path_of(name_)) or ResourceLoader.exists(path_of(name_)))


## A level by its name; always a usable one, with `trouble` set when the file was not.
## `first`: the game's own, even if he has put a version of his own in its place (own_levels.gd).
static func open(name_: String, first := false) -> SlicePlan:
	var p := SlicePlan.new()
	var got: Variant = null
	var path := path_of(name_)
	if FileAccess.file_exists(path):
		var j := JSON.new()
		if j.parse(FileAccess.get_file_as_string(path)) == OK:
			got = j.data
		else:
			p.trouble = "Line %d of %s cannot be read: %s" % [j.get_error_line() + 1, path.get_file(), j.get_error_message()]
	elif ResourceLoader.exists(path):
		got = (load(path) as JSON).data
	else:
		p.trouble = "There is no level called %s" % name_
	p.mine = name_.begins_with("my_")
	if not first and not p.mine and got is Dictionary:
		var own_ := SliceOwnLevels.of(name_, got)
		if not own_.is_empty():
			got = own_
			p.own = true
	p.take(got if got is Dictionary else {})
	p.id = name_
	SliceChapters.mark(p.d, name_)
	p.title = p.d.name
	return p


## All levels: the game's own first, then those made in the editor.
static func list() -> Array[String]:
	var out: Array[String] = []
	for where in [DIR, dir]:
		var names := {}
		if DirAccess.dir_exists_absolute(where):
			for f in DirAccess.get_files_at(where):
				if f.trim_suffix(".remap").trim_suffix(".import").ends_with(".json"):
					names[f.get_slice(".", 0)] = true
		var some := names.keys()
		some.sort()
		some.erase("prologue")
		if where == DIR:
			some.push_front("prologue")
		out.append_array(some)
	return out


# ------------------------------------------------------------------ reading
static func rakshasa(word: String) -> String:
	return RAKSHASAS.get(word, word)


static func v3(a: Variant) -> Vector3:
	return Vector3(a[0], 0, a[1])


## Fills in what is missing, without touching what is there.
static func filled(from: Dictionary, first: Dictionary) -> Dictionary:
	var out := from.duplicate(true)
	for k in first:
		if not out.has(k):
			out[k] = first[k].duplicate(true) if first[k] is Array or first[k] is Dictionary else first[k]
	return out


## The level of the game this one was made from, or itself: what belongs to a level by its name is asked for with this.
func root() -> String:
	var from: String = d.get("from", "")
	return from if from != "" else id


func take(from: Dictionary) -> void:
	d = filled(from, FIRST)
	d.sky = filled(d.sky, FIRST.sky)
	realm = SliceRealm.of(d.realm)
	realm.merge(d.get("land_look", {}), true) # this level's own wishes, in the words of realms.json
	id = d.id
	title = d.name
	middle = Vector2(d.land.middle[0], d.land.middle[1])
	half = Vector2(d.land.half[0], d.land.half[1])
	start = v3(d.start)
	trail = d.trail.map(func(s): return [Vector2(s[0], s[1]), Vector2(s[2], s[3]), float(s[4])])
	roads = SliceLines.fields(d.lines, ["path", "stone"])
	paving = SliceLines.fields(d.lines, ["stone"])
	if trail.is_empty(): # somewhere to stand
		trail = [[Vector2(start.x, start.z), Vector2(start.x, start.z), 5.0]]
	ponds = d.ponds.map(func(p): return Vector4(p[0], p[1], p[2], p[3]))
	camps.clear()
	burnt.clear()
	for c in d.camps:
		var one := filled(c, CAMP)
		camps[one.id] = one
		if one.burnt > 0:
			burnt.append(Vector3(one.at[0], one.at[1], one.burnt))
	boss = {}
	ring = 0.0
	if not d.boss.is_empty():
		boss = filled(d.boss, BOSS)
		boss_at = v3(boss.at)
		ring = boss.ring
		if boss.burnt > 0:
			burnt.append(Vector3(boss.at[0], boss.at[1], boss.burnt))
	for b in d.burnt:
		burnt.append(Vector3(b[0], b[1], b[2]))
	groves = []
	for g in d.groves if not d.groves.is_empty() else realm.groves if not realm.groves.is_empty() else GROVES:
		var all: float = g.trees.reduce(func(sum, t): return sum + t[1], 0.0)
		var up := 0.0
		var summed := []
		for t in g.trees:
			up += t[1]
			summed.append([t[0], up / all])
		groves.append({"below": g.get("below", INF), "trees": summed})


## The numbers of this level's boss: those of his file, and over them what was changed for this level.
func boss_book() -> Dictionary:
	var book := SliceBoss.read(boss.file)
	return book if boss.get("own", {}).is_empty() else book.duplicate(true).merged(boss.own, true)


## Has nobody dug below the water? Then nothing needs to ask whether a place is drowned.
func dry() -> bool:
	return d.channels.is_empty() and d.shape.is_empty() and not d.lines.any(func(s): return s.do == "river") and not d.has("land_look")


## Nobody to fight or to hide from in the whole level: a funeral, a coronation, a homecoming.
func peace() -> bool:
	if not d.camps.is_empty() or not d.boss.is_empty():
		return false
	return not d.tasks.any(func(t: Dictionary) -> bool:
		return ["waves", "wave", "foes", "enemies", "guards"].any(func(k: String) -> bool: return t.has(k)))


## The last page: {page, kicker, says}, or what can be said without them.
func farewell() -> Dictionary:
	return filled(d.ending, {"page": d.ending.get("title", title), "kicker": title, "says": d.ending.get("text", "")})


## The chances of the trees that grow this far along the way.
func grove(z: float) -> Array:
	for g in groves:
		if z < g.below:
			return g.trees
	return groves.back().trees


func lamp(name_: String) -> Dictionary:
	for l in d.lamps:
		if l.id == name_:
			return l
	return {}


## Where somebody can begin: always the start, then what the file offers.
func places() -> Array:
	return d.places if not d.places.is_empty() else [{"id": "start", "name": "The start", "what": d.intro}]


## Metres to the edge of a stone road, negative on it.
func stone_dist(p: Vector2) -> float:
	var best := INF
	for f in paving:
		best = minf(best, SliceLines.gap_at(f, p))
	return best


## Signed distance to the trail and its clearings: negative on them.
func trail_dist(p: Vector2) -> float:
	var best := INF
	for f in roads:
		best = minf(best, SliceLines.gap_at(f, p))
	return minf(best, path_dist(p))


## The same without the roads drawn along points: those lie on the land and do not shape it from afar.
func path_dist(p: Vector2) -> float:
	var best := INF
	for s in trail:
		var a: Vector2 = s[0]
		var b: Vector2 = s[1]
		var ab := b - a
		var t := 0.0 if ab.length_squared() < 0.001 else clampf((p - a).dot(ab) / ab.length_squared(), 0, 1)
		best = minf(best, p.distance_to(a + ab * t) - float(s[2]))
	return best
