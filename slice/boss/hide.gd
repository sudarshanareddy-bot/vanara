class_name SliceHide
extends RefCounted
## The skin of a giant as a ground to climb on. Every part (a forearm, the back,
## the head) is a tube round one bone: how far the skin is from the bone was
## measured once on his mesh, so that a grip on it rides with him whatever he does.
## A place on him is [part, t, a]: how far along the bone, and the angle round it.

const TS := 14
const AS := 28

## part -> the bone it rides on, bones whose skin belongs to it, and which part
## follows where t runs out at its low and its high end
const MAN := {
	"hand": ["DEF-hand.R", ["DEF-hand.R", "DEF-palm", "DEF-f_", "DEF-thumb"], "forearm", ""],
	"forearm": ["DEF-forearm.R", ["DEF-forearm.R"], "arm", "hand"],
	"arm": ["DEF-upper_arm.R", ["DEF-upper_arm.R"], "back", "forearm"],
	"back": ["DEF-spine.003", ["DEF-spine.001", "DEF-spine.002", "DEF-spine.003", "DEF-shoulder.L", "DEF-shoulder.R", "DEF-breast"], "", "head"],
	"head": ["DEF-head", ["DEF-head", "DEF-neck"], "back", ""],
}

var skel: Skeleton3D
var beast: SliceBeast
var parts := {} ## name -> {bone, lo, hi, r: PackedFloat32Array, low, high}


static func of(s: Skeleton3D) -> SliceHide:
	var h := SliceHide.new()
	h.skel = s
	h._measure()
	return h


static func of_beast(b: SliceBeast) -> SliceHide:
	var h := SliceHide.new()
	h.beast = b
	h.parts = {"neck": {"lo": 7.0, "hi": SliceBeast.RINGS - 0.6, "low": "", "high": "head"}, "head": {"lo": -1.3, "hi": 3.2, "low": "neck", "high": ""}}
	return h


func _measure() -> void:
	var owner_of := {}
	for part: String in MAN:
		var base := skel.find_bone(MAN[part][0])
		parts[part] = {"bone": base, "lo": INF, "hi": -INF, "low": MAN[part][2], "high": MAN[part][3], "pts": PackedVector3Array()}
		for i in skel.get_bone_count():
			var n := skel.get_bone_name(i)
			for w: String in MAN[part][1]:
				if n.begins_with(w) and (n == w or not w.ends_with(".R")) and (part != "hand" or n.ends_with(".R") or n.contains(".R.")):
					owner_of[i] = part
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
			for i in range(0, vs.size(), 2):
				var best := 0
				for k in per:
					if ws[i * per + k] > ws[i * per + best]:
						best = k
				var bind := bs[i * per + best]
				var bone: int = bone_of[bind]
				if not owner_of.has(bone):
					continue
				var part: Dictionary = parts[owner_of[bone]]
				var p := m.skin.get_bind_pose(bind) * vs[i]
				if bone != part.bone:
					p = skel.get_bone_global_rest(part.bone).affine_inverse() * skel.get_bone_global_rest(bone) * p
				part.pts.append(p)
	for part: Dictionary in parts.values():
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
		for p: Vector3 in part.pts:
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
	if nt < d.lo and d.low != "" or nt > d.hi and d.high != "":
		var other: String = d.low if nt < d.lo else d.high
		var f := find(other, spot(part, clampf(nt, d.lo, d.hi), na))
		return [other, f.x, f.y]
	return [part, clampf(nt, d.lo, d.hi - (d.hi - d.lo) * (0.12 if d.high == "" else 0.0)), na]
