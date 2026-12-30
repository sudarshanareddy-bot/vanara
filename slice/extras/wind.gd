class_name SliceWind
extends SliceExtra
## Chapter 4: Vayu's wind grows. Put it FIRST among a level's extras, the others ask it what blows where.
##   step 1: a gust (powers.gd), and in the air it lifts him
##   step 2: he keeps the button down and the wind blows on, wherever he points, until he lets go
##   step 3: where he lets go of that wind it stays, as a whirlwind, and draws in smoke, leaves and arrows
## grows: [{"when": [facts], "step": 2}]. What answers to wind asks at(place), or whirl(place).

const LONG := 16.0 ## metres a steady wind reaches,
const ARC := 46.0 ## and how wide it opens, in degrees
const SURE := 0.35 ## seconds of holding until it is more than a gust
const STAYS := 12.0 ## seconds a whirlwind stands
const DRAWS := 5.0 ## metres from which it draws smoke and arrows
const MOST := 2

signal set_down(p: Vector3) ## a whirlwind of his begins to turn here

var steady := 0.0 ## 0 no wind, 1 all of it
var dir := Vector3.FORWARD
var from := Vector3.ZERO
var whirls: Array[Dictionary] = [] ## {at, t, own, node, k}
var held := false ## a check may hold the button for him
var _hold := 0.0
var _pulse := {} ## the last gust: {from, dir, far, t}
var _lifted := false ## it carries one leap further, it does not make him fly
var _streams: Node3D
var _mat: ShaderMaterial
var _breath := 0.0
var _voice := 0.0


static func of(level: SliceLevel) -> SliceWind:
	for x in level.extras:
		if x is SliceWind:
			return x
	return null


func first() -> Dictionary:
	return {"grows": []}


func begin() -> void:
	if lv.gifts is SlicePowers:
		(lv.gifts as SlicePowers).lifts = true
	_mat = ShaderMaterial.new()
	_mat.shader = _shader(STREAM)
	_mat.set_shader_parameter("noise", SliceRakshasa.noise())
	_streams = Node3D.new()
	_streams.top_level = true
	add_child(_streams)
	var n := MeshInstance3D.new()
	n.mesh = _ribbons()
	n.material_override = _mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.extra_cull_margin = LONG
	n.set_meta("dressed", true)
	_streams.add_child(n)
	_streams.visible = false


# ------------------------------------------------------------------ what the others ask
## The wind at a place, as a push: its way, and how strong (0 to 1). wide: how big the thing there is.
func at(p: Vector3, wide := 1.0) -> Vector3:
	var out := Vector3.ZERO
	if steady > 0.0:
		out = dir * steady * _share(p, from, dir, LONG, ARC, wide)
	if not _pulse.is_empty():
		var g: Vector3 = _pulse.dir * _share(p, _pulse.from, _pulse.dir, _pulse.far, SlicePowers.WIND_ARC, wide)
		if g.length() > out.length():
			out = g
	return out


func _share(p: Vector3, a: Vector3, way: Vector3, far: float, arc: float, wide: float) -> float:
	var to := (p - a) * Vector3(1, 0, 1)
	var l := to.length()
	if l < wide + 1.0:
		return 1.0
	if l - wide > far or absf(p.y - a.y) > 9.0:
		return 0.0
	return 1.0 if rad_to_deg(way.angle_to(to)) < arc * 0.5 + rad_to_deg(atan(wide / l)) else 0.0


## The nearest whirlwind that reaches this place, or {}.
func whirl(p: Vector3, r := DRAWS) -> Dictionary:
	var best := {}
	var least := r
	for w in whirls:
		var far: float = Vector2(w.at.x - p.x, w.at.z - p.z).length()
		if far < least and absf(w.at.y - p.y) < 6.0:
			least = far
			best = w
	return best


func blowing() -> bool:
	return _hold > SURE


# ------------------------------------------------------------------ every frame
func gifted(what: String, a: Vector3, way: Vector3, reach: float) -> void:
	if what == "vayu":
		_pulse = {"from": a, "dir": way, "far": reach, "t": 0.45}
		if lv.hero.mover.state == "air":
			_lifted = true


func again() -> void:
	_stop(false)
	for w in whirls:
		w.t = minf(w.t, 0.5)


