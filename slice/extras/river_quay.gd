extends SliceExtra
## Stone quays, old weirs and piers in the river: masonry one can stand and fight on, sheer into the water.
## quays: [{"s", "l": [from, to] across the river (right is +), "half": metres up and down the river, "y": its top,
##   "posts": true, carved posts at its corners}]. All of it is square to the river at s.
## isles: [{"s", "l", "r", "y"}]: earth and grass that stand in the river.

const ONE := {"s": 0.0, "l": [-10, -5], "half": 4.0, "y": 0.0, "posts": false}
var _all: Array = []


func first() -> Dictionary:
	return {"quays": [], "isles": []}


func shape(w: SliceWorld) -> void:
	var way := SliceRiverWay.of(w.plan)
	var row := w.wide + 1
	for q in d.isles: # natural islands: {"s", "l", "r": metres, "y": height}
		var c := way.at(q.s, q.l)
		var far := ceili(float(q.r)) + 4
		for j in range(maxi(int(c.z) - far - w.z0, 0), mini(int(c.z) + far - w.z0, w.deep) + 1):
			for i in range(maxi(int(c.x) - far - w.x0, 0), mini(int(c.x) + far - w.x0, w.wide) + 1):
				var away := Vector2(w.x0 + i - c.x, w.z0 + j - c.z).length() + w._edge.get_noise_2d(w.x0 + i, w.z0 + j) * 1.6
				var up := lerpf(float(q.y) + w._edge.get_noise_2d(i * 1.7, j * 1.7) * 0.3, -6.0, smoothstep(float(q.r) - 1.6, float(q.r) + 2.6, away))
				w.heights[j * row + i] = maxf(w.heights[j * row + i], up)
	for q0 in d.quays:
		var q := SlicePlan.filled(q0, ONE)
		var mid := way.at(q.s, (float(q.l[0]) + float(q.l[1])) * 0.5)
		var hl := absf(float(q.l[1]) - float(q.l[0])) * 0.5
		q.mid = mid
		q.hl = hl
		_all.append(q)
		var r := way.right(q.s)
		var a := way.ahead(q.s)
		var reach := ceili(hl + float(q.half)) + 2
		for j in range(maxi(int(mid.z) - reach - w.z0, 0), mini(int(mid.z) + reach - w.z0, w.deep) + 1):
			for i in range(maxi(int(mid.x) - reach - w.x0, 0), mini(int(mid.x) + reach - w.x0, w.wide) + 1):
				var p := Vector3(w.x0 + i, 0, w.z0 + j) - mid
				# the masonry stands a little out over the earth core, so that no slope is seen
				var off := maxf(absf(p.dot(r)) - hl + 1.3, absf(p.dot(a)) - float(q.half) + 1.3)
				var n := j * row + i
				if off < 0.0:
					w.heights[n] = float(q.y) - 0.12
				elif off < 1.3 and w.heights[n] > float(q.y) - 0.12: # and the bank does not come up through it
					w.heights[n] = float(q.y) - 0.12


func keeps_clear(x: float, z: float) -> bool:
	return _all.any(func(q): return _off(q, Vector3(x, 0, z)) < 1.0)


func _off(q: Dictionary, p: Vector3) -> float:
	var way := SliceRiverWay.of(lv.plan)
	var v: Vector3 = p - q.mid
	return maxf(absf(v.dot(way.right(q.s))) - q.hl, absf(v.dot(way.ahead(q.s))) - q.half)


## Solid before anything grows: so nothing grows through the paving.
func plant() -> void:
	var way := SliceRiverWay.of(lv.plan)
	for q in _all:
		lv.world.add_box(Vector2(q.mid.x, q.mid.z), Vector2(q.hl, q.half), way.yaw(q.s), float(q.y) - 6.0, float(q.y) + 0.05)


func begin() -> void:
	global_position = Vector3.ZERO # everything here has its own place in the land
	var way := SliceRiverWay.of(lv.plan)
	var s := SliceCarved.stone(lv)
	var old := SliceCarved.stone(lv, true)
	for q in _all:
		var n := Node3D.new()
		n.position = Vector3(q.mid.x, 0, q.mid.z)
		n.rotation.y = way.yaw(q.s)
		add_child(n)
		var y: float = q.y
		# courses of stone from the bed up to a moulded edge
		SliceCarved.put(n, _block(q.hl, q.half, [[0.0, -6.0], [0.0, y - 1.15], [-0.08, y - 1.1], [-0.08, y - 0.62], [0.02, y - 0.56], [0.02, y - 0.46], [-0.10, y - 0.42], [-0.10, y - 0.20], [0.06, y - 0.14], [0.06, y]]), old)
		var k := 0 # the paving
		var step := 1.45
		var nx := maxi(1, roundi(q.hl * 2.0 / step))
		var nz := maxi(1, roundi(float(q.half) * 2.0 / step))
		for i in nx:
			for j in nz:
				k += 1
				var luck := fposmod(sin(k * 12.9 + q.s) * 43.7, 1.0)
				var a: float = q.hl * 2.0 / nx
				var b: float = float(q.half) * 2.0 / nz
				var c := SliceCarved.put(n, _block(a * 0.5 - 0.035, b * 0.5 - 0.035, [[0.0, -0.06], [0.0, 0.03 + luck * 0.02], [-0.03, 0.045 + luck * 0.02]]), s if luck > 0.35 else old, Vector3(-q.hl + a * (i + 0.5), y, -float(q.half) + b * (j + 0.5)))
				c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if q.posts:
			for x in [-1.0, 1.0]:
				for z in [-1.0, 1.0]:
					var at := Vector3(x * (q.hl - 0.5), y, z * (float(q.half) - 0.5))
					SliceCarved.put(n, SliceCarved.turned([[0.34, 0.0], [0.34, 0.28], [0.26, 0.34], [0.22, 0.42], [0.22, 0.86], [0.30, 0.94, 0.4], [0.30, 1.06, 0.4], [0.18, 1.12], [0.26, 1.30], [0.20, 1.50], [0.0, 1.66]], 8), s, at)
					var g := n.transform * at
					lv.world.add_box(Vector2(g.x, g.z), Vector2(0.3, 0.3), n.rotation.y, y - 0.2, y + 1.6)


## A block with a moulded side. rows: [metres in or out from its edge, height]; closed on top.
static func _block(hx: float, hz: float, rows: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ring := func(r: Array) -> Array:
		var x: float = hx + r[0]
		var z: float = hz + r[0]
		return [Vector3(-x, r[1], -z), Vector3(x, r[1], -z), Vector3(x, r[1], z), Vector3(-x, r[1], z)]
	for i in rows.size() - 1:
		var a: Array = ring.call(rows[i])
		var b: Array = ring.call(rows[i + 1])
		var under := 0.66 if rows[i][0] < -0.05 else 1.0
		for s in 4:
			var t := (s + 1) % 4
			_quad(st, [a[s], a[t], b[t], b[s]], under)
	var top: Array = ring.call(rows[-1])
	_quad(st, [top[0], top[1], top[2], top[3]], 1.0)
	return st.commit()


static func _quad(st: SurfaceTool, q: Array, shade: float) -> void:
	var n: Vector3 = (q[2] - q[0]).cross(q[1] - q[0]).normalized()
	for x in [0, 1, 2, 0, 2, 3]:
		st.set_normal(n)
		st.set_color(Color(shade, 0.0, 0.0))
		st.set_uv(Vector2(q[x].x + q[x].z, q[x].y))
		st.add_vertex(q[x])
