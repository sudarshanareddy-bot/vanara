extends SliceExtra
## The great banyan of Nikumbhila and the ground beneath it: a trunk of many trunks, roots that have come down and stand as
## pillars, the black altar with its fire, and fallen leaves that move under feet nobody sees (stir()).
##   "at": the trunk, "altar": [x, z], "far": how far the leaves lie, "stems": [[x, z, thick], ...] from the trunk
## The boss leaf_stalker.gd asks it for the leaves and gives it the end: once he has gone into hiding for good (waits_for()),
## a blow on the trunk brings all the leaves down. In a scene: "extra:<id>:out" the fire goes out, "shake", "shape" leaves settle
## on "indrajit" who cannot be seen, "drop" they slide off him.

const STEPS := 8
const LEAF := """
shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform vec4 steps[8]; // where he trod and how long ago
uniform float t = 1000.0; // since they began to fall
uniform float slip = 0.0; // they slide off
varying vec3 c;
void vertex() {
	vec3 o = MODEL_MATRIX[3].xyz;
	vec4 u = INSTANCE_CUSTOM; // luck, height it falls from, when, luck
	float up = 0.0;
	float hot = 0.0;
	for (int i = 0; i < 8; i++) {
		float a = steps[i].w;
		float far = length(o.xz - steps[i].xz);
		if (a < 1.1 && far < 1.25) {
			float k = (1.0 - far / 1.25);
			float p = clamp(a / (0.55 + 0.5 * u.x), 0.0, 1.0);
			up = max(up, 4.0 * p * (1.0 - p) * k * (0.45 + 0.75 * u.w));
			hot = max(hot, k * (1.0 - smoothstep(0.5, 1.1, a)));
		}
	}
	float s = t - u.z;
	float left = max(u.y - max(s, 0.0) * (2.6 + 1.4 * u.x), 0.0);
	up += left;
	float turn = up * (3.0 + 5.0 * u.x) + u.w * 6.28;
	float moves = smoothstep(0.0, 0.12, up);
	vec3 v = VERTEX;
	float cs = cos(turn), sn = sin(turn);
	vec3 r = vec3(v.x, v.y * cs - v.z * sn, v.y * sn + v.z * cs);
	v = mix(v, r, moves);
	if (s < 0.0) v *= 0.0;
	vec3 w = (MODEL_MATRIX * vec4(v, 1.0)).xyz;
	w.y += up - slip * slip * 4.0;
	w.x += sin(up * 2.1 + u.x * 6.28) * 0.35 * smoothstep(0.0, 1.5, up);
	w.xz += normalize(vec2(u.x - 0.5, u.w - 0.5) + 0.001) * slip * 0.5;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(w, 1.0)).xyz;
	NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(0.0, 1.0, 0.0, 0.0)).xyz);
	c = COLOR.rgb * (1.0 + hot * 1.6);
}
void fragment() { ALBEDO = c; ROUGHNESS = 0.9; EMISSION = c * 0.06; }
"""
const TINTS := [Color(0.46, 0.27, 0.07), Color(0.36, 0.17, 0.05), Color(0.52, 0.37, 0.10), Color(0.25, 0.14, 0.06), Color(0.33, 0.31, 0.10)]

static var _shader: Shader
static var _leaf: ArrayMesh

var burns := true ## the fire on the altar
var _fire: Node3D
var _glow: OmniLight3D
var _ground: MultiMeshInstance3D
var _shed: MultiMeshInstance3D
var _form: MultiMeshInstance3D
var _trod: Array = [] ## Vector4: place and age
var _boss: SliceBoss
var _t := -1.0 ## since the leaves began to fall
var _drip := 0.0


func first() -> Dictionary:
	return {"altar": [], "far": 15.0, "stems": [], "middle": []}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 5.0


