class_name SliceCarry
extends SliceTask
## The step "carry": lift things (E) and bring each to where it belongs. They
## lie at `items` [[x, z], ...]; `to` lists the places [[x, z, height], ...]
## (one place takes any number). what: a name from props.gd. makes:
##   ""       they stay where they were laid
##   "pyre"   a pyre grows out of them
##   "bier"   the pyre of a king, who is laid on it when it stands (no fire yet)
##   "stack"  they lie one on the other at the first of the places
##   "span"   the sea closes over them: `site` [x, z, z, half as wide] is the gap in the road (the
##            same as "gap" of the land), and each stone makes the road one row longer
##   "steps"  each becomes a stone block one can stand on, `height` tall
##   "float"  they are set on the water of the pond beside them and drift away
##   "company" those who wait there take them (a rope: see haulers.gd)
##   "fire"   a great fire is lit
##   "sea"    they are living things: set down in the surf, they swim away (the
##            places are moved to the nearest shallow water)
## fades: a flame that lives only so many seconds once it is lifted; more: when
##   true all of them come from the first of `items`, as many as there are places.
## each: what is said as each is laid down, [who, words] or [who, words, who answers, words].
## rests: a thing that stands ready at the places from the beginning (a nest).
## in_order: the places are open one after the other.

var _things: Array = [] ## SliceLoose.Thing, null once placed
var _slots: Array[Node3D] = []
var _full: Array = [] ## what stands in each place
var placed := 0
var _bier: SliceBier
var _afloat: Array = [] ## [thing, the water it drifts on, when it was set]
var _life := 1.0


func first() -> Dictionary:
	return {"goal": "Bring them together", "items": [], "to": [], "what": "sack", "name": "", "makes": "", "in_order": false, "pace": 0.75, "each": [], "fades": 0.0, "more": false, "raised": 0.0, "rests": "", "faces": [], "site": [], "lost": "It has gone out. Fetch it again"}


func build() -> void:
	super()
	SliceLoose.read()
	if d.more:
		while d.items.size() < d.to.size():
			d.items.append(d.items[0])
		d.items.resize(d.to.size())
	if d.makes == "sea":
		d.to = d.to.map(func(t): return _shallows(t, 0.35))
	d.to = d.to.map(_before_the_stone)
	if d.raised > 0.0: # each waits on a stone, out of the water
		for t in d.items:
			var s := lv.gifts._slab(Vector3(1.15, d.raised + 0.6, 1.15), Color(0.72, 0.7, 0.66))
			add_child(s)
			s.position = _at(t) + Vector3(0, d.raised * 0.5 - 0.3, 0)
			s.rotation.y = t[0]
			lv.world.add_box(Vector2(s.position.x, s.position.z), Vector2(0.55, 0.55), t[0], s.position.y - 1.0, s.position.y + d.raised * 0.5 + 0.3)
	for t in d.to:
		var s := SliceProps.slot(0.85)
		add_child(s)
		s.position = _at(t) + Vector3(0, 0.08, 0)
		_slots.append(s)
		if d.rests != "":
			var bed := SliceProps.make(d.rests)
			add_child(bed)
			bed.position = _at(t)
	_show()


## Where a god's stone stands on that very place, the thing is set down before it, not inside it.
func _before_the_stone(t: Array) -> Array:
	for g: Dictionary in lv.plan.d.tasks:
		if g.type == "gift":
			var stone := Vector2(g.area[0], g.area[1])
			if stone.distance_to(Vector2(t[0], t[1])) < 1.5:
				var p := stone + (Vector2(d.items[0][0], d.items[0][1]) - stone).normalized() * 1.7
				return [p.x, p.y] + t.slice(2)
	return t


## The road, one row longer: from now on it carries whoever walks there.
func _bridge(k: int, still: bool) -> void:
	var s: Array = d.site
	var w := lv.world
	var long: float = (s[2] - s[1]) / d.items.size()
	var from: float = s[1] + long * k
	var top := w.height(s[0], s[1] - 2.0)
	if _sea_floor.is_empty():
		_sea_floor = w.heights.duplicate()
	var row := SliceCauseway.Row.new(lv, s[0], from + long * 0.5, long, s[3], top, still)
	add_child(row)
	_rows.append(row)
	for z in range(floori(from - 1.0), ceili(from + long) + (1 if k + 1 == d.items.size() else 0)):
		for x in range(floori(s[0] - s[3]), ceili(s[0] + s[3]) + 1):
			var at := (z - int(w.z0)) * (w.wide + 1) + x - int(w.x0)
			w.heights[at] = maxf(w.heights[at], top)
	if k + 1 == d.items.size():
		w.country.gap = w.country.gap.filter(func(g): return g[0] != s[1])
	for i in _slots.size():
		_slots[i].position.y = maxf(_slots[i].position.y, top + 0.05)


