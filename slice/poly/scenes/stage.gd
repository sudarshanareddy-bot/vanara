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


var _into: Node = null ## where put() puts things: a thing in many parts gathers them under itself

func put(m: Mesh, material: Material, at: Vector3, size := Vector3.ONE, turn := 0.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = m
	n.material_override = material
	n.position = at
	n.scale = size
	n.rotation.y = turn
	(_into if _into else self).add_child(n)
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
uniform float t = 0.0;
uniform sampler2D n : filter_linear_mipmap, repeat_enable;
varying vec3 w;
float hill(vec2 p) {
	p += vec2(0.25, 0.85) * t;
	return (sin(p.y * 0.20 + sin(p.x * 0.05) * 1.7) * 0.22 + sin(p.x * 0.11 + p.y * 0.30) * 0.05) + (texture(n, p * 0.013).r - 0.5) * 0.9;
}
void vertex() { w = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	// long soft swells: reckoned per dot, so the sheet itself can stay light
	float near = smoothstep(420.0, 20.0, length(VERTEX));
	vec3 nn = normalize(vec3(hill(w.xz - vec2(0.8, 0.0)) - hill(w.xz + vec2(0.8, 0.0)), mix(9.0, 1.9, near), hill(w.xz - vec2(0.0, 0.8)) - hill(w.xz + vec2(0.0, 0.8))));
	NORMAL = normalize((VIEW_MATRIX * vec4(nn, 0.0)).xyz);
	float band = texture(n, (w.xz + vec2(0.4, 0.9) * t) * vec2(0.0030, 0.0085)).r;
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
	clocks.append(m)
	m.set_shader_parameter("deep", deep)
	m.set_shader_parameter("shine", shine)
	return put(p, m, Vector3(0, level, 0))


## The name of Rama, painted on a stone: thrown on it from `from`.
func name_on(at: Vector3, from: Vector3, wide: float) -> Decal:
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
	return d


# ------------------------------------------------------------------ the ground under a foot
var _ground := {} ## cell -> stones that reach into it
var floor_of: Callable ## height of the bare ground at (x, z)


func solid(m: ArrayMesh, x: Transform3D) -> void: # a stone one can stand on
	var s := {"f": m.get_faces(), "x": x, "i": x.affine_inverse()}
	var r := x.basis.get_scale().length() * 0.75
	for a in range(floori(x.origin.x - r), floori(x.origin.x + r) + 1):
		for b in range(floori(x.origin.z - r), floori(x.origin.z + r) + 1):
			_ground.get_or_add(Vector2i(a, b), []).append(s)


## The first place where a line meets a stone: [point, normal], or [].
static func meet(s: Dictionary, from: Vector3, dir: Vector3) -> Array:
	var a: Vector3 = s.i * from
	var d: Vector3 = s.i.basis * dir
	var best := INF
	var out := []
	var f: PackedVector3Array = s.f
	for k in range(0, f.size(), 3):
		var p = Geometry3D.ray_intersects_triangle(a, d, f[k], f[k + 1], f[k + 2])
		if p != null:
			var t: float = (p - a).dot(d)
			if t < best:
				best = t
				var n: Vector3 = (s.i.basis.transposed() * (f[k + 2] - f[k]).cross(f[k + 1] - f[k])).normalized()
				out = [s.x * p, n if n.dot(dir) < 0.0 else -n]
	return out


func ground_at(x: float, z: float) -> Vector3:
	var y: float = floor_of.call(x, z) if floor_of.is_valid() else 0.0
	for s in _ground.get(Vector2i(floori(x), floori(z)), []):
		var h := meet(s, Vector3(x, 30, z), Vector3.DOWN)
		if not h.is_empty():
			y = maxf(y, h[0].y)
	return Vector3(x, y, z)


## Where a sole comes to rest: on what lies highest under heel, ball and sides, never down in a crack.
func tread(x: float, z: float, on: Vector3, size := 1.0) -> Vector3:
	var key := Vector3i(roundi(x * 200.0), roundi(z * 200.0), roundi(atan2(on.x, on.z) * 20.0))
	if not _treads.has(key):
		var side := Vector3(on.z, 0, -on.x) * 0.045 * size
		var y := -INF
		for k in [-0.07, 0.0, 0.07, 0.14, 0.20]:
			for w in [-1.0, 1.0]:
				var p: Vector3 = Vector3(x, 0, z) + on * float(k) * size + side * float(w)
				y = maxf(y, ground_at(p.x, p.z).y)
		_treads[key] = y
	return Vector3(x, _treads[key], z)


# ------------------------------------------------------------------ people
## A person is posed anew for every picture: a moment of a clip, the back bent as
## wanted, then feet, arms and hands brought to where they have something to do.
## A hand is never turned by hand: it follows the thing it holds and its own forearm.
var _treads := {}
var _courses := {} ## walker -> how high the ground is along his way, smoothed
var bent := {} ## who -> the most his wrists have bent, in degrees: a check

func person(who: String, at: Vector3, face: float, size := 1.0, hands := ["open", "open"], clip := "Idle") -> Node3D:
	var f := PolyAngada.figure(who, clip, hands, true)
	f.name = who
	add_child(f)
	f.position = at
	f.rotation.y = face
	f.scale = Vector3.ONE * size
	var anim: AnimationPlayer = f.get_meta("anim")
	anim.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	f.set_meta("skel", SliceActor._find(f, "Skeleton3D"))
	f.set_meta("len", anim.get_animation(clip).length)
	if f.has_meta("cloth"):
		cloths.append(f.get_meta("cloth"))
	people.append(f)
	begin(f, 0.4)
	return f


func _bone(f: Node3D, b: String) -> Transform3D: # in the world, without its size
	var sk: Skeleton3D = f.get_meta("skel")
	var g := sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b))
	return Transform3D(g.basis.orthonormalized(), g.origin)