func tick(dt: float) -> void:
	for g: Dictionary in d.grows:
		if lv.gifts.grown("vayu") < int(g.step) and lv.story.holds(g.when):
			lv.gifts.grow("vayu", int(g.step))
	if not _pulse.is_empty():
		_pulse.t -= dt
		if _pulse.t <= 0.0:
			_pulse = {}
	var h := lv.hero
	if h.mover.grounded() or h.mover.perch or h.mover.state in ["wall", "cliff", "swim"]:
		_lifted = false
	if lv.gifts is SlicePowers:
		(lv.gifts as SlicePowers).lifts = not _lifted
	_tick_hold(h, dt)
	_tick_whirls(dt)


func _down() -> bool:
	var g := lv.gifts
	return held or (g._after or g is SlicePowers and (g as SlicePowers)._click) and (Input.is_action_pressed("s_attack") or Input.is_action_pressed("s_heavy"))


func _tick_hold(h: SliceHero, dt: float) -> void:
	var real := dt / maxf(Engine.time_scale, 0.01)
	var may: bool = lv.gifts.now() == "vayu" and lv.gifts.grown("vayu") >= 2 and not h.dead and not lv.gifts.silent and lv.mode == "play"
	# only a wind that has just been let go blows on: the button alone does nothing
	if may and _down() and (_hold > 0.0 or not _pulse.is_empty() or held):
		_hold += real
	elif _hold > 0.0:
		_stop(may)
	if _hold <= SURE:
		steady = move_toward(steady, 0.0, dt * 3.0)
		_streams.visible = steady > 0.02
		_mat.set_shader_parameter("strong", steady)
		return
	var aim := (lv.gifts as SlicePowers).aim
	if SliceKeys.pad:
		lv.gifts.pad.far = LONG * 0.75
		lv.gifts.pad.move(real)
		lv.gifts.pad.pinned = h.position + lv.gifts.pad.off
	aim.point(LONG * 0.75, 2.0)
	dir = dir.slerp(aim.dir, clampf(dt * 9.0, 0.0, 1.0)).normalized() if steady > 0.05 and dir.dot(aim.dir) > -0.95 else aim.dir
	from = h.position
	steady = move_toward(steady, 1.0, dt * 3.5)
	if h.mover.grounded() and not h.attacking():
		h.facing = lerp_angle(h.facing, atan2(dir.x, dir.z), clampf(dt * 12.0, 0.0, 1.0))
	if lv.gifts.grown("vayu") >= 3:
		aim.ok = true
		aim.area("ring", aim.spot, {"far": 1.5})
	aim.show_pointer()
	_streams.visible = true
	_streams.global_transform = Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.z)), from + Vector3(0, 0.9, 0))
	_mat.set_shader_parameter("strong", steady)
	_mat.set_shader_parameter("col", Color(lv.gifts.col("vayu"), 0.75))
	lv.weather.gust = maxf(lv.weather.gust, 2.2)
	_voice -= dt
	if _voice <= 0.0:
		_voice = 0.55
		lv.audio.play_at("swing2", from, -5.0, 0.36)
	_breath -= dt
	if _breath <= 0.0:
		_breath = 0.09
		var b := SliceBits.of(lv)
		var p := from + dir * randf_range(1.0, 7.0) + dir.cross(Vector3.UP) * randf_range(-1.5, 1.5)
		var y := maxf(lv.height_at(p.x, p.z), SliceCountry.WATER)
		if absf(y - from.y) < 4.0:
			b.throw("leaf", 3, Vector3(p.x, y + 0.2, p.z), {"dir": dir + Vector3.UP * 0.2, "spread": 14.0, "speed": [8.0, 15.0], "round": 0.8, "high": 1.6, "fall": 1.2, "drag": 0.9, "life": [0.8, 1.7], "size": [0.10, 0.2], "spin": 2.4, "colours": [Color(0.42, 0.6, 0.18), Color(0.8, 0.62, 0.2), Color(0.55, 0.42, 0.16)]})
		for i in 3:
			lv.brush.touch(from + dir.rotated(Vector3.UP, randf_range(-0.35, 0.35)) * randf_range(1.5, 11.0), dir * 10.0, 1.4)
	for e in lv.demons:
		if is_instance_valid(e) and not e.dead and not e is SliceBoss and at(e.position, e.radius).length() > 0.4:
			e.nudge(dir * (1.6 if e.heavy() else 4.6) * dt)
	for q in lv.bolts:
		if at(q.node.global_position, 0.5).length() > 0.4 and q.dir.dot(dir) < 0.5:
			q.dir = (dir + Vector3.UP * 0.4).normalized()
			q.dmg = 0.0
			q.life = minf(q.life, 0.6)


