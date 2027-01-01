extends SliceExtra
## Great fires far away, on ridges and hill tops: they flare up one after the other into the distance, stand under tall
## smoke that is lit from below, glow in the haze, send embers to where he is and warm the edges of trees and people.
## Nothing burns for real out there: flat pictures, no lights but one weak one from their side. Any level may use it:
##   {"do": "far_fires", "gap": 1.6, "fires": [{"at": [x, z], "size": 1.0, "lit": "", "out": "rows"}, ...]}
## The list is the order. "lit" and "out" say when: "" (lit: from the start, out: never), a step, camp or extra that is
## done ("rows"), or a scene step and the picture from which on ("tree:5"). Fires with the same word take turns, "gap"
## seconds apart. More per fire: "high" (metres of drawn ridge under it; without it the fire takes the highest ground within "seek" metres), "y" (exact
## height of its foot), "ridge" false (no ridge drawn), "wide" (of the ridge). For all: "embers" (how many at most),
## "light" (how strong on edges, 0 = none), "dawn" (how much pale smoke stays over a dead fire, 0..1).
## Other code asks share() (0..1 of the fires burn) and burning(i).

const NOISE := """
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) { return noise(p) * 0.55 + noise(p * 2.03 + 7.1) * 0.3 + noise(p * 4.1 + 3.3) * 0.15; }
"""
const FLAME := """shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
uniform float lit = 0.0; uniform float seed = 0.0; uniform float strength = 1.0;
%s
void fragment() { // many small fires in one mesh, along the ridge: COLOR.r tells them apart, COLOR.g is how late each catches
	float sd = seed + COLOR.r * 40.0;
	float l = clamp(lit * 1.7 - COLOR.g * 0.7, 0.0, 1.3);
	float edge = smoothstep(0.0, 0.3, UV.x) * smoothstep(1.0, 0.7, UV.x);
	float tall = (0.3 + 0.7 * noise(vec2(UV.x * 5.0 + sd, TIME * 0.12 + sd))) * l * (0.25 + 0.75 * edge);
	float lick = fbm(vec2(UV.x * 8.0 + sd * 3.0, UV.y * 3.0 - TIME * 0.22));
	float f = smoothstep(tall, tall * 0.15, UV.y + (lick - 0.5) * 0.34) * edge;
	ALBEDO = mix(vec3(1.0, 0.16, 0.01), vec3(1.7, 1.0, 0.36), f * f) * 1.5 * strength;
	ALPHA = smoothstep(0.0, 0.45, f) * clamp(l, 0.0, 1.0);
}""" % NOISE
const GLOW := """shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
uniform float lit = 0.0; uniform float seed = 0.0;
%s
void fragment() { // light in the air over the fire: wide and low, it thins out to nothing, no edge to be seen
	vec2 p = (UV - vec2(0.5, 0.3)) * vec2(2.0, 2.4);
	p.y *= p.y > 0.0 ? 1.0 : 1.8;
	float n = fbm(vec2(UV.x * 5.0 + seed, UV.y * 3.0 - TIME * 0.03));
	float g = exp(-dot(p, p) * (4.2 + 2.5 * n)) * smoothstep(1.0, 0.7, length(p));
	ALBEDO = vec3(1.0, 0.36, 0.08) * (0.9 + 0.1 * sin(TIME * 0.7 + seed));
	ALPHA = g * 0.3 * clamp(lit, 0.0, 1.2);
}""" % NOISE
const SMOKE := """shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;
uniform float lit = 0.0; uniform float much = 0.0; uniform float pale = 0.0; uniform float seed = 0.0;
uniform vec3 haze = vec3(0.7);
%s
void fragment() { // a torn, billowing cloud that wanders as it climbs; its underside takes the fire's light
	float up = UV.y;
	float mid = 0.5 + (noise(vec2(up * 2.6 + seed, TIME * 0.012)) - 0.5) * 0.3 * up;
	float half = mix(0.2, 0.46, sqrt(up));
	float away = abs(UV.x - mid) / half;
	vec2 q = vec2((UV.x - 0.5) * (1.0 + 4.5 * up) * 2.4 + seed, up * 11.0 - TIME * 0.05 + seed); // billows stay round though the sheet widens
	float warp = fbm(q * 1.6 + 3.7);
	float n = fbm(q + warp * 1.1);
	float below = fbm(q + warp * 1.1 - vec2(0.0, 0.22));
	float body = smoothstep(1.0, 0.25, away + (n - 0.5) * 1.0);
	float torn = smoothstep(0.16 + 0.26 * up, 0.42 + 0.22 * up, n + 0.3 * (1.0 - up));
	float a = body * torn * smoothstep(1.0, 0.5, up) * smoothstep(0.0, 0.025, up);
	vec3 c = mix(vec3(0.03, 0.027, 0.032), mix(vec3(0.1, 0.095, 0.11), haze, 0.5), up) * (0.7 + 0.6 * n);
	float under = clamp((n - below) * 3.5 + 0.45, 0.0, 1.0); // the lower side of each billow faces the fire
	float reach = exp(-up * 15.0) * 1.4 + exp(-up * 6.0) * 0.2;
	c += vec3(1.0, 0.34, 0.07) * clamp(lit, 0.0, 1.2) * reach * (0.12 + 1.0 * under * under);
	ALBEDO = mix(c, mix(vec3(0.8, 0.74, 0.72), haze, 0.4) * (0.85 + 0.25 * n), pale);
	ALPHA = a * much * mix(0.95, 0.5, pale);
}""" % NOISE
const RIDGE := """shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform float lit = 0.0; uniform vec3 haze = vec3(0.7);
void fragment() { // a dark outline that pales with distance into the colour of the air; only its crest takes the fire's light
	// the numbers are small on purpose: an unlit colour of 0.1 already shows pale grey at night
	vec3 c = mix(vec3(0.002, 0.004, 0.005), vec3(0.006, 0.01, 0.009), COLOR.g);
	c = mix(c, haze * 0.22, clamp(1.0 - exp(-length(VERTEX) * 0.0011), 0.0, 0.7));
	ALBEDO = c + vec3(1.0, 0.3, 0.05) * pow(COLOR.r, 4.0) * clamp(lit, 0.0, 1.2) * 0.22;
}"""
const EMBERS := """shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled, world_vertex_coords;
uniform vec3 mid = vec3(0.0); uniform vec3 wind = vec3(1.0, 0.0, 0.0); uniform float much = 0.0;
varying float glow;
void vertex() {
	vec3 box = vec3(44.0, 13.0, 44.0);
	vec4 r = INSTANCE_CUSTOM;
	float t = TIME * (0.6 + r.a * 0.5);
	vec3 way = wind * 1.5 + vec3(0.0, 0.42, 0.0);
	vec3 cell = fract(r.rgb + way * t / box - mid / box);
	vec3 p = mid + (cell - 0.5) * box + vec3(sin(t * 0.9 + r.r * 40.0), 0.0, cos(t * 0.7 + r.g * 40.0)) * 0.5;
	vec3 e = min(cell, 1.0 - cell) * box;
	glow = smoothstep(0.0, 3.0, min(e.x, min(e.y, e.z))) * step(r.a, much) * (0.55 + 0.45 * sin(t * 2.3 + r.b * 30.0));
	VERTEX = p + (INV_VIEW_MATRIX[0].xyz * UV.x + INV_VIEW_MATRIX[1].xyz * UV.y) * (0.035 + 0.035 * r.b) * 2.0 - (INV_VIEW_MATRIX[0].xyz + INV_VIEW_MATRIX[1].xyz) * 0.07;
}
void fragment() {
	float d = max(1.0 - length(UV - 0.5) * 2.0, 0.0);
	ALBEDO = vec3(1.5, 0.62, 0.16) * d * d * glow;
	ALPHA = d * glow;
}"""

