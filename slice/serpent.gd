class_name SliceSerpent
extends RefCounted
## The serpents of Indrajit, each one a single faceted body along a path, with a
## hooded head. They live by a small shader (they breathe, sway or swim); no
## skeleton. Used round Rama and Lakshmana, round the captains, on the rocks and in the sky.

const BACK := Color(0.085, 0.115, 0.075)
const MARK := Color(0.34, 0.27, 0.09)
const BELLY := Color(0.42, 0.36, 0.21)
const EMBER := Color(0.72, 0.20, 0.03)
const SIDES := 8

const CODE := """shader_type spatial;
uniform float breathe = 0.0; // metres
uniform float sway = 0.0; // metres to the side, for every metre of height squared
uniform float swim = 0.0; // metres to the side, along its own z
uniform float shift = 0.0;
varying float glow;
void vertex() {
	float t = TIME + shift;
	VERTEX += TANGENT * breathe * sin(UV.x * 5.0 - t * 2.2);
	float high = max(VERTEX.y - 0.12, 0.0);
	VERTEX.x += sway * high * high * sin(t * 1.3);
	VERTEX.z += sway * high * high * 0.5 * sin(t * 0.9 + 1.0);
	float back = 1.0 - smoothstep(-0.5, 1.2, VERTEX.z) * 0.75;
	VERTEX.x += swim * back * sin(VERTEX.z * 1.25 + t * 5.5);
	VERTEX.y += swim * 0.45 * back * sin(VERTEX.z * 0.8 + t * 4.1);
	glow = UV.y;
}
void fragment() {
	ALBEDO = pow(COLOR.rgb, vec3(2.2));
	ROUGHNESS = 0.42;
	SPECULAR = 0.45;
	EMISSION = ALBEDO * glow * 0.7;
}
"""
static var _shader: Shader


## A body through these points (tail first), r thick at its middle, with the head at the end.
static func body(way: Array, r: float, move := {}, hood := true) -> MeshInstance3D:
	var curve := Curve3D.new()
	for i in way.size():
		var arm: Vector3 = (way[mini(i + 1, way.size() - 1)] - way[maxi(i - 1, 0)]) / 6.0
		curve.add_point(way[i], -arm, arm)
	var long := curve.get_baked_length()
	var many := maxi(int(long / (r * 1.5)), 8)
	var rings: Array = [] # [middle, side, up, half wide, half high, along]
	var dir := Vector3.FORWARD
	var up := Vector3.UP
	for i in many + 1:
		var at := long * i / many
		var p := curve.sample_baked(at, true)
		dir = (curve.sample_baked(minf(at + 0.04, long), true) - curve.sample_baked(maxf(at - 0.04, 0.0), true)).normalized()
		up = (up - dir * up.dot(dir)).normalized()
		up = up.slerp((Vector3.UP - dir * dir.y).normalized(), 0.12) if absf(dir.y) < 0.9 else up
		var k := r * smoothstep(0.0, 0.45, float(i) / many + 0.03) * lerpf(1.0, 0.72, smoothstep(0.8, 1.0, float(i) / many))
		rings.append([p, dir.cross(up).normalized(), up, k, k, at])
	var end: Vector3 = rings[-1][0]
	var side: Vector3 = rings[-1][1]
	if hood: # the last part of the neck spreads
		for q in rings:
			var near: float = (long - q[5]) / (r * 7.5)
			if near < 1.0:
				var s := sin(near * PI)
				q[3] *= 1.0 + 1.9 * s
				q[4] *= 1.0 - 0.25 * s
	for q in [[0.7, 1.05, 0.8], [1.5, 1.28, 0.86], [2.4, 1.05, 0.68], [3.3, 0.66, 0.42], [3.8, 0.3, 0.2]]:
		rings.append([end + (dir - up * 0.16) * r * q[0], side, up, r * q[1], r * q[2], long + r * q[0]])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rings.size() - 1:
		for j in SIDES:
			var a := _on(rings[i], j)
			var b := _on(rings[i], j + 1)
			var c := _on(rings[i + 1], j + 1)
			var e := _on(rings[i + 1], j)
			var low := sin((j + 0.5) / SIDES * TAU) # 1: the back
			var col := BELLY if low < -0.55 else MARK if (i + absi(j - 2)) % 5 == 0 and low > -0.2 else BACK
			col = col.lerp(Color.BLACK, 0.12 * ((i * 7 + j * 3) % 3))
			_face(st, a, b, c, col, rings[i][5], rings[i + 1][5], 0.0, [rings[i][0], rings[i][0], rings[i + 1][0]])
			_face(st, a, c, e, col, rings[i][5], rings[i + 1][5], 0.0, [rings[i][0], rings[i + 1][0], rings[i + 1][0]])
	for j in range(1, SIDES - 1): # nose
		_face(st, _on(rings[-1], 0), _on(rings[-1], j), _on(rings[-1], j + 1), BACK, long, long)
	var fwd: Vector3 = (dir - up * 0.16).normalized()
	for s in [-1.0, 1.0]: # eyes like embers under the brow
		var o: Vector3 = end + fwd * r * 2.25 + side * s * r * 0.98 + up * r * 0.10
		var out: Vector3 = side * s
		var pts := [o + fwd * r * 0.3, o + up * r * 0.17, o - fwd * r * 0.3, o - up * r * 0.17]
		for j in 4:
			var a: Vector3 = pts[j]
			var b: Vector3 = pts[(j + 1) % 4]
			var tip: Vector3 = o + out * r * 0.2
			if (b - a).cross(tip - a).dot(out) > 0.0: # clockwise is the front
				_face(st, a, tip, b, EMBER, long, long, 1.0)
			else:
				_face(st, a, b, tip, EMBER, long, long, 1.0)
		var root: Vector3 = end + fwd * r * 3.8 - up * r * 0.12 # the forked tongue
		var tip2: Vector3 = root + fwd * r * 2.0 + side * s * r * 0.4 - up * r * 0.3
		_face(st, root, tip2, root + side * s * r * 0.16, EMBER.darkened(0.3), long, long)
		_face(st, root, root + side * s * r * 0.16, tip2, EMBER.darkened(0.3), long, long)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	if not _shader:
		_shader = Shader.new()
		_shader.code = CODE
	var mat := ShaderMaterial.new()
	mat.shader = _shader
	mat.set_shader_parameter("shift", randf() * 9.0)
	for k in move:
		mat.set_shader_parameter(k, move[k])
	m.material_override = mat
	m.extra_cull_margin = 1.0
	return m


