class_name SliceSea
extends MeshInstance3D
## Salt water: the sheet itself moves. Swells come in from the open sea, stand
## up near the land, break, and run up the sand and back. It opens for whoever
## has the Ocean's gift (part). For "sea" and "isle" realms; rivers and lakes
## keep the flat sheet of level.gd.

const STEP := 0.7 ## metres between two points of the sheet near him
const LONG := 10.0
const SECS := 5.2
const HALF := 2.7

var lv: SliceLevel
var t := 0.0
var half := HALF ## half as wide as it opens
var lane := {} ## {at, ahead, side, from, to, age, stay}
var shut_from_end := false
var _off := PackedFloat32Array()
var _mats: Array[ShaderMaterial] = []
var _banks: MeshInstance3D


func _init(level: SliceLevel) -> void:
	lv = level
	name = "Water"
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh = _sheet()
	var foam := NoiseTexture2D.new()
	foam.noise = FastNoiseLite.new()
	foam.noise.frequency = 0.012
	foam.noise.fractal_octaves = 4
	foam.seamless = true
	var ripple := NoiseTexture2D.new()
	ripple.noise = foam.noise
	ripple.seamless = true
	ripple.as_normal_map = true
	ripple.bump_strength = 6.0
	var m := _mat("sea.gdshader", foam)
	m.set_shader_parameter("ripple", ripple)
	material_override = m
	_banks = MeshInstance3D.new()
	_banks.mesh = _bank_mesh()
	_banks.top_level = true
	_banks.material_override = _mat("sea_wall.gdshader", foam)
	_banks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_banks.custom_aabb = AABB(Vector3(-2000, -50, -2000), Vector3(4000, 100, 4000))
	_banks.visible = false
	add_child(_banks)
	var w := lv.world
	var map := _map()
	for q in _mats:
		q.set_shader_parameter("land", map)
		q.set_shader_parameter("land_at", Vector2(w.x0, w.z0))
		q.set_shader_parameter("land_size", Vector2(w.wide, w.deep))
		q.set_shader_parameter("swell", float(lv.plan.d.get("swell", 1.0)))
		q.set_shader_parameter("walled", 1.0 if lv.plan.d.get("land", {}).has("road") and lv.plan.d.realm == "causeway" else 0.0)


func _mat(file: String, foam: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://slice/" + file)
	m.set_shader_parameter("foam", foam)
	m.set_shader_parameter("deep_col", SliceRealm.vec(lv.plan.realm.deep))
	m.set_shader_parameter("shallow_col", SliceRealm.vec(lv.plan.realm.shallow))
	_mats.append(m)
	return m


## Fine near him, coarse out to the horizon.
func _sheet() -> ArrayMesh:
	var at := PackedFloat32Array()
	var x := 0.0
	var gap := STEP
	while x < SliceCountry.REACH:
		at.append(x)
		if x > 45.0:
			gap *= 1.5
		x += gap
	at.append(SliceCountry.REACH)
	var line := PackedFloat32Array()
	for i in range(at.size() - 1, 0, -1):
		line.append(-at[i])
	line.append_array(at)
	var n := line.size()
	var pos := PackedVector3Array()
	var nor := PackedVector3Array()
	var tan := PackedFloat32Array()
	for j in n:
		for i in n:
			pos.append(Vector3(line[i], 0, line[j]))
			nor.append(Vector3.UP)
			tan.append_array([1.0, 0.0, 0.0, 1.0])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = nor
	arr[Mesh.ARRAY_TANGENT] = tan
	arr[Mesh.ARRAY_INDEX] = _weave(n, n)
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out


static func _weave(nx: int, ny: int, from := 0) -> PackedInt32Array:
	var idx := PackedInt32Array()
	for j in ny - 1:
		for i in nx - 1:
			var a := from + j * nx + i
			idx.append_array([a, a + 1, a + nx + 1, a, a + nx + 1, a + nx])
	return idx


func _bank_mesh() -> ArrayMesh:
	const NX := 72
	const NV := 17
	var pos := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var idx := PackedInt32Array()
	for side in [-1.0, 1.0]:
		idx.append_array(_weave(NX, NV, pos.size()))
		for j in NV:
			for i in NX:
				pos.append(Vector3.ZERO)
				uv.append(Vector2(float(i) / (NX - 1), float(j) / (NV - 1)))
				uv2.append(Vector2(side, 0))
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos
	arr[Mesh.ARRAY_NORMAL] = pos
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_INDEX] = idx
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out


## How high the ground is, and how far each place in the water is from land (less than 0: how far inland).
func _map() -> ImageTexture:
	var w := lv.world
	var nx := w.wide + 1
	var nz := w.deep + 1
	_off.resize(nx * nz)
	for k in nx * nz:
		_off[k] = 60.0 if w.heights[k] < SliceCountry.WATER else 0.0
	_sweep(_off, nx, nz)
	var inland := PackedFloat32Array() # and how far each place on land is from the water
	inland.resize(nx * nz)
	for k in nx * nz:
		inland[k] = 60.0 if _off[k] == 0.0 else 0.0
	_sweep(inland, nx, nz)
	var data := PackedFloat32Array()
	data.resize(nx * nz * 2)
	for k in nx * nz:
		data[k * 2] = w.heights[k]
		data[k * 2 + 1] = _off[k] - inland[k]
	return ImageTexture.create_from_image(Image.create_from_data(nx, nz, false, Image.FORMAT_RGF, data.to_byte_array()))


