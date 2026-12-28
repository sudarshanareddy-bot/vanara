class_name SliceEditorWaiting
extends Node3D
## What was changed in the level builder since the land was last made ("Generate"): how many changes, which things
## they are, where something used to stand, and a see-through shape for each until the land is made again.

## The parts of a level's file that are made of land, stone or plants. People stand there at once (figures.gd).
const LISTS := ["shape", "lines", "plants", "boulders", "trail", "hills", "ponds", "burnt", "trees", "boughs", "palms", "great", "stones", "hides",
	"burning", "rocks", "buildings", "ruins", "stakes", "fallen", "animals", "traps", "loose", "lamps", "camps", "tasks", "pieces", "stacks", "courts", "meadows", "props", "garlands", "lookouts"]
const SINGLE := ["land", "realm", "land_look", "seed", "groves"]
## Words and people in these: the land need not be made again for them.
const QUIET := ["guards", "beaten", "more", "returns", "title", "intro", "goal", "done", "after", "main", "name", "says", "asks", "thanks", "cry", "opens", "stay", "needs", "holds", "step"]
const MOST := 60 ## see-through shapes at once

var count := 0
var fresh := {} ## "trees/3" -> true: new, moved or changed
var gone: Array = [] ## where something stood that is moved or taken away
var _was := {} ## how the level was when the land was made: list -> {text of one thing: how often}
var _spots := {} ## list -> {text of one thing: its place}
var _made := {} ## kind -> see-through shapes that can be used again
var _glass: StandardMaterial3D


func _init() -> void:
	_glass = StandardMaterial3D.new()
	_glass.albedo_color = Color(0.85, 0.6, 0.22, 0.42)
	_glass.roughness = 1.0
	_glass.metallic_specular = 0.0
	_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glass.cull_mode = BaseMaterial3D.CULL_DISABLED


static func _sign(v: Variant) -> String:
	if v is Dictionary:
		var out := {}
		for k in v:
			if not k in QUIET:
				out[k] = v[k]
		v = out
	return JSON.stringify(SliceDesk._tidy(v))


## The land has just been made from this.
func made(d: Dictionary) -> void:
	_was = {}
	_spots = {}
	for k in LISTS:
		var here := {}
		for x in d[k]:
			var s := _sign(x)
			here[s] = here.get(s, 0) + 1
		_was[k] = here
		_spots[k] = {}
	for t: SliceThings.Thing in SliceThings.things(d):
		var root := t.key.get_slice("/", 0)
		if _spots.has(root) and not t.small and t.key.count("/") == 1:
			_spots[root][_sign(d[root][int(t.key.get_slice("/", 1))])] = t.at()
	for k in SINGLE:
		_was[k] = _sign(d.get(k))
	_was["boss"] = _boss(d)
	look(d)


static func _boss(d: Dictionary) -> String:
	return _sign([d.boss.get("at"), d.boss.get("burnt"), d.boss.get("ring"), d.boss.get("file")])


## Compares the level with the land that is there.
func look(d: Dictionary) -> void:
	count = 0
	fresh = {}
	gone = []
	for k in LISTS:
		var left: Dictionary = _was[k].duplicate()
		var news := 0
		for i in d[k].size():
			var s := _sign(d[k][i])
			if left.get(s, 0) > 0:
				left[s] -= 1
			else:
				news += 1
				fresh["%s/%d" % [k, i]] = true
		var lost := 0
		for s in left:
			lost += left[s]
			if left[s] > 0 and _spots[k].has(s):
				gone.append(_spots[k][s])
		count += maxi(news, lost)
	for k in SINGLE:
		if _was[k] != _sign(d.get(k)):
			count += 1
	if _was.boss != _boss(d):
		count += 1
		fresh["boss"] = true


static func top(key: String) -> String:
	return key.get_slice("/", 0) + "/" + key.get_slice("/", 1) if "/" in key else key


# ------------------------------------------------------------------ see-through shapes
## `held`: things in the hand just now; they are shown too.
func show_shapes(ed: SliceEditor, held: Array = []) -> void:
	var used := {}
	var n := 0
	for t: SliceThings.Thing in ed.things:
		if n >= MOST:
			break
		if not (fresh.has(t.key) or t in held):
			continue
		var kind := ""
		var size := 1.0
		match t.key.get_slice("/", 0):
			"buildings":
				kind = "b:" + str(t.item[0])
				size = t.item[4]
			"trees":
				kind = "p:" + str(t.item[0])
				size = t.item[3]
			"palms", "great":
				kind = "p:k_palm"
				size = 6.0 if t.key.begins_with("palms") else 14.0
			"boulders":
				kind = "ball"
				size = t.item[2]
			"rocks":
				kind = "ball"
				size = float(t.item[3]) * 0.6
			"hills":
				kind = "ball"
				size = 1.0
			"pieces":
				if t.key.count("/") > 1:
					continue
				var as_is: Dictionary = t.item.duplicate(true)
				for k in ["at", "to", "id", "opens", "stay", "needs", "holds", "step", "yaw", "says"]:
					as_is.erase(k)
				kind = "x:" + JSON.stringify(as_is)
		if kind == "":
			continue
		var k: int = used.get(kind, 0)
		used[kind] = k + 1
		n += 1
		if not _made.has(kind):
			_made[kind] = []
		if _made[kind].size() <= k:
			_made[kind].append(_shape(ed.lv, kind))
		var s: Node3D = _made[kind][k]
		s.show()
		var at := t.at()
		s.position = Vector3(at.x, ed.lv.world.height(at.x, at.y), at.y)
		s.scale = Vector3(t.item[2], t.item[3], t.item[2]) if t.key.begins_with("hills/") else Vector3.ONE * size
		s.rotation.y = SliceGrips.turn_of(t)
	for kind in _made:
		for i in range(used.get(kind, 0), _made[kind].size()):
			_made[kind][i].hide()


func _shape(lv: SliceLevel, kind: String) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	if kind == "ball":
		var ball := SphereMesh.new()
		ball.radius = 1.0
		ball.height = 2.0
		_part(n, ball, Transform3D())
	elif kind.begins_with("x:"):
		var q: Dictionary = JSON.parse_string(kind.substr(2))
		q.at = [0, 0]
		var s := SlicePieces.shape(lv, q)
		n.add_child(s)
		for m: MeshInstance3D in SliceActor._all(s, "MeshInstance3D", []):
			m.material_override = _glass
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	elif kind.begins_with("b:"):
		var house := (load(SliceBuildings.DIR + SliceBuildings._model(kind.substr(2)) + ".glb") as PackedScene).instantiate() as Node3D
		n.add_child(house)
		for m: MeshInstance3D in SliceActor._all(house, "MeshInstance3D", []):
			m.material_override = _glass
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else: # a plant, as tall as one metre
		lv._mm_load(kind.substr(2))
		var e: Dictionary = lv._mm[kind.substr(2)][0]
		var by: float = 1.0 / e.h
		for p in e.parts:
			_part(n, p[0], Transform3D(Basis().scaled(Vector3.ONE * by), Vector3.ZERO) * (p[1] as Transform3D))
	return n


func _part(to: Node3D, mesh: Mesh, xf: Transform3D) -> void:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.transform = xf
	m.material_override = _glass
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	to.add_child(m)
