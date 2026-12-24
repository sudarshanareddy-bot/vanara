class_name PolyStage
extends Node3D
## What every scene of the story needs: light, sky with solid clouds, sea, stones,
## and people who can be posed bone by bone. All of it flat planes, made in code.

var rng := RandomNumberGenerator.new()
var cam: Camera3D
var env: Environment
var sun: DirectionalLight3D


# ------------------------------------------------------------------ light and air
func light(sun_from: Vector3, col: Color, power: float, sky_top: Color, sky_low: Color, fill: float, haze: float, haze_col: Color) -> void:
	sun = DirectionalLight3D.new()
	add_child(sun)
	sun.look_at_from_position(sun_from, Vector3.ZERO)
	sun.light_color = col
	sun.light_energy = power
	sun.light_angular_distance = 0.6
	sun.shadow_enabled = true
	sun.shadow_blur = 0.8
	sun.shadow_normal_bias = 3.0
	sun.directional_shadow_max_distance = 36.0
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = """shader_type sky;
uniform vec3 top : source_color;
uniform vec3 low : source_color;
void sky() {
	float h = max(EYEDIR.y, 0.0);
	vec3 c = mix(low, top, smoothstep(0.0, 0.24, h));
	c += LIGHT0_COLOR * 0.10 * pow(max(dot(EYEDIR, LIGHT0_DIRECTION), 0.0), 6.0);
	COLOR = EYEDIR.y < 0.0 ? low * 0.75 : c;
}"""
	m.set_shader_parameter("top", sky_top)
	m.set_shader_parameter("low", sky_low)
	sky.sky_material = m
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = fill
	env.ambient_light_sky_contribution = 1.0
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.18
	env.ssao_enabled = true
	env.ssao_radius = 1.1
	env.ssao_intensity = 2.4
	env.glow_enabled = true
	env.glow_intensity = 0.2
	env.glow_bloom = 0.0
	env.glow_hdr_threshold = 1.3
	env.fog_enabled = haze > 0.0
	env.fog_density = haze
	env.fog_light_color = haze_col
	env.fog_sky_affect = 0.0
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.16
	env.adjustment_contrast = 1.05
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)


