class_name SliceGodFx
extends RefCounted
## What the gifts of the gods look like. Each has one plain shape that says what it
## does and how far it reaches: wind is a rolling front that carries leaves, the
## ocean a standing pillar of water, lightning a jagged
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


static func _mat(kind: String, col: Color, blend := "blend_mix") -> ShaderMaterial:
	var id := kind + blend # one kind may be laid on in two ways
	if not _shaders.has(id):
		var s := Shader.new()
		var body: String = {"beam": BEAM, "shaft": SHAFT, "dawn": DAWN, "glow": GLOW}[kind]
		s.code = HEAD % blend + body
		_shaders[id] = s
	var m := ShaderMaterial.new()
	m.shader = _shaders[id]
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


## Whose power it was one sees by its colour: nothing hangs in the air over him.
static func sign_of(h: Node3D, id: String, _col: Color) -> void:
	SliceWonder.call_on(h, id)


## Wind: a front that rolls out over all it can reach (arc in degrees), and streams curling behind it.
static func gust(lv: SliceLevel, at: Vector3, dir: Vector3, long: float, arc: float, _col: Color, _secs := 0.7) -> void:
	SliceWonder.gust(lv, at, dir, long, arc)


## The same streams, straight up under his feet.
static func updraft(lv: SliceLevel, at: Vector3, high: float, _col: Color) -> void:
	SliceWonder.lift(lv, at, high)


const WAVE := preload("res://slice/gifts/wave.gdshader")

## A wave rises on the far side of the place `at` (seen from `from`), and leans
## over it, r metres off. `sea_level` moves it.
static func sea(lv: SliceLevel, at: Vector3, r: float, from: Vector3) -> MeshInstance3D:
	if not _meshes.has("sea"):
		const NA := 72
		const NV := 22
		var uv := PackedVector2Array()
		var pos := PackedVector3Array()
		for j in NV:
			for i in NA:
				uv.append(Vector2(float(i) / (NA - 1), float(j) / (NV - 1)))
				pos.append(Vector3.ZERO)
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = pos
		arr[Mesh.ARRAY_NORMAL] = pos
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_INDEX] = SliceSea._weave(NA, NV)
		var a := ArrayMesh.new()
		a.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		_meshes.sea = a
		var foam := NoiseTexture2D.new()
		foam.noise = FastNoiseLite.new()
		foam.noise.frequency = 0.012
		foam.noise.fractal_octaves = 4
		foam.seamless = true
		_meshes.foam = foam
	var m := ShaderMaterial.new()
	m.shader = WAVE
	m.set_shader_parameter("foam", _meshes.foam)
	m.set_shader_parameter("r", r)
	var n := _put(lv, _meshes.sea, m)
	n.position = at
	n.rotation.y = atan2(from.x - at.x, from.z - at.z)
	n.custom_aabb = AABB(Vector3(-9, -1, -9), Vector3(18, 6, 18))
	return n


static func sea_level(n: MeshInstance3D, left: float, t: float) -> void:
	var m := n.material_override as ShaderMaterial
	m.set_shader_parameter("left", left)
	m.set_shader_parameter("t", t)


## Lightning from a to b (bolt.gd).
static func stroke(lv: Node3D, a: Vector3, b: Vector3, wide: float, col: Color, secs := 0.4, twigs := 3) -> void:
	SliceBolt.strike(lv, a, b, wide * 0.55, secs, twigs, SliceWonder.BOLT if col.b > col.r else col * 1.4)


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