var _rows: Array = []
var _sea_floor := PackedFloat32Array() ## the ground as it was before the first stone
var _shrine: SliceBuildings


## Four stones are its floor; with the last of them the little temple stands
## again, its door towards `faces`.
func _raise_shrine(stage := 4) -> void:
	var mid := Vector2.ZERO
	for t in d.to:
		mid += Vector2(t[0], t[1]) / d.to.size()
	if d.site:
		mid = Vector2(d.site[0], d.site[1])
	if _shrine:
		_shrine.queue_free()
	_shrine = SliceBuildings.new()
	add_child(_shrine)
	var to := Vector2(d.faces[0], d.faces[1]) - mid if d.faces.size() > 1 else Vector2(0, 1)
	var turn := atan2(to.x, to.y)
	_shrine._raise(lv, "shrine_carved" if stage > 3 else "shrine_%d" % stage, mid, turn, 1.0)
	if stage > 3:
		var lamp := SliceProps.make("diya", true)
		_shrine.add_child(lamp)
		var door := mid + Vector2(sin(turn), cos(turn)) * 1.45
		lamp.position = Vector3(door.x, lv.height_at(mid.x, mid.y) + 0.92, door.y)
	var h := lv.hero
	if h and lv.mode == "play" and Vector2(h.position.x, h.position.z).distance_to(mid) < 2.9: # nobody stands within its walls
		var out := (Vector2(h.position.x, h.position.z) - mid).normalized()
		if out.length() < 0.5:
			out = to.normalized()
		var at := mid + out * 3.5
		h.position = Vector3(at.x, lv.height_at(at.x, at.y), at.y)
	SliceFx.burst(lv, Vector3(mid.x, lv.height_at(mid.x, mid.y) + 1.0, mid.y), "dust", Vector3.UP, 3.0)


func _word() -> String:
	return d.name if d.name != "" else d.what


func start() -> void:
	super()
	placed = 0
	for f in _full:
		if is_instance_valid(f):
			f.queue_free()
	_full.clear()
	_afloat.clear()
	if _bier:
		_bier.queue_free()
		_bier = null
	if _shrine:
		_shrine.queue_free()
		_shrine = null
	for r in _rows:
		r.queue_free()
	_rows.clear()
	if not _sea_floor.is_empty():
		lv.world.heights = _sea_floor
		lv.world.country.gap = lv.world.country.gap.filter(func(g): return g[0] != d.site[1]) + [[d.site[1], d.site[2]]]
		_sea_floor = PackedFloat32Array()
	_things.clear()
	if not done:
		_lay()
	_show()


func _lay() -> void:
	for t in _things:
		if t != null:
			if lv.loose.held == t:
				lv.loose._let_go()
			lv.loose.all.erase(t)
			if is_instance_valid(t.node):
				t.node.queue_free()
	_things.clear()
	for i in range(placed, mini(placed + 1, d.items.size()) if d.more else d.items.size()):
		_things.append(lv.loose.cargo(d.what, _word(), _at(d.items[i]) + Vector3(0, d.raised, 0), float(d.pace)))


func _open(i: int) -> bool:
	return i == placed if d.in_order else d.to.size() == 1 or not i in _full.map(func(f): return f.get_meta("slot"))


func _show() -> void:
	for i in _slots.size():
		_slots[i].visible = d.makes != "fire" and not done and lv.mode == "play" and not waits() and _open(i)


func goals() -> Array:
	if done or waits():
		return []
	if lv.loose.held in _things and lv.loose.held != null:
		return range(d.to.size()).filter(_open).map(func(i): return _at(d.to[i])).slice(0, 2)
	var out := _things.map(func(t): return lv.loose.place_of(t))
	out.sort_custom(func(a, b): return a.distance_squared_to(lv.hero.position) < b.distance_squared_to(lv.hero.position))
	return out.slice(0, 2)


