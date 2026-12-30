extends SliceExtra
## A Stranger in the Palace: three guests, and one of them is a spy. Each works at his place; when nobody watches him he
## goes his own way through the garden. Followed unseen, from the crowns of the trees, each shows one thing. When all is
## seen and said, he can be named.
##   "guests": [{"id", "who": whose body, "name", "at": [x, z], "face": degrees, "clip", "way": [[x, z], ...], "there": clip at its end,
##              "says": [[who, words, secs], ...] when he is spoken to, "named": the same when he is named (none: a scene shows it), "shows": the line on the screen}]
##   "spy": id, "step": the step whose goal follows what is still to do, "proof": facts needed besides, "hint": [who, words]
##   "clay": [words of the talk about the clay], said beside the spy once the proof is there

const PACE := 1.55
const HEAR := 24.0 ## so near Angada must be, or they do not set out
const SEES := 9.0
const WAITS := 7.0 ## seconds at the end of the way

var guests: Array = []
var _lines: Array = [] ## [who, words, secs, node]
var _left := 0.0
var _hint := 0.0
var _hinted := false
var _caught := false


func first() -> Dictionary:
	return {"guests": [], "spy": "", "step": "", "proof": [], "hint": [], "clay": [], "after": []}


func keeps_clear(x: float, z: float) -> bool:
	for g: Dictionary in d.guests:
		var a := Vector2(g.at[0], g.at[1])
		if a.distance_to(Vector2(x, z)) < 3.0:
			return true
		for q: Array in g.way:
			var b := Vector2(q[0], q[1])
			if Geometry2D.get_closest_point_to_segment(Vector2(x, z), a, b).distance_to(Vector2(x, z)) < 1.7:
				return true
			a = b
	return false


func begin() -> void:
	for g: Dictionary in d.guests:
		var n := SliceVanara.new()
		n.set_meta("who", g.who)
		add_child(n)
		n.setup("runner")
		var way: Array = [lv.ground(g.at)]
		for q: Array in g.way:
			way.append(lv.ground(q))
		var one := {"d": g, "node": n, "way": way, "state": "home", "i": 0, "t": 0.0, "seen": false, "heard": false, "shy": 0.0, "calm": 0.0}
		guests.append(one)
		_home(one)


func _home(g: Dictionary) -> void:
	g.state = "home"
	g.i = 0
	g.t = 0.0
	g.calm = 0.0
	g.node.global_position = g.way[0]
	g.node.rotation.y = deg_to_rad(float(g.d.face))
	g.node.play_clip(g.d.clip, 0.3)


func _find(which: String) -> Dictionary:
	for g in guests:
		if g.d.id == which:
			return g
	return {}


func watched() -> int:
	return guests.filter(func(g): return g.seen).size()


func proved() -> bool:
	return guests.all(func(g): return g.seen and g.heard) and lv.story.holds(d.proof)


## Does he notice Angada? Nobody looks up into the trees, unless a crown shakes beside him.
func _notices(g: Dictionary) -> bool:
	var h := lv.hero
	var to: Vector3 = (h.position - g.node.global_position) * Vector3(1, 0, 1)
	var far := to.length()
	if h.mover.perch != null or h.position.y - g.node.global_position.y > 2.6:
		return false
	if h.mover.state != "ground":
		return far < 5.0
	var sharp := SEES * (0.5 if h.crouching else 1.0)
	var ahead := Vector3(sin(g.node.rotation.y), 0, cos(g.node.rotation.y))
	return far < (1.6 if h.crouching else 3.4) or far < sharp and ahead.angle_to(to) < deg_to_rad(58) and lv.world.sees(g.node.global_position + Vector3(0, 1.6, 0), h.position + Vector3(0, 1.2, 0))


func tick(dt: float) -> void:
	_speak(dt)
	if on or not lv.story.holds(d.after):
		return
	var h := lv.hero
	for g in guests:
		_live(g, dt)
	_ask()
	_goal()
	var talked: bool = guests.all(func(g): return g.heard)
	_hint = _hint + dt if proved() or talked else 0.0
	if _hint > 60.0 and not _hinted and _lines.is_empty() and not d.hint.is_empty() and h.mover.grounded():
		_hinted = true
		_lines.append([d.hint[0], d.hint[1], 5.0, h])


