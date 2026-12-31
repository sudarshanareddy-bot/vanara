extends SliceExtra
## The lamps of Ayodhya: small ones he may light or leave (no count, no reward), hundreds of far ones on roofs, balconies and
## steps that wake as he walks and whenever he lights one, and their mirror in the river. "low": [[x, z], ...] his lamps,
## "when": facts from which on they burn, "all": facts after which all burn, "day": facts after which they are out,
## "bank": the river is where x is smaller, "lit": share of the far ones that burn at first.

const FLAME := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D tex : source_color;
uniform float night = 0.0;
uniform float mirror = 0.0;
uniform float water = 0.0;
uniform float bank = 0.0;
varying vec4 c;
varying vec3 w;
void vertex() {
	c = INSTANCE_CUSTOM; // x lit, y its own time, z size, w unused
	vec3 mid = MODEL_MATRIX[3].xyz;
	float far = distance(mid, CAMERA_POSITION_WORLD);
	float beat = 0.9 + 0.1 * sin(TIME * 7.0 + c.y * 40.0) * sin(TIME * 4.3 + c.y * 17.0);
	float size = c.z * c.x * beat * (1.0 + far * 0.022);
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = mix(INV_VIEW_MATRIX[1].xyz, vec3(0.0, 1.0, 0.0), mirror);
	if (mirror > 0.5) mid.y = 2.0 * water - mid.y;
	w = mid + right * VERTEX.x * size * (1.0 + mirror * 0.5) + up * VERTEX.y * size * (1.0 + mirror * 5.0);
	if (mirror > 0.5) { // where the eye meets the water on its way to the mirrored flame
		vec3 e = CAMERA_POSITION_WORLD;
		w.y = min(w.y, water - 0.02);
		w = e + (w - e) * ((e.y - water - 0.03) / max(e.y - w.y, 0.01));
	}
	POSITION = PROJECTION_MATRIX * (VIEW_MATRIX * vec4(w, 1.0));
}
void fragment() {
	vec2 uv = UV;
	float a = 1.0;
	if (mirror > 0.5) {
		if (w.x > bank) discard;
		uv.x += sin(w.x * 5.0 + w.z * 2.0 + TIME * 1.7) * 0.10 + sin(w.x * 11.0 - TIME * 2.3) * 0.05;
		a = 0.42 * (0.55 + 0.45 * sin(w.x * 7.0 + TIME * 1.3 + c.y * 9.0));
	}
	float k = texture(tex, clamp(uv, 0.0, 1.0)).a;
	float core = smoothstep(0.55, 0.95, k);
	ALBEDO = mix(vec3(1.0, 0.42, 0.10), vec3(1.0, 0.86, 0.55), core) * (k * k * 1.3 + core * 2.4) * night * a * step(0.01, c.x);
}
"""
const LIGHTS := 7 ## so many real lights follow him; the rest only glow
const REACH := 1.5

var _low: Array[Vector3] = [] ## flames of his lamps
var _lit: Array = [] ## of each: does it burn
var _far: Array[Vector3] = []
var _k := PackedFloat32Array() ## how bright each flame is, his first, then the far ones
var _to := PackedFloat32Array()
var _wait := PackedFloat32Array()
var _mesh: Array[MultiMesh] = []
var _mat: Array[ShaderMaterial] = []
var _lights: Array[OmniLight3D] = []
var _night := 0.0
var _tick := 0.0
var _chime := 0


func first() -> Dictionary:
	return {"low": [], "when": [], "all": [], "day": [], "bank": -1e6, "lit": 0.12, "more": []}


func begin() -> void:
	for p in d.low:
		_low.append(lv.ground(p) + Vector3(0, 0.17, 0))
		_lit.append(false)
	for b: Array in lv.plan.d.buildings:
		if b[0] in SliceOrnate.KINDS:
			var more: Dictionary = b[5] if b.size() > 5 else {}
			var at := Transform3D(Basis(Vector3.UP, b[3]).scaled(Vector3.ONE * float(b[4])), Vector3(b[1], more.get("y", lv.height_at(b[1], b[2])) + more.get("up", 0.0), b[2]))
			for q in SliceOrnate.cut(b[0], more).lamps:
				_far.append(at * q + Vector3(0, 0.1, 0))
	for p in d.more:
		_far.append(Vector3(p[0], lv.height_at(p[0], p[2]) + p[1], p[2]))
	var luck := RandomNumberGenerator.new()
	luck.seed = 11
	var all := _low + _far
	for i in all.size():
		_k.append(0.0)
		_to.append(1.0 if i >= _low.size() and luck.randf() < d.lit else 0.0)
		_wait.append(luck.randf() * 2.0)
	for m in 2 if d.bank > -1e5 else 1:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		var q := QuadMesh.new()
		q.size = Vector2.ONE
		mm.mesh = q
		mm.instance_count = all.size()
		for i in all.size():
			mm.set_instance_transform(i, Transform3D(Basis(), all[i]))
			mm.set_instance_custom_data(i, Color(0, luck.randf(), 0.62, 0))
		var mat := ShaderMaterial.new()
		mat.shader = Shader.new()
		mat.shader.code = FLAME
		mat.set_shader_parameter("tex", SliceFx.halo())
		mat.set_shader_parameter("mirror", float(m))
		mat.set_shader_parameter("water", SliceWorld.WATER)
		mat.set_shader_parameter("bank", d.bank)
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		mat.render_priority = 20 # after the water
		n.material_override = mat
		n.custom_aabb = AABB(Vector3(-400, -60, -400), Vector3(800, 160, 800))
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
		_mesh.append(mm)
		_mat.append(mat)
	_bowls()
	for i in LIGHTS:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.62, 0.28)
		l.omni_range = 6.5
		l.omni_attenuation = 1.4
		l.light_energy = 0.0
		add_child(l)
		_lights.append(l)


## A bowl of clay with a beak for the wick, under every flame that is near enough to be seen.
func _bowls() -> void:
	var c := SurfaceTool.new()
	c.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := [[0.045, 0.0], [0.085, 0.035], [0.105, 0.075], [0.088, 0.075], [0.05, 0.045], [0.0, 0.04]]
	var n := 12
	var spot := func(r: Array, j: int) -> Vector3:
		var a := TAU * j / n
		var out: float = r[0] * (1.0 + 0.45 * pow(maxf(cos(a), 0.0), 6.0))
		return Vector3(cos(a) * out, r[1], sin(a) * out)
	for i in rings.size() - 1:
		for j in n:
			var q: Array = [spot.call(rings[i], j), spot.call(rings[i + 1], j), spot.call(rings[i + 1], j + 1), spot.call(rings[i], j + 1)]
			for v in [0, 1, 2, 0, 2, 3]:
				c.add_vertex(q[v])
	c.generate_normals()
	var clay := StandardMaterial3D.new()
	clay.albedo_color = Color(0.56, 0.27, 0.14)
	clay.roughness = 0.85
	clay.cull_mode = BaseMaterial3D.CULL_DISABLED
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = c.commit()
	mm.instance_count = _low.size() + _far.size()
	for i in mm.instance_count:
		var low := i < _low.size()
		var p: Vector3 = (_low[i] - Vector3(0, 0.17, 0)) if low else (_far[i - _low.size()] - Vector3(0, 0.1, 0))
		mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, i * 2.4).scaled(Vector3.ONE * (1.35 if low else 1.0)), p))
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.material_override = clay
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func burns() -> bool:
	return lv.story.holds(d.when) and (d.day.is_empty() or not lv.story.holds(d.day))


## Runs in scenes too: flames do not wait for people who talk.
func _process(dt: float) -> void:
	_night = move_toward(_night, 1.0 if lv.story and burns() else 0.0, dt / 5.0)
	var shows := _night
	for m in _mat:
		m.set_shader_parameter("night", shows)
	_tick -= dt
	if _night <= 0.0 and _tick > 0.0:
		return
	var step := 0.0
	if _tick <= 0.0:
		_tick = 0.05
		step = 0.05
		if burns() and lv.hero:
			_wake()
		for i in _k.size():
			if _wait[i] > 0.0 and _to[i] > 0.0:
				_wait[i] -= step
			elif _k[i] != _to[i]:
				_k[i] = move_toward(_k[i], _to[i], step * 1.6)
				for m in _mesh:
					var was := m.get_instance_custom_data(i)
					was.r = _k[i]
					m.set_instance_custom_data(i, was)
		_shine()


## As it will be when he has stood here a while (pictures).
func settle() -> void:
	_night = 1.0 if burns() else 0.0
	for turn in 40:
		_wake()
	for i in _k.size():
		_wait[i] = 0.0
		_k[i] = _to[i]
		for m in _mesh:
			var was := m.get_instance_custom_data(i)
			was.r = _k[i]
			m.set_instance_custom_data(i, was)
	for turn in 40:
		_shine()


func tell() -> String:
	return "lamps: burns %s, night %.1f, %d of %d lit" % [burns(), _night, Array(_k).filter(func(v): return v > 0.5).size(), _k.size()]


## The city answers: roofs ahead of him wake by themselves.
func _wake() -> void:
	var all: bool = not d.all.is_empty() and lv.story.holds(d.all)
	var p := lv.hero.position
	var n := _low.size()
	for i in _far.size():
		if _to[n + i] <= 0.0 and (all or _far[i].distance_squared_to(p) < 26.0 * 26.0 and randf() < 0.012):
			_to[n + i] = 1.0
	if all:
		for i in n:
			_to[i] = 1.0


func _shine() -> void:
	var p := lv.hero.position
	var near := []
	var all := _low.size() + _far.size()
	for i in all:
		if _k[i] > 0.05:
			var at := _low[i] if i < _low.size() else _far[i - _low.size()]
			var off := at.distance_squared_to(p)
			if off < 400.0:
				near.append([off, i, at])
	near.sort_custom(func(a, b): return a[0] < b[0])
	var used: Array[Vector3] = []
	for q in near: # one light for lamps that stand together
		if used.size() < LIGHTS and used.all(func(u): return u.distance_to(q[2]) > 3.2):
			used.append(q[2])
	for i in LIGHTS:
		var l := _lights[i]
		var want := used[i] + Vector3(0, 0.35, 0) if i < used.size() else l.position
		if l.position.distance_to(want) > 0.3:
			l.light_energy = move_toward(l.light_energy, 0.0, 0.12)
			if l.light_energy <= 0.0:
				l.position = want
		else:
			l.light_energy = move_toward(l.light_energy, 1.15 * _night if i < used.size() else 0.0, 0.08)


func tick(_dt: float) -> void:
	var h := lv.hero
	if not burns() or not h.input_enabled or lv.tip != "" or not h.mover.grounded() or h.action != "":
		return
	var i := nearest(h.position, REACH)
	if i < 0:
		return
	lv.tip = "[s_interact]  Light the lamp"
	if Input.is_action_just_pressed("s_interact"):
		h.turn_towards(_low[i] - h.position, 1.0, 30.0)
		h.play_action("PickUp_Table", 1.4, 0.12)
		light(i, 0.45)


## The dark lamp of his that is nearest to p; -1: none within reach. Children ask too (street_life.gd).
func nearest(p: Vector3, reach := 99.0, but := []) -> int:
	var best := -1
	for i in _low.size():
		var off := _low[i].distance_to(p)
		if not _lit[i] and not i in but and off < reach:
			reach = off
			best = i
	return best


func place(i: int) -> Vector3:
	return _low[i]


func is_lit(i: int) -> bool:
	return _lit[i]


func light(i: int, wait := 0.0, answered := true) -> void:
	_lit[i] = true
	_to[i] = 1.0
	_wait[i] = wait
	var near := range(_far.size()).filter(func(q): return _to[_low.size() + q] <= 0.0)
	near.sort_custom(func(a, b): return _far[a].distance_squared_to(_low[i]) < _far[b].distance_squared_to(_low[i]))
	for q in mini(near.size(), 24 if answered else 6): # and from it the light runs up the houses
		_to[_low.size() + near[q]] = 1.0
		_wait[_low.size() + near[q]] = wait + 0.4 + q * 0.07
	_chime += 1
	lv.audio.play_at("bell", _low[i], -13.0, [1.5, 1.69, 1.9, 2.25, 2.53][_chime * 2 % 5])


func memory() -> Dictionary:
	return {"on": on, "lit": range(_lit.size()).filter(func(i): return _lit[i])}


func recall(m: Dictionary) -> void:
	super(m)
	for i in m.get("lit", []):
		if int(i) < _lit.size():
			_lit[int(i)] = true
			_to[int(i)] = 1.0
