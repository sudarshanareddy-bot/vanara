extends RefCounted
## Looks for what hangs in the air, lies buried or carries nobody, in one level:
##   HANGS   a piece that touches neither the ground nor anything that does
##   BURIED  a whole thing under the earth
##   NO FLOOR  he can stand there, but what is drawn lies so much lower (he floats) or higher
##             (he sinks in) that SliceSoles cannot set his feet right
##   FEET    a person whose soles are not on the floor
##   tools/check.sh floating:<level id>      (all lines: /tmp/checks/floating:<level id>.log)
## It needs xvfb-run (check.sh does that): without a picture the places of trees
## and boulders cannot be read back.
## Shapes are parted into their loose pieces first, so that one stone too high
## in a wall of a hundred is found as well. Whatever is meant to hang (birds, a
## god's light, cloth on a rope) carries the meta "hangs" on itself or above.

const NEAR := 0.12 ## closer than this is touching
const GAP := 0.2 ## a sole may be this far from what is drawn
const CELL := 4.0

var _lv: SliceLevel
var _parts := {} ## mesh id -> {boxes, lows} of its loose pieces
var _solid := {} ## mesh id -> TriangleMesh
var _things: Array[Dictionary] = [] ## {n, box, low, held}
var _drawn: Array[Dictionary] = [] ## {n, tm, inv, box} for looking down on
var _cells := {}
var _big: Array[Dictionary] = [] ## the land, hills, the roof of a cave


func run(tests: Node, lv: SliceLevel) -> void:
	if is_instance_valid(lv.played): # a scene that opens the level plays in a room of its own, high above the land
		(lv.played as Node3D).set_meta("hangs", true)
		(lv.played as Node3D).visible = false
	_lv = lv
	await tests._frames(30)
	for i in 4: # a scene the level begins with may play on a set of its own, high above the land
		for m in lv.missions:
			if m is SliceSceneStep and m.entered and not m.done:
				if is_instance_valid(m._scene):
					m._scene.stop()
				m.done = true
		await tests._frames(12)
	var lamp := MeshInstance3D.new() # one that hangs for certain: is it found?
	lamp.mesh = BoxMesh.new()
	lamp.name = "TheTestsOwnBox"
	lv.add_child(lamp)
	lamp.global_position = lv.hero.global_position + Vector3(0, 30, 0)
	_walk(lv)
	var began := Time.get_ticks_msec()
	var many := {}
	for d in _things:
		var c: String = d.n.get_class() + (" held" if d.held else " not yet")
		many[c] = many.get(c, 0) + 1
	print("  ", many)
	_hold()
	var hung := _clusters()
	var mine := hung.filter(func(q): return q.begins_with("TheTestsOwnBox"))
	tests._check(mine.size() == 1, "a box hung in the air is found")
	hung = hung.filter(func(q): return not q in mine and not "(scene.gd)" in q) # a scene that plays by now: its things lie in people's hands
	for q in hung:
		print("  HANGS %s" % q)
	var buried := _buried()
	for q in buried:
		print("  BURIED %s" % q)
	var bare := _floors()
	for q in bare:
		print("  NO FLOOR %s" % q)
	var feet := _feet()
	for q in feet:
		print("  FEET %s" % q)
	print("  %d pieces in %d shapes, %.1f s" % [_things.size(), _parts.size(), (Time.get_ticks_msec() - began) / 1000.0])
	tests._check(_things.size() > 50, "the level's shapes can be read (%d pieces)" % _things.size())
	tests._check(hung.is_empty(), "nothing hangs in the air (%d)" % hung.size())
	tests._check(buried.is_empty(), "nothing lies buried (%d)" % buried.size())
	print("  to look at: %d places where he stands and nothing fitting is drawn (NO FLOOR above)" % bare.size())
	tests._check(feet.is_empty(), "everybody stands on the floor (%d)" % feet.size())