static func _on(q: Array, j: int) -> Vector3:
	var a := float(j % SIDES) / SIDES * TAU
	return q[0] + q[1] * cos(a) * q[3] + q[2] * sin(a) * q[4]


## u, v: how far along the body the corner a, and the corners b and c, are; from: the
## middle of the body at each corner (left out: this face does not breathe).
static func _face(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, col: Color, u: float, v: float, glow := 0.0, from: Array = []) -> void:
	var n := (c - a).cross(b - a)
	if n.length_squared() < 1e-12:
		return
	n = n.normalized()
	var at := [a, b, c]
	for i in 3:
		var out: Vector3 = (at[i] - from[i]).normalized() if from else Vector3.ZERO
		st.set_color(col)
		st.set_normal(n)
		st.set_tangent(Plane(out, 1.0))
		st.set_uv(Vector2(u if from and from[i] == from[0] or i == 0 else v, glow))
		st.add_vertex(at[i])


## Round one who lies on his back: his middle at 0, his head towards +z, long from ankle to shoulder.
static func bonds(long := 1.35, wide := 0.33, high := 0.21) -> Node3D:
	var root := Node3D.new()
	for k in 2:
		var way: Array = []
		var turns := 2.6 if k == 0 else 1.9
		var from := -0.62 if k == 0 else 0.02
		var to := 0.12 if k == 0 else 0.50
		var hand := 1.0 if k == 0 else -1.0
		way.append(Vector3(hand * (wide + 0.55), 0.03, long * from - 0.35))
		way.append(Vector3(hand * (wide + 0.28), 0.03, long * from - 0.12))
		var many := int(turns * 10)
		for i in many + 1:
			var a := TAU * turns * i / many - 0.5
			var thin := lerpf(0.62, 1.0, smoothstep(-0.6, 0.1, lerpf(from, to, float(i) / many)))
			way.append(Vector3(hand * cos(a) * wide * thin, maxf(high * 0.72 + sin(a) * (high + 0.035 * k), 0.0) + 0.02, long * lerpf(from, to, float(i) / many)))
		var last: Vector3 = way[-1]
		var z := last.z + 0.05
		var x := hand * 0.10
		way.append(Vector3(x, high * 2.0 + 0.10, z))
		way.append(Vector3(x * 0.8, high * 2.0 + 0.27, z - 0.05))
		way.append(Vector3(x * 0.5, high * 2.0 + 0.40, z + 0.02))
		way.append(Vector3(x * 0.3, high * 2.0 + 0.43, z + 0.12))
		root.add_child(body(way, 0.048 - 0.006 * k, {"breathe": 0.004, "sway": 0.10}))
	for i in 9: # the arrows that brought them, in the earth on both sides of him
		var a := _arrow()
		root.add_child(a)
		var s := 1.0 if i % 2 else -1.0
		a.position = Vector3(s * (wide + 0.16 + 0.13 * (i % 3)), 0.0, long * (-0.62 + 0.155 * i))
		a.rotation = Vector3(deg_to_rad(-14.0 + 9.0 * (i % 4)), i * 1.3, deg_to_rad(s * (-20.0 + 7.0 * (i % 3))))
	return root


## The serpents lie round this one, who lies on the ground, wherever his body has come to rest.
static func bind(v: SliceVanara) -> void:
	for i in 3:
		await v.get_tree().process_frame
		if not is_instance_valid(v):
			return
	var sk := v.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var at := func(b: String) -> Vector3: return v.to_local(sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)).origin)
	var chest: Vector3 = at.call("DEF-spine.003")
	var hips: Vector3 = at.call("DEF-hips")
	var n := bonds(chest.distance_to(hips) * 2.9)
	v.add_child(n)
	n.position = (hips * 0.85 + chest * 0.15) * Vector3(1, 0, 1)
	n.rotation.y = atan2(chest.x - hips.x, chest.z - hips.z)


