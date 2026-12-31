extends SliceExtra
## Clefts across a way, and loose slabs of rock that can lie over them. Who jumps does not need them; who carries somebody does (bearer.gd).
##   clefts: {"at": [x, z], "yaw": the way that crosses it (degrees), "wide": metres to cross, "half": metres it runs to each side,
##           "floor": height of its bed above the plain}
##   rim:    {"x", "z": [from, to], "fall"}: from this x on the land only falls towards its end at the sea, so that no teeth stand up there
##   slabs:  {"id", "at": [x, z] the foot of a standing one, or the middle of a lying one, "yaw", "long", "wide", "thick", "level": height of its top,
##           "kind": "stand"  a blow throws it over, away from him who strikes: along yaw, over the cleft
##                   "slide"  it lies over one cleft and can be drawn along yaw by "way" metres, over the next, and back again}

const GRIP := 2.3 ## so near to its end he can take hold of it
const FALL := 1.15
const DRAG := 3.2

var slabs := {}
var held: Array: ## what lies across a cleft hangs on its rims, not on the ground below (part=shut)
	get:
		return slabs.values().map(func(s): return s.box)


func first() -> Dictionary:
	return {"clefts": [], "rim": {}, "slabs": [], "says": "Draw the slab across"}


static func _dir(yaw: float) -> Vector3:
	return Vector3(sin(deg_to_rad(yaw)), 0, cos(deg_to_rad(yaw)))


func shape(w: SliceWorld) -> void:
	if not d.rim.is_empty():
		for z in range(int(d.rim.z[0]), int(d.rim.z[1]) + 1):
			var row: int = (z - w.z0) * (w.wide + 1) - w.x0
			for x in range(int(d.rim.x) + 1, w.x0 + w.wide + 1):
				w.heights[row + x] = minf(w.heights[row + x], w.heights[row + x - 1] - float(d.rim.fall) * (1.0 + 0.4 * sin(x * 2.3 + z * 0.9)))
	for c in d.clefts:
		var ahead := _dir(c.yaw)
		var side := Vector3(ahead.z, 0, -ahead.x)
		var reach: float = float(c.half) + float(c.wide)
		for z in range(floori(c.at[1] - reach), ceili(c.at[1] + reach) + 1):
			for x in range(floori(c.at[0] - reach), ceili(c.at[0] + reach) + 1):
				var off := Vector3(x - c.at[0], 0, z - c.at[1])
				var a := absf(off.dot(ahead)) - float(c.wide) * 0.5 + 0.35
				if a >= 0.0 or absf(off.dot(side)) > float(c.half):
					continue
				var i: int = (z - w.z0) * (w.wide + 1) + x - w.x0
				if i >= 0 and i < w.heights.size() and x >= w.x0 and x <= w.x0 + w.wide:
					w.heights[i] = minf(w.heights[i], float(c.floor) + sin(x * 1.7) * 0.4 + cos(z * 2.1) * 0.4)


