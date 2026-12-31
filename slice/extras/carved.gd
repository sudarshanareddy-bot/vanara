class_name Carved
extends RefCounted
## Carved stone and gold for the halls under the earth: pillars, door frames, friezes, kerbs, sun wheels, bowls of fire.
## Everything is turned or cut here in code; the carving itself is drawn by one shader, as true relief with its own
## shadows, so one good pattern serves everywhere. Used by the levels of The Golden Cave.
## Patterns: "frieze" (a band of lotuses between rows of beads), "lotus" (panels, a lotus in each), "sun" (one wheel of
## the sun), "vine" (a waving stem with leaves), "courses" (plain blocks), "beads", "flute" (a shaft).

const KINDS := ["courses", "frieze", "lotus", "sun", "vine", "beads", "flute"]
const CODE := """
shader_type spatial;
#include "res://slice/veil_window.gdshaderinc"
uniform sampler2D rock : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform int kind = 0;
uniform float gold = 0.5;      // how much of the raised carving still wears its gold leaf
uniform float all_gold = 0.0;  // 1: the thing itself is gold
uniform vec3 tint = vec3(0.60, 0.52, 0.43);
uniform float glow = 0.0;
varying vec3 wp;
varying vec3 wn;
float tooth(float r, float edge) { return smoothstep(edge, edge - 0.09, r); }
float flower(vec2 p, float n, float turn) { // a lotus seen from above, radius 1
	float r = length(p);
	float a = atan(p.y, p.x) / 6.28318 * n + turn;
	float x = abs(fract(a) - 0.5) * 2.0;
	float y = abs(fract(a + 0.5) - 0.5) * 2.0;
	float outer = tooth(r, mix(0.98, 0.60, x * x)) * (0.45 + 0.25 * (1.0 - x) - 0.18 * smoothstep(0.10, 0.0, x) * step(r, 0.86));
	float inner = tooth(r, mix(0.62, 0.36, y * y)) * (0.72 + 0.2 * (1.0 - y));
	float heart = tooth(r, 0.24) * (0.95 + 0.1 * sin(r * 60.0));
	return max(max(outer, inner), heart);
}
float beads(vec2 p, float step_) {
	vec2 q = vec2(mod(p.x, step_) - step_ * 0.5, p.y) / (step_ * 0.46);
	return sqrt(max(1.0 - dot(q, q), 0.0));
}
float relief(vec2 m, vec2 f, vec2 size) { // m: metres on this face, f: 0 to 1 across it
	float h = 0.0;
	if (kind == 1) {
		float y = m.y / size.y; // a band: beads, lotuses, beads
		float cell = size.y * 0.62;
		vec2 c = vec2(mod(m.x, cell) - cell * 0.5, (f.y - 0.5) * size.y);
		h = flower(c / (cell * 0.47), 8.0, 0.0);
		float s = max(size.y * 0.09, 0.03);
		h = max(h, beads(vec2(m.x, (f.y - 0.07) * size.y), s) * 0.8);
		h = max(h, beads(vec2(m.x, (f.y - 0.93) * size.y), s) * 0.8);
		h = max(h, 0.55 * smoothstep(0.012, 0.0, abs(abs(f.y - 0.5) - 0.37) - 0.012));
	} else if (kind == 2) {
		vec2 n = max(floor(size / 0.95 + 0.5), vec2(1.0));
		vec2 cs = size / n;
		vec2 c = (fract(f * n) - 0.5) * cs;
		float e = min(cs.x * 0.5 - abs(c.x), cs.y * 0.5 - abs(c.y));
		h = 0.75 * smoothstep(0.075, 0.055, e);
		h -= 0.35 * smoothstep(0.012, 0.0, e);
		h = max(h, flower(c / (min(cs.x, cs.y) * 0.36), 12.0, 0.25));
		vec2 k = abs(c) - cs * 0.5 + 0.17; // a bud in each corner
		h = max(h, 0.6 * smoothstep(0.075, 0.05, length(k)));
	} else if (kind == 3) {
		vec2 c = (f - 0.5) * size;
		float rad = min(size.x, size.y) * 0.44;
		float r = length(c) / rad;
		float a = atan(c.y, c.x) / 6.28318;
		float spoke = abs(fract(a * 12.0) - 0.5) * 2.0;
		h = 0.8 * smoothstep(0.03, 0.0, abs(r - 0.93) - 0.05);
		h = max(h, 0.6 * smoothstep(0.02, 0.0, abs(r - 0.79) - 0.02));
		h = max(h, step(r, 0.79) * step(0.3, r) * (1.0 - smoothstep(0.10 + 0.22 * (0.79 - r), 0.16 + 0.22 * (0.79 - r), 1.0 - spoke)) * 0.7);
		h = max(h, flower(c / (rad * 0.36), 12.0, 0.0));
		float flame = abs(fract(a * 24.0) - 0.5) * 2.0;
		h = max(h, step(1.0, r) * 0.55 * smoothstep(0.0, 0.05, 1.0 + 0.13 * flame - r));
		float e = min(size.x * 0.5 - abs(c.x), size.y * 0.5 - abs(c.y));
		h = max(h, 0.8 * smoothstep(0.10, 0.075, e));
		h = max(h, 0.7 * beads(vec2(c.x + c.y, e - 0.16), 0.11) * step(0.16 - 0.06, e) * step(e, 0.22));
	} else if (kind == 4) {
		float w = size.y;
		float x = m.x / w;
		float y = (f.y - 0.5);
		float stem = y - 0.20 * sin(x * 4.2);
		h = 0.7 * smoothstep(0.055, 0.03, abs(stem));
		vec2 c = vec2(mod(x, 0.748) - 0.374, y + 0.02);
		float up = mod(floor(x / 0.748), 2.0) * 2.0 - 1.0;
		h = max(h, flower((c - vec2(0.0, up * 0.13)) / 0.24, 7.0, 0.0));
		h = max(h, 0.6 * smoothstep(0.02, 0.0, abs(abs(y) - 0.46) - 0.02));
	} else if (kind == 5) {
		h = beads(vec2(m.x, (f.y - 0.5) * size.y), size.y);
	} else if (kind == 6) {
		float x = abs(fract(m.x / 0.17) - 0.5) * 2.0;
		h = sqrt(max(1.0 - x * x, 0.0)) * 0.8;
		float ring = mod(m.y, 1.15);
		h = mix(h, 0.95, smoothstep(0.09, 0.07, abs(ring - 0.5)));
		h = max(h, beads(vec2(m.x, ring - 0.5), 0.11) * step(abs(ring - 0.5), 0.055) * 1.2);
	} else {
		float row = floor(m.y / 0.62);
		vec2 q = vec2(fract(m.x / 1.3 + 0.5 * mod(row, 2.0)), fract(m.y / 0.62));
		float e = min(min(q.x, 1.0 - q.x) * 1.3, min(q.y, 1.0 - q.y) * 0.62);
		h = 0.5 * smoothstep(0.0, 0.03, e);
	}
	return h;
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}
void fragment() {
	if (veil_open(wp, FRAGCOORD.xy)) discard; // nothing built hides him (veil.gd)
	vec2 size = COLOR.rg * 25.5;
	vec2 m = UV * size;
	vec2 px = fwidth(m);
	float far = smoothstep(0.01, 0.05, max(px.x, px.y));
	float e = max(0.006, max(px.x, px.y) * 0.75);
	float h = relief(m, UV, size);
	vec2 d = vec2(relief(m + vec2(e, 0.0), UV + vec2(e, 0.0) / size, size) - h, relief(m + vec2(0.0, e), UV + vec2(0.0, e) / size, size) - h) / e;
	d = clamp(d * 0.055, -1.4, 1.4) * (1.0 - 0.5 * far);
	vec3 an = abs(wn);
	vec2 tuv = an.y > max(an.x, an.z) ? wp.xz : (an.x > an.z ? wp.zy : wp.xy);
	vec3 t = texture(rock, tuv * 0.33).rgb;
	float n = texture(noise, tuv * 0.11).r;
	float grey = dot(t, vec3(0.4, 0.4, 0.2));
	vec3 stone = tint * (0.55 + 0.9 * grey) * mix(0.72, 1.12, n);
	stone *= mix(0.42, 1.0, smoothstep(0.0, 0.42, h)); // old dust and shadow in the depths
	float leaf = smoothstep(0.42, 0.6, h) * smoothstep(1.0 - gold - 0.12, 1.0 - gold + 0.12, n * 0.75 + 0.25 * grey + 0.12);
	leaf = max(leaf, all_gold * mix(0.55, 1.0, smoothstep(0.05, 0.4, h + 0.2)));
	vec3 au = mix(vec3(0.62, 0.34, 0.09), vec3(1.0, 0.72, 0.30), smoothstep(0.1, 0.9, h * 0.6 + n * 0.5));
	ALBEDO = mix(stone, au, leaf);
	METALLIC = leaf * 0.62;
	ROUGHNESS = mix(0.82, 0.30 + 0.2 * n, leaf);
	SPECULAR = 0.45;
	EMISSION = au * leaf * (glow + 0.015);
	vec3 T = normalize(TANGENT); vec3 B = normalize(BINORMAL);
	NORMAL = normalize(NORMAL - T * d.x - B * d.y);
}
"""
static var _shader: Shader
static var _mats := {}


