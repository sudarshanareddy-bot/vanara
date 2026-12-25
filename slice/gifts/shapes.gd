class_name SliceGodFx
extends RefCounted
## What the gifts of the gods look like. Each has one plain shape that says what it
## does and how far it reaches: wind is a rolling front that carries leaves, the
## ocean a standing pillar of water, frost a field of crystals, lightning a jagged
## stroke, sunlight a shaft. All are single meshes moved in their shader.

static var _shaders := {}
static var _meshes := {}

const HEAD := "shader_type spatial;\nrender_mode unshaded, %s, cull_disabled, shadows_disabled, depth_draw_never;\nuniform vec4 col : source_color = vec4(1.0);\nuniform float k = 0.0;\n"

const BEAM := """
varying vec3 axis;
void vertex() { axis = normalize((MODELVIEW_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xyz); }
void fragment() {
	vec3 v = normalize(VIEW - axis * dot(VIEW, axis));
	float across = mix(0.38, 1.0, smoothstep(0.1, 0.65, length(VIEW - axis * dot(VIEW, axis)))); // looked at from its end it must not heap up into a white blot
	float f = abs(dot(normalize(NORMAL), v));       // 1 in the middle of the shaft, 0 at its rim
	float thin = k * k * 0.85;
	f = clamp((f - thin) / (1.0 - thin), 0.0, 1.0);
	float u = 1.0 - UV.y * 2.0; // the side of a cylinder has only the upper half of the sheet
	float ends = smoothstep(0.0, 0.05, u) * pow(1.0 - u, 0.8) * smoothstep(0.0, 0.12, k * 9.0 - u); // it thins out into the air, it is not cut off
	float run = 0.75 + 0.25 * sin(u * 46.0 - k * 60.0 + UV.x * 12.0);
	float core = smoothstep(0.72, 0.95, f);
	ALBEDO = mix(col.rgb, vec3(1.0, 0.95, 0.82), core * 0.45) * (1.0 + core * 0.6);
	ALPHA = across * (core * 0.42 + pow(f, 2.2) * 0.45 * run) * ends * col.a * (1.0 - k * k);
}
"""

const GUST := """
void fragment() {
	float t = k * 1.9 - UV.x - COLOR.r * 0.35;
	float a = smoothstep(0.0, 0.05, t) * (1.0 - smoothstep(0.22, 0.62, t));
	float side = abs(UV.y * 2.0 - 1.0);
	a *= smoothstep(1.0, 0.72, side) * smoothstep(0.0, 0.08, UV.x) * smoothstep(1.0, 0.85, UV.x);
	ALBEDO = mix(col.rgb, vec3(1.0), 0.35 + 0.65 * smoothstep(0.55, 0.0, side));
	ALPHA = a * col.a;
}
"""

const FRONT := """
void vertex() {
	float e = 1.0 - pow(1.0 - k, 2.2);
	VERTEX.xz *= 0.12 + 0.88 * e;
	VERTEX.y *= (0.35 + 0.65 * sin(min(e * 3.6, 1.571))) * (1.0 - 0.6 * k);
	VERTEX.xz *= 1.0 + 0.10 * VERTEX.y;                       // it leans forward like a breaking wave
}
void fragment() {
	float rim = smoothstep(0.70, 0.98, UV.y);
	float lines = smoothstep(0.45, 0.62, fract(UV.y * 4.0 - k * 2.0 + sin(UV.x * 17.0) * 0.35));
	float ends = smoothstep(0.0, 0.12, UV.x) * smoothstep(1.0, 0.88, UV.x);
	ALBEDO = mix(col.rgb, vec3(1.0), 0.3 + 0.7 * rim);
	ALPHA = (rim * 0.95 + lines * 0.45 + 0.12) * ends * (1.0 - smoothstep(0.45, 1.0, k)) * col.a;
}
"""

