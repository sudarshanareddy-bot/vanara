extends SliceExtra
## The great task of The Falling Water: with Varuna's walking rain he leads a river down its dead bed to the edge of the
## cliff. The head of the water runs on under his cloud; left alone it stands a while and then sinks back, on cursed earth
## at once, on stone slowly, but never behind the last pool.
##   "ways": [{"id", "way": [[x, z], ...], "after": id of the way it leaves ("" the first), "kind": "stone" or "earth",
##             "ends": true: the ground has swallowed it here}], the water goes into the arm over which he rains
##   "pools": [metres along the main ways, ...] where the water stays for good
##   "dams": [{"way", "at": metres}], trunks that rakshasas have piled up: rain wakes them and they grow apart
##            (three of the trunks then swim on before the head of the water: they strike down whoever stands in the bed, and he can ride them)
##   "weirs": [{"way", "at": metres, "by": id of a water_wheel}]: a stone gate across the bed; the water waits until the wheel has raised it
##   "raids": [{"way", "at": metres, "foes": [[kind, x, z], ...]}]
##   "then": id of the living_wall whose bowls all wake when the river is there

const PACE := 4.6 ## metres a second the head runs on
const NEAR := 9.0 ## so near the cloud must be
const STAYS := {"stone": 12.0, "earth": 2.5}
const SINKS := 1.6
const SINKS_A_METRE := 0.004

var ways := {}
var trail: Array = [] ## ids of the ways the water has taken; the head is on the last of them
var head := 0.0
var _top := INF ## how high the land lies at the spring
var _left := 10.0
var _kept := 0.0 ## the farthest pool he has reached, in metres
var _raided: Array = []
var _due := 0.0
var _life_at := 0.0
var _in_bed := {} ## cell -> metres to the middle of the bed, as far as 11 m
var _logs: Array = [] ## trunks that swim: how far from the spring, how far beside the middle
var _begun := false ## he has led it once: the picture turns downstream ("extra:<id>_led" for the views)
var _wet := {} ## way -> how far its stones are wet


func first() -> Dictionary:
	return {"ways": [], "pools": [0.0], "dams": [], "raids": [], "weirs": [], "then": "", "wide": 5.0, "deep": 1.0}


func shape(w: SliceWorld) -> void:
	for q in d.ways:
		var y := SlicePlan.filled(q, {"id": "", "way": [], "after": "", "kind": "stone", "ends": false})
		y.pts = _soft(y.way)
		y.run = PackedFloat32Array([0.0])
		for i in range(1, y.pts.size()):
			y.run.append(y.run[-1] + y.pts[i].distance_to(y.pts[i - 1]))
		y.long = y.run[-1]
		ways[y.id] = y
	for y in ways.values():
		_bed(w, y)


## The points of a way joined by a smooth curve, a point every metre.
static func _soft(way: Array) -> PackedVector2Array:
	var c := Curve2D.new()
	for i in way.size():
		var p := Vector2(way[i][0], way[i][1])
		var a := Vector2(way[maxi(i - 1, 0)][0], way[maxi(i - 1, 0)][1])
		var b := Vector2(way[mini(i + 1, way.size() - 1)][0], way[mini(i + 1, way.size() - 1)][1])
		var lean := (b - a) * 0.17
		c.add_point(p, -lean, lean)
	c.bake_interval = 1.0
	return c.get_baked_points()


