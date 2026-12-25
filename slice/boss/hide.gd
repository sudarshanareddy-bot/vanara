class_name SliceHide
extends RefCounted
## The skin of a giant as a ground to climb on. Every part (a forearm, the back,
## the head) is a tube round one bone: how far the skin is from the bone was
## measured once on his mesh, so that a grip on it rides with him whatever he does.
## A place on him is [part, t, a]: how far along the bone, and the angle round it.

const TS := 20
const AS := 36

## part -> the bone it rides on, bones whose skin belongs to it, and the parts
## that follow where t runs out at its low and its high end. The right side has
## the plain names; "L" is his left.
static var MAN := _man()


static func _man() -> Dictionary:
	var m := {
		"back": ["DEF-spine.003", ["DEF-spine.001", "DEF-spine.002", "DEF-spine.003", "DEF-shoulder.L", "DEF-shoulder.R", "DEF-breast"], ["waist"], ["head"]],
		"head": ["DEF-head", ["DEF-head", "DEF-neck"], ["back"], []],
		"waist": ["DEF-hips", ["DEF-hips", "DEF-pelvis"], ["thigh", "thighL"], ["back"]],
	}
	for s: String in ["", "L"]:
		var e := ".L" if s == "L" else ".R"
		m["hand" + s] = ["DEF-hand" + e, ["DEF-hand", "DEF-palm", "DEF-f_", "DEF-thumb"], ["forearm" + s], []]
		m["forearm" + s] = ["DEF-forearm" + e, ["DEF-forearm"], ["arm" + s], ["hand" + s]]
		m["arm" + s] = ["DEF-upper_arm" + e, ["DEF-upper_arm"], ["back"], ["forearm" + s]]
		m["thigh" + s] = ["DEF-thigh" + e, ["DEF-thigh"], ["waist"], ["shin" + s]]
		m["shin" + s] = ["DEF-shin" + e, ["DEF-shin"], ["thigh" + s], []]
	for s: String in ["f", "b"]: # the long cloth before and behind him: nobody climbs it, but it can hide somebody
		for i in 3:
			m["cloth_%s%d" % [s, i]] = ["cloth_%s.0%d" % [s, i + 1], ["cloth_%s.0%d" % [s, i + 1]], [], []]
	return m


## Which part a bone's skin belongs to, or "".
static func _part_of(bone: String) -> String:
	for part: String in MAN:
		var base: String = MAN[part][0]
		var side := base.right(2) if base.ends_with(".L") or base.ends_with(".R") else ""
		for w: String in MAN[part][1]:
			if side != "" and bone.begins_with(w) and (bone.ends_with(side) or bone.contains(side + ".")) or side == "" and (bone == w or w == "DEF-breast" and bone.begins_with(w) or w == "DEF-pelvis" and bone.begins_with(w)):
				return part
	return ""


var skel: Skeleton3D
var beast: SliceBeast
var parts := {} ## name -> {bone, lo, hi, r: PackedFloat32Array, low, high}


static var _known := {} ## a body is measured once in a sitting: it takes a tenth of a second


static func of(s: Skeleton3D) -> SliceHide:
	var h := SliceHide.new()
	h.skel = s
	var key := "%d %s" % [s.get_bone_count(), s.get_bone_global_rest(0)]
	for m: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		if m.skin and m.mesh is ArrayMesh and m.visible:
			key += " %d" % m.mesh.get_instance_id()
	if not _known.has(key):
		h._measure()
		_known[key] = h.parts
	h.parts = _known[key].duplicate(true)
	return h


static func of_beast(b: SliceBeast) -> SliceHide:
	var h := SliceHide.new()
	h.beast = b
	h.parts = {"neck": {"lo": 7.0, "hi": SliceBeast.RINGS - 0.6, "low": [], "high": ["head"]}, "head": {"lo": -1.3, "hi": 3.2, "low": ["neck"], "high": []}}
	return h