## Fills in how far it is from each place to the nearest one that holds 0.
static func _sweep(far: PackedFloat32Array, nx: int, nz: int) -> void:
	for back in [false, true]: # one sweep each way finds the nearest land
		for jj in nz:
			var j: int = nz - 1 - jj if back else jj
			var s: int = nx if back else -nx
			var near: bool = j + (1 if back else -1) in range(nz)
			for ii in nx:
				var i: int = nx - 1 - ii if back else ii
				var k := j * nx + i
				var d := far[k]
				if d == 0.0:
					continue
				if near:
					d = minf(d, far[k + s] + 1.0)
					if i > 0:
						d = minf(d, far[k + s - 1] + 1.414)
					if i < nx - 1:
						d = minf(d, far[k + s + 1] + 1.414)
				if back and i < nx - 1:
					d = minf(d, far[k + 1] + 1.0)
				elif not back and i > 0:
					d = minf(d, far[k - 1] + 1.0)
				far[k] = d


## Metres to dry land; 0 on it.
func off(x: float, z: float) -> float:
	var w := lv.world
	return _off[clampi(roundi(z) - w.z0, 0, w.deep) * (w.wide + 1) + clampi(roundi(x) - w.x0, 0, w.wide)]


## The way to the open water from here.
func out(x: float, z: float) -> Vector3:
	var v := Vector3(off(x + 3, z) - off(x - 3, z), 0, off(x, z + 3) - off(x, z - 3))
	return v.normalized() if v.length() > 0.1 else Vector3(x - lv.plan.middle.x, 0, z - lv.plan.middle.y).normalized()


## How far a wave lifts the water here just now (the same sums as in sea.gdshaderinc).
func lift(x: float, z: float) -> float:
	var o := off(x, z)
	var th := o / LONG + t / SECS + 0.55 * sin(x * 0.05 + 2.0 * sin(z * 0.031)) + 0.42 * sin(z * 0.067 + 1.3) + 0.12 * sin(x * 0.21 - z * 0.17)
	var n := floorf(th + 0.5)
	var f := th - floorf(th)
	var one := fposmod(sin(n * 12.9898) * 43758.5453, 1.0)
	var might := lerpf(0.62, 1.15, one) * (0.8 + 0.2 * sin(x * 0.11 + z * 0.13 + n * 2.4)) * lerpf(0.46, 0.13, smoothstep(7.0, 24.0, o))
	return (smoothstep(0.8, 1.0, f) if f > 0.8 else 1.0 - smoothstep(0.0, 0.5, f)) * might * float(lv.plan.d.get("swell", 1.0)) - 0.05


# ------------------------------------------------------------------ it opens
## It draws back to both sides of the line from `at` on, for so many metres and seconds.
## `wide`: half the width. It shuts from `at` on; with shut_from_end = true from its far end back to him.
func part(at: Vector3, ahead: Vector3, reach: float, stay: float, wide := HALF) -> void:
	half = wide
	shut_from_end = false
	lane = {"at": Vector2(at.x, at.z), "ahead": Vector2(ahead.x, ahead.z).normalized(), "from": 0.0, "to": reach, "age": 0.0, "stay": stay}


## Half as wide as the opening, m metres along it (as in sea.gdshaderinc).
func gap(m: float) -> float:
	if lane.is_empty():
		return 0.0
	var on := maxf(m, 0.0)
	return half * smoothstep(0.0, 0.5, lane.age - on / 26.0) * (1.0 - smoothstep(0.0, 0.9, lane.age - lane.stay - (lane.to - on if shut_from_end else on) / 9.0)) * smoothstep(-1.6, 0.0, m) * (1.0 - smoothstep(lane.to - 2.4, lane.to, m))


## Does he stand on the bed of the sea here, between the two banks?
func dry(x: float, z: float) -> bool:
	if lane.is_empty():
		return false
	var q: Vector2 = Vector2(x, z) - lane.at
	var a: Vector2 = lane.ahead
	return absf(q.dot(Vector2(a.y, -a.x))) < gap(q.dot(a)) - 0.1


func _process(dt: float) -> void:
	t += dt
	var c := lv.hero.position if lv.hero else Vector3(lv.plan.middle.x, 0, lv.plan.middle.y)
	position.x = snappedf(c.x, STEP)
	position.z = snappedf(c.z, STEP)
	var m := Vector4(0, 0, 99, 0)
	var where := Vector4.ZERO
	if not lane.is_empty():
		lane.age += dt
		if lane.age > lane.stay + lane.to / 9.0 + 1.0:
			lane = {}
		else:
			where = Vector4(lane.at.x, lane.at.y, lane.ahead.x, lane.ahead.y)
			m = Vector4(0.0, lane.to, lane.age, lane.stay)
	_banks.visible = not lane.is_empty()
	for q in _mats:
		q.set_shader_parameter("t", t)
		q.set_shader_parameter("lane", where)
		q.set_shader_parameter("lane_m", m)
		q.set_shader_parameter("lane_half", half)
		q.set_shader_parameter("lane_back", 1.0 if shut_from_end else 0.0)
	_mats[1].set_shader_parameter("water", SliceCountry.WATER)
