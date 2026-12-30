extends SliceExtra
## What stands in the halls under the earth. "items": {"k": kind, "at": [x, z], "turn": degrees, "up": metres, ...}
##   pillar (tall, thick), kerb (to), panel (size, carve), bowl (big, lights), wheel (r), lotus_floor (r),
##   figure (who, clip, big: a person of bronze or stone), hands (a wall full of handprints), arch (r), steps (n, wide), paving (way, wide)
##   spires (many, r: stones that grew from the floor), pool (r: black water), tree (big: a tree of gold)
## "gold": 0 to 1 for all of them. "worms": how many glow worms hang on the walls of the halls.

var made: Array = [] ## the nodes, one for each item


func first() -> Dictionary:
	return {"items": [], "gold": 0.4, "tint": [0.60, 0.52, 0.43], "worms": 0, "real": 0.0, "glow": 0.0, "seed": 6}


func begin() -> void:
	var m := Carved.stone(float(d.gold), "courses", SliceRealm.col(d.tint), float(d.real), float(d.glow))
	for q: Dictionary in d.items:
		var n := Node3D.new()
		add_child(n)
		n.top_level = true
		n.global_position = lv.ground(q.at) + Vector3(0, float(q.get("up", 0.0)), 0)
		if q.has("y"):
			n.global_position.y = float(q.y)
		n.rotation.y = deg_to_rad(float(q.get("turn", 0.0)))
		made.append(n)
		call("_" + str(q.k), n, q, Carved.stone(float(q.get("gold", d.gold)), "courses", SliceRealm.col(q.get("tint", d.tint)), float(q.get("real", d.real)), float(q.get("glow", d.glow))) if q.has("gold") or q.has("real") or q.has("tint") else m)
	if d.worms > 0:
		_worms(int(d.worms))


func _solid(n: Node3D, half: Vector2, high: float) -> void:
	var p := n.global_position
	lv.world.add_box(Vector2(p.x, p.z), half, n.rotation.y, p.y - 1.0, p.y + high)


func _pillar(n: Node3D, q: Dictionary, m: ShaderMaterial) -> void:
	Carved.pillar(n, Vector3.ZERO, float(q.get("tall", 6.0)), float(q.get("thick", 0.55)), m, 0.0, lv)


func _kerb(n: Node3D, q: Dictionary, m: ShaderMaterial) -> void:
	var a := n.global_position
	var b := Vector3(q.to[0], a.y, q.to[1])
	n.rotation = Vector3.ZERO
	n.global_position = Vector3.ZERO
	Carved.kerb(n, a, b, m, lv, float(q.get("high", 0.16)), float(q.get("wide", 0.62)), float(q.get("down", 0.9)))


func _panel(n: Node3D, q: Dictionary, m: ShaderMaterial) -> void:
	var s: Array = q.size
	Carved.panel(n, Vector3(s[0], s[1], s[2]), Vector3(0, float(s[1]) * 0.5, 0), Carved.as_(m, q.get("carve", "lotus")))
	if q.get("solid", true):
		_solid(n, Vector2(s[0], s[2]) * 0.5, float(s[1]))


func _bowl(n: Node3D, q: Dictionary, m: ShaderMaterial) -> void:
	var big: float = q.get("big", 0.7)
	Carved.bowl(n, Vector3.ZERO, big, m, float(q.get("lights", 0.0)))
	_solid(n, Vector2.ONE * big * 0.5, big * 1.4)


func _wheel(n: Node3D, q: Dictionary, m: ShaderMaterial) -> void:
	Carved._put(n, Carved.disc_mesh(q.get("r", 2.0)), Carved.as_(m, "sun"), Vector3(0, 0, 0), PI)


func _arch(n: Node3D, q: Dictionary, m: ShaderMaterial) -> void:
	Carved.frame(n, float(q.get("wide", 4.0)), float(q.get("tall", 4.4)), m)
	for s in [-1.0, 1.0]:
		var p := n.global_position + Vector3(s * (float(q.get("wide", 4.0)) * 0.5 + 0.55), 0, 0).rotated(Vector3.UP, n.rotation.y)
		lv.world.add_box(Vector2(p.x, p.z), Vector2(0.55, 0.6), n.rotation.y, p.y - 1.0, p.y + float(q.get("tall", 4.4)))


## A great lotus cut into the floor, a hand high.
func _lotus_floor(n: Node3D, q: Dictionary, m: ShaderMaterial) -> void:
	var r: float = q.get("r", 3.0)
	var top := Carved._put(n, Carved.disc_mesh(r), Carved.as_(m, "sun"), Vector3(0, 0.10, 0))
	top.rotation.x = -PI * 0.5
	Carved._put(n, Carved.turned([[r + 0.25, -0.5], [r + 0.25, 0.0], [r, 0.10]], 40), Carved.as_(m, "beads"))


