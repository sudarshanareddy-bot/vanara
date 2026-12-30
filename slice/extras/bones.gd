extends SliceExtra
## The skeleton of the buffalo demon Dundubhi, lying across a gorge as Vali's throw left it. Its spine is the bridge;
## "loose" vertebrae sink under him a moment after he steps on them. "from", "to": the two edges [x, z].
## The skull lies in the gorge below, and a tree has grown through its eye ("skull": [x, z]).

const BONE := Color(1.75, 1.55, 1.22)
const COUNT := 13 ## vertebrae
const HOLDS := 0.9
var _mat: StandardMaterial3D
var spine: Array = [] ## {limb, node, loose, t (seconds under his feet), down}


func first() -> Dictionary:
	return {"from": [0, 0], "to": [0, 20], "loose": [3, 4, 8], "skull": []}


func keeps_clear(x: float, z: float) -> bool:
	return Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(d.from[0], d.from[1]), Vector2(d.to[0], d.to[1])).distance_to(Vector2(x, z)) < 9.0


func begin() -> void:
	_mat = StandardMaterial3D.new()
	_mat.albedo_color = BONE
	_mat.roughness = 0.85
	_mat.vertex_color_use_as_albedo = true
	_mat.albedo_texture = lv._tex("mossy_rock/mossy_rock_diff_1k.jpg") # pits and stains
	_mat.uv1_triplanar = true
	_mat.uv1_scale = Vector3.ONE * 0.22
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var a := lv.ground(d.from) + Vector3(0, 0.1, 0)
	var b := lv.ground(d.to) + Vector3(0, 0.1, 0)
	var way := ((b - a) * Vector3(1, 0, 1)).normalized()
	var side := way.cross(Vector3.UP)
	# at both ends its back lies level with the earth, and rises gently, so that he walks onto it (it was a wall that held him)
	var at := func(k: float) -> Vector3: return a.lerp(b, k) + Vector3(0, pow(sin(k * PI), 2.0) * 0.8 + sin(k * 9.0) * 0.1 * sin(k * PI) - 0.62 * maxf(0.0, 1.0 - minf(k, 1.0 - k) * 3.0), 0) + side * sin(k * 4.0) * 0.7
	for i in COUNT:
		var p: Vector3 = at.call(float(i) / COUNT)
		var q: Vector3 = at.call(float(i + 1) / COUNT)
		var n := Node3D.new()
		add_child(n)
		_vertebra(n, p, q, side)
		var wide := 0.0
		if i > 1 and i < COUNT - 2: # ribs: great arcs that reach up and out and lean over him
			wide = sin(float(i - 1) / (COUNT - 3) * PI)
			for s in [-1.0, 1.0]:
				if (i * 7 + int(s)) % 5 == 0: # one is broken off short
					_rib(n, p.lerp(q, 0.5), side * s, way, 2.0 + 3.0 * wide, 0.42)
				else:
					_rib(n, p.lerp(q, 0.5), side * s, way, 3.0 + 4.5 * wide, 1.0)
		spine.append({"limb": lv.world.add_limb(p, q, 0.62, 0.62), "node": n, "loose": float(i) in d.loose.map(func(v): return float(v)), "t": 0.0, "down": -1.0, "y": 0.0})
	if not d.skull.is_empty():
		_skull(lv.ground(d.skull))