# ------------------------------------------------------------------ gathering
func _walk(n: Node) -> void:
	if n.has_meta("hangs") or n is SliceActor or n is Skeleton3D or n is GPUParticles3D or n is CPUParticles3D or n is CanvasLayer or n is Camera3D:
		return
	if n is Node3D and not n.visible:
		return
	var of: Script = n.get_script()
	if of and of.resource_path.get_file().get_basename() in ["wildlife", "bird", "far", "rain", "weather", "sky", "mood", "fx", "meadow", "hero", "surf", "sea", "marks"]:
		return
	if n is MeshInstance3D and n.mesh:
		if n.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF or n.mesh.get_aabb().size.length() > 6.0:
			_add(n, n.mesh, n.global_transform, n.material_override)
	elif n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh:
		var mm: MultiMesh = n.multimesh
		if n.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			for i in mini(mm.instance_count if mm.visible_instance_count < 0 else mm.visible_instance_count, 3000):
				_add(n, mm.mesh, n.global_transform * mm.get_instance_transform(i), n.material_override)
	for c in n.get_children():
		_walk(c)


func _add(n: Node3D, mesh: Mesh, xf: Transform3D, over: Material) -> void:
	if absf(xf.basis.determinant()) < 1e-7:
		return
	var id := mesh.get_instance_id()
	if not _parts.has(id):
		_parts[id] = _split(mesh, over)
	var p: Dictionary = _parts[id]
	if p.boxes.is_empty():
		return
	if not _solid.has(id):
		_solid[id] = mesh.generate_triangle_mesh()
	if _solid[id]:
		_drawn.append({"n": n, "tm": _solid[id], "inv": xf.affine_inverse(), "xf": xf, "box": xf * mesh.get_aabb()})
	for i in p.boxes.size():
		var low := INF
		var at := Vector3.ZERO
		var gap := INF
		for v: Vector3 in p.lows[i]:
			var q := xf * v
			var g := q.y - _ground(q)
			if g < gap:
				gap = g
				at = q
			low = minf(low, q.y)
		_things.append({"n": n, "of": _drawn.size() - 1, "pts": (p.lows[i] as Array).map(func(v): return xf * v), "box": xf * (p.boxes[i] as AABB), "gap": gap, "at": at, "held": gap < NEAR})


func _ground(q: Vector3) -> float:
	return maxf(_lv.height_at(q.x, q.z), q.y - maxf(_lv.world.water_over(q), 0.0) if _lv.world.sunk(q) else -INF)


## The loose pieces of a shape: corners in one place belong together.
func _split(mesh: Mesh, over: Material) -> Dictionary:
	var r := {"boxes": [], "lows": []}
	for s in mesh.get_surface_count():
		var m: Material = over if over else mesh.surface_get_material(s)
		if m is BaseMaterial3D and (m.blend_mode != BaseMaterial3D.BLEND_MODE_MIX or (m.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA and m.albedo_color.a < 0.95)):
			continue
		if m is ShaderMaterial and m.shader and (m.shader.code.contains("blend_add") or m.shader.code.contains("particles")):
			continue
		var arr := mesh.surface_get_arrays(s)
		if arr.is_empty() or arr[Mesh.ARRAY_VERTEX] == null:
			continue
		var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		if vs.size() < 3:
			continue
		var leafy: bool = m is ShaderMaterial and m.shader and (m.shader.resource_path.contains("foliage") or m.shader.code.contains("ALPHA_SCISSOR") or m.has_meta("leafy"))
		if vs.size() > 150000 or leafy: # one piece: a crown's leaves hang on twigs nobody drew
			var all: Array = []
			for i in range(0, vs.size(), maxi(vs.size() / 400, 1)):
				all.append(vs[i])
			_keep(r, all)
			continue
		var up := PackedInt32Array()
		var seat := {}
		var of := PackedInt32Array()
		of.resize(vs.size())
		for i in vs.size():
			var k := Vector3i((vs[i] * 200.0).round())
			var g: int = seat.get(k, -1)
			if g < 0:
				g = up.size()
				seat[k] = g
				up.append(g)
			of[i] = g
		var many := ix.size() if ix.size() else vs.size()
		for t in range(0, many - 2, 3):
			var a := of[ix[t] if ix.size() else t]
			while up[a] != a:
				up[a] = up[up[a]]
				a = up[a]
			for o in [1, 2]:
				var b := of[ix[t + o] if ix.size() else t + o]
				while up[b] != b:
					up[b] = up[up[b]]
					b = up[b]
				up[b] = a
		var groups := {}
		for k: Vector3i in seat:
			var a: int = seat[k]
			while up[a] != a:
				a = up[a]
			groups.get_or_add(a, []).append(Vector3(k) / 200.0)
		for a in groups:
			_keep(r, groups[a])
	return r