func bone_at(f: Node3D, b: String) -> Vector3:
	return _bone(f, b).origin


func _put(f: Node3D, b: String, g: Transform3D) -> void:
	var sk: Skeleton3D = f.get_meta("skel")
	var i := sk.find_bone(b)
	var l := sk.global_transform.affine_inverse() * g
	var was := sk.get_bone_global_pose(i).basis.get_scale()
	sk.set_bone_global_pose(i, Transform3D(l.basis.orthonormalized().scaled_local(was), l.origin))


## `turns`: bone -> [x, y, z], on top of the clip, in his own space; `drop`: how far the hips come down.
func begin(f: Node3D, t: float, turns := {}, drop := 0.0, lean := Vector3.ZERO) -> void:
	var anim: AnimationPlayer = f.get_meta("anim")
	(f.get_meta("skel") as Skeleton3D).reset_bone_poses() # nothing is left of the last picture
	anim.seek(fposmod(t, f.get_meta("len")), true)
	var own := f.global_transform.basis.orthonormalized()
	if drop != 0.0 or lean != Vector3.ZERO:
		var h := _bone(f, "DEF-hips")
		h.origin += (Vector3(0, -drop, 0) + own * lean) * f.scale.y
		_put(f, "DEF-hips", h)
	for b in turns:
		var g := _bone(f, b)
		var e: Array = turns[b]
		g.basis = own * Basis.from_euler(Vector3(e[0], e[1], e[2])) * own.inverse() * g.basis
		_put(f, b, g)
	var sk: Skeleton3D = f.get_meta("skel")
	sk.set_bone_pose_scale(sk.find_bone("DEF-head"), Vector3.ONE * 0.92) # a hero's head is small for his body


## Shoulder, elbow, wrist (or hip, knee, ankle): the end goes to `goal`, the joint bends towards `pole`.
func limb(f: Node3D, a: String, b: String, c: String, goal: Vector3, pole: Vector3) -> void:
	var A := _bone(f, a)
	var B := _bone(f, b)
	var C := _bone(f, c)
	var l1 := (B.origin - A.origin).length()
	var l2 := (C.origin - B.origin).length()
	var to := goal - A.origin
	var q := clampf(to.length(), absf(l1 - l2) * 1.05, (l1 + l2) * 0.998)
	to = to.normalized()
	var ca := (l1 * l1 + q * q - l2 * l2) / (2.0 * l1 * q)
	var side := (pole - to * pole.dot(to)).normalized()
	var knee := A.origin + (to * ca + side * sqrt(maxf(0.0, 1.0 - ca * ca))) * l1
	A.basis = Basis(Quaternion((B.origin - A.origin).normalized(), (knee - A.origin).normalized())) * A.basis
	_put(f, a, A)
	B = _bone(f, b)
	C = _bone(f, c)
	B.basis = Basis(Quaternion((C.origin - B.origin).normalized(), (A.origin + to * q - B.origin).normalized())) * B.basis
	_put(f, b, B)


