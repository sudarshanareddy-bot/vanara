extends SliceExtra
## His people come after him along one way, in a line, as people do who are afraid of the dark: they walk where there
## is light, and feel their way slowly where there is none. They step on a row of stone lotuses only when they can see
## all of it. "way": [x, z] points, and between two of them {"row": number} or {"stop": flag, "says": [who, words]};
## {"flag": name} is raised once the last of them has come past it.

const Flag := preload("res://slice/extras/flag.gd")
const LEAD := 2.6 ## metres behind him the first one walks,
const APART := 1.55 ## and between one and the next
const LIGHT := 4.2 ## metres a second where they see
const DARK := 1.5
const LAME := 3.3 ## as fast as a stick and one good leg can go: the line goes no faster than its last

var folk: Array = [] ## {who, fig, s, side}
var _pts := PackedVector3Array()
var _at: PackedFloat32Array ## metres from the start to each point
var _bars: Array = [] ## {from, to, row / stop / flag, says, said}
var _tap := 0.0
var waits := "" ## what they wait for now: "" (nothing), "row", "stop"
var _wait_t := 0.0


func first() -> Dictionary:
	return {"who": ["jambavan", "nila", "hanuman", "laghu"], "way": [], "when": [], "says": {}}


func begin() -> void:
	var sum := 0.0
	var open_ := {}
	for q in d.way:
		if q is Dictionary:
			open_ = q.duplicate()
			open_.from = sum
			open_.to = sum
			_bars.append(open_)
			continue
		var p := lv.ground(q)
		if q.size() > 2:
			p.y = q[2]
		if not _pts.is_empty():
			sum += Vector2(p.x - _pts[-1].x, p.z - _pts[-1].z).length()
		_pts.append(p)
		_at.append(sum)
		if not open_.is_empty() and open_.has("row") and open_.to == open_.from and sum > open_.from:
			open_.to = sum
			open_ = {}
	for i in d.who.size():
		var f := SliceVanara.new()
		var man: Dictionary = SliceStory.read("people").get(d.who[i], {})
		f.set_meta("who", d.who[i])
		add_child(f)
		f.top_level = true
		f.setup(man.get("look", "runner"), Color(man.get("tint", "ffffff")))
		folk.append({"who": d.who[i], "fig": f, "s": maxf(1.0, (d.who.size() - i) * APART), "side": -0.35 if i % 2 else 0.35, "v": 0.0})
		if d.who[i] == "laghu":
			_stick(f)
	_stand()


## Laghu's stick, in his right hand.
func _stick(f: SliceVanara) -> void:
	var n := Node3D.new()
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.028
	c.bottom_radius = 0.02
	c.height = 1.45
	m.mesh = c
	var w := StandardMaterial3D.new()
	w.albedo_color = Color(0.36, 0.24, 0.13)
	m.material_override = w
	m.position.y = -0.35
	n.add_child(m)
	n.top_level = true
	f.add_child(n)
	f.set_meta("stick", n)


func spot(s: float) -> Vector3:
	for i in _at.size() - 1:
		if s <= _at[i + 1] or i == _at.size() - 2:
			return _pts[i].lerp(_pts[i + 1], clampf((s - _at[i]) / maxf(_at[i + 1] - _at[i], 0.01), 0.0, 1.0))
	return _pts[0]


## How far along the way he is.
func along(p: Vector3) -> float:
	var best := INF
	var out := 0.0
	for i in _pts.size() - 1:
		var q := Geometry3D.get_closest_point_to_segment(p, _pts[i], _pts[i + 1])
		var far := q.distance_to(p)
		if far < best - 0.01:
			best = far
			out = _at[i] + Vector2(q.x - _pts[i].x, q.z - _pts[i].z).length()
	return out


func _lit(p: Vector3) -> bool:
	return lv.extras.any(func(x: SliceExtra) -> bool: return x.has_method("lit") and x.lit(p, 0.8))