func _keep(r: Dictionary, vs: Array) -> void:
	var box := AABB(vs[0], Vector3.ZERO)
	for v: Vector3 in vs:
		box = box.expand(v)
	if box.size.length() < 0.05:
		return
	var some: Array = vs
	if vs.size() > 40: # its outermost corners, and a scatter of others
		some = []
		for i in range(0, vs.size(), ceili(vs.size() / 24.0)):
			some.append(vs[i])
		for d in [Vector3.DOWN, Vector3.UP, Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK, Vector3(1, -1, 1), Vector3(-1, -1, 1), Vector3(1, -1, -1), Vector3(-1, -1, -1)]:
			var best: Vector3 = vs[0]
			for v: Vector3 in vs:
				if v.dot(d) > best.dot(d):
					best = v
			some.append(best)
	r.boxes.append(box)
	r.lows.append(some)


# ------------------------------------------------------------------ what holds what
func _cells_of(b: AABB) -> Array[Vector2i]:
	var r: Array[Vector2i] = []
	for i in range(floori(b.position.x / CELL), floori(b.end.x / CELL) + 1):
		for j in range(floori(b.position.z / CELL), floori(b.end.z / CELL) + 1):
			r.append(Vector2i(i, j))
	return r


func _hold() -> void:
	var line: Array[int] = []
	for i in _things.size():
		var b: AABB = _things[i].box
		if maxf(b.size.x, b.size.z) > 60.0: # the land itself, hills, water
			_things[i].held = true
			_things[i].land = true
			_big.append(_things[i])
			continue
		for c in _cells_of(b):
			_cells.get_or_add(c, []).append(i)
		if _things[i].held:
			line.append(i)
	_spread(line)


func _spread(line: Array[int], mark := "held", as_what: Variant = true) -> Array[int]:
	var got: Array[int] = line.duplicate()
	while not line.is_empty():
		var i: int = line.pop_back()
		var b: AABB = (_things[i].box as AABB).grow(NEAR)
		for c in _cells_of(b):
			for j: int in _cells.get(c, []):
				if not _things[j].get(mark, false) and not _things[j].held and b.intersects(_things[j].box) and _touch(_things[i], _things[j]):
					_things[j][mark] = as_what
					line.append(j)
					got.append(j)
	return got


## Boxes that overlap may still hold air between them: look closer when one is big.
func _touch(a: Dictionary, b: Dictionary) -> bool:
	if maxf(a.box.size.length(), b.box.size.length()) < 1.2:
		return true
	return _strikes(a, b) or _strikes(b, a)


## Does a corner of a, or a line between two of them, meet what is drawn of b?
func _strikes(a: Dictionary, b: Dictionary) -> bool:
	if b.of < 0:
		return true
	var d := _drawn[b.of]
	var tm: TriangleMesh = d.tm
	var room: AABB = (b.box as AABB).grow(NEAR)
	var was: Vector3 = a.pts[-1]
	for p: Vector3 in a.pts:
		if room.intersects_segment(was, p):
			var hit := tm.intersect_segment(d.inv * was, d.inv * p)
			if hit and room.has_point(d.xf * hit.position):
				return true
		was = p
		if room.has_point(p):
			for o in [Vector3(0, NEAR, 0), Vector3(NEAR, 0, 0), Vector3(0, 0, NEAR)]:
				var hit := tm.intersect_segment(d.inv * (p - o), d.inv * (p + o))
				if hit and room.has_point(d.xf * hit.position):
					return true
	return false


