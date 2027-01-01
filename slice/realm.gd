class_name SliceRealm
extends RefCounted
## What kind of land a level lies in: jungle, cursed wood, cave, shore, bridge,
## Lanka... One line of realms.json; whatever it leaves out is as in the jungle.
## A level names its realm with "realm" in its file. Others ask plan.realm.x.

const FILE := "res://slice/realms.json"
const FIRST := {
	"id": "jungle", "name": "Jungle",
	"water": "river", "level": -8.0, "bed": -12.5, "deep": [0.008, 0.036, 0.030], "shallow": [0.045, 0.10, 0.055],
	"walls": 0.0, "low_a": [0.15, 0.24, 0.07], "low_b": [0.29, 0.37, 0.11], "earth": [1, 1, 1], "leaf": [1, 1, 1], "sand": -99.0, "sand_col": [0.44, 0.365, 0.25],
	"thin": 0.0, "dead": 0.0, "dry": 0.0, "grass": 1.0, "far": true, "stone": [1, 1, 1], "moss": 1.0, "paved": 0.0, "blocks": 0.0, "slab": [0.5, 0.45, 0.37], "groves": [],
	"side": "-x", "cliff": false,
	"sow": {}, "trees": 1.0, "edge": [], "litter": 1.0, "soil": [0.2, 0.15, 0.1], "soil_much": 0.0, "tall": 1.0, "blooms": 1.0, "hues": [], "far_col": [1, 1, 1], "far_trees": [], "far_much": 1.0, ## what belongs to the place and its season: sown.gd, lands.json
	"colour": 1.0, "sun": 1.0, "haze": 0.0, "dread": 1.0, "air": [1, 1, 1], "life": true,
}

static var _book := {}


static func of(id: String) -> Dictionary:
	if _book.is_empty():
		_book = (load(FILE) as JSON).data
	var r := SlicePlan.filled(_book.get(id, {}), FIRST)
	r.id = id if _book.has(id) else "jungle"
	return r


static func names() -> Array:
	of("jungle")
	return _book.keys().filter(func(k): return k != "about")


static func col(a: Array) -> Color:
	return Color(a[0], a[1], a[2])


static func vec(a: Array) -> Vector3:
	return Vector3(a[0], a[1], a[2])


## A steady number 0..1 for a spot, so that thinning one land moves nothing in another.
static func luck(x: float, z: float) -> float:
	return fposmod(sin(x * 127.1 + z * 311.7) * 43758.5453, 1.0)
