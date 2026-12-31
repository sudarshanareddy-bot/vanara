extends SliceExtra
## What lives in the dark. In the light of the small sun (or of a ray) it turns to stone: it does not move, it cannot
## be hurt, and one can stand on it. The packs of a level (guards of the kinds in "kinds") obey this too, and whoever
## the flying sun has passed over is dazed for a moment when the stone lets go of him.
##   walls: {"id", "at": [x, z] foot of the wall, "yaw": where the wall looks, "low", "high": metres, "zone": [x, z, r]}
##   walkers: {"id", "at", "loop": [[x, z], ...] his round, "pace", "when": facts (before that he is not there), "plate": [x, z, half], "opens": flag
##            raised while he stands on it as stone, "turns": [mirrors of long_ray.gd that he turns to the wall when they shine]}
##   lures: {"id", "at": [x, z], "zone": [x, z, r], "plate": [x, z, half], "opens": flag}

const DOWN := 2.3 ## metres a second on a wall
const RUN := 4.5
const Flag := preload("res://slice/extras/flag.gd")
var _stone: StandardMaterial3D
var beasts: Array = [] ## {d (its lines), kind: wall or lure, body, at, s, box, still, rest, k}
var _pack := {} ## demon -> {was, dazed}
var _clang := 0.0


func first() -> Dictionary:
	return {"walls": [], "lures": [], "walkers": [], "kinds": ["ghoul"]}


func begin() -> void:
	_stone = StandardMaterial3D.new()
	_stone.albedo_color = Color(0.50, 0.47, 0.43)
	_stone.albedo_texture = SliceRakshasa.noise()
	_stone.uv1_triplanar = true
	_stone.uv1_scale = Vector3.ONE * 0.8
	_stone.roughness = 0.9
	_stone.rim_enabled = true
	_stone.rim = 0.3
	for q: Dictionary in d.walls:
		_beast(q, "wall", 1.35)
	for q: Dictionary in d.lures:
		_beast(q, "lure", 1.75)
	for q: Dictionary in d.walkers:
		_beast(q, "walk", float(q.get("big", 1.6)))
	var sun := other("small_sun")
	if sun:
		sun.passed.connect(_touched)


func _beast(q: Dictionary, kind: String, big: float) -> void:
	var b := SliceDemon.new()
	add_child(b)
	b.top_level = true
	if kind == "wall":
		b.set_meta("hangs", true) # he clings to the rock
	b.setup(lv, "ghoul")
	b.model.scale *= big
	b.state = "dormant"
	b.visible = true
	var at := lv.ground(q.at)
	var box := lv.world.add_box(Vector2(at.x, at.z), Vector2(0.95, 0.95), deg_to_rad(float(q.get("yaw", 0.0))), at.y, at.y + 1.0)
	beasts.append({"d": q, "kind": kind, "body": b, "home": at, "at": at, "s": 0.0, "box": box, "still": false, "rest": 0.0, "k": 0.0})
	_place(beasts[-1])


func light_on(p: Vector3) -> bool:
	return lv.extras.any(func(x: SliceExtra) -> bool: return x.has_method("lit") and x.lit(p))


func struck(h: SliceHero, _c: Dictionary) -> void:
	if _clang > 0.0:
		return
	for who: Node3D in beasts.map(func(b): return b.body) + _pack.keys():
		if is_instance_valid(who) and who.get_meta("stone", false) and h.position.distance_to(who.position) < 2.8:
			_clang = 0.25
			lv.spark(who.position + Vector3(0, 1.3, 0), 0.7)
			lv.audio.play_at("slam", who.position, -10.0, 1.7)
			return


func _turn(b: SliceDemon, yes: bool) -> void:
	if b.get_meta("stone", false) == yes:
		return
	b.set_meta("stone", yes)
	for m in b.meshes:
		m.material_override = _stone if yes else null
	b.anim.speed_scale = 0.0 if yes else 1.0
	if b.eye_light:
		b.eye_light.visible = not yes
	SliceFx.burst(lv, b.global_position + Vector3(0, 0.9, 0), "dust", Vector3.UP, 0.6)
	lv.audio.play_at("slam", b.global_position, -12.0, 1.5 if yes else 1.9)


