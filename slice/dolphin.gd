class_name SliceDolphin
extends Node3D
## A dolphin caught in a net at the water's edge. It struggles and blows; once
## the net is cut (go) it swims for the open sea and leaps on its way.

const LONG := 2.3

const SKIN := """
shader_type spatial;
uniform float t = 0.0;
uniform float beat = 1.0;
uniform float bend = 0.10;
void vertex() {
	float back = clamp(0.5 - VERTEX.z / 2.3, 0.0, 1.0); // 0 at the snout, 1 at the flukes: a dolphin swims up and down
	VERTEX.y += sin(t * 6.0 * beat - back * 3.4) * bend * back * back * 2.4 - 0.16 * (back - 0.45) * (back - 0.45);
}
void fragment() {
	ALBEDO = COLOR.rgb;
	ROUGHNESS = 0.22;
	SPECULAR = 0.55;
}
"""

const NET := """
shader_type spatial;
render_mode cull_disabled, unshaded;
void fragment() {
	vec2 q = vec2(UV.x * 26.0 + UV.y * 13.0, UV.x * 26.0 - UV.y * 13.0);
	vec2 e = abs(fract(q) - 0.5);
	if (max(e.x, e.y) < 0.415) discard;
	ALBEDO = vec3(0.33, 0.25, 0.14) * 0.75;
}
"""

static var _body: ArrayMesh
static var _web: ArrayMesh
var lv: SliceLevel
var free := false
var _mat := ShaderMaterial.new()
var _net := MeshInstance3D.new()
var _flesh := MeshInstance3D.new()
var _t := randf() * 10.0
var _age := 0.0
var _way := Vector3.FORWARD
var _wait := 0.5


func _init(level: SliceLevel) -> void:
	lv = level
	_mat.shader = Shader.new()
	_mat.shader.code = SKIN
	_flesh.mesh = _shape()
	_flesh.material_override = _mat
	add_child(_flesh)
	_net.mesh = _web
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = NET
	_net.material_override = m
	add_child(_net)


## Rings from the snout (+z) to the flukes, dark above and pale beneath.
static func _shape() -> ArrayMesh:
	if _body:
		return _body
	const N := 12
	# z from the middle, how wide, how high, how high its middle lies
	var rings := [[1.16, 0.02, 0.02, -0.04], [1.10, 0.045, 0.035, -0.04], [0.92, 0.06, 0.05, -0.035], [0.86, 0.12, 0.12, 0.0], [0.74, 0.17, 0.18, 0.02], [0.5, 0.225, 0.235, 0.02], [0.2, 0.26, 0.27, 0.01], [-0.12, 0.245, 0.26, 0.0], [-0.45, 0.17, 0.20, 0.0], [-0.75, 0.09, 0.13, 0.0], [-0.98, 0.045, 0.075, 0.0], [-1.1, 0.02, 0.03, 0.0]]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dark := Color(0.075, 0.095, 0.125)
	var pale := Color(0.50, 0.50, 0.49)
	var at := func(r: Array, i: int) -> Vector3:
		var a := TAU * i / N
		return Vector3(sin(a) * r[1], cos(a) * r[2] + r[3], r[0])
	var put := func(p: Vector3) -> void:
		st.set_color(dark.lerp(pale, smoothstep(0.0, -0.13, p.y)))
		st.add_vertex(p)
	for j in rings.size() - 1:
		for i in N:
			var a: Vector3 = at.call(rings[j], i)
			var b: Vector3 = at.call(rings[j], i + 1)
			var c: Vector3 = at.call(rings[j + 1], i + 1)
			var d: Vector3 = at.call(rings[j + 1], i)
			for p in [a, b, c, a, c, d]:
				put.call(p)
	# fins: thin wedges, [root front, root back, tip, how thick, which way is thick]
	for f in [[Vector3(0, 0.22, 0.12), Vector3(0, 0.19, -0.26), Vector3(0, 0.50, -0.30), Vector3.RIGHT],
			[Vector3(0.18, -0.12, 0.52), Vector3(0.19, -0.13, 0.24), Vector3(0.52, -0.30, 0.10), Vector3.UP], [Vector3(-0.18, -0.12, 0.52), Vector3(-0.19, -0.13, 0.24), Vector3(-0.52, -0.30, 0.10), Vector3.UP],
			[Vector3(0, 0, -0.96), Vector3(0, 0, -1.14), Vector3(0.36, 0, -1.30), Vector3.UP], [Vector3(0, 0, -0.96), Vector3(0, 0, -1.14), Vector3(-0.36, 0, -1.30), Vector3.UP]]:
		var mid: Vector3 = ((f[0] as Vector3) + f[1]) * 0.5
		for s in [-1.0, 1.0]:
			var out: Vector3 = mid + (f[3] as Vector3) * 0.035 * s
			for tri in [[f[0], out, f[2]], [out, f[1], f[2]]]:
				var n: Vector3 = ((tri[2] as Vector3) - tri[0]).cross((tri[1] as Vector3) - tri[0])
				for p in (tri if n.dot((f[3] as Vector3) * s) > 0.0 else [tri[0], tri[2], tri[1]]):
					st.set_color(dark)
					st.add_vertex(p)
	st.generate_normals()
	_body = st.commit()
	st = SurfaceTool.new() # the eyes come with the flesh; the net lies loosely over it all
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const NZ := 14
	var spot := func(j: int, i: int) -> Vector3:
		var v := float(j) / NZ
		var a := TAU * i / N
		var r := 0.12 + 0.30 * sin(PI * clampf(v, 0.0, 1.0)) + 0.03 * sin(i * 2.6 + j * 1.9)
		return Vector3(sin(a) * r * 1.15, cos(a) * r + 0.02, 1.05 - 2.2 * v)
	for j in NZ:
		for i in N:
			for q in [[j, i], [j, i + 1], [j + 1, i + 1], [j, i], [j + 1, i + 1], [j + 1, i]]:
				st.set_uv(Vector2(float(q[1]) / N, float(q[0]) / NZ))
				st.add_vertex(spot.call(q[0], q[1]))
	_web = st.commit()
	return _body


