extends SliceExtra
## Ropes, and stones that hold where hands alone are dragged along (chapter 10, The Waking Giant).
## Angada heaves a fallen pillar stone upright; the rope he brings is laid round it, and it stands fast.
##   {"do": "rope_stones", "id", "kind": "wagon" | "giant", "stones": [[x, z, way it lies (degrees)], ...], "size": metres high,
##    "companies": [[x, z], ...], "men": how many on each rope, "when": [facts], "opens": [step]}
## wagon: a loaded wagon rolls back down the hill from "from" to "to", and those who pull are dragged along. One stone, one rope.
## giant: he runs with the rope's end once round the leg that stands on the ground, and lays it round a stone. The giant
##    (slice/boss/kumbha.gd) says how many legs he needs, and falls on his knees. "towers": [[x, z], ...] leaning war towers; the third
##    time only such a one is heavy enough: the giant himself pulls it down.
## Nothing here can be lost: a stone that is pulled over is heaved up again, a rope that slips lies ready with its company.

const HEAVE := 1.15 ## seconds
const ROUND := 5.7 ## radians round his leg: nearly the whole way
const LEG := 7.0 ## as near as this to a foot, the rope goes round it
const LONG := 27.0 ## metres from a leg to the stone: no rope is longer
const HOLDS := 17.0 ## seconds one leg stays bound while the other is still free
const TOWER := 13.0

var stones: Array = [] ## {node, box, at, yaw, up: 0..1, state: "lies" | "rises" | "stands" | "falls", t, leg: "" | "L" | "R"}
var teams: Array = [] ## {men, rope, at, home, end, state: "lies" | "hand" | "tied", leg, stone, drag}
var towers: Array = [] ## {node, at, lean, down, to, box}
var hold := -1 ## whose rope is in his hand
var leg := "" ## which leg it goes round
var turned := 0.0 ## how far round it is, in radians, left or right
var wound := false
var foe: Node
var wagon: Node3D
var _help: SliceHaulers
var _was := 0.0
var _from := 0.0
var _busy := 0.0
var _lift := -1
var _roll := 0.0
var _said := {}
var _wake := 0.0
var _guide: MeshInstance3D


func first() -> Dictionary:
	return {"kind": "giant", "stones": [], "size": 3.4, "companies": [], "men": 4, "when": [], "towers": [], "from": [0, 0], "to": [0, 0]}


func keeps_clear(x: float, z: float) -> bool:
	for s in d.stones + d.companies + d.towers:
		if Vector2(x - s[0], z - s[1]).length() < 5.0:
			return true
	if d.kind == "giant" and absf(x) < 13.0 and z > 60.0 and z < 134.0: # open sky behind him, when he kneels before Rama
		return true
	return d.kind == "wagon" and Geometry2D.get_closest_point_to_segment(Vector2(x, z), Vector2(d.from[0], d.from[1]), Vector2(d.to[0], d.to[1])).distance_to(Vector2(x, z)) < 5.0


## Each stone has a level bed: it neither hangs over a dip nor is buried in a rise.
func shape(w: SliceWorld) -> void:
	for s in d.stones:
		_level(w, Vector2(s[0], s[1]) + _dir(deg_to_rad(s[2])) * d.size * 0.5, d.size * 0.5 + 1.0)
	for s in d.towers:
		_level(w, Vector2(s[0], s[1]), 3.6)


static func _dir(yaw: float) -> Vector2:
	return Vector2(sin(yaw), cos(yaw))


func _level(w: SliceWorld, c: Vector2, r: float) -> void:
	var row := w.wide + 1
	var i0 := roundi(c.x) - w.x0
	var j0 := roundi(c.y) - w.z0
	if i0 < 0 or j0 < 0 or i0 > w.wide or j0 > w.deep:
		return
	var y := w.heights[j0 * row + i0]
	var n := ceili(r + 3.0)
	for j in range(maxi(0, j0 - n), mini(w.deep, j0 + n) + 1):
		for i in range(maxi(0, i0 - n), mini(w.wide, i0 + n) + 1):
			var far := Vector2(w.x0 + i, w.z0 + j).distance_to(c)
			if far < r + 2.5:
				w.heights[j * row + i] = lerpf(y, w.heights[j * row + i], smoothstep(r, r + 2.5, far))


func begin() -> void:
	_help = SliceHaulers.new()
	_help.lv = lv
	add_child(_help)
	for s in d.stones:
		_lay_stone(s)
	for i in d.companies.size():
		_muster(i)
	for t in d.towers:
		_tower(t)
	if d.kind == "wagon":
		_wagon()
	_guide = MeshInstance3D.new()
	_guide.mesh = ImmediateMesh.new()
	_guide.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_guide.top_level = true
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	_guide.material_override = m
	add_child(_guide)
	_guide.global_transform = Transform3D()


func live() -> bool:
	return not on and lv.mode == "play" and lv.story.holds(d.when)


