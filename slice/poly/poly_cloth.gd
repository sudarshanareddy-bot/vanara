class_name PolyCloth
extends MeshInstance3D
## Cloth that hangs, swings and settles: skirts, dhotis, veils and the cloth that falls from the belt.
## The sculpting tool says which triangles are cloth and how firmly each corner is held ("cloth" in the
## cast files). Corners are points on strings (position based dynamics): gravity and wind move them, the
## strings keep their length, round shapes on the bones keep them outside legs, arms and body.
## Without this node the same cloth simply follows the bones: that is the light way, for a crowd.

const PARTS := 6 ## steps for one picture
const ROUNDS := 4 ## how often the strings are put right in each step
## from bone, to bone, thickness at both ends (a figure as tall as Angada)
const ROUND := [["DEF-thigh.L", "DEF-shin.L", 0.098, 0.066], ["DEF-thigh.R", "DEF-shin.R", 0.098, 0.066], ["DEF-shin.L", "DEF-foot.L", 0.068, 0.056], ["DEF-shin.R", "DEF-foot.R", 0.068, 0.056],
	["DEF-foot.L", "DEF-toe.L", 0.056, 0.050], ["DEF-foot.R", "DEF-toe.R", 0.056, 0.050], ["DEF-thigh.L", "DEF-thigh.R", 0.125, 0.125], ["DEF-hips", "DEF-spine.003", 0.14, 0.15],
	["DEF-upper_arm.L", "DEF-upper_arm.R", 0.095, 0.095], ["DEF-upper_arm.L", "DEF-forearm.L", 0.060, 0.050], ["DEF-upper_arm.R", "DEF-forearm.R", 0.060, 0.050], ["DEF-neck", "DEF-head", 0.075, 0.09]]

static var wind := Vector3(1.6, 0.0, 0.5) ## metres a second, each second

var live := false ## moves by itself in play; a film calls step() for every picture
var skel: Skeleton3D
var _bones: Array[int] = []
var _binds: Array[Transform3D] = []
var _rest := PackedVector3Array()
var _bone := PackedInt32Array()
var _weight := PackedFloat32Array()
var _hold := PackedFloat32Array()
var _p := PackedVector3Array()
var _old := PackedVector3Array()
var _goal := PackedVector3Array()
var _a := PackedInt32Array() ## strings: from, to, length, how stiff
var _b := PackedInt32Array()
var _len := PackedFloat32Array()
var _stiff := PackedFloat32Array()
var _tris := PackedInt32Array()
var _cols := PackedColorArray()
var _near: Array[PackedInt32Array] = [] ## for each round shape, the corners that can meet it
var _room: Array[PackedFloat32Array] = [] ## and how close each may come
var _ends: Array = []
var _skirt := PackedInt32Array() ## corners of a skirt: it stays round both legs together
var _out := PackedVector3Array() ## the way each of them faces
var _time := 0.0
var _mesh := ArrayMesh.new()


static func of_faces(d: Dictionary) -> Dictionary: # the triangles the body leaves to the cloth
	var out := {}
	for c in d.get("cloth", []):
		for i in range(int(c[0]), int(c[1])):
			out[i] = true
	return out