var fires: Array = [] ## each: {at, size, lit, out, k (flame), smoke, pale, on, dead, mats}
var _wait_lit := 0.0
var _wait_out := 0.0
var _light: DirectionalLight3D
var _embers: ShaderMaterial
var _flared := [] ## from the save: these burnt already, those are dead
var _died := []
var _all := "far_fires=lit" in OS.get_cmdline_user_args() ## for pictures: all of them burn from the start


func first() -> Dictionary:
	return {"gap": 1.6, "fires": [], "embers": 46, "light": 0.5, "dawn": 0.4, "wind": [1.0, 0.45], "bright": 1.0, "at": [0, 0]}


func begin() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(lv.plan.d.get("id", "")) + 77
	var mid := Vector3(lv.plan.middle.x, 0, lv.plan.middle.y)
	var wind := Vector3(d.wind[0], 0, d.wind[1]).normalized()
	for i in d.fires.size():
		var q: Dictionary = d.fires[i]
		var size: float = q.get("size", 1.0)
		var high: float = q.get("high", 0.0)
		var top := Vector2(q.at[0], q.at[1])
		var seek: float = q.get("seek", 90.0) # it takes the highest ground near by: a hill top, not a slope
		for j in 48 if seek > 0.0 else 0:
			var p := Vector2(q.at[0], q.at[1]) + Vector2.from_angle(j * 2.4) * seek * sqrt((j + 1) / 48.0)
			if lv.world.country.lie(p.x, p.y) > lv.world.country.lie(top.x, top.y):
				top = p
		var foot: float = q.y if q.has("y") else maxf(lv.world.country.lie(top.x, top.y), 0.0)
		var at := Vector3(top.x, foot + high, top.y)
		if _all:
			print("far fire %d at %.0v" % [i, at])
		var f := {"at": at, "size": size, "lit": q.get("lit", ""), "out": q.get("out", "-"), "k": 0.0, "smoke": 0.0, "pale": 0.0, "on": false, "dead": false, "mats": []}
		var back := (at - mid) * Vector3(1, 0, 1)
		var away := back.normalized()
		var side := Vector3.UP.cross(away)
		var s := rng.randf() * 50.0
		var shape := [rng.randf() * 9.0, rng.randf_range(-0.25, 0.25)]
		var wide: float = q.get("wide", 560.0 * size)
		var drawn: bool = q.get("ridge", true) and high > 0.0
		if drawn:
			_show(_ridge(at, side, wide, high + 30.0, shape), RIDGE, f, s, -4)
		_show(_sheet(at + Vector3(0, -22.0 * size, 0) + away * 5.0, side, 230.0 * size, 120.0 * size, 0.0, 0.0), GLOW, f, s, 3)
		_show(_flames(at + away * 3.0, side, wide, high + 30.0 if drawn else 0.0, shape, size, rng), FLAME, f, s, 4)
		_show(_sheet(at - away * 1.0, side, 64.0 * size, 300.0 * size, 5.5, side.dot(wind) * 190.0 * size), SMOKE, f, s, 2) # one wind for all
		fires.append(f)
		if _all or (i < _flared.size() and _flared[i]): # it burnt before he left
			f.on = true
			f.k = 1.0
			f.smoke = 1.0
		if i < _died.size() and _died[i]:
			f.dead = true
			f.k = 0.0
			f.pale = 1.0
			f.smoke = d.dawn
	if d.light > 0.0:
		_light = DirectionalLight3D.new()
		_light.light_color = Color(1.0, 0.5, 0.2)
		_light.shadow_enabled = false
		_light.light_specular = 0.2
		_light.light_volumetric_fog_energy = 0.0 # else the whole air glows, and far ridges turn pale
		_light.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
		_light.light_energy = 0.0
		add_child(_light)
	if d.embers > 0:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		var quad := QuadMesh.new()
		mm.mesh = quad
		mm.instance_count = int(d.embers)
		for i in mm.instance_count:
			mm.set_instance_transform(i, Transform3D.IDENTITY)
			mm.set_instance_custom_data(i, Color(rng.randf(), rng.randf(), rng.randf(), (i + 0.5) / mm.instance_count))
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		_embers = ShaderMaterial.new()
		_embers.shader = Shader.new()
		_embers.shader.code = EMBERS
		n.material_override = _embers
		n.custom_aabb = AABB(Vector3.ONE * -5000.0, Vector3.ONE * 10000.0)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
	_send()


