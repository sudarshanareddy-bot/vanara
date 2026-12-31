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
	var hidden := false ## it only counts how far the water has come: somebody else draws it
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
		visible = _shown > 0.0 and not hidden
		m.set_shader_parameter("full", _shown)
		m.set_shader_parameter("gone", _gone)
		_due -= dt
		if not hidden and steep > 0.5 and _due <= 0.0 and _shown * (long + 1.6) > long and _gone < 0.1 and is_inside_tree():
			_due = 0.12
			var b := SliceBits.of(get_parent())
			var at := global_position + _foot
			b.throw("puff", 3, at + Vector3(0, 0.1, 0) + _out * 0.4, {"dir": Vector3.UP + _out * 0.6, "spread": 55.0, "speed": [0.3, 1.1], "round": wide * 0.45, "high": 0.4, "fall": -0.15, "drag": 0.8, "life": [0.8, 1.6], "size": [0.25, 0.6], "colours": [Color(0.80, 0.87, 0.90, 0.5), Color(0.70, 0.79, 0.83, 0.5)]})
			b.throw("drop", 6, at + _out * 0.3, {"dir": Vector3.UP + _out * 0.5, "spread": 50.0, "speed": [1.2, 3.4], "round": wide * 0.4, "fall": 9.0, "life": [0.3, 0.6], "size": [0.02, 0.05], "colours": [Color(0.8, 0.91, 1.0)]})

	## How much of its way is water now.
	func whole() -> float:
		return clampf(_shown * (1.0 - _gone), 0.0, 1.0)

	## Has its head come to the end?
	func there() -> bool:
		return _shown * (long + 1.6) > long and _gone < 0.5


class Pool:
	extends MeshInstance3D
	var level := 0.0
	var low := 0.0
	var high := 0.5
	var damp: Decal

	func _process(dt: float) -> void:
		visible = level > 0.02
		damp.albedo_mix = move_toward(damp.albedo_mix, 0.62 if level > 0.3 else 0.0, dt * 0.3)
		damp.visible = damp.albedo_mix > 0.01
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


## Water that stands in a hollow of the land, from `low` to `high` above the sea, no more than r metres round `at`. Its sheet
## is cut out along the shore of the hollow itself, so no corner of it can lie on dry land or stand out of a slope.
## ends: [place, way out] of each brook that leaves it: there the sheet stops and the brook goes on.
static func pool(lv: SliceLevel, at: Vector3, r: float, low: float, high: float, ends := []) -> Pool:
	const G := 0.25
	var n := Pool.new()
	var far := int(ceil(r / G))
	var wet := {}
	var ask: Array[Vector2i] = [Vector2i.ZERO]
	var under := func(c: Vector2i) -> bool: return Vector2(c).length() * G <= r and lv.height_at(at.x + c.x * G, at.z + c.y * G) < high + 0.02
	var gone := func(c: Vector2i) -> bool: return ends.any(func(e): return (Vector2(at.x, at.z) + Vector2(c) * G - e[0]).dot(e[1]) > 0.1)
	while not ask.is_empty(): # it runs out from the middle as far as the ground lies lower
		var c: Vector2i = ask.pop_back()
		if wet.has(c) or absi(c.x) > far or absi(c.y) > far or not under.call(c) or gone.call(c):
			continue
		wet[c] = true
		ask.append_array([c + Vector2i.RIGHT, c + Vector2i.LEFT, c + Vector2i.UP, c + Vector2i.DOWN])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(-far - 1, far + 1):
		for i in range(-far - 1, far + 1):
			var c := Vector2i(i, j)
			if not (wet.has(c) or wet.has(c + Vector2i.RIGHT) or wet.has(c + Vector2i.DOWN) or wet.has(c + Vector2i.ONE)):
				continue
			for q: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.ONE, Vector2i.ZERO, Vector2i.ONE, Vector2i.DOWN]:
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(c + q) * G / r)
				st.add_vertex(Vector3((c + q).x, 0, (c + q).y) * G)
	n.mesh = st.commit()
	n.low = low
	n.high = high
	n.material_override = SliceWater.mat("pool.gdshader", "spring")
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("dressed", true)
	lv.add_child(n)
	n.global_position = Vector3(at.x, low, at.z)
	n.damp = Decal.new() # wet earth and dark stone round it
	n.damp.texture_albedo = load("res://slice/assets/env/water/wet.png")
	n.damp.modulate = Color(0.55, 0.50, 0.45)
	n.damp.size = Vector3(r * 3.0, 3.0, r * 3.0)
	n.damp.albedo_mix = 0.0
	n.damp.distance_fade_enabled = true
	n.damp.distance_fade_begin = 60.0
	lv.add_child(n.damp)
	n.damp.global_position = Vector3(at.x, high, at.z)
	return n