func setup(on: Skeleton3D, d: Dictionary, skin: Skin) -> void:
	skel = on
	top_level = true
	mesh = _mesh
	for i in skin.get_bind_count():
		_bones.append(skel.find_bone(skin.get_bind_name(i)))
		_binds.append(skin.get_bind_pose(i))
	var strings := {}
	var over := {} # an edge -> the corner across it
	for c in d.cloth:
		var at := {} # corners in one place are one
		var id := {}
		var v0 := int(c[2])
		for v in range(v0, int(c[3])):
			var p := Vector3(d.v[v][0], d.v[v][1], d.v[v][2])
			var key := Vector3i((p * 2000.0).round())
			if not at.has(key):
				at[key] = _rest.size()
				_rest.append(p)
				_hold.append(float(c[4][v - v0]))
				for q in 4:
					_bone.append(int(d.b[v][q]))
					_weight.append(float(d.w[v][q]))
				if c.size() > 5 and c[5] == "skirt" and float(c[4][v - v0]) < 1.0:
					var mid := skel.get_bone_global_rest(skel.find_bone("DEF-hips")).origin
					_skirt.append(at[key])
					_out.append(Vector3(p.x - mid.x, 0, p.z - mid.z).normalized())
			id[v] = at[key]
		var seen := {}
		for i in range(int(c[0]), int(c[1])):
			var t := [id[int(d.f[i][0])], id[int(d.f[i][2])], id[int(d.f[i][1])]]
			if t[0] == t[1] or t[1] == t[2] or t[2] == t[0]:
				continue
			var shade := 0.80 + (fposmod(i * 0.618, 1.0) - 0.5) * 0.05
			_tris.append_array(PackedInt32Array(t))
			_cols.append(Color(d.c[i][0] * shade, d.c[i][1] * shade, d.c[i][2] * shade))
			var s: Array = t.duplicate()
			s.sort()
			if seen.has(s): # the back of a triangle already there
				continue
			seen[s] = true
			for k in 3:
				var e := Vector2i(mini(t[k], t[(k + 1) % 3]), maxi(t[k], t[(k + 1) % 3]))
				var far: int = t[(k + 2) % 3]
				strings[e] = 1.0
				if over.has(e) and over[e] != far:
					var f := Vector2i(mini(over[e], far), maxi(over[e], far))
					if not strings.has(f):
						strings[f] = 0.12 # it folds, but not like paper
				over[e] = far
	for e: Vector2i in strings:
		_a.append(e.x)
		_b.append(e.y)
		_len.append(_rest[e.x].distance_to(_rest[e.y]))
		_stiff.append(strings[e])
	for r in ROUND:
		var i := skel.find_bone(r[0])
		var j := skel.find_bone(r[1])
		_ends.append([i, j, r[2], r[3]])
		var legs: bool = r[0].contains("thigh") or r[0].contains("shin") or r[0].contains("foot")
		var who := PackedInt32Array()
		var room := PackedFloat32Array()
		var a := skel.get_bone_global_rest(i).origin
		var b := skel.get_bone_global_rest(j).origin
		for v in _rest.size():
			if _hold[v] >= 1.0 or (legs and _skirt.has(v)):
				continue
			var u := clampf((_rest[v] - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
			var gap := _rest[v].distance_to(a.lerp(b, u))
			if gap < 0.7:
				who.append(v)
				room.append(minf(lerpf(r[2], r[3], u) + 0.012, gap * 0.97))
		_near.append(who)
		_room.append(room)
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = 0.85
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = m
	extra_cull_margin = 1.0


func _physics_process(dt: float) -> void:
	if live and is_visible_in_tree():
		step(dt)


func _goals() -> PackedVector3Array: # where each corner would be if it only followed the bones
	var pose: Array[Transform3D] = []
	for i in _bones.size():
		pose.append(skel.global_transform * skel.get_bone_global_pose(_bones[i]) * _binds[i])
	var out := PackedVector3Array()
	out.resize(_rest.size())
	for v in _rest.size():
		var p := Vector3.ZERO
		for q in 4:
			var w := _weight[v * 4 + q]
			if w > 0.0:
				p += pose[_bone[v * 4 + q]] * _rest[v] * w
		out[v] = p
	return out


## One picture further.
func step(dt: float) -> void:
	var goal := _goals()
	if _p.is_empty():
		_p = goal.duplicate()
		_old = goal.duplicate()
		_goal = goal.duplicate()
	var size := skel.global_transform.basis.get_scale().y
	var h := dt / PARTS
	var n := _p.size()
	var ends := []
	for e in _ends:
		var x := skel.global_transform
		ends.append([x * skel.get_bone_global_pose(e[0]).origin, x * skel.get_bone_global_pose(e[1]).origin])
	for s in PARTS:
		_time += h
		var u := float(s + 1) / PARTS
		for v in n:
			var to := _goal[v].lerp(goal[v], u)
			var k := _hold[v]
			if k >= 1.0:
				_p[v] = to
				_old[v] = to
				continue
			var p := _p[v]
			var gust := 0.55 + 0.45 * sin(_time * 2.1 + p.x * 0.9 / size + p.z * 0.6) + 0.35 * sin(_time * 5.3 + p.y * 3.0 / size)
			var go := (p - _old[v]) * 0.985 + (Vector3(0, -9.8, 0) + wind * gust) * h * h
			_old[v] = p
			p += go.limit_length(0.05 * size)
			if k > 0.0:
				p = p.lerp(to, k * 0.25)
			var off := p - to # never far from the body, whatever happens
			_p[v] = to + off.limit_length((1.0 - k) * 0.42 * size)
		for r in ROUNDS:
			for i in _a.size():
				var a := _a[i]
				var b := _b[i]
				var wa := 0.0 if _hold[a] >= 1.0 else 1.0
				var wb := 0.0 if _hold[b] >= 1.0 else 1.0
				if wa + wb == 0.0:
					continue
				var d := _p[b] - _p[a]
				var l := d.length()
				if l < 0.00001:
					continue
				d *= (l - _len[i] * size) / l * _stiff[i] / (wa + wb)
				_p[a] += d * wa
				_p[b] -= d * wb
			_round_legs(size)
			for c in ends.size():
				var a: Vector3 = ends[c][0]
				var ab: Vector3 = ends[c][1] - a
				var q := ab.length_squared()
				var who := _near[c]
				var room := _room[c]
				for i in who.size():
					var p := _p[who[i]]
					var near := a + ab * clampf((p - a).dot(ab) / q, 0.0, 1.0)
					var away := p - near
					var l := away.length()
					if l < room[i] * size and l > 0.0001:
						_p[who[i]] = near + away * (room[i] * size / l)
						_old[who[i]] = _old[who[i]].lerp(_p[who[i]], 0.35) # it drags on the skin
	_goal = goal
	_draw()


## A skirt lies round both legs as round one thing: no corner comes nearer, on the side it faces,
## than the leg that reaches farthest to that side at its height.
func _round_legs(size: float) -> void:
	if _skirt.is_empty():
		return
	var turn := skel.global_transform.basis.orthonormalized()
	var parts := [] # points down both legs, each with its thickness
	for s in ["L", "R"]:
		var j := []
		for b in ["DEF-thigh.", "DEF-shin.", "DEF-foot.", "DEF-toe."]:
			j.append(skel.global_transform * skel.get_bone_global_pose(skel.find_bone(b + s)).origin)
		for k in 7:
			parts.append([j[0].lerp(j[1], k / 7.0), lerpf(0.100, 0.075, k / 7.0) * size])
			parts.append([j[1].lerp(j[2], k / 6.0), lerpf(0.075, 0.055, k / 6.0) * size])
		var toes: Vector3 = j[3] + (j[3] - j[2]) * 0.45
		for k in 3:
			parts.append([j[2].lerp(toes, (k + 1) / 3.0), 0.045 * size])
	for i in _skirt.size():
		var v := _skirt[i]
		var d := turn * _out[i]
		var p := _p[v]
		var far := -INF
		for q: Array in parts:
			var c: Vector3 = q[0]
			if absf(c.y - p.y) < 0.10 * size:
				far = maxf(far, c.dot(d) + q[1])
		if far > -INF and p.dot(d) < far:
			_p[v] = p + d * (far - p.dot(d))
			_old[v] = _old[v].lerp(_p[v], 0.35)


func _draw() -> void:
	var pos := PackedVector3Array()
	var nor := PackedVector3Array()
	var col := PackedColorArray()
	pos.resize(_tris.size())
	nor.resize(_tris.size())
	col.resize(_tris.size())
	for i in range(0, _tris.size(), 3):
		var a := _p[_tris[i]]
		var b := _p[_tris[i + 1]]
		var c := _p[_tris[i + 2]]
		var n := (c - a).cross(b - a).normalized()
		pos[i] = a
		pos[i + 1] = b
		pos[i + 2] = c
		for k in 3:
			nor[i + k] = n
			col[i + k] = _cols[i / 3]
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = nor
	arr[Mesh.ARRAY_COLOR] = col
	_mesh.clear_surfaces()
	_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	global_transform = Transform3D.IDENTITY