## How much of all this burns just now, 0 to 1.
func share() -> float:
	var sum := 0.0
	for f in fires:
		sum += minf(f.k, 1.0)
	return sum / maxf(fires.size(), 1.0)


func burning(i: int) -> bool:
	return fires[i].on and not fires[i].dead


## Is it time? "" always, "rows" once that is done, "tree:5" from the scene's sixth picture on.
func _holds(word: String) -> bool:
	if word == "":
		return true
	if word == "-":
		return false
	if word == "boss":
		return lv.stage == "won"
	var m := lv._mission(word.get_slice(":", 0))
	if ":" in word and m != null and not m.done:
		var sc: Variant = m.get("_scene")
		return sc != null and is_instance_valid(sc) and sc.get("_i") >= int(word.get_slice(":", 1))
	return lv.is_done(word.get_slice(":", 0))


func _process(dt: float) -> void: # also while the story speaks: a scene may show them
	if lv == null or fires.is_empty() or get_tree().paused:
		return
	_wait_lit -= dt
	_wait_out -= dt
	for f in fires:
		if not f.on and _wait_lit <= 0.0 and (_all or _holds(f.lit)):
			f.on = true
			_wait_lit = d.gap
			lv.progress.want()
		if f.on and not f.dead and _wait_out <= 0.0 and _holds(f.out):
			f.dead = true
			_wait_out = d.gap * 2.5
			lv.progress.want()
		if f.dead:
			f.k = move_toward(f.k, 0.0, dt / 14.0)
			f.pale = move_toward(f.pale, 1.0, dt / 22.0)
			f.smoke = move_toward(f.smoke, d.dawn, dt / 45.0)
		elif f.on:
			f.k = move_toward(f.k, 1.0, dt / 4.5) if f.k <= 1.0 else move_toward(f.k, 1.0, dt / 9.0)
			f.smoke = move_toward(f.smoke, 1.0, dt / 11.0)
	_send()


