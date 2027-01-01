class_name SliceExtra
extends Node3D
## A mechanic that only one level needs, in a file of its own: slice/extras/<name>.gd extends this one. The level's
## file names it: "extras": [{"do": "<name>", "id": "...", "at": [x, z], ...}]. So nobody edits level.gd for one level.
## An extra with an id can open pieces and "solve" steps like any puzzle piece: "opens": [names], then set on = true.

var lv: SliceLevel
var d := {} ## its lines in the level's file
var id := ""
var on := false ## has it done its part? Gates, doors and "solve" steps ask this


## What the file may leave out.
func first() -> Dictionary:
	return {}


## Before the land is finished: change w.heights here (index: (z - w.z0) * (w.wide + 1) + x - w.x0). lv has nothing yet.
func shape(_w: SliceWorld) -> void:
	pass


## Before the jungle is scattered, so that it grows round this: lv._grow for trees, as in tasks/task.gd plant().
func plant() -> void:
	pass



## Not even the thick forest at the land's end stands here: only low bushes, so that one sees far over the country.
func sees_over(_x: float, _z: float) -> bool:
	return false

## No tree of the land's own may grow here; bushes and grass may.
func no_trees(_x: float, _z: float) -> bool:
	return false


## Open ground: only grass and low plants grow here.
func keeps_clear(_x: float, _z: float) -> bool:
	return false


## For the search robot (tests/shut_tests.gd): put what this opens to its open state, for good.
func stands_open() -> void:
	pass


## May he stay here? If not, the extra itself must bring him back at once (halls.gd: the tops of the rock).
func lets(_p: Vector3) -> bool:
	return true


## Not even grass grows here, and rain leaves no mud: the bed of a stream.
func no_grass(_x: float, _z: float) -> bool:
	return false


## Can he climb here? 1: yes, whatever else says no (a vine on dead rock). -1: no, it breaks off in his hand. 0: as always.
func rock_holds(_p: Vector3) -> int:
	return 0


## Everything is there, Angada too. Build it here; lv.world.add_box, add_limb and add_perch make it solid.
func begin() -> void:
	pass


## What it gives him to do or to fear at this very moment ("race fire"), or "": for the time line (tools/check.sh pace:<level id>).
func offers() -> String:
	return ""


## Every frame while the game runs; not while the story speaks.
func tick(_dt: float) -> void:
	pass


## One of the gods' powers was used: its name, from where, which way, how far it reaches (as for steps, task.gd).
func gifted(_what: String, _from: Vector3, _dir: Vector3, _reach: float) -> void:
	pass


## Raised stones (Vishvakarma). How high a stone's foot lies over a gap that belongs to this, or -INF: nothing special.
func stone_level(_p: Vector3) -> float:
	return -INF


## Where a stone (or a wall) must stand if he points here: {"at": Vector3, "yaw": radians, "no": why it cannot be}, or {}.
func stone_spot(_p: Vector3, _wall: bool) -> Dictionary:
	return {}


## Does somebody of this stand on that stone (an entry of powers.gd stones())? Then it does not go.
func stands_on(_m: Dictionary) -> bool:
	return false


## Does the water here run so fast that nobody swims across it (rain_valley.gd)? The search for ways round asks too.
func sweeps(_p: Vector3) -> bool:
	return false


## A way it opens once it is solved, from one place to another, each [x, z]; [] none. Only the search for ways round asks.
func crossing() -> Array:
	return []


## The part of the land where covers() has something to say.
func roofs() -> Rect2:
	return Rect2()


## The height of a roof of its own over this place, under which no rain falls; -INF: none. (weather/rain.gd)
func covers(_x: float, _z: float) -> float:
	return -INF


## How high water of its own stands at this place (channels, basins above the river); -INF: none.
func water_at(_p: Vector3) -> float:
	return -INF


## A blow of his has landed: c is the move (moveset.gd), as for steps.
func struck(_h: SliceHero, _c: Dictionary) -> void:
	pass


## Is the button for the god's power this extra's own just now? Then it answers the press here and says true.
func own_power(_h: SliceHero, _dt: float) -> bool:
	return false


## The other mechanic of this level with that file name, or null.
func other(what: String) -> SliceExtra:
	for x: SliceExtra in lv.extras:
		if x.d.do == what:
			return x
	return null