# ------------------------------------------------------------------ the stones
## A pillar stone of the old gate: a square foot, a waist worn smooth, a band of gold. And the hole it stood in.
func _lay_stone(s: Array) -> void:
	var h: float = d.size
	var r := h * 0.155
	var at_ := lv.ground(s)
	var bed := Node3D.new()
	add_child(bed)
	bed.global_position = at_
	var b := SliceMason.new()
	b.turned("deep", Vector3.ZERO, [[r * 2.7, -0.4], [r * 2.7, 0.07], [r * 2.2, 0.15], [r * 1.65, 0.13], [r * 1.6, -0.3]], 8, PI / 8)
	for i in 8:
		var a := TAU * i / 8 + PI / 8
		b.box("pale", Vector3(cos(a) * r * 2.4, 0.06, sin(a) * r * 2.4), Vector3(0.16, 0.08, 0.3), 0.2, -a)
	b.put(bed)
	var n := Node3D.new()
	add_child(n)
	var m := SliceMason.new()
	m.box("pale", Vector3(0, -0.35, 0), Vector3(r * 2.3, h * 0.2 + 0.35, r * 2.3), 0.04)
	m.turned("pale", Vector3(0, h * 0.2, 0), [[r * 1.15, 0.0], [r * 1.2, 0.05], [r * 0.95, 0.12], [r * 0.82, h * 0.14], [r * 0.82, h * 0.3], [r * 1.05, h * 0.36]], 8, PI / 8)
	m.turned("gold", Vector3(0, h * 0.54, 0), [[r * 1.05, 0.0], [r * 1.16, 0.03], [r * 1.16, 0.12], [r * 1.05, 0.15]], 16)
	m.turned("pale", Vector3(0, h * 0.58, 0), [[r * 1.02, 0.0], [r * 0.98, h * 0.26], [r * 1.25, h * 0.31], [r * 1.25, h * 0.36], [r * 0.7, h * 0.42], [0.0, h * 0.42]], 8, PI / 8)
	m.lotus("pale", Vector3(0, h * 0.99, 0), r * 0.8, 8)
	m.put(n)
	var yaw := deg_to_rad(s[2])
	var way := _dir(yaw)
	var q := {"node": n, "at": at_, "yaw": yaw, "up": 0.0, "state": "lies", "t": 0.0, "leg": "", "r": r,
		"low": lv.world.add_box(Vector2(at_.x, at_.z) + way * h * 0.52, Vector2(r * 1.1, h * 0.5), yaw, at_.y - 0.3, at_.y + r * 1.9),
		"box": lv.world.add_box(Vector2(at_.x, at_.z), Vector2(r * 1.15, r * 1.15), yaw, at_.y - 0.3, at_.y - 0.3)}
	stones.append(q)
	_pose(q)


## up 0: it lies along its way, its foot beside the hole; 1: it stands in it.
func _pose(q: Dictionary, shake := 0.0) -> void:
	var tip: float = (1.0 - q.up) * PI * 0.5
	var b := Basis(Vector3.UP, q.yaw) * Basis(Vector3.RIGHT, tip + shake)
	q.node.global_transform = Transform3D(b, q.at + Vector3(0, q.r * 1.08 * sin(tip), 0))


func _solid(q: Dictionary) -> void:
	var stands: bool = q.state == "stands"
	q.box.y1 = q.at.y + (d.size if stands else -0.3)
	q.low.y1 = q.at.y + (q.r * 1.9 if q.state == "lies" else -0.3)
	lv.world.moved(q.box)
	lv.world.moved(q.low)


func heave(i: int) -> void:
	var q: Dictionary = stones[i]
	q.state = "rises"
	q.t = 0.0
	_solid(q)
	_lift = i
	_busy = HEAVE
	var h := lv.hero
	h.input_enabled = false
	h.invuln = maxf(h.invuln, HEAVE + 0.2)
	h.vel = Vector3.ZERO
	var by := _by_stone(q, h.position)
	h.facing = atan2(by.x - h.position.x, by.z - h.position.z)
	h.play_action("Rope_Pull", 1.0)
	lv.audio.play_at("growl1", h.position, -8.0, 1.5)


func topple(q: Dictionary, why := "") -> void:
	if q.state != "stands":
		return
	q.state = "falls"
	q.t = 0.0
	_solid(q)
	if why != "":
		_once(why, why)