func _send() -> void:
	var to_him := Vector3.ZERO
	var him: Vector3 = lv.hero.global_position if lv.hero else Vector3.ZERO
	var fog: Color = lv.weather.now.get("fog", Color(0.75, 0.72, 0.72)) if lv.weather else Color(0.75, 0.72, 0.72)
	var haze := Vector3(fog.r, fog.g, fog.b)
	for f in fires:
		var flare: float = f.k * (1.0 + 0.3 * sin(clampf(f.k, 0.0, 1.0) * PI)) # it leaps up, then settles
		for m: ShaderMaterial in f.mats:
			m.set_shader_parameter("haze", haze)
			m.set_shader_parameter("lit", flare)
			m.set_shader_parameter("much", f.smoke)
			m.set_shader_parameter("pale", f.pale)
		to_him += (him - f.at).normalized() * minf(f.k, 1.0) * f.size
	var all := share()
	if _light:
		_light.visible = all > 0.01
		if _light.visible:
			var way := (to_him * Vector3(1, 0, 1)).normalized() + Vector3(0, -0.2, 0)
			_light.look_at_from_position(Vector3.ZERO, way)
			_light.light_energy = d.light * sqrt(all) * (0.94 + 0.06 * sin(Time.get_ticks_msec() * 0.0011))
	if _embers:
		_embers.set_shader_parameter("mid", him + Vector3(0, 4.0, 0))
		_embers.set_shader_parameter("wind", (to_him * Vector3(1, 0, 1)).normalized())
		_embers.set_shader_parameter("much", all)


func _show(mesh: Mesh, code: String, f: Dictionary, seed_: float, order: int) -> void:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	var m := ShaderMaterial.new()
	m.shader = _shader(code)
	m.set_shader_parameter("seed", seed_)
	m.set_shader_parameter("strength", d.bright)
	m.render_priority = order
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("dressed", true)
	add_child(n)
	f.mats.append(m)


static var _made := {}


static func _shader(code: String) -> Shader:
	if not _made.has(code):
		_made[code] = Shader.new()
		_made[code].code = code
	return _made[code]


## A flat sheet that stands on `foot`, `wide` across and `tall` high; its top is `spread` times as wide and leans `lean` metres.
static func _sheet(foot: Vector3, side: Vector3, wide: float, tall: float, spread: float, lean: float) -> ArrayMesh:
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var idx := PackedInt32Array()
	var rows := 8 if lean != 0.0 or spread != 0.0 else 1
	for j in rows + 1:
		var y := float(j) / rows
		var half := wide * 0.5 * (1.0 + (spread - 1.0) * y if spread > 0.0 else 1.0)
		var mid := foot + Vector3(0, tall * y, 0) + side * lean * y * y
		v.append(mid - side * half)
		v.append(mid + side * half)
		uv.append(Vector2(0, y))
		uv.append(Vector2(1, y))
		if j < rows:
			idx.append_array([j * 2, j * 2 + 1, j * 2 + 3, j * 2, j * 2 + 3, j * 2 + 2])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