func _steps(n: Node3D, q: Dictionary, m: ShaderMaterial) -> void:
	var many: int = q.get("n", 4)
	var wide: float = q.get("wide", 4.0)
	for i in many:
		Carved.panel(n, Vector3(wide, 0.5, 0.62), Vector3(0, 0.1 * 0 + float(q.get("rise", 0.24)) * i - 0.13, 0.6 * i), Carved.as_(m, "vine"))


## A way of carved slabs, worn by a thousand years of feet; it follows the ground, a few are gone. "way": [[x, z], ...]
func _paving(n: Node3D, q: Dictionary, m: ShaderMaterial) -> void:
	n.transform = Transform3D.IDENTITY
	var wide: float = q.get("wide", 2.9)
	for i in q.way.size() - 1:
		var a := lv.ground(q.way[i])
		var b := lv.ground(q.way[i + 1])
		var go := (b - a) * Vector3(1, 0, 1)
		for e in [i, i + 1]: # room for the corner, so that no slab lies in another
			if e > 0 and e < q.way.size() - 1:
				var was := Vector2(q.way[e][0] - q.way[e - 1][0], q.way[e][1] - q.way[e - 1][1])
				var next := Vector2(q.way[e + 1][0] - q.way[e][0], q.way[e + 1][1] - q.way[e][1])
				var cut := go.normalized() * wide * 0.5 * tan(minf(absf(was.angle_to(next)), 1.6) * 0.5)
				if e == i:
					a += cut
				else:
					b -= cut
		go = (b - a) * Vector3(1, 0, 1)
		var many := maxi(roundi(go.length() / 1.42), 1)
		var each := go.length() / many
		for k in many:
			var c: Vector3 = a + go * ((k + 0.5) / many)
			var luck := SliceRealm.luck(c.x, c.z)
			if luck > 0.93:
				continue
			var f := go.normalized() * each * 0.5
			var up := lv.height_at(c.x + f.x, c.z + f.z)
			var low := lv.height_at(c.x - f.x, c.z - f.z)
			c.y = maxf(lv.height_at(c.x, c.z), (up + low) * 0.5)
			var s := Carved.panel(n, Vector3(wide * (1.0 - 0.06 * luck), 0.34, each - 0.05), Vector3.ZERO, Carved.as_(m, "lotus" if (k + i) % 4 != 2 else "sun"))
			s.transform = Transform3D(Basis(Vector3.UP, atan2(go.x, go.z) + (luck - 0.5) * 0.03) * Basis(Vector3.RIGHT, -atan2(up - low, each)), c + Vector3(0, 0.04 - 0.17 - 0.02 * luck, 0))


## A person of stone or bronze: a body of the game, held in one moment of a movement.
func _figure(n: Node3D, q: Dictionary, _m: ShaderMaterial) -> void:
	var f := SliceVanara.new()
	var man: Dictionary = SliceStory.read("people").get(q.get("who", "hermit"), {})
	f.set_meta("who", q.get("who", "hermit"))
	n.add_child(f)
	f.setup(man.get("look", "prince"), Color(man.get("tint", "ffffff")))
	f.scale = Vector3.ONE * float(q.get("big", 1.6))
	f.play_clip(q.get("clip", "Idle"), 0.0)
	f.anim.seek(float(q.get("t", 0.4)), true)
	f.anim.speed_scale = 0.0
	var b := StandardMaterial3D.new()
	b.albedo_color = Color(0.55, 0.34, 0.15) if q.get("bronze", true) else Color(0.5, 0.45, 0.39)
	b.metallic = 0.75 if q.get("bronze", true) else 0.0
	b.roughness = 0.38 if q.get("bronze", true) else 0.9
	for x in SliceActor._all(f, "MeshInstance3D"):
		x.material_override = b
	Carved.panel(n, Vector3(1.5, 0.5, 1.5) * float(q.get("big", 1.6)) * 0.7, Vector3(0, 0.02, 0), Carved.stone(0.4, "vine"))
	f.position.y = 0.35 * float(q.get("big", 1.6)) * 0.7
	f.set_process(false)
	n.set_meta("figure", f)
	_solid(n, Vector2.ONE * 0.5 * float(q.get("big", 1.6)), 1.8 * float(q.get("big", 1.6)))


