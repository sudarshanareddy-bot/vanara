extends SliceExtra
## What stands in the halls under the earth. "items": {"k": kind, "at": [x, z], "turn": degrees, "up": metres, ...}
##   pillar (tall, thick), kerb (to), panel (size, carve), bowl (big, lights), wheel (r), lotus_floor (r),
##   figure (who, clip, big: a person of bronze or stone), hands (a wall full of handprints), arch (r), steps (n, wide), paving (way, wide), deep_water (size: at the bottom of a shaft)
##   spires (many, r: stones that grew from the floor), pool (r: black water), tree (big: a tree of gold)
##   rock (size [x, y, z], seed, solid: raw rock left standing or hanging over; its middle is at `up`)
## "gold": 0 to 1 for all of them. "worms": how many glow worms hang on the walls of the halls.

var made: Array = [] ## the nodes, one for each item


func first() -> Dictionary:
	return {"items": [], "gold": 0.4, "tint": [0.60, 0.52, 0.43], "worms": 0, "roots": 0, "real": 0.0, "glow": 0.0, "seed": 6}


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
	if d.roots > 0:
		_roots(int(d.roots))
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


## The old road: slabs sunk into the ground, cut to a wedge where it bends, two or three side by side, every now and then
## a great carved one. A thousand years have cracked some and taken others; earth and rubble lie there instead.
##   "way": [[x, z], ...], "wide"
func _paving(n: Node3D, q: Dictionary, m: ShaderMaterial) -> void:
	n.transform = Transform3D.IDENTITY
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(q.way)
	var wide: float = q.get("wide", 3.0)
	var bend := Curve2D.new() # soft bends
	var many: int = q.way.size()
	for i in many:
		var p := Vector2(q.way[i][0], q.way[i][1])
		var pull := Vector2.ZERO
		if i > 0 and i < many - 1:
			var a := Vector2(q.way[i - 1][0], q.way[i - 1][1])
			var b := Vector2(q.way[i + 1][0], q.way[i + 1][1])
			pull = (b - a).normalized() * minf(p.distance_to(a), p.distance_to(b)) * 0.36
		bend.add_point(p, -pull, pull)
	var long := bend.get_baked_length()
	var stones := {"plain": SurfaceTool.new(), "lotus": SurfaceTool.new(), "sun": SurfaceTool.new(), "rubble": SurfaceTool.new()}
	for k in stones:
		stones[k].begin(Mesh.PRIMITIVE_TRIANGLES)
	var at := func(s: float, side: float) -> Vector2: # s metres along the road, side: from its middle to the right
		var p := bend.sample_baked(clampf(s, 0.0, long))
		var go := (bend.sample_baked(minf(s + 0.3, long)) - bend.sample_baked(maxf(s - 0.3, 0.0))).normalized()
		return p + Vector2(-go.y, go.x) * side
	var s := 0.0
	var row := 0
	while s < long - 0.5:
		var deep := minf(rng.randf_range(0.95, 1.35), long - s)
		var carved: bool = row % 5 == 2
		if carved:
			deep = minf(wide * 0.56, long - s)
		var cuts: Array = [-0.5, 0.5] if carved else [-0.5, rng.randf_range(-0.16, 0.16), 0.5] if rng.randf() < 0.6 else [-0.5, rng.randf_range(-0.24, -0.12), rng.randf_range(0.12, 0.24), 0.5]
		for c in cuts.size() - 1:
			var end: float = 0.0 if carved else rng.randf_range(-0.12, 0.10) # the edge of the road is never straight
			var l: float = cuts[c] * wide - (end if c == 0 else 0.0)
			var r: float = cuts[c + 1] * wide + (end if c == cuts.size() - 2 else 0.0)
			var gone: bool = not carved and rng.randf() < 0.13
			var mid: Vector2 = at.call(s + deep * 0.5, (l + r) * 0.5)
			if gone:
				for k in rng.randi_range(5, 9):
					_pebble(stones.rubble, at.call(s + rng.randf() * deep, lerpf(l, r, rng.randf())), rng.randf_range(0.05, 0.17), rng)
				continue
			var gap := 0.035
			var quad := [at.call(s + gap, l + gap), at.call(s + gap, r - gap), at.call(s + deep - gap, r - gap), at.call(s + deep - gap, l + gap)]
			if not carved:
				for k in 4: # worn corners
					quad[k] = quad[k].lerp(mid, rng.randf_range(0.0, 0.07))
			var sunk := rng.randf_range(0.0, 0.035)
			if not carved and rng.randf() < 0.22: # cracked across
				var f := rng.randf_range(0.3, 0.7)
				var g: float = clampf(f + rng.randf_range(-0.2, 0.2), 0.2, 0.8)
				var a: Vector2 = quad[0].lerp(quad[3], f)
				var b: Vector2 = quad[1].lerp(quad[2], g)
				var off: Vector2 = (quad[3] - quad[0]).normalized() * 0.02
				_sett(stones.plain, [quad[0], quad[1], b - off, a - off], sunk, rng)
				_sett(stones.plain, [a + off, b + off, quad[2], quad[3]], sunk + 0.02, rng)
			else:
				_sett(stones["plain" if not carved else "sun" if row % 10 == 7 else "lotus"], quad, sunk, rng)
		for e in [-1.0, 1.0]: # what the edges have lost
			if rng.randf() < 0.55:
				_pebble(stones.rubble, at.call(s + rng.randf() * deep, e * (wide * 0.5 + rng.randf_range(0.02, 0.5))), rng.randf_range(0.04, 0.14), rng)
		s += deep
		row += 1
	var rock := StandardMaterial3D.new()
	rock.albedo_texture = load("res://slice/assets/env/" + SliceBuildings.ROCK)
	rock.albedo_color = SliceRealm.col(d.tint) * 1.5
	rock.normal_enabled = true
	rock.normal_texture = load("res://slice/assets/env/" + SliceBuildings.ROCK_BUMPS)
	rock.normal_scale = 0.8
	rock.uv1_triplanar = true
	rock.uv1_world_triplanar = true
	rock.uv1_scale = Vector3.ONE * 0.45
	rock.roughness = 0.42 # trodden smooth, and damp
	for k in stones:
		Carved._put(n, stones[k].commit(), rock if k in ["plain", "rubble"] else Carved.as_(m, k))