## The bed is dug along a line that sinks a little all the way, so the water lies in it everywhere.
func _bed(w: SliceWorld, y: Dictionary) -> void:
	var half: float = float(d.wide) * 0.5
	var before: float = 0.0 if y.after == "" else ways[y.after].from + ways[y.after].long
	y.from = before
	var lo := Vector2(INF, INF)
	var hi := -lo
	for p in y.pts:
		lo = lo.min(p)
		hi = hi.max(p)
	var row: int = w.wide + 1
	if _top == INF:
		_top = w.height(y.pts[0].x, y.pts[0].y)
	for j in range(maxi(int(lo.y) - 12 - w.z0, 0), mini(int(hi.y) + 13 - w.z0, w.deep)):
		for i in range(maxi(int(lo.x) - 12 - w.x0, 0), mini(int(hi.x) + 13 - w.x0, w.wide)):
			var p := Vector2(w.x0 + i, w.z0 + j)
			var best := INF
			var at := 0
			for q in y.pts.size():
				var off_: float = p.distance_squared_to(y.pts[q])
				if off_ < best:
					best = off_
					at = q
			var off := sqrt(best)
			if off > 11.0:
				continue
			var cell := Vector2i(w.x0 + i, w.z0 + j)
			_in_bed[cell] = minf(_in_bed.get(cell, 99.0), off)
			var rough: float = off + w._edge.get_noise_2d(p.x, p.y) * 0.9
			if rough < half + 3.0:
				var k := j * row + i
				var floor_: float = _floor(y, y.run[at]) + 0.10 * w._edge.get_noise_2d(p.y * 5.0, p.x * 5.0)
				w.heights[k] = minf(w.heights[k], lerpf(w.heights[k], floor_, 1.0 - smoothstep(half - 0.9, half + 2.4, rough)))


func _floor(y: Dictionary, s: float) -> float:
	return _top - float(d.deep) - SINKS_A_METRE * (y.from + s) - (0.0 if y.ends == false else 0.004 * s)


static func gap(y: Dictionary, p: Vector2) -> float:
	var best := INF
	for q in y.pts:
		best = minf(best, q.distance_squared_to(p))
	return sqrt(best)


func keeps_clear(x: float, z: float) -> bool:
	return _in_bed.has(Vector2i(roundi(x), roundi(z)))


func no_grass(x: float, z: float) -> bool:
	return _in_bed.get(Vector2i(roundi(x), roundi(z)), 99.0) < float(d.wide) * 0.5 + 0.2


func begin() -> void:
	for y in ways.values():
		var pts := PackedVector3Array()
		for i in y.pts.size():
			pts.append(Vector3(y.pts[i].x, _floor(y, y.run[i]) + float(d.deep) * 0.45, y.pts[i].y))
		y.at3 = pts
		var low := pts.duplicate()
		for i in low.size():
			low[i] = Vector3(pts[i].x, lv.height_at(pts[i].x, pts[i].z) + 0.05, pts[i].z)
		var bed := MeshInstance3D.new()
		bed.mesh = SliceWater.stream(low, float(d.wide) * 1.6, -0.03, 10, func(x: float, z: float) -> float: return lv.height_at(x, z))
		bed.material_override = SliceWater.bed()
		bed.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bed.set_meta("dressed", true)
		lv.add_child(bed)
		y.bed = bed.material_override
		y.flow = SliceWaterWork.flow(lv, pts, Vector3.RIGHT, float(d.wide) * 1.3, false)
		y.flow.by_hand = true
	trail = [d.ways[0].id]
	_build_dams()


# ------------------------------------------------------------------ dams
func _build_dams() -> void:
	for q in d.dams:
		var y: Dictionary = ways[q.way]
		var at := place(q.way, q.at)
		var on := place(q.way, float(q.at) + 1.0) - at
		on.y = 0.0
		on = on.normalized()
		var side := on.cross(Vector3.UP)
		var n := Node3D.new()
		lv.add_child(n)
		n.global_position = Vector3(at.x, lv.height_at(at.x, at.z), at.z)
		q.node = n
		q.open = false
		q.wet = 0.0
		q.t = 0.0
		q.logs = []
		q.on = on
		q.side = side
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(q.way) + int(q.at)
		for i in 11: # trunks laid across, more of them below than above
			var up := [0, 0, 0, 0, 1, 1, 1, 2, 2, 3, 3][i] as int
			var l := SliceLooseModels.make("log")
			n.add_child(l)
			var fore: float = ([-0.95, -0.32, 0.32, 0.95, -0.62, 0.0, 0.62, -0.3, 0.32, -0.1, 0.25][i])
			l.position = on * fore + Vector3.UP * (0.22 + up * 0.36) + side * rng.randf_range(-0.7, 0.7)
			l.basis = Basis(side, Vector3.UP, side.cross(Vector3.UP)) * Basis(Vector3.UP, rng.randf_range(-0.13, 0.13)) * Basis(Vector3.BACK, rng.randf_range(-0.05, 0.05))
			l.scale = Vector3(rng.randf_range(2.5, 3.1), 1.5, 1.5)
			q.logs.append(l)
		for s in [-1.0, 1.0]:
			for i in 3:
				var b := SliceLooseModels.make("boulder")
				n.add_child(b)
				var at_: Vector3 = side * s * (2.6 + 0.5 * i) + on * rng.randf_range(-0.9, 0.9)
				b.position = at_ + Vector3.UP * (lv.height_at(at.x + at_.x, at.z + at_.z) - n.global_position.y + 0.3)
				b.scale = Vector3.ONE * rng.randf_range(1.0, 1.7)
				b.rotation = Vector3(rng.randf(), rng.randf() * 6.0, rng.randf())
		q.green = SliceVines.new()
		lv.add_child(q.green)
		q.green.tangle(n.global_position + Vector3(0, 0.5, 0), on, side, rng.seed + 1)
		q.box = lv.world.add_box(Vector2(at.x, at.z), Vector2(3.4, 1.2), atan2(on.x, on.z), n.global_position.y - 1.0, n.global_position.y + 1.45)