func go() -> void:
	free = true
	_age = 0.0
	var tw := create_tween() # the net sinks away from it
	tw.tween_property(_net, "position:y", -1.6, 1.1)
	tw.parallel().tween_property(_net, "scale", Vector3(1.6, 0.3, 1.3), 0.9)
	tw.tween_callback(_net.hide)
	_splash(1.3)


func _splash(size: float) -> void:
	SliceFx.splash(lv, Vector3(position.x, SliceCountry.WATER + 0.05, position.z), size)


func _process(dt: float) -> void:
	if not visible or lv.hero == null or position.distance_to(lv.hero.position) > 60.0:
		return
	_t += dt
	_age += dt
	_mat.set_shader_parameter("t", _t)
	var sea := SliceCountry.WATER + (lv.sea.lift(position.x, position.z) if lv.sea else 0.0)
	if not free: # it lies on its side, and beats against the net now and then
		var fit := smoothstep(0.3, 0.9, sin(_t * 0.9)) # a fit of struggling, then rest
		_mat.set_shader_parameter("bend", 0.03 + 0.12 * fit)
		position.y = sea + 0.13 + 0.04 * sin(_t * 1.7)
		rotation.z = 0.30 + 0.25 * sin(_t * 5.0) * fit
		_wait -= dt
		if fit > 0.8 and _wait < 0.0:
			_wait = 0.55
			_splash(0.55)
		return
	_mat.set_shader_parameter("bend", 0.13)
	if lv.sea:
		_way = _way.slerp(lv.sea.out(position.x, position.z), clampf(dt * 2.0, 0.0, 1.0)).normalized() if _way.dot(lv.sea.out(position.x, position.z)) > -0.95 else lv.sea.out(position.x, position.z)
	var speed := minf(7.5, 1.5 + _age * 3.0)
	position += _way * speed * dt
	# two seconds under water, one in the air
	var round_ := fmod(maxf(_age - 1.0, 0.0), 2.6)
	var air := clampf(round_ / 1.05, 0.0, 1.0) if _age > 1.0 else 1.0
	var up := 4.0 * air * (1.0 - air) * 1.5
	var was := position.y
	position.y = lerpf(position.y, sea - 0.55 + (up + 0.35 if air < 1.0 else 0.0), clampf(dt * 9.0, 0.0, 1.0))
	if (was - sea) * (position.y - sea) < 0.0:
		_splash(1.1)
	rotation = Vector3(-clampf((position.y - was) / maxf(dt, 0.001) / speed, -0.9, 0.9), atan2(_way.x, _way.z), move_toward(rotation.z, 0.0, dt * 2.0))
	if _age > 11.0:
		queue_free()