## A scene of the story calls it: "fx": [[seconds, "extra:<id>:<word>", place]] (theatre/scene.gd).
func cue(_word: String, _at: Vector3, _scene: SliceScene) -> void:
	pass


## He fell and woke at a lamp: what is done stays done, the rest starts anew.
func again() -> void:
	pass


## What is written into the save, and what comes back from it.
func memory() -> Dictionary:
	return {"on": on}


func recall(m: Dictionary) -> void:
	on = m.get("on", false)


## Its part is done: gates and "solve" steps that it "opens" hear of it, and "extra:<id>" is true in any "when".
func finish() -> void:
	if not on:
		on = true
		lv.progress.want()


## A mechanic with several parts of its own (three bowls, two dams): has this one done what it is for? Then "solve"
## steps and "extra:<part>" in a "when" can ask for each by itself; parts() names them: [{"id", "opens": [...]}].
func has_done(part: String) -> bool:
	return on and part == id


func parts() -> Array:
	return []


## Places where this god's power would still do something, for a press of the pad without aiming (gifts/pad_aim.gd).
func gift_spots(_what: String) -> Array:
	return []


## For the checks: everything lies as it does once this is solved (a bridge that is laid).
func solved() -> void:
	pass


## Where the sign over the goal hovers while something still waits for this. INF: it has no place of its own ("at" left
## out or 0, 0), and the step's own place is shown instead.
func sign_at() -> Vector3:
	return global_position if Vector2(global_position.x, global_position.z).length() > 0.05 else Vector3.INF


## For the check of the ways round (part=shut): from now on everything this holds shut lets him through.
func all_open() -> void:
	pass


static func make(q: Dictionary) -> SliceExtra:
	var path := "res://slice/extras/%s.gd" % q.get("do", "")
	if not ResourceLoader.exists(path):
		push_error("No extra called '%s' in slice/extras" % q.get("do", ""))
		return null
	var x: SliceExtra = load(path).new()
	x.d = SlicePlan.filled(q, SlicePlan.filled(x.first(), {"id": "", "at": [0, 0], "opens": []}))
	x.id = x.d.id
	x.name = "Extra_%s_%s" % [q.do, x.id]
	return x


## A piece of ground that an extra lays itself: rows of points, `wide` in a row, with the land's own material.
static func sheet(on: SliceLevel, pos: PackedVector3Array, col: PackedColorArray, uv: PackedVector2Array, wide: int, mat: Material, breath := PackedVector3Array()) -> MeshInstance3D:
	var deep := pos.size() / wide
	var idx := PackedInt32Array()
	for j in deep - 1:
		for i in wide - 1:
			var a := j * wide + i
			idx.append_array([a, a + 1, a + wide + 1, a, a + wide + 1, a + wide])
	var tan := PackedFloat32Array()
	for i in pos.size():
		tan.append_array([1.0, 0.0, 0.0, 1.0])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = _normals(pos, wide)
	arr[Mesh.ARRAY_TANGENT] = tan
	arr[Mesh.ARRAY_COLOR] = col
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	var shapes := []
	if not breath.is_empty(): # a second shape it can swell into (set_blend_shape_value)
		mesh.add_blend_shape("breath")
		mesh.blend_shape_mode = Mesh.BLEND_SHAPE_MODE_NORMALIZED
		var other := []
		other.resize(3)
		other[Mesh.ARRAY_VERTEX] = breath
		other[Mesh.ARRAY_NORMAL] = _normals(breath, wide)
		other[Mesh.ARRAY_TANGENT] = tan
		shapes = [other]
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, shapes)
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat
	n.set_meta("dressed", true)
	on.add_child(n)
	return n


static func _normals(pos: PackedVector3Array, wide: int) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(pos.size())
	var deep := pos.size() / wide
	for j in deep:
		for i in wide:
			var x := pos[j * wide + mini(i + 1, wide - 1)] - pos[j * wide + maxi(i - 1, 0)]
			var z := pos[mini(j + 1, deep - 1) * wide + i] - pos[maxi(j - 1, 0) * wide + i]
			out[j * wide + i] = z.cross(x).normalized()
	return out