func _stones(dt: float) -> void:
	for i in stones.size():
		var q: Dictionary = stones[i]
		q.t += dt
		match q.state:
			"rises": # it hardly moves, then it comes, then it drops into its hole
				var k := clampf(q.t / HEAVE, 0.0, 1.0)
				q.up = 0.1 * smoothstep(0.0, 0.35, k) + 0.9 * pow(clampf((k - 0.25) / 0.75, 0.0, 1.0), 2.2)
				_pose(q, sin(q.t * 40.0) * 0.012 * (1.0 - k))
				if k >= 1.0:
					q.state = "stands"
					q.up = 1.0
					_solid(q)
					_pose(q)
					lv.audio.play_at("slam", q.at, 2.0, 0.6)
					lv.kick(0.4)
					SliceFx.burst(lv, q.at + Vector3(0, 0.2, 0), "dust", Vector3.UP, 2.2)
					lv.world.collide(lv.hero.position, 0.5)
			"falls":
				var k := clampf(q.t / 0.8, 0.0, 1.0)
				q.up = 1.0 - k * k
				_pose(q)
				if k >= 1.0:
					q.state = "lies"
					q.up = 0.0
					_solid(q)
					lv.audio.play_at("slam", q.at, 0.0, 0.7)
					SliceFx.burst(lv, q.at + _way3(q) * d.size * 0.6, "dust", Vector3.UP, 1.8)
			"stands":
				if q.leg != "": # the rope strains, and it leans a hand's breadth
					_pose(q, 0.05 + 0.012 * sin(lv.elapsed * 11.0))


func _way3(q: Dictionary) -> Vector3:
	var w := _dir(q.yaw)
	return Vector3(w.x, 0, w.y)


## The nearest point of a stone that lies.
func _by_stone(q: Dictionary, p: Vector3) -> Vector3:
	return Geometry3D.get_closest_point_to_segment(p, q.at, q.at + _way3(q) * d.size)


# ------------------------------------------------------------------ those who hold the ropes
func _muster(i: int) -> void:
	var men := []
	for m in int(d.men):
		var v := SliceVanara.new()
		v.wakeful = true
		var bear: bool = m == int(d.men) - 1
		v.set_meta("who", "bear" if bear else PolyGame.of_crowd("runner", "", i * int(d.men) + m))
		add_child(v)
		v.top_level = true
		v.setup("jambavan" if bear else "runner", [Color("ffffff"), Color("e0c8a8"), Color("c8c0b8")][(i + m) % 3])
		men.append(v)
	var rope := MeshInstance3D.new()
	rope.mesh = ImmediateMesh.new()
	rope.top_level = true
	var hemp := StandardMaterial3D.new()
	hemp.albedo_color = Color(0.80, 0.64, 0.38)
	hemp.roughness = 1.0
	rope.material_override = hemp
	add_child(rope)
	rope.global_transform = Transform3D()
	teams.append({"men": men, "rope": rope, "at": lv.ground(d.companies[i]), "state": "lies", "leg": "", "stone": -1, "tower": -1, "t": 0.0, "pull": 0.0, "drag": 0.0})
	for m in men.size():
		men[m].global_position = _spot(i, m)
		men[m].rotation.y = _face(i)


func _aim() -> Vector3:
	if wagon:
		return wagon.global_position
	return foe.position if is_instance_valid(foe) else lv.plan.boss_at


func _face(i: int) -> float:
	var w: Vector3 = _aim() - teams[i].at
	return atan2(w.x, w.z)


func _spot(i: int, m: int) -> Vector3:
	var t: Dictionary = teams[i]
	var ahead := Basis(Vector3.UP, _face(i)) * Vector3.BACK
	var p: Vector3 = t.at + ahead * (t.drag - 1.15 * m)
	p.y = lv.height_at(p.x, p.z)
	return p


func _line(v: SliceVanara, yaw: float, pull: float) -> Vector3:
	return v.global_position + Basis(Vector3.UP, yaw) * Vector3(-0.24, 1.0 - 0.1 * pull, 0.1)


## Where the loose end lies for him, in front of the company.
func end_of(i: int) -> Vector3:
	var p: Vector3 = teams[i].at + Basis(Vector3.UP, _face(i)) * Vector3(0, 0, 2.6)
	p.y = lv.height_at(p.x, p.z)
	return p


func _companies(dt: float) -> void:
	for i in teams.size():
		var t: Dictionary = teams[i]
		var tight: bool = t.state == "tied" or t.state == "pull"
		t.pull = move_toward(t.pull, 1.0 if tight or wagon and t.state != "tied" and not on else 0.0, dt * 2.5)
		if t.state != "pull":
			t.drag = move_toward(t.drag, 0.0, dt * 1.2)
		var yaw := _face(i)
		var ahead := Basis(Vector3.UP, yaw) * Vector3.BACK
		for m in t.men.size():
			var v: SliceVanara = t.men[m]
			v.global_position = _spot(i, m)
			v.rotation.y = lerp_angle(v.rotation.y, yaw, minf(dt * 3.0, 1.0))
			v.play_clip("Idle", 0.3)
			var l := SliceLimbs.on(v.skel)
			l.brace(0.25 + 0.6 * t.pull)
			l.bend = lerpf(0.04, -0.3, t.pull) + sin(lv.elapsed * 2.6 + m) * 0.03 * t.pull
			var p := _line(v, yaw, t.pull)
			l.aim("hand.L", p + ahead * 0.36, 1.0, Vector3.DOWN + ahead * 0.2, Vector3.ZERO, Vector3.ZERO, 1.0)
			l.aim("hand.R", p - ahead * 0.02, 1.0, Vector3.DOWN - ahead * 0.4, Vector3.ZERO, Vector3.ZERO, 1.0)
		_draw(i, yaw, ahead)


