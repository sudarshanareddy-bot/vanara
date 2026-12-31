extends SliceExtra
## The well of the boy's father, full of stones. He lifts them out one by one, the last sits fast and he strikes it. Then somebody
## speaks out of the depth: when the talk `talk` has been heard, the god's power is his.
##   "when": facts before which nobody touches it, "stones": how many he lifts, "talk", "gives", "god", "title", "says", "colour"

var left := 0
var _stones: Array[MeshInstance3D] = []
var _last: MeshInstance3D
var _fly: Array = [] ## [node, from, to, t]
var _busy := 0.0
var _given := false
var _drop := 0.0
const R := 1.25


func first() -> Dictionary:
	return {"when": [], "stones": 4, "talk": "", "gives": "varuna", "god": "VARUNA", "title": "", "says": "", "colour": [0.7, 1.9, 2.6]}


func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x - d.at[0], z - d.at[1]).length() < 4.5


func shape(w: SliceWorld) -> void: # its shaft
	var row := w.wide + 1
	var y := w.height(d.at[0], d.at[1])
	for j in range(int(d.at[1]) - 4 - w.z0, int(d.at[1]) + 5 - w.z0):
		for i in range(int(d.at[0]) - 4 - w.x0, int(d.at[0]) + 5 - w.x0):
			w.heights[j * row + i] = y


func begin() -> void:
	var at := lv.ground(d.at)
	var c := SliceCarver.new()
	c.turned([[R + 0.42, -0.6], [R + 0.42, 0.10], [R + 0.30, 0.14], [R + 0.30, 0.58, "elephants"], [R + 0.36, 0.62], [R + 0.44, 0.78, "petals"], [R + 0.44, 0.86], [R, 0.88], [R, -0.5]], 20, Vector3.ZERO, 0.0, false)
	_hang(c.mesh(), at)
	for s: float in [-1.0, 1.0]: # two posts and a beam, the rope long gone
		var p := SliceCarver.new()
		SliceOrnate.pillar(p, Vector3(s * (R + 0.75), 0, 0), 2.5, 0.20)
		_hang(p.mesh(), at)
		lv.world.add_box(Vector2(at.x + s * (R + 0.75), at.z), Vector2(0.22, 0.22), 0.0, at.y - 0.5, at.y + 2.5)
	var beam := SliceCarver.new()
	beam.box(Vector3(0, 2.5, 0), Vector3(R * 2.0 + 2.3, 0.26, 0.30), "vine", false, true, true)
	_hang(beam.mesh(), at)
	for i in 8:
		var a := TAU * i / 8.0
		lv.world.add_box(Vector2(at.x + cos(a) * (R + 0.2), at.z + sin(a) * (R + 0.2)), Vector2(0.24, 0.55), -a, at.y - 0.5, at.y + 0.88)
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.95, 0.95), 0.0, at.y - 0.5, at.y + 0.75)
	var dark := MeshInstance3D.new() # one looks down into the dark
	var disc := CylinderMesh.new()
	disc.top_radius = R
	disc.bottom_radius = R
	disc.height = 0.02
	dark.mesh = disc
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.012, 0.014, 0.016)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dark.material_override = m
	dark.set_meta("dressed", true)
	lv.add_child(dark)
	dark.position = at + Vector3(0, 0.09, 0)
	for i in int(d.stones) + 1:
		var a := TAU * i / float(d.stones)
		var n := MeshInstance3D.new()
		n.mesh = SliceBoulders.models()[i % 3]
		n.material_override = SliceBoulders.material(lv.ground_mask)
		lv.add_child(n)
		n.scale = Vector3.ONE * (0.34 if i < int(d.stones) else 0.46)
		n.rotation = Vector3(0.3 * i, a * 1.7, 0.2)
		n.position = at + (Vector3(cos(a) * 0.62, 0.62 + 0.06 * (i % 2), sin(a) * 0.62) if i < int(d.stones) else Vector3(0, 0.28, 0))
		if i < int(d.stones):
			_stones.append(n)
		else:
			_last = n
	left = int(d.stones) + 1


func _hang(mesh: Mesh, at: Vector3) -> void:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = SliceRiverStairs.dry("granite", lv)
	n.set_meta("dressed", true)
	lv.add_child(n)
	n.position = at