func _row(i: int) -> Array:
	var sun := other("small_sun")
	return sun.rows[i] if sun and i < sun.rows.size() else []


func moving() -> bool:
	return d.when.is_empty() or lv.story.holds(d.when)


func last() -> float:
	return folk[-1].s


func tick(dt: float) -> void:
	waits = ""
	var lead := along(lv.hero.position)
	var want := along(lv.hero.position) - LEAD if moving() else 0.0
	for i in folk.size():
		var f: Dictionary = folk[i]
		var here: Vector3 = spot(f.s)
		var goal := minf(want - i * APART, folk[i - 1].s - APART * 0.85 if i > 0 else INF)
		var pace: float = LIGHT if _lit(here) else DARK
		for b in _bars: # he stands on the lotuses or beyond them: they all come over, past him if need be
			if b.has("row") and lead > b.from + 0.8 and lead < b.to + 14.0 and f.s > b.from - 14.0 and f.s < b.to + 1.0 + (folk.size() - i) * APART:
				goal = maxf(goal, minf(b.to + 1.0 + (folk.size() - i) * APART, folk[i - 1].s - APART * 0.85 if i > 0 else INF))
			elif b.has("flag") and lead > b.from - 1.0 and f.s > b.from - 16.0 and f.s < b.from + 0.6 + (folk.size() - i) * APART: # and nobody stays behind in a doorway
				goal = maxf(goal, minf(b.from + 0.6 + (folk.size() - i) * APART, folk[i - 1].s - APART * 0.85 if i > 0 else INF))
		if goal - f.s > 9.0 and pace == LIGHT:
			pace *= 1.35
		pace = minf(pace, LAME) if f.who == "laghu" else pace
		for b in _bars:
			if b.has("row"):
				var row := _row(b.row)
				if f.s < b.from + 0.05 and goal > b.from - 0.9 - i * APART * 0.8:
					if not row.all(func(l): return l.open > 0.8 and l._lit > 0.2): # they want to see where it ends
						goal = minf(goal, b.from - 0.9 - i * APART * 0.8)
						if i == 0:
							waits = "row"
				elif f.s >= b.from - 0.4 and f.s <= b.to + 0.4:
					for l: StoneLotus in row:
						if Vector2(here.x - l.position.x, here.z - l.position.z).length() < 1.9:
							l.held = 0.3
					goal = maxf(goal, minf(b.to + 1.0 + (folk.size() - i) * APART, folk[i - 1].s - APART * 0.85 if i > 0 else INF)) # nobody stops half-way of his own will
					var on := spot(f.s + 1.0)
					var next := row.filter(func(l): return Vector2(on.x - l.position.x, on.z - l.position.z).length() < 1.7)
					if not next.is_empty() and not next.any(func(l): return l.bears()):
						goal = f.s
			elif b.has("stop") and f.s < b.from + 0.5 and not lv.story.holds(["extra:" + b.stop]) and not (b.has("through") and lv.story.holds(["extra:" + b.through])):
				goal = minf(goal, b.from - i * APART * 0.8)
				if i == 0 and f.s > b.from - 0.4:
					waits = "stop"
		var was: float = f.s
		f.s = clampf(minf(f.s + pace * dt, goal), f.s, _at[-1])
		f.v = lerpf(f.v, (f.s - was) / maxf(dt, 0.001), minf(8.0 * dt, 1.0))
	for b in _bars:
		if b.has("flag") and last() > b.from:
			Flag.raise(lv, b.flag)
	_wait_t = _wait_t + dt if waits == "row" and lv.hero.position.distance_to(folk[0].fig.global_position) < 24.0 else 0.0
	if _wait_t > 2.0 and lv.hud.has_method("say"):
		for b in _bars:
			if b.get("says") and not b.get("told", false) and absf(folk[0].s - b.from) < 4.0:
				b.told = true
				lv.hud.say(SliceStory.read("people")[b.says[0]].name, b.says[1], 4.5)
	_stand(dt)