## How high the wooded ridge stands at `u` (-1..1 along it); `shape` is [roughness, skew]. x of the answer: 1 at the top, 0 far from it.
static func _outline(u: float, i: float, high: float, shape: Array) -> Vector2:
	var w: float = u + shape[1] * (1.0 - u * u)
	var bump := pow(maxf(1.0 - w * w, 0.0), 1.6)
	var rough: float = 0.5 + 0.5 * sin(u * 7.0 + shape[0]) * sin(u * 3.1 + shape[0] * 2.0)
	var trees: float = sin(i * 2.4 + shape[0]) * 1.6 + sin(i * 5.3) * 0.9
	var y := high * bump * (0.8 + 0.2 * rough) + trees * minf(bump * 6.0, 1.0)
	y = maxf(y, high * (1.0 - pow(absf(w) / 0.14, 2.0) * 0.25)) # a rounded top exactly as high as asked, no spike
	return Vector2(maxf(1.0 - absf(w) * 2.4, 0.0), y)


## The outline of a wooded ridge whose highest place is `top`: a flat picture that stands across the line of sight.
static func _ridge(top: Vector3, side: Vector3, wide: float, high: float, shape: Array) -> ArrayMesh:
	var v := PackedVector3Array()
	var col := PackedColorArray()
	var idx := PackedInt32Array()
	var n := 48
	for i in n + 1:
		var u := float(i) / n * 2.0 - 1.0
		var o := _outline(u, i, high, shape)
		var p := top + side * u * wide * 0.5
		v.append(Vector3(p.x, top.y - high + o.y, p.z))
		v.append(Vector3(p.x, top.y - high - 60.0, p.z))
		col.append(Color(o.x, 1.0, 0.0))
		col.append(Color(0.0, 0.0, 0.0))
		if i < n:
			idx.append_array([i * 2, i * 2 + 2, i * 2 + 3, i * 2, i * 2 + 3, i * 2 + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_COLOR] = col
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


## A line of fires along the ridge, the greatest at its top, smaller and later to both sides: one mesh for all of them.
static func _flames(top: Vector3, side: Vector3, wide: float, high: float, shape: Array, size: float, rng: RandomNumberGenerator) -> ArrayMesh:
	var v := PackedVector3Array()
	var uv := PackedVector2Array()
	var col := PackedColorArray()
	var idx := PackedInt32Array()
	var n := 11
	for k in n:
		var t := (k - (n - 1) * 0.5) / ((n - 1) * 0.5) # -1..1, 0 is the top
		var u := t * 0.3 + (rng.randf_range(-0.02, 0.02) if k != (n - 1) / 2 else 0.0)
		var big := (1.0 - 0.6 * absf(t)) * rng.randf_range(0.8, 1.15) if t != 0.0 else 1.25
		var w := 34.0 * size * big
		var h := 22.0 * size * big
		var y := top.y - 5.0 * size
		if high > 0.0:
			y += _outline(u, (u + 1.0) * 24.0, high, shape).y - high
		var foot := Vector3(top.x, y, top.z) + side * u * wide * 0.5
		var b := v.size()
		v.append_array([foot - side * w * 0.5, foot + side * w * 0.5, foot + side * w * 0.5 + Vector3(0, h, 0), foot - side * w * 0.5 + Vector3(0, h, 0)])
		uv.append_array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		var c := Color(rng.randf(), absf(t), 0.0)
		col.append_array([c, c, c, c])
		idx.append_array([b, b + 1, b + 2, b, b + 2, b + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_COLOR] = col
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


func stands_open() -> void:
	pass


func memory() -> Dictionary:
	return {"on": on, "lit": fires.map(func(f): return f.on), "dead": fires.map(func(f): return f.dead)}


func recall(m: Dictionary) -> void:
	on = m.get("on", false)
	_flared = m.get("lit", [])
	_died = m.get("dead", [])
	for i in fires.size(): # the save came after begin()
		var f: Dictionary = fires[i]
		if i < _flared.size() and _flared[i] and not f.on:
			f.on = true
			f.k = 1.0
			f.smoke = 1.0
		if i < _died.size() and _died[i] and not f.dead:
			f.dead = true
			f.k = 0.0
			f.pale = 1.0
			f.smoke = d.dawn
