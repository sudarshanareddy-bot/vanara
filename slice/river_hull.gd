class_name SliceRiverHull
extends Node3D
## The grandmother's boat: how it looks. y 0 is the water, +z the bow, +x the LEFT side. river_boat.gd moves it.

const LONG := 8.4 ## half its length
const WIDE := 2.75 ## half its width
const DECK := 1.05
const MAST := Vector3(0, DECK, 1.0)
const HIGH := 8.6 ## the top of the mast above the deck
const SAIL := Vector2(4.6, 3.7)
const FOOT := 3.1 ## the lower edge of the sail above the deck: one sees out under it

const CLOTH := """
shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;
uniform float full = 0.0;
uniform float flap = 1.0;
uniform float thin = 0.0;
uniform float whole = 0.0; // 1: a sail without patches, in broad bands of two colours
uniform vec3 dye = vec3(0.55, 0.16, 0.07);
float box(vec2 p, vec2 a, vec2 b) { return step(a.x, p.x) * step(p.x, b.x) * step(a.y, p.y) * step(p.y, b.y); }
float seam(vec2 p, vec2 a, vec2 b) {
	vec2 e = min(abs(p - a), abs(p - b));
	return box(p, a - 0.012, b + 0.012) * step(min(e.x, e.y), 0.012) * step(0.45, fract((p.x + p.y) * 22.0));
}
void vertex() {
	float s = sin(UV.x * 3.1416) * pow(sin(UV.y * 3.1416), 0.7);
	float f = sin(TIME * (2.2 + flap * 6.0) + UV.y * 8.0 + UV.x * 5.0) * (0.03 + 0.10 * flap) * (0.3 + UV.y);
	VERTEX.z += s * (0.10 + 1.25 * full) + f;
	NORMAL = normalize(vec3(-cos(UV.x * 3.1416) * full * 0.8, 0.25 * full, 1.0));
}
void fragment() {
	vec2 p = UV;
	float strip = smoothstep(0.02, 0.0, abs(fract(p.x * 5.0) - 0.5) - 0.47);
	vec3 c = mix(vec3(0.70, 0.60, 0.42), vec3(0.78, 0.69, 0.51), step(0.5, fract(p.x * 2.5)));
	c = mix(c, vec3(0.62, 0.20, 0.07), box(p, vec2(0.12, 0.16), vec2(0.34, 0.41)));
	c = mix(c, vec3(0.22, 0.34, 0.36), box(p, vec2(0.58, 0.52), vec2(0.86, 0.72)));
	c = mix(c, vec3(0.80, 0.52, 0.14), box(p, vec2(0.30, 0.66), vec2(0.47, 0.88)));
	c = mix(c, vec3(0.55, 0.44, 0.30), box(p, vec2(0.66, 0.10), vec2(0.80, 0.30)));
	float st = seam(p, vec2(0.12, 0.16), vec2(0.34, 0.41)) + seam(p, vec2(0.58, 0.52), vec2(0.86, 0.72)) + seam(p, vec2(0.30, 0.66), vec2(0.47, 0.88)) + seam(p, vec2(0.66, 0.10), vec2(0.80, 0.30));
	c = mix(c, vec3(0.93, 0.88, 0.74), clamp(st, 0.0, 1.0));
	c = mix(c, mix(vec3(0.76, 0.66, 0.47), dye, step(0.5, fract(p.x * 2.5 + 0.25))), whole);
	c *= 0.90 + 0.10 * sin(p.x * 260.0) * sin(p.y * 220.0);
	c *= 0.86 + 0.14 * strip;
	ALBEDO = c;
	BACKLIGHT = c * 0.6;
	ROUGHNESS = 0.95;
	SPECULAR = 0.1;
	ALPHA = 1.0 - thin;
}
"""

var sail: ShaderMaterial
var yard: Node3D ## turns with the wind
var rudder: Node3D
var oars: Array[Node3D] = [] ## pivots on the rail, four on each side; get_meta("side"): +1 left, -1 right


## Half the width of the hull at z (of the deck, not of its rail).
static func wide(z: float) -> float:
	return WIDE * pow(maxf(0.0, 1.0 - pow(absf(z / LONG), 3.4)), 0.62)


static func rail(z: float) -> float:
	var t := z / LONG
	return DECK + 0.55 + pow(absf(t), 3.2) * (1.5 if t > 0.0 else 1.1)