## One stone of the road, its four corners given along the ground: they follow it, so it neither floats nor drowns.
func _sett(st: SurfaceTool, c: Array, sunk: float, rng: RandomNumberGenerator) -> void:
	var top := []
	var tilt := rng.randf_range(-0.012, 0.012)
	for k in 4:
		top.append(Vector3(c[k].x, lv.height_at(c[k].x, c[k].y) + 0.055 - sunk + (tilt if k < 2 else -tilt), c[k].y))
	var mid: Vector3 = (top[0] + top[1] + top[2] + top[3]) * 0.25
	mid.y = maxf(mid.y, lv.height_at(mid.x, mid.z) + 0.03)
	var inner := top.map(func(v: Vector3) -> Vector3: return v + (mid - v).normalized() * 0.05)
	var n: Vector3 = (top[2] - top[0]).cross(top[1] - top[3]).normalized()
	if n.y < 0.0:
		n = -n
	var across: Vector3 = (top[1] - top[0]).normalized()
	Carved._mark(st, top[0].distance_to(top[1]), top[0].distance_to(top[3]))
	st.set_tangent(Plane(across, 1.0))
	var uv := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for k in 4: # four triangles round the middle
		var o := (k + 1) % 4
		_tri(st, [inner[k], inner[o], mid], [uv[k], uv[o], Vector2(0.5, 0.5)], n)
		var out: Vector3 = ((top[k] + top[o]) * 0.5 - mid) * Vector3(1, 0, 1)
		var low := Vector3(0, 0.035, 0)
		var slant := (out.normalized() + Vector3.UP).normalized()
		_tri(st, [inner[k], inner[o], top[o] - low], [Vector2(0.5, 0), Vector2(0.5, 0), Vector2(0.5, 0)], slant)
		_tri(st, [inner[k], top[o] - low, top[k] - low], [Vector2(0.5, 0), Vector2(0.5, 0), Vector2(0.5, 0)], slant)
		var deep := Vector3(0, 0.3, 0)
		_tri(st, [top[k] - low, top[o] - low, top[o] - deep], [Vector2(0.5, 0), Vector2(0.5, 0), Vector2(0.5, 0)], out.normalized())
		_tri(st, [top[k] - low, top[o] - deep, top[k] - deep], [Vector2(0.5, 0), Vector2(0.5, 0), Vector2(0.5, 0)], out.normalized())


static func _tri(st: SurfaceTool, v: Array, uv: Array, n: Vector3) -> void:
	var way: Array = [0, 1, 2]
	if (v[1] - v[0]).cross(v[2] - v[0]).dot(n) > 0.0:
		way = [0, 2, 1]
	for k in way:
		st.set_normal(n)
		st.set_uv(uv[k])
		st.add_vertex(v[k])