## gold: 0 to 1; "real": the thing is of gold. glow: it shines by itself (in the palace).
static func stone(gold := 0.5, kind := "courses", tint := Color(0.60, 0.52, 0.43), real := 0.0, glow := 0.0) -> ShaderMaterial:
	var key := [gold, kind, tint, real, glow]
	if _mats.has(key):
		return _mats[key]
	if _shader == null:
		_shader = Shader.new()
		_shader.code = CODE
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("rock", load("res://slice/assets/env/" + SliceBuildings.ROCK) if ResourceLoader.exists("res://slice/assets/env/" + SliceBuildings.ROCK) else null)
	m.set_shader_parameter("noise", SliceRakshasa.noise())
	m.set_shader_parameter("kind", KINDS.find(kind))
	m.set_shader_parameter("gold", gold)
	m.set_shader_parameter("all_gold", real)
	m.set_shader_parameter("tint", Vector3(tint.r, tint.g, tint.b))
	m.set_shader_parameter("glow", glow)
	_mats[key] = m
	return m


## The same stone with another carving.
static func as_(m: ShaderMaterial, kind: String) -> ShaderMaterial:
	for key: Array in _mats:
		if _mats[key] == m:
			return stone(key[0], kind, key[2], key[3], key[4])
	return m


static func _put(on: Node3D, mesh: Mesh, m: Material, at := Vector3.ZERO, turn := 0.0) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = m
	n.position = at
	n.rotation.y = turn
	n.set_meta("dressed", true)
	on.add_child(n)
	return n