func _hand_rest(f: Node3D, s: String) -> Array: # [fingers, thumb side, back] in the hand bone's own space, as the hand was made
	var sk: Skeleton3D = f.get_meta("skel")
	var h := sk.get_bone_global_rest(sk.find_bone("DEF-hand." + s))
	var fi := (sk.get_bone_global_rest(sk.find_bone("DEF-f_middle.01." + s)).origin - h.origin).normalized()
	var th := (Vector3.BACK - fi * fi.z).normalized()
	var ba := th.cross(fi)
	if (ba.x < 0.0) == (s == "L"):
		ba = -ba
	var i := h.basis.orthonormalized().inverse()
	return [i * fi, i * th, i * ba]


func _turn_hand(f: Node3D, s: String, fingers: Vector3, thumb: Vector3) -> void:
	var r := _hand_rest(f, s)
	var back := thumb.cross(fingers) * signf(r[1].cross(r[0]).dot(r[2]))
	var goal := Basis(fingers, thumb, back) * Basis(r[0], r[1], r[2]).inverse()
	# the forearm rolls along, as it does in life
	var fore := _bone(f, "DEF-forearm." + s)
	var h := _bone(f, "DEF-hand." + s)
	var ax := (h.origin - fore.origin).normalized()
	var was: Vector3 = h.basis * r[1]
	was = (was - ax * was.dot(ax)).normalized()
	var now := (thumb - ax * thumb.dot(ax)).normalized()
	fore.basis = Basis(ax, was.signed_angle_to(now, ax) * 0.6) * fore.basis
	_put(f, "DEF-forearm." + s, fore)
	_put(f, "DEF-hand." + s, Transform3D(goal.orthonormalized(), _bone(f, "DEF-hand." + s).origin))
	bent[f.name + " " + s] = maxf(bent.get(f.name + " " + s, 0.0), rad_to_deg(ax.angle_to(fingers)))


## The fist closes round a shaft at `at`, whose upper end (thumb side) points along `up`.
func grip(f: Node3D, s: String, at: Vector3, up: Vector3, elbow := Vector3.ZERO) -> void:
	up = up.normalized()
	if elbow == Vector3.ZERO:
		elbow = f.global_transform.basis.orthonormalized() * Vector3(0.5 if s == "L" else -0.5, -1.0, -0.35)
	var k := f.scale.y
	var fore := (at - bone_at(f, "DEF-upper_arm." + s)).normalized()
	for n in 4:
		var fi := (fore - up * fore.dot(up)).normalized()
		var r := _hand_rest(f, s)
		var back := up.cross(fi) * signf(r[1].cross(r[0]).dot(r[2]))
		limb(f, "DEF-upper_arm." + s, "DEF-forearm." + s, "DEF-hand." + s, at - (fi * 0.1075 - back * 0.040) * k, elbow)
		fore = (bone_at(f, "DEF-hand." + s) - bone_at(f, "DEF-forearm." + s)).normalized()
		if n == 3:
			_turn_hand(f, s, fi, up)


## The palm lies on a surface at `at`; `out` points away from it, the fingers run along `fingers`.
func palm(f: Node3D, s: String, at: Vector3, out: Vector3, fingers: Vector3, elbow := Vector3.ZERO) -> void:
	out = out.normalized()
	fingers = (fingers - out * fingers.dot(out)).normalized()
	if elbow == Vector3.ZERO:
		elbow = f.global_transform.basis.orthonormalized() * Vector3(0.6 if s == "L" else -0.6, -1.0, -0.2)
	var k := f.scale.y
	limb(f, "DEF-upper_arm." + s, "DEF-forearm." + s, "DEF-hand." + s, at - fingers * 0.085 * k + out * 0.026 * k, elbow)
	var r := _hand_rest(f, s)
	_turn_hand(f, s, fingers, out.cross(fingers) * signf(r[2].cross(r[0]).dot(r[1])))