func keeps_clear(x: float, z: float) -> bool:
	for c in d.clefts:
		var off := Vector3(x - c.at[0], 0, z - c.at[1])
		var ahead := _dir(c.yaw)
		if absf(off.dot(ahead)) < float(c.wide) * 0.5 + 5.0 and absf(off.dot(Vector3(ahead.z, 0, -ahead.x))) < 6.0:
			return true
	return false


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	var i := 0
	for q in d.slabs:
		i += 1
		q = SlicePlan.filled(q, {"kind": "stand", "long": 7.0, "wide": 2.6, "thick": 0.55, "way": 0.0, "level": 0.0, "yaw": 0.0})
		var hold := Node3D.new()
		add_child(hold)
		var m := SliceRockwork.put(hold, SliceRockwork.slab(Vector3(q.wide, q.thick, q.long), 40 + i), SliceRockwork.stuff())
		var s := {"q": q, "n": hold, "k": 0.0, "to": 0.0, "going": false, "box": null}
		slabs[q.id] = s
		if q.kind == "stand": # it turns over its foot
			m.position = Vector3(0, -float(q.thick) * 0.5, float(q.long) * 0.5 - 0.7)
			for b in 3: # small stones that hold it
				var w := SliceRockwork.put(self, SliceBoulders.models()[b % 5], SliceRockwork.stuff())
				w.position = _foot(s) - _dir(q.yaw) * 0.15 + _dir(float(q.yaw) + 90.0) * (b - 1) * 0.95
				w.position.y = lv.height_at(w.position.x, w.position.z) + 0.05
				w.scale = Vector3.ONE * (0.42 - 0.06 * b)
				w.rotation.y = b * 1.9
		else:
			for side in [-1.0, 1.0]: # a rope of roots at each end, to take hold of
				var r := SliceRockwork.put(hold, SliceRockwork.slab(Vector3(1.3, 0.14, 0.14), 7), SliceRockwork.stuff(Color(0.42, 0.29, 0.16)))
				r.position = Vector3(0, 0.02, side * (float(q.long) * 0.5 - 0.25))
		_lay(s)


## Heights in the file are counted from the plain, as in "climbs".
func _foot(s: Dictionary) -> Vector3:
	return Vector3(s.q.at[0], float(s.q.level), s.q.at[1])


func _lay(s: Dictionary) -> void:
	var q: Dictionary = s.q
	var ahead := _dir(q.yaw)
	var n: Node3D = s.n
	var foot := _foot(s)
	if q.kind == "stand":
		var lean := lerpf(-1.48, 0.0, s.k * s.k) # leans back a little on its stones, then down, faster and faster
		n.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(q.yaw)) * Basis(Vector3.RIGHT, lean), foot)
	else:
		var at := foot + ahead * float(q.way) * smoothstep(0.0, 1.0, s.k)
		n.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(q.yaw)), at - Vector3(0, float(q.thick) * 0.5, 0))
	_solid(s)


func _solid(s: Dictionary) -> void:
	var q: Dictionary = s.q
	var ahead := _dir(q.yaw)
	var mid := _foot(s)
	var half := Vector2(q.wide * 0.5 - 0.1, q.long * 0.5 - 0.1)
	var y1 := mid.y
	var y0 := y1 - float(q.thick)
	if q.kind == "stand":
		if s.k >= 1.0:
			mid += ahead * (float(q.long) * 0.5 - 0.7)
		else:
			half = Vector2(q.wide * 0.5, 0.35)
			y1 += float(q.long) - 0.8
			y0 = mid.y - 0.5
	else:
		mid += ahead * float(q.way) * smoothstep(0.0, 1.0, s.k)
	if s.box == null:
		s.box = lv.world.add_box(Vector2(mid.x, mid.z), half, deg_to_rad(q.yaw), y0, y1)
	else:
		s.box.c = Vector2(mid.x, mid.z)
		s.box.h = half
		s.box.y0 = y0
		s.box.y1 = y1
		lv.world.moved(s.box)


## Does this one lie where it can be walked on?
func lies(id_: String) -> bool:
	return slabs[id_].k >= 1.0


func struck(h: SliceHero, _c: Dictionary) -> void:
	hit(h.position + h.forward() * 1.1)


## Every blow in the air counts too: one who strikes a stone does not need a foe.
func hit(at: Vector3) -> void:
	for id_ in slabs:
		var s: Dictionary = slabs[id_]
		if s.q.kind != "stand" or s.k > 0.0 or s.going:
			continue
		var foot := _foot(s)
		var off := (at - foot) * Vector3(1, 0, 1)
		if absf(at.y - foot.y) < 2.5 and off.length() < 1.9 and (lv.hero.position - foot).dot(_dir(s.q.yaw)) < 0.3: # from behind it
			s.going = true
			s.to = 1.0
			lv.kick(0.35)
			lv.hitstop(0.08)
			lv.audio.play_at("slam", foot, -2.0, 0.8)
			SliceFx.burst(lv, foot + Vector3(0, 0.4, 0), "dust", Vector3.UP, 1.2)