## A pillar of the sea. level: how much of it is still standing.
const SEA := """
uniform float level = 1.0;
uniform float t = 0.0;
varying float high;
void vertex() {
	high = UV.y;
	float a = atan(VERTEX.x, VERTEX.z);
	float swell = sin(a * 5.0 + t * 3.2 + VERTEX.y * 1.7) * 0.035 + sin(a * 3.0 - t * 2.1) * 0.03;
	float foot = pow(1.0 - VERTEX.y, 6.0) * 0.22;
	VERTEX.xz *= 1.0 + swell + foot;
	VERTEX.y *= max(level, 0.01);
	VERTEX.y += (sin(a * 6.0 + t * 5.0) * 0.03 + sin(a * 9.0 - t * 7.0) * 0.02) * smoothstep(0.8, 1.0, 1.0 - UV.y);
}
void fragment() {
	float up = 1.0 - high;
	float f = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float rise = fract(up * 2.2 - t * 0.8 + sin(UV.x * 37.7) * 0.07 + sin(UV.x * 100.5 + t) * 0.03);
	float line = smoothstep(0.90, 0.95, rise) * smoothstep(1.0, 0.97, rise);
	float deep = 0.5 + 0.5 * sin(UV.x * 75.4 + up * 9.0 - t * 2.6) * sin(UV.x * 44.0 - up * 6.0 + t * 3.4);
	float crest = smoothstep(0.93, 0.985, up);
	float foam = smoothstep(0.10, 0.0, up);
	float rim = pow(1.0 - f, 2.0);
	ALBEDO = mix(col.rgb * (0.45 + 0.45 * up + 0.35 * deep), vec3(0.93, 1.0, 1.0), clamp(crest + foam * 0.8 + line * 0.5 + rim * 0.55, 0.0, 1.0));
	ALPHA = clamp(0.40 + 0.16 * deep + rim * 0.42 + crest * 0.7 + foam * 0.5 + line * 0.3, 0.0, 0.92);
}
"""

## A wall of water across the way: UV.x along it, UV.y from its foot in front over the crest to its foot behind.
const WALL := """
uniform float level = 1.0;
uniform float t = 0.0;
uniform float lean = 0.0;      // how far the crest hangs over, for a wave that runs
uniform float gap_at = 0.0;    // where it parts, in metres from the middle
uniform float gap = 0.0;       // half as wide as the opening
uniform float half_long = 8.0;
uniform float rush = 1.0;
varying float up;
varying float edge;
varying float along;
void vertex() {
	float x = VERTEX.x;
	along = x;
	up = VERTEX.y;
	float open = 1.0 - smoothstep(gap - 0.7, gap + 0.5, abs(x - gap_at));
	open *= step(0.01, gap);
	edge = smoothstep(gap + 1.9, gap + 0.2, abs(x - gap_at)) * step(0.01, gap);
	float ends = smoothstep(half_long, half_long - 2.6, abs(x));
	float h = level * (1.0 + 0.10 * sin(x * 0.9 + t * 1.7) + 0.05 * sin(x * 2.3 - t * 2.9) + 0.12 * edge) * mix(1.0, 0.02, open) * mix(0.25, 1.0, ends);
	VERTEX.y *= max(h, 0.01);
	VERTEX.z *= mix(1.0, 0.5, open);
	VERTEX.z += lean * pow(up, 1.7) * h + (sin(x * 1.7 + t * 2.6 + up * 3.0) * 0.12) * up;
	VERTEX.x += (x - gap_at) * edge * 0.05 * up;
}
void fragment() {
	float f = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float run = fract(up * 1.6 - t * 0.9 * rush + sin(along * 1.3) * 0.16 + sin(along * 4.1 + t) * 0.05);
	float line = smoothstep(0.86, 0.95, run) * smoothstep(1.0, 0.96, run);
	float deep = 0.5 + 0.5 * sin(along * 3.1 + up * 5.0 - t * 2.6) * sin(along * 1.9 - up * 4.0 + t * 3.4);
	float torn = 0.012 * sin(along * 2.6 + t * 3.0) + 0.008 * sin(along * 7.0 - t * 5.0);
	float crest = smoothstep(0.955 + torn, 0.99 + torn, up) * 0.8;
	float foam = smoothstep(0.13 + torn, 0.02, up);
	float rim = pow(1.0 - f, 2.5);
	ALBEDO = mix(col.rgb * (0.55 + 0.55 * up + 0.35 * deep), vec3(0.92, 0.99, 1.0), clamp(crest + foam * 0.85 + line * 0.4 + edge * 0.10 + rim * 0.2, 0.0, 1.0));
	ALPHA = clamp(0.84 + 0.10 * deep + crest * 0.3 + foam * 0.3 + line * 0.2, 0.0, 0.95) * smoothstep(0.0, 0.03, level);
}
"""

