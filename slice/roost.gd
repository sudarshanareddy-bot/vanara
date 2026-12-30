class_name SliceRoost
extends RefCounted
## The branch he sits on. The drawn trees end in leaves half a metre to three metres above their last
## wood; so from the highest branch end one more bough grows up into the crown and forks there. On the
## fork he squats, with the balls of his feet and one hand on the bark (grip).

const SIDES := 9
const FORKS := [0.35, 1.75, 2.95, 4.75] ## which way the arms of the fork go, uneven as in a real tree
const LONG := [0.72, 0.58, 0.80, 0.62] ## and how far, metres on a tree nine metres high
const THICK := 0.075
const PALMS := ["k_palm", "k_arecanut1", "k_arecanut2", "k_arecanut3"]


## For one kind of tree, in the space of its wood: {"mesh", "top": where his soles are, "arms": [ends], "thick"}.
## `pts`: its limbs (_wood); `crown`: measure_crown; `u`: a metre there, on a tree of the usual height.
static func make(kind: String, pts: Array, crown: Dictionary, u: float, bark: Material) -> Dictionary:
	var parent := {}
	for p in pts:
		parent[int(p[4])] = true
	var tip := -1
	var least := INF
	var leaf: Vector3 = crown.top
	for i in pts.size():
		if parent.has(i) or pts[i][4] < 0:
			continue
		var v := Vector3(pts[i][0], pts[i][1], pts[i][2])
		var cost := (leaf.y - v.y) + Vector2(v.x - leaf.x, v.z - leaf.z).length() * 0.9
		if cost < least:
			least = cost
			tip = i
	if tip < 0:
		return {}
	var from := Vector3(pts[tip][0], pts[tip][1], pts[tip][2])
	var before: Array = pts[int(pts[tip][4])]
	var way := (from - Vector3(before[0], before[1], before[2])).normalized()
	var palm := kind in PALMS
	var seat := from.lerp(leaf, 0.5) if not palm else from
	seat.y = from.y + minf((leaf.y - from.y) * 0.35, 0.7 * u) if palm else top_at(crown, seat) - 0.42 * u
	seat.y = maxf(seat.y, from.y + 0.12 * u)
	var r0 := maxf(float(pts[tip][3]) * 0.92, THICK * u)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# up from the branch, first the way it was growing, then upright
	var high := seat.y - from.y
	var stem := Curve3D.new()
	var root := from - way * minf(0.35 * u, from.distance_to(Vector3(before[0], before[1], before[2])) * 0.5)
	stem.add_point(root, Vector3.ZERO, way * (from.distance_to(root) + high * 0.28))
	stem.add_point(seat - Vector3(0, THICK * u, 0), Vector3(0.12, -0.45, -0.08) * high, Vector3.ZERO)
	_tube(st, stem, r0, THICK * u * 1.25, u)
	var ends: Array[Vector3] = []
	for i in FORKS.size():
		var out: Vector3 = Vector3(sin(FORKS[i]), 0, cos(FORKS[i])) * float(LONG[i]) * u * (0.62 if palm else 1.0)
		var arm := Curve3D.new()
		var mid := seat - Vector3(0, THICK * u, 0)
		arm.add_point(mid - out * 0.06, Vector3.ZERO, out * 0.4)
		arm.add_point(mid + out + Vector3(0, 0.10 * u, 0), -out * 0.35 - Vector3(0, 0.02 * u, 0), out * 0.4 + Vector3(0, 0.2 * u, 0))
		arm.add_point(mid + out * 1.55 + Vector3(0, 0.42 * u, 0), -out * 0.15 - Vector3(0, 0.16 * u, 0), Vector3.ZERO)
		_tube(st, arm, THICK * u, 0.016 * u, u)
		ends.append(mid + out + Vector3(0, (0.10 + THICK) * u, 0))
	st.index()
	st.generate_tangents()
	var mesh := st.commit()
	mesh.surface_set_material(0, bark)
	return {"mesh": mesh, "top": seat, "arms": ends, "thick": THICK * u}


## How high the leaves reach over this spot of the crown.
static func top_at(crown: Dictionary, p: Vector3) -> float:
	var c: float = crown.cell
	var sum := 0.0
	var n := 0
	for i in [-1, 0, 1]:
		for j in [-1, 0, 1]:
			var h: float = crown.tops.get(Vector2i(roundi(p.x / c) + i, roundi(p.z / c) + j), 0.0)
			if h > 0.0:
				sum += h
				n += 1
	return sum / n if n > 4 else crown.top.y