## He lets go. From the third step on the wind stays where he pointed.
func _stop(stays: bool) -> void:
	var was := _hold
	_hold = 0.0
	if SliceKeys.pad:
		lv.gifts.pad.pinned = SlicePadAim.NEVER
	if not lv.gifts is SlicePowers:
		return
	var aim := (lv.gifts as SlicePowers).aim
	var spot := aim.spot
	if not aim.on:
		aim.stop()
	if stays and was > SURE and lv.gifts.grown("vayu") >= 3:
		raise(spot)


# ------------------------------------------------------------------ the whirlwind
func raise(p: Vector3, secs := STAYS, own := true) -> Dictionary:
	if own:
		var mine := whirls.filter(func(w): return w.own and w.t > 0.6)
		if mine.size() >= MOST:
			mine[0].t = 0.6
	var w := {"at": p, "t": secs, "own": own, "k": 0.0, "node": _funnel()}
	add_child(w.node)
	w.node.global_position = p
	w.node.scale = Vector3.ONE * 0.05
	whirls.append(w)
	if own:
		lv.audio.play_at("swing2", p, 2.0, 0.3)
		SliceBits.of(lv).wave(p + Vector3(0, 0.1, 0), 3.0, Color(0.85, 1.0, 0.94, 0.8), 0.5)
		set_down.emit(p)
	return w


func _tick_whirls(dt: float) -> void:
	for w in whirls.duplicate():
		w.t -= dt
		w.k = move_toward(w.k, 1.0 if w.t > 0.6 else 0.0, dt * 1.8)
		if w.t <= 0.0 and w.k <= 0.0:
			w.node.queue_free()
			whirls.erase(w)
			continue
		var s := smoothstep(0.0, 1.0, w.k)
		w.node.global_position = w.at
		w.node.scale = Vector3(0.25 + 0.75 * s, maxf(s, 0.03), 0.25 + 0.75 * s) * (1.0 if w.own else 0.6)
		if randf() < dt * 9.0:
			SliceBits.of(lv).throw("puff", 2, w.at + Vector3(0, 0.1, 0), {"ring": 0.7, "dir": Vector3.UP, "spread": 60.0, "speed": [0.6, 1.8], "out": [0.6, 1.6], "fall": -0.6, "drag": 1.8, "life": [0.5, 1.0], "size": [0.2, 0.45], "colours": SliceFx.earth_at(lv, w.at)})
		if not w.own or w.t <= 0.6:
			continue
		for q in lv.bolts: # arrows that come near curve in and are lost
			var to: Vector3 = w.at + Vector3(0, 2.0, 0) - q.node.global_position
			if to.length() < DRAWS + 1.0:
				q.dir = q.dir.slerp((to.normalized() + Vector3.UP * 0.4).normalized(), clampf(dt * 9.0, 0.0, 1.0)).normalized()
				q.dmg = 0.0
				q.life = minf(q.life, 0.5)
		for e in lv.demons:
			if not is_instance_valid(e) or e.dead or e is SliceBoss or e.state == "emerge":
				continue
			var to: Vector3 = (w.at - e.position) * Vector3(1, 0, 1)
			var far := to.length()
			if far < 4.2 and absf(e.position.y - w.at.y) < 3.0:
				var pull := to.normalized() * 2.6 + to.normalized().cross(Vector3.UP) * 2.2
				e.nudge(pull * (0.4 if e.heavy() else 1.0) * dt)
				if far < 1.6 and e.state != "dazed" and not w.has(e):
					w[e] = true # each of them only once: it is no prison
					e.daze(2.2)


# ------------------------------------------------------------------ how it looks
static var _shaders := {}


static func _shader(code: String) -> Shader:
	if not _shaders.has(code):
		var s := Shader.new()
		s.code = code
		_shaders[code] = s
	return _shaders[code]


const STREAM := """
shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, shadows_disabled, depth_draw_never;
uniform vec4 col : source_color = vec4(0.8, 1.0, 0.92, 0.75);
uniform float strong = 0.0;
uniform sampler2D noise : repeat_enable;
void vertex() {
	float w = sin(UV.x * 7.0 - TIME * 5.0 + COLOR.r * 20.0);
	VERTEX.y += w * 0.10 * UV.x;
	VERTEX.x += cos(UV.x * 5.0 - TIME * 4.0 + COLOR.r * 31.0) * 0.14 * UV.x;
}
void fragment() {
	float run = fract(UV.x * 1.2 - TIME * (1.1 + COLOR.r * 0.5) + COLOR.r * 7.0);
	float a = smoothstep(0.0, 0.25, run) * (1.0 - smoothstep(0.45, 0.9, run));
	float side = abs(UV.y * 2.0 - 1.0);
	a *= smoothstep(1.0, 0.2, side) * smoothstep(0.02, 0.14, UV.x) * smoothstep(1.0, 0.7, UV.x);
	ALBEDO = mix(col.rgb, vec3(1.0), 0.5);
	ALPHA = a * col.a * strong;
}
"""