const FROST := """
shader_type spatial;
render_mode cull_back, diffuse_lambert;
uniform vec4 col : source_color = vec4(0.62, 0.88, 1.0, 1.0);
uniform float t = 0.0;
uniform float stays = 2.6;
varying float tip;
void vertex() {
	float s = clamp((t - INSTANCE_CUSTOM.x) / 0.16, 0.0, 1.0);
	float grow = s * (1.0 + 0.35 * sin(s * 3.14159));
	grow *= 1.0 - smoothstep(stays, stays + 0.35, t - INSTANCE_CUSTOM.x * 0.5);
	tip = VERTEX.y;
	VERTEX *= vec3(mix(0.5, 1.0, s), 1.0, mix(0.5, 1.0, s)) * grow;
}
void fragment() {
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	ALBEDO = mix(col.rgb * 0.62, vec3(0.94, 1.0, 1.0), tip * 0.7 + rim * 0.4);
	EMISSION = col.rgb * (0.10 + 0.25 * rim);
	ROUGHNESS = 0.18;
	SPECULAR = 0.7;
}
"""

const STROKE := """
void fragment() {
	float side = abs(UV.y * 2.0 - 1.0);
	float core = smoothstep(0.34, 0.16, side);
	float flick = k < 0.18 || (k > 0.26 && k < 0.42) || k > 0.5 ? 1.0 : 0.25;
	ALBEDO = mix(col.rgb, vec3(1.0), core) * (1.0 + 1.4 * core);
	ALPHA = (core + pow(1.0 - side, 2.4) * 0.5) * flick * (1.0 - smoothstep(0.45, 1.0, k)) * col.a;
}
"""

const SIGN := """
uniform sampler2D pic : source_color, filter_linear_mipmap;
void vertex() {
	float s = 0.55 + 0.5 * (1.0 - pow(1.0 - min(k * 3.2, 1.0), 3.0)) + 0.12 * k;
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	VERTEX *= s;
}
void fragment() {
	float a = texture(pic, UV).a;
	vec2 p = UV * 2.0 - 1.0;
	float glow = smoothstep(1.0, 0.1, length(p)) * 0.22;
	ALBEDO = mix(col.rgb, vec3(1.0), a * 0.25) * 1.2;
	ALPHA = (a * (0.18 + 0.3 * smoothstep(0.95, 0.2, length(p))) + glow * 1.3) * smoothstep(0.0, 0.08, k) * (1.0 - smoothstep(0.5, 1.0, k)) * col.a;
}
"""


static func _mat(kind: String, col: Color, blend := "blend_mix") -> ShaderMaterial:
	if not _shaders.has(kind):
		var s := Shader.new()
		var body: String = {"beam": BEAM, "gust": GUST, "front": FRONT, "sea": SEA, "wall": WALL, "frost": FROST, "stroke": STROKE, "sign": SIGN, "shaft": SHAFT, "dawn": DAWN, "glow": GLOW}[kind]
		s.code = body if kind == "frost" else HEAD % blend + body
		_shaders[kind] = s
	var m := ShaderMaterial.new()
	m.shader = _shaders[kind]
	m.set_shader_parameter("col", col)
	return m


static func _put(on: Node, mesh: Mesh, mat: ShaderMaterial) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	on.add_child(n)
	return n


## It runs once through its life, and is gone.
static func _live(n: Node3D, m: ShaderMaterial, secs: float) -> void:
	var tw := n.create_tween()
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("k", v), 0.0, 1.0, secs)
	tw.tween_callback(n.queue_free)