static func _mark(st: SurfaceTool, w: float, h: float) -> void:
	st.set_color(Color(minf(w / 25.5, 1.0), minf(h / 25.5, 1.0), 0.0))


## A cut block whose faces know their own size, so that every carving fits its face. Its edges are taken off.
static func block(size: Vector3, edge := 0.03) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h := size * 0.5
	for q: Array in [[Vector3.BACK, Vector3.RIGHT], [Vector3.FORWARD, Vector3.LEFT], [Vector3.RIGHT, Vector3.FORWARD], [Vector3.LEFT, Vector3.BACK], [Vector3.UP, Vector3.RIGHT], [Vector3.DOWN, Vector3.RIGHT]]:
		var n: Vector3 = q[0]
		var r: Vector3 = q[1]
		var u := n.cross(r)
		var w := absf(r.dot(h))
		var t := absf(u.dot(h))
		var out := absf(n.dot(h))
		_mark(st, w * 2.0, t * 2.0)
		st.set_tangent(Plane(r, 1.0))
		var c := func(x: float, y: float) -> void:
			st.set_normal(n)
			st.set_uv(Vector2(x * 0.5 + 0.5, y * 0.5 + 0.5))
			st.add_vertex(n * out + r * x * (w - edge) + u * y * (t - edge))
		for p in [[-1, -1], [1, 1], [1, -1], [-1, -1], [-1, 1], [1, 1]]:
			c.call(float(p[0]), float(p[1]))
		# the bevel towards the next two faces
		for side: Array in [[r, u, w, t], [u, -r, t, w]]:
			for s in [-1.0, 1.0]:
				var out2: Vector3 = side[0] * s
				var run: Vector3 = side[1]
				var a: Vector3 = n * out + out2 * (side[2] - edge)
				var b: Vector3 = n * (out - edge * 0.5) + out2 * (side[2] - edge * 0.5)
				var e: Vector3 = run * (side[3] - edge)
				var nn := (n + out2 * 0.6).normalized()
				var quad := [a - e, a + e, b + e, a - e, b + e, b - e]
				if (quad[1] - quad[0]).cross(quad[2] - quad[0]).dot(nn) > 0.0:
					quad.reverse()
				for v: Vector3 in quad:
					st.set_normal(nn)
					st.set_uv(Vector2(0.5, 0.0))
					st.add_vertex(v)
	return st.commit()


