extends SliceExtra
## One of the rocks the brothers throw has come down in a lane and hangs between two broken pillars. If only one gives way
## it settles into the other. Struck in the same moment, by Angada and the twin, both break, and it rolls off down the
## lane, over whoever stands there.
##   {"do": "wedged_rock", "id", "at", "yaw": where it rolls, "wide": of the lane, "rolls": metres, "r": its half}

const RING := 0.5

var yaw := 0.0
var gone := 0.0
var speed := 0.0
var _rock: Node3D
var _box: SliceWorld.Box
var _posts: Array[Node3D] = []
var _post_boxes: Array = []
var _hit := [-9.0, -9.0]
var _lean := [0.0, 0.0]
var _said := 0.0
var _broken := false


func first() -> Dictionary:
	return {"yaw": 0.0, "wide": 9.0, "rolls": 16.0, "r": 2.1, "ask": "There's no way past that rock."}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < float(d.wide) * 0.5 + 3.0


func shape(w: SliceWorld) -> void:
	preload("res://slice/extras/fallen_beam.gd").level_ground(w, d.at, float(d.wide) * 0.5 + 1.0)


func out(v: Vector3) -> Vector3:
	return position + v.rotated(Vector3.UP, yaw)


func post(i: int) -> Vector3:
	return out(Vector3((-1.0 if i == 0 else 1.0) * (float(d.r) + 0.55), 0, 0.5))


func begin() -> void:
	yaw = deg_to_rad(float(d.yaw))
	rotation.y = yaw
	var r: float = d.r
	_rock = Node3D.new()
	add_child(_rock)
	var s := SliceProps.make("stone")
	_rock.add_child(s)
	var box := AABB()
	for n in s.find_children("*", "MeshInstance3D", true, false):
		var b: AABB = s.global_transform.affine_inverse() * (n as MeshInstance3D).global_transform * (n as MeshInstance3D).get_aabb()
		box = b if box.size == Vector3.ZERO else box.merge(b)
	var big := r * 2.0 / maxf(box.get_longest_axis_size(), 0.1)
	s.scale = Vector3.ONE * big
	s.position = -box.get_center() * big
	_rock.position.y = r * 0.92
	var m := SliceMason.new()
	var x := r + 0.55
	for i in 2:
		var n := Node3D.new()
		add_child(n)
		n.position = Vector3((-1.0 if i == 0 else 1.0) * x, 0, 0.5)
		m.box("deep", Vector3(0, -0.4, 0), Vector3(1.2, 0.75, 1.2))
		m.pillar(Vector3(0, 0.3, 0), 2.6, 0.36, "pale")
		m.box("stone", Vector3(0.1, 2.85, 0), Vector3(0.6, 0.35, 0.6), 0.5, 0.6)
		m.put(n)
		_posts.append(n)
		var p := post(i)
		_post_boxes.append(lv.world.add_box(Vector2(p.x, p.z), Vector2(0.42, 0.42), yaw, position.y - 0.5, position.y + 2.9))
		var c := Vector3((-1.0 if i == 0 else 1.0) * (x + 0.6 + float(d.wide) * 0.5) * 0.5, 0, 0.9) # rubble between the pillar and the wall
		var wide := float(d.wide) * 0.5 - x - 0.6
		if wide > 0.3:
			m.box("stone", Vector3(c.x, -0.4, c.z), Vector3(wide, 2.0, 1.5), 0.22, 0.12)
			m.box("deep", Vector3(c.x + 0.2, -0.3, c.z - 0.5), Vector3(wide * 0.8, 1.2, 1.2), 0.3, 0.5)
			var g := out(c)
			lv.world.add_box(Vector2(g.x, g.z), Vector2(wide * 0.5, 0.8), yaw, position.y - 0.5, position.y + 1.6)
	m.put(self)
	_box = lv.world.add_box(Vector2(position.x, position.z), Vector2(r * 0.8, r * 0.75), yaw, position.y - 0.3, position.y + r * 1.8)


func _near(p: Vector3, i: int) -> bool:
	return Vector2(p.x - post(i).x, p.z - post(i).z).length() < 2.6 and absf(p.y - position.y) < 1.6


func struck(h: SliceHero, _c: Dictionary) -> void:
	if on or _broken:
		return
	var twin := lv.gifts.twin
	for i in 2:
		var mine := _near(h.position, i) and not (_near(h.position, 1 - i) and h.position.distance_to(post(1 - i)) < h.position.distance_to(post(i)))
		var his: bool = is_instance_valid(twin) and lv.gifts.grown("ashvins") >= 3 and _near(twin.position, i)
		if mine or his:
			_hit[i] = lv.elapsed
			_lean[i] = 1.0
			SliceFx.burst(lv, post(i) + Vector3(0, 1.2, 0), "chips", Vector3.UP, 0.8)
			lv.audio.play_at("hit2", post(i), 0.0, 0.7)
	if absf(_hit[0] - _hit[1]) < RING and _hit[0] > 0.0:
		_breaks()
	elif maxf(_hit[0], _hit[1]) == lv.elapsed and _said <= 0.0:
		_said = 7.0
		lv.hud.toast("The rock only settles against the other pillar. Both must break in the same moment")


