class_name SliceSceneGround
extends RefCounted
## Does everybody in a scene stand on something that is DRAWN (part=scene ... ground, headless; tools/stage/ground.sh for all levels)?
## Under feet, knees, hands and hips a ray goes down to the triangles of what is visible there, so a box nobody sees
## holds nobody up. Names who hangs in the air or stands in the ground, also things that lie there and people of the level near it.

const EVERY := 6 ## frames
const AIR := 0.12 ## metres; less is not seen
const IN := 0.16
const JOINTS := {"DEF-foot.L": 0.06, "DEF-foot.R": 0.06, "DEF-toe.L": 0.02, "DEF-toe.R": 0.02, "DEF-hips": 0.14, "DEF-spine.003": 0.16,
	"DEF-shin.L": 0.07, "DEF-shin.R": 0.07, "DEF-hand.L": 0.05, "DEF-hand.R": 0.05, "DEF-head": 0.12}

var s: SliceScene
var name_ := ""
var _n := 0
var _all: Array = [] ## what is drawn near the scene: [node, its box in the world]
var _tris := {} ## mesh -> TriangleMesh
var _many := {} ## MultiMeshInstance3D -> its places
var _found := {} ## "picture|who" -> {air, in, when, of, clip, looks, kind}
var _looks := {}
var _ready_ := false
var _of := -1
var _close := {} ## who -> [where, what is drawn near him]: looked up again when he has gone a metre
var _others: Array = []


func _init(scene: SliceScene, called: String) -> void:
	s = scene
	name_ = called


func _gather() -> void:
	_all.clear()
	var first := not _ready_
	_ready_ = true
	var _held := [] # what somebody carries holds nobody up
	for id: String in s.figs:
		var n_: Dictionary = s._now.get(id, {})
		if ["in_arms", "worn", "in_hands", "fist", "on", "draw"].any(func(w): return n_.get(w) != null) or s.d.cast[id].get("look", "") == "arrow" or id == "arrow":
			_held.append(s.figs[id])
	var near := AABB(s._mid - Vector3(30, 60, 30), Vector3(60, 120, 60))
	for n in s.lv.find_children("*", "GeometryInstance3D", true, false):
		if not n.is_visible_in_tree() or n is GPUParticles3D or n is CPUParticles3D or n is Label3D:
			continue
		var p: Node = n
		var body := false
		while p and p != s.lv:
			if p is SliceActor or p is Skeleton3D or p in _held:
				body = true
				break
			p = p.get_parent()
		if body:
			continue
		if n is MeshInstance3D and n.mesh:
			var b: AABB = n.global_transform * n.mesh.get_aabb()
			if b.intersects(near):
				_all.append([n, b])
		elif first and n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh:
			var mm: MultiMesh = n.multimesh
			var box := mm.mesh.get_aabb()
			if box.size.y < 0.02 or mm.instance_count > 3000:
				continue
			var l := []
			for i in (mm.instance_count if mm.visible_instance_count < 0 else mm.visible_instance_count):
				var tr: Transform3D = n.global_transform * mm.get_instance_transform(i)
				var b: AABB = tr * box
				if b.intersects(near):
					l.append([tr, b])
			if not l.is_empty():
				_many[n] = l
	_others = s.lv.find_children("*", "Node3D", true, false).filter(func(n: Node) -> bool: return n is SliceActor and not n in s.figs.values() and n.skel != null and n.is_visible_in_tree())


func _hit(m: Mesh, tr: Transform3D, a: Vector3, b: Vector3) -> float:
	if not _tris.has(m):
		_tris[m] = m.generate_triangle_mesh()
	var t: TriangleMesh = _tris[m]
	if t == null:
		return -INF
	var inv := tr.affine_inverse()
	var q := t.intersect_segment(inv * a, inv * b)
	return -INF if q.is_empty() else (tr * (q.position as Vector3)).y


## The highest thing that is drawn under p, from 0.45 m over it downwards; "but": the one who asks.
func under(p: Vector3, but: Node = null) -> float:
	p += Vector3(0.0137, 0, 0.0071) # not along the edge between two triangles, where it finds neither
	var a := p + Vector3.UP * 0.45
	var b := p + Vector3.DOWN * 30.0
	var best := -INF
	var who: int = but.get_instance_id() if but else 0
	var c: Array = _close.get(who, [])
	if c.is_empty() or c[2] != s._i or Vector2(c[0].x - p.x, c[0].z - p.z).length() > 1.0:
		c = [p, [], s._i, []]
		for x in _all:
			if x[1].grow(1.8).intersects(AABB(p - Vector3(0, 40, 0), Vector3(0.01, 45, 0.01))):
				c[1].append(x)
		for n in _many:
			for x in _many[n]:
				if x[1].grow(1.8).intersects(AABB(p - Vector3(0, 40, 0), Vector3(0.01, 45, 0.01))):
					c[3].append([n, x])
		_close[who] = c
	for x in c[1]:
		var box: AABB = x[1]
		if p.x < box.position.x - 0.01 or p.z < box.position.z - 0.01 or p.x > box.end.x + 0.01 or p.z > box.end.z + 0.01 or box.position.y > a.y or box.end.y < best - 0.01:
			continue
		if not is_instance_valid(x[0]) or not x[0].is_visible_in_tree() or but and but.is_ancestor_of(x[0]):
			continue
		best = maxf(best, _hit(x[0].mesh, x[0].global_transform, a, b))
	for y in c[3]:
		var n: Node = y[0]
		var x: Array = y[1]
		var box: AABB = x[1]
		if not is_instance_valid(n) or not n.is_visible_in_tree() or p.x < box.position.x or p.z < box.position.z or p.x > box.end.x or p.z > box.end.z or box.position.y > a.y or box.end.y < best:
			continue
		best = maxf(best, _hit(n.multimesh.mesh, x[0], a, b))
	return best