# ------------------------------------------------------------------ the shapes
## A shaft of light from a to b: bright in the middle, soft at the rim, thinner as it dies.
static func beam(on: Node3D, a: Vector3, b: Vector3, wide: float, c: Color, secs: float) -> void:
	if a.distance_to(b) < 0.05:
		return
	var s := CylinderMesh.new()
	s.top_radius = wide * 0.5
	s.bottom_radius = wide * 0.34
	s.height = a.distance_to(b)
	s.radial_segments = 12
	s.rings = 1
	s.cap_top = false
	s.cap_bottom = false
	var m := _mat("beam", c, "blend_add")
	var n := _put(on, s, m)
	n.position = (a + b) * 0.5
	var up := (b - a).normalized()
	n.basis = Basis(Quaternion(Vector3.UP, up)) if absf(up.y) < 0.999 else Basis()
	_live(n, m, secs)


## The god's own sign over his head for a moment. Whoever plays knows whose power it was.
static func sign_of(h: Node3D, id: String, col: Color) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(1.15, 1.15)
	var m := _mat("sign", col, "blend_add")
	m.set_shader_parameter("pic", load("res://slice/ui/icons/gods/%s.svg" % id))
	var n := _put(h, q, m)
	var cam := h.get_viewport().get_camera_3d()
	var away := Vector3.ZERO
	if cam:
		away = ((h.global_position - cam.global_position) * Vector3(1, 0, 1)).normalized() * 0.4
	n.top_level = true
	n.global_position = h.global_position + Vector3(0, 3.15, 0) + away
	n.extra_cull_margin = 3.0
	_live(n, m, 0.85)


## Wind: a front that rolls out over all it can reach (arc in degrees), and streams curling behind it.
static func gust(lv: SliceLevel, at: Vector3, dir: Vector3, long: float, arc: float, col: Color, secs := 0.7) -> void:
	var turn := Basis(Vector3.UP, atan2(dir.x, dir.z))
	var m := _mat("front", col)
	var n := _put(lv, _front(arc), m)
	n.transform = Transform3D(turn.scaled(Vector3(long, 1.5, long)), at + Vector3(0, 0.05, 0))
	n.extra_cull_margin = long
	_live(n, m, secs)
	m = _mat("gust", col)
	n = _put(lv, _streams(), m)
	n.transform = Transform3D(turn * Basis.from_scale(Vector3(long * tan(deg_to_rad(arc * 0.5)) * 0.95, 2.1, long)), at + Vector3(0, 0.95, 0))
	n.extra_cull_margin = long
	_live(n, m, secs * 1.35)
	var b := SliceBits.of(lv)
	for i in 5: # leaves ride on it as far as it goes
		var d := dir.rotated(Vector3.UP, deg_to_rad(arc * 0.5) * (i - 2) * 0.42)
		b.throw("leaf", 7, at + d * 0.9 + Vector3(0, 0.5, 0), {"dir": d + Vector3.UP * 0.16, "spread": 12.0, "speed": [long * 1.1, long * 2.6], "round": 0.5, "high": 0.9, "fall": 1.5, "drag": 1.7, "life": [0.7, 1.5], "size": [0.12, 0.24], "spin": 1.8, "delay": 0.12,
			"floor": at.y + 0.03, "colours": [Color(0.42, 0.6, 0.18), Color(0.62, 0.66, 0.24), Color(0.8, 0.62, 0.2)]})
		b.throw("puff", 5, at + d * 1.2 + Vector3(0, 0.12, 0), {"dir": d + Vector3.UP * 0.08, "spread": 10.0, "speed": [long * 0.7, long * 2.0], "round": 0.4, "fall": -0.2, "drag": 2.6, "life": [0.4, 0.8], "size": [0.12, 0.34], "spin": 0.5, "delay": 0.1, "colours": SliceFx.earth_at(lv, at)})


## The same streams, straight up under his feet.
static func updraft(lv: SliceLevel, at: Vector3, high: float, col: Color) -> void:
	for i in 3:
		var m := _mat("gust", col)
		var n := _put(lv, _streams(), m)
		n.transform = Transform3D(Basis(Vector3.UP, TAU * i / 3.0) * Basis(Vector3.RIGHT, -PI / 2) * Basis.from_scale(Vector3(1.3, 1.6, high)), at)
		n.extra_cull_margin = high
		_live(n, m, 0.75)
	SliceBits.of(lv).throw("leaf", 22, at, {"dir": Vector3.UP, "spread": 14.0, "speed": [high * 1.2, high * 2.4], "round": 1.0, "fall": 3.0, "drag": 1.4, "life": [0.7, 1.5], "size": [0.12, 0.22], "spin": 1.8, "colours": [Color(0.42, 0.6, 0.18), Color(0.8, 0.62, 0.2)]})