func _init() -> void:
	_shell()
	var wood := SliceCarved.wood(Color(0.50, 0.35, 0.21))
	var dark := SliceCarved.wood(Color(0.30, 0.19, 0.12))
	# stem and stern: posts that curl up
	for e in [1.0, -1.0]:
		var was := Vector3(0, -0.5, e * (LONG - 1.0))
		for i in range(1, 9):
			var k := i / 8.0
			var a := k * 1.9
			var p := Vector3(0, -0.5 + 3.6 * k + (0.35 if e > 0.0 else 0.0) * k, e * (LONG - 1.0 + 1.35 * sin(a)))
			_beam(was, p, lerpf(0.17, 0.10, k), dark)
			was = p
		SliceCarved.put(self, SliceCarved.turned([[0.0, -0.16], [0.13, -0.12], [0.17, 0.0], [0.13, 0.12], [0.06, 0.2], [0.09, 0.27], [0.0, 0.42]], 14), SliceCarved.bronze(), was + Vector3(0, 0.05, 0))
	for x in [1.0, -1.0]: # a boat has eyes, so that she finds her way
		var z := 6.3
		var n := Node3D.new()
		n.position = Vector3(x * (wide(z) * 0.985 + 0.03), DECK + 0.42, z)
		n.rotation.y = x * 0.92
		add_child(n)
		for q in [[0.30, 0.02, Color(0.93, 0.89, 0.78)], [0.17, 0.04, Color(0.10, 0.09, 0.08)], [0.06, 0.055, Color(0.95, 0.9, 0.8)]]:
			var m := StandardMaterial3D.new()
			m.albedo_color = q[2]
			m.roughness = 0.8
			SliceCarved.put(n, SliceCarved.rod(q[0], q[1], q[0], 24), m, Vector3(0, 0, q[1]), Vector3(PI / 2, 0, 0))
	# the deck, plank by plank
	var z0 := -LONG + 0.9
	var i := 0
	while z0 < LONG - 1.0:
		var luck := fposmod(sin(i * 12.9) * 43.7, 1.0)
		var w := minf(wide(z0), wide(z0 + 0.42)) - 0.06
		SliceCarved.put(self, SliceCarved.box(w * 2.0, 0.09, 0.40), SliceCarved.wood(Color(0.53, 0.39, 0.25).lightened(snappedf(luck * 0.14, 0.035))), Vector3(0, DECK - 0.045, z0 + 0.21))
		z0 += 0.42
		i += 1
	# benches for those who row
	for z in ROWS:
		for x in [1.0, -1.0]:
			SliceCarved.put(self, SliceCarved.box(0.95, 0.09, 0.40), wood, Vector3(x * 2.0, DECK + 0.44, z))
			SliceCarved.put(self, SliceCarved.box(0.09, 0.42, 0.34), dark, Vector3(x * 1.60, DECK + 0.21, z))
	# mast, yard, sail
	SliceCarved.put(self, SliceCarved.rod(0.17, HIGH + 0.6, 0.09, 14), wood, MAST + Vector3(0, HIGH * 0.5 - 0.3, 0))
	SliceCarved.put(self, SliceCarved.turned([[0.42, 0.0], [0.42, 0.10], [0.30, 0.16], [0.24, 0.42], [0.18, 0.5]], 16), dark, MAST)
	SliceCarved.put(self, SliceCarved.turned([[0.0, -0.1], [0.12, 0.0], [0.15, 0.12], [0.06, 0.26], [0.0, 0.48]], 12), SliceCarved.bronze(), MAST + Vector3(0, HIGH, 0))
	yard = Node3D.new()
	yard.position = MAST
	add_child(yard)
	var top := FOOT + SAIL.y
	SliceCarved.put(yard, SliceCarved.rod(0.075, SAIL.x + 0.7, 0.075, 10), wood, Vector3(0, top + 0.05, 0.24), Vector3(0, 0, PI / 2))
	SliceCarved.put(yard, SliceCarved.rod(0.055, SAIL.x + 0.4, 0.055, 10), wood, Vector3(0, FOOT, 0.24), Vector3(0, 0, PI / 2))
	sail = ShaderMaterial.new()
	sail.shader = SliceWind._shader(CLOTH)
	SliceCarved.put(yard, _sheet(), sail, Vector3(0, top, 0.27))
	for x in [1.0, -1.0]: # shrouds
		for z in [-1.0, 2.6]:
			var a := Vector3(x * (wide(z) - 0.02), rail(z), z)
			var b := MAST + Vector3(0, HIGH - 0.9, 0)
			_beam(a, b, 0.022, SliceCarved.wood(Color(0.62, 0.50, 0.32)))
	# a string of little flags from the mast to the stern
	var from := MAST + Vector3(0, HIGH - 0.3, -0.1)
	var to := Vector3(0, 3.35, -LONG - 0.15)
	var was2 := from
	for k in range(1, 15):
		var t := k / 14.0
		var p := from.lerp(to, t) - Vector3(0, sin(t * PI) * 0.9, 0)
		_beam(was2, p, 0.014, SliceCarved.wood(Color(0.62, 0.50, 0.32)))
		var m := StandardMaterial3D.new()
		m.albedo_color = [Color(0.80, 0.42, 0.10), Color(0.74, 0.16, 0.08), Color(0.86, 0.74, 0.44), Color(0.30, 0.42, 0.20)][k % 4]
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.roughness = 0.95
		var f := PrismMesh.new()
		f.size = Vector3(0.24, 0.30, 0.012)
		SliceCarved.put(self, f, m, (was2 + p) * 0.5 - Vector3(0, 0.17, 0), Vector3(PI, PI / 2, 0))
		was2 = p
	# the steering oar
	rudder = Node3D.new()
	rudder.position = Vector3(-1.15, 1.95, -7.35)
	add_child(rudder)
	SliceCarved.put(rudder, SliceCarved.rod(0.055, 5.2, 0.05, 10), wood, Vector3(0, -0.6, -0.95), Vector3(-1.02, 0, 0))
	SliceCarved.put(rudder, SliceCarved.box(0.06, 1.5, 0.55), dark, Vector3(0, -1.95, -3.1), Vector3(-1.02, 0, 0))
	for z in ROWS:
		for x in [1.0, -1.0]:
			var o := Node3D.new()
			var pz: float = z - 0.62
			o.position = Vector3(x * (wide(pz) + 0.02), rail(pz) + 0.06, pz)
			o.set_meta("side", x)
			add_child(o)
			SliceCarved.put(o, SliceCarved.rod(0.042, 4.6, 0.05, 9), wood, Vector3(x * 1.25, 0, 0), Vector3(0, 0, PI / 2))
			SliceCarved.put(o, SliceCarved.box(1.0, 0.05, 0.27), dark, Vector3(x * 3.5, 0, 0))
			SliceCarved.put(self, SliceCarved.rod(0.035, 0.34, 0.03, 8), dark, o.position + Vector3(0, 0.05, -0.09))
			oars.append(o)
	_load(wood, dark)