## A broken stone, half in the earth.
func _pebble(st: SurfaceTool, p: Vector2, r: float, rng: RandomNumberGenerator) -> void:
	var c := Vector3(p.x, lv.height_at(p.x, p.y) - r * 0.1, p.y)
	var ring := []
	var turn := rng.randf() * TAU
	for k in 5:
		ring.append(c + Vector3(cos(turn + k * TAU / 5.0), 0, sin(turn + k * TAU / 5.0)) * r * rng.randf_range(0.8, 1.3))
	var top := c + Vector3(rng.randf_range(-0.3, 0.3) * r, r * rng.randf_range(0.6, 0.95), rng.randf_range(-0.3, 0.3) * r)
	Carved._mark(st, 1.0, 1.0)
	st.set_tangent(Plane(Vector3.RIGHT, 1.0))
	for k in 5:
		var a: Vector3 = ring[k]
		var b: Vector3 = ring[(k + 1) % 5]
		var sh := a.lerp(top, 0.55) + Vector3(0, r * 0.22, 0)
		var sh2 := b.lerp(top, 0.55) + Vector3(0, r * 0.22, 0)
		for t: Array in [[a - Vector3(0, r * 0.6, 0), b - Vector3(0, r * 0.6, 0), sh2], [a - Vector3(0, r * 0.6, 0), sh2, sh], [sh, sh2, top]]:
			var nn: Vector3 = (t[1] - t[0]).cross(t[2] - t[0]).normalized()
			if nn.dot(t[0] + t[1] + t[2] - c * 3.0) < 0.0:
				nn = -nn
			_tri(st, t, [Vector2.ZERO, Vector2.RIGHT, Vector2.ONE], nn)