func _breaks() -> void:
	_broken = true
	SliceWonder.same_moment(lv, post(0) + Vector3(0, 1.2, 0), post(1) + Vector3(0, 1.2, 0))
	lv.kick(0.5)
	for i in 2:
		SliceFx.burst(lv, post(i) + Vector3(0, 1.0, 0), "stones", Vector3.UP, 1.6)
		SliceFx.burst(lv, post(i) + Vector3(0, 0.6, 0), "dust", Vector3.UP, 1.6)
		_falls(i)
	lv.audio.play_at("slam", position, 3.0, 0.6)


## The upper part of a pillar is gone, its stump stays.
func _falls(i: int) -> void:
	for c in _posts[i].get_children():
		c.queue_free()
	var m := SliceMason.new()
	m.box("deep", Vector3(0, -0.4, 0), Vector3(1.2, 0.75, 1.2))
	m.box("pale", Vector3(0, 0.3, 0), Vector3(0.62, 0.42, 0.62), 0.25, 0.4)
	m.put(_posts[i])
	_post_boxes[i].y1 = position.y + 0.65
	lv.world.moved(_post_boxes[i])


func tick(dt: float) -> void:
	_said = maxf(_said - dt, 0.0)
	for i in 2:
		_lean[i] = move_toward(_lean[i], 0.0, dt * 1.6)
		if not _broken:
			_posts[i].rotation.z = 0.05 * _lean[i] * sin(lv.elapsed * 30.0)
	if not _broken:
		var h := lv.hero
		var twin := lv.gifts.twin
		if is_instance_valid(twin) and lv.gifts.get("_twin_goal") == Vector3.INF and (_near(twin.position, 0) or _near(twin.position, 1)):
			lv.gifts.set("_twin_foe", null) # whoever waits behind the rock does not draw him away
		if (_near(h.position, 0) or _near(h.position, 1)) and is_instance_valid(lv.gifts.twin) and (_near(lv.gifts.twin.position, 0) or _near(lv.gifts.twin.position, 1)):
			lv.tip = "[s_attack]  Strike together"
			lv.gifts.set("_twin_t", maxf(float(lv.gifts.get("_twin_t")), 6.0))
	if not _broken or on:
		return
	speed = minf(speed + dt * 7.0, 9.0)
	gone += speed * dt
	var dir := Vector3(sin(yaw), 0, cos(yaw))
	var at := position + dir * gone
	_rock.position = Vector3(0, lv.height_at(at.x, at.z) - position.y + float(d.r) * 0.92, gone)
	_rock.rotation.x = gone / float(d.r)
	_box.c = Vector2(at.x, at.z)
	lv.world.moved(_box)
	if fmod(gone, 1.2) < speed * dt:
		SliceFx.burst(lv, at + Vector3(0, 0.2, 0), "dust", Vector3.UP, 1.0)
		lv.kick(0.12)
	for g in lv.demons:
		if is_instance_valid(g) and not g.dead and Vector2(g.position.x - at.x, g.position.z - at.z).length() < float(d.r) + g.radius:
			g.take_hit(70.0, at, 3.0, "down", 60.0)
	if gone >= float(d.rolls):
		SliceFx.burst(lv, at + Vector3(0, 1.4, 0), "stones", Vector3.UP, 2.6)
		SliceFx.burst(lv, at + Vector3(0, 1.0, 0), "dust", Vector3.UP, 3.0)
		lv.audio.play_at("slam", at, 4.0, 0.45)
		lv.kick(0.7)
		_away()
		finish()


func _away() -> void:
	_rock.visible = false
	_box.y1 = _box.y0
	lv.world.moved(_box)


func leads(e: SliceEscort, _dt: float) -> bool:
	if on:
		return false
	e.who.play_clip("Idle", 0.3)
	if _said <= 0.0:
		_said = 14.0
		lv.hud.say(e.d.name, d.ask, 4.0, e.who)
	return true


func sign_at() -> Vector3:
	return position + Vector3(0, float(d.r) * 2.0 + 0.6, 0)


func recall(m: Dictionary) -> void:
	super(m)
	if on and not _broken:
		_broken = true
		for i in 2:
			_falls(i)
		_away()