## An arm held out towards `to`, the hand going on in its line.
func point(f: Node3D, s: String, to: Vector3, stretch := 0.97, elbow := Vector3.ZERO, thumb := Vector3.UP) -> void:
	var a := bone_at(f, "DEF-upper_arm." + s)
	var d := (to - a).normalized()
	var l := (bone_at(f, "DEF-forearm." + s) - a).length() + (bone_at(f, "DEF-hand." + s) - bone_at(f, "DEF-forearm." + s)).length()
	limb(f, "DEF-upper_arm." + s, "DEF-forearm." + s, "DEF-hand." + s, a + d * l * stretch, elbow if elbow != Vector3.ZERO else Vector3.DOWN)
	var fi := (bone_at(f, "DEF-hand." + s) - bone_at(f, "DEF-forearm." + s)).normalized()
	_turn_hand(f, s, fi, (thumb - fi * thumb.dot(fi)).normalized())


## What a hand holds lies in this frame: y along the shaft, -x where the knuckles point.
func in_hand(f: Node3D, s: String) -> Transform3D:
	var h := _bone(f, "DEF-hand." + s)
	var r := _hand_rest(f, s)
	var fi: Vector3 = h.basis * r[0]
	var up: Vector3 = h.basis * r[1]
	return Transform3D(Basis(-fi, up, (-fi).cross(up)), h.origin + (fi * 0.1075 - h.basis * r[2] * 0.040) * f.scale.y)


## Both feet on the ground, `l` and `r`: [x, z, turn, lift, tip] in his own space.
func feet(f: Node3D, l: Array, r: Array) -> void:
	for q in [["L", l], ["R", r]]:
		var p: Vector3 = f.global_transform * Vector3(q[1][0], 0, q[1][1])
		var on := f.global_transform.basis.orthonormalized() * Basis(Vector3.UP, q[1][2]) * Vector3.BACK
		foot(f, q[0], tread(p.x, p.z, on, f.scale.y) + Vector3.UP * (q[1][3] if q[1].size() > 3 else 0.0), q[1][2], q[1][4] if q[1].size() > 4 else 0.0)


func foot(f: Node3D, s: String, at: Vector3, turn: float, tip := 0.0) -> void:
	var sk: Skeleton3D = f.get_meta("skel")
	var own := f.global_transform.basis.orthonormalized()
	var rest := sk.get_bone_global_rest(sk.find_bone("DEF-foot." + s))
	var high: float = (rest.origin.y - 0.012) * f.scale.y
	var ahead := own * Basis(Vector3.UP, turn) * Vector3.BACK
	var long: float = (sk.get_bone_global_rest(sk.find_bone("DEF-toe." + s)).origin - rest.origin).length() * f.scale.y
	limb(f, "DEF-thigh." + s, "DEF-shin." + s, "DEF-foot." + s, at + Vector3.UP * (high + maxf(0.0, sin(tip)) * long) + ahead * (1.0 - cos(tip)) * long, ahead) # the heel lifts, the ball of the foot stays down
	_put(f, "DEF-foot." + s, Transform3D(own * Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, tip) * rest.basis.orthonormalized(), _bone(f, "DEF-foot." + s).origin))
	_put(f, "DEF-toe." + s, Transform3D(own * Basis(Vector3.UP, turn) * Basis(Vector3.RIGHT, tip * 0.3) * sk.get_bone_global_rest(sk.find_bone("DEF-toe." + s)).basis.orthonormalized(), _bone(f, "DEF-toe." + s).origin))


