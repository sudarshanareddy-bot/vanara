extends SliceTrap
## A pit with sharpened stakes, hidden under branches and leaves. The hole is
## really dug in the land (SliceWorld._sink), so anyone may climb out again.
## Running over it breaks the cover; whoever creeps has a moment longer.

const OUT := "Climb out, or jump:  [s_jump]"
const DEEP := 2.4
const WIDE := 1.55 ## of the cover

var cover: Node3D
var box: SliceWorld.Box
var weight := 0.0
var _drop := 0.0
var speared: Array = [] ## who has met the stakes on this fall


func first() -> Dictionary:
	return {"open": false, "dmg": 24.0, "kills": 90.0}


func title() -> String:
	return "pit"


func build() -> void:
	var c: Vector2 = SliceWorld.hole_at(d.at)
	at = Vector3(c.x, lv.world.height(c.x + 1.5, c.y + 1.5), c.y)
	global_position = at
	var g := SliceGoods
	var wood := g.mat("stake", Color(0.52, 0.38, 0.22), 0.85)
	var burnt := g.mat("stakepoint", Color(0.16, 0.1, 0.07), 0.8)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(c.x * 31.0 + c.y * 7.0)
	for i in 9:
		var a := TAU * i / 8.0
		var off := Vector3(cos(a), 0, sin(a)) * (0.5 if i < 8 else 0.0)
		var tall := rng.randf_range(0.75, 1.05)
		var s := g._turn(self, [[0.055, -0.3], [0.05, tall - 0.28]], wood, 7)
		var e := g._turn(s, [[0.05, tall - 0.28], [0.0, tall]], burnt, 7)
		e.position = Vector3.ZERO
		s.position = Vector3(0, -DEEP, 0) + off
		s.rotation = Vector3(rng.randf_range(-0.16, 0.16), 0, rng.randf_range(-0.16, 0.16))
	# dark earth on the walls of the hole
	var dirt := Decal.new()
	dirt.texture_albedo = SliceFx.soft_dot("pit", 0.55)
	dirt.size = Vector3(3.8, 4.0, 3.8)
	dirt.modulate = Color(0.13, 0.085, 0.05)
	dirt.albedo_mix = 0.93
	dirt.position.y = -1.0
	dirt.upper_fade = 0.01
	dirt.lower_fade = 0.01
	add_child(dirt)
	# earth thrown out at the edge: seen by a careful eye
	for i in 7:
		var a := TAU * (i + rng.randf() * 0.6) / 7.0
		var lump := g._rock(rng.randf_range(0.1, 0.2), i, g.mat("pitearth", Color(0.27, 0.18, 0.1), 0.98), Vector3(1.4, 0.5, 1.0))
		add_child(lump)
		lump.global_position = ground(at.x + cos(a) * 2.0, at.z + sin(a) * 2.0)
	_cover()
	if d.open:
		_open(true)
		state = "safe"


func _cover() -> void:
	cover = Node3D.new()
	add_child(cover)
	var g := SliceGoods
	var twig := g.mat("pittwig", Color(0.33, 0.23, 0.13), 0.9)
	for i in 5:
		for way in 2:
			var s := g._turn(cover, [[0.022, -1.7], [0.03, 0.0], [0.02, 1.7]], twig, 5)
			s.rotation = Vector3(PI / 2, 0, 0) if way == 0 else Vector3(0, 0, PI / 2)
			s.position = Vector3((i - 2) * 0.6, 0.0, 0) if way == 0 else Vector3(0, 0.03, (i - 2) * 0.6)
	var under := MeshInstance3D.new()
	var p := CylinderMesh.new()
	p.top_radius = 1.72
	p.bottom_radius = 1.72
	p.height = 0.02
	p.radial_segments = 14
	under.mesh = p
	under.material_override = g.mat("pitleaf", Color(0.2, 0.14, 0.06), 1.0)
	under.position.y = 0.0
	cover.add_child(under)
	leaves(cover, 1.95, 190, int(at.x * 13 + at.z))
	box = lv.world.add_box(Vector2(at.x, at.z), Vector2(WIDE, WIDE), 0.0, at.y - 0.12, at.y + 0.04)
	lv.world.lids.append(Vector3(at.x, at.z, 3.6))


func _open(quiet := false) -> void:
	weight = 0.0
	lv.world.boxes.erase(box)
	lv.world.lids = lv.world.lids.filter(func(q): return Vector2(q.x - at.x, q.y - at.z).length() > 0.1)
	lv.world.open_hole(at, true)
	cover.queue_free()
	cover = null
	speared.clear()
	if quiet:
		return
	SliceFx.burst(lv, at, "leaves", Vector3.UP, 2.2)
	SliceFx.burst(lv, at, "chips", Vector3.UP, 1.4)
	lv.audio.play_at("hit0", at, 0.0, 0.7)
	lv.noise(at, [12.0, 0.7])