static func panel(on: Node3D, size: Vector3, at: Vector3, m: Material, turn := 0.0) -> MeshInstance3D:
	return _put(on, block(size), m, at, turn)


## A turned shape, [radius, height] from the bottom up. sides 4 gives a square one, 8 an eight-sided one.
static func turned(pts: Array, sides := 20, flat := false) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var long := 0.0
	var widest := 0.0
	for i in pts.size():
		widest = maxf(widest, pts[i][0])
		if i > 0:
			long += Vector2(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]).length()
	_mark(st, TAU * widest, long)
	var gone := 0.0
	for i in pts.size() - 1:
		var a := Vector2(pts[i][0], pts[i][1])
		var b := Vector2(pts[i + 1][0], pts[i + 1][1])
		var l := a.distance_to(b)
		var out := Vector2(b.y - a.y, a.x - b.x).normalized()
		for k in sides:
			var w0 := (k + 0.5) * TAU / sides
			var w1 := (k + 1.5) * TAU / sides
			for c: Array in [[a, w0, 0.0, 0], [b, w0, l, 0], [b, w1, l, 1], [a, w0, 0.0, 0], [b, w1, l, 1], [a, w1, 0.0, 1]]:
				var w: float = (w0 + w1) * 0.5 if flat else c[1]
				var dir := Vector3(sin(w), 0, cos(w))
				st.set_normal((dir * out.x + Vector3.UP * out.y).normalized())
				st.set_tangent(Plane(Vector3(cos(w), 0, -sin(w)), 1.0))
				st.set_uv(Vector2((k + c[3]) / float(sides), (gone + c[2]) / maxf(long, 0.01)))
				st.add_vertex(Vector3(sin(c[1]) * c[0].x, c[0].y, cos(c[1]) * c[0].x))
		gone += l
	return st.commit()