## Hands of many people, large and small, blown on to the rock with red and white earth.
func _hands(n: Node3D, q: Dictionary, _m: ShaderMaterial) -> void:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = """
shader_type spatial;
uniform sampler2D noise : repeat_enable;
uniform sampler2D rock : source_color, repeat_enable;
uniform vec2 size = vec2(8.0, 3.0);
float cap(vec2 p, vec2 a, vec2 b, float r) { vec2 q = p - a; vec2 l = b - a; return length(q - l * clamp(dot(q, l) / dot(l, l), 0.0, 1.0)) - r; }
float hand(vec2 p) { // about 0.2 high, middle of the palm at 0
	float s = length(p * vec2(1.0, 0.9)) - 0.045;
	s = min(s, cap(p, vec2(-0.034, 0.03), vec2(-0.052, 0.098), 0.0095));
	s = min(s, cap(p, vec2(-0.012, 0.04), vec2(-0.018, 0.122), 0.0105));
	s = min(s, cap(p, vec2(0.012, 0.04), vec2(0.016, 0.118), 0.0105));
	s = min(s, cap(p, vec2(0.033, 0.03), vec2(0.046, 0.095), 0.009));
	s = min(s, cap(p, vec2(0.035, -0.01), vec2(0.086, 0.032), 0.0115));
	return s;
}
float rnd(vec2 p, float k) { return fract(sin(dot(p, vec2(127.1, 311.7)) + k * 74.7) * 43758.5453); }
void fragment() {
	vec2 m = UV * size;
	vec3 t = texture(rock, m * 0.3).rgb;
	float n = texture(noise, m * 0.8).r;
	vec3 c = t * vec3(0.72, 0.64, 0.56);
	for (int k = 0; k < 2; k++) {
		vec2 g = vec2(0.42, 0.46);
		vec2 cell = floor((m + float(k) * 0.21) / g);
		vec2 p = m + float(k) * 0.21 - (cell + 0.5) * g;
		float r = rnd(cell, float(k));
		p -= (vec2(rnd(cell, 3.0 + float(k)), rnd(cell, 5.0 + float(k))) - 0.5) * 0.16;
		float a = (r - 0.5) * 0.9;
		p = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * p;
		float y = cell.y * g.y;
		float child = step(y, 1.0) * step(0.4, rnd(cell, 9.0));
		float big = mix(1.0 + 0.25 * rnd(cell, 7.0), 0.58, child);
		if (r > 0.5) { p.x = -p.x; }
		float s = hand(p / big) * big;
		float here = step(0.30, rnd(cell, 11.0)) * smoothstep(0.0, 0.5, m.x) * smoothstep(size.x, size.x - 0.5, m.x) * smoothstep(size.y, size.y - 0.6, y + 0.4);
		vec3 paint = r > 0.33 ? vec3(0.50, 0.13, 0.06) : vec3(0.80, 0.74, 0.62);
		float blown = smoothstep(0.09, 0.0, s) * smoothstep(0.0, 0.006, s) * smoothstep(0.25, 0.6, n);
		float print = smoothstep(0.004, -0.004, s) * smoothstep(0.18, 0.5, n + 0.15);
		c = mix(c, paint, here * (r > 0.62 ? blown * 0.8 : print * 0.9));
	}
	ALBEDO = c;
	ROUGHNESS = 0.95;
	float edge = min(min(UV.x, 1.0 - UV.x) * size.x, min(UV.y, 1.0 - UV.y) * size.y);
	ALPHA = smoothstep(0.0, 0.5, edge + (n - 0.5) * 0.35);
}
"""
	var s: Array = q.get("size", [8.0, 2.8])
	m.set_shader_parameter("size", Vector2(s[0], s[1]))
	m.set_shader_parameter("noise", SliceRakshasa.noise())
	m.set_shader_parameter("rock", load("res://slice/assets/env/" + SliceBuildings.ROCK))
	Carved.panel(n, Vector3(float(s[0]) + 0.7, float(s[1]) + 1.2, 1.2), Vector3(0, float(s[1]) * 0.5, -0.65), Carved.stone(0.0, "courses", Color(0.42, 0.37, 0.33)))
	var w := PlaneMesh.new()
	w.size = Vector2(s[0], s[1])
	w.orientation = PlaneMesh.FACE_Z
	Carved._put(n, w, m, Vector3(0, float(s[1]) * 0.5 + 0.15, 0.02))
	_solid(n, Vector2(float(s[0]) * 0.5 + 0.35, 0.3), float(s[1]) + 1.0)