const ROWS := [-2.7, -1.2, 0.3, 2.3]


func _beam(a: Vector3, b: Vector3, r: float, m: Material) -> void:
	var v := b - a
	var y := v.normalized()
	var x := y.cross(Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.BACK).normalized()
	var n := SliceCarved.put(self, SliceCarved.rod(r, v.length() + r * 0.6, r, 9), m)
	n.transform = Transform3D(Basis(x, y, x.cross(y)), (a + b) * 0.5)


## Outside and inside of the hull, in strakes that overlap a little, and the rail on top.
func _shell() -> void:
	const N := 30
	const ROWS_ := [[0.30, -0.95], [0.62, -0.72], [0.80, -0.35], [0.80, -0.33], [0.93, 0.12], [0.93, 0.14], [1.0, 0.62], [1.0, 0.64], [1.03, 1.0]]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [1.0, -1.0]:
		for i in N:
			for j in ROWS_.size() - 1:
				var q := []
				for c in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
					q.append(_skin(side, lerpf(-LONG, LONG, float(c[0]) / N), ROWS_[c[1]]))
				for x in [0, 1, 2, 0, 2, 3]:
					st.add_vertex(q[x])
	st.generate_normals()
	var m := (SliceCarved.wood(Color(0.40, 0.25, 0.15)) as StandardMaterial3D).duplicate() as StandardMaterial3D
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	SliceCarved.put(self, st.commit(), m)
	var paint := StandardMaterial3D.new() # one painted strake, long faded
	paint.albedo_color = Color(0.36, 0.10, 0.05)
	paint.roughness = 0.9
	var light := SliceCarved.wood(Color(0.60, 0.44, 0.28))
	for side in [1.0, -1.0]:
		var was := Vector3.INF
		var was2 := Vector3.INF
		for i in N + 1:
			var z := lerpf(-LONG + 0.25, LONG - 0.25, float(i) / N)
			var p := Vector3(side * wide(z) * 1.03, rail(z), z)
			var p2 := _skin(side, z, [1.02, 0.80])
			if was != Vector3.INF:
				_beam(was, p, 0.085, light)
				_beam(was2, p2, 0.06, paint)
			was = p
			was2 = p2