## A temple pillar: carved foot, fluted shaft with girdles, a pot, a capital with brackets. thick: half its foot.
static func pillar(on: Node3D, at: Vector3, tall: float, thick: float, m: ShaderMaterial, turn := 0.0, lv: SliceLevel = null) -> Node3D:
	var n := Node3D.new()
	on.add_child(n)
	n.position = at
	n.rotation.y = turn
	var s := thick
	panel(n, Vector3(s * 2.3, s * 0.5, s * 2.3), Vector3(0, s * 0.25, 0), as_(m, "vine"))
	panel(n, Vector3(s * 2.0, s * 1.9, s * 2.0), Vector3(0, s * 1.45, 0), as_(m, "lotus"))
	panel(n, Vector3(s * 2.25, s * 0.28, s * 2.25), Vector3(0, s * 2.54, 0), as_(m, "beads"))
	var top := tall - s * 2.6
	var y := s * 2.68
	_put(n, turned([[s * 1.0, y], [s * 0.98, y + s * 0.3], [s * 0.72, y + s * 0.6]], 8, true), as_(m, "courses"))
	_put(n, turned([[s * 0.74, y + s * 0.6], [s * 0.68, top - s * 0.9]], 24), as_(m, "flute"))
	_put(n, turned([[s * 0.70, top - s * 1.1], [s * 0.95, top - s * 0.95], [s * 0.72, top - s * 0.8], [s * 1.05, top - s * 0.35], [s * 1.12, top - s * 0.1], [s * 0.92, top + s * 0.12], [s * 0.70, top + s * 0.22], [s * 0.70, top + s * 0.4]], 24), as_(m, "beads"))
	_put(n, turned([[s * 0.66, top + s * 0.1], [s * 0.74, top + s * 0.4], [s * 1.35, top + s * 0.95], [s * 1.42, top + s * 1.1]], 8, true), as_(m, "frieze"))
	_put(n, turned([[s * 0.74, top + s * 0.38], [s * 0.74, top + s * 1.8]], 8, true), as_(m, "courses")) # the heart of the capital: the brackets sit in it
	for a in 2:
		panel(n, Vector3(s * 4.2, s * 0.55, s * 1.0), Vector3(0, top + s * 1.38, 0), as_(m, "frieze"), a * PI * 0.5)
		for e in [-1.0, 1.0]: # the drop at each bracket's end
			_put(n, turned([[0.02, -s * 0.75], [s * 0.2, -s * 0.5], [s * 0.3, -s * 0.2], [s * 0.18, 0.0]], 8), as_(m, "beads"), Vector3(e * s * 1.85, top + s * 1.12, 0).rotated(Vector3.UP, a * PI * 0.5))
	panel(n, Vector3(s * 2.9, s * 0.42, s * 2.9), Vector3(0, top + s * 1.86, 0), as_(m, "lotus"))
	if lv:
		var w := n.global_position
		lv.world.add_box(Vector2(w.x, w.z), Vector2(s * 1.12, s * 1.12), n.global_rotation.y, w.y - 1.0, w.y + tall)
	return n


## A pot with a point: what stands on towers and gates.
static func finial(on: Node3D, at: Vector3, big: float, m: ShaderMaterial) -> void:
	_put(on, turned([[big * 0.5, 0.0], [big * 0.55, big * 0.1], [big * 0.3, big * 0.22], [big * 0.52, big * 0.5], [big * 0.5, big * 0.75], [big * 0.18, big * 0.95], [big * 0.28, big * 1.05], [big * 0.1, big * 1.25], [0.01, big * 1.75]], 14), as_(m, "beads"), at)


## The frame of a door `w` wide and `t` tall: two pillars, beams, an arch of flames with a sun in it.
static func frame(on: Node3D, w: float, t: float, m: ShaderMaterial) -> void:
	for s in [-1.0, 1.0]:
		var x: float = s * (w * 0.5 + 0.55)
		pillar(on, Vector3(x, 0, 0), t + 0.1, 0.5, m)
		finial(on, Vector3(x * 1.12, t + 1.25, 0), 0.62, stone(1.0, "beads", Color(0.6, 0.45, 0.3), 1.0))
	panel(on, Vector3(w + 3.0, 0.62, 1.15), Vector3(0, t + 0.40, 0), as_(m, "frieze"))
	panel(on, Vector3(w + 3.5, 0.22, 1.45), Vector3(0, t + 0.82, 0), as_(m, "beads"))
	panel(on, Vector3(w + 2.6, 0.34, 0.95), Vector3(0, t + 1.10, 0), as_(m, "vine"))
	arch(on, Vector3(0, t + 1.25, 0), w * 0.42, 0.42, m)