static func _arrow() -> Node3D:
	var n := Node3D.new()
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.09, 0.07, 0.06)
	dark.roughness = 0.6
	var shaft := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.009
	c.bottom_radius = 0.009
	c.height = 0.72
	c.radial_segments = 5
	c.rings = 1
	shaft.mesh = c
	shaft.material_override = dark
	shaft.position.y = 0.30
	n.add_child(shaft)
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.24, 0.035, 0.03)
	red.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in 3:
		var f := MeshInstance3D.new()
		var p := PrismMesh.new()
		p.size = Vector3(0.05, 0.15, 0.004)
		p.left_to_right = 0.0
		f.mesh = p
		f.material_override = red
		var hold := Node3D.new()
		hold.rotation.y = TAU * i / 3
		f.position = Vector3(0.03, 0.57, 0)
		hold.add_child(f)
		n.add_child(hold)
	return n


## Wound round somebody who stands, his arms bound to his sides: his feet at 0.
static func coil(wide := 0.33, deep := 0.25, low := 0.42, high := 1.32) -> Node3D:
	var root := Node3D.new()
	var way: Array = [Vector3(-wide - 0.75, 0.04, 0.25), Vector3(-wide - 0.35, 0.04, 0.32), Vector3(-wide * 0.9, 0.12, 0.28)]
	for i in 41:
		var h := i / 40.0
		var a := PI * 0.75 - TAU * 3.6 * h
		var k := lerpf(0.82, 1.0, smoothstep(0.0, 0.4, h))
		way.append(Vector3(cos(a) * wide * k, lerpf(low, high, h), sin(a) * deep * k))
	var e: Vector3 = way[-1]
	way.append(Vector3(e.x * 1.35, high + 0.16, e.z + 0.02))
	way.append(Vector3(e.x * 1.45, high + 0.36, e.z + 0.02))
	way.append(Vector3(e.x * 1.3, high + 0.48, e.z + 0.10))
	way.append(Vector3(e.x * 1.1, high + 0.50, e.z + 0.24))
	root.add_child(body(way, 0.055, {"breathe": 0.004}))
	return root


## Coiled on a rock, raised to strike towards +z.
static func reared(r := 0.10) -> Node3D:
	var root := Node3D.new()
	var way: Array = []
	for i in 34:
		var a := i * TAU / 12.0
		var out := lerpf(7.6, 3.0, i / 33.0) * r
		way.append(Vector3(cos(a) * out, r * (0.9 + 2.3 * i / 33.0), sin(a) * out))
	way.append(Vector3(0.3 * r, r * 5.2, -1.8 * r))
	way.append(Vector3(0, r * 8.5, -2.4 * r))
	way.append(Vector3(0, r * 12.0, -1.5 * r))
	way.append(Vector3(0, r * 14.0, 0.6 * r))
	way.append(Vector3(0, r * 14.2, 3.0 * r))
	root.add_child(body(way, r, {"breathe": 0.05 * r, "sway": 0.07}))
	return root


## In the sky, its head towards +z.
static func flying(long := 7.5, r := 0.24, swim := 0.42) -> Node3D:
	var root := Node3D.new()
	var way: Array = []
	for i in 12:
		way.append(Vector3(0, 0, -long + long * i / 11.0 + 0.6))
	root.add_child(body(way, r, {"swim": swim}))
	return root


## The feather that Garuda leaves behind: gold, as long as a forearm, lying along z.
static func feather() -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gold := Color(0.93, 0.62, 0.14)
	for i in 7: # barbs in steps, so that it reads as a feather and not as a leaf
		var a := i / 7.0
		var b := (i + 1) / 7.0
		for s in [-1.0, 1.0]:
			var wa: float = s * 0.055 * sin(PI * (0.12 + a * 0.80))
			var wb: float = s * 0.055 * sin(PI * (0.12 + b * 0.80)) * 1.12
			var p := [Vector3(0, 0.012, a * 0.42), Vector3(wa, 0, a * 0.42 - 0.02), Vector3(wb if i < 6 else 0.0, 0, b * 0.42 - 0.02), Vector3(0, 0.012, b * 0.42)]
			for k in [[0, 1, 2], [0, 2, 3]]:
				SliceGifts._tri(st, p[k[0]], p[k[1]], p[k[2]], gold.darkened(0.12 * (i % 2)).lerp(Color(0.85, 0.25, 0.08), 0.5 * a * a))
	SliceGifts._tri(st, Vector3(-0.006, 0, 0), Vector3(0.006, 0, 0), Vector3(0, 0.0, -0.12), Color(1, 0.93, 0.72))
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.roughness = 0.35
	mat.emission_enabled = true
	mat.emission = gold
	mat.emission_energy_multiplier = 0.35
	m.material_override = mat
	return m
