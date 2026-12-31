extends SliceExtra
## Three ways up a cliff, and his choice (The Far Shore). Each is held by rakshasas. The way he takes is his; his friends take
## the other two and get no farther than the middle until he is up: then they are through as well.
##   "ways": [{"id", "name", "at": [x, z] its foot, "top": [x, z], "r", "guards": [[kind, x, z], ...], "who": who goes there else, "tells": words when he takes it}]
##   "when" facts; "edge" z behind which he is up. Opens its step when the guards of one way are beaten and he stands above.

var _foes := {} ## way -> demons
var _mine := ""
var _live := false
var _astray := false
var _folk: Array = []


func first() -> Dictionary:
	return {"ways": [], "when": [], "edge": 170.0}


func _way(name_: String) -> Dictionary:
	for w in d.ways:
		if w.id == name_:
			return w
	return {}


func _left(name_: String) -> Array:
	return _foes.get(name_, []).filter(func(x): return is_instance_valid(x) and not x.dead)


func sign_at() -> Vector3:
	var h := lv.hero
	if _mine == "":
		var best: Dictionary = d.ways[0]
		for w in d.ways:
			if Vector2(w.at[0] - h.position.x, w.at[1] - h.position.z).length() < Vector2(best.at[0] - h.position.x, best.at[1] - h.position.z).length():
				best = w
		return lv.ground(best.at) + Vector3(0, 2.0, 0)
	var left := _left(_mine)
	var way := _way(_mine)
	var foot := Vector2(way.at[0], way.at[1])
	var here := Vector2(h.position.x, h.position.z)
	var off := here.distance_to(Geometry2D.get_closest_point_to_segment(here, foot, Vector2(way.top[0], way.top[1])))
	if off > 5.0 and h.position.z < d.edge and (left.is_empty() or left.all(func(x): return x.position.y > h.position.y + 3.0)):
		_astray = true # he stands under the rock beside it: back to its foot first
	elif here.distance_to(foot) < 1.8 or h.position.z > d.edge:
		_astray = false
	if _astray:
		return lv.ground(way.at) + Vector3(0, 2.0, 0)
	if not left.is_empty(): # whoever of them stands nearest
		left.sort_custom(func(a, b): return a.position.distance_to(h.position) < b.position.distance_to(h.position))
		return left[0].position + Vector3(0, 2.4, 0)
	return lv.ground(_way(_mine).top) + Vector3(0, 2.0, 0)


func offers() -> String:
	return "three ways" if _live and not on else ""


func _begin() -> void:
	_live = true
	for w in d.ways:
		_foes[w.id] = []
		for g in w.guards:
			_foes[w.id].append(lv._spawn(SlicePlan.rakshasa(g[0]), Vector3(g[1], 0, g[2]), id + "_" + w.id))


func tick(dt: float) -> void:
	if on:
		return
	if not lv.story.holds(d.when):
		return
	if not _live:
		_begin()
	var h := lv.hero
	var p := Vector2(h.position.x, h.position.z)
	for w in d.ways: # the last way he sets foot on counts
		if w.id != _mine and p.distance_to(Vector2(w.at[0], w.at[1])) < float(w.get("r", 6.0)):
			_take(w)
	if _mine == "":
		if lv.guide:
			lv.guide.steps(["Choose a way up the cliff: " + ", ".join(d.ways.map(func(w): return w.name))], 0)
		return
	_climb(dt)
	var left := _left(_mine).size()
	var up: bool = h.position.z > d.edge
	if lv.guide:
		lv.guide.steps([_way(_mine).get("how", "Fight your way up"), "Beat all who hold this way"], 1 if up else 0)
	lv.hud.objective("Clear %s and reach the top    %d left" % [_way(_mine).name, left] if left > 0 else "Go up to the top of the cliff")
	if up and left == 0:
		for w in d.ways:
			for f in _left(w.id):
				lv.demons.erase(f)
				f.queue_free()
		lv.hud.toast("The other two ways are open as well")
		_gone()
		finish()


func _take(w: Dictionary) -> void:
	_mine = w.id
	lv.hud.toast(w.get("tells", ""))
	_gone()
	for o in d.ways:
		if o.id == _mine:
			continue
		for i in o.who.size():
			var pp: Dictionary = SliceStory.read("people").get(o.who[i], {"look": "runner"})
			var v := SliceVanara.new()
			v.set_meta("who", o.who[i])
			lv.add_child(v)
			v.setup(pp.look, Color(pp.get("tint", "ffffff")))
			var at: Vector3 = lv.ground([o.at[0] + (i - 0.5) * 1.8, o.at[1] - 1.0 - i])
			v.position = at
			var to: Vector3 = lv.ground(o.top) - at
			v.rotation.y = atan2(to.x, to.z)
			_folk.append({"v": v, "t": randf() * 2.0})


## They wait with raised weapons at the foot of theirs, and shout.
func _climb(dt: float) -> void:
	for q in _folk:
		q.t -= dt
		if q.t <= 0.0:
			q.t = randf_range(3.0, 6.0)
			q.v.play_clip("Cheer" if randf() < 0.5 else "Idle", 0.3)


func _gone() -> void:
	for q in _folk:
		if is_instance_valid(q.v):
			q.v.queue_free()
	_folk.clear()


func again() -> void:
	_gone()
	_mine = ""


func solved() -> void:
	_gone()


func recall(m: Dictionary) -> void:
	super(m)
	for k in _foes:
		for f in _left(k):
			lv.demons.erase(f)
			f.queue_free()
	_foes.clear()
	_live = false
	again()
