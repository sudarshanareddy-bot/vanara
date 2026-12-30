class_name SliceWaterWork
extends RefCounted
## Water of chapter 5 as it is seen: it falls down a face of rock, runs in a bed, stands in a bowl. Only looks.
## The shaders are SliceWater's (slice/water.gd); here the water clings to a face, comes, and runs dry from above.
## Each returns a node with the values it answers to: fall and stream `run` (0 dry, 1 whole), bowl `level` (0 to 1).

class Flow:
	extends MeshInstance3D
	var run := 0.0
	var way := PackedVector3Array() ## its middle line
	var wide := 2.0
	var steep := 1.0
	var _shown := 0.0
	var _gone := 0.0
	var _due := 0.0
	var _foot := Vector3.ZERO
	var _out := Vector3.ZERO
	var long := 1.0
	var by_hand := false ## somebody else says how far it has come: set_head()

	func set_head(s: float) -> void:
		visible = s > 0.0
		(material_override as ShaderMaterial).set_shader_parameter("full", maxf(s, 0.0) / (long + 1.6))
		_shown = maxf(s, 0.0) / (long + 1.6)

	func _process(dt: float) -> void:
		if by_hand:
			return
		var m: ShaderMaterial = material_override
		if run > 0.02:
			if _gone > 0.0 and _shown < 0.02 or _gone >= 1.0:
				_gone = 0.0
				_shown = 0.0
			_shown = move_toward(_shown, run, dt * (9.0 if steep > 0.5 else 6.0) / maxf(long, 1.0))
			_gone = 0.0 if _gone < 0.05 else move_toward(_gone, 0.0, dt)
		elif _shown > 0.0:
			_gone = move_toward(_gone, 1.0, dt * (8.0 if steep > 0.5 else 5.0) / maxf(long, 1.0))
			if _gone >= 1.0:
				_shown = 0.0
		visible = _shown > 0.0
		m.set_shader_parameter("full", _shown)
		m.set_shader_parameter("gone", _gone)
		_due -= dt
		if steep > 0.5 and _due <= 0.0 and _shown * (long + 1.6) > long and _gone < 0.1 and is_inside_tree():
			_due = 0.12
			var b := SliceBits.of(get_parent())
			var at := global_position + _foot
			b.throw("puff", 3, at + Vector3(0, 0.1, 0) + _out * 0.4, {"dir": Vector3.UP + _out * 0.6, "spread": 55.0, "speed": [0.3, 1.1], "round": wide * 0.45, "high": 0.4, "fall": -0.15, "drag": 0.8, "life": [0.8, 1.6], "size": [0.25, 0.6], "colours": [Color(0.80, 0.87, 0.90, 0.5), Color(0.70, 0.79, 0.83, 0.5)]})
			b.throw("drop", 6, at + _out * 0.3, {"dir": Vector3.UP + _out * 0.5, "spread": 50.0, "speed": [1.2, 3.4], "round": wide * 0.4, "fall": 9.0, "life": [0.3, 0.6], "size": [0.02, 0.05], "colours": [Color(0.8, 0.91, 1.0)]})

	## Has its head come to the end?
	func there() -> bool:
		return _shown * (long + 1.6) > long and _gone < 0.5


class Pool:
	extends MeshInstance3D
	var level := 0.0
	var low := 0.0
	var high := 0.5

	func _process(_dt: float) -> void:
		visible = level > 0.02
		position.y = lerpf(low, high, smoothstep(0.0, 1.0, level))


## `pts`: its middle line in the world, from the lip down. `side`: across it.
static func flow(on: Node3D, pts: PackedVector3Array, side: Vector3, wide: float, falls: bool) -> Flow:
	var n := Flow.new()
	n.way = pts
	n.wide = wide
	n.steep = 1.0 if falls else 0.0
	var st := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var col := PackedColorArray()
	var nor := PackedVector3Array()
	var ix := PackedInt32Array()
	const C := 8
	var ran := 0.0
	var out := side.cross(Vector3.UP).normalized()
	if out.dot(pts[-1] - pts[0]) < 0.0:
		out = -out
	for i in pts.size():
		if i > 0:
			ran += pts[i].distance_to(pts[i - 1])
		var on_ := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var across := side
		if not falls:
			var w := pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]
			across = Vector3(w.x, 0, w.z).normalized().cross(Vector3.UP)
		var broad := wide * (lerpf(0.72, 1.25, smoothstep(0.0, 6.0, ran)) if falls else 1.0 + 0.12 * sin(ran * 0.8))
		for j in C + 1:
			var x := float(j) / C
			var belly := (1.0 - pow(absf(x * 2.0 - 1.0), 2.0)) * 0.22 if falls else -0.03 * absf(x * 2.0 - 1.0)
			st.append(pts[i] - pts[0] + across * (x - 0.5) * broad + (out * belly if falls else Vector3.UP * belly))
			uv.append(Vector2(x, ran))
			nor.append((out * (0.75 if falls else 0.0) + Vector3.UP * (0.6 if falls else 1.0) + across * (x - 0.5) * (0.9 if falls else 0.1)).normalized())
			uv2.append(Vector2(broad, clampf((-on_.y - 0.12) / 0.62, 0.0, 1.0)))
			col.append(Color(on_.x * 0.5 + 0.5, on_.y * 0.5 + 0.5, on_.z * 0.5 + 0.5))
			if i < pts.size() - 1 and j < C:
				var k := i * (C + 1) + j
				ix.append_array([k, k + 1, k + C + 1, k + 1, k + C + 2, k + C + 1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = st
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_NORMAL] = nor
	arr[Mesh.ARRAY_COLOR] = col
	arr[Mesh.ARRAY_INDEX] = ix
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	n.mesh = mesh if falls else SliceWater.stream(PackedVector3Array(Array(pts).map(func(p: Vector3) -> Vector3: return p - pts[0])), wide, 0.02, 10)
	n.long = maxf(ran, 0.5)
	n._foot = pts[-1] - pts[0]
	n._out = out
	n.material_override = SliceWater.mat("stream.gdshader", "spring")
	n.material_override.set_shader_parameter("long", n.long)
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("dressed", true)
	n.visible = false
	on.add_child(n)
	n.global_position = pts[0]
	return n


## Water that stands in a hollow: from `low` to `high` above the sea, r metres round.
static func pool(on: Node3D, at: Vector3, r: float, low: float, high: float) -> Pool:
	var n := Pool.new()
	var st := PackedVector3Array([Vector3.ZERO])
	var uv := PackedVector2Array([Vector2.ZERO])
	var ix := PackedInt32Array()
	for ring in 4:
		for i in 24:
			var a := TAU * i / 24.0
			st.append(Vector3(cos(a), 0, sin(a)) * r * (ring + 1) / 4.0)
			uv.append(Vector2(cos(a), sin(a)) * (ring + 1) / 4.0)
			var k := 1 + ring * 24 + i
			var l := 1 + ring * 24 + (i + 1) % 24
			if ring == 0:
				ix.append_array([0, k, l])
			else:
				ix.append_array([k - 24, k, l, k - 24, l, l - 24])
	n.mesh = SliceAim._mesh(st, uv, ix)
	n.low = low
	n.high = high
	n.material_override = SliceWater.mat("pool.gdshader", "spring")
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("dressed", true)
	on.add_child(n)
	n.global_position = Vector3(at.x, low, at.z)
	return n