func _middle(s: Dictionary) -> Vector3:
	var out := _foot(s)
	return out + _dir(s.q.yaw) * float(s.q.way) * smoothstep(0.0, 1.0, s.k) if s.q.kind == "slide" else out + _dir(s.q.yaw) * (float(s.q.long) * 0.5 - 0.7)


var _was := ""


func tick(dt: float) -> void:
	var h := lv.hero
	if h.attacking() and h.hit_done and h.move_id != _was: # a blow that met no foe
		_was = h.move_id
		hit(h.position + h.forward() * 1.1)
	elif not h.attacking():
		_was = ""
	for id_ in slabs:
		var s: Dictionary = slabs[id_]
		if s.going:
			var before: Vector3 = _middle(s)
			s.k = move_toward(s.k, s.to, dt / (FALL if s.q.kind == "stand" else DRAG))
			_lay(s)
			if s.q.kind == "slide" and Engine.get_process_frames() % 9 == 0:
				SliceFx.burst(lv, _middle(s) - _dir(s.q.yaw) * float(s.q.long) * 0.45, "dust", Vector3.UP, 0.5)
				lv.kick(0.05)
			if s.k == s.to:
				s.going = false
				lv.kick(0.5 if s.q.kind == "stand" else 0.15)
				lv.audio.play_at("slam", before, 1.0, 0.6)
				if s.q.kind == "stand":
					for i in 5:
						SliceFx.burst(lv, _foot(s) + _dir(s.q.yaw) * (i + 0.5) * float(s.q.long) / 5.0, "dust", Vector3.UP, 1.0)
				lv.progress.want()
		elif s.q.kind == "slide" and h.mover.grounded() and h.bears == null:
			_offer(s)


## He stands between the two clefts, at the end of the slab that is nearer to where it should go.
func _offer(s: Dictionary) -> void:
	var h := lv.hero
	var ahead := _dir(s.q.yaw) * (1.0 if s.k < 0.5 else -1.0)
	var end := _middle(s) + ahead * float(s.q.long) * 0.5
	var off := h.position - end
	if absf(off.y) > 1.2 or (off * Vector3(1, 0, 1)).length() > GRIP or off.dot(ahead) < -0.2:
		return
	if lv.tip != "":
		return
	lv.tip = "[s_interact]  " + d.says
	if not Input.is_action_just_pressed("s_interact") or not h.input_enabled:
		return
	var far := _middle(s) + ahead * absf(s.q.way)
	for x in lv.extras:
		if x.has_method("sitting"):
			for p: Vector3 in x.sitting():
				var by := Geometry3D.get_closest_point_to_segment(p, _middle(s) - ahead * float(s.q.long) * 0.5, far + ahead * float(s.q.long) * 0.5)
				if by.distance_to(p) < float(s.q.wide) * 0.5 + 0.7:
					lv.hud.toast("Somebody sits in its way")
					return
	s.to = 1.0 if s.k < 0.5 else 0.0
	s.going = true
	lv.audio.play_at("slam", end, -8.0, 0.5)
	# he steps out of its way and leans into it
	var side := Vector3(ahead.z, 0, -ahead.x)
	h.position = lv.world.collide(end + side * (float(s.q.wide) * 0.5 + 0.7) * (1.0 if off.dot(side) >= 0.0 else -1.0) + ahead * 0.5, 0.4).p
	h.position.y = lv.world.floor_at(h.position + Vector3(0, 1, 0), 0.0, false).y
	h.mover.place(h.position)
	h.play_action("Fixing_Kneeling", 1.0, 0.15)


func memory() -> Dictionary:
	var out := {"on": on}
	for id_ in slabs:
		out[id_] = slabs[id_].to
	return out


func recall(m: Dictionary) -> void:
	super(m)
	for id_ in slabs:
		slabs[id_].to = float(m.get(id_, 0.0))
		slabs[id_].k = slabs[id_].to
		_lay(slabs[id_])