static func _front(arc: float) -> ArrayMesh:
	var key := "front%d" % int(arc)
	if not _meshes.has(key):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		const N := 28
		for i in N:
			var p := []
			for q in [[i, 0.0], [i + 1, 0.0], [i + 1, 1.0], [i, 1.0]]:
				var u: float = float(q[0]) / N
				var a := deg_to_rad(arc) * (u - 0.5)
				p.append([Vector3(sin(a), q[1], cos(a)), Vector2(u, q[1])])
			for j in [0, 1, 2, 0, 2, 3]:
				st.set_uv(p[j][1])
				st.add_vertex(p[j][0])
		_meshes[key] = st.commit()
	return _meshes[key]


static func _streams() -> ArrayMesh:
	if not _meshes.has("streams"):
		var rng := RandomNumberGenerator.new()
		rng.seed = 4
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		const N := 26
		for i in 13:
			var side := lerpf(-0.8, 0.8, i / 12.0) + rng.randf_range(-0.06, 0.06)
			var y := rng.randf_range(-0.28, 0.42)
			var from := rng.randf_range(0.02, 0.2)
			var to := rng.randf_range(0.7, 1.0)
			var loop: bool = i % 3 == 1 # some turn over once, as wind is drawn in our paintings
			var seed_ := rng.randf()
			var was := []
			for j in N + 1:
				var u := float(j) / N
				var z := lerpf(from, to, u)
				var p := Vector3(side * (0.15 + 0.85 * z) + sin(u * 5.0 + i) * 0.03, y * (0.5 + 0.5 * u) + sin(u * 4.0 + i * 1.7) * 0.06, z)
				if loop:
					var a := smoothstep(0.42, 0.8, u) * TAU
					p += Vector3(0, 0.17 * (1.0 - cos(a)), 0.12 * -sin(a))
				var w := 0.030 * sin(PI * clampf(u * 0.96 + 0.02, 0, 1)) + 0.004
				var row := [p + Vector3(0, w, 0), p - Vector3(0, w, 0), u]
				if not was.is_empty():
					for q in [[was, 0], [was, 1], [row, 1], [was, 0], [row, 1], [row, 0]]:
						st.set_color(Color(seed_, 0, 0))
						st.set_uv(Vector2(q[0][2], q[1]))
						st.add_vertex(q[0][q[1]])
				was = row
		_meshes.streams = st.commit()
	return _meshes.streams


## The sea stands up out of the ground: a pillar of water. Returns it; `sea_level` lowers it.
static func sea(lv: SliceLevel, at: Vector3, r: float, high: float, col: Color) -> MeshInstance3D:
	if not _meshes.has("sea"):
		var c := CylinderMesh.new()
		c.top_radius = 1.0
		c.bottom_radius = 1.0
		c.height = 1.0
		c.radial_segments = 40
		c.rings = 9
		c.cap_top = false
		c.cap_bottom = false
		var a := ArrayMesh.new() # from the ground up, not from its middle
		var arr := c.get_mesh_arrays()
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		for i in v.size():
			v[i].y += 0.5
		arr[Mesh.ARRAY_VERTEX] = v
		a.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		_meshes.sea = a
	var m := _mat("sea", col)
	m.set_shader_parameter("level", 0.0)
	var n := _put(lv, _meshes.sea, m)
	n.position = at
	n.scale = Vector3(r, high, r)
	return n


static func sea_level(n: MeshInstance3D, k: float, t: float) -> void:
	var m := n.material_override as ShaderMaterial
	m.set_shader_parameter("level", k)
	m.set_shader_parameter("t", t)