func _tick_dam(q: Dictionary, cloud: Vector3, dt: float) -> void:
	if q.open:
		return
	if q.t <= 0.0:
		if cloud != Vector3.INF and Vector2(cloud.x - q.node.global_position.x, cloud.z - q.node.global_position.z).length() < 3.6:
			q.wet += dt
		q.green.show_life(clampf(q.wet / 1.6, 0.0, 1.0), 0.0, 0.0)
		if q.wet > 1.6:
			q.t = 0.001
			lv.audio.play_at("slam", q.node.global_position, -2.0, 0.55)
		return
	q.t += dt
	var k: float = smoothstep(0.0, 1.0, q.t)
	for i in q.logs.size(): # the roots push them up and aside, and they roll to the banks
		var l: Node3D = q.logs[i]
		var s := 1.0 if i % 2 == 0 else -1.0
		l.position += (q.side * s * 3.6 + q.on * 0.9 + Vector3.UP * (2.4 - 6.0 * q.t)) * dt * (1.0 if q.t < 0.95 else 0.0)
		var low: float = lv.height_at(q.node.global_position.x + l.position.x, q.node.global_position.z + l.position.z) - q.node.global_position.y + 0.25
		l.position.y = maxf(l.position.y, low)
		if q.t < 0.95:
			l.rotate(q.on, -s * dt * 1.3)
	if q.t > 0.5 and q.box:
		lv.world.boxes.erase(q.box)
		q.box = null
		SliceFx.burst(lv, q.node.global_position + Vector3(0, 0.8, 0), "dust", Vector3.UP, 2.0)
		lv.kick(0.25)
	if k >= 1.0:
		q.open = true
		_launch(q)


# ------------------------------------------------------------------ trunks that swim
func _wheel(name_: String) -> SliceExtra:
	return lv.extras.filter(func(x): return x.id == name_)[0]


## Has the water come so far along this way? The wheels ask it.
func has_come(way: String, s: float) -> bool:
	var i := trail.find(way)
	return i >= 0 and (i < trail.size() - 1 or head >= s)


## Three trunks of an opened dam lie in the bed until the water lifts them.
func _launch(q: Dictionary) -> void:
	for i in 3:
		var n: Node3D = q.logs[[7, 8, 10][i]]
		var l := {"node": n, "s": ways[q.way].from + float(q.at) + 1.6 + i * 2.6, "x": [-0.95, 0.9, 0.0][i], "yaw": 0.0, "y": -INF, "v": 0.0, "t": i * 2.0, "hit": {}, "long": n.scale.x * 1.2}
		var at := _on_main(l.s)
		var foot: Vector3 = at[0] + at[1].cross(Vector3.UP) * l.x
		n.reparent(lv)
		l.basis = Basis().scaled(n.scale)
		l.box = lv.world.add_box(Vector2(foot.x, foot.z), Vector2(l.long, 0.26), 0.0, foot.y - 1.0, foot.y - 0.9)
		_logs.append(l)