## Stones round a hollow, half sunk in the ground: great ones that he goes round or steps on, small ones between them.
## None lie where water comes or goes: `free` are the places [Vector2] it passes.
static func rim(lv: SliceLevel, at: Vector2, r: float, free: Array, luck: int, stone: Material) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = luck
	var lots := {}
	var a := rng.randf() * 0.4
	while a < TAU:
		var big := rng.randf() < 0.30
		var s := rng.randf_range(0.42, 0.70) if big else rng.randf_range(0.13, 0.30)
		var p := at + Vector2.from_angle(a) * (r * (1.0 + 0.10 * sin(a * 2.0 + at.x) + 0.06 * sin(a * 5.0)) + rng.randf_range(-0.05, 0.25) + s * 0.5)
		a += (s * 1.5 + rng.randf_range(0.05, 0.55)) / r
		if free.any(func(q: Vector2) -> bool: return Geometry2D.get_closest_point_to_segment(p, at, q).distance_to(p) < 1.25 + s * 0.5):
			continue
		var steep := 0.0
		for v: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
			steep = maxf(steep, absf(lv.height_at(p.x + v.x * s, p.y + v.y * s) - lv.height_at(p.x, p.y)))
		if steep > 0.5:
			continue
		var kind := rng.randi() % SliceBoulders.KINDS
		var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1.0, rng.randf_range(0.7, 0.95), 1.0) * s), Vector3(p.x, lv.height_at(p.x, p.y) - s * 0.18, p.y))
		if not lots.has(kind):
			lots[kind] = []
		lots[kind].append(xf)
		if big:
			if not _lumps.has(kind):
				_lumps[kind] = SliceWorld.measure_lump(SliceBoulders.models()[kind], Transform3D.IDENTITY)
			lv.world.add_lump(_lumps[kind], xf)
	for kind in lots:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = SliceBoulders.models()[kind]
		mm.instance_count = lots[kind].size()
		for i in mm.instance_count:
			mm.set_instance_transform(i, lots[kind][i])
		var n := MultiMeshInstance3D.new()
		n.multimesh = mm
		n.material_override = stone
		n.set_meta("dressed", true)
		lv.add_child(n)


static var _lumps := {}


## Somebody falls into it.
static func splash(lv: SliceLevel, at: Vector3, much: float) -> void:
	var b := SliceBits.of(lv)
	b.throw("drop", int(34 * much), at, {"dir": Vector3.UP, "spread": 48.0, "speed": [1.6 * sqrt(much), 4.2 * sqrt(much)], "round": 0.28, "fall": 9.0, "life": [0.4, 0.8], "size": [0.02, 0.055], "colours": [Color(0.82, 0.92, 1.0)]})
	b.throw("puff", int(6 * much), at, {"dir": Vector3.UP, "spread": 60.0, "speed": [0.4, 1.2], "round": 0.3, "fall": 1.0, "drag": 1.0, "life": [0.4, 0.8], "size": [0.2, 0.4], "colours": [Color(0.85, 0.92, 0.95, 0.5)]})
	ring(lv, at, 1.6 * sqrt(much))
	lv.audio.play_at("step", at, 2.0, 0.6)


## One ring that runs out over the water, r metres wide at its end.
static func ring(on: Node3D, at: Vector3, r: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var line := [[0.82, 0.0], [0.93, 1.0], [0.97, 0.35], [1.0, 0.0]]
	for i in 48:
		var a := Vector3(cos(TAU * i / 48.0), 0, sin(TAU * i / 48.0))
		var b := Vector3(cos(TAU * (i + 1) / 48.0), 0, sin(TAU * (i + 1) / 48.0))
		for k in line.size() - 1:
			for q in [[a, line[k]], [b, line[k]], [b, line[k + 1]], [a, line[k]], [b, line[k + 1]], [a, line[k + 1]]]:
				st.set_normal(Vector3.UP)
				st.set_color(Color(1, 1, 1, q[1][1]))
				st.add_vertex(q[0] * float(q[1][0]))
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.albedo_color = Color(0.88, 0.95, 0.97, 0.55)
	m.roughness = 0.1
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var n := MeshInstance3D.new()
	n.mesh = st.commit()
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("dressed", true)
	on.add_child(n)
	n.global_position = at
	n.scale = Vector3.ONE * 0.1
	var t := n.create_tween().set_parallel()
	t.tween_property(n, "scale", Vector3(r, 1.0, r), 0.9 + r * 0.35).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.tween_property(m, "albedo_color:a", 0.0, 0.9 + r * 0.35).set_ease(Tween.EASE_IN)
	t.chain().tween_callback(n.queue_free)