func _measure() -> void:
	var owner_of := {}
	for part: String in MAN:
		var base := skel.find_bone(MAN[part][0])
		if base < 0:
			continue
		parts[part] = {"bone": base, "lo": INF, "hi": -INF, "low": MAN[part][2], "high": MAN[part][3], "pts": PackedVector3Array(), "tris": PackedVector3Array(), "climbs": not part.begins_with("cloth")}
	for i in skel.get_bone_count():
		var whose := _part_of(skel.get_bone_name(i))
		if whose != "":
			owner_of[i] = whose
	for m: MeshInstance3D in skel.find_children("*", "MeshInstance3D", true, false):
		if m.skin == null or not m.mesh is ArrayMesh or not m.visible:
			continue
		var bone_of := []
		for b in m.skin.get_bind_count():
			var bn := m.skin.get_bind_name(b)
			bone_of.append(skel.find_bone(bn) if bn != "" else m.skin.get_bind_bone(b))
		for s in m.mesh.get_surface_count():
			var arr: Array = m.mesh.surface_get_arrays(s)
			var vs: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var bs: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var ws: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			if bs.is_empty():
				continue
			var per := bs.size() / vs.size()
			var fine := vs.size() < 40000 # a body of few planes is measured plane by plane
			var of_: PackedInt32Array = []
			var at_: PackedVector3Array = []
			for i in range(0, vs.size(), 1 if fine else 2):
				var best := 0
				for k in per:
					if ws[i * per + k] > ws[i * per + best]:
						best = k
				var bind := bs[i * per + best]
				var bone: int = bone_of[bind]
				var p := skel.get_bone_global_rest(bone) * (m.skin.get_bind_pose(bind) * vs[i])
				if fine:
					of_.append(bone)
					at_.append(p)
				if owner_of.has(bone):
					var part: Dictionary = parts[owner_of[bone]]
					part.pts.append(skel.get_bone_global_rest(part.bone).affine_inverse() * p)
			if not fine:
				continue
			var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array(range(vs.size()))
			for i in range(0, ix.size() - 2, 3):
				var done := []
				for k in 3:
					var whose: String = owner_of.get(of_[ix[i + k]], "")
					if whose != "" and not whose in done:
						done.append(whose)
						var back: Transform3D = skel.get_bone_global_rest(parts[whose].bone).affine_inverse()
						for q in 3:
							parts[whose].tris.append(back * at_[ix[i + q]])
	for part: Dictionary in parts.values():
		if part.pts.is_empty():
			part.lo = 0.0
			part.hi = 0.1
			part.r = PackedFloat32Array()
			part.r.resize(TS * AS)
			part.climbs = false
			continue
		var ys := []
		for p: Vector3 in part.pts:
			ys.append(p.y)
		ys.sort()
		if ys.is_empty():
			ys = [0.0, 0.1]
		part.lo = ys[int(ys.size() * 0.02)]
		part.hi = ys[int((ys.size() - 1) * 0.98)]
		var r := PackedFloat32Array()
		r.resize(TS * AS)
		_by_planes(part, r)
		for p: Vector3 in part.pts if part.tris.is_empty() else PackedVector3Array():
			var ti := clampi(int((p.y - part.lo) / maxf(part.hi - part.lo, 0.001) * TS), 0, TS - 1)
			var ai := posmod(int(floor(atan2(p.z, p.x) / TAU * AS + 0.5)), AS)
			r[ti * AS + ai] = maxf(r[ti * AS + ai], Vector2(p.x, p.z).length())
		# gaps are filled from their neighbours, then everything is made smooth
		for turn in 8:
			var q := r.duplicate()
			for i in TS:
				for j in AS:
					var sum := 0.0
					var n := 0
					for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
						var v := r[clampi(i + d.x, 0, TS - 1) * AS + posmod(j + d.y, AS)]
						if v > 0.0:
							sum += v
							n += 1
					if n > 0:
						var mean := sum / n
						q[i * AS + j] = mean if r[i * AS + j] <= 0.0 else (lerpf(r[i * AS + j], maxf(mean, r[i * AS + j] * 0.9), 0.5) if turn >= 6 else r[i * AS + j])
			r = q
		part.r = r
		part.erase("pts")
		part.erase("tris")