## Where the main bed is after s metres from the spring, and which way it goes there.
func _on_main(s: float) -> Array:
	for y in ways.values():
		if not y.ends and s <= y.from + y.long:
			var at := place(y.id, s - y.from)
			var on := place(y.id, minf(s - y.from + 0.6, y.long)) - place(y.id, maxf(s - y.from - 0.6, 0.0))
			on.y = 0.0
			return [at, on.normalized()]
	var last: Dictionary = ways.values().filter(func(q): return not q.ends)[-1]
	return [last.at3[-1], ((last.at3[-1] - last.at3[-2]) * Vector3(1, 0, 1)).normalized()]


func _swim(dt: float) -> void:
	if _logs.is_empty():
		return
	var far := gone_so_far() if not ways[trail[-1]].ends else float(ways[trail[-1]].from)
	var stop := INF
	for q in d.dams:
		if not q.open:
			stop = minf(stop, ways[q.way].from + float(q.at) - 4.6)
	for q in d.weirs:
		if not _wheel(q.by).passes():
			var at: float = ways[q.way].from + float(q.at)
			for l in _logs:
				l.stop = at - 0.6 - l.long if l.s < at else INF
	for l in _logs.duplicate():
		var n: Node3D = l.node
		var floats: bool = far > l.s + 0.6 or on
		var goal: float = minf(minf(far - 0.4 - absf(l.x) * 0.8, stop), l.get("stop", INF)) if not on else INF
		l.v = move_toward(l.v, clampf((goal - l.s) * 1.2, 0.0, PACE * 0.92) if floats else 0.0, dt * 5.0)
		l.s += l.v * dt
		l.erase("stop")
		l.t += dt
		var at := _on_main(l.s)
		var side: Vector3 = at[1].cross(Vector3.UP)
		var p: Vector3 = at[0] + side * (l.x + 0.12 * sin(l.t * 0.9))
		var bed := lv.height_at(p.x, p.z) + 0.24
		var want: float = maxf(p.y + 0.02 + 0.035 * sin(l.t * 2.1), bed) if floats else bed
		var was: Vector3 = n.global_position
		if l.y == -INF:
			l.y = was.y
		l.y = move_toward(l.y, want, dt * 1.6)
		p.y = l.y
		var turn := atan2(-at[1].z, at[1].x) + 0.07 * sin(l.t * 0.7 + l.x)
		if l.has("old"): # from where the roots have thrown it
			p = p.lerp(was, exp(-dt * 6.0)) if was.distance_to(p) > 0.4 else p
		else:
			l.old = n.global_basis.get_rotation_quaternion()
			l.k = 0.0
		l.k = minf(l.k + dt * 0.8, 1.0)
		var to := Quaternion(Vector3.UP, turn) * Quaternion(Vector3.RIGHT, 0.10 * sin(l.t * 1.3))
		n.global_transform = Transform3D(Basis((l.old as Quaternion).slerp(to, smoothstep(0.0, 1.0, l.k))) * l.basis, p)
		var box: SliceWorld.Box = l.box
		var turned: float = angle_difference(box.yaw, turn)
		_ride(l, p - was, turned)
		box.c = Vector2(p.x, p.z)
		box.yaw = turn
		box.y0 = p.y - 0.3
		box.y1 = p.y + 0.29
		lv.world.moved(box)
		if l.v > 1.2:
			for f in lv.demons.duplicate():
				if is_instance_valid(f) and not f.dead and box.local(f.position).abs().x < l.long + 0.4 and box.local(f.position).abs().y < 0.8 and absf(f.position.y - p.y) < 1.2 and l.t - l.hit.get(f.get_instance_id(), -9.0) > 3.0:
					l.hit[f.get_instance_id()] = l.t
					f.take_hit(40.0, was, 2.0, "down")
		if on and l.s > gone_so_far() - 0.3: # over the edge with the river, out of sight in the spray
			lv.world.boxes.erase(box)
			box.y1 = -INF
			box.y0 = -INF
			_logs.erase(l)
			var fall := lv.create_tween()
			fall.tween_property(n, "global_position", p + at[1] * 1.6 - Vector3(0, 12, 0), 1.3).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
			fall.tween_callback(n.queue_free)


