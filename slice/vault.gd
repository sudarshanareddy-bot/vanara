class_name SliceVault
extends MeshInstance3D
## The roof of a cave: rock overhead that comes down behind the walls on every
## side, with stones hanging from it. It is only for eyes that look up or level
## (scenes, talks). Its faces look down and in, so that from above or from
## outside there is nothing to see, and a hanging stone fades as soon as the
## camera stands higher than it does: the roof never comes between the player
## and Angada. It throws no shadow, and nothing can touch it.
## It has its own row of random numbers: the land's own stays as it was.

const STEP := 4.0
const TOP := 25.0 ## metres above the floor
const FREE := 7.0 ## it keeps at least this far above the ground
const PAST := SliceCountry.HILLS + 14.0 ## metres past the edge at which it ends, in the earth: no way leads there

const CODE := """
shader_type spatial;
render_mode cull_back;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/granite.gdshaderinc"
uniform sampler2D mask : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
varying vec3 wn;
varying float hangs;
void vertex() {
	wp = VERTEX;
	wn = NORMAL;
	hangs = COLOR.r;
	TANGENT = normalize(cross(vec3(0.0, 1.0, 0.001), NORMAL));
	BINORMAL = cross(NORMAL, TANGENT);
}
void fragment() {
	if (hangs > 0.01 && wp.y < CAMERA_POSITION_WORLD.y + 1.0) {
		discard;
	}
	vec3 n = normalize(wn);
	float moss;
	vec3 c = granite(wp * 0.6, n, mask, moss);
	c = mix(vec3(dot(c, vec3(0.33))), c, 0.4) * mix(1.0, 0.65, hangs);
	ALBEDO = c;
	NORMAL_MAP = granite_bumps(wp * 0.6, n);
	NORMAL_MAP_DEPTH = 1.0;
	ROUGHNESS = 0.8;
	// what little light there is comes back up from the floor, and is lost on the way
	EMISSION = c * vec3(0.10, 0.12, 0.17) * mix(1.0, 0.35, smoothstep(6.0, TOP, wp.y));
}
"""

var _lv: SliceLevel
var _rough := FastNoiseLite.new()


func build(lv: SliceLevel) -> void:
	_lv = lv
	_rough.seed = 25
	_rough.frequency = 0.045
	_rough.fractal_octaves = 4
	var rng := RandomNumberGenerator.new()
	rng.seed = 25
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_roof(st)
	_stones(st, rng)
	_shafts(st)
	st.generate_normals()
	mesh = st.commit()
	var sh := Shader.new()
	sh.code = CODE.replace("TOP", "%.1f" % TOP)
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("mask", lv.ground_mask)
	SliceBoulders.dress(mat)
	material_override = mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## How high the rock hangs over a point.
func roof_at(x: float, z: float) -> float:
	var e := _lv.world.rim(x, z)
	var n := _rough.get_noise_2d(x, z)
	var y := lerpf(TOP + n * 9.0, 10.0 + n * 8.0, smoothstep(-22.0, 10.0, e))
	y = maxf(y, _ground(x, z, e) + FREE)
	return lerpf(y, -4.0, smoothstep(SliceCountry.HILLS + 1.0, PAST - 4.0, e))


## Is the sky open over this point? ("open_sky": [[x, z, half x, half z], ...] in the level: a court under the open sky)
func _open(x: float, z: float, more: float) -> bool:
	for o: Array in _lv.plan.d.open_sky:
		if absf(x - float(o[0])) < float(o[2]) + more and absf(z - float(o[1])) < float(o[3]) + more:
			return true
	return false