## A wall of water, `long` metres from end to end and `high` metres tall, that
## stands across local Z. It is up by its "level", and opens at "gap_at".
static func water_wall(on: Node3D, long: float, high: float, deep: float, lean := 0.0) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := maxi(8, int(long / 0.35))
	const NV := 14
	for j in NV + 1:
		var v := float(j) / NV
		var a := v * PI
		var y := pow(sin(a), 0.62) # steep sides and a round crest
		for i in nx + 1:
			st.set_uv(Vector2(float(i) / nx, v))
			st.add_vertex(Vector3((float(i) / nx - 0.5) * long, y, cos(a) * deep * 0.5))
	for j in NV:
		for i in nx:
			var p := j * (nx + 1) + i
			for q in [p, p + 1, p + nx + 1, p + 1, p + nx + 2, p + nx + 1]:
				st.add_index(q)
	st.generate_normals()
	var m := _mat("wall", Color(0.04, 0.42, 0.55))
	m.set_shader_parameter("half_long", long * 0.5)
	m.set_shader_parameter("lean", lean)
	var n := _put(on, st.commit(), m)
	n.scale.y = high
	n.custom_aabb = AABB(Vector3(-long * 0.5, 0, -deep - 2.0), Vector3(long, 1.6, deep * 2.0 + 4.0))
	return n


## Spikes of ice out of the ground. spots: [[where, how high, seconds until it comes, which way it leans]]
static func frost(lv: SliceLevel, spots: Array, stays := 2.6) -> void:
	if spots.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _spike()
	mm.instance_count = spots.size()
	for i in spots.size():
		var s: Array = spots[i]
		var up: Vector3 = (Vector3.UP + (s[3] as Vector3)).normalized()
		var x := up.cross(Vector3.FORWARD).normalized()
		var b := Basis(x, up, x.cross(up)).rotated(up, randf() * TAU)
		mm.set_instance_transform(i, Transform3D(b.scaled_local(Vector3(s[1] * 0.27, s[1], s[1] * 0.27)), s[0]))
		mm.set_instance_custom_data(i, Color(s[2], 0, 0))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	var m := _mat("frost", Color(0.62, 0.88, 1.0))
	m.set_shader_parameter("stays", stays)
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lv.add_child(n)
	var tw := n.create_tween()
	tw.tween_method(func(v: float) -> void: m.set_shader_parameter("t", v), 0.0, stays + 1.0, stays + 1.0)
	tw.tween_callback(n.queue_free)


## Six-sided and broad at the foot, with a cut point: one metre high. The sides
## go round clockwise as seen from outside, else one looks into an empty shell.
static func _spike() -> ArrayMesh:
	if not _meshes.has("spike"):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_smooth_group(-1)
		var p := func(i: int, r: float, y: float) -> Vector3: return Vector3(cos(TAU * i / 6.0) * r, y, sin(TAU * i / 6.0) * r)
		var tip := Vector3(0.12, 1.0, 0.05)
		for i in 6:
			for v in [p.call(i, 1.05, -0.3), p.call(i + 1, 0.8, 0.62), p.call(i, 0.8, 0.62), p.call(i, 1.05, -0.3), p.call(i + 1, 1.05, -0.3), p.call(i + 1, 0.8, 0.62), p.call(i, 0.8, 0.62), p.call(i + 1, 0.8, 0.62), tip]:
				st.add_vertex(v)
		st.generate_normals()
		_meshes.spike = st.commit()
	return _meshes.spike


## Ice round somebody: a cluster that closes over him, not a box.
static func shell(on: Node3D, r: float, high: float) -> Node3D:
	var n := Node3D.new()
	on.add_child(n)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.66, 0.9, 1.0, 0.5)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.08
	m.rim_enabled = true
	m.rim = 1.0
	m.emission_enabled = true
	m.emission = Color(0.12, 0.3, 0.4)
	for i in 8:
		var s := MeshInstance3D.new()
		s.mesh = _spike()
		s.material_override = m
		s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(s)
		var a := TAU * i / 8.0 + randf() * 0.3
		var tall := high * (1.02 if i % 2 == 0 else 0.66) * randf_range(0.9, 1.05)
		var lean := Vector3(-cos(a), 0, -sin(a)) * 0.10
		s.position = Vector3(cos(a), 0, sin(a)) * r * (0.62 if i % 2 == 0 else 0.92)
		var up := (Vector3.UP + lean).normalized()
		var x := up.cross(Vector3.FORWARD).normalized()
		s.basis = Basis(x, up, x.cross(up)).scaled_local(Vector3(r * 0.52, tall, r * 0.52))
		s.scale *= 0.05
		var tw := s.create_tween()
		tw.tween_property(s, "scale", s.scale * 20.0, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.02 * i)
	return n