## Whoever stands on it goes with it.
func _ride(l: Dictionary, by: Vector3, turned: float) -> void:
	var box: SliceWorld.Box = l.box
	var h := lv.hero
	if h.mover.state != "ground" or absf(h.mover.pos.y - box.y1) > 0.3:
		return
	var q := box.local(h.mover.pos).abs()
	if q.x > box.h.x + 0.1 or q.y > box.h.y + 0.15:
		return
	var off: Vector3 = (h.mover.pos - Vector3(box.c.x, h.mover.pos.y, box.c.y)).rotated(Vector3.UP, turned)
	h.mover.pos = Vector3(box.c.x + by.x, l.node.global_position.y + 0.29, box.c.y + by.z) + off * Vector3(1, 0, 1)
	h.position = h.mover.pos


# ------------------------------------------------------------------ the water
func place(way: String, s: float) -> Vector3:
	var y: Dictionary = ways[way]
	var i := clampi(y.run.bsearch(s) - 1, 0, y.run.size() - 2)
	var k := clampf((s - y.run[i]) / maxf(y.run[i + 1] - y.run[i], 0.001), 0.0, 1.0)
	return (y.at3[i] as Vector3).lerp(y.at3[i + 1], k)


## Metres from the spring on, over all ways it has taken.
func gone_so_far() -> float:
	var sum := head
	for i in trail.size() - 1:
		sum += ways[trail[i]].long
	return sum


func _pool_below() -> float:
	var best := 0.0
	var far := gone_so_far()
	for p in d.pools:
		if float(p) <= far + 0.01:
			best = maxf(best, float(p))
	return best


func tick(dt: float) -> void:
	if on:
		_swim(dt)
		return
	var g := lv.gifts as SlicePowers
	var cloud := g.rain_at() if g else Vector3.INF
	for q in d.dams:
		_tick_dam(q, cloud, dt)
	var y: Dictionary = ways[trail[-1]]
	var at := place(trail[-1], head)
	var led := cloud != Vector3.INF and Vector2(cloud.x - at.x, cloud.z - at.z).length() < NEAR
	var stop: float = y.long
	for q in d.dams:
		if not q.open and q.way == trail[-1] and head <= float(q.at):
			stop = minf(stop, float(q.at) - 1.7)
	for q in d.weirs:
		if q.way == trail[-1] and head <= float(q.at) and not _wheel(q.by).passes():
			stop = minf(stop, float(q.at) - 0.9)
	if led:
		_begun = true
		_left = STAYS[y.kind]
		# it runs towards where the rain is, not past it
		var want := _nearest(y, cloud) + 1.5
		if want > y.long - 4.0: # so near the end it goes by itself
			want = y.long
		if head < stop:
			head = minf(head + minf(PACE * dt, maxf(want - head, 0.0)), stop)
		if head >= y.long - 0.05:
			_go_on(cloud)
	else:
		_left -= dt
		if _left <= 0.0:
			var floor_ := _pool_below()
			if gone_so_far() > floor_ + 0.05:
				head -= SINKS * dt * (2.5 if y.kind == "earth" else 1.0)
				if head <= 0.0 and trail.size() > 1:
					ways[trail[-1]].flow.set_head(-1.0)
					trail.pop_back()
					head = ways[trail[-1]].long - 0.1
				head = maxf(head, 0.0)
	var safe := _pool_below()
	if safe > _kept and lv.hero.mover.state == "ground" and not lv.hero.dead: # the water stays here now: from here he goes on if he falls
		_kept = safe
		lv.checkpoint = lv.hero.position
	y = ways[trail[-1]]
	for i in trail.size():
		var one: Dictionary = ways[trail[i]]
		var far_: float = one.long + 3.0 if i < trail.size() - 1 else head
		one.flow.set_head(far_)
		if far_ > _wet.get(one.id, 0.0):
			_wet[one.id] = far_
			one.bed.set_shader_parameter("wet", far_)
	_swim(dt)
	_due -= dt
	if led and _due <= 0.0:
		_due = 0.10
		var b := SliceBits.of(lv)
		at = place(trail[-1], head)
		b.throw("drop", 5, at + Vector3(0, 0.1, 0), {"spread": 55.0, "speed": [1.0, 3.2], "round": 1.8, "fall": 9.0, "life": [0.3, 0.6], "size": [0.025, 0.06], "colours": [Color(0.82, 0.92, 1.0)]})
		b.throw("puff", 2, at, {"spread": 60.0, "speed": [0.3, 0.9], "round": 1.8, "fall": -0.2, "drag": 1.0, "life": [0.5, 1.0], "size": [0.2, 0.45], "colours": [Color(0.80, 0.86, 0.88, 0.5)]})
	var far := gone_so_far()
	if far > _life_at + 2.0 and y.kind != "earth":
		_life_at = far
		SliceLife.of(lv).wake(place(trail[-1], head), 6.0)
	for i in d.raids.size():
		var r: Dictionary = d.raids[i]
		if not i in _raided and r.way in trail and (trail[-1] != r.way or head >= float(r.at)):
			_raided.append(i)
			for f in r.foes:
				var one := lv._spawn(SlicePlan.rakshasa(f[0]), Vector3(f[1], 0, f[2]), "river")
				one.known = lv.hero.position