# ------------------------------------------------------------------ the rope, as one sees it
func _draw(i: int, yaw: float, ahead: Vector3) -> void:
	var t: Dictionary = teams[i]
	var pts: PackedVector3Array = []
	var front := _line(t.men[0], yaw, t.pull)
	if wagon and t.state != "tied":
		_span(pts, wagon.global_position + Vector3(0, 0.75, 0) + (front - wagon.global_position).normalized() * 1.5, front, 1.0)
	elif t.state == "tied":
		var post: Vector3 = _post(t)
		var from := front
		if wagon:
			_span(pts, wagon.global_position + Vector3(0, 0.75, 0), post, 1.0)
		elif t.leg != "":
			var f := _ankle(t.leg)
			_coil(pts, f, _big_r(), atan2(post.x - f.x, post.z - f.z), TAU * 2.0)
			_span(pts, f + (post - f).normalized() * _big_r(), post, 1.0)
		_coil(pts, post, _post_r(t), atan2(from.x - post.x, from.z - post.z), TAU * 2.0)
		_span(pts, post + ((from - post) * Vector3(1, 0, 1)).normalized() * _post_r(t), from, t.pull)
	elif t.state == "hand":
		var h := lv.hero
		var hand: Vector3 = _grip_at(h)
		if leg != "" and absf(turned) > 0.3:
			var f := _ankle(leg)
			pts.append(hand)
			_arc(pts, f, _big_r() * 1.25, _was, -turned)
			_span(pts, pts[-1], front, 0.35)
		else:
			_span(pts, hand, front, 0.2)
	else:
		var e := end_of(i)
		for k in 9: # it lies there in a loop
			var a := TAU * k / 8.0
			pts.append(e + Vector3(cos(a) * 0.42, 0.06, sin(a) * 0.42))
		_span(pts, e + Vector3(0, 0.06, 0), front, 0.0)
	for v in t.men:
		pts.append(_line(v, yaw, t.pull) + ahead * 0.36)
		pts.append(_line(v, yaw, t.pull))
	_help._tube(t.rope.mesh, pts, 0.085 if t.state == "tied" else 0.06)


## Taut it is a line; slack it lies on the ground between the two.
func _span(pts: PackedVector3Array, a: Vector3, b: Vector3, tight: float) -> void:
	for k in 14:
		var u := k / 13.0
		var p := a.lerp(b, u)
		var low := lv.height_at(p.x, p.z) + 0.07
		var sag := maxf(low, p.y - 7.0 * u * (1.0 - u))
		pts.append(Vector3(p.x, maxf(low, lerpf(sag, p.y, tight)), p.z))


func _coil(pts: PackedVector3Array, c: Vector3, r: float, a0: float, much: float) -> void:
	for k in 25:
		var a := a0 + much * (1.0 - k / 24.0)
		pts.append(c + Vector3(sin(a) * r, 0.2 * (k / 24.0) - 0.1, cos(a) * r))


func _arc(pts: PackedVector3Array, c: Vector3, r: float, a0: float, much: float) -> void:
	var n := clampi(ceili(absf(much) / 0.3), 2, 24)
	for k in n + 1:
		var a := a0 + much * k / n
		pts.append(c + Vector3(sin(a) * r, 0.0, cos(a) * r))


func _grip_at(h: SliceHero) -> Vector3:
	return h.position + Basis(Vector3.UP, h.facing) * Vector3(-0.28, 1.05, 0.2)


func _post(t: Dictionary) -> Vector3:
	if t.tower >= 0:
		return towers[t.tower].at + Vector3(0, 1.3, 0)
	return stones[t.stone].at + Vector3(0, d.size * 0.42, 0)


func _post_r(t: Dictionary) -> float:
	return 1.5 if t.tower >= 0 else stones[t.stone].r * 0.95


func _big_r() -> float:
	return 0.075 * foe.tall() if is_instance_valid(foe) else 0.6


func _ankle(which: String) -> Vector3:
	return _foot(which) + Vector3(0, 0.055 * foe.tall(), 0)


func _foot(which: String) -> Vector3:
	return foe._joint("DEF-foot." + which)