func _stand(dt := 0.0) -> void:
	for i in folk.size():
		var f: Dictionary = folk[i]
		var fig: SliceVanara = f.fig
		var p := spot(f.s)
		var on := spot(f.s + 0.5) - p
		if on.length() < 0.05:
			on = p - spot(f.s - 0.5)
		on.y = 0.0
		var side: Vector3 = on.normalized().cross(Vector3.UP) * f.side
		var narrow: bool = _bars.any(func(b): return b.has("row") and f.s > b.from - 1.0 and f.s < b.to + 1.0)
		if not narrow:
			p += side
		var by := (p - lv.hero.position) * Vector3(1, 0, 1)
		var past := on.normalized().cross(Vector3.UP)
		if by.length() < 1.3 and absf(p.y - lv.hero.position.y) < 2.0: # round him, not through him
			var away: float = past.dot(by)
			p += past * ((1.0 if away >= 0.0 else -1.0) * minf(sqrt(1.69 - by.length_squared()) * 0.8, 0.5 if narrow else 1.0))
		p.y = lv.world.floor_at(Vector3(p.x, p.y + 1.2, p.z), 0.0, false).y
		for b in _bars: # between two flowers, or a step beside one, the edge of the shaft still carries him
			if b.has("row") and f.s > b.from - 1.5 and f.s < b.to + 1.5:
				p.y = maxf(p.y, float(_row(b.row)[0]._top))
		fig.global_position = Vector3(p.x, lerpf(fig.global_position.y, p.y, 0.4) if dt > 0.0 else p.y, p.z)
		if f.v > 0.3:
			fig.rotation.y = lerp_angle(fig.rotation.y, atan2(on.x, on.z), minf(8.0 * dt, 1.0))
			if f.who == "laghu":
				fig.play_clip("Walk", 0.2, clampf(f.v / 1.9, 0.5, 1.7))
			elif f.v > 3.0:
				fig.play_clip("Jog_Fwd", 0.2, clampf(f.v / 3.8, 0.7, 1.3))
			else:
				fig.play_clip("Walk", 0.2, clampf(f.v / 1.6, 0.4, 1.8))
		else:
			fig.play_clip("Idle", 0.3)
			var h := (lv.hero.position - p) * Vector3(1, 0, 1)
			if h.length() > 1.0:
				fig.rotation.y = lerp_angle(fig.rotation.y, atan2(h.x, h.z), minf(3.0 * dt, 1.0))
		if fig.has_meta("stick"):
			_limp(fig, f.v, dt)


## He leans on the stick at every second step; it is heard behind Angada all through the chapter.
func _limp(fig: SliceVanara, v: float, dt: float) -> void:
	var stick: Node3D = fig.get_meta("stick")
	var hand := fig.skel.find_bone("DEF-hand.R")
	if hand < 0:
		return
	var at: Vector3 = fig.skel.global_transform * fig.skel.get_bone_global_pose(hand).origin
	_tap += dt * v
	var beat := sin(_tap * PI / 0.75)
	stick.global_position = Vector3(at.x, fig.global_position.y + 1.05, at.z)
	stick.global_rotation = Vector3(0.18 * beat * minf(v, 1.0), fig.rotation.y, 0.05)
	fig.model.rotation.z = 0.055 * beat * minf(v, 1.0)
	if v > 0.4 and fposmod(_tap, 1.5) < v * dt:
		lv.audio.play_at("click", fig.global_position, -13.0, 0.45)


func memory() -> Dictionary:
	return {"on": on, "s": folk.map(func(f): return snappedf(f.s, 0.1))}


func recall(m: Dictionary) -> void:
	super.recall(m)
	for i in mini(folk.size(), m.get("s", []).size()):
		folk[i].s = float(m.s[i])
	_stand()
