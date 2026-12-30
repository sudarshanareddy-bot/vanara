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


## Open ground: only grass and low plants grow here.
func keeps_clear(_x: float, _z: float) -> bool:
	return false


## Not even grass grows here, and rain leaves no mud: the bed of a stream.
func no_grass(_x: float, _z: float) -> bool:
	return false


## Can he climb here? 1: yes, whatever else says no (a vine on dead rock). -1: no, it breaks off in his hand. 0: as always.
func rock_holds(_p: Vector3) -> int:
	return 0


## Everything is there, Angada too. Build it here; lv.world.add_box, add_limb and add_perch make it solid.
func begin() -> void:
	pass


## Every frame while the game runs; not while the story speaks.
func tick(_dt: float) -> void:
	pass


## One of the gods' powers was used: its name, from where, which way, how far it reaches (as for steps, task.gd).
func gifted(_what: String, _from: Vector3, _dir: Vector3, _reach: float) -> void:
	pass


## A blow of his has landed: c is the move (moveset.gd), as for steps.
func struck(_h: SliceHero, _c: Dictionary) -> void:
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


## Where the sign over the goal hovers while something still waits for this.
func sign_at() -> Vector3:
	return global_position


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