# ------------------------------------------------------------------ what he does
func tick(dt: float) -> void:
	if lv.mode != "play":
		return
	var h := lv.hero
	if _busy > 0.0:
		_busy -= dt
		if _busy <= 0.0:
			_lift = -1
			h.input_enabled = true
	var near: bool = teams.any(func(t): return t.at.distance_to(h.position) < 60.0) or stones.any(func(q): return q.at.distance_to(h.position) < 60.0)
	visible = near
	for t in teams:
		t.rope.visible = near
		for v in t.men:
			v.visible = near
			v.process_mode = Node.PROCESS_MODE_INHERIT if near else Node.PROCESS_MODE_DISABLED
	if not near:
		return
	_find_him()
	_stones(dt)
	_wind()
	_companies(dt)
	_fall_down(dt)
	_guide.mesh.clear_surfaces()
	if d.kind == "wagon":
		_tick_wagon(dt)
	elif is_instance_valid(foe):
		_tick_bonds(dt)
	if (live() or d.kind == "giant" and is_instance_valid(foe) and not foe.dead) and h.input_enabled and not h.mounted and not h.dead:
		_offer(h)


func _find_him() -> void:
	var b: Node = lv.boss if d.kind == "giant" and is_instance_valid(lv.boss) and lv.boss.has_method("bound_by") else null
	if b == foe:
		return
	foe = b
	if foe:
		foe.works = self
		foe.foot_fell.connect(_trodden)


## His foot comes down on a stone, and it goes over.
func _trodden(at_: Vector3) -> void:
	for q in stones:
		if q.state == "stands" and q.leg == "" and Vector2(q.at.x - at_.x, q.at.z - at_.z).length() < 3.4:
			topple(q, "He has trodden the stone down. It can be heaved up again")


func _press() -> bool:
	return Input.is_action_just_pressed("s_interact")


func _offer(h: SliceHero) -> void:
	var p := h.position
	if hold >= 0:
		_show_way(h)
		for i in stones.size():
			var q: Dictionary = stones[i]
			if q.leg != "" or p.distance_to(q.at) > 2.7:
				continue
			if q.state != "stands":
				break
			if d.kind == "giant" and not wound:
				lv.tip = "First once round his leg, then round the stone"
				return
			if d.kind == "giant" and _foot(leg).distance_to(q.at) > LONG:
				lv.tip = "The rope is too short. Take a stone nearer to him"
				return
			lv.tip = "[s_interact]  Lay the rope round the stone"
			if _press():
				_tie(i, -1)
			return
		if d.kind == "giant" and wound:
			for i in towers.size():
				if towers[i].down == 0.0 and Vector2(p.x - towers[i].at.x, p.z - towers[i].at.z).length() < 4.6:
					if not foe.wants_tower():
						break
					if _foot(leg).distance_to(towers[i].at) > TOWER + 8.0:
						lv.tip = "He is too far from the tower. Let him come nearer"
						return
					lv.tip = "[s_interact]  Lay the rope round the tower"
					if _press():
						_tie(-1, i)
					return
			if p.distance_to(end_of(hold)) < 3.0:
				lv.tip = "[s_interact]  Let them pull"
				if _press():
					_only_hands()
				return
	for i in stones.size():
		var q: Dictionary = stones[i]
		if q.state == "lies" and _by_stone(q, p).distance_to(p) < 1.9 and absf(p.y - q.at.y) < 1.2 and h.mover.grounded():
			lv.tip = "[s_interact]  Heave the stone upright"
			if _press():
				heave(i)
			return
	if hold < 0:
		for i in teams.size():
			if teams[i].state == "lies" and end_of(i).distance_to(p) < 2.4:
				lv.tip = "[s_interact]  Take the end of the rope"
				if _press():
					take_rope(i)
				return


func take_rope(i: int) -> void:
	hold = i
	teams[i].state = "hand"
	_loose()
	lv.audio.play_at("swing2", lv.hero.position, -6.0, 0.7)
	if d.kind == "giant":
		_once("take", "Run once right round the leg he stands on")


func _loose() -> void:
	leg = ""
	turned = 0.0
	wound = false


func drop_rope() -> void:
	if hold >= 0:
		teams[hold].state = "lies"
	hold = -1
	_loose()