func _clusters() -> Array[String]:
	var r: Array[String] = []
	for i in _things.size():
		var q := _things[i]
		if q.held or q.has("group"):
			continue
		q.group = i
		var one: Array[int] = [i]
		var all := _spread(one, "group", i)
		var box: AABB = q.box
		var low := q
		for j in all:
			box = box.merge(_things[j].box)
			if _things[j].gap < low.gap:
				low = _things[j]
		if low.at.y < SliceCountry.WATER and _lv.height_at(low.at.x, low.at.z) < SliceCountry.WATER - 0.5: # it floats on the sea
			continue
		if box.size.length() < 0.25 or low.gap < 0.0 or not _inside(low.at):
			continue
		if all.any(func(j): return _big.any(func(l): return (l.box as AABB).intersects(_things[j].box) and _strikes(_things[j], l))): # from the roof of a cave
			continue
		if not _under(low.at, 0.25, -0.02).is_empty(): # it rests on a slant the boxes do not know of
			continue
		r.append("%s: %.2f m over the ground at %.1f, %.1f, %.1f; %d pieces, %s big" % [_name(low.n), low.gap, low.at.x, low.at.y, low.at.z, all.size(), _size(box)])
	return r


func _buried() -> Array[String]:
	var tops := {}
	for q in _things:
		if q.has("land") or q.n is MultiMeshInstance3D:
			continue
		var b: AABB = q.box
		var o := _thing_of(q.n)
		var over := b.end.y - minf(_lv.height_at(b.get_center().x, b.get_center().z), minf(_lv.height_at(b.position.x, b.position.z), _lv.height_at(b.end.x, b.end.z)))
		tops[o] = maxf(tops.get(o, -INF), over)
	var r: Array[String] = []
	for o: Node in tops:
		if tops[o] < -0.05 and _inside(o.global_position):
			r.append("%s: its top %.2f m under the ground at %.1f, %.1f" % [_name(o), -tops[o], o.global_position.x, o.global_position.z])
	return r


## The highest thing below that its maker added to the level in one go.
func _thing_of(n: Node) -> Node:
	while n.get_parent() and n.get_parent() != _lv and n.get_parent().get_script() == null and n.get_parent() is Node3D:
		n = n.get_parent()
	return n


# ------------------------------------------------------------------ floors
## What is drawn under a point: the heights, from above to below, within `far` of it.
var _last := "" ## name of what the last look down met nearest


func _under(p: Vector3, far: float, up := 0.0) -> Array[float]:
	var r: Array[float] = []
	for d in _drawn:
		var b: AABB = d.box
		if p.x < b.position.x or p.x > b.end.x or p.z < b.position.z or p.z > b.end.z or p.y - far > b.end.y or p.y + up < b.position.y:
			continue
		var from: Vector3 = d.inv * (p + Vector3.UP * up)
		var hit: Dictionary = (d.tm as TriangleMesh).intersect_ray(from, (d.inv.basis * Vector3.DOWN).normalized())
		if hit:
			var y: float = (d.xf * (hit.position as Vector3)).y
			if y > p.y - far:
				if r.all(func(o): return absf(o - p.y) > absf(y - p.y)):
					_last = _name(d.n)
				r.append(y)
	return r