func tick(dt: float) -> void:
	for f in _fly.duplicate():
		f[3] = minf(f[3] + dt / 0.75, 1.0)
		var p: Vector3 = (f[1] as Vector3).lerp(f[2], f[3])
		p.y += sin(f[3] * PI) * 1.5
		f[0].position = p
		f[0].rotate_x(dt * 4.0)
		if f[3] >= 1.0:
			_fly.erase(f)
			lv.audio.play_at("slam", f[2], -12.0, 1.4)
			SliceFx.burst(lv, f[2], "dust", Vector3.UP, 0.4)
	_busy = maxf(_busy - dt, 0.0)
	var at := lv.ground(d.at)
	if on:
		_drop -= dt
		if _drop <= 0.0 and lv.hero.position.distance_to(at) < 14.0:
			_drop = 3.2
			lv.audio.play_at("ward", at, -16.0, 2.2)
		if not _given and d.talk in lv.story.said and lv.story.talk.is_empty():
			_give(at)
		return
	var h := lv.hero
	if not lv.story.holds(d.when) or h.position.distance_to(at) > R + 1.5 or not h.mover.grounded():
		return
	if left == 1:
		lv.hud.objective("The last stone sits fast. Strike it")
		return
	if _busy > 0.0 or lv.tip != "":
		return
	lv.tip = "[s_interact]  Lift a stone out of the well"
	if Input.is_action_just_pressed("s_interact"):
		var n: MeshInstance3D = _stones.pop_back()
		left -= 1
		_busy = 0.9
		var i := _stones.size()
		var a := h.position.angle_to(Vector3.FORWARD) + i * 1.4 + 0.7
		var to := at + Vector3(cos(a), 0, sin(a)) * (R + 2.3 + 0.35 * (i % 2))
		to = lv.ground([to.x, to.z]) + Vector3(0, 0.12, 0)
		_fly.append([n, n.position, to, 0.0])
		h.turn_towards((at - h.position) * Vector3(1, 0, 1), 1.0, 20.0)
		lv.audio.play_at("step", at, -4.0, 0.6)


func struck(h: SliceHero, _c: Dictionary) -> void:
	var at := lv.ground(d.at)
	if on or left != 1 or not lv.story.holds(d.when) or h.position.distance_to(at) > R + 2.4:
		return
	left = 0
	_last.visible = false
	lv.audio.play_at("slam", at, 2.0, 0.9)
	lv.kick(0.35)
	SliceBits.of(lv).throw("puff", 14, at + Vector3(0, 0.9, 0), {"dir": Vector3.UP, "spread": 60.0, "speed": [0.5, 2.0], "round": 0.8, "fall": 0.4, "drag": 0.8, "life": [0.8, 1.8], "size": [0.3, 0.8], "colours": [Color(0.55, 0.50, 0.45, 0.6)]})
	SliceFx.burst(lv, at + Vector3(0, 0.8, 0), "stones", Vector3.UP, 0.8)
	finish()


## The first rain: a cloud no bigger than a cart, over the cracked ground before the well.
func _give(at: Vector3) -> void:
	_given = true
	lv.gifts.grant(d.gives, false)
	var c := Color(d.colour[0], d.colour[1], d.colour[2])
	SliceBits.of(lv).star(lv.hero.position + Vector3(0, 1.3, 0), 2.4, c, 0.35)
	var to := (lv.hero.position - at) * Vector3(1, 0, 1)
	var p := at + to.normalized() * (R + 2.6)
	SliceDownpour.burst(lv, lv.ground([p.x, p.z]), 2.4, 6.0)
	SliceLife.of(lv).wake(p, 6.0)
	lv.audio.tone("bell", -4.0, 0.9)
	lv.hud.note(d.god, d.title, d.says, 7.0)
	lv.progress.want()


func sign_at() -> Vector3:
	return lv.ground(d.at) + Vector3(0, 1.2, 0)


func has_done(part: String) -> bool:
	return _given if part == id + "_given" else super(part)


func memory() -> Dictionary:
	return {"on": on, "given": _given, "left": left}


func recall(m: Dictionary) -> void:
	super(m)
	left = int(m.get("left", left))
	while _stones.size() > maxi(left - 1, 0):
		_stones.pop_back().visible = false
	_last.visible = left > 0
	if m.get("given", false):
		_given = true
		lv.gifts.grant(d.gives, false)
