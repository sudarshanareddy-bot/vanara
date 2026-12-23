extends SliceTrap
## Oil poured across the way by a sorcerer. It burns, dies down and burns up
## again: go in the pause, jump it, or lead somebody into it. Break the jar it
## runs from and it is out for good.

var jar: Node3D
var end := Vector3.ZERO
var flames: SliceFlames
var lights: Array = []
var burning := false
var _tick := 0.0
var _c := 0.0


func first() -> Dictionary:
	return {"to": [0, 0], "on": 2.4, "off": 2.4, "warn": 0.6, "dmg": 9.0, "hurts": 13.0, "late": 0.0}


func title() -> String:
	return "fire line"


func build() -> void:
	end = lv.ground(d.to)
	_c = d.late
	var long := at.distance_to(end)
	var n := maxi(3, ceili(long / 0.38))
	var g := SliceGoods
	jar = Node3D.new()
	add_child(jar)
	var away := (at - end).normalized() * 0.55
	jar.global_position = ground(at.x + away.x, at.z + away.z) + Vector3(0, 0.12, 0)
	jar.look_at(jar.global_position + (end - at) * Vector3(1, 0, 1), Vector3.UP)
	jar.rotate_object_local(Vector3.RIGHT, -1.25)
	jar.scale = Vector3.ONE * 1.7
	SliceLooseModels._pot(jar, true)
	_pour(g.mat("oil", Color(0.045, 0.03, 0.02), 0.1, 0.25))
	var feet := []
	for i in n:
		var p := at.lerp(end, (i + 0.5) / n)
		p += (end - at).normalized().cross(Vector3.UP) * 0.16 * sin(i * 2.4)
		feet.append(ground(p.x, p.z) + Vector3(0, 0.05, 0))
		if i % 5 == 2:
			var l := SliceFlames.light(1.0)
			add_child(l)
			l.global_position = feet[i] + Vector3(0, 0.7, 0)
			lights.append(l)
	flames = SliceFlames.over(feet, 0.85)
	add_child(flames)
	_burn(false)


## The oil on the ground: one long uneven spill.
func _pour(m: Material) -> void:
	var way := ((end - at) * Vector3(1, 0, 1)).normalized()
	var side := way.cross(Vector3.UP)
	var long := at.distance_to(end)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var n := ceili(long / 0.22)
	for i in n + 1:
		var k := float(i) / n
		var x := k * long
		var ends := sqrt(clampf(minf(k, 1.0 - k) * long / 0.5, 0.0, 1.0))
		for s in [-1.0, 1.0]:
			var w: float = (0.36 + 0.1 * sin(x * 2.3 + s) + 0.07 * sin(x * 5.1 + s * 2.0)) * ends
			var p: Vector3 = at + way * x + side * w * s
			st.set_normal(Vector3.UP)
			st.add_vertex(to_local(ground(p.x, p.z)) + Vector3(0, 0.035, 0))
	var o := MeshInstance3D.new()
	o.mesh = st.commit()
	m = m.duplicate()
	var oil := m as StandardMaterial3D
	oil.cull_mode = BaseMaterial3D.CULL_DISABLED
	oil.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED # lit, it mirrors the blue sky and reads as water
	oil.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	oil.albedo_color = Color(0.05, 0.032, 0.02, 0.86)
	o.material_override = m
	add_child(o)


func _burn(on: bool) -> void:
	burning = on
	for l in lights:
		l.visible = on


func reset() -> void:
	jar.visible = true
	_c = d.late


func tick(dt: float) -> void:
	var now := move_toward(flames.heat, 1.0 if burning else 0.0, dt * 5.0)
	if now != flames.heat:
		flames.heat = now
	if state != "set":
		return
	_c = fposmod(_c + dt, float(d.on) + float(d.off))
	var on: bool = _c < d.on
	if on != burning:
		_burn(on)
		if on and lv.hero.position.distance_to(at) < 18.0:
			lv.audio.play_at("swing2", (at + end) * 0.5, -3.0, 0.5)
	if not on and _c > d.on + d.off - d.warn:
		# sparks run along it before it takes
		var k: float = 1.0 - (d.on + d.off - _c) / d.warn
		if randf() < dt * 40.0:
			SliceFx.burst(lv, at.lerp(end, k) + Vector3(0, 0.15, 0), "sparks", Vector3.UP, 0.3)
	_tick -= dt
	if not on or _tick > 0.0:
		return
	var h := lv.hero
	var touch := func(p: Vector3) -> Vector3:
		var c := Geometry3D.get_closest_point_to_segment(p, at, end)
		return c if Vector2(p.x - c.x, p.z - c.z).length() < 0.55 and p.y - c.y < 0.75 and p.y - c.y > -0.8 else Vector3.INF
	var c: Vector3 = touch.call(h.position)
	if c != Vector3.INF and h.caught == null and h.take_hit(d.dmg, c):
		_tick = 0.45
	for o in lv.demons:
		if is_instance_valid(o) and not o.dead and o.kind != "spy" and o.group != "boss" and o.state != "dormant":
			c = touch.call(o.position)
			if c != Vector3.INF and lv.elapsed > float(o.get_meta("burnt", 0.0)):
				o.set_meta("burnt", lv.elapsed + 0.5)
				o.take_hit(d.hurts, c, 0.5)
				SliceFx.burst(lv, o.position + Vector3(0, 0.8, 0), "embers", Vector3.UP, 0.8)


func hit(p: Vector3, r: float, _what: String) -> bool:
	if state == "set" and p.distance_to(jar.global_position + Vector3(0, 0.3, 0)) < 0.7 + r:
		disarmed()
		SliceFx.burst(lv, jar.global_position, "shards", Vector3.UP, 1.4)
		lv.audio.play_at("hit2", at, 0.0, 1.8)
		lv.loose.burn(jar.global_position, 1.3, 2.5)
		lv.noise(at, [13.0, 0.7])
		lv.progress.want()
		return true
	return false


func hand() -> Vector3:
	return jar.global_position


func say() -> String:
	return "Stop the oil" if state == "set" else ""


func disarmed() -> void:
	go("safe")
	_burn(false)
	jar.visible = false