## The sides of such an opening: rock that goes up from the roof's edge, seen from inside.
func _shafts(st: SurfaceTool) -> void:
	st.set_color(Color.BLACK)
	st.set_smooth_group(2)
	for o: Array in _lv.plan.d.open_sky:
		var x0 := snappedf(float(o[0]) - float(o[2]), STEP) - STEP
		var x1 := snappedf(float(o[0]) + float(o[2]), STEP) + STEP
		var z0 := snappedf(float(o[1]) - float(o[3]), STEP) - STEP
		var z1 := snappedf(float(o[1]) + float(o[3]), STEP) + STEP
		var ring := [Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1), Vector2(x0, z1)]
		for k in 4:
			var a: Vector2 = ring[k]
			var b: Vector2 = ring[(k + 1) % 4]
			var n := maxi(int(a.distance_to(b) / STEP), 1)
			for i in n:
				var p := a.lerp(b, float(i) / n)
				var q := a.lerp(b, float(i + 1) / n)
				var lo := roof_at(p.x, p.y) - 1.0
				var lo2 := roof_at(q.x, q.y) - 1.0
				var hi := TOP + 34.0 + 6.0 * _rough.get_noise_2d(p.x * 3.0, p.y * 3.0)
				var hi2 := TOP + 34.0 + 6.0 * _rough.get_noise_2d(q.x * 3.0, q.y * 3.0)
				var a3 := Vector3(p.x, lo, p.y)
				var b3 := Vector3(q.x, lo2, q.y)
				var c3 := Vector3(q.x, hi2, q.y)
				var d3 := Vector3(p.x, hi, p.y)
				for v in [a3, b3, c3, a3, c3, d3, a3, c3, b3, a3, d3, c3]: # seen from both sides
					st.add_vertex(v)


## The ground round about a point, evened out: else the roof would jump up
## behind the walls and leave holes with sharp corners.
func _ground(x: float, z: float, e: float) -> float:
	var y := 0.0
	for q in [[0, 0], [5, 0], [-5, 0], [0, 5], [0, -5], [4, 4], [4, -4], [-4, 4], [-4, -4]]:
		y += _lv.world.height(x + q[0], z + q[1]) if e < 2.0 else _lv.world.country.lie(x + q[0], z + q[1])
	return y / 9.0


func _roof(st: SurfaceTool) -> void:
	var from := _lv.plan.middle - _lv.plan.half - Vector2.ONE * PAST
	var n := Vector2i(((_lv.plan.half + Vector2.ONE * PAST) * 2.0 / STEP).ceil())
	var at := func(i: int, j: int) -> Vector3:
		var x := from.x + i * STEP
		var z := from.y + j * STEP
		return Vector3(x, roof_at(x, z), z)
	st.set_color(Color.BLACK)
	st.set_smooth_group(0)
	for j in n.y:
		for i in n.x:
			if _open(from.x + (i + 0.5) * STEP, from.y + (j + 0.5) * STEP, 0.0):
				continue
			var a: Vector3 = at.call(i, j)
			var b: Vector3 = at.call(i + 1, j)
			var c: Vector3 = at.call(i + 1, j + 1)
			var d: Vector3 = at.call(i, j + 1)
			for v in [a, c, b, a, d, c]: # seen from below
				st.add_vertex(v)


## Stones that hang down, in families: a long one with short ones round it.
func _stones(st: SurfaceTool, rng: RandomNumberGenerator) -> void:
	st.set_color(Color.RED)
	st.set_smooth_group(1)
	var half := _lv.plan.half
	for k in int(half.x * half.y / 28.0):
		var mid := _lv.plan.middle + Vector2(rng.randf_range(-half.x, half.x), rng.randf_range(-half.y, half.y))
		if _lv.world.rim(mid.x, mid.y) > 1.0 or _open(mid.x, mid.y, 5.0):
			continue
		var tall := rng.randf_range(3.0, 9.0)
		for m in rng.randi_range(2, 5):
			var p := mid + Vector2.from_angle(rng.randf() * TAU) * (0.0 if m == 0 else rng.randf_range(1.2, 3.4))
			_stone(st, rng, p, tall * (1.0 if m == 0 else rng.randf_range(0.2, 0.6)))


func _stone(st: SurfaceTool, rng: RandomNumberGenerator, p: Vector2, tall: float) -> void:
	const SIDES := 7
	var root := Vector3(p.x, roof_at(p.x, p.y) + 1.2, p.y)
	var thick := 0.35 + tall * 0.13
	var turn := rng.randf() * TAU
	var rings: Array[PackedVector3Array] = []
	for r in 5:
		var k := r / 4.0
		var ring := PackedVector3Array()
		var wide := thick * lerpf(1.0, 0.04, pow(k, 0.6)) * rng.randf_range(0.88, 1.12)
		for s in SIDES:
			var w := turn + TAU * s / SIDES
			ring.append(root + Vector3(cos(w) * wide, -(tall + 1.2) * k, sin(w) * wide))
		rings.append(ring)
	for r in 4:
		for s in SIDES:
			var a := rings[r][s]
			var b := rings[r][(s + 1) % SIDES]
			var c := rings[r + 1][(s + 1) % SIDES]
			var d := rings[r + 1][s]
			for v in [a, b, c, a, c, d]:
				st.add_vertex(v)