func tick(dt: float) -> bool:
	if done:
		return false
	_show()
	var h := lv.hero
	if not entered:
		if area_dist(h.position) < 5.0 or h.position.distance_to(_at(d.entry)) < 6.0:
			_enter()
		elif not d.main:
			return false
	for s in _slots:
		s.rotate_y(dt * 0.6)
		s.scale = Vector3.ONE * (1.0 + 0.06 * sin(lv.elapsed * 4.0))
	if d.fades > 0.0:
		if lv.loose.held in _things and lv.loose.held != null:
			_life -= dt / float(d.fades)
			_glow(lv.loose.held)
			if _life <= 0.0:
				_life = 1.0
				lv.hud.toast(d.lost)
				_lay()
		else:
			_life = minf(1.0, _life + dt * 0.5)
	for t in _things.duplicate():
		if t == lv.loose.held and lv.loose._lift_t >= 1.0:
			for i in d.to.size():
				if _open(i) and _flat(h.position, _at(d.to[i])) < 1.9:
					lv.tip = "[s_interact]  Set it here"
		elif t.state in ["lies", "rolls"]:
			var p: Vector3 = lv.loose.place_of(t)
			if t.state == "lies" and t.t > 1.0 and p.y < SliceCountry.WATER - 0.4: # washed away
				lv.loose._rest(t, t.home)
			var there := -1 # wider than the button's reach: he sets it down before his feet
			for i in d.to.size():
				if _open(i) and _flat(p, _at(d.to[i])) < 3.0 and (there < 0 or _flat(p, _at(d.to[i])) < _flat(p, _at(d.to[there]))):
					there = i
			if there >= 0 and _flat(p, t.home) > 0.6: # not where it lay from the beginning
				_put(t, there)
	if placed >= d.items.size():
		_finish()
		return false
	if d.more and _things.is_empty():
		_life = 1.0
		_lay()
	lv.hud.objective("%s    %d / %d%s" % [d.goal, placed, d.items.size(), "    Flame %d%%" % int(_life * 100.0) if d.fades > 0.0 else ""])
	return true


## A flame lights the ground round him, less and less as it dies.
func _glow(t: SliceLoose.Thing) -> void:
	for l in t.node.get_children():
		if l is OmniLight3D:
			var k := 0.3 + 0.7 * clampf(_life, 0.0, 1.0)
			l.light_color = Color(1.0, 0.62, 0.28)
			l.omni_range = 11.0 * k
			l.light_energy = 4.5 * k * (1.0 + 0.07 * sin(lv.elapsed * 13.0) + 0.05 * sin(lv.elapsed * 23.0))


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _put(t: Variant, i: int) -> void:
	_things.erase(t)
	lv.loose.all.erase(t)
	t.node.queue_free()
	_stand(i, false)
	placed += 1
	lv.audio.tone("bell", -8.0, 0.9 + placed * 0.06)
	SliceFx.burst(lv, _at(d.to[i]) + Vector3(0, 0.6, 0), "gold", Vector3.UP, 0.8)
	if placed - 1 < d.each.size():
		var l: Array = d.each[placed - 1]
		lv.hud.say(l[0], l[1], 5.0)
		if l.size() > 3: # and what the other answers
			var n := placed
			get_tree().create_timer(5.2, false).timeout.connect(func():
				if placed == n and not done and lv.mode == "play":
					lv.hud.say(l[2], l[3], 5.0))
	lv.progress.want()
	_show()