func reset() -> void:
	if cover == null and not d.open:
		_cover()
		lv.world.open_hole(at, false)


func tick(dt: float) -> void:
	var h := lv.hero
	if cover:
		var on := 0.0
		if hero_in(at + Vector3(0, 0.05, 0), WIDE - 0.1, 0.3) and h.mover.state == "ground":
			on = 1.0 / (0.26 if not h.crouching else 1.3)
		var fell := foes(at, WIDE - 0.1, 0.6).filter(blunders)
		if fell:
			on = 1.0 / 0.12
		if on > 0.0 and weight == 0.0:
			SliceFx.burst(lv, at, "leaves", Vector3.UP, 0.5)
			lv.audio.play_at("step", at, 2.0, 0.6)
		weight = maxf(0.0, weight + (on if on > 0.0 else -1.5) * dt)
		cover.position.y = -0.1 * weight
		if weight >= 1.0:
			go("sprung")
			_open()
		return
	if h.position.distance_to(at) > FAR and lv.demons.is_empty():
		return
	# in the hole: down onto the stakes
	var low := at.y - DEEP + 0.9
	if h.caught == self:
		_drop += 26.0 * dt
		var k := minf(1.0, dt * 8.0)
		h.position = Vector3(lerpf(h.position.x, at.x, k), maxf(at.y - DEEP + 0.05, h.position.y - _drop * dt), lerpf(h.position.z, at.z, k))
		if h.position.y <= at.y - DEEP + 0.06:
			h.out_of_net(h.position)
			h.invuln = 0.0
			h.take_hit(d.dmg, h.position)
			lv.kick(0.4)
			lv.hud.toast(OUT)
	elif h.position.y > at.y - 0.25:
		if h in speared:
			lv.hud.unsay(OUT)
		speared.erase(h)
	elif not h in speared and not h.dead and h.caught == null and Vector2(h.position.x - at.x, h.position.z - at.z).length() < 2.2 and lv.world.in_hole(h.position.x, h.position.z) and h.mover.state in ["ground", "air"] and h.mover.vel.y <= 0.5:
		speared.append(h)
		lv.loose.drop()
		h.net_him(self)
		_drop = 3.0
	for o in lv.demons.duplicate():
		if not is_instance_valid(o) or o.dead or o.group == "boss" or o.state == "leap":
			continue
		var off := Vector3(at.x - o.position.x, 0, at.z - o.position.z)
		if off.length() > 1.45 or o.position.y > at.y + 0.3:
			if o in speared and o.position.y > at.y - 0.3:
				speared.erase(o)
			continue
		if o.position.y > at.y - 0.5 and o.fly == Vector3.ZERO:
			o.fall_in(off)
		o.position += off * minf(1.0, dt * 6.0)
		if o.position.y < low and not o in speared:
			speared.append(o)
			SliceFx.burst(lv, o.position + Vector3(0, 0.5, 0), SliceOutlaws.struck(o), Vector3.UP, 1.3)
			lv.audio.play_at("hit2", o.position, 0.0, 0.8)
			o.take_hit(d.kills, at + Vector3(0.1, 0, 0), 0.5)
			if not o.dead:
				o.set_meta("climbs", lv.elapsed + 1.6)
		elif o in speared and lv.elapsed > float(o.get_meta("climbs", 0.0)):
			var out: Vector3 = (h.position - at) * Vector3(1, 0, 1)
			out = at + (out.normalized() if out.length() > 0.5 else Vector3.RIGHT) * 2.6
			o._start_leap(ground(out.x, out.z))
			speared.erase(o)


func hit(p: Vector3, r: float, what: String) -> bool:
	if cover and what != "arrow" and Vector2(p.x - at.x, p.z - at.z).length() < WIDE + r * 0.5 and absf(p.y - at.y) < 0.6 + r and what in ["boulder", "log", "body", "blow"]:
		go("sprung")
		_open()
	return false


func hand() -> Vector3:
	var v := (lv.hero.position - at) * Vector3(1, 0, 1)
	return at + v.limit_length(WIDE + 0.35)


func reach() -> float:
	return 0.9


func say() -> String:
	return "Pull the leaves off the pit" if cover and weight == 0.0 else ""


func disarmed() -> void:
	_open(true)
	SliceFx.burst(lv, at, "leaves", Vector3.UP, 1.6)
	go("safe")