## A tapered bone along points [place, thickness], round, a little knobbly.
func _tube(on: Node3D, pts: Array, sides := 12) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := []
	for i in pts.size():
		var fwd: Vector3 = (pts[mini(i + 1, pts.size() - 1)][0] - pts[maxi(i - 1, 0)][0]).normalized()
		var u := fwd.cross(Vector3.UP if absf(fwd.y) < 0.9 else Vector3.RIGHT).normalized()
		var v := fwd.cross(u)
		var ring := []
		for k in sides:
			var w := k * TAU / sides
			ring.append(pts[i][0] + (u * cos(w) + v * sin(w)) * pts[i][1] * (1.0 + 0.05 * sin(i * 2.3 + k * TAU * 2.0 / sides)))
		rings.append(ring)
	for i in rings.size() - 1:
		for k in sides:
			var l := (k + 1) % sides
			for p in [rings[i][k], rings[i + 1][k], rings[i + 1][l], rings[i][k], rings[i + 1][l], rings[i][l]]:
				var worn := 0.82 + 0.18 * sin(p.x * 3.1 + p.y * 2.3 + p.z * 2.7)
				st.set_color(Color(worn, worn, worn * 0.97))
				st.add_vertex(p)
	for e in [0, rings.size() - 1]:
		for k in range(1, sides - 1):
			var tri := [rings[e][0], rings[e][k], rings[e][k + 1]] if e else [rings[e][0], rings[e][k + 1], rings[e][k]]
			for p in tri:
				st.set_color(Color(0.9, 0.9, 0.86))
				st.add_vertex(p)
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = _mat
	on.add_child(m)


func _vertebra(n: Node3D, a: Vector3, b: Vector3, side: Vector3) -> void:
	_tube(n, [[a, 0.62], [a.lerp(b, 0.15), 0.72], [a.lerp(b, 0.5), 0.5], [a.lerp(b, 0.85), 0.72], [b, 0.62]], 16)
	var mid := a.lerp(b, 0.5)
	for s in [-1.0, 1.0]: # the wings of the vertebra, low at its sides, so that the way on top stays free
		_tube(n, [[mid, 0.3], [mid + side * s * 1.0 + Vector3(0, -0.15, 0), 0.22], [mid + side * s * 1.5 + Vector3(0, -0.5, 0), 0.08]], 9)


func _rib(n: Node3D, at: Vector3, out: Vector3, way: Vector3, tall: float, whole: float) -> void:
	var pts := []
	var steps := 9
	for i in int(steps * whole) + 1:
		var k := float(i) / steps
		var w := lerpf(-0.35, 2.5, k)
		pts.append([at + out * (0.5 + tall * 0.55 * sin(clampf(k * 1.12, 0, 1) * PI * 0.86)) + Vector3(0, tall * (1.0 - cos(k * PI * 0.72)) * 0.62 - 0.25, 0) + way * k * 0.9 + Vector3.ZERO * w, lerpf(0.30, 0.10, k)])
	_tube(n, pts, 10)