## A faint line on the ground from the leg to the nearest stone that stands: there the rope will run.
func _show_way(h: SliceHero) -> void:
	var from := h.position
	var to := Vector3.INF
	if d.kind == "giant" and not wound:
		if not is_instance_valid(foe):
			return
		var f := _foot(_stands())
		var im0: ImmediateMesh = _guide.mesh
		im0.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		var done_ := absf(turned) / ROUND
		for k in 36: # a ring round that foot fills as he runs
			if k % 2 == 0 or k / 36.0 < done_:
				var a := _from + signf(turned if turned != 0.0 else 1.0) * TAU * k / 36.0
				_dash(im0, f, a, TAU / 36.0, 0.19 * foe.tall(), Color(1.0, 0.8, 0.35, 0.9 if k / 36.0 < done_ else 0.35))
		im0.surface_end()
		return
	if d.kind == "giant" and foe.wants_tower():
		for t in towers:
			if t.down == 0.0 and (to == Vector3.INF or t.at.distance_to(from) < to.distance_to(from)):
				to = t.at
	else:
		for q in stones:
			if q.leg == "" and (to == Vector3.INF or q.at.distance_to(from) - (6.0 if q.state == "stands" else 0.0) < to.distance_to(from)):
				to = q.at
	if to == Vector3.INF:
		return
	var a := _foot(leg) if d.kind == "giant" else wagon.global_position
	var im: ImmediateMesh = _guide.mesh
	im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var way := (to - a) * Vector3(1, 0, 1)
	var side := way.normalized().cross(Vector3.UP) * 0.09
	var n := maxi(2, int(way.length() / 0.55))
	for k in n:
		if k % 2:
			continue
		var q := []
		for e in [[k, -1], [k + 1, -1], [k + 1, 1], [k, 1]]:
			var p: Vector3 = a + way * e[0] / n + side * e[1]
			q.append(Vector3(p.x, lv.height_at(p.x, p.z) + 0.1, p.z))
		for e in [0, 1, 2, 0, 2, 3]:
			im.surface_set_color(Color(1.0, 0.8, 0.35, 0.55 + 0.25 * sin(lv.elapsed * 6.0 - k * 0.5)))
			im.surface_add_vertex(q[e])
	im.surface_end()


func _dash(im: ImmediateMesh, c: Vector3, a: float, much: float, r: float, col: Color) -> void:
	var q := []
	for e in [[a, r], [a + much, r], [a + much, r + 0.16], [a, r + 0.16]]:
		var p: Vector3 = c + Vector3(sin(e[0]) * e[1], 0, cos(e[0]) * e[1])
		q.append(Vector3(p.x, lv.height_at(p.x, p.z) + 0.1, p.z))
	for k in [0, 1, 2, 0, 2, 3]:
		im.surface_set_color(col)
		im.surface_add_vertex(q[k])


## The leg he would bind: the nearer one that is still free.
func _stands() -> String:
	if leg != "":
		return leg
	var free := ["L", "R"].filter(func(s): return not foe.bound.has(s))
	if free.is_empty():
		return "L"
	free.sort_custom(func(a, b): return _foot(a).distance_to(lv.hero.position) < _foot(b).distance_to(lv.hero.position))
	return free[0]


## He runs round the leg with the rope in his hand.
func _wind() -> void:
	if hold < 0 or d.kind != "giant" or not is_instance_valid(foe) or wound:
		return
	var h := lv.hero.position
	var s := _stands()
	var f := _foot(s)
	var to := (h - f) * Vector3(1, 0, 1)
	var up: bool = f.y - lv.height_at(f.x, f.z) > 0.17 * foe.tall()
	if up and absf(turned) > 0.6:
		_loose()
		_once("lifted", "He lifted his foot, and the rope slid off. Go round the foot that stands")
		return
	if to.length() > LEG:
		if absf(turned) < 1.0 or to.length() > LEG + 5.0:
			leg = ""
			turned = 0.0
		return
	var a := atan2(to.x, to.z)
	if leg == "":
		leg = s
		turned = 0.0
		_was = a
		_from = a
		return
	turned += angle_difference(_was, a)
	_was = a
	if absf(turned) >= ROUND:
		wound = true
		lv.audio.play_at("click", f, 4.0, 0.5)
		SliceFx.burst(lv, _ankle(leg), "dust", Vector3.UP, 1.4)
		lv.hud.toast("It is round his leg! Now round the tower, where it leans" if foe.wants_tower() else "It is round his leg! Now round a stone that stands")


## No stone: three hundred hands are not enough. It costs a rope's length, and shows why.
func _only_hands() -> void:
	var t: Dictionary = teams[hold]
	t.state = "pull"
	t.leg = leg
	t.t = 0.0
	hold = -1
	_loose()


func _tie(stone: int, tower: int) -> void:
	var t: Dictionary = teams[hold]
	t.state = "tied"
	t.leg = leg
	t.stone = stone
	t.tower = tower
	t.t = 0.0
	hold = -1
	lv.hero.play_action("Rope_Pull", 1.3)
	lv.audio.play_at("slam", _post(t), -6.0, 1.2)
	var l := leg
	_loose()
	if d.kind == "wagon":
		stones[stone].leg = "wagon"
		return
	if stone >= 0:
		stones[stone].leg = l
	foe.bound_by(l, tower >= 0)


