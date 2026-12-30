class_name SliceSeaWonders
extends RefCounted
## What rises out of the open sea when Hanuman flies over it: Mainaka the golden mountain, Surasa, mother of serpents,
## the winds that carry him, and far away a city of gold. All made here, face by face.

const GOLD := """
shader_type spatial;
varying vec3 p;
varying vec3 n;
uniform float wet = 1.0; // the sea still runs off it
uniform float high = 100.0;
float h2(vec2 v) { return fract(sin(dot(v, vec2(12.9898, 78.233))) * 43758.5453); }
float noise(vec2 v) { vec2 i = floor(v); vec2 f = fract(v); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void vertex() { p = VERTEX; n = NORMAL; }
void fragment() {
	float seam = noise(vec2(p.x + p.z, p.y * 0.5) * 0.22) * 0.6 + noise(vec2(p.x - p.z, p.y * 2.4) * 0.35) * 0.4;
	vec3 rock = mix(vec3(0.42, 0.24, 0.07), vec3(0.95, 0.62, 0.17), smoothstep(0.25, 0.75, seam));
	float green = smoothstep(0.72, 0.86, n.y) * smoothstep(-20.0, 18.0, p.y);
	rock = mix(rock, vec3(0.20, 0.30, 0.07) * (0.7 + 0.6 * seam), green * 0.85);
	float a = atan(p.z, p.x);
	float fall = smoothstep(0.80, 0.94, noise(vec2(a * 17.0, p.y * 0.02 + 3.0))) * smoothstep(0.85, 0.5, n.y);
	float foam = fall * (0.45 + 0.55 * noise(vec2(a * 90.0, p.y * 0.35 + TIME * 9.0))) * wet;
	ALBEDO = mix(rock, vec3(0.88, 0.95, 0.97), foam);
	METALLIC = mix(0.55, 0.0, max(green, foam));
	ROUGHNESS = mix(0.38, 0.8, max(green, foam * 0.5));
	EMISSION = vec3(0.9, 0.5, 0.12) * 0.10 * (1.0 - green) * (1.0 - foam);
}
"""
const SKIN := """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 base : source_color = vec3(0.05, 0.20, 0.17);
uniform vec3 light : source_color = vec3(0.45, 0.52, 0.22);
uniform float scales = 26.0;
void fragment() {
	vec2 q = UV * vec2(scales, scales * 2.0);
	q.x += 0.5 * mod(floor(q.y), 2.0);
	vec2 f = fract(q) - vec2(0.5, 0.0);
	float d = length(f * vec2(1.0, 0.85));
	float edge = smoothstep(0.42, 0.62, d);
	vec3 c = mix(base * 1.5, base * 0.45, edge);
	c = mix(c, light, COLOR.r * (1.0 - edge * 0.55));
	ALBEDO = c;
	ROUGHNESS = mix(0.30, 0.65, edge);
	SPECULAR = 0.6;
}
"""
const FLESH := """
shader_type spatial;
render_mode cull_disabled;
varying float back;
void vertex() { back = UV.y; }
void fragment() {
	float ridge = 0.5 + 0.5 * sin(UV.y * 60.0);
	vec3 c = mix(vec3(0.52, 0.10, 0.09), vec3(0.30, 0.03, 0.04), ridge * 0.5);
	ALBEDO = c * mix(0.25, 1.0, back);
	ROUGHNESS = 0.28;
	EMISSION = vec3(0.35, 0.05, 0.02) * (1.0 - back) * 0.5;
}
"""
const WIND := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
uniform float glow = 1.0;
void fragment() {
	float run = fract(UV.x * 5.0 - TIME * 1.3);
	float body = smoothstep(0.0, 0.7, run) * smoothstep(1.0, 0.85, run);
	float side = 1.0 - abs(UV.y - 0.5) * 2.0;
	float ends = smoothstep(0.0, 0.08, UV.x) * smoothstep(1.0, 0.9, UV.x);
	ALBEDO = mix(vec3(1.0, 0.97, 0.88), vec3(1.35, 1.12, 0.62), body);
	ALPHA = (0.16 + 0.74 * body) * side * side * ends * glow;
}
"""


static func shader(code: String) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = code
	return m


static func _mi(on: Node3D, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = mesh
	m.material_override = mat
	on.add_child(m)
	return m


# ------------------------------------------------------------------ Mainaka
## Metres above the water, by the place: peaks and terraces, steep to the sea.
static func golden(x: float, z: float, noise: FastNoiseLite) -> float:
	var y := -30.0
	for q in [[0.0, 0.0, 92.0, 62.0], [-38.0, 20.0, 60.0, 44.0], [34.0, 28.0, 68.0, 46.0], [16.0, -36.0, 48.0, 40.0], [-24.0, -30.0, 38.0, 36.0], [62.0, -4.0, 26.0, 34.0], [-66.0, -8.0, 22.0, 30.0]]:
		var far := Vector2(x - q[0], z - q[1]).length() + noise.get_noise_2d(x * 1.6, z * 1.6) * 13.0
		var k := clampf(1.0 - far / float(q[3]), 0.0, 1.0)
		var h: float = (float(q[2]) + 30.0) * pow(k, 0.8)
		var step := h / 11.0
		h = (floorf(step) + smoothstep(0.35, 0.9, fposmod(step, 1.0))) * 11.0 * 0.7 + h * 0.3
		y = maxf(y, h - 30.0)
	return y + noise.get_noise_2d(x * 5.0, z * 5.0) * 2.5


## The mountain, its foot 30 m under water; "Trees" are its woods.
static func mainaka(lv: SliceLevel) -> Node3D:
	var n := Node3D.new()
	var noise := FastNoiseLite.new()
	noise.seed = 9
	noise.frequency = 0.03
	const N := 84
	const HALF := 105.0
	var at := func(i: int, j: int) -> Vector3:
		var x := (i / float(N) * 2.0 - 1.0) * HALF
		var z := (j / float(N) * 2.0 - 1.0) * HALF
		x += sin(j * 12.9 + i * 4.1) * 0.5
		z += cos(i * 7.7 + j * 3.3) * 0.5
		return Vector3(x, golden(x, z, noise), z)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for j in N:
		for i in N:
			var a: Vector3 = at.call(i, j)
			var b: Vector3 = at.call(i + 1, j)
			var c: Vector3 = at.call(i + 1, j + 1)
			var e: Vector3 = at.call(i, j + 1)
			if maxf(maxf(a.y, b.y), maxf(c.y, e.y)) < -28.0:
				continue
			for v in ([a, b, c, a, c, e] if (i + j) % 2 == 0 else [a, b, e, b, c, e]):
				st.add_vertex(v)
	st.generate_normals()
	_mi(n, st.commit(), shader(GOLD)).name = "Rock"
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var some := {"k_mango": [], "k_peepal": []}
	for t in 900:
		var x := rng.randf_range(-80, 80)
		var z := rng.randf_range(-80, 80)
		var y := golden(x, z, noise)
		if y < 5.0 or y > 80.0 or absf(golden(x + 1.5, z, noise) - y) + absf(golden(x, z + 1.5, noise) - y) > 1.6:
			continue
		some[["k_mango", "k_peepal"][t % 2]].append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.2)), Vector3(x, y - 0.4, z)))
	for kind in some:
		var e := tree_parts(lv, kind)
		for part in e.parts:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = part[0]
			mm.instance_count = some[kind].size()
			for i in some[kind].size():
				mm.set_instance_transform(i, some[kind][i] * Transform3D(Basis().scaled(Vector3.ONE * 8.0 / float(e.h)), Vector3.ZERO) * (part[1] as Transform3D))
			var mi := MultiMeshInstance3D.new()
			mi.multimesh = mm
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			n.add_child(mi)
	return n


## The meshes of one kind of tree: {parts: [[mesh, transform]], h: how tall it is}.
static func tree_parts(lv: SliceLevel, kind: String) -> Dictionary:
	lv._mm_load(kind)
	return lv._mm[kind][0]


## A tree torn out of the mountain, with its roots and the earth in them.
static func torn_tree(lv: SliceLevel, kind: String, tall: float) -> Node3D:
	var n := Node3D.new()
	var e := tree_parts(lv, kind)
	for part in e.parts:
		var m := _mi(n, part[0], null)
		m.transform = Transform3D(Basis().scaled(Vector3.ONE * tall / float(e.h)), Vector3.ZERO) * (part[1] as Transform3D)
	var bark := SliceRockwork.stuff(Color(0.36, 0.24, 0.15))
	for i in 9:
		var a := TAU * i / 9.0
		var r := _mi(n, _taper(tall * 0.03, 0.02, tall * 0.2), bark)
		r.basis = Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 2.1 + 0.5 * sin(i * 2.3))
		r.position = Vector3(sin(a), 0, cos(a)) * tall * 0.02
	var clod := _mi(n, SliceRockwork.slab(Vector3.ONE * tall * 0.13, 5, 0.3), SliceRockwork.stuff(Color(0.42, 0.25, 0.15)))
	clod.position.y = -tall * 0.05
	for i in 26: # the flowers it stands full of
		var q := _mi(n, _blossom(), null)
		var a := i * 2.4
		q.position = Vector3(cos(a) * tall * (0.12 + 0.22 * fposmod(i * 0.37, 1.0)), tall * (0.55 + 0.4 * fposmod(i * 0.61, 1.0)), sin(a) * tall * (0.12 + 0.22 * fposmod(i * 0.37, 1.0)))
		q.scale = Vector3.ONE * tall * 0.05
	return n


static func _taper(r0: float, r1: float, long: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.bottom_radius = r0
	c.top_radius = r1
	c.height = long
	c.radial_segments = 6
	c.rings = 1
	return c


static var _bloom: Mesh


static func _blossom() -> Mesh:
	if _bloom == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 6:
			var a := TAU * i / 6.0
			var b := a + 0.9
			for v in [Vector3.ZERO, Vector3(cos(a), 0.4, sin(a)), Vector3(cos(b), 0.4, sin(b))]:
				st.add_vertex(v)
		st.generate_normals()
		_bloom = st.commit()
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.98, 0.55, 0.16)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_bloom.surface_set_material(0, m)
	return _bloom


# ------------------------------------------------------------------ clouds and birds
const CLOUD := """
shader_type spatial;
render_mode unshaded, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec3 lit : source_color = vec3(1.0, 0.98, 0.94);
uniform vec3 shade : source_color = vec3(0.66, 0.76, 0.88);
uniform vec3 sunward = vec3(0.3, 0.8, 0.2);
varying vec3 n;
varying vec3 wp;
float hash(vec3 p) { p = fract(p * 0.3183 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float noise(vec3 x) {
	vec3 i = floor(x), f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y),
		mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}
void vertex() { n = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz); wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float face = clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0);
	float sun = clamp(dot(n, normalize(sunward)) * 0.55 + 0.5, 0.0, 1.0);
	float puff = noise(wp * 0.22) * 0.55 + noise(wp * 0.55) * 0.3 + noise(wp * 1.3) * 0.15;
	ALBEDO = mix(shade, lit, smoothstep(0.15, 0.85, sun + (puff - 0.5) * 0.7));
	ALPHA = smoothstep(0.25, 0.95, face + (puff - 0.5) * 0.95) * 0.72 * smoothstep(8.0, 55.0, -VERTEX.z); // one flies into it as into mist
}
"""
const WINGS := """
shader_type spatial;
render_mode cull_disabled, fog_disabled;
uniform float late = 0.0;
void vertex() {
	float beat = sin(TIME * 7.0 + late) * smoothstep(-0.6, 0.6, sin(TIME * 0.9 + late));
	VERTEX.y += abs(VERTEX.x) * abs(VERTEX.x) * beat * 0.75 + abs(VERTEX.x) * 0.12;
}
void fragment() { ALBEDO = mix(vec3(0.97, 0.96, 0.93), vec3(0.16, 0.16, 0.18), smoothstep(0.80, 0.86, UV.x)); ROUGHNESS = 0.8; }
"""
static var _cloudy: ShaderMaterial


## The colours of all clouds here: at noon white and blue, in the evening gold and rose.
static func cloud_light(lit: Color, shade: Color, sunward: Vector3) -> void:
	if _cloudy:
		_cloudy.set_shader_parameter("lit", lit)
		_cloudy.set_shader_parameter("shade", shade)
		_cloudy.set_shader_parameter("sunward", sunward)


## A heap of cloud, about "wide" metres across, flat below.
static func cloud(wide: float, seed_: int) -> Node3D:
	if _cloudy == null:
		_cloudy = shader(CLOUD)
		_cloudy.render_priority = 2
	var n := Node3D.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	var ball := SphereMesh.new()
	ball.radial_segments = 20
	ball.rings = 10
	for i in 9:
		var out := rng.randf_range(-1.0, 1.0)
		var r := wide * lerpf(0.27, 0.13, absf(out)) * rng.randf_range(0.8, 1.2)
		var m := _mi(n, ball, _cloudy)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.position = Vector3(out * wide * 0.45, r * 0.55, rng.randf_range(-0.14, 0.14) * wide)
		m.scale = Vector3(r * 2.3, r * 1.5, r * 2.0)
	return n


## A sea bird with narrow wings, two metres from tip to tip; it looks along +z.
static func bird(late: float) -> Node3D:
	var n := Node3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var add := func(a: Array) -> void:
		for q in a:
			st.set_uv(Vector2(absf(q[0]), 0))
			st.add_vertex(Vector3(q[0], q[1], q[2]))
	for s in [-1.0, 1.0]:
		add.call([[0.0, 0.0, 0.20], [s * 0.5, 0.0, 0.16], [0.0, 0.0, -0.10]])
		add.call([[s * 0.5, 0.0, 0.16], [s * 0.5, 0.0, -0.10], [0.0, 0.0, -0.10]])
		add.call([[s * 0.5, 0.0, 0.16], [s * 1.0, 0.0, -0.12], [s * 0.5, 0.0, -0.10]])
		add.call([[0.0, 0.05, 0.42], [s * 0.07, 0.0, 0.1], [0.0, 0.0, -0.45]])
		add.call([[0.0, -0.06, 0.1], [s * 0.07, 0.0, 0.1], [0.0, 0.0, -0.45]])
		add.call([[0.0, -0.06, 0.1], [s * 0.07, 0.0, 0.1], [0.0, 0.05, 0.42]])
	st.generate_normals()
	var m := shader(WINGS).duplicate() as ShaderMaterial
	m.set_shader_parameter("late", late)
	_mi(n, st.commit(), m).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


# ------------------------------------------------------------------ the winds
## One stream of wind along these points: three bands wound round each other.
static func wind(points: Array, r := 3.0) -> Node3D:
	var n := Node3D.new()
	var way := Curve3D.new()
	for i in points.size():
		var arm: Vector3 = (points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]) / 6.0
		way.add_point(points[i], -arm, arm)
	n.set_meta("way", way)
	var long := way.get_baked_length()
	const N := 90
	for band in 3:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in N + 1:
			var k := i / float(N)
			var p := way.sample_baked(k * long, true)
			var a := k * long * 0.055 + TAU * band / 3.0
			var mid := p + Vector3(0, cos(a), sin(a)) * r
			var out := Vector3(0, -sin(a), cos(a)) * 0.55
			for side in 2:
				st.set_uv(Vector2(k, side))
				st.add_vertex(mid + out * (side * 2.0 - 1.0))
		var mat := shader(WIND)
		mat.render_priority = 3 # after the sea, which paints over whatever is drawn before it
		_mi(n, st.commit(), mat).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return n


# ------------------------------------------------------------------ Surasa
## The mother of serpents, 20 m from the hinge of her jaws to her lips; she looks along +z. Her parts: "Upper", "Lower" (they turn about the hinge).
static func surasa() -> Node3D:
	var n := Node3D.new()
	var skin := shader(SKIN)
	var flesh := shader(FLESH)
	for upper in [true, false]:
		var j := Node3D.new()
		j.name = "Upper" if upper else "Lower"
		n.add_child(j)
		var s := 1.0 if upper else -1.0
		_mi(j, _jaw(s, false), skin)
		_mi(j, _jaw(s, true), flesh)
		var bone := StandardMaterial3D.new()
		bone.albedo_color = Color(0.93, 0.88, 0.74)
		bone.roughness = 0.35
		for i in 26: # teeth along the rim, the great ones in front
			var k := lerpf(-1.0, 1.0, i / 25.0)
			var u := 1.0 - absf(k) * 0.8
			var fang := absf(absf(k) - 0.24) < 0.05
			var long := (4.6 if upper else 3.4) if fang else 1.0 + 0.6 * absf(sin(i * 2.7))
			var t := _mi(j, _tooth(0.75 if fang else 0.42, long), bone)
			var rim := _rim(u, signf(k) if k != 0.0 else 1.0)
			t.position = rim * Vector3(0.93, 0, 0.97) + Vector3(0, 0.1 * s, 0)
			t.basis = Basis(Vector3.RIGHT, 0.0 if not upper else PI) * Basis(Vector3.RIGHT, 0.12)
	var up := n.get_node("Upper")
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(1.0, 0.72, 0.25)
	gold.metallic = 0.9
	gold.roughness = 0.28
	for side in [-1.0, 1.0]: # her eyes under heavy lids: amber, awake, not unkind
		var ball := SphereMesh.new()
		ball.radius = 1.35
		ball.height = 2.7
		var eye := StandardMaterial3D.new()
		eye.albedo_color = Color(1.0, 0.62, 0.12)
		eye.emission_enabled = true
		eye.emission = Color(1.0, 0.5, 0.08)
		eye.emission_energy_multiplier = 1.1
		eye.roughness = 0.1
		var e := _mi(up, ball, eye)
		e.position = Vector3(side * 4.9, 5.3, 9.6)
		var slit := _mi(e, ball, SliceArsenal._mat(Color(0.02, 0.02, 0.02), 0.2))
		slit.scale = Vector3(0.16, 0.8, 0.3)
		slit.position = Vector3(side * 0.55, 0.05, 1.05)
		var lid := _mi(up, ball, skin)
		lid.scale = Vector3(1.25, 0.75, 1.35)
		lid.position = e.position + Vector3(side * -0.15, 1.0, -0.35)
		lid.rotation.z = side * -0.35
		for i in 5: # gold hangs at her ears
			var ring := TorusMesh.new()
			ring.inner_radius = 0.9 - i * 0.08
			ring.outer_radius = 1.15 - i * 0.08
			var q := _mi(up, ring, gold)
			q.position = Vector3(side * 8.0, 2.4 - i * 1.7, 0.5)
			q.rotation = Vector3(PI / 2, side * 0.4, 0)
	var jewel := SphereMesh.new()
	jewel.radius = 0.9
	jewel.height = 1.8
	jewel.radial_segments = 8
	jewel.rings = 4
	var red := StandardMaterial3D.new()
	red.albedo_color = Color(0.9, 0.06, 0.1)
	red.emission_enabled = true
	red.emission = Color(0.9, 0.08, 0.1)
	red.emission_energy_multiplier = 1.4
	_mi(up, jewel, red).position = Vector3(0, 8.0, 9.0) # the jewel that great serpents carry on their brow
	var crown := _mi(up, SliceRockwork.column(_oval(3.4, 1.5), [[2.6, 0.2], [1.4, 0.7], [0.5, 1.0], [-0.6, 0.9]], 3, 0.0), gold)
	crown.position = Vector3(0, 7.9, 6.2)
	crown.rotation.x = 0.35
	var hood := _mi(n, _hood(), skin)
	hood.name = "Hood"
	_mi(n, _neck(), skin).name = "Neck"
	var throat := _mi(n, _gullet(), flesh)
	var dark := SphereMesh.new() # and behind it only darkness
	dark.radius = 1.0
	dark.height = 2.0
	var night := StandardMaterial3D.new()
	night.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	night.albedo_color = Color(0.09, 0.012, 0.016)
	var deep := _mi(n, dark, night)
	deep.position = Vector3(0, -0.4, -0.9)
	deep.scale = Vector3(3.6, 2.7, 0.6)
	throat.name = "Throat"
	for m in n.find_children("*", "MeshInstance3D", true, false):
		m.extra_cull_margin = 30.0
	return n


static func _oval(a: float, b: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in 14:
		out.append(Vector2(cos(TAU * i / 14.0) * a, sin(TAU * i / 14.0) * b))
	return out


## The edge of her lips: u 0 at the hinge, 1 at the tip.
static func _rim(u: float, side: float) -> Vector3:
	var w := 8.0 * pow(maxf(1.0 - pow(u, 2.6), 0.0), 0.62)
	return Vector3(side * w, 0, u * 20.0)


static func _jaw(s: float, inner: bool) -> ArrayMesh:
	const NU := 26
	const NV := 22
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var at := func(i: int, j: int) -> Array:
		var u := i / float(NU) * 0.998
		var a := PI * j / float(NV)
		var w: float = _rim(u, 1.0).x
		var h := 0.0
		if inner:
			h = (3.2 if s > 0.0 else 2.0) * pow(sin(PI * clampf(0.16 + u * 0.8, 0.0, 1.0)), 0.7)
			w *= 0.9
		elif s > 0.0: # brow over the eyes, a long nose, nostrils
			h = lerpf(8.0, 2.4, smoothstep(0.32, 0.95, u)) + 1.3 * exp(-pow((u - 0.45) * 9.0, 2.0)) + 0.8 * exp(-pow((u - 0.88) * 14.0, 2.0))
			h *= pow(maxf(1.0 - pow(u, 9.0), 0.0), 0.5)
		else:
			h = lerpf(4.6, 2.2, u) * pow(maxf(1.0 - pow(u, 8.0), 0.0), 0.5)
		var arch := pow(sin(a), 0.75)
		var p := Vector3(cos(a) * w * (1.0 + (0.12 * sin(a) if not inner else 0.0)), arch * h * s, u * 20.0 * (0.985 if inner else 1.0))
		var mark := 0.0
		if not inner: # lips and brow lighter, bands towards the neck
			mark = smoothstep(0.35, 0.0, sin(a)) * 0.8 + 0.5 * smoothstep(0.6, 0.9, sin(u * 34.0)) * smoothstep(0.6, 0.2, u) + (0.9 if s < 0.0 else 0.0) * sin(a)
		return [p, Vector2(j / float(NV), u), Color(clampf(mark, 0.0, 1.0), 0, 0)]
	for i in NU:
		for j in NV:
			for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var v: Array = at.call(i + q[0], j + q[1])
				st.set_uv(v[1])
				st.set_color(v[2])
				st.add_vertex(v[0])
	st.index()
	st.generate_normals()
	return st.commit()


static func _tooth(r: float, long: float) -> CylinderMesh:
	var c := _taper(r, 0.03, long)
	c.radial_segments = 7
	return c


## The spread hood behind her head.
static func _hood() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var at := func(i: int, j: int) -> Array:
		var up := PI * i / 20.0
		var k := 0.5 - 0.5 * cos(up) # from under the head up and over; round at the top, and lost in the neck below
		var x := j / 16.0 * 2.0 - 1.0
		var w := 17.0 * sin(up) * lerpf(0.86, 1.06, k)
		var p := Vector3(x * w, -22.0 + k * 39.0, -4.0 - 3.0 * (1.0 - x * x) + 4.5 * x * x + 5.0 * k * k)
		var ring := exp(-pow((Vector2(absf(x) - 0.5, (k - 0.62) * 2.1).length() - 0.24) * 16.0, 2.0))
		return [p, Vector2(j / 16.0, k), Color(clampf(ring + smoothstep(0.86, 1.0, absf(x)) * 0.7, 0, 1), 0, 0)]
	for i in 20:
		for j in 16:
			for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var v: Array = at.call(i + q[0], j + q[1])
				st.set_uv(v[1] * Vector2(1.6, 1.0))
				st.set_color(v[2])
				st.add_vertex(v[0])
	st.index()
	st.generate_normals()
	return st.commit()


## Her neck, down into the sea.
static func _neck() -> ArrayMesh:
	var rows: Array = []
	for i in 15:
		var k := i / 14.0
		rows.append([Vector3(sin(k * 3.0) * 3.0, -3.0 - k * 46.0, -3.0 - 9.0 * sin(k * 2.6)), lerpf(6.5, 9.0, k)])
	return _tube(rows, 18)


static func _gullet() -> ArrayMesh:
	return _tube([[Vector3(0, -0.2, 2.2), 6.6], [Vector3(0, -0.3, -1.0), 4.6], [Vector3(0, -1.0, -4.0), 3.2], [Vector3(0, -2.5, -7.0), 2.2], [Vector3(0, -4.5, -8.5), 0.1]], 16)


static func _tube(rows: Array, sides: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var at := func(i: int, j: int) -> Array:
		var a: Vector3 = rows[maxi(i - 1, 0)][0]
		var b: Vector3 = rows[mini(i + 1, rows.size() - 1)][0]
		var way := (b - a).normalized()
		var side := Vector3.RIGHT
		var up := side.cross(way).normalized()
		var t := TAU * j / sides
		return [rows[i][0] + (side * cos(t) + up * sin(t)) * float(rows[i][1]), Vector2(j / float(sides) * 2.0, 1.0 - i / float(rows.size() - 1)), Color(0.8 * smoothstep(0.3, 0.9, sin(t)), 0, 0)]
	for i in rows.size() - 1:
		for j in sides:
			for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]:
				var v: Array = at.call(i + q[0], j + q[1])
				st.set_uv(v[1])
				st.set_color(v[2])
				st.add_vertex(v[0])
	st.index()
	st.generate_normals()
	return st.commit()


# ------------------------------------------------------------------ Lanka, a day's flight away
## A city of gold on its mountain, seen across the sea.
static func far_city() -> Node3D:
	var n := Node3D.new()
	var hill := _mi(n, SliceRockwork.column(_oval(190, 90), [[66.0, 0.34], [60.0, 0.50], [44.0, 0.58], [38.0, 0.72], [22.0, 0.78], [15.0, 0.98], [-12.0, 1.08]], 12, 9.0), SliceRockwork.stuff(Color(0.13, 0.22, 0.12)))
	hill.name = "Hill"
	var gold := StandardMaterial3D.new()
	gold.albedo_color = Color(1.0, 0.68, 0.24)
	gold.metallic = 0.6
	gold.roughness = 0.35
	gold.emission_enabled = true
	gold.emission = Color(1.0, 0.52, 0.14)
	gold.emission_energy_multiplier = 0.55
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for i in 70:
		var a := rng.randf() * TAU
		var far := sqrt(rng.randf())
		var tall := lerpf(92.0, 22.0, far) * rng.randf_range(0.8, 1.2)
		var wide := tall * 0.17 + 3.0
		var rings: Array = []
		var y := tall
		rings.append([tall * 1.16, 0.02])
		for s in 5: # storey over storey, each a little broader, with its cornice
			var k := 0.34 + s * 0.15
			rings.append([y * (1.0 - s * 0.19), k])
			rings.append([y * (1.0 - s * 0.19) - 0.02 * tall, k + 0.1])
		rings.append([-6.0, 1.0])
		var t := _mi(n, SliceRockwork.column(_oval(wide, wide * 0.8), rings, i, 0.0), gold)
		t.position = Vector3(cos(a) * far * 92.0, lerpf(62.0, 42.0, smoothstep(0.55, 1.0, far)), sin(a) * far * 42.0)
	return n