func _floors() -> Array[String]:
	var w := _lv.world
	var seen := {}
	var r: Array[String] = []
	var spots: Array[Vector3] = []
	var beasts: Array = _lv.find_children("*", "SliceWildlife", true, false).map(func(q): return q.global_position) # their backs breathe and move
	for b: SliceWorld.Box in w.boxes: # tops of everything he can stand on
		if beasts.any(func(q): return Vector2(q.x - b.c.x, q.z - b.c.y).length() < 1.0):
			continue
		if b.y1 > w.height(b.c.x, b.c.y) + 0.3:
			var n := mini(1 + int(maxf(b.h.x, b.h.y)), 5)
			for i in n:
				for j in n:
					var o: Vector2 = Vector2((i + 0.5) / n * 2.0 - 1.0, (j + 0.5) / n * 2.0 - 1.0) * b.h * 0.9
					o = o.rotated(-b.yaw)
					spots.append(Vector3(b.c.x + o.x, b.y1 + 0.3, b.c.y + o.y))
	for i in range(0, w.wide, 5): # and the land
		for j in range(0, w.deep, 5):
			var x := w.x0 + i + 0.37
			var z := w.z0 + j + 0.61
			spots.append(Vector3(x, w.height(x, z) + 0.3, z))
	for p in spots:
		if not _inside(p):
			continue
		var f := w.floor_at(p, 0.3, false)
		var y: float = f.y
		if absf(y - p.y) > 0.8 or w.in_pit(p.x, p.z) or w.over_river(p.x, p.z):
			continue
		var best := INF
		for up in [GAP, 1.2]: # first what lies at his soles, then whether they are inside something
			for h in _under(Vector3(p.x, y, p.z), 1.5, up):
				if absf(h - y) < absf(best):
					best = h - y
			if absf(best) <= GAP:
				break
		if absf(best) <= GAP or best > -SliceDrawn.DOWN and best < SliceDrawn.UP + (0.45 if absf(y - w.height(p.x, p.z)) < 0.05 else 0.0): # SliceSoles sets his feet right
			continue
		var on := "a solid"
		if absf(y - w.height(p.x, p.z)) < 0.05:
			if w.grad(p.x, p.z).length() > SliceWorld.STEEP: # he climbs there and does not stand
				continue
			on = "a boulder" if w.stony_at(p.x, p.z) else "the land"
		var k := "%s %d %d" % [on, roundi(p.x / 6.0), roundi(p.z / 6.0)]
		if seen.has(k):
			continue
		seen[k] = true
		r.append("on %s at %.1f, %.1f, %.1f: %s" % [on, p.x, y, p.z, "nothing drawn there" if best == INF else "drawn %.2f m %s" % [absf(best), "lower, he floats: " + _last if best < 0.0 else "higher, he sinks in: " + _last]])
	return r


func _feet() -> Array[String]:
	var r: Array[String] = []
	for a: Node in _lv.find_children("*", "Node3D", true, false):
		if not a is SliceActor or not a.is_visible_in_tree() or a.has_meta("hangs") or a.get_parent().has_meta("hangs"):
			continue
		var sk: Skeleton3D = a.get("skel")
		if sk == null or sk.find_bone("DEF-toe.L") < 0:
			continue
		var low := INF
		for b in ["DEF-toe.L", "DEF-toe.R"]:
			var i := sk.find_bone(b)
			low = minf(low, (sk.global_transform * sk.get_bone_global_pose(i)).origin.y - sk.get_bone_global_rest(i).origin.y * sk.global_basis.y.length())
		var o: Vector3 = a.global_position
		var f: float = _lv.world.floor_at(Vector3(o.x, low + 0.4, o.z), 0.3, true).y
		if a.anim and a.anim.current_animation.get_file().begins_with("Leap"):
			continue
		if a.global_basis.orthonormalized().y.y < 0.4: # he lies there, hurt or asleep
			continue
		if low - f > 0.15 or f - low > 0.15:
			r.append("%s (plays %s) %.2f m %s the floor at %.1f, %.1f, %.1f" % [_name(a), a.anim.current_animation if a.anim else "", absf(low - f), "over" if low > f else "under", o.x, o.y, o.z])
	return r


# ------------------------------------------------------------------ words
func _inside(p: Vector3) -> bool:
	var w := _lv.world
	return p.x > w.x0 + 2 and p.z > w.z0 + 2 and p.x < w.x0 + w.wide - 2 and p.z < w.z0 + w.deep - 2


func _size(b: AABB) -> String:
	return "%.1f x %.1f x %.1f m" % [b.size.x, b.size.y, b.size.z]


func _name(n: Node) -> String:
	var words: Array[String] = []
	while n and n != _lv and words.size() < 5:
		var s: Script = n.get_script()
		var one := String(n.name)
		if one.begins_with("@"):
			one = one.get_slice("@", 1)
		words.push_front(one + (" (%s)" % s.resource_path.get_file() if s else ""))
		n = n.get_parent()
	return " / ".join(words)