static func _tube(st: SurfaceTool, way: Curve3D, r0: float, r1: float, u: float) -> void:
	var long := way.get_baked_length()
	var rings := clampi(roundi(long / (0.12 * u)), 5, 26)
	var side := Vector3.RIGHT
	var last := []
	for i in rings + 1:
		var k := float(i) / rings
		var at := way.sample_baked(long * k, true)
		var on := (way.sample_baked(minf(long * k + 0.02 * u, long), true) - way.sample_baked(maxf(long * k - 0.02 * u, 0.0), true)).normalized()
		side = (side - on * side.dot(on)).normalized()
		var over := on.cross(side)
		var r := lerpf(r0, r1, k) * (1.0 + 0.09 * sin(k * long / u * 7.0 + r0 * 40.0)) # no turned pole: knots and hollows
		var ring := []
		for s in SIDES + 1:
			var a := TAU * s / SIDES
			var n := side * cos(a) + over * sin(a)
			ring.append([at + n * r * (1.0 + 0.07 * sin(a * 3.0 + k * 9.0)), n, Vector2(float(s) / SIDES, long * k / u * 0.7)])
		if i > 0:
			for s in SIDES:
				for q in [last[s], ring[s], ring[s + 1], last[s], ring[s + 1], last[s + 1]]: # Godot's front is clockwise
					st.set_normal(q[1])
					st.set_uv(q[2])
					st.add_vertex(q[0])
		last = ring


## The point on the fork nearest to where a foot or hand would come down: [point on the bark, along it].
static func hold(p: SliceWorld.Perch, want: Vector3) -> Array:
	var best := [p.top, Vector3.FORWARD]
	var least := INF
	for e in p.arms:
		var q := Geometry3D.get_closest_point_to_segment(want, p.top, e)
		var far := q.distance_to(want)
		if far < least:
			least = far
			best = [q, ((e as Vector3) - p.top).normalized()]
	return best


## Balls of the feet and the free hand on the bark, while he sits.
static func grip(h: SliceHero, firm: float) -> void:
	var p := h.mover.perch
	if p == null or h.look == null or h.bird != null:
		return
	var sag := h.position - p.top # the crown gives, and he with it
	var b := Basis(Vector3.UP, h.facing)
	var limbs := SliceLimbs.on(h.skel)
	if p.arms.is_empty(): # the broken end of a bare trunk: both feet close together on it, the hand on its edge
		var r := clampf(p.limb.rb if p.limb else 0.1, 0.05, 0.2)
		limbs.aim("foot.L", p.top + sag + b * Vector3(maxf(r * 0.6, 0.06) - 0.07, 0.185, 0.02 - 0.09), firm, b * Vector3(0.62, 1.0, 0.55))
		limbs.aim("foot.R", p.top + sag + b * Vector3(0.05 - maxf(r * 0.6, 0.06), 0.195, -0.02 - 0.06), firm, b * Vector3(-0.62, 1.0, 0.55))
		if not h.weapon in ["bow", "sling", "tree"]:
			limbs.aim("hand.L", p.top + sag + b * Vector3(0.02, 0.05, r * 0.7 + 0.06), firm, b * Vector3(1.0, 0.1, -0.4), b * Vector3(0, 0.7, 0.7), b * Vector3(0, -0.7, 0.7), 0.6)
		return
	for s in [["foot.L", Vector3(0.23, 0, 0.22), Vector3(0.07, -0.17, 0.09)], ["foot.R", Vector3(-0.21, 0, 0.10), Vector3(-0.05, -0.18, 0.06)]]:
		# the clip has the heels up and the toes spread: only the place is new
		var at: Vector3 = hold(p, p.top + b * (s[1] as Vector3))[0]
		limbs.aim(s[0], at + sag + Vector3.UP * 0.015 - b * (s[2] as Vector3), firm, b * Vector3(signf(s[1].x) * 0.62, 1.0, 0.55))
	if h.weapon in ["bow", "sling", "tree"]:
		return
	# fingertips on the bark in front of him, the palm raised: his arm is not longer
	var on: Vector3 = hold(p, p.top + b * Vector3(0.06, 0, 0.36))[0]
	limbs.aim("hand.L", on + sag + Vector3.UP * 0.07, firm, b * Vector3(1.0, 0.1, -0.4), b * Vector3(0, 0.7, 0.7), b * Vector3(0, -0.7, 0.7), 0.3)