func begin() -> void:
	position = lv.ground(d.at)
	var r := RandomNumberGenerator.new()
	r.seed = 84
	var wood := Node3D.new()
	add_child(wood)
	SliceGrounds._put(wood, SliceGrounds._strands([[-1.4, 4.0], [0.1, 3.1], [1.0, 2.35], [2.6, 1.95], [6.0, 1.75], [9.0, 1.9], [11.0, 1.7], [12.4, 0.8]], 17, 84), "bark")
	var at := Vector2(d.at[0], d.at[1])
	for a in 3: # a round trunk out of three square ones
		lv.world.add_box(at, Vector2(1.8, 1.8) if a < 2 else Vector2(2.35, 1.2), a * PI / 4.0 if a < 2 else PI / 2.0, position.y - 1.4, position.y + 11.0)
	var rods := Node3D.new()
	add_child(rods)
	var stems: Array = d.stems
	for i in 10:
		var a := TAU * i / 10.0 + r.randf_range(-0.2, 0.2)
		_arm(rods, Vector3(cos(a) * 1.2, r.randf_range(7.4, 10.4), sin(a) * 1.2), a, r)
	for q in stems: # a root that has reached the earth, and the bough it hangs from
		var foot := lv.ground([d.at[0] + q[0], d.at[1] + q[1]]) - position
		var top := Vector3(q[0] * 0.93, 9.0 + r.randf_range(-0.6, 0.8), q[1] * 0.93)
		SliceGrounds._stem(rods, top, foot, q[2], r)
		for k in 3: # thinner ones that grew together with it
			var b := r.randf() * TAU
			SliceGrounds._stem(rods, top + Vector3(cos(b), 0, sin(b)) * 0.4, foot + Vector3(cos(b), 0, sin(b)) * q[2] * 1.5, q[2] * 0.42, r)
		var flat := Vector3(q[0], 0, q[1]).normalized()
		SliceGrounds._rod(rods, flat * 1.1 + Vector3(0, 8.2, 0), top * Vector3(0.55, 0, 0.55) + Vector3(0, 9.7, 0), 0.55, 0.40, "bark")
		SliceGrounds._rod(rods, top * Vector3(0.55, 0, 0.55) + Vector3(0, 9.7, 0), top + Vector3(0, 0.1, 0), 0.40, 0.24, "bark")
		lv.world.add_box(at + Vector2(q[0], q[1]), Vector2.ONE * q[2] * 1.5, 0.4, position.y + foot.y - 1.0, position.y + 8.6)
	SliceGrounds._join(rods)
	if not d.altar.is_empty():
		_altar()
	_ground = _leaves(1900, 0)
	_shed = _leaves(900, 1)
	_shed.visible = false


## A bough with heavy heads of leaves; each head folds aside by itself when it hangs before the eye.
func _arm(on_: Node3D, from: Vector3, a: float, r: RandomNumberGenerator) -> void:
	var way := Vector3(cos(a), 0, sin(a))
	var p := from
	var thick := r.randf_range(0.42, 0.62)
	for k in 4:
		var q := p + way.rotated(Vector3.UP, r.randf_range(-0.45, 0.45)) * r.randf_range(2.3, 3.2) + Vector3(0, [1.5, 0.9, 0.2, -0.4][k], 0)
		SliceGrounds._rod(on_, p, q, thick, thick * 0.7, "bark")
		thick *= 0.7
		p = q
		if k == 0:
			continue
		for n in 2:
			var clump := MeshInstance3D.new()
			clump.mesh = SliceGrounds._clump(r.randi() % 3)
			clump.material_override = SliceGrounds._clump_mat()
			clump.position = p + Vector3(r.randf_range(-1.2, 1.2), 0.5 + n * 0.7, r.randf_range(-1.2, 1.2))
			clump.rotation.y = r.randf() * TAU
			clump.scale = Vector3(1.0, 0.62, 1.0) * r.randf_range(1.9, 2.7)
			on_.add_child(clump)
		for h in 2: # thin roots on their way down
			var top := p - way * r.randf_range(0.0, 1.6) + Vector3(0, -0.05, 0)
			SliceGrounds._rod(on_, top - Vector3(r.randf_range(-0.2, 0.2), r.randf_range(2.0, 4.6), 0), top, 0.014, 0.04, "bark")


func _altar() -> void:
	var a := SliceProps.make("black_altar")
	add_child(a)
	a.global_position = lv.ground(d.altar)
	a.scale = Vector3.ONE * 1.35
	lv.world.add_box(Vector2(d.altar[0], d.altar[1]), Vector2(0.95, 0.95), 0.0, a.global_position.y - 0.5, a.global_position.y + 1.15)
	_fire = SliceFx.fire(2.1, false)
	a.add_child(_fire)
	_fire.position.y = 0.95
	_glow = OmniLight3D.new()
	_glow.light_color = Color(1.0, 0.34, 0.16)
	_glow.omni_range = 17.0
	_glow.light_energy = 4.5
	_glow.position = Vector3(0, 2.4, 0)
	a.add_child(_glow)


# ------------------------------------------------------------------ leaves
static func _one_leaf() -> ArrayMesh:
	if _leaf == null:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for v: Vector3 in [Vector3(-0.5, 0, 0), Vector3(-0.05, 0.10, 0.27), Vector3(0.5, 0.03, 0), Vector3(-0.5, 0, 0), Vector3(0.5, 0.03, 0), Vector3(-0.05, 0.10, -0.27)]:
			st.add_vertex(v)
		st.generate_normals()
		_leaf = st.commit()
	return _leaf


