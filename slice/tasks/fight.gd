class_name SliceFight
extends SliceTask
## The task "fight": drive every one of its guards out of the place.


var _came := 0 ## how many lines of "more" have come
var _again := 7.0 ## seconds until those who stand about are sent at him again
var _owed := false ## the guards are still to come


func first() -> Dictionary:
	return {"goal": "Drive the enemies out", "more": [], "top": 0.0, "gold": false, "ledge": 0.0}


## "top": metres (0: none; below 0: a bridge over the sea); they stand on a roof so high above the plain. at: their places, [[x, z], ...] (on the ground below, the house has pushed them aside).
func _raise(some: Array, at: Array) -> void:
	if float(d.top) != 0.0:
		for i in mini(some.size(), at.size()):
			some[i].position = Vector3(at[i][0], d.top, at[i][1])
			some[i].home = some[i].position


## "late": true: they come only when their hour has come, and stand in nobody's way before it. "awake": true: they come for him at once ("awake": 4.5: so many seconds after the level began).
## Ordinary ones fill the band up (ranks.gd, fellows); on a roof there is no room for them.
func _band() -> void:
	if float(d.top) > 0.0 or not d.get("fellows", true):
		return
	for f in SliceRanks.fellows(lv, d.guards.map(func(g): var at: Array = g.beat[0] if not g.get("beat", []).is_empty() else g.at; return [g.kind, Vector3(at[0], 0, at[1])])):
		_guard({"kind": f[0], "at": [f[1].x, f[1].z]})


func start() -> void:
	_came = 0
	_owed = d.get("late", false) and waits()
	if not _owed:
		super()
		_band()
		_raise(foes(), d.guards.map(func(g): return g.at))


## "gold": true: statues that have come alive.
static var _gilt: StandardMaterial3D


func _gild() -> void:
	if _gilt == null:
		_gilt = StandardMaterial3D.new()
		_gilt.albedo_color = Color(0.95, 0.68, 0.24)
		_gilt.metallic = 0.75
		_gilt.roughness = 0.34
		_gilt.rim_enabled = true
		_gilt.rim = 0.4
	for f: SliceDemon in foes():
		if not f.has_meta("gold"):
			f.set_meta("gold", true)
			for m: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
				m.material_override = _gilt


## From afar the middle of their place. In the fight itself no sign stands about: only the nearest is shown when nobody is near him.
func goals() -> Array:
	if done or waits():
		return []
	if not entered:
		return [_at(d.area)]
	var h := lv.hero.position
	var at: Array = foes().filter(func(f): return f.visible).map(func(f): return f.position)
	at.sort_custom(func(a, b): return a.distance_squared_to(h) < b.distance_squared_to(h))
	if at.is_empty():
		return [_at(d.area)] if area_dist(h) > 0.0 else []
	return at.slice(0, 1) if at[0].distance_to(h) > 9.0 else []


func tick(_dt: float) -> bool:
	if done:
		return false
	if d.gold:
		_gild()
	if _owed:
		_owed = false
		super.start()
		_band()
		_raise(foes(), d.guards.map(func(g): return g.at))
		var come: bool = d.get("awake") is bool and d.awake
		for f: SliceDemon in foes(): # nobody stands there all at once: who would be seen comes in from out of the picture
			if come:
				f.known = lv.hero.position
				f.rouse(false)
			if SliceArrive.seen(lv, f.position) and SliceArrive.send(f) and not come:
				f._set_state("return")
	var near := area_dist(lv.hero.position)
	if d.get("awake") is float and lv.elapsed > float(d.awake) and near < 6.0 and not waits():
		d.awake = true
		for f: SliceDemon in foes():
			f.known = lv.hero.position
			f.rouse(false)
	if not entered and near < 6.0:
		_enter()
	for f: SliceDemon in foes(): # who steps back into a gorge does not stand down there unreachable, so that the fight never ends
		if lv.extras.any(func(x): return x.has_method("swallows") and x.swallows(f.position)):
			f.die(Vector3.ZERO)
	for f: SliceDemon in foes(): # a blow has carried him up onto a rock out of reach: after a while he is back where he stood
		var lost: bool = not f.state in ["dormant", "emerge", "guard"] and f.position.y > f.home.y + 4.0 and f.position.y > lv.hero.position.y + 4.0
		f.set_meta("aloft", float(f.get_meta("aloft", 0.0)) + _dt if lost else 0.0)
		if float(f.get_meta("aloft")) > 8.0:
			f.position = f.home
			f.set_meta("aloft", 0.0)
	if float(d.ledge) > 0.0: # so many metres below the ledge he came from: he has fallen, and is out of the fight
		for f: SliceDemon in foes():
			if f.position.y < f.home.y - float(d.ledge):
				f.die(Vector3.ZERO)
	if float(d.top) != 0.0:
		for f: SliceDemon in foes(): # thrown off the roof: he is out of the fight
			if f.position.y < float(d.top) - 2.0:
				f.die(Vector3.ZERO)
	var left := foes().size()
	if entered and _came < d.more.size() and left <= int(d.more[_came][0]): # [how few are left, [[kind, x, z], ...], what is told, share of health given back]
		var m: Array = d.more[_came]
		_came += 1
		var them := _send_wave(m[1])
		_raise(them, m[1].map(func(q): return [q[1], q[2]]))
		for one: SliceDemon in them:
			one.rouse(false) # they come for him, else they would stand far off and he looks for them
		if m.size() > 2:
			lv.hud.toast(m[2])
		if m.size() > 3: # friends bring him something to drink: that share of his health comes back
			lv.hero.hp = minf(lv.hero.max_hp, lv.hero.hp + lv.hero.max_hp * float(m[3]))
		left = foes().size()
	_again -= _dt
	if entered and _came > 0 and near <= 0.0 and _again <= 0.0: # who came for him does not go back to stand guard far off, not even after his fall
		_again = 7.0
		for f: SliceDemon in foes():
			if f.state == "guard":
				f.known = lv.hero.position
				f.rouse(false)
	if entered and left == 0:
		_finish()
		return false
	if near < 14.0:
		lv.hud.objective("%s    %d left" % [d.goal, left] if left > 0 else d.goal)
		return true
	return false
