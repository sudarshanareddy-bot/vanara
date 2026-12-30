class_name SliceLeaves
extends RefCounted
## The leaves of the trees: broad hanging clusters in place of stiff cards, light that lies on the crown as on one round thing, and what the wind has to know of each leaf.
## Used by SliceLevel._see_through when a tree is made ready; the moving itself is in foliage.gdshader and wind.gdshaderinc.

const PICTURES := "res://slice/assets/env/leaves/%s.png" ## painted by tools/paint_leaves.py
## Which trees get painted clusters. wide: of one cluster, against the card that hung there; hang: how far it hangs, 1 = straight down;
## bent: a cluster in two folds and not flat. The peepal also stands for the sal.
const KINDS := {
	"k_mango": {"picture": "mango", "wide": 1.12, "hang": 0.62, "bent": true, "tint": Color(0.62, 0.70, 0.55)},
	"k_banyan": {"picture": "banyan", "wide": 1.2, "hang": 0.5, "bent": false, "tint": Color(0.74, 0.72, 0.5)},
	"k_peepal": {"picture": "peepal", "wide": 1.0, "hang": 0.75, "bent": false, "tint": Color(0.72, 0.76, 0.55)},
}


## Another set of leaves in the places of the old ones: from each hangs one painted cluster, out and down.
static func hung(arrays: Array, kind: String, seed_ := 1) -> Array:
	var k: Dictionary = KINDS[kind]
	var vs: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var root := islands(vs.size(), arrays[Mesh.ARRAY_INDEX])
	var lo := {}
	var hi := {}
	var box := AABB(vs[0], Vector3.ZERO)
	for i in vs.size():
		var r := root[i]
		lo[r] = vs[i].min(lo.get(r, vs[i]))
		hi[r] = vs[i].max(hi.get(r, vs[i]))
		box = box.expand(vs[i])
	var heart := _heart(box)
	var luck := RandomNumberGenerator.new()
	luck.seed = seed_
	var v := PackedVector3Array()
	var n := PackedVector3Array()
	var t := PackedFloat32Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var ix := PackedInt32Array()
	var rows := 3 if k.bent else 2
	for r in lo:
		var mid: Vector3 = (lo[r] + hi[r]) * 0.5
		var size: float = (hi[r] - lo[r]).length() * 0.72 * k.wide * luck.randf_range(0.85, 1.12)
		var out := mid - heart
		out.y *= 0.35
		out = (out.normalized() + Vector3(luck.randf_range(-1, 1), 0, luck.randf_range(-1, 1)) * 0.55).normalized()
		var flat := Vector3(out.x, 0, out.z).normalized() if Vector2(out.x, out.z).length() > 0.05 else Vector3(1, 0, 0)
		var down: Vector3 = (flat * (1.0 - k.hang) + Vector3.DOWN * k.hang * luck.randf_range(0.7, 1.2)).normalized()
		var side: Vector3 = down.cross(Vector3.UP).normalized().rotated(down, luck.randf_range(-0.6, 0.6))
		var at: Vector3 = mid - down * size * 0.5
		var first := v.size()
		var flip := luck.randf() < 0.5
		for q in rows:
			var f := float(q) / (rows - 1)
			for s in 2:
				v.append(at + side * (s - 0.5) * size)
				n.append(Vector3.UP)
				t.append_array([side.x, side.y, side.z, 1.0])
				uv.append(Vector2(1.0 - s if flip else float(s), f))
				uv2.append(Vector2(0, f))
			at += down * size / (rows - 1)
			down = (down + Vector3.DOWN * 0.45).normalized()
			if q > 0:
				var a := first + q * 2 - 2
				ix.append_array([a, a + 1, a + 3, a, a + 3, a + 2])
	var made := []
	made.resize(Mesh.ARRAY_MAX)
	made[Mesh.ARRAY_VERTEX] = v
	made[Mesh.ARRAY_NORMAL] = n
	made[Mesh.ARRAY_TANGENT] = t
	made[Mesh.ARRAY_TEX_UV] = uv
	made[Mesh.ARRAY_TEX_UV2] = uv2
	made[Mesh.ARRAY_INDEX] = ix
	return made