## An arch of stone flames over a wheel of the sun.
static func arch(on: Node3D, at: Vector3, r: float, thick: float, m: ShaderMaterial) -> void:
	var n := maxi(int(r * 7.0), 9)
	for i in n:
		var a := PI * (i + 0.5) / n
		var p := at + Vector3(cos(a) * r, sin(a) * r, 0)
		var b := panel(on, Vector3(r * PI / n * 1.08, 0.36, thick), p, as_(m, "vine"))
		b.rotation.z = a - PI * 0.5
		var f := _put(on, turned([[0.15, 0.0], [0.17, 0.12], [0.02, 0.42]], 4, true), as_(m, "courses"), at + Vector3(cos(a), sin(a), 0) * (r + 0.15))
		f.rotation.z = a - PI * 0.5
	var disc := _put(on, disc_mesh(r * 0.82), as_(m, "sun"), at + Vector3(0, r * 0.40, thick * 0.3))
	disc.rotation.y = PI
	var back := _put(on, disc_mesh(r * 0.82), as_(m, "sun"), at + Vector3(0, r * 0.40, -thick * 0.3))
	back.rotation.y = 0.0


## A flat round plate, looking to -z, whose face carries one carving.
static func disc_mesh(r: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_mark(st, r * 2.0, r * 2.0)
	const N := 40
	st.set_normal(Vector3.FORWARD)
	st.set_tangent(Plane(Vector3.LEFT, 1.0))
	for i in N:
		for w: float in [-1.0, float(i + 1), float(i)]:
			var p := Vector2.ZERO if w < 0.0 else Vector2.from_angle(w * TAU / N)
			st.set_uv(Vector2(0.5 - p.x * 0.5, p.y * 0.5 + 0.5))
			st.add_vertex(Vector3(p.x * r, p.y * r, 0))
	return st.commit()


## The edge of a shaft: carved slabs from a to b, with a small lotus post where two meet. Solid, low, no hindrance.
static func kerb(on: Node3D, a: Vector3, b: Vector3, m: ShaderMaterial, lv: SliceLevel = null, high := 0.22, wide := 0.62, down := 0.9) -> void:
	var way := b - a
	var turn := atan2(-way.z, way.x)
	var n := maxi(roundi(way.length() / 2.4), 1)
	for i in n:
		var p := a.lerp(b, (i + 0.5) / n)
		panel(on, Vector3(way.length() / n - 0.02, high + 0.9, wide), p + Vector3(0, high * 0.5 - 0.45, 0), as_(m, "frieze"), turn)
		if down > 0.9: # the shaft is lined with cut stone, a band of vines below the edge
			panel(on, Vector3(way.length() / n, down - 0.9, wide - 0.16), p + Vector3(0, -(down + 0.9) * 0.5, 0), as_(m, "courses"), turn)
			panel(on, Vector3(way.length() / n - 0.02, 0.7, wide), p + Vector3(0, -2.6, 0), as_(m, "vine"), turn)
	if lv:
		var c := (a + b) * 0.5
		lv.world.add_box(Vector2(c.x, c.z), Vector2(way.length() * 0.5, wide * 0.5), turn, a.y - maxf(down, 1.0), a.y + high)


## A bowl on a foot; with fire: it burns, softly.
static func bowl(on: Node3D, at: Vector3, big: float, m: ShaderMaterial, lights := 0.0) -> void:
	_put(on, turned([[big * 0.5, 0.0], [big * 0.5, big * 0.15], [big * 0.2, big * 0.35], [big * 0.16, big * 0.8], [big * 0.3, big * 0.95], [big * 0.72, big * 1.25], [big * 0.8, big * 1.42], [big * 0.7, big * 1.42], [big * 0.4, big * 1.25]], 18), as_(m, "beads"), at)
	if lights > 0.0:
		var f := SliceFx.fire(big * 0.55, false)
		on.add_child(f)
		f.position = at + Vector3(0, big * 1.35, 0)
		SliceGlory.shine(on, at + Vector3(0, big * 2.2, 0), Color(1.0, 0.62, 0.28), lights, 9.0)