## How long a leg holds, and what happens when it does not.
func _tick_bonds(dt: float) -> void:
	for t in teams:
		if t.state == "pull":
			t.t += dt
			t.drag = minf(t.t * 1.6, 4.0)
			if fmod(t.t, 0.3) < dt:
				SliceFx.burst(lv, t.men[0].global_position, "dust", Vector3.UP, 0.8)
			if t.t > 2.4:
				t.state = "lies"
				t.leg = ""
				lv.hud.toast("He drags them along like leaves. The rope needs something that stands fast")
		elif t.state == "tied":
			t.t += dt
			if t.tower >= 0:
				if t.t > 0.9 and towers[t.tower].down == 0.0:
					_pull_down(towers[t.tower])
				continue
			if foe.kneeling():
				continue
			var weak: bool = foe.wants_tower()
			if t.t > (2.2 if weak else HOLDS):
				tear(t)
				lv.hud.toast("One stone no longer holds him. He has to pull down something greater" if weak else "He has torn that leg free. The other rope is still good, take it up again")


func tear(t: Dictionary) -> void:
	if t.stone >= 0:
		stones[t.stone].leg = ""
		topple(stones[t.stone])
	if is_instance_valid(foe):
		foe.bound.erase(t.leg)
	t.state = "lies"
	t.leg = ""
	t.stone = -1
	t.tower = -1


## He is on his feet again: every rope lies ready.
func let_go() -> void:
	for t in teams:
		if t.state == "tied":
			tear(t)
	for t in towers: # never a dead end: the ropes pull it upright again
		if t.down >= 1.0:
			t.rising = true


# ------------------------------------------------------------------ the war towers
func _tower(s: Array) -> void:
	var n := Node3D.new()
	add_child(n)
	var at_ := lv.ground(s)
	var m := SliceMason.new()
	const H := 11.0
	for x in [-1, 1]:
		for z in [-1, 1]:
			m.bar("wood", Vector3(x * 1.5, -0.5, z * 1.5), Vector3(x * 1.15, H, z * 1.15), 0.17, 6)
	for y in [0.4, 3.4, 6.4, 9.4]:
		var w: float = lerpf(1.5, 1.15, y / H)
		for q in [[-1, -1, 1, -1], [1, -1, 1, 1], [1, 1, -1, 1], [-1, 1, -1, -1]]:
			m.bar("wood", Vector3(q[0] * w, y, q[1] * w), Vector3(q[2] * w, y, q[3] * w), 0.12, 5)
			if y < 9.0:
				var v: float = lerpf(1.5, 1.15, (y + 3.0) / H)
				m.bar("wood", Vector3(q[0] * w, y, q[1] * w), Vector3(q[2] * v, y + 3.0, q[3] * v), 0.08, 5)
		m.box("wood", Vector3(0, y, 0), Vector3(w * 2.0, 0.12, w * 2.0))
	for q in [[0, 1], [PI * 0.5, 1], [PI, 1], [-PI * 0.5, 0.6]]: # hides and shields against arrows
		var b := Basis(Vector3.UP, q[0])
		m.at = Transform3D(b, Vector3.ZERO)
		m.box("red", Vector3(0, 6.6, 1.36), Vector3(2.1, 2.5 * q[1], 0.08), 0.05)
		m.box("ash", Vector3(0, 9.6, 1.24), Vector3(2.3, 1.2 * q[1], 0.12))
		for k in 3:
			m.turned("bronze", Vector3(-0.7 + k * 0.7, 10.1, 1.3), [[0.24, 0.0], [0.0, 0.1]], 10)
	m.at = Transform3D()
	m.box("wood", Vector3(0, H, 0), Vector3(3.0, 0.16, 3.0))
	m.turned("gold", Vector3(0, H + 0.1, 0), [[0.12, 0.0], [0.09, 1.0], [0.24, 1.15], [0.0, 1.8]], 8)
	m.put(n)
	n.global_position = at_
	var lean := deg_to_rad(s[2]) if s.size() > 2 else 0.0
	towers.append({"node": n, "at": at_, "yaw": lean, "down": 0.0, "to": lean, "box": lv.world.add_box(Vector2(at_.x, at_.z), Vector2(1.5, 1.5), 0.0, at_.y - 0.3, at_.y + H)})
	_lean(towers[-1])


func _lean(t: Dictionary) -> void:
	var ax := Vector3(cos(t.to), 0, -sin(t.to))
	t.node.global_basis = Basis(ax, 0.08 + t.down * 1.42)


func _pull_down(t: Dictionary) -> void:
	t.down = 0.001
	t.t = 0.0
	var w: Vector3 = foe.position - t.at
	t.to = atan2(w.x, w.z)
	t.box.y1 = t.box.y0
	lv.world.moved(t.box)
	lv.audio.play_at("roar", foe.position, 2.0, 0.45)
	lv.kick(0.5)