## What the level believes is there: the land, or a box (and how far its top is over the land).
func _why(p: Vector3) -> String:
	var w := s.lv.world
	var land := w.height(p.x, p.z)
	var f := w.floor_at(Vector3(p.x, s._mid.y + 3.0, p.z), 0.0, false)
	var drawn := under(p)
	return "| feet %.2f, %s %.2f over the land, drawn %.2f, in the level [%.1f, %.1f]" % [p.y - land, f.kind, f.y - land, drawn - land, p.x, p.z]


func _note(who: String, air: float, clip: String, kind: String, at: Vector3) -> void:
	var key := "%02d|%s" % [s._i, who]
	var f: Dictionary = _found.get(key, {"air": 0.0, "in": 0.0, "n": 0, "clip": clip, "when": s._t, "kind": kind})
	f.n += 1
	if air < -IN and under(at) - at.y < IN * 0.7: # he himself stands where he should; a knee or a heel leans against something
		air = 0.0
	if absf(air) > maxf(f.air, f.in):
		f.why = _why(at)
	if air > f.air:
		f.air = air
		f.when = s._t
		f.clip = clip
	f.in = maxf(f.in, -air)
	_found[key] = f


func see() -> void:
	_n += 1
	if s._i != _of and s._t > 0.12: # things change from picture to picture
		_of = s._i
		_gather()
	if _n % EVERY or s._t < 0.3 or _all.is_empty():
		return
	_looks[s._i] = _looks.get(s._i, 0) + 1
	for id: String in s.figs:
		var f: Node3D = s.figs[id]
		if not is_instance_valid(f) or not f.is_visible_in_tree():
			continue
		var n: Dictionary = s._now.get(id, {})
		var c: Dictionary = s.d.cast[id]
		if c.has("rides") or ["in_arms", "worn", "in_hands", "fist", "on"].any(func(w): return n.get(w) != null) or n.get("draw", -1) is String:
			continue
		if f is SliceActor:
			if f.skel:
				_note(id, _gap(func(b): return s._bone(id, b), f), String(f._clip), _kind(n), f.global_position)
		elif not f is SliceChariot and not c.get("look", id) in ["arrow"]:
			var low := INF
			for m in f.find_children("*", "MeshInstance3D", true, false):
				if m.is_visible_in_tree() and m.mesh:
					low = minf(low, (m.global_transform * m.mesh.get_aabb()).position.y)
			if low < INF:
				var p := f.global_position
				p.y = low
				_note(id, low - under(p, f), "thing", _kind(n), p)
	var cam := s.lv.get_viewport().get_camera_3d()
	for f in _others:
		if is_instance_valid(f) and f.is_visible_in_tree() and cam.is_position_in_frustum(f.global_position + Vector3.UP) and cam.global_position.distance_to(f.global_position) < 45.0:
			var sk: Skeleton3D = f.skel
			_note("(level: %s %s)" % [f.get_meta("who", ""), f.name], _gap(func(b): return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)).origin, f), String(f._clip), "", f.global_position)


func _kind(n: Dictionary) -> String:
	var l := []
	if n.has("go") and (n.go[0] is String or n.go[1] != 0):
		l.append("go %s" % [n.go])
	if n.get("from") is Array and (n.from[0] is String or n.from[1] != 0):
		l.append("from %s" % [n.from])
	for k in ["arc", "falls", "bed", "fallen"]:
		if n.get(k, 0):
			l.append(k)
	return " ".join(l)


func _gap(bone: Callable, f: SliceActor) -> float:
	var up: float = f.skel.global_basis.y.length()
	var least := INF
	var deep := INF
	for b: String in JOINTS:
		if f.skel.find_bone(b) < 0:
			continue
		var p: Vector3 = bone.call(b)
		var y := under(p, f)
		if y == -INF:
			continue
		var g: float = p.y - JOINTS[b] * up - y
		least = minf(least, absf(g) if absf(g) < 0.1 else g)
		if b.contains("foot"):
			deep = minf(deep, g)
	if least == INF:
		return 30.0
	return deep if deep < -IN else least


func tell() -> void:
	var l := {}
	for k: String in _found:
		var f: Dictionary = _found[k]
		if f.air > AIR or f.in > IN:
			var air: bool = f.air > AIR
			var key := "%s %s%.1f" % [k.get_slice("|", 1), "AIR" if air else "IN", f.air if air else f.in]
			if not l.has(key):
				l[key] = ["  %s: %s%.2f m, clip %s, at %.1f s %s %s" % [k.get_slice("|", 1), "AIR " if air else "IN ", f.air if air else f.in, f.clip, f.when, f.kind, f.get("why", "")], []]
			l[key][1].append(k.get_slice("|", 0))
	print("GROUND ", name_, ": ", "all stand" if l.is_empty() else "")
	for x in l.values():
		print(x[0], "  pictures ", ",".join(x[1]))
