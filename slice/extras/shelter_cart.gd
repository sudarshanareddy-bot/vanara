extends "res://slice/extras/twin_cart.gd"
## The temple cart of the festival, with a stone roof on four pillars. Two must push it. One who is led rides on it, under
## the roof, through a street on which the brothers' rocks come down. The pushers stand under its eave.
##   {"do": "shelter_cart", "id", "at", "to", "until": fact with which the rocks stop, "every": seconds between them}

const FLOOR := 1.25

var rocks: Array = [] ## those that fall on the roof
var aboard := false
var _next_rock := 1.0
var _said := 0.0
var _shake := 0.0
var _roof: Node3D


func first() -> Dictionary:
	return {"high": FLOOR, "to": [0, 0], "until": [], "every": 1.1, "ask": "The rocks are falling everywhere! I won't take him out there.", "wide": 6.0}


func begin() -> void:
	super()
	var m := SliceMason.new()
	for x in [-1.0, 1.0]:
		for z in [-1.0, 1.0]:
			m.pillar(Vector3(x * 1.22, FLOOR, z * 1.02), 2.15, 0.15, "pale")
	m.eave(Vector3(0, FLOOR + 2.15, 0), 3.1, 4.2)
	m.tower(Vector3(0, FLOOR + 2.55, 0), 2.5, 2.3, 2)
	for z in [-1.0, 1.0]: # low rails left and right, so that nobody falls off
		m.box("bronze", Vector3(z * 1.3, FLOOR + 0.42, 0), Vector3(0.07, 0.07, 1.9))
	_roof = Node3D.new()
	_body.add_child(_roof)
	m.put(_roof)


## Is this beneath the roof?
func under_roof(p: Vector3) -> bool:
	var q := (p - position).rotated(Vector3.UP, -rotation.y)
	return absf(q.x) < 1.9 and q.z > gone - 2.6 and q.z < gone + 2.2


func leads(e: SliceEscort, dt: float) -> bool:
	var v := e.who
	var to := position + way * gone + Vector3(0, FLOOR, 0)
	if on: # she gets down in front
		if aboard:
			aboard = false
			v.position = position + way * (long + 2.4)
			v.position.y = lv.height_at(v.position.x, v.position.z)
		return false
	if not aboard:
		var foot := position - way * 2.6 + way.cross(Vector3.UP) * 1.7
		var gap := (foot - v.position) * Vector3(1, 0, 1)
		if gap.length() > 0.5:
			var at: Vector3 = lv.world.walk(v.position, v.position + gap.normalized() * 2.7 * dt, 0.35).p
			v.position = Vector3(at.x, lv.height_at(at.x, at.z), at.z)
			v.facing = atan2(gap.x, gap.z)
			v.rotation.y = v.facing
			v.play_clip("Jog_Fwd", 0.2, 2.7 / v.stride)
			return true
		aboard = true
		lv.hud.say(e.d.name, d.ask, 4.5, v)
		v.position = to
	return true


## She sits on it, whatever comes.
func holds_on(e: SliceEscort, dt: float) -> bool:
	if not aboard or on:
		return false
	var v := e.who
	var to := position + way * gone + Vector3(0, FLOOR, 0)
	v.position = v.position.lerp(to, clampf(dt * 12.0, 0.0, 1.0))
	v.facing = rotation.y
	v.rotation.y = rotation.y
	v.play_clip("Sit", 0.3)
	return true


func tick(dt: float) -> void:
	super(dt)
	_shake = move_toward(_shake, 0.0, dt * 2.0)
	_roof.position.y = -0.05 * _shake * absf(sin(lv.elapsed * 40.0))
	for r in rocks.duplicate():
		r.t += dt / 0.95
		if is_instance_valid(r.node):
			r.node.position = r.at + Vector3(0, 24.0 * (1.0 - r.t * r.t), 0)
			r.node.rotate_x(dt * 3.0)
		if r.t >= 1.0:
			rocks.erase(r)
			r.node.queue_free()
			_shake = 1.0
			SliceFx.burst(lv, r.at, "chips", Vector3.UP, 1.5)
			SliceFx.burst(lv, r.at, "dust", Vector3.UP, 1.4)
			lv.audio.play_at("slam", r.at, 0.0, 0.8)
			lv.kick(0.3)
	if on or lv.story.holds(d.until) and not d.until.is_empty():
		return
	var h := lv.hero
	var along := (h.position - position).dot(way)
	if along < -9.0 or along > long + 1.5 or absf((h.position - position).dot(way.cross(Vector3.UP))) > float(d.wide) + 3.0:
		return
	_next_rock -= dt
	if _next_rock > 0.0:
		return
	_next_rock = float(d.every) * randf_range(0.7, 1.3)
	var side := way.cross(Vector3.UP)
	var at := position + way * clampf(along + randf_range(-2.0, 7.0), 3.4, long + 0.5) + side * randf_range(-1.0, 1.0) * float(d.wide)
	if under_roof(at) or randf() < 0.22 and under_roof(h.position): # the roof takes it
		var c := position + way * (gone + randf_range(-0.7, 0.7)) + side * randf_range(-0.7, 0.7)
		var node := SliceProps.make("stone")
		node.scale = Vector3.ONE * 1.1
		lv.add_child(node)
		c.y = position.y + FLOOR + 3.5
		node.position = c + Vector3(0, 24, 0)
		rocks.append({"node": node, "at": c, "t": 0.0})
	else:
		lv.events._drop({"kind": "rocks", "r": 1.5, "dmg": 12.0, "warn": 1.1}, at)


func again() -> void:
	gone = 0.0
	aboard = false
	if on:
		gone = long
	_stand()