## How a thing stands once it is in its place.
func _stand(i: int, still := true) -> void:
	var n := Node3D.new()
	n.set_meta("slot", i)
	add_child(n)
	var at := _at(d.to[i])
	var k := _full.size()
	_full.append(n)
	n.position = at
	match d.makes:
		"shrine": # with each stone it grows: foot, walls, roof, tower
			_raise_shrine(clampi(4 * (k + 1) / d.items.size(), 1, 4))
		"span":
			_bridge(k, still)
			n.position = at
		"steps":
			var tall: float = d.to[i][2] if d.to[i].size() > 2 else 0.8
			n.add_child(lv.gifts._slab(Vector3(2.1, tall + 0.8, 2.1), Color(0.8, 0.74, 0.66)))
			n.position.y = maxf(at.y, SliceCountry.WATER - 0.4 if at.y < SliceCountry.WATER else at.y) + tall * 0.5 - 0.4
			lv.world.add_box(Vector2(at.x, at.z), Vector2(1.05, 1.05), 0.0, n.position.y - tall, n.position.y + (tall + 0.8) * 0.5)
		"stack": # stone upon stone, the same that he carried, a little turned as hands lay them
			var stone := SliceProps.make(d.what)
			n.add_child(stone)
			n.position = _at(d.to[0]) + Vector3(0, 0.62 * k, 0)
			n.rotation.y = deg_to_rad([0.0, 7.0, -5.0][k % 3])
			lv.world.add_box(Vector2(n.position.x, n.position.z), Vector2(0.58, 0.48), n.rotation.y, n.position.y - 0.3, n.position.y + 0.62)
		"company":
			pass
		"pyre":
			var log_ := SliceProps.make(d.what)
			n.add_child(log_)
			log_.position.y = 0.1 + 0.3 * (k / 2)
			log_.position.z = 0.35 * (1.0 if k % 2 else -1.0)
			log_.rotation.y = PI / 2 * (k / 2 % 2)
		"bier":
			if _bier == null:
				_bier = SliceBier.new()
				add_child(_bier)
				_bier.position = at
				_bier.rotation.y = deg_to_rad(d.get("turn", 0.0))
			_bier.build_up((k + 1.0) / d.items.size())
			if k + 1 == d.items.size():
				_bier.lay_king(done)
		"float":
			var m := SliceProps.make(d.what)
			n.add_child(m)
			var f := OmniLight3D.new()
			f.light_color = Color(1.0, 0.66, 0.3)
			f.light_energy = 1.6
			f.omni_range = 4.0
			f.position.y = 0.5
			n.add_child(f)
			var near := 0
			for q in lv.plan.ponds.size():
				if Vector2(lv.plan.ponds[q].x - at.x, lv.plan.ponds[q].y - at.z).length() < Vector2(lv.plan.ponds[near].x - at.x, lv.plan.ponds[near].y - at.z).length():
					near = q
			_afloat.append([n, near, lv.elapsed])
			set_process(true)
		"sea":
			var m := SliceProps.make(d.what)
			n.add_child(m)
			_afloat.append([n, -1, lv.elapsed])
			set_process(true)
		"flames":
			var b := SliceProps.make("brazier")
			n.add_child(b)
			var f := SliceFx.fire(0.5)
			f.position.y = 1.1
			n.add_child(f)
		_:
			var m := SliceProps.make(d.what)
			n.add_child(m)
			if d.rests == "sledge": # side by side
				m.position = Vector3((k - (d.items.size() - 1) * 0.5) * 1.22, 0.34, 0)
			elif d.to.size() == 1:
				var a := k * 2.4
				m.position = Vector3(cos(a), 0, sin(a)) * 0.38 * sqrt(float(k)) + Vector3(0, 0.12 * (k / 5), 0)
				m.rotation.y = a


## The lamps go out over the water, slower and slower, one behind the other.
func _process(dt: float) -> void:
	for a in _afloat:
		var n: Node3D = a[0]
		if not is_instance_valid(n):
			continue
		var age: float = lv.elapsed - a[2]
		if a[1] < 0: # it rows out with its flippers, and goes under
			var way := lv.sea.out(n.position.x, n.position.z) if lv.sea else Vector3.BACK
			n.position += way * dt * minf(1.6, 0.3 + age * 0.35) * (0.75 + 0.25 * sin(age * 4.0))
			var on: float = lv.world.height(n.position.x, n.position.z)
			n.position.y = maxf(on, SliceCountry.WATER - 0.22 - maxf(0.0, age - 5.0) * 0.25)
			n.rotation.y = lerp_angle(n.rotation.y, atan2(way.x, way.z), clampf(dt * 1.5, 0.0, 1.0))
			n.rotation.z = 0.08 * sin(age * 4.0)
			n.visible = age < 12.0
			continue
		var p: Vector4 = lv.plan.ponds[a[1]]
		var out := Vector3(p.x - n.position.x, 0, p.y - n.position.z)
		var swim := lv.world.pond_at(n.position.x, n.position.z)
		if out.length() > 0.7 + (_afloat.find(a) % 4) * 0.8:
			n.position += out.normalized().rotated(Vector3.UP, 0.35 * sin(age * 0.23 + _afloat.find(a))) * dt * (0.9 if swim < 0.3 else 0.30)
		var level_ := lv.world.pond_level[a[1]] + 0.02 + 0.015 * sin(lv.elapsed * 1.7 + n.position.x)
		n.position.y = move_toward(n.position.y, level_, dt * 0.8)
		n.rotation.z = 0.05 * sin(lv.elapsed * 1.3 + n.position.z)


func _finish() -> void:
	super()
	_show()
	if d.makes in ["pyre", "fire"]:
		var f := SliceFx.fire(1.9)
		add_child(f)
		f.position = _at(d.to[0]) + Vector3(0, 0.7, 0)
		lv.audio.play_at("ignite", f.position, 0.0, 0.7)


func reset() -> void:
	super()
	if not done:
		_lay()


func memory() -> Dictionary:
	var m := super()
	m.placed = placed
	return m


func recall(s: Dictionary) -> void:
	super(s)
	placed = d.items.size() if done else clampi(int(s.get("placed", 0)), 0, d.items.size())
	for i in placed:
		_stand(mini(i, d.to.size() - 1))
	_lay()
	_show()