func _live(g: Dictionary, dt: float) -> void:
	var n: SliceVanara = g.node
	var h := lv.hero
	var far := Vector2(h.position.x - n.global_position.x, h.position.z - n.global_position.z).length()
	g.t += dt
	match g.state:
		"home":
			g.calm = g.calm + dt if far < HEAR and not _notices(g) and _lines.is_empty() and not g.seen else 0.0
			if far < 5.0 and h.mover.perch == null:
				_face(n, h.position, dt)
			if g.calm > 3.0:
				g.state = "goes"
				g.i = 1
		"goes", "back":
			if g.shy > 0.0:
				g.shy -= dt
				n.play_clip("Idle", 0.25)
				return
			if g.state == "goes" and _notices(g):
				lv.hud.toast("You have been seen. %s goes back to work" % g.d.name)
				lv.audio.play_at("notice", n.global_position, -6.0)
				g.state = "back"
				g.shy = 1.4
				g.i -= 1
				return
			if g.state == "goes" and h.mover.state == "air" and far < 4.5: # a crown shakes over his head
				g.shy = 2.0
				return
			if g.state == "goes" and far > HEAR + 6.0: # nobody sees where he goes: he waits a little
				n.play_clip("Idle", 0.3)
				return
			var to: Vector3 = g.way[g.i] - n.global_position
			to.y = 0.0
			if to.length() < 0.25:
				if g.state == "goes" and g.i == g.way.size() - 1:
					g.state = "there"
					g.t = 0.0
					n.play_clip(g.d.get("there", "Idle"), 0.35)
				elif g.state == "back" and g.i <= 0:
					_home(g)
				else:
					g.i += 1 if g.state == "goes" else -1
				return
			_face(n, g.way[g.i], dt)
			var p: Vector3 = n.global_position + to.normalized() * minf(PACE * dt, to.length())
			p.y = lv.world.floor_at(p + Vector3(0, 0.6, 0), 0.3, false).y
			n.global_position = p
			n.play_clip("Walk", 0.25)
		"there":
			if g.d.has("looks"):
				_face(n, lv.ground(g.d.looks), dt)
			if _notices(g):
				g.state = "back"
				g.i = g.way.size() - 2
				g.shy = 1.2
				return
			if g.t > 1.5 and not g.seen and far < HEAR + 4.0:
				g.seen = true
				lv.audio.play("bell", -10.0)
				lv.hud.toast(g.d.shows)
				lv.progress.want()
			if g.t > WAITS:
				g.state = "back"
				g.i = g.way.size() - 2


func _face(n: SliceVanara, at: Vector3, dt: float) -> void:
	var to := at - n.global_position
	if Vector2(to.x, to.z).length() > 0.1:
		n.rotation.y = lerp_angle(n.rotation.y, atan2(to.x, to.z), clampf(dt * 6.0, 0, 1))
		n.facing = n.rotation.y


# ------------------------------------------------------------------ talking and naming
func _ask() -> void:
	var h := lv.hero
	if not _lines.is_empty() or not h.mover.grounded() or not lv.story.talk.is_empty():
		return
	for g in guests:
		if g.state != "home" or g.node.global_position.distance_to(h.position) > 3.0:
			continue
		var name_it: bool = proved() and g.heard
		lv.tip = "[s_interact]  %s" % ("You are the spy" if name_it else "Talk to the %s" % str(g.d.name).to_lower())
		if Input.is_action_just_pressed("s_interact"):
			if name_it:
				_say(g, g.d.named)
				_caught = g.d.id == d.spy
				if _caught and _lines.is_empty(): # a scene goes on from here
					g.node.visible = false
					finish()
				_hint = 0.0
			else:
				_say(g, d.clay if g.d.id == d.spy and g.heard and lv.story.holds(d.proof) and not d.clay.is_empty() else g.d.says)
				g.heard = true
				lv.progress.want()
		return


func _say(g: Dictionary, lines: Array) -> void:
	for l: Array in lines:
		_lines.append([l[0], l[1], l[2], lv.hero if l[0] == "Angada" else g.node])
	_left = 0.0


func _speak(dt: float) -> void:
	if _lines.is_empty():
		return
	_left -= dt
	if _left > 0.0:
		return
	if _lines[0].size() > 4: # it has been said
		_lines.pop_front()
		if _lines.is_empty():
			if _caught:
				_unmask()
			return
	var l: Array = _lines[0]
	lv.hud.say(l[0], l[1], l[2], l[3])
	if l[3] is SliceVanara:
		l[3].gesture("Talk")
	_left = l[2]
	l.append(true)


## The pot flies at Angada's feet, and he is gone: roof_chase.gd takes over from here.
func _unmask() -> void:
	var n: SliceVanara = _find(d.spy).node
	var at := lv.hero.position
	SliceFx.burst(lv, at + Vector3(0, 0.4, 0), "stones", Vector3.UP, 1.2)
	SliceFx.burst(lv, at + Vector3(0, 0.6, 0), "dust", Vector3.UP, 1.8)
	lv.audio.play_at("slam", at, -4.0, 1.6)
	lv.kick(0.25)
	n.visible = false
	finish()


func _goal() -> void:
	var words := ""
	if watched() < guests.size():
		words = "Follow the three guests unseen, from the trees (%d of %d)" % [watched(), guests.size()]
	elif not lv.story.holds(d.proof):
		words = "It is dark where the potter works. Bring light to his clay"
	elif not guests.all(func(g): return g.heard):
		words = "Talk to the cook, the singer and the potter"
	else:
		words = "Name the spy"
	for m in lv.missions:
		if m.id == d.step:
			m.d.goal = words


## What the sign over the goal points to: those who still have something to show or to say.
func sign_at() -> Vector3:
	for g in guests:
		if not g.seen or not g.heard and watched() == guests.size():
			return g.node.global_position
	return guests[0].node.global_position if not guests.is_empty() else super()


func again() -> void:
	_lines.clear()
	_caught = false
	if not on:
		for g in guests:
			_home(g)


func memory() -> Dictionary:
	return super().merged({"seen": guests.map(func(g): return g.seen), "heard": guests.map(func(g): return g.heard)})


func recall(m: Dictionary) -> void:
	super(m)
	for i in guests.size():
		if m.has("seen"):
			guests[i].seen = m.seen[i]
			guests[i].heard = m.heard[i]
		if on and guests[i].d.id == d.spy:
			guests[i].node.visible = false