## Walking: the feet stay where they are set down. `s`: how far he has come along `path`.
func walk(f: Node3D, path: Callable, s: float, stride := 0.62, wide := 0.11, t := 0.0, turns := {}, drop := 0.05, lift := 0.16) -> void:
	var at: Vector3 = path.call(s)
	var on: Vector3 = (path.call(s + 0.2) - at) * Vector3(1, 0, 1)
	var here := _course(f, path, s, stride, wide)
	f.position = Vector3(at.x, here - 0.02, at.z)
	f.rotation.y = atan2(on.x, on.z)
	var ph := s / stride
	begin(f, t, turns, drop + 0.012 * cos(ph * TAU))
	for q in [["L", 0.0], ["R", 1.0]]:
		var c: float = ph - q[1] # this foot is set down at even counts of its own
		var k: float = floorf(c / 2.0) * 2.0 + q[1]
		var u: float = (ph - k) / 2.0 # 0..1: from one setting down to the next
		var go := smoothstep(0.55, 1.0, u)
		var p0 := _step(path, k * stride + stride * 0.55, wide if q[0] == "L" else -wide)
		var p1 := _step(path, (k + 2.0) * stride + stride * 0.55, wide if q[0] == "L" else -wide)
		var way_on := p0.lerp(p1, go)
		way_on.y = lerpf(p0.y, p1.y, smoothstep(0.0, 1.0, go)) + maxf(lift, absf(p1.y - p0.y) * 0.6 + 0.04) * sin(go * PI)
		foot(f, q[0], way_on, 0.08 if q[0] == "L" else -0.08, minf(0.55, lift * 3.4) * smoothstep(0.42, 0.62, u) * (1.0 - smoothstep(0.7, 1.0, u)))


func _step(path: Callable, s: float, side: float) -> Vector3:
	var a: Vector3 = path.call(s)
	var on: Vector3 = ((path.call(s + 0.1) - a) * Vector3(1, 0, 1)).normalized()
	var p := a + Vector3(on.z, 0, -on.x) * side
	return tread(p.x, p.z, on)


## The height he walks at: midway between the footholds behind and before him, one flowing line.
func _course(f: Node3D, path: Callable, s: float, stride: float, wide: float) -> float:
	var c: Dictionary = _courses.get_or_add(f, {})
	var x := s / stride
	var sum := 0.0
	var all := 0.0
	for k in range(floori(x) - 3, floori(x) + 4):
		if not c.has(k):
			c[k] = _step(path, k * stride + stride * 0.55, wide if posmod(k, 2) == 0 else -wide).y
		var w := exp(-pow((x + 0.0 - k) / 1.3, 2.0))
		sum += float(c[k]) * w
		all += w
	return sum / all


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


func holder(build: Callable) -> Node3D: # a thing in several parts, made round its grip, y along the shaft
	var n := Node3D.new()
	add_child(n)
	_into = n
	build.call()
	_into = null
	return n


func rod(a: Vector3, b: Vector3, wide: Array, m: Material, sides := 7) -> void:
	var pts := PackedVector3Array()
	var tris := []
	var len := (b - a).length()
	for k in wide.size():
		for i in sides:
			pts.append(Vector3(cos(TAU * i / sides) * wide[k], len * k / (wide.size() - 1.0), sin(TAU * i / sides) * wide[k]))
	for k in wide.size() - 1:
		for i in sides:
			var p := k * sides + i
			var q := k * sides + (i + 1) % sides
			tris.append_array([p, p + sides, q, q, p + sides, q + sides])
	put(flat(pts, tris), m, a).basis = Basis(Quaternion(Vector3.UP, (b - a).normalized()))


func staff() -> Node3D: # held 1.25 above its foot
	return holder(func() -> void: rod(Vector3(0, -1.25, 0), Vector3(0, 0.95, 0), [0.020, 0.024, 0.019, 0.023, 0.018, 0.026, 0.050], mat(Color(0.34, 0.13, 0.06))))


# ------------------------------------------------------------------ one picture, or a film
## pic at=2.5 out=x.png   or   film out=folder from=0 to=7 (24 pictures a second)
var people: Array[Node3D] = []
var cloths: Array[PolyCloth] = []
var clocks := [] ## materials that move with the time of the scene
var opt := {"out": "/tmp/x.png", "at": "1.0", "from": "0", "to": "6", "fps": "24"}