## Lightning from a to b: one jagged stroke with a white heart and thin side strokes.
static func stroke(lv: Node3D, a: Vector3, b: Vector3, wide: float, col: Color, secs := 0.4, twigs := 3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cam := lv.get_viewport().get_camera_3d()
	var eye := cam.global_position if cam else a + Vector3(0, 3, 10)
	var long := a.distance_to(b)
	var n := clampi(int(long / 1.5), 4, 14)
	var path: Array[Vector3] = [a]
	for i in range(1, n):
		path.append(a.lerp(b, float(i) / n) + Vector3(randf_range(-1, 1), randf_range(-0.4, 0.4), randf_range(-1, 1)) * long * 0.045)
	path.append(b)
	_ribbon(st, path, wide, eye)
	for i in twigs:
		var at := randi_range(1, n - 2)
		var p := path[at]
		var d := (b - a).normalized() + Vector3(randf_range(-1, 1), randf_range(-0.2, 0.2), randf_range(-1, 1))
		var twig: Array[Vector3] = [p]
		for j in 3:
			p += d.normalized() * long * 0.07 + Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * long * 0.02
			twig.append(p)
		_ribbon(st, twig, wide * 0.4, eye)
	var m := _mat("stroke", col, "blend_add")
	var node := _put(lv, st.commit(), m)
	_live(node, m, secs)


static func _ribbon(st: SurfaceTool, path: Array[Vector3], wide: float, eye: Vector3) -> void:
	var was := []
	for i in path.size():
		var along := (path[mini(i + 1, path.size() - 1)] - path[maxi(i - 1, 0)]).normalized()
		var side := along.cross(path[i] - eye).normalized() * wide * (1.0 if i < path.size() - 1 else 0.3)
		var row := [path[i] + side, path[i] - side]
		if i > 0:
			for q in [[was, 0], [was, 1], [row, 1], [was, 0], [row, 1], [row, 0]]:
				st.set_uv(Vector2(0, q[1]))
				st.add_vertex(q[0][q[1]])
		was = row


## Fire that runs along the ground in a line.
static func fire_line(lv: SliceLevel, from: Vector3, dir: Vector3, long: float, wide: float) -> void:
	var b := SliceBits.of(lv)
	var n := int(long / 1.1)
	for i in n:
		var p := from + dir * (1.2 + i * 1.1)
		p.y = lv.height_at(p.x, p.z)
		var late := 0.10 * i / n + 0.02
		b.throw("glow", 5, p + Vector3(0, 0.05, 0), {"dir": Vector3.UP + dir * 0.25, "spread": 16.0, "speed": [3.0, 7.5], "round": wide * 0.42, "fall": -1.0, "drag": 2.6, "life": [0.25, 0.6], "size": [0.10, 0.22], "long": 1.2, "delay": late, "colours": [Color(3.0, 1.5, 0.35), Color(2.6, 0.7, 0.1), Color(3.0, 2.2, 0.9)]})
		b.throw("puff", 2, p + Vector3(0, 0.2, 0), {"spread": 25.0, "speed": [0.8, 2.4], "round": wide * 0.4, "fall": -1.2, "drag": 1.6, "life": [0.5, 1.0], "size": [0.2, 0.42], "delay": late * 2.0, "colours": [Color(0.2, 0.16, 0.14), Color(0.42, 0.18, 0.08)]})
	beam(lv, from + Vector3(0, 0.55, 0), from + dir * long + Vector3(0, 0.55, 0), wide * 0.7, Color(1.0, 0.42, 0.1), 0.32)


const DAWN := """
void fragment() {
	// sunlight running out over the ground: UV.y along it, UV.x across the fan
	float x = UV.x * 2.0 - 1.0;
	float side = pow(max(0.0, 1.0 - x * x), 1.4);
	float rays = 0.62 + 0.38 * sin(x * 13.0 + 0.6) * sin(x * 5.0 - 0.4);
	float head = min(k * 4.0, 1.0);
	float along = smoothstep(0.0, 0.06, UV.y) * smoothstep(0.0, 0.14, head * 1.14 - UV.y) * mix(1.0, 0.4, UV.y);
	ALBEDO = col.rgb * 2.2;
	ALPHA = side * rays * along * (1.0 - smoothstep(0.55, 1.0, k)) * col.a;
}
"""

const SHAFT := """
void vertex() {
	vec3 r = normalize(vec3(INV_VIEW_MATRIX[0].x, 0.0, INV_VIEW_MATRIX[0].z));
	VERTEX = r * VERTEX.x + vec3(0.0, VERTEX.y, 0.0);
}
void fragment() {
	// broad light falling through air: brightest where it comes from, streaked, with no edge
	float x = UV.x * 2.0 - 1.0;
	float side = pow(max(0.0, 1.0 - x * x), 1.6);
	float rays = 0.72 + 0.28 * sin(x * 9.0 + TIME * 0.35) * sin(x * 21.0 - TIME * 0.5 + 1.3);
	float up = 1.0 - UV.y;
	float along = smoothstep(0.0, 0.10, up) * mix(0.55, 1.0, up) * smoothstep(1.0, 0.75, up);
	float t = smoothstep(0.0, 0.18, k) * (1.0 - smoothstep(0.7, 1.0, k));
	ALBEDO = mix(col.rgb, vec3(1.0), 0.25);
	ALPHA = side * rays * along * t * 0.62;
}
"""

const GLOW := """
void vertex() { VERTEX = INV_VIEW_MATRIX[0].xyz * VERTEX.x + INV_VIEW_MATRIX[1].xyz * VERTEX.y; }
void fragment() {
	float r = length(UV * 2.0 - 1.0);
	float t = smoothstep(0.0, 0.25, k) * (1.0 - smoothstep(0.7, 1.0, k));
	float body = exp(-r * r * 38.0) + exp(-r * r * 7.0) * 0.35;
	ALBEDO = mix(col.rgb, vec3(1.0), exp(-r * r * 60.0)) * 1.5;
	ALPHA = clamp(body, 0.0, 1.0) * smoothstep(1.0, 0.7, r) * t;
}
"""


## Light out of the sky on a place, broad and soft: it always turns its face to the camera.
static func daylight(on: Node3D, at: Vector3, wide: float, c: Color, secs: float) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(wide, 16.0)
	q.center_offset = Vector3(0, 7.9, 0)
	_facing(on, at, q, "shaft", Color(c, 1.0), secs)


## A small light with a warm heart, held in the hands.
static func glow(on: Node3D, at: Vector3, wide: float, c: Color, secs: float) -> void:
	var q := QuadMesh.new()
	q.size = Vector2(wide, wide)
	_facing(on, at, q, "glow", c, secs)


static func _facing(on: Node3D, at: Vector3, q: Mesh, kind: String, c: Color, secs: float) -> void:
	var m := _mat(kind, c, "blend_add")
	var n := _put(on, q, m)
	n.global_transform = Transform3D(Basis(), at)
	_live(n, m, secs)


## A fan of light laid over the land from `at` towards `dir`: where it goes, there it burns.
static func dawn(on: SliceLevel, at: Vector3, dir: Vector3, far: float, wide: float, c: Color, secs: float) -> void:
	const ROWS := 14
	const COLS := 6
	var t := SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	var across := dir.cross(Vector3.UP).normalized()
	for i in ROWS + 1:
		var v := float(i) / ROWS
		for j in COLS + 1:
			var u := float(j) / COLS
			var p := at + dir * far * v + across * (u - 0.5) * lerpf(0.9, wide, v)
			p.y = on.height_at(p.x, p.z) + 0.09
			t.set_uv(Vector2(u, v))
			t.add_vertex(p - at)
	for i in ROWS:
		for j in COLS:
			var q := i * (COLS + 1) + j
			for n in [q, q + 1, q + COLS + 1, q + 1, q + COLS + 2, q + COLS + 1]:
				t.add_index(n)
	var m := _mat("dawn", c, "blend_add")
	var f := _put(on, t.commit(), m)
	f.global_position = at
	_live(f, m, secs)