## Leaves on the ground; `falls`: 1 they come from the crown.
func _leaves(many: int, falls: int) -> MultiMeshInstance3D:
	var r := RandomNumberGenerator.new()
	r.seed = 90 + falls
	var c: Array = d.middle if not d.middle.is_empty() else d.at
	var all := []
	for i in many:
		var a := r.randf() * TAU
		var far: float = d.far * sqrt(r.randf())
		var x: float = c[0] + cos(a) * far
		var z: float = c[1] + sin(a) * far
		var g: Vector2 = lv.world.grad(x, z)
		var b := Basis(Quaternion(Vector3.UP, Vector3(-g.x, 1, -g.y).normalized())) * Basis(Vector3.UP, r.randf() * TAU) * Basis(Vector3.RIGHT, r.randf_range(-0.25, 0.25))
		all.append([Transform3D(b.scaled(Vector3.ONE * r.randf_range(0.20, 0.36)), Vector3(x, lv.height_at(x, z) + 0.03, z)), Color(r.randf(), r.randf_range(9.0, 13.0) if falls else 0.0, r.randf_range(0.0, 1.5) if falls else 0.0, r.randf())])
	return _many(all, r)


func _many(all: Array, r: RandomNumberGenerator) -> MultiMeshInstance3D:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = LEAF
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = _one_leaf()
	mm.instance_count = all.size()
	for i in all.size():
		mm.set_instance_transform(i, all[i][0])
		mm.set_instance_color(i, TINTS[r.randi() % TINTS.size()] * r.randf_range(0.8, 1.25))
		mm.set_instance_custom_data(i, all[i][1])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	var m := ShaderMaterial.new()
	m.shader = _shader
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.top_level = true
	n.set_meta("hangs", true)
	add_child(n)
	n.global_transform = Transform3D()
	var none: Array = []
	none.resize(STEPS)
	none.fill(Vector4(0, 0, 0, 99))
	m.set_shader_parameter("steps", none)
	return n


## A foot comes down here, whoever it belongs to.
func stir(at: Vector3, much := 1.0) -> void:
	_trod.push_front(Vector4(at.x, at.y, at.z, 0.0))
	if _trod.size() > STEPS:
		_trod.pop_back()
	SliceBits.of(lv).throw("leaf", int(9 * much), at + Vector3(0, 0.1, 0), {"spread": 55.0, "speed": [1.0, 2.6], "round": 0.4, "fall": 3.6, "drag": 1.6, "life": [0.7, 1.2], "size": [0.14, 0.24], "spin": 1.4, "floor": at.y, "colours": [Color(0.85, 0.5, 0.13), Color(0.66, 0.32, 0.09), Color(0.95, 0.68, 0.2)]})
	lv.rustle(at, 0.7)


func tick(dt: float) -> void:
	_run(dt)
	if _boss == null and lv.stage == "boss" and is_instance_valid(lv.boss) and lv.boss.has_method("lives_among"):
		_boss = lv.boss
		_boss.lives_among(self)
	if is_instance_valid(_boss) and _boss.has_method("has_gone") and _boss.has_gone() and _t < 0.0:
		lv.hud.objective("Strike the trunk of the great banyan")
		_drip -= dt
		if _drip <= 0.0: # it lets a few leaves go: there
			_drip = 0.5
			var a := randf() * TAU
			SliceBits.of(lv).throw("leaf", 3, position + Vector3(cos(a) * 2.6, 6.0, sin(a) * 2.6), {"dir": Vector3.DOWN, "spread": 30.0, "speed": [0.4, 1.0], "round": 0.8, "fall": 0.9, "drag": 0.8, "life": [3.0, 4.0], "size": [0.18, 0.3], "spin": 0.7, "colours": [Color(0.95, 0.6, 0.16), Color(0.7, 0.36, 0.1)]})


func _process(dt: float) -> void: # in a scene the extras do not tick
	if lv and lv.in_scene():
		_run(dt)


func _run(dt: float) -> void:
	if not _trod.is_empty():
		for i in _trod.size():
			_trod[i].w += dt
		var all := _trod.duplicate()
		while all.size() < STEPS:
			all.append(Vector4(0, 0, 0, 99))
		_ground.material_override.set_shader_parameter("steps", all)
		if _trod[0].w > 1.5:
			_trod.clear()
	if _t >= 0.0:
		_t += dt
		for n in [_shed, _form]:
			if n:
				n.material_override.set_shader_parameter("t", _t)
	if _fire and not burns and _glow.light_energy > 0.0:
		_glow.light_energy = maxf(_glow.light_energy - dt * 6.0, 0.0)