## Metres along the way of the point nearest to p.
func _nearest(y: Dictionary, p: Vector3) -> float:
	var best := INF
	var s := 0.0
	for i in y.pts.size():
		var off: float = (y.pts[i] as Vector2).distance_squared_to(Vector2(p.x, p.z))
		if off < best:
			best = off
			s = y.run[i]
	return s


## At the end of a way: into the arm over which he rains, or home.
func _go_on(cloud: Vector3) -> void:
	var y: Dictionary = ways[trail[-1]]
	var next := ways.values().filter(func(q): return q.after == y.id)
	if next.is_empty():
		if not y.ends:
			_home()
		return
	var best: Dictionary = {}
	var least := INF
	for q: Dictionary in next:
		var s := _nearest(q, cloud)
		var off: float = place(q.id, s).distance_to(Vector3(cloud.x, place(q.id, s).y, cloud.z))
		if s > 1.5 and off < least:
			least = off
			best = q
	if not best.is_empty():
		trail.append(best.id)
		head = 0.05


func _home() -> void:
	finish()
	for id_ in trail:
		ways[id_].flow.set_head(ways[id_].long + 3.0)
	for x in lv.extras:
		if x.id == d.then:
			x.all_wakes()


func has_done(part: String) -> bool:
	return part == id + "_led" and _begun and not on or super.has_done(part)


func gift_spots(what: String) -> Array:
	if what != "varuna" or on or lv.gifts.grown("varuna") < 3:
		return []
	return [place(trail[-1], minf(head + 2.0, ways[trail[-1]].long))]


func sign_at() -> Vector3:
	return place(trail[-1], head)


func memory() -> Dictionary:
	return {"on": on, "begun": _begun, "trail": trail, "head": minf(head, 9999.0), "dams": d.dams.map(func(q): return q.open), "logs": _logs.map(func(l): return l.s)}


func recall(m: Dictionary) -> void:
	super.recall(m)
	trail = m.get("trail", trail)
	_begun = m.get("begun", false)
	head = m.get("head", 0.0)
	_life_at = gone_so_far()
	for i in m.get("dams", []).size():
		if m.dams[i] and i < d.dams.size():
			var q: Dictionary = d.dams[i]
			q.open = true
			lv.world.boxes.erase(q.box)
			q.logs.filter(func(l): return not l in [q.logs[7], q.logs[8], q.logs[10]]).map(func(l): l.visible = false)
			_launch(q)
			q.green.show_life(1.0, 0.0, 0.0)
	for i in mini(_logs.size(), m.get("logs", []).size()):
		_logs[i].s = m.logs[i]
	if on:
		for l in _logs: # they are long gone
			l.box.y0 = -INF
			l.box.y1 = -INF
			l.node.queue_free()
		_logs.clear()
		for id_ in trail:
			ways[id_].flow.set_head(ways[id_].long + 3.0)


func report() -> String:
	return "%s at %.1f of %.0f, so far %.0f, stands %.1f s, dams %s, raids %s, cloud %s, logs %s" % [trail, head, ways[trail[-1]].long, gone_so_far(), _left, d.dams.map(func(q): return q.open), _raided, (lv.gifts as SlicePowers).rain_at().snappedf(0.1), _logs.map(func(l): return snappedf(l.s, 0.1))]
