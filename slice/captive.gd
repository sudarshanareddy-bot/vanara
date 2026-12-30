class_name SliceCaptive
extends Node3D
## A timingila, one of the great fish of the old books, chained to the sea floor: puzzle piece "beast" (bay.gd).
## It heaves and beats its tail against the chains. Once free, and once the sea is back, it swims out and leaps.
## Its length is about 8 m at size 1. It looks along its own +z.

const BACK := Color(0.13, 0.22, 0.27)
const BELLY := Color(0.55, 0.54, 0.44)

var lv: SliceLevel
var size := 1.0
var free := false
var gone := false
var still := false ## only a shape in the level builder
var out := Vector3.LEFT ## which way the open sea lies
var _t := randf() * 9.0
var _age := 0.0
var _body := Node3D.new()
var _tail := Node3D.new()
var _wet := false


func _init(level: SliceLevel, big: float) -> void:
	lv = level
	size = big
	add_child(_body)
	_body.scale = Vector3.ONE * big
	_tail.position = Vector3(0, 0, -1.1)
	_body.add_child(_tail)
	SliceBeast._loft(_body, [[-1.3, 0.0, 1.02, 0.97, 0.72], [0.2, 0.06, 1.26, 1.16, 0.8], [1.6, 0.0, 1.32, 1.08, 0.82], [2.7, -0.1, 1.1, 0.76, 0.66], [3.4, -0.2, 0.74, 0.42, 0.42], [3.85, -0.28, 0.3, 0.14, 0.18], [3.95, -0.3, 0.03, 0.03, 0.03]], BACK, BELLY)
	SliceBeast._loft(_tail, [[-3.3, 0.12, 0.1, 0.2, 0.16], [-2.2, 0.06, 0.32, 0.4, 0.3], [-1.0, 0.0, 0.74, 0.7, 0.5], [0.1, 0.0, 1.03, 0.98, 0.73]], BACK, BELLY)
	for s in [-1.0, 1.0]:
		_fin(_tail, Vector3(0, 0.12, -2.85), Vector3(0, 0.12, -3.35), Vector3(s * 1.75, 0.3, -4.2), Vector3(s * 0.5, 0.16, -3.75)) # flukes
		_fin(_body, Vector3(s * 1.0, -0.3, 1.9), Vector3(s * 1.05, -0.35, 0.9), Vector3(s * 2.5, -0.62, 0.1), Vector3(s * 1.3, -0.4, 0.35))
		SliceBeast._tube(_body, [Vector3(s * 0.98, 0.18, 3.0), Vector3(s * 1.12, 0.0, 2.5), Vector3(s * 1.22, -0.26, 1.9)], [0.03, 0.06, 0.02], BACK.darkened(0.55)) # the line of its mouth
		SliceBeast._tube(_body, [Vector3(s * 0.72, 0.56, 2.75), Vector3(s * 1.0, 0.56, 2.3), Vector3(s * 1.12, 0.36, 1.85)], [0.05, 0.13, 0.05], BACK.lightened(0.05)) # brow
		var eye := MeshInstance3D.new()
		var ball := SphereMesh.new()
		ball.radius = 0.15
		ball.height = 0.3
		eye.mesh = ball
		var m := ShaderMaterial.new()
		m.shader = Shader.new()
		m.shader.code = SliceBeast.EYE.replace("0.24", "0.15")
		eye.material_override = m
		eye.position = Vector3(s * 1.0, 0.32, 2.35)
		eye.rotation.y = -0.35 if s > 0.0 else 0.35 + PI
		_body.add_child(eye)
	for i in 5: # a low comb along its back
		var z := 0.9 - i * 0.62
		_fin(_body, Vector3(0, 1.02, z + 0.34), Vector3(0, 1.0, z - 0.3), Vector3(0, 1.62 - i * 0.09, z - 0.42), Vector3(0, 1.1, z - 0.36))


static func _fin(on: Node3D, a: Vector3, b: Vector3, tip: Vector3, mid: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for p in [a, tip, mid, a, mid, b]:
		st.set_color(BACK.darkened(0.12) if p != tip else BACK.lightened(0.12))
		st.set_uv(Vector2(p.x + p.y, p.z) * 2.0)
		st.add_vertex(p)
	st.generate_normals()
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	m.material_override = SliceBeast._hide(Vector2.ONE, 0.0)
	on.add_child(m)


## The sea is back, and nothing holds it any more.
func go(way: Vector3) -> void:
	free = true
	out = way
	_age = 0.0


func _process(dt: float) -> void:
	if gone or still or not is_instance_valid(lv.hero) or lv.mode != "play" or not free and global_position.distance_to(lv.hero.position) > 90.0:
		return
	_t += dt
	if not free:
		var pull := pow(maxf(sin(_t * 0.55), 0.0), 6.0) # now and then it throws itself against the chains
		_body.position.y = 0.05 * sin(_t * 1.3) * size
		_body.rotation = Vector3(0.03 * sin(_t * 1.3), 0.05 * pull * sin(_t * 9.0), 0.04 * pull * sin(_t * 7.0))
		_tail.rotation.x = 0.10 * sin(_t * 1.3) + 0.35 * pull * sin(_t * 8.0)
		return
	_age += dt
	_tail.rotation.x = 0.42 * sin(_t * (5.0 if size < 1.5 else 3.4))
	var yaw := atan2(out.x, out.z)
	rotation.y = lerp_angle(rotation.y, yaw, 1.0 - exp(-1.6 * dt))
	var ahead := Vector3(sin(rotation.y), 0, cos(rotation.y))
	position += ahead * minf(_age * 3.0, 9.0) * dt
	var sea := SliceCountry.WATER
	var k := (_age - 3.6) / (1.7 + 0.3 * size) # the leap
	var y := sea - 0.5 * size
	if k > 0.0 and k < 1.0:
		y += sin(k * PI) * 3.6 * size
		_body.rotation.x = lerpf(-0.75, 0.85, k)
	elif k >= 1.0:
		y -= (k - 1.0) * 2.2 * size
	position.y = lerpf(position.y, y, 1.0 - exp(-(2.2 if k <= 0.0 else 14.0) * dt))
	if _wet != (k > 0.12 and k < 0.9): # where it breaks through the water, and where it falls back
		_wet = not _wet
		for i in 3:
			SliceFx.splash(lv, Vector3(position.x, sea + 0.05, position.z) + ahead * (i - 1) * 1.6 * size, 2.4 * size)
		lv.audio.play_at("slam", position, 2.0, 0.55)
		lv.kick(0.12 * size)
	if k > 2.6:
		gone = true
		hide()