## Stones that grew from the floor in a thousand years of drops.
func _spires(n: Node3D, q: Dictionary, _m: ShaderMaterial) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(q.at)
	var wet := StandardMaterial3D.new()
	wet.albedo_texture = load("res://slice/assets/env/" + SliceBuildings.ROCK)
	wet.albedo_color = Color(0.62, 0.60, 0.60)
	wet.normal_enabled = true
	wet.normal_texture = load("res://slice/assets/env/" + SliceBuildings.ROCK_BUMPS)
	wet.uv1_triplanar = true
	wet.uv1_scale = Vector3.ONE * 0.4
	wet.roughness = 0.34
	var r: float = q.get("r", 2.0)
	for i in int(q.get("many", 5)):
		var p := Vector2.from_angle(rng.randf() * TAU) * r * sqrt(rng.randf()) * (0.0 if i == 0 else 1.0)
		var tall: float = float(q.get("tall", 3.0)) * (1.0 if i == 0 else rng.randf_range(0.25, 0.7))
		var w := tall * 0.17 + 0.12
		var pts := []
		for k in 7:
			var f := k / 6.0
			pts.append([w * pow(1.0 - f, 0.75) * rng.randf_range(0.85, 1.15) + 0.03, tall * f - 0.5])
		pts.append([0.0, tall - 0.42])
		var at := Vector3(p.x, 0, p.y)
		at.y = lv.height_at(n.global_position.x + p.x, n.global_position.z + p.y) - n.global_position.y
		var c := Carved._put(n, Carved.turned(pts, 9), wet, at, rng.randf() * TAU)
		c.rotation.x = rng.randf_range(-0.05, 0.05)
		if tall > 0.9:
			var g := c.global_position
			lv.world.add_box(Vector2(g.x, g.z), Vector2.ONE * w * 0.75, 0.0, g.y - 1.0, g.y + tall * 0.8)


## Black still water: it mirrors the small sun.
func _pool(n: Node3D, q: Dictionary, _m: ShaderMaterial) -> void:
	var w := StandardMaterial3D.new()
	w.albedo_color = Color(0.006, 0.010, 0.014)
	w.roughness = 0.04
	w.metallic = 0.0
	w.metallic_specular = 0.9
	w.normal_enabled = true
	w.normal_texture = load("res://slice/assets/env/" + SliceBuildings.ROCK_BUMPS)
	w.normal_scale = 0.05
	w.uv1_triplanar = true
	w.uv1_scale = Vector3.ONE * 0.25
	var p := PlaneMesh.new()
	p.size = Vector2.ONE * 2.0 * float(q.get("r", 3.0)) if not q.has("size") else Vector2(q.size[0], q.size[1])
	Carved._put(n, p, w, Vector3(0, 0.05, 0))


## Glow worms on the rock: the only light that was always here. They show where the walls are, and no more.
func _worms(many: int) -> void:
	var halls := other("halls")
	if halls == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = int(d.seed)
	var at: Array[Transform3D] = []
	var w := lv.world
	var tries := 0
	while at.size() < many and tries < many * 60:
		tries += 1
		var x := rng.randf_range(w.x0 + 2, w.x0 + w.wide - 2)
		var z := rng.randf_range(w.z0 + 2, w.z0 + w.deep - 2)
		var f: Vector2 = halls.floor_near(Vector2(x, z))
		if f.x < 0.8 or f.x > 5.0 or w.grad(x, z).length() < 1.0:
			continue
		var y := w.height(x, z)
		if y < f.y + 1.6 or w._edge.get_noise_2d(x * 1.3, z * 1.3 + 400.0) < 0.05: # they live in families
			continue
		for k in rng.randi_range(4, 11):
			var p := Vector3(x + rng.randfn(0.0, 0.7), 0, z + rng.randfn(0.0, 0.7))
			p.y = w.height(p.x, p.z) + 0.22
			at.append(Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.05, 0.16)), p))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = SliceGlory.quad(1.0)
	mm.instance_count = at.size()
	for i in at.size():
		mm.set_instance_transform(i, at[i])
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	var s := ShaderMaterial.new()
	s.shader = Shader.new()
	s.shader.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
varying float luck;
void vertex() {
	luck = fract(float(INSTANCE_ID) * 0.6180339);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]) * mat4(vec4(length(MODEL_MATRIX[0].xyz), 0, 0, 0), vec4(0, length(MODEL_MATRIX[0].xyz), 0, 0), vec4(0, 0, 1, 0), vec4(0, 0, 0, 1));
}
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float b = 0.6 + 0.4 * sin(TIME * (0.5 + luck) + luck * 40.0);
	ALBEDO = mix(vec3(0.20, 0.75, 0.95), vec3(0.35, 1.0, 0.75), luck) * (exp(-r * r * 40.0) * 3.0 + exp(-r * r * 6.0) * 0.32) * b * smoothstep(1.0, 0.7, r);
}
"""
	n.material_override = s
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.top_level = true
	n.set_meta("dressed", true)
	add_child(n)