const FUNNEL := """
shader_type spatial;
render_mode blend_mix, cull_disabled, shadows_disabled, depth_draw_never, specular_disabled;
uniform sampler2D noise : repeat_enable;
uniform float shell = 0.0;
uniform vec3 dust : source_color = vec3(0.74, 0.68, 0.55);
uniform vec3 light : source_color = vec3(0.90, 1.0, 0.94);
uniform float dark = 0.0;
void vertex() {
	float y = UV.y;
	VERTEX.x += sin(TIME * 1.9 + y * 4.0) * 0.42 * y * y + sin(TIME * 3.7 + y * 9.0) * 0.08 * y;
	VERTEX.z += cos(TIME * 1.6 + y * 4.6) * 0.42 * y * y;
}
void fragment() {
	float turn = TIME * mix(1.9, 1.0, UV.y) * (1.0 + shell * 0.3);
	float lean = UV.y * 0.7; // the bands climb as they go round
	vec2 p = vec2(UV.x - turn * 0.5 + lean, UV.y * 1.7 - TIME * 0.22 + shell * 0.37);
	float n = texture(noise, p * vec2(1.0, 1.6)).r;
	float m = texture(noise, p * vec2(2.0, 5.0) + 0.3).r;
	float streak = smoothstep(0.40, 0.70, n * 0.55 + m * 0.5);
	float face = abs(dot(normalize(NORMAL), VIEW));
	float soft = smoothstep(0.03, 0.55, face); // torn air has no edge
	float ragged = 0.62 + 0.5 * n;
	float ends = smoothstep(0.0, 0.10, UV.y) * (1.0 - smoothstep(0.45, 1.0, UV.y / ragged));
	vec3 tone = mix(dust, light, clamp(streak * 0.7 + UV.y * 0.25, 0.0, 1.0));
	ALBEDO = mix(tone, vec3(0.10, 0.095, 0.10), dark * (0.55 + 0.45 * (1.0 - streak)));
	BACKLIGHT = ALBEDO * 0.35;
	ALPHA = clamp((0.10 + 0.80 * streak) * ends * soft * (0.60 + dark * 0.35), 0.0, 0.92);
}
"""

const LEAVES := """
shader_type spatial;
render_mode cull_disabled, shadows_disabled;
varying vec3 tone;
void vertex() {
	float s = INSTANCE_CUSTOM.x;
	float y = fract(INSTANCE_CUSTOM.y + TIME * (0.12 + 0.1 * s));
	float r = 0.45 + pow(y, 1.25) * 2.0 + 0.35 * sin(s * 40.0);
	float a = INSTANCE_CUSTOM.z * 6.2832 - TIME * (6.5 - 3.6 * y);
	float t = TIME * (4.0 + 6.0 * s) + s * 30.0;
	mat2 roll = mat2(vec2(cos(t), sin(t)), vec2(-sin(t), cos(t)));
	vec3 v = VERTEX * smoothstep(0.0, 0.08, y) * (1.0 - smoothstep(0.85, 1.0, y));
	v.xy = roll * v.xy;
	v.yz = roll * v.yz;
	VERTEX = v + vec3(cos(a) * r + sin(TIME * 1.9 + y * 4.0) * 0.42 * y * y, y * 4.2 + 0.1, sin(a) * r);
	tone = COLOR.rgb;
}
void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	if (q.x * q.x * 5.0 + q.y * q.y > 1.0 - abs(q.y) * 0.3) discard;
	ALBEDO = tone;
	BACKLIGHT = tone * 0.5;
	ROUGHNESS = 0.8;
}
"""

const HIGH := 4.4

static var _funnel_mesh: ArrayMesh
static var _leaf_mesh: MultiMesh
static var _ribbon_mesh: ArrayMesh