## Each plane tells how far the skin is from the bone in the directions it covers.
func _by_planes(part: Dictionary, r: PackedFloat32Array) -> void:
	var tall: float = maxf(part.hi - part.lo, 0.001)
	var tris: PackedVector3Array = part.tris
	for n in range(0, tris.size(), 3):
		var a := tris[n]
		var b := tris[n + 1]
		var c := tris[n + 2]
		var over := (b - a).cross(c - a)
		var turn := over.dot(a)
		var i0 := maxi(0, ceili((minf(a.y, minf(b.y, c.y)) - part.lo) / tall * TS - 0.5))
		var i1 := mini(TS - 1, floori((maxf(a.y, maxf(b.y, c.y)) - part.lo) / tall * TS - 0.5))
		if i1 < i0:
			continue
		var aa := atan2(a.z, a.x)
		var ab := angle_difference(aa, atan2(b.z, b.x))
		var ac := angle_difference(aa, atan2(c.z, c.x))
		var from := minf(0.0, minf(ab, ac))
		var to := maxf(0.0, maxf(ab, ac))
		if to - from > PI * 0.95: # it lies across the bone
			from = -PI
			to = PI
		for i in range(i0, i1 + 1):
			var core := Vector3(0, part.lo + (i + 0.5) / TS * tall, 0)
			for j in range(ceili((aa + from) / TAU * AS), floori((aa + to) / TAU * AS) + 1):
				var way := Vector3(cos(TAU * j / AS), 0, sin(TAU * j / AS))
				var down := over.dot(way)
				if absf(down) < 0.0000001:
					continue
				var far := (turn - over.dot(core)) / down
				var cell := i * AS + posmod(j, AS)
				if far <= r[cell]:
					continue
				var q := core + way * far
				if (b - a).cross(q - a).dot(over) >= 0.0 and (c - b).cross(q - b).dot(over) >= 0.0 and (a - c).cross(q - c).dot(over) >= 0.0:
					r[cell] = far


func _frame(part: String) -> Transform3D:
	return skel.global_transform * skel.get_bone_global_pose(parts[part].bone)


func _radius(part: String, t: float, a: float) -> float:
	var d: Dictionary = parts[part]
	var x := clampf((t - d.lo) / maxf(d.hi - d.lo, 0.001) * TS - 0.5, 0.0, TS - 1.001)
	var y := fposmod(a / TAU * AS, AS)
	var i := int(x)
	var j := int(y)
	var r: PackedFloat32Array = d.r
	var one := lerpf(r[i * AS + j % AS], r[i * AS + (j + 1) % AS], y - j)
	var two := lerpf(r[(i + 1) * AS + j % AS], r[(i + 1) * AS + (j + 1) % AS], y - j)
	return lerpf(one, two, x - i)


## Whether a point lies within a part, or nearer to it than `more` metres.
func holds(part: String, p: Vector3, more := 0.0) -> bool:
	var d: Dictionary = parts[part]
	var x := _frame(part)
	var l := x.affine_inverse() * p
	return l.y > d.lo and l.y < d.hi and Vector2(l.x, l.z).length() < _radius(part, l.y, atan2(l.z, l.x)) + more / x.basis.y.length()


## How deep a point lies under the skin of these parts, in metres; below zero
## it is outside, and says how far.
func depth(some: Array, p: Vector3) -> float:
	var most := -9.0
	if beast:
		return most
	for part: String in some:
		var d: Dictionary = parts[part]
		var x := _frame(part)
		var l := x.affine_inverse() * p
		if l.y < d.lo or l.y > d.hi:
			continue
		var flat := Vector2(l.x, l.z).length()
		most = maxf(most, (_radius(part, l.y, atan2(l.z, l.x)) - flat) * x.basis.y.length())
	return most


## The skin at a place on him, in the world.
func spot(part: String, t: float, a: float) -> Vector3:
	if beast:
		return beast.skin(part, t, a)
	var r := _radius(part, t, a)
	return _frame(part) * Vector3(cos(a) * r, t, sin(a) * r)


## The way out of his skin there.
func out(part: String, t: float, a: float) -> Vector3:
	var p := spot(part, t, a)
	var core := beast.core(part, t) if beast else _frame(part) * Vector3(0, t, 0)
	var ed: float = 0.4 if beast else (parts[part].hi - parts[part].lo) * 0.1
	var n := (spot(part, t + ed, a) - spot(part, t - ed, a)).cross(spot(part, t, a + 0.35) - spot(part, t, a - 0.35)).normalized()
	var round_ := (p - core).normalized()
	if n.dot(round_) < 0.0:
		n = -n
	return (n * 0.6 + round_ * 0.4).normalized()


## The nearest place on a part, seen from the world.
func find(part: String, p: Vector3) -> Vector2:
	var d: Dictionary = parts[part]
	if beast:
		return beast.find(part, p, d.lo, d.hi)
	var l := _frame(part).affine_inverse() * p
	return Vector2(clampf(l.y, d.lo, d.hi), atan2(l.z, l.x))