# ------------------------------------------------------------------ the last blow
func struck(h: SliceHero, _c: Dictionary) -> void:
	if _t >= 0.0 or not is_instance_valid(_boss) or not _boss.has_gone():
		return
	var to := (position - h.position) * Vector3(1, 0, 1)
	if to.length() < 4.6 and h.forward().dot(to.normalized()) > 0.3:
		shake()
		_boss.is_shown()


## Everything it carries comes down at once.
func shake() -> void:
	if _t >= 0.0:
		return
	_t = 0.0
	_shed.visible = true
	_shed.material_override.set_shader_parameter("t", 0.0)
	lv.kick(0.7)
	lv.audio.play_at("slam", position, 1.0, 0.7)
	for i in 4:
		lv.rustle(position + Vector3(0, 6, 0), 2.0)
	SliceFx.burst(lv, position + Vector3(0, 1.4, 0), "chips", Vector3.UP, 1.4)


func cue(word: String, _at: Vector3, scene: SliceScene) -> void:
	match word:
		"out":
			out()
		"light":
			burns = true
		"shake":
			shake()
		"shape":
			_shape(scene.figs.get("indrajit"))
		"drop":
			if _form:
				var tw := create_tween()
				tw.tween_method(func(k: float) -> void: _form.material_override.set_shader_parameter("slip", k), 0.0, 1.0, 0.9)
				tw.tween_callback(_form.hide)


func out() -> void:
	if not burns or _fire == null:
		return
	burns = false
	for p in _fire.find_children("*", "GPUParticles3D", true, false) + _fire.find_children("*", "CPUParticles3D", true, false):
		p.emitting = false
	SliceBits.of(lv).throw("puff", 50, _fire.global_position, {"spread": 40.0, "speed": [0.6, 2.4], "round": 0.5, "fall": -0.8, "drag": 1.2, "life": [1.4, 3.0], "size": [0.4, 1.1], "colours": [Color(0.10, 0.09, 0.10), Color(0.22, 0.20, 0.21)]})
	lv.audio.play_at("ward", _fire.global_position, 0.0, 0.5)


## The leaves lie on somebody whom no eye sees: along his bones, a hand's breadth round them.
func _shape(f: Node3D) -> void:
	if not f is SliceActor or f.skel == null:
		return
	if _t < 0.0:
		shake()
	var r := RandomNumberGenerator.new()
	r.seed = 7
	var sk: Skeleton3D = f.skel
	var all := []
	var parts := []
	for i in sk.get_bone_count():
		var n := sk.get_bone_name(i)
		var up := sk.get_bone_parent(i)
		if up < 0 or not n.begins_with("DEF-") or ["finger", "thumb", "f_", "palm", "toe"].any(func(w): return w in n):
			continue
		var a := (sk.global_transform * sk.get_bone_global_pose(up)).origin
		var b := (sk.global_transform * sk.get_bone_global_pose(i)).origin
		parts.append([a, b, 0.19 if "spine" in n or "shoulder" in n else 0.13 if "head" in n or "neck" in n or "thigh" in n else 0.08])
		if n == "DEF-head":
			parts.append([b, b + Vector3(0, 0.24, 0), 0.13])
	for q in parts:
		for k in int(8 + 46.0 * q[0].distance_to(q[1])):
			var side := Vector3(r.randf_range(-1, 1), r.randf_range(-0.6, 0.6), r.randf_range(-1, 1)).normalized()
			var p: Vector3 = q[0].lerp(q[1], r.randf()) + side * q[2]
			var b := Basis(Quaternion(Vector3.UP, side)) if side.dot(Vector3.DOWN) < 0.99 else Basis()
			all.append([Transform3D((b * Basis(Vector3.UP, r.randf() * TAU)).scaled(Vector3.ONE * r.randf_range(0.15, 0.24)), p), Color(r.randf(), r.randf_range(6.0, 9.0), _t + r.randf_range(0.0, 1.3), r.randf())])
	_form = _many(all, r)
	_form.material_override.set_shader_parameter("t", _t)


# ------------------------------------------------------------------
func again() -> void:
	_boss = null
	_trod.clear()


func memory() -> Dictionary:
	return {"out": not burns}


func recall(m: Dictionary) -> void:
	if m.get("out", false):
		burns = false
		if _fire:
			_fire.hide()
			_glow.light_energy = 0.0