## Two shells of torn air and dust, wide above and narrow below, and the leaves that turn in it.
static func _funnel() -> Node3D:
	var n := Node3D.new()
	for i in 3:
		var m := MeshInstance3D.new()
		m.name = "Shell%d" % i
		m.mesh = _cone()
		m.scale = Vector3(1.0 - 0.3 * i, 1.0 - 0.1 * i, 1.0 - 0.3 * i)
		var s := ShaderMaterial.new()
		s.shader = _shader(FUNNEL)
		s.set_shader_parameter("noise", SliceRakshasa.noise())
		s.set_shader_parameter("shell", float(i))
		m.material_override = s
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.set_meta("dressed", true)
		n.add_child(m)
	if _leaf_mesh == null:
		var q := QuadMesh.new()
		q.size = Vector2(0.24, 0.34)
		_leaf_mesh = MultiMesh.new()
		_leaf_mesh.transform_format = MultiMesh.TRANSFORM_3D
		_leaf_mesh.use_colors = true
		_leaf_mesh.use_custom_data = true
		_leaf_mesh.mesh = q
		_leaf_mesh.instance_count = 70
		var rng := RandomNumberGenerator.new()
		rng.seed = 3
		var tones := [Color(0.40, 0.58, 0.16), Color(0.78, 0.60, 0.18), Color(0.58, 0.40, 0.14), Color(0.30, 0.46, 0.14)]
		for i in 70:
			_leaf_mesh.set_instance_transform(i, Transform3D())
			_leaf_mesh.set_instance_color(i, tones[i % 4])
			_leaf_mesh.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), 0))
		_leaf_mesh.custom_aabb = AABB(Vector3(-3.5, 0, -3.5), Vector3(7, HIGH + 0.5, 7))
	var l := MultiMeshInstance3D.new()
	l.name = "Leaves"
	l.multimesh = _leaf_mesh
	var lm := ShaderMaterial.new()
	lm.shader = _shader(LEAVES)
	l.material_override = lm
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.set_meta("dressed", true)
	n.add_child(l)
	return n


## How much smoke is in it, 0 to 1: it turns black.
static func blacken(w: Dictionary, k: float) -> void:
	for i in 3:
		(w.node.get_node("Shell%d" % i).material_override as ShaderMaterial).set_shader_parameter("dark", k)


static func _cone() -> ArrayMesh:
	if _funnel_mesh:
		return _funnel_mesh
	const A := 28
	const B := 14
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in B + 1:
		var v := float(j) / B
		var r := 0.34 + 1.9 * pow(v, 1.25) + 0.12 * sin(v * 9.0)
		for i in A + 1:
			var a := TAU * i / A
			st.set_uv(Vector2(float(i) / A, v))
			st.set_normal(Vector3(cos(a), -0.35, sin(a)).normalized())
			st.add_vertex(Vector3(cos(a) * r, v * HIGH, sin(a) * r))
	for j in B:
		for i in A:
			var k := j * (A + 1) + i
			for x in [k, k + 1, k + A + 1, k + 1, k + A + 2, k + A + 1]:
				st.add_index(x)
	_funnel_mesh = st.commit()
	_funnel_mesh.custom_aabb = AABB(Vector3(-3.2, 0, -3.2), Vector3(6.4, HIGH, 6.4))
	return _funnel_mesh


## Long bands of air that open like a fan, z ahead.
static func _ribbons() -> ArrayMesh:
	if _ribbon_mesh:
		return _ribbon_mesh
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 24
	for i in 22:
		var side := rng.randf_range(-1.0, 1.0)
		var y := rng.randf_range(-0.75, 1.5)
		var luck := rng.randf()
		var thin := rng.randf_range(0.02, 0.055)
		var was := []
		for j in N + 1:
			var u := float(j) / N
			var z := 0.5 + u * (LONG - 1.0)
			var p := Vector3(side * (0.2 + z * 0.36) + sin(u * 6.0 + i) * 0.16, y * (0.35 + 0.65 * u) + sin(u * 5.0 + i * 1.7) * 0.14, z)
			var w := thin * (0.5 + u)
			var row := [p + Vector3(0, w, 0), p - Vector3(0, w, 0), u]
			if not was.is_empty():
				for q in [[was, 0], [was, 1], [row, 1], [was, 0], [row, 1], [row, 0]]:
					st.set_color(Color(luck, 0, 0))
					st.set_uv(Vector2(q[0][2], q[1]))
					st.add_vertex(q[0][q[1]])
			was = row
	_ribbon_mesh = st.commit()
	return _ribbon_mesh