## Turns the light on a crown soft: every leaf faces away from the heart of the tree, more or less, and is darker the
## deeper it hangs. mids: the middle of the leaf each corner belongs to (four numbers a corner).
static func soften(arrays: Array, mids: PackedFloat32Array) -> void:
	var vs: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var ns: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var box := AABB(vs[0], Vector3.ZERO)
	for p in vs:
		box = box.expand(p)
	var heart := _heart(box)
	var half := (box.size * 0.5).max(Vector3.ONE * 0.1)
	var known: bool = arrays[Mesh.ARRAY_TEX_UV2] != null and not (arrays[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).is_empty()
	var uv2: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV2] if known else PackedVector2Array()
	uv2.resize(vs.size())
	for i in vs.size():
		var mid := Vector3(mids[i * 4], mids[i * 4 + 1], mids[i * 4 + 2])
		var out := (vs[i] - heart) / half
		var way := (out.normalized() + (vs[i] - mid).normalized() * 0.35 + Vector3(0, 0.25, 0)).normalized()
		ns[i] = way if known else (way * 0.75 + ns[i] * (0.25 if ns[i].dot(way) > 0.0 else -0.25)).normalized()
		var skin := smoothstep(0.35, 0.95, ((mid - box.get_center()) / half).length())
		uv2[i].x = clampf(skin * 0.75 + 0.25 * (vs[i].y - box.position.y) / maxf(box.size.y, 0.1), 0.0, 1.0)
		if not known: # it hangs on where it is nearest to the tree
			var off := mid - heart
			off = off.normalized() if off.length() > 0.05 else Vector3.UP
			uv2[i].y = clampf(0.5 + (vs[i] - mid).dot(off) / 0.9, 0.0, 1.0)
	arrays[Mesh.ARRAY_NORMAL] = ns
	arrays[Mesh.ARRAY_TEX_UV2] = uv2


## For every corner of the solid wood: the middle of the limb beside it, and how high that is above the foot.
## pts: the limbs as measured, [x, y, z, thick, parent], in the space of the mesh.
static func marrow(vs: PackedVector3Array, pts: Array, into: Transform3D) -> PackedFloat32Array:
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	for p in pts:
		if int(p[4]) >= 0:
			var q: Array = pts[int(p[4])]
			a.append(into * Vector3(q[0], q[1], q[2]))
			b.append(into * Vector3(p[0], p[1], p[2]))
	var foot := (into * Vector3(pts[0][0], pts[0][1], pts[0][2])).y
	var near := {} # cell -> the few limbs that can be nearest to anything in it
	const CELL := 0.5
	var out := PackedFloat32Array()
	out.resize(vs.size() * 4)
	for i in vs.size():
		var v := vs[i]
		var key := Vector3i((v / CELL).floor())
		if not near.has(key):
			var c := (Vector3(key) + Vector3.ONE * 0.5) * CELL
			var far := []
			var least := INF
			for s in a.size():
				var d := Geometry3D.get_closest_point_to_segment(c, a[s], b[s]).distance_to(c)
				far.append(d)
				least = minf(least, d)
			near[key] = range(a.size()).filter(func(s): return far[s] <= least + CELL * 1.75)
		var best := v
		var most := INF
		for s in near[key]:
			var q := Geometry3D.get_closest_point_to_segment(v, a[s], b[s])
			var d := q.distance_squared_to(v)
			if d < most:
				most = d
				best = q
		out[i * 4] = best.x
		out[i * 4 + 1] = best.y
		out[i * 4 + 2] = best.z
		out[i * 4 + 3] = best.y - foot
	return out


## Which corners hang together: for each the number of one of them that stands for all.
static func islands(count: int, ix: PackedInt32Array) -> PackedInt32Array:
	var root := PackedInt32Array(range(count))
	for i in range(0, ix.size(), 3):
		var a := ix[i]
		while root[a] != a:
			root[a] = root[root[a]]
			a = root[a]
		for k in [1, 2]:
			var b := ix[i + k]
			while root[b] != b:
				root[b] = root[root[b]]
				b = root[b]
			root[b] = a
	for i in count:
		var a := i
		while root[a] != a:
			a = root[a]
		root[i] = a
	return root


static func _heart(box: AABB) -> Vector3:
	return box.get_center() - Vector3(0, box.size.y * 0.22, 0)