func options() -> void:
	for a in OS.get_cmdline_user_args():
		opt[a.get_slice("=", 0)] = a.get_slice("=", 1)


func play(moment: Callable) -> void:
	get_viewport().msaa_3d = Viewport.MSAA_4X
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM)
	if opt.has("measure"):
		_measure(moment)
		return
	var film: bool = opt.has("film")
	var n := int((float(opt.to) - float(opt.from)) * float(opt.fps)) if film else 1
	for i in n:
		var t := float(opt.from) + i / float(opt.fps) if film else float(opt.at)
		if i == 0: # the cloth has been hanging for a while when the picture begins
			for k in 36:
				moment.call(maxf(t - (36 - k) / 24.0, 0.0))
				for c in cloths:
					c.step(1.0 / 24.0)
		moment.call(t)
		for c in cloths:
			c.step(1.0 / float(opt.fps))
		PolyGreen.wind().set_shader_parameter("t", t)
		for m: ShaderMaterial in clocks:
			m.set_shader_parameter("t", t)
		for k in (8 if i == 0 else 1):
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image()
		if film:
			im.save_jpg("%s/%04d.jpg" % [opt.out, int(float(opt.from) * float(opt.fps)) + i], 0.95)
		else:
			im.save_png(opt.out)
	for w in bent:
		if not opt.has("film"):
			prints("bend", w, roundi(bent[w]))
		if bent[w] > 62.0:
			print("WRIST ", w, " ", roundi(bent[w]))
	print("saved")
	get_tree().quit()


## measure=1 from= to= : no pictures; how steady everybody stands. For each person, over the whole time:
## the largest step of the hips from one picture to the next beyond a smooth course, how far a sole goes
## into the ground or a resting one hangs above it, and how far a resting foot slides (all in cm).
func _measure(moment: Callable) -> void:
	var dt := 1.0 / float(opt.fps)
	var log := {}
	for i in roundi((float(opt.to) - float(opt.from)) / dt):
		moment.call(float(opt.from) + i * dt)
		for f in people:
			var hip := bone_at(f, "DEF-hips")
			var row := [hip.y]
			for q in ["L", "R"]:
				var sk: Skeleton3D = f.get_meta("skel")
				var at := bone_at(f, "DEF-foot." + q)
				var sole: float = at.y - (sk.get_bone_global_rest(sk.find_bone("DEF-foot." + q)).origin.y - 0.012) * f.scale.y
				var toe := bone_at(f, "DEF-toe." + q)
				var tip: float = toe.y - (sk.get_bone_global_rest(sk.find_bone("DEF-toe." + q)).origin.y - 0.012) * f.scale.y
				var on := ((toe - at) * Vector3(1, 0, 1)).normalized()
				var under := tread(at.x, at.z, on, f.scale.y).y
				row.append_array([sole - under, tip - under, at])
			log.get_or_add(f.name, []).append(row)
	for w in log:
		var l: Array = log[w]
		var jerk := 0.0
		var low := INF
		var high := -INF
		var sink := 0.0
		var rise := 0.0
		var slide := 0.0
		for i in l.size():
			low = minf(low, l[i][0])
			high = maxf(high, l[i][0])
			if i > 1:
				jerk = maxf(jerk, absf(l[i][0] - 2.0 * l[i - 1][0] + l[i - 2][0]))
			for q in [1, 4]:
				if i > 0 and (l[i][q + 2] - l[i - 1][q + 2]).length() < 0.004: # at rest
					sink = maxf(sink, -minf(l[i][q], l[i][q + 1]))
					rise = maxf(rise, l[i][q])
				if i > 0:
					var go: Vector3 = l[i][q + 2] - l[i - 1][q + 2]
					if minf(l[i][q], l[i - 1][q]) < 0.03:
						slide = maxf(slide, Vector2(go.x, go.z).length() if go.length() < 0.02 else 0.0)
		print("%-20s hips move %5.1f  jump %5.2f | sinks %5.1f  hangs %5.1f  slides %4.2f" % [w, (high - low) * 100, jerk * 100, sink * 100, rise * 100, slide * 100])
	get_tree().quit()