func _fall_down(dt: float) -> void:
	for t in towers:
		if t.get("rising", false):
			t.down = maxf(0.0, t.down - dt / 5.0)
			_lean(t)
			if t.down == 0.0:
				t.rising = false
				t.box.y1 = t.at.y + 11.0
				lv.world.moved(t.box)
				_once("tower", "They have pulled the war tower upright again")
			continue
		if t.down <= 0.0 or t.down >= 1.0:
			continue
		t.t += dt
		t.down = minf(1.0, pow(t.t / 1.5, 2.4) + 0.001)
		_lean(t)
		if t.down >= 1.0:
			var w := Vector3(sin(t.to), 0, cos(t.to))
			for k in 5:
				SliceFx.burst(lv, t.at + w * (2.0 + k * 2.0) + Vector3(0, 0.4, 0), "dust", Vector3.UP, 3.0)
			lv.ground_impact(t.at + w * 9.0, 3.0)
			lv.audio.play_at("slam", t.at + w * 8.0, 6.0, 0.5)
			lv.kick(1.0)
			if is_instance_valid(foe):
				foe.struck_down()


# ------------------------------------------------------------------ the wagon that rolls back
func _wagon() -> void:
	wagon = Node3D.new()
	add_child(wagon)
	wagon.top_level = true
	var m := SliceMason.new()
	m.box("wood", Vector3(0, 0.62, 0), Vector3(1.7, 0.14, 2.9))
	for x in [-1, 1]:
		m.box("wood", Vector3(x * 0.82, 0.74, 0), Vector3(0.08, 0.5, 2.8))
		for z in [-0.95, 0.95]:
			m.at = Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3(x * 1.0, 0.55, z))
			m.ring("wood", Vector3.ZERO, 0.48, 0.07, 16)
			m.turned("bronze", Vector3(0, -0.12, 0), [[0.12, 0.0], [0.12, 0.24], [0.0, 0.26]], 8)
			m.at = Transform3D()
			for k in 4:
				var a := PI * k / 4.0
				var o := Vector3(0, sin(a), cos(a)) * 0.46
				m.bar("wood", Vector3(x * 1.0, 0.55, z) - o, Vector3(x * 1.0, 0.55, z) + o, 0.03, 4)
	for k in 9: # coils of rope for the plain
		var c := Vector3(-0.42 + 0.42 * (k % 3), 0.86 + 0.2 * (k / 9), -0.95 + 0.95 * (k / 3))
		m.ring("pale", c, 0.17, 0.09, 12)
		m.ring("pale", c + Vector3(0, 0.17, 0), 0.16, 0.09, 12)
	m.put(wagon)
	_place_wagon()


func _place_wagon() -> void:
	var a := lv.ground(d.from)
	var b := lv.ground(d.to)
	var p := a.lerp(b, _roll)
	p.y = lv.height_at(p.x, p.z)
	var w := (a - b).normalized()
	var up := lv.world.grad(p.x, p.z)
	var n := Vector3(-up.x, 1, -up.y).normalized()
	wagon.global_transform = Transform3D(Basis(n.cross(w).normalized(), n, n.cross(w).normalized().cross(n)).orthonormalized(), p)


func _tick_wagon(dt: float) -> void:
	var t: Dictionary = teams[0]
	if on:
		return
	var held: bool = t.state == "tied"
	var go := lv.story.holds(d.when)
	if not held and go: # it goes back and forth: they win a metre and lose two
		var speed := 0.05 * (0.55 + sin(lv.elapsed * 1.3))
		_roll = clampf(_roll + speed * dt, 0.0, 1.0)
		if _roll >= 0.96:
			_roll = 0.96
		t.drag = _roll * 5.0
		if fmod(lv.elapsed, 1.1) < dt:
			SliceFx.burst(lv, wagon.global_position, "dust", Vector3.UP, 0.7)
	_place_wagon()
	if held:
		t.t += dt
		if t.t > 1.2:
			for v in t.men:
				v.gesture("Cheer")
			lv.hud.say("Nala", "Look at that. One stone, and it does the work of all of us.", 5.0)
			finish()


# ------------------------------------------------------------------ words, falls, the save
func _once(what: String, words: String) -> void:
	if not _said.has(what):
		_said[what] = true
		lv.hud.toast(words)


func again() -> void:
	if _busy > 0.0:
		_busy = 0.0
		lv.hero.input_enabled = true
	if on:
		return
	drop_rope()
	foe = null
	for t in teams:
		t.state = "lies"
		t.leg = ""
		t.stone = -1
		t.tower = -1
		t.drag = 0.0
	for q in stones:
		q.leg = ""
		q.state = "lies"
		q.up = 0.0
		_solid(q)
		_pose(q)
	for t in towers:
		t.rising = false
		t.down = 0.0
		t.to = t.yaw
		t.box.y1 = t.at.y + 11.0
		lv.world.moved(t.box)
		_lean(t)


func recall(m: Dictionary) -> void:
	super(m)
	if on and d.kind == "wagon":
		stones[0].up = 1.0
		stones[0].state = "stands"
		_solid(stones[0])
		_pose(stones[0])
		teams[0].state = "tied"
		teams[0].stone = 0


func sign_at() -> Vector3:
	if hold >= 0 or stones.is_empty():
		return stones[0].at if not stones.is_empty() else global_position
	return stones[0].at if stones[0].state == "lies" else end_of(0)