func lamp(at: Vector3, col: Color, power: float, far: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = at
	l.light_color = col
	l.light_energy = power
	l.omni_range = far
	l.light_size = 0.4
	add_child(l)
	return l


func look(from: Vector3, to: Vector3, fov: float, sharp := 0.0) -> void:
	cam = Camera3D.new()
	cam.fov = fov
	cam.far = 3000.0
	add_child(cam)
	cam.look_at_from_position(from, to)
	if sharp > 0.0: # what is much farther than this goes soft
		var a := CameraAttributesPractical.new()
		a.dof_blur_far_enabled = true
		a.dof_blur_far_distance = sharp
		a.dof_blur_far_transition = sharp * 2.0
		a.dof_blur_amount = 0.02
		cam.attributes = a


# ------------------------------------------------------------------ flat-faced things
static func mat(c: Color, rough := 0.85, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m


## Dark speckled stone: a fine grain over a slow change of colour.
static func stone_mat(a: Color, b: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = """shader_type spatial;
uniform vec3 a : source_color;
uniform vec3 b : source_color;
uniform sampler2D n : filter_linear_mipmap, repeat_enable;
varying vec3 p;
varying vec3 q;
void vertex() { p = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; q = abs(normalize(mat3(MODEL_MATRIX) * NORMAL)); }
float tri(float s) { vec3 w = pow(q, vec3(4.0)); w /= w.x + w.y + w.z;
	return texture(n, p.yz * s).r * w.x + texture(n, p.xz * s).r * w.y + texture(n, p.xy * s).r * w.z; }
void fragment() {
	float slow = tri(0.16); float fine = tri(1.7);
	vec3 c = mix(a, b, smoothstep(0.32, 0.68, slow));
	ALBEDO = c * mix(0.62, 1.45, smoothstep(0.25, 0.8, fine));
	ROUGHNESS = 0.78; SPECULAR = 0.35;
}"""
	var t := NoiseTexture2D.new()
	t.width = 512
	t.height = 512
	t.seamless = true
	var f := FastNoiseLite.new()
	f.frequency = 0.03
	f.fractal_octaves = 5
	t.noise = f
	m.set_shader_parameter("n", t)
	m.set_shader_parameter("a", a)
	m.set_shader_parameter("b", b)
	return m


static func flat(pts: PackedVector3Array, tris: Array, col := []) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0, tris.size(), 3):
		var p := [pts[tris[i]], pts[tris[i + 1]], pts[tris[i + 2]]]
		var n: Vector3 = (p[2] - p[0]).cross(p[1] - p[0]).normalized()
		for k in 3:
			st.set_normal(n)
			if not col.is_empty():
				st.set_color(col[i / 3])
			st.add_vertex(p[k])
	return st.commit()


## A stone: a ball knocked flat here and there. `cuts` flat sides make it a boulder.
func stone(seed_v: int, fine := 2, cuts := 9, rough := 0.10) -> ArrayMesh:
	var r := RandomNumberGenerator.new()
	r.seed = seed_v
	var b := PolySkin._ball(fine)
	var planes := []
	for i in cuts:
		planes.append([Vector3(r.randfn(), r.randfn(), r.randfn()).normalized(), r.randf_range(0.62, 0.9)])
	var pts := PackedVector3Array()
	for p: Vector3 in b[0]:
		var q := p * (1.0 + r.randf_range(-rough, rough))
		for c in planes:
			var over: float = q.dot(c[0]) - c[1]
			if over > 0.0:
				q -= c[0] * over * 0.92
		pts.append(q)
	return flat(pts, b[1])


func put(m: Mesh, material: Material, at: Vector3, size := Vector3.ONE, turn := 0.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = material
	n.position = at
	n.scale = size
	n.rotation.y = turn
	add_child(n)
	return n


func many(m: Mesh, material: Material, list: Array, shade := true) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = m
	mm.instance_count = list.size()
	for i in list.size():
		mm.set_instance_transform(i, list[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	n.material_override = material
	if not shade:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n


## Solid little clouds in a sheet that runs to the horizon.
func clouds(count: int, high: float, col: Color, away: Vector3, spread: float, big := 1.0) -> void:
	var m := mat(col, 1.0)
	m.disable_fog = true
	var shapes := []
	for k in 7:
		var pts := PackedVector3Array()
		var tris := []
		for puff in 2 + k % 3:
			var b := PolySkin._ball(2)
			var at := Vector3((puff - 1) * rng.randf_range(0.7, 1.1), 0, rng.randfn() * 0.25)
			var s := Vector3(rng.randf_range(1.0, 1.6), rng.randf_range(0.42, 0.74), rng.randf_range(0.5, 0.8)) * (1.0 if puff == 1 else 0.72)
			var o := pts.size()
			for p: Vector3 in b[0]:
				var lump := 1.0 + 0.20 * sin(p.x * 5.0 + k * 1.7 + puff) * cos(p.z * 4.0 + k) + rng.randf_range(-0.07, 0.07)
				var q := p * s * lump
				if q.y < 0.0:
					q.y *= 0.45 # flat below
				q.x *= 1.0 + 0.35 * (1.0 - absf(p.y)) # and drawn out thin at the ends
				pts.append(at + q)
			for i: int in b[1]:
				tris.append(o + i)
		shapes.append(flat(pts, tris))
	var lists := [[], [], [], [], [], [], []]
	for i in count:
		var d := rng.randf() * spread + 90.0
		var side := rng.randf_range(-0.95, 0.95) * d
		var across := away.cross(Vector3.UP).normalized()
		var s := rng.randf_range(0.35, 1.0) * rng.randf_range(0.5, 1.0) * 15.0 * big
		lists[i % 7].append(Transform3D(Basis(Vector3.UP, atan2(away.x, away.z) + rng.randf_range(-0.5, 0.5)).scaled(Vector3(s, s, s)), away * d + across * side + Vector3(0, high * rng.randf_range(0.85, 1.25), 0)))
	for k in 7:
		many(shapes[k], m, lists[k], false)


func sea(level: float, deep: Color, shine: Color) -> MeshInstance3D:
	var p := PlaneMesh.new()
	p.size = Vector2(2400, 2400)
	p.subdivide_width = 260
	p.subdivide_depth = 260
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = """shader_type spatial;
uniform vec3 deep : source_color;
uniform vec3 shine : source_color;
uniform sampler2D n : filter_linear_mipmap, repeat_enable;
varying vec3 w;
float hill(vec2 p) {
	return (sin(p.y * 0.20 + sin(p.x * 0.05) * 1.7) * 0.22 + sin(p.x * 0.11 + p.y * 0.30) * 0.05) + (texture(n, p * 0.013).r - 0.5) * 0.9;
}
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	// long soft swells: reckoned per dot, so the sheet itself can stay light
	float near = smoothstep(420.0, 20.0, length(VERTEX));
	vec3 nn = normalize(vec3(hill(w.xz - vec2(0.8, 0.0)) - hill(w.xz + vec2(0.8, 0.0)), mix(9.0, 1.9, near), hill(w.xz - vec2(0.0, 0.8)) - hill(w.xz + vec2(0.0, 0.8))));
	NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz);
	float band = texture(n, w.xz * vec2(0.0030, 0.0085)).r;
	float band2 = texture(n, w.xz * vec2(0.008, 0.06) + 0.3).r;
	float far = smoothstep(20.0, 420.0, length(VERTEX));
	ALBEDO = mix(deep, shine, smoothstep(0.40, 0.62, band) * 0.40 + smoothstep(0.45, 0.65, band2) * 0.10 + far * 0.34);
	ROUGHNESS = 0.38; SPECULAR = 0.28;
}"""
	var t := NoiseTexture2D.new()
	t.width = 512
	t.height = 512
	t.seamless = true
	t.noise = FastNoiseLite.new()
	m.set_shader_parameter("n", t)
	m.set_shader_parameter("deep", deep)
	m.set_shader_parameter("shine", shine)
	return put(p, m, Vector3(0, level, 0))


## The name of Rama, painted on a stone: thrown on it from `from`.
func name_on(at: Vector3, from: Vector3, wide: float) -> void:
	var d := Decal.new()
	d.texture_albedo = load("res://slice/poly/scenes/rama_name.png")
	d.size = Vector3(wide, wide * 1.6, wide * 0.5)
	d.upper_fade = 0.0001
	d.lower_fade = 0.0001
	d.normal_fade = 0.15
	d.modulate = Color(0.62, 0.60, 0.58)
	add_child(d)
	var y := (from - at).normalized() # a decal looks along its own -y
	var x := Vector3.UP.cross(y).normalized()
	d.global_transform = Transform3D(Basis(x, y, x.cross(y)), at)


# ------------------------------------------------------------------ people
## `aims`: bone -> the way it points, in his own space (x his left, z ahead).
## `turns`: bone -> [x, y, z] turned on top of the clip, before the aims.
const TIP := {"DEF-upper_arm": "DEF-forearm", "DEF-forearm": "DEF-hand", "DEF-hand": "DEF-f_middle.01", "DEF-thigh": "DEF-shin", "DEF-shin": "DEF-foot", "DEF-foot": "DEF-toe"}

func person(who: String, at: Vector3, face: float, size := 1.0, turns := {}, aims := {}, drop := 0.0, clip := "Idle") -> Node3D:
	var f := PolyAngada.figure(who, clip)
	add_child(f)
	f.position = at
	f.rotation.y = face
	f.scale = Vector3.ONE * size
	var anim: AnimationPlayer = f.get_meta("anim")
	anim.seek(0.4, true)
	anim.active = false
	var sk: Skeleton3D = SliceActor._find(f, "Skeleton3D")
	f.set_meta("skel", sk)
	var to := (f.global_transform.affine_inverse() * sk.global_transform).basis.orthonormalized()
	if drop != 0.0: # sitting or kneeling: the hips come down
		var h := sk.find_bone("DEF-hips")
		var g := sk.get_bone_global_pose(h)
		g.origin += to.inverse() * Vector3(0, -drop, 0)
		sk.set_bone_global_pose(h, g)
	for b in turns:
		var i := sk.find_bone(b)
		var g := sk.get_bone_global_pose(i)
		var e: Array = turns[b]
		var t := Basis.from_euler(Vector3(e[0], e[1], e[2]))
		g.basis = to.inverse() * t * to * g.basis
		sk.set_bone_global_pose(i, g)
	for b in aims: # written from the body outward
		var i := sk.find_bone(b)
		var tip := sk.find_bone(TIP[b.get_basename()] + "." + b.get_extension())
		var g := sk.get_bone_global_pose(i)
		var now := (sk.get_bone_global_pose(tip).origin - g.origin).normalized()
		var goal: Vector3 = (to.inverse() * Vector3(aims[b][0], aims[b][1], aims[b][2])).normalized()
		g.basis = Basis(Quaternion(now, goal)) * g.basis
		if aims[b].size() > 3: # and rolls about itself
			g.basis = Basis(goal, aims[b][3]) * g.basis
		sk.set_bone_global_pose(i, g)
	var hd := sk.find_bone("DEF-head") # a hero's head is small for his body
	sk.set_bone_pose_scale(hd, Vector3.ONE * 0.90)
	return f


## A great golden mace: the ball at `at`, the handle along `along`.
func gada(at: Vector3, along: Vector3, size := 1.0) -> void:
	var rings := [[-0.44, 0.0], [-0.34, 0.07], [-0.27, 0.10], [-0.24, 0.22], [-0.10, 0.31], [0.06, 0.31], [0.20, 0.22], [0.27, 0.09], [0.33, 0.11], [0.38, 0.045], [1.15, 0.04], [1.18, 0.085], [1.27, 0.07], [1.33, 0.0]]
	var pts := PackedVector3Array()
	var tris := []
	for q in rings:
		for i in 12:
			pts.append(Vector3(cos(TAU * i / 12.0) * q[1], q[0], sin(TAU * i / 12.0) * q[1]) * size)
	for k in rings.size() - 1:
		for i in 12:
			var a := k * 12 + i
			var b := k * 12 + (i + 1) % 12
			tris.append_array([a, a + 12, b, b, a + 12, b + 12])
	var m := mat(Color(0.95, 0.62, 0.10), 0.34, 0.55)
	var n := put(flat(pts, tris), m, at)
	n.basis = Basis(Quaternion(Vector3.UP, along.normalized()))


func staff(at: Vector3, low: float, tall: float) -> void:
	var pts := PackedVector3Array()
	var tris := []
	for k in 6:
		for i in 6:
			var bend := Vector3(sin(k * 1.9) * 0.035, 0, cos(k * 2.3) * 0.03)
			var wide := 0.035 + 0.012 * absf(sin(k * 2.1)) + (0.035 if k == 5 else 0.0)
			pts.append(Vector3(cos(TAU * i / 6.0) * wide, tall * k / 5.0, sin(TAU * i / 6.0) * wide) + bend)
	for k in 5:
		for i in 6:
			var a := k * 6 + i
			var b := k * 6 + (i + 1) % 6
			tris.append_array([a, a + 6, b, b, a + 6, b + 6])
	put(flat(pts, tris), mat(Color(0.34, 0.13, 0.06)), Vector3(at.x, low, at.z))


func bone_at(f: Node3D, b: String) -> Vector3:
	var sk: Skeleton3D = f.get_meta("skel")
	return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)).origin


func shoot(out: String) -> void:
	get_viewport().msaa_3d = Viewport.MSAA_4X
	for k in 12:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(out)
	print("saved; triangles ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), ", draw calls ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	get_tree().quit()