## The angle that looks a certain way when he stands at rest (+z is his front).
func angle(part: String, way: Vector3) -> float:
	if beast:
		return PI * 0.5
	var l := skel.get_bone_global_rest(parts[part].bone).basis.inverse() * way
	return atan2(l.z, l.x)


## One step over his skin: `by` in metres, in the world. Returns the new place.
func step(at: Array, by: Vector3) -> Array:
	var part: String = at[0]
	var t: float = at[1]
	var a: float = at[2]
	var d: Dictionary = parts[part]
	var ed := 0.2 if beast else 0.01
	var et := (spot(part, t + ed, a) - spot(part, t - ed, a)) / (2.0 * ed)
	var ea := (spot(part, t, a + 0.1) - spot(part, t, a - 0.1)) / 0.2
	var nt := t + by.dot(et) / maxf(et.length_squared(), 0.0001)
	var na := a + by.dot(ea) / maxf(ea.length_squared(), 0.0001)
	var on: Array = d.low if nt < d.lo else d.high if nt > d.hi else []
	if not on.is_empty():
		return next_to(on, spot(part, clampf(nt, d.lo, d.hi), na))
	return outer([part, clampf(nt, d.lo, d.hi - (d.hi - d.lo) * (0.12 if d.high.is_empty() else 0.0)), _off_the_inside(part, na, by.length() / maxf(ea.length(), 0.01))])


## Between his legs there is no room to climb and nothing to see: whoever comes
## there is led round to the front or the back of the leg while he moves.
const INSIDE := 1.25 ## radians to each side of the line that looks at the other leg

func _off_the_inside(part: String, a: float, far: float) -> float:
	if beast or not part in ["thigh", "thighL", "shin", "shinL"]:
		return a
	var off := wrapf(a - angle(part, Vector3.LEFT if part.ends_with("L") else Vector3.RIGHT), -PI, PI)
	var gap := INSIDE - absf(off)
	return a if gap <= 0.0 else a + (1.0 if off >= 0.0 else -1.0) * minf(gap, 0.02 + far * 1.4)


## Where a skirt or a belt covers the leg, the place lies on that: never beneath it.
func outer(at: Array) -> Array:
	if beast:
		return at
	var p := spot(at[0], at[1], at[2])
	for part: String in near(at[0]):
		var d: Dictionary = parts[part]
		var l := _frame(part).affine_inverse() * p
		var a := atan2(l.z, l.x)
		if l.y > d.lo and l.y < d.hi and Vector2(l.x, l.z).length() < _radius(part, l.y, a) * 0.96:
			return [part, l.y, a]
	return at


## The place on one of these parts that lies nearest to p.
func next_to(some: Array, p: Vector3) -> Array:
	var best := []
	var least := INF
	for part: String in some:
		var f := find(part, p)
		var far := spot(part, f.x, f.y).distance_to(p)
		if far < least:
			least = far
			best = [part, f.x, f.y]
	return best


## The parts that touch this one. The arms grow out of his back.
func near(part: String) -> Array:
	return parts[part].low + parts[part].high + (["arm", "armL"] if part == "back" and parts.has("arm") else [])


## Which part comes after `from` on the way to `to`.
func toward(from: String, to: String) -> String:
	var came := {to: ""}
	var list := [to]
	while not list.is_empty():
		var x: String = list.pop_front()
		if x == from:
			return came[x]
		for y: String in near(x):
			if not came.has(y):
				came[y] = x
				list.append(y)
	return to


## The way over his skin from a place to another one, as a direction in the world.
func way(at: Array, to: Array) -> Vector3:
	var part: String = at[0]
	var t: float = at[1]
	var a: float = at[2]
	var d: Dictionary = parts[part]
	var ed := 0.2 if beast else 0.01
	var et := (spot(part, t + ed, a) - spot(part, t - ed, a)) / (2.0 * ed)
	var ea := (spot(part, t, a + 0.1) - spot(part, t, a - 0.1)) / 0.2
	if to[0] == part:
		return et * (to[1] - t) + ea * wrapf(to[2] - a, -PI, PI)
	var next := toward(part, to[0])
	if not next in d.low and not next in d.high: # out along the shoulder
		var far: Dictionary = parts[next]
		return (spot(next, lerpf(far.lo, far.hi, 0.2), to[2]) - spot(part, t, a))
	return et.normalized() * (-1.0 if next in d.low else 1.0)