## A place on the hull: row [share of the width, share of the height from the water to the rail].
static func _skin(side: float, z: float, row: Array) -> Vector3:
	var y: float = row[1] * rail(z) if row[1] > 0.0 else row[1] * (1.0 - 0.75 * pow(absf(z / LONG), 3.0))
	return Vector3(side * wide(z * (1.0 + 0.05 * (1.0 - row[0]))) * row[0], y, z)


static func _sheet() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 14
	for j in N + 1:
		for i in N + 1:
			var u := float(i) / N
			var v := float(j) / N
			st.set_uv(Vector2(u, v))
			st.set_normal(Vector3.BACK)
			st.add_vertex(Vector3((u - 0.5) * SAIL.x, -v * SAIL.y, 0))
	for j in N:
		for i in N:
			var k := j * (N + 1) + i
			for x in [k, k + 1, k + N + 1, k + 1, k + N + 2, k + N + 1]:
				st.add_index(x)
	return st.commit()


## What people take with them when they leave home for a long while.
func _load(wood: Material, dark: Material) -> void:
	var clay := StandardMaterial3D.new()
	clay.albedo_color = Color(0.55, 0.27, 0.15)
	clay.roughness = 0.9
	var mat_ := StandardMaterial3D.new()
	mat_.albedo_color = Color(0.72, 0.58, 0.34)
	mat_.roughness = 1.0
	var pot := SliceCarved.turned([[0.10, 0.0], [0.24, 0.14], [0.27, 0.28], [0.20, 0.44], [0.11, 0.50], [0.15, 0.57], [0.0, 0.57]], 18)
	var basket := SliceCarved.turned([[0.24, 0.0], [0.30, 0.18], [0.33, 0.36], [0.35, 0.37], [0.34, 0.42], [0.0, 0.40]], 16)
	for q in [[1.35, 5.4, 1.0], [0.85, 6.0, 0.8], [-1.05, 5.9, 0.9]]:
		SliceCarved.put(self, pot, clay, Vector3(q[0], DECK, q[1])).scale = Vector3.ONE * q[2]
	for q in [[-1.55, 5.2, 1.0], [1.75, 4.6, 0.85], [2.0, -4.0, 1.0], [-1.6, -5.9, 0.9]]:
		SliceCarved.put(self, basket, mat_, Vector3(q[0], DECK, q[1])).scale = Vector3.ONE * q[2]
	for q in [[-1.9, 4.45, 0.13], [-1.78, 4.72, 0.11]]: # rolled mats
		SliceCarved.put(self, SliceCarved.rod(q[2], 1.1, q[2], 12), mat_, Vector3(q[0] + 0.2, DECK + q[2], q[1]), Vector3(0, 0.3, PI / 2))
	SliceCarved.put(self, SliceCarved.box(0.8, 0.45, 0.55), wood, Vector3(0.15, DECK + 0.225, 6.55))
	SliceCarved.put(self, SliceCarved.box(0.84, 0.06, 0.59), dark, Vector3(0.15, DECK + 0.45, 6.55))
	# a lamp at the stern
	SliceCarved.put(self, SliceCarved.rod(0.035, 1.6, 0.03, 8), dark, Vector3(1.0, DECK + 0.8, -7.2))
	SliceCarved.put(self, SliceCarved.turned([[0.05, 0.0], [0.13, 0.05], [0.13, 0.26], [0.17, 0.30], [0.04, 0.42], [0.0, 0.5]], 8), SliceCarved.bronze(0.5), Vector3(1.0, DECK + 1.6, -7.2))