## A guard of the pack: awake in the dark, stone in the light.
func _packs(dt: float) -> void:
	for one in lv.demons:
		if not is_instance_valid(one):
			continue
		var x: SliceDemon = one
		if x.dead or not x.kind in d.kinds or x.group == "boss":
			continue
		var there := light_on(x.position)
		if there and not _pack.has(x) and not x.state in ["dormant", "emerge", "launched", "leap"]:
			x._leave_ground_marks()
			x.stop_action()
			_pack[x] = {"was": "guard" if x.unaware() else "chase", "daze": 0.0}
			x.state = "dormant"
			_turn(x, true)
		elif _pack.has(x):
			var q: Dictionary = _pack[x]
			if there:
				q.since = 0.0
				continue
			q.since = float(q.get("since", 0.0)) + dt
			if q.since > 0.35: # a flicker of light at the edge does not shake him awake
				_pack.erase(x)
				_turn(x, false)
				x._set_state(q.was)
				x.cd = 0.9
				if q.daze > 0.0:
					x.daze(2.6)
	for x in _pack.keys():
		if not is_instance_valid(x):
			_pack.erase(x)


func _touched(from: Vector3, to: Vector3) -> void:
	for x in lv.demons:
		if is_instance_valid(x) and not x.dead and x.kind in d.kinds:
			var p: Vector3 = x.position + Vector3(0, 1.2, 0)
			if Geometry3D.get_closest_point_to_segment(p, from, to).distance_to(p) < 2.2:
				if _pack.has(x):
					_pack[x].daze = 1.0


func tick(dt: float) -> void:
	_clang = maxf(_clang - dt, 0.0)
	_packs(dt)
	for b in beasts:
		if b.d.has("when"):
			var here: bool = lv.story.holds(b.d.when)
			b.body.visible = here
			if not here:
				b.box.y1 = b.box.y0 - 30.0
				continue
		b.rest = maxf(b.rest - dt, 0.0)
		var still: bool = light_on(b.at)
		b.still = still
		_turn(b.body, still)
		if not still:
			if b.kind == "wall":
				_crawl(b, dt)
			elif b.kind == "walk":
				_round(b, dt)
			else:
				_hunt(b, dt)
		_place(b)
		if b.d.has("plate"):
			var pl: Array = b.d.plate
			var on_it: bool = still and absf(b.at.x - pl[0]) < pl[2] and absf(b.at.z - pl[1]) < pl[2]
			Flag.raise(lv, b.d.opens, on_it)


func _near(b: Dictionary) -> bool:
	var z: Array = b.d.zone
	var h := lv.hero.position
	return not lv.hero.dead and Vector2(h.x - z[0], h.z - z[1]).length() < z[2] and absf(h.y - b.home.y) < 5.0


func _swipe(b: Dictionary) -> void:
	var h := lv.hero
	b.rest = 2.6
	b.body.play_action("Zombie_Scratch", 1.4, 0.08)
	if h.take_hit(9.0, b.at):
		h.knock((h.position - b.at) * Vector3(1, 0, 1))
	lv.audio.play_at("growl0", b.at, -3.0, 0.8)


## Down the wall towards him, and up again when nobody is there. s: metres below its place at the top.
func _crawl(b: Dictionary, dt: float) -> void:
	var long: float = float(b.d.high) - float(b.d.low)
	var down: bool = _near(b) and b.rest <= 0.0 and lv.hero.position.y < b.home.y + float(b.d.high) - 1.5
	b.s = move_toward(b.s, long if down else 0.0, DOWN * dt * (1.0 if down else 1.5))
	b.body.play_clip("Climb_Wall", 0.15, 1.3)
	b.body.anim.speed_scale = 1.0 if b.s > 0.02 and b.s < long - 0.02 else 0.15
	if down and b.s > long - 0.1 and lv.hero.position.distance_to(b.at) < 2.7:
		_swipe(b)