## Far down in a shaft: water that nobody has ever drunk, with the glow of small living things in it.
func _deep_water(n: Node3D, q: Dictionary, _m: ShaderMaterial) -> void:
	var w := ShaderMaterial.new()
	w.shader = Shader.new()
	w.shader.code = """
shader_type spatial;
render_mode unshaded, shadows_disabled, fog_disabled;
uniform sampler2D noise : repeat_enable;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz;
	float a = texture(noise, p * 0.055 + vec2(TIME * 0.006, 0.0)).r;
	float b = texture(noise, p * 0.13 - vec2(0.0, TIME * 0.011) + a * 0.25).r;
	float vein = smoothstep(0.10, 0.0, abs(a - b)) * smoothstep(0.35, 0.7, texture(noise, p * 0.03).r);
	float dots = smoothstep(0.80, 0.95, texture(noise, p * 0.9 + a * 0.1).r);
	ALBEDO = vec3(0.003, 0.012, 0.018) + vec3(0.03, 0.30, 0.34) * vein * 0.55 + vec3(0.10, 0.75, 0.65) * dots * 0.35;
}
"""
	w.set_shader_parameter("noise", SliceRakshasa.noise())
	var p := PlaneMesh.new()
	p.size = Vector2(q.size[0], q.size[1])
	Carved._put(n, p, w, Vector3(0, 0.7, 0)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Roots that found their way down through the rock and drink the light of the deep: thin glowing threads on the walls.
func _roots(many: int) -> void:
	var halls := other("halls")
	if halls == null:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = int(d.seed) + 9
	var w := lv.world
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var made_ := 0
	var tries := 0
	while made_ < many and tries < many * 80:
		tries += 1
		var p := Vector2(rng.randf_range(w.x0 + 3, w.x0 + w.wide - 3), rng.randf_range(w.z0 + 3, w.z0 + w.deep - 3))
		var f: Vector2 = halls.floor_near(p)
		if f.x < 2.2 or f.x > 5.0 or w.grad(p.x, p.y).length() < 1.0 or w.height(p.x, p.y) < f.y + 2.5:
			continue
		made_ += 1
		for branch in rng.randi_range(2, 4):
			var at := p
			var r := rng.randf_range(0.022, 0.05)
			var luck := rng.randf()
			var was := []
			var far := rng.randi_range(14, 34)
			for k in far:
				var down := -w.grad(at.x, at.y).normalized()
				var side := Vector2(-down.y, down.x)
				var t := r * (1.0 - float(k) / far) + 0.006
				var c := Vector3(at.x, w.height(at.x, at.y) + 0.09, at.y)
				var now := [c - Vector3(side.x, 0, side.y) * t, c + Vector3(side.x, 0, side.y) * t]
				if not was.is_empty():
					for v: Array in [[was[0], 0.0], [was[1], 1.0], [now[1], 1.0], [was[0], 0.0], [now[1], 1.0], [now[0], 0.0]]:
						st.set_color(Color(luck, 1.0 - float(k) / far, 0.0))
						st.set_uv(Vector2(v[1], k * 0.3))
						st.add_vertex(v[0])
				was = now
				at += (down + side * rng.randf_range(-1.6, 1.6)).normalized() * 0.2
				if halls.floor_near(at).x < 0.5:
					break
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
void fragment() {
	float x = 1.0 - abs(UV.x - 0.5) * 2.0;
	float pulse = 0.55 + 0.45 * sin(UV.y * 1.7 - TIME * 0.8 + COLOR.r * 30.0);
	ALBEDO = mix(vec3(0.02, 0.10, 0.09), mix(vec3(0.10, 0.75, 0.70), vec3(0.45, 0.80, 0.35), COLOR.r), x * pulse * COLOR.g) * 0.8;
}
"""
	var n := Carved._put(self, st.commit(), m)
	n.top_level = true
	n.position = Vector3.ZERO


## A person of stone or bronze: a body of the game, held in one moment of a movement.
## A tree of gold and coloured stone, about 5 m high; big: its size.
func _tree(n: Node3D, q: Dictionary, _m: ShaderMaterial) -> void:
	var big := float(q.get("big", 1.0))
	var c := SliceOrnate.cut("golden_tree", {"high": 5.0 * big, "seed": int(q.get("seed", 1 + absi(int(n.position.x * 7.0)) % 5))})
	Carved._put(n, c.mesh(), SliceOrnate.stone("gold", lv))
	_solid(n, Vector2(0.3, 0.3) * big, 3.0 * big)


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
	f.position.y = 0.27 * float(q.get("big", 1.6)) * 0.7
	f.set_process(false)
	f.set_meta("hangs", true) # his floor is the pedestal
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


## Raw rock that the masons left: a rough lump with flat faces, its middle at the item's height.
func _rock(n: Node3D, q: Dictionary, _m: ShaderMaterial) -> void:
	var s: Array = q.get("size", [4.0, 3.0, 4.0])
	var noise := FastNoiseLite.new()
	noise.seed = int(q.get("seed", absi(hash(q.at)) % 1000))
	noise.frequency = 0.8
	var rows := 9
	var cols := 14
	var pts := []
	for j in rows + 1:
		var row := []
		var a := PI * j / rows
		for i in cols:
			var dir := Vector3(sin(a) * cos(TAU * i / cols), cos(a), sin(a) * sin(TAU * i / cols))
			var k := 1.0 + noise.get_noise_3dv(dir * 1.7) * 0.42 + noise.get_noise_3dv(dir * 4.5) * 0.14
			row.append(Vector3(dir.x * float(s[0]), dir.y * float(s[1]), dir.z * float(s[2])) * 0.5 * k)
		pts.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for j in rows:
		for i in cols:
			var i2 := (i + 1) % cols
			for v: Vector3 in [pts[j][i], pts[j][i2], pts[j + 1][i2], pts[j][i], pts[j + 1][i2], pts[j + 1][i]]:
				st.add_vertex(v)
	st.generate_normals()
	var raw := StandardMaterial3D.new()
	raw.albedo_texture = load("res://slice/assets/env/" + SliceBuildings.ROCK)
	raw.albedo_color = SliceRealm.col(q.get("tint", [0.58, 0.52, 0.46]))
	raw.normal_enabled = true
	raw.normal_texture = load("res://slice/assets/env/" + SliceBuildings.ROCK_BUMPS)
	raw.uv1_triplanar = true
	raw.uv1_scale = Vector3.ONE * 0.25
	raw.roughness = 0.92
	raw.cull_mode = BaseMaterial3D.CULL_DISABLED
	Carved._put(n, st.commit(), raw)
	if q.get("solid", true):
		_solid(n, Vector2(float(s[0]), float(s[2])) * 0.38, float(s[1]) * 0.4)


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
		if f.x < 0.2 or f.x > 5.0 or w.grad(x, z).length() < 0.6:
			continue
		var y := w.height(x, z)
		if w._edge.get_noise_2d(x * 1.3, z * 1.3 + 400.0) < 0.05: # they live in families
			continue
		for k in rng.randi_range(4, 11):
			var p := Vector3(x + rng.randfn(0.0, 0.7), 0, z + rng.randfn(0.0, 0.7))
			p.y = w.height(p.x, p.z) + 0.22
			at.append(Transform3D(Basis().scaled(Vector3.ONE * rng.randf_range(0.08, 0.22)), p))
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