## A buffalo's skull: rings from the back of the head to the muzzle, flat above, narrow below, brows over deep
## sockets, a row of teeth, the lower jaw fallen beside it, and the great swept horns.
func _skull(at: Vector3) -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = at - Vector3(0, 0.75, 0)
	n.rotation = Vector3(0.10, d.get("skull_turn", 40.0) * PI / 180.0, 0.16)
	# z, height of its middle, half width, half height, how flat its brow
	var form := [[-2.7, 1.9, 0.5, 0.6], [-2.3, 2.0, 1.25, 1.15], [-1.5, 2.1, 1.75, 1.35], [-0.6, 2.05, 1.85, 1.4], [0.2, 1.9, 1.55, 1.3], [1.0, 1.65, 1.15, 1.1], [2.0, 1.35, 0.95, 0.9], [3.1, 1.05, 0.85, 0.72], [3.9, 0.85, 0.9, 0.55], [4.4, 0.75, 0.6, 0.35]]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := 22
	var rings := []
	for f in form:
		var ring := []
		for k in sides:
			var w := k * TAU / sides
			var x: float = cos(w) * f[2]
			var y: float = sin(w) * f[3]
			if y > 0.0:
				y *= 0.86 + 0.14 * absf(cos(w))
			else:
				x *= 1.0 + 0.35 * sin(w) # narrower towards the teeth
			# the sockets sink in on both sides, with a ridge of brow above
			var deep := exp(-pow((f[0] + 0.35) / 0.62, 2.0) - pow((sin(w) - 0.30) / 0.36, 2.0)) * signf(x)
			x -= deep * 0.95
			y += exp(-pow((f[0] + 0.5) / 0.7, 2.0) - pow((absf(cos(w)) - 0.62) / 0.16, 2.0)) * 0.22 * (1.0 if y > 0.0 else 0.0)
			ring.append(Vector3(x, f[1] + y, f[0]))
		rings.append(ring)
	for i in rings.size() - 1:
		for k in sides:
			var l := (k + 1) % sides
			for p in [rings[i][k], rings[i + 1][l], rings[i + 1][k], rings[i][k], rings[i][l], rings[i + 1][l]]:
				var hole := exp(-pow((p.z + 0.35) / 0.5, 2.0) - pow((p.y - 2.45) / 0.5, 2.0)) if absf(p.x) < 1.25 and absf(p.x) > 0.5 else 0.0
				var c := (0.86 + 0.14 * sin(p.x * 2.1 + p.z * 1.7)) * (1.0 - 0.9 * clampf(hole * 1.3, 0.0, 1.0))
				st.set_color(Color(c, c, c * 0.97))
				st.add_vertex(p)
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = _mat
	n.add_child(m)
	for s in [-1.0, 1.0]:
		var horn := []
		for i in 13:
			var k := i / 12.0
			horn.append([Vector3(s * (1.35 + 4.6 * sin(k * 1.75)), 2.6 + 0.4 * k + 3.4 * k * k * k, -1.7 - 2.2 * sin(k * 2.3)), lerpf(0.62, 0.05, pow(k, 0.85))])
		_tube(n, horn, 14)
		for i in 7: # teeth
			var z := 0.7 + i * 0.42
			_tube(n, [[Vector3(s * (0.66 - i * 0.03), 1.0 - i * 0.05, z), 0.17], [Vector3(s * (0.66 - i * 0.03), 0.55 - i * 0.05, z + 0.03), 0.13], [Vector3(s * (0.66 - i * 0.03), 0.42 - i * 0.05, z + 0.03), 0.05]], 7)
		_tube(n, [[Vector3(s * 1.5 + 3.3, 1.0, -2.0), 0.42], [Vector3(s * 1.35 + 3.4, 0.2, -1.4), 0.34], [Vector3(s * 1.0 + 3.6, 0.0, 0.5), 0.30], [Vector3(s * 0.45 + 3.8, 0.05, 2.6), 0.22]], 10) # the lower jaw
	lv.world.add_limb(n.transform * Vector3(0, 1.9, -1.6), n.transform * Vector3(0, 0.9, 3.4), 1.6, 0.8)


func tick(dt: float) -> void:
	var m := lv.hero.mover
	for v in spine:
		if v.down >= 0.0:
			v.down += dt
			v.node.position.y = -4.9 * v.down * v.down
			v.node.rotation.z = v.down * 0.1
			v.node.visible = v.down < 2.2
			continue
		if v.loose and m.grounded() and m.floor_limb == v.limb:
			if v.t == 0.0:
				lv.audio.play_at("click", lv.hero.position, 3.0, 0.4)
				SliceBits.of(lv).throw("shard", 8, lv.hero.position, {"spread": 80.0, "speed": [0.5, 2.0], "round": 0.8, "fall": 12.0, "life": [0.5, 0.9], "size": [0.04, 0.12], "colours": [Color(0.7, 0.63, 0.5)]})
			v.t += dt
			v.node.position.y = -0.05 + 0.03 * sin(v.t * 50.0)
		if v.t > 0.0 and v.t < HOLDS and m.floor_limb != v.limb:
			v.t += dt
		if v.t >= HOLDS:
			v.down = 0.0
			for k in lv.world.limbs:
				(lv.world.limbs[k] as Array).erase(v.limb)


## He fell in: the bones lie again as they lay, so that he can try once more.
func again() -> void:
	for v in spine:
		if v.down >= 0.0:
			v.down = -1.0
			v.t = 0.0
			v.node.position = Vector3.ZERO
			v.node.rotation = Vector3.ZERO
			v.node.visible = true
			v.limb = lv.world.add_limb(v.limb.a, v.limb.b, 0.62, 0.62)


func offers() -> String:
	return "bone bridge" if spine.any(func(v): return lv.hero.mover.floor_limb == v.limb) else ""