func _hunt(b: Dictionary, dt: float) -> void:
	var to: Vector3 = b.home
	if _near(b) and b.rest <= 0.0:
		to = lv.hero.position
	var way: Vector3 = (to - b.at) * Vector3(1, 0, 1)
	var halls := other("halls")
	if way.length() > (1.6 if to != b.home else 0.3):
		var p: Vector3 = b.at + way.normalized() * minf(RUN * dt, way.length())
		var hit := lv.world.collide(Vector3(p.x, b.at.y, p.z), 0.8)
		if hit.box == b.box or hit.n == Vector3.ZERO:
			pass
		else:
			p = hit.p
		if halls == null or halls.floor_near(Vector2(p.x, p.z)).x < -0.8 and not halls.d.pits.any(func(q): return halls.off(q, Vector2(p.x, p.z)) < 1.0):
			b.at = Vector3(p.x, lv.height_at(p.x, p.z), p.z)
		b.body.facing = lerp_angle(b.body.facing, atan2(way.x, way.z), minf(10.0 * dt, 1.0))
		b.body.play_clip("Jog_Fwd", 0.2, 1.1)
	else:
		b.body.play_clip("Zombie_Idle", 0.25)
		if to != b.home:
			_swipe(b)
	if to != b.home and lv.hero.position.distance_to(b.at) < 1.9 and b.rest <= 0.0:
		_swipe(b)


## On his round, on and on; a mirror that shines draws him from it, and he turns it to the wall. Whoever stands in his way is struck.
func _round(b: Dictionary, dt: float) -> void:
	var body: SliceDemon = b.body
	var to: Vector3 = lv.ground(b.d.loop[int(b.k)])
	var ray := other("long_ray")
	var near := 0.35
	var shut: Dictionary = {}
	for m in b.d.get("turns", []):
		if ray and int(b.k) == 0 and ray.piece(m) in ray.reached and not b.get("been", false): # once in each round
			shut = ray.piece(m)
			to = shut.node.global_position
			near = 1.9
	if b.rest > 1.6:
		return
	var way: Vector3 = (to - b.at) * Vector3(1, 0, 1)
	if way.length() < near:
		if not shut.is_empty():
			b.been = true
			b.rest = 2.4
			body.play_action("Zombie_Scratch", 1.2, 0.1)
			ray.turn(shut.id, int(shut.d.get("dark", 0)))
		else:
			b.k = (int(b.k) + 1) % b.d.loop.size()
			if int(b.k) == 1:
				b.been = false
		return
	var pace: float = b.d.get("pace", 1.7)
	b.at += way.normalized() * minf(pace * dt, way.length())
	b.at.y = lv.height_at(b.at.x, b.at.z)
	body.facing = lerp_angle(body.facing, atan2(way.x, way.z), minf(5.0 * dt, 1.0))
	body.play_clip("Zombie_Walk_Fwd", 0.25, pace / 1.3)
	if b.rest <= 0.0 and not lv.hero.dead and absf(lv.hero.position.y - b.at.y) < 1.5 and lv.hero.position.distance_to(b.at) < 1.9:
		_swipe(b)


func _place(b: Dictionary) -> void:
	var body: SliceDemon = b.body
	if b.kind == "wall":
		var yaw := deg_to_rad(float(b.d.yaw))
		b.at = b.home + Vector3(0, float(b.d.high) - b.s, 0)
		body.global_position = b.at
		body.facing = yaw + PI
		body.global_rotation = Vector3(0, yaw + PI, 0)
		# he hangs head down, his back to the hall
		body.model.rotation = Vector3(0, 0, PI)
		body.model.position = Vector3(0, 1.3, 0)
	else:
		body.global_position = b.at
		body.rotation.y = body.facing
	b.box.c = Vector2(b.at.x, b.at.z)
	b.box.y0 = b.at.y - 0.2
	b.box.y1 = b.at.y + 1.25 if b.still else b.box.y0 - 30.0
	lv.world.moved(b.box)


func again() -> void:
	for b in beasts:
		b.at = b.home
		b.s = 0.0


func stands_open() -> void: # the one on the wall, where it helps him
	for b in beasts:
		if b.kind == "wall":
			b.box.y0 = b.home.y
			b.box.y1 = b.home.y + 3.4
