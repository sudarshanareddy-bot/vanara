class_name SliceStory
extends Node3D
## Tells the story of a level from a file in slice/stories/: people who stand
## in the world and talk, lines called out in passing, films made of old
## paintings, and leaves of lore to find. A new level needs a new file and
## nothing here. It watches the level and never steers it.

signal reads(card: String) ## he picks up a bundle of leaves

const DIR := "res://slice/stories/"
const NEAR := 3.2 ## how close he must be to talk
const LORE := {"found": []}
const PARTS := {"films": {}, "cast": {}, "talks": [], "barks": [], "leaves": [], "earned": []}

static var _files := {}

var lv: SliceLevel
var d := {}
var said: Array = [] ## talks and calls already heard on this journey; saved with it
var talk := {} ## the one going on
var at_line := 0
var box: SliceTalkBox
var _cast := {} ## who -> {fig, spot, called}
var _bundles: Array = []
var _k := 0.0 ## 0 the game's camera, 1 the talk's
var _swing := 0.0 ## degrees between the talk's picture and the game's
var _shut := -1.0 ## seconds since the picture began to close after a talk
var _view := Transform3D()
var _left := Vector3.ZERO ## where its eye stood, seen from him, when the talk ended
var _side := 1.0
var _quiet := 0.0 ## seconds until the next call or toast
var _news: Array = [] ## leaves just earned, not told yet
var _hp := 0.0
var _hero_eyes: SliceLookMod
var _line_t := 0.0
var chose := "" ## the words he picked last (an extra may ask: gatekeepers.gd)
var _pick := -1 ## which answer he is looking at; -1 when there is nothing to choose
var _moved := false
var _mark := Vector3.INF ## where he stands while they talk


static func read(file: String) -> Dictionary:
	if not _files.has(file):
		_files[file] = (load(DIR + file + ".json") as JSON).data
	return _files[file]


static func card(id: String) -> Dictionary:
	return read("cards").cards.get(id, {})


static func found() -> Array:
	return SliceSave.part("lore", LORE).found


var _given: Array = [] ## the leaves that something done here earns: {"card", "when"}


func setup(level: SliceLevel, file: String) -> void:
	lv = level
	d = read(file) if file != "" else {}
	names = d.get("names", {})
	for part in PARTS: # a level may have only some of them, or no story
		if not d.has(part):
			d[part] = PARTS[part].duplicate()
	var cards: Dictionary = read("cards").cards # most leaves say themselves where they are found
	for id in cards:
		if cards[id].has("from") and cards[id].from[0] == lv.plan.root():
			_given.append({"card": id, "when": cards[id].from.slice(1)})
	_given.append_array(d.earned)
	box = SliceTalkBox.new()
	add_child(box)
	for l in d.leaves:
		_lay(l)


## A new journey, or one that goes on (then `heard` comes from the save).
func begin(heard := []) -> void:
	said = heard.duplicate()
	for who in _cast:
		if is_instance_valid(_cast[who].fig) and not _cast[who].fig is SliceAlly:
			_cast[who].fig.queue_free()
	_cast.clear()
	_news.clear()
	_quiet = 3.0
	_stop()
	_k = 0.0
	for b in _bundles:
		b.node.visible = true
	# what was earned before is not told again
	for e in _given:
		if holds(e.when):
			earn(e.card, false)


# ------------------------------------------------------------------ facts
func holds(when: Array) -> bool:
	return when.all(func(w): return not _fact(w.substr(1)) if w.begins_with("!") else _fact(w))


func _fact(w: String) -> bool:
	var what := w.get_slice(":", 0)
	var name_ := w.get_slice(":", 1)
	match what:
		"start": return lv.progress._from == "start"
		"said": return name_ in said
		"camp": return name_ in lv.camps_broken
		"stage": return lv.stage == name_
		"piece": return lv.pieces != null and lv.pieces.is_on(name_)
		"extra": return lv.extras.any(func(x): return x.has_done(name_))
		"lamp": return lv.lamps.any(func(l): return l.id == name_ and l.lit)
		"entered": return lv.missions.any(func(m): return m.id == name_ and m.entered)
		"done": return lv.missions.any(func(m): return m.id == name_ and m.done)
		"deed": return lv.devotion.did(name_)
		"power": return lv.devotion.has(name_)
		"ally": return lv.allies.has(name_)
		"never": return false
	push_error("story: no such fact: " + w)
	return false


func film(name_: String) -> Array:
	return d.films.get(name_, []).filter(func(p): return holds(p.get("when", [])))


func _hear(id: String) -> void:
	if not id in said:
		said.append(id)
		lv.progress.want()


# ------------------------------------------------------------------ every frame, before the level looks at its lamps
func tick(dt: float) -> void:
	var real := dt / maxf(Engine.time_scale, 0.01)
	_go_off(dt)
	if not talk.is_empty() or lv.hud._in_scene:
		if _shut >= 0.0:
			_shut = -1.0
			lv.hud.fade_to(0.0, SliceViews.DIP)
	if not talk.is_empty():
		return _talking(real)
	if lv.hud._in_scene: # nobody comes, goes or calls while a great moment is played: he may be playing in it
		return
	if SliceViews.calm and _k > 0.0 and (_swing > 60.0 or _shut >= 0.0): # too far to fly back calmly: the picture closes, and opens on the game
		if _shut < 0.0:
			_shut = 0.0
			lv.hud.fade_to(1.0, SliceViews.DIP)
		_shut += real
		if _shut >= SliceViews.DIP:
			_k = 0.0
			_shut = -1.0
			lv.hud.fade_to(0.0, SliceViews.DIP * 1.6)
	else:
		_k = move_toward(_k, 0.0, real / maxf(1.4, _swing / SliceViews.TURN * 1.5) if SliceViews.calm else real * 1.8)
	_people()
	_quiet -= real
	if lv.hero.dead:
		return
	var calm := not _danger() and lv.stage != "boss"
	for e in _given:
		if not e.card in found() and holds(e.when):
			earn(e.card)
	var may: bool = _quiet <= 0.0 and lv.stage == "roam" and lv.hud.story_box.modulate.a < 0.05
	if not calm:
		if may:
			_barks(true)
		return
	if lv.tip == "":
		_offers()
	if may:
		_calls()


func _offers() -> void:
	var h := lv.hero
	if not h.input_enabled or not h.mover.grounded() or h.attacking() or h.crouching and _guarded():
		return
	var t := _talk_here()
	if not t.is_empty():
		lv.tip = "[s_interact]  Talk to %s" % whom(t.who)
		if Input.is_action_just_pressed("s_interact"):
			_start(t)
		return
	for b in _bundles:
		if h.position.distance_to(b.at) < 1.9:
			lv.tip = "[s_interact]  " + b.get("tip", "Read the palm leaves")
			if Input.is_action_just_pressed("s_interact"):
				earn(b.card, false)
				lv.audio.play("click", -4.0)
				reads.emit.call_deferred(b.card)
			return


func _guarded() -> bool:
	return lv.demons.any(func(g): return is_instance_valid(g) and not g.dead and g.position.distance_to(lv.hero.position) < 9.0)


static var names := {} ## "names" of this story: the same body under another name, {"elder": "Old man"}


static func name_of(who: String) -> String:
	return names.get(who, read("people")[who].name)


## His name inside a sentence: "Chapala", "the elder of the hills".
static func whom(who: String) -> String:
	var n := name_of(who).get_slice(",", 0)
	if n.get_slice(" ", 0) in ["Vanara", "Old", "Elder", "Little", "Bear", "Keeper", "The"]:
		n = "the " + n.trim_prefix("The ") if n.begins_with("The ") else "the " + n[0].to_lower() + n.substr(1)
	return n


func _talk_here() -> Dictionary:
	for t in d.talks:
		var c: Dictionary = _cast.get(t.who, {})
		if c.is_empty() or not is_instance_valid(c.fig) or c.fig.leaping() or not _in_place(c):
			continue
		if c.fig.position.distance_to(lv.hero.position) < t.get("near", NEAR) and holds(t.when):
			return t
	return {}


## Words shouted as he comes by, one at a time and never over a fight, unless
## they are marked "now": those belong to the fight, or to the chase.
func _calls() -> void:
	if not _news.is_empty() and lv.hud.calm():
		lv.hud.toast("New story to read: %s" % card(_news.pop_front()).title)
		_quiet = 5.0
		return
	var h := lv.hero
	for t in d.talks:
		var c: Dictionary = _cast.get(t.who, {})
		if t.has("calls") and not c.is_empty() and is_instance_valid(c.fig) and not c.get("called", false) and not c.fig.leaping() and holds(t.when) and _in_place(c, t.get("heard", 11.0)) and c.fig.position.distance_to(h.position) < t.get("heard", 11.0):
			c.called = true
			_say(t.who, t.calls, 3.5)
			return
	_barks(false)


func _barks(fighting: bool) -> void:
	var h := lv.hero
	for b in d.barks:
		if fighting and not b.get("now", false):
			continue
		if not b.id in said and holds(b.when) and (not b.has("past") or h.position.z > b.past[1]):
			_hear(b.id)
			_say(b.who, b.says, 5.0)
			return


func _say(who: String, what: String, secs: float) -> void:
	lv.hud.say(name_of(who), what, secs)
	_quiet = secs + 2.0


# ------------------------------------------------------------------ people
func _ground(at: Array) -> Vector3:
	return Vector3(at[0], lv.height_at(at[0], at[1]), at[1])


## Up in the nearest tree, where they come from and go to.
func _tree_by(from: Vector3) -> Vector3:
	var best := from + Vector3(0, 7, 14)
	var least := INF
	for t in lv._tree_spots:
		var far := Vector2(t.x - from.x, t.y - from.z).length()
		if far > 4.0 and far < least:
			least = far
			best = Vector3(t.x, lv.height_at(t.x, t.y) + 6.5, t.y)
	return best


## A companion has only something to tell where the story has a place for it.
func _in_place(c: Dictionary, far := 9.0) -> bool:
	return not c.fig is SliceAlly or c.fig.up() and c.spot >= 0 and lv.hero.position.distance_to(c.at) < far


## Where a companion should go to tell his news, INF if there is none.
func place_of(who: String) -> Vector3:
	var c: Dictionary = _cast.get(who, {})
	return c.at if c.get("spot", -1) >= 0 and c.has("at") else Vector3.INF


## Who in this story's cast has that name, "" if nobody has.
func known_as(called: String) -> String:
	for who in d.get("cast", {}):
		if name_of(who) == called:
			return who
	return ""


## His figure, handed over: from now on he is a companion (allies/).
func take_over(who: String) -> SliceVanara:
	var c: Dictionary = _cast.get(who, {})
	var fig: SliceVanara = c.fig if not c.is_empty() and is_instance_valid(c.fig) else null
	_cast.erase(who)
	return fig if not fig is SliceAlly else null


func _people() -> void:
	var h := lv.hero
	for who in d.cast:
		var c: Dictionary = _cast.get_or_add(who, {"fig": null, "spot": -1})
		var want := -1
		for i in d.cast[who].size():
			if holds(d.cast[who][i].when):
				want = i
		var fig: SliceVanara = c.fig if is_instance_valid(c.fig) else null
		var ally := lv.allies.one(who)
		if ally:
			if want != c.spot:
				c.called = false
			c.fig = ally
			c.spot = want
			if want >= 0:
				c.at = lv.world.collide(_ground(d.cast[who][want].at), 0.4).p
			continue
		if fig and c.get("led", false):
			continue # a mechanic of this level moves him just now (extras/goes_up.gd)
		if want != c.spot:
			if fig and lv.allies.wants(who):
				continue # he stays: in a moment he comes along
			if fig and fig.leaping():
				continue
			if fig and want >= 0 and d.cast[who][want].get("walks", false): # he goes there before Angada's eyes
				c.spot = want
				c.called = false
				continue
			if fig:
				if fig.bare: # people do not leap into the trees: he goes when nobody looks
					if want < 0 and fig.position.distance_to(h.position) < 16.0:
						continue
					fig.queue_free()
					c.fig = null
					c.spot = want
					c.called = false
					continue
				fig.eyes.at = Vector3.INF
				if who.contains("scout") or fig.scale.x > 1.5: # scouts are up in the trees at once
					var up := _tree_by(fig.position)
					fig.leap(up, 0.5, 1.2, func():
						lv.rustle(up, 1.2)
						fig.queue_free())
				else:
					_going.append({"fig": fig, "way": _way_off(fig.position), "t": 0.0})
			c.fig = null
			c.spot = want
			c.called = false
			continue
		if want < 0:
			continue
		var s: Dictionary = d.cast[who][want]
		var at := lv.world.collide(_ground(s.at), 0.4).p as Vector3
		if s.has("sits"): # on a throne, that high above the ground
			at = _ground(s.at) + Vector3(0, s.sits, 0)
		var far := at.distance_to(h.position)
		if fig == null:
			if far < (30.0 if s.has("there") or SliceVanara.LOOKS[read("people")[who].look].get("bare", false) else 13.0):
				c.fig = _enter(who, at, s)
		elif far > 45.0:
			fig.queue_free()
			c.fig = null
		elif not s.has("sits") and not s.get("walks", false) and _helps(fig, who):
			pass # rakshasas are near: he does not stand and watch
		else:
			fig.eyes.at = h.position + Vector3(0, 1.55, 0) if far < 9.0 else Vector3.INF
			if s.get("walks", false) and fig.position.distance_to(at) > 0.15:
				var step := (at - fig.position).limit_length(1.5 * get_process_delta_time())
				fig.position += step
				fig.rotation.y = lerp_angle(fig.rotation.y, atan2(step.x, step.z), clampf(get_process_delta_time() * 4.0, 0, 1))
				fig.play_clip("Walk_Formal", 0.4)
			elif s.has("sits"):
				fig.position = at
				fig.play_clip("Sitting_Idle", 0.4)
			elif not fig.leaping():
				var to := (h.position - fig.position) * Vector3(1, 0, 1)
				var yaw := atan2(to.x, to.z) if far < 5.0 else deg_to_rad(s.yaw)
				fig.rotation.y = lerp_angle(fig.rotation.y, yaw, clampf(get_process_delta_time() * 4.0, 0, 1))
				fig.play_clip("Idle", 0.3)


func _helps(fig: SliceVanara, who: String) -> bool:
	var help := SliceHelper.of(fig, lv, who)
	return help != null and help.tick(get_process_delta_time())


var _going: Array = [] ## who has said what he had to say and walks off: {fig, way, t}


## The way on which he can walk longest: away from Angada, round what stands there.
func _way_off(from: Vector3) -> Vector3:
	var away := (from - lv.hero.position) * Vector3(1, 0, 1)
	away = away.normalized() if away.length() > 0.2 else Vector3.BACK
	var best := away
	var most := -1.0
	for a in [0.0, 0.5, -0.5, 1.0, -1.0, 1.5, -1.5]:
		var dir := away.rotated(Vector3.UP, a)
		var free := 0.0
		for k in range(1, 13):
			var p := from + dir * float(k)
			p.y = lv.height_at(p.x, p.z)
			var blocked := (lv.world.collide(p, 0.4).p as Vector3).distance_to(p) > 0.3
			var steep := absf(p.y - lv.height_at(p.x - dir.x, p.z - dir.z)) > 0.8
			if blocked or steep or lv.world.pond_at(p.x, p.z) > -0.3 or lv.world.water_over(p) > 0.05:
				break
			free = k
		if free > most + 1.5:
			most = free
			best = dir
	return best


func _go_off(dt: float) -> void:
	for g in _going.duplicate():
		var fig: SliceVanara = g.fig if is_instance_valid(g.fig) else null
		if fig == null:
			_going.erase(g)
			continue
		g.t += dt
		var seen := false # head, hips, feet, and the shadow in front of them
		for y in [0.0, 1.0, 2.1]:
			for x in [Vector3.ZERO, -g.way * 1.5]:
				seen = seen or lv.cam.is_position_in_frustum(fig.global_position + x + Vector3(0, y, 0))
		if fig.position.distance_to(lv.hero.position) > 26.0 or g.t > 1.5 and not seen or g.t > 16.0:
			_going.erase(g)
			if seen: # nowhere left to walk: up into the leaves, as before
				var up := _tree_by(fig.position)
				fig.leap(up, 0.5, 1.2, fig.queue_free)
			else:
				fig.queue_free()
			continue
		var step: Vector3 = g.way * dt * 1.6
		var p: Vector3 = lv.world.collide(fig.position + step, 0.4).p
		p.y = lv.height_at(p.x, p.z)
		fig.position = p
		fig.rotation.y = lerp_angle(fig.rotation.y, atan2(step.x, step.z), clampf(dt * 5.0, 0, 1))
		fig.play_clip("Walk_Formal", 0.3)


func _enter(who: String, at: Vector3, s: Dictionary) -> SliceVanara:
	var p: Dictionary = read("people")[who]
	var fig := SliceVanara.new()
	fig.set_meta("who", who)
	add_child(fig)
	fig.setup(p.look, Color(p.get("tint", "ffffff")))
	fig.rotation.y = deg_to_rad(s.yaw)
	fig.scale = Vector3.ONE * float(s.get("size", 1.0)) # Hanuman when he grows, the Ocean
	fig.position = at
	if not s.has("there") and not fig.bare:
		var up := _tree_by(at)
		lv.rustle(up, 1.2)
		fig.position = up
		fig.leap(at, 0.25, 1.1)
	return fig


# ------------------------------------------------------------------ a talk
func _start(t: Dictionary) -> void:
	talk = t
	at_line = -1
	var h := lv.hero
	_hp = h.hp
	h.input_enabled = false
	h.crouching = false
	h.vel = Vector3.ZERO
	lv.hud.set_play_visible(false)
	lv.hud.story_box.visible = false
	if lv.hud.say_box:
		lv.hud._say_t = 0.0
	lv.audio.play("click", -10.0)
	for who in _cast:
		if is_instance_valid(_cast[who].fig):
			_cast[who].fig.near(true)
	if h.skel and h.skel.find_bone("DEF-head") >= 0 and _hero_eyes == null:
		_hero_eyes = SliceLookMod.new()
		h.skel.add_child(_hero_eyes)
		_hero_eyes.low = 0.14
		_hero_eyes.pace = 4.2
	if t.has("mark"): # the place where he stands for these words
		_mark = lv.world.collide(_ground(t.mark), 0.5).p
	else:
		_mark = _apart(fig_of(t.who))
	_side = _clear_side()
	if _mark == Vector3.INF or h.position.distance_to(_mark) < 0.25:
		_next()


## Where he stands to speak: an arm's length and a half away, on open ground, with
## nobody else at his elbow. INF if he stands well already.
func _apart(f: Node3D) -> Vector3:
	var h := lv.hero
	if f == null or _sits(talk.who) or absf(f.position.y - h.position.y) > 1.5:
		return Vector3.INF
	var room := 2.0 * maxf(1.0, f.scale.y)
	var way := (h.position - f.position) * Vector3(1, 0, 1)
	var others := standing().filter(func(p): return p != f)
	var well := func(p: Vector3) -> bool: return others.all(func(o): return ((o.position - p) * Vector3(1, 0, 1)).length() > 1.5)
	if way.length() > room - 0.15 and well.call(h.position):
		return Vector3.INF
	var out := atan2(way.x, way.z) if way.length() > 0.15 else f.rotation.y
	for turn in [0.0, 0.35, -0.35, 0.7, -0.7, 1.05, -1.05, 1.4, -1.4]:
		var p := f.position + Vector3(sin(out + turn), 0, cos(out + turn)) * maxf(room, minf(way.length(), room + 0.6))
		p.y = lv.height_at(p.x, p.z)
		if absf(p.y - f.position.y) < 0.6 and well.call(p) and not lv.world.in_stone(p + Vector3(0, 0.9, 0)) and lv.world.collide(p, 0.45).p.distance_to(p) < 0.2:
			return p
	return Vector3.INF


## Those who take up room.
func standing() -> Array:
	var out := []
	for who in _cast:
		var fig: Variant = _cast[who].fig
		if is_instance_valid(fig) and fig.visible and not fig.leaping() and not fig.bare and fig.scale.x < 1.5:
			out.append(fig)
	return out


## Whom he is answering: the last one who spoke to him, else the one he came to.
func _partner() -> String:
	for i in range(mini(at_line, talk.lines.size() - 1), -1, -1):
		var who: String = talk.lines[i][0]
		if who != lv.hero.me.who and fig_of(who) != null:
			return who
	return talk.who


func fig_of(who: String) -> Node3D:
	if who == lv.hero.me.who:
		return lv.hero
	var c: Dictionary = _cast.get(who, {})
	return c.fig if not c.is_empty() and is_instance_valid(c.fig) else null


## A third one in a talk may have come to somebody else than Angada: "to" in his place says whom he turns to.
func _heeds(who: String) -> Node3D:
	var c: Dictionary = _cast.get(who, {})
	var to: String = d.cast[who][c.spot].get("to", "") if c.get("spot", -1) >= 0 else ""
	var f := fig_of(to) if to != "" else null
	return f if f else lv.hero as Node3D


func _sits(who: String) -> bool:
	var c: Dictionary = _cast.get(who, {})
	return c.get("spot", -1) >= 0 and d.cast[who][c.spot].has("sits")


func _next() -> void:
	if talk.is_empty(): # it broke off a moment ago
		return
	at_line += 1
	if at_line >= talk.lines.size():
		return _finish()
	var l: Array = talk.lines[at_line]
	_pick = -1
	if l[0] == "?": # his own words, to be chosen
		_pick = 0
		_line_t = 0.0
		box.choose(l[1].map(func(o): return o[0]), 0, lv.hero.me.name)
		return
	_line_t = 0.0
	box.show_line(name_of(l[0]), l[1], at_line == talk.lines.size() - 1)
	for who in _cast:
		var f := fig_of(who) as SliceVanara
		if f:
			f.eyes.speaks = who == l[0]
			f.eyes.low = 0.14
			var other := fig_of(l[0]) if who != l[0] else _heeds(who)
			if other == null:
				other = lv.hero
			f.eyes.at = _head(other)
			var sits := _sits(who)
			if f.manner != "" and not sits: # he speaks with his own hands, and listens in his own way
				if who == l[0]:
					_gesture(f, l[1])
				elif randf() < 0.4 and not f.action.begins_with("Hear_"):
					f.gesture("Hear")
				f.play_clip("Idle", 0.35)
				continue
			f.play_clip(("Sitting_Talking" if sits else "Idle_Talking") if who == l[0] and String(l[1]).length() > 34 else ("Sitting_Idle" if sits else "Idle"), 0.35)
	for who in _cast.keys() + [lv.hero.me.who]: # the mouth of whom has one that moves
		var a := lv.hero as SliceActor if who == lv.hero.me.who else fig_of(who) as SliceActor
		var face := SliceFace.of(a.skel) if a else null
		if face and who == l[0]:
			face.say(l[1])
		elif face:
			face.hush()
	if _hero_eyes:
		_hero_eyes.speaks = l[0] == lv.hero.me.who
	_aim()


## The movement that goes with these words: a question, a call, or one of his others.
func _gesture(f: SliceVanara, words: String) -> void:
	if words.length() < 14:
		return
	f.gesture("Talk", "Ask" if words.ends_with("?") else "Loud" if words.contains("!") else "")


## Heard to the end, or he had enough: either way it is said.
func _finish() -> void:
	var t := talk
	_stop()
	_hear(t.id)
	if t.has("card"):
		earn(t.card)


func _stop() -> void:
	if talk.is_empty():
		return
	talk = {}
	box.close()
	lv.hero.input_enabled = true
	lv.hud.set_play_visible(true)
	_quiet = 1.5
	if _hero_eyes:
		_hero_eyes.at = Vector3.INF
		_hero_eyes.speaks = false
	for who in _cast:
		var f := fig_of(who) as SliceVanara
		if f:
			f.near(false)
			if SliceFace.of(f.skel):
				SliceFace.of(f.skel).hush()
			f.eyes.speaks = false
			_feet(f.skel, false)
	_feet(lv.hero.skel, false)


## Who turns to somebody lifts his feet for it and does not glide round.
func _feet(sk: Skeleton3D, stand: bool) -> void:
	if sk and (stand or sk.has_node("Steps")):
		var s := SliceSteps.on_feet(sk)
		if s:
			s.hold = stand


## Somebody who only runs away ends no talk.
func _danger() -> bool:
	return lv.demons.any(func(d): return is_instance_valid(d) and not d.dead and not d.state in ["dormant", "guard", "return", "suspect", "flee"])


func _talking(dt: float) -> void:
	var h := lv.hero
	# somebody attacks: he has his hands free at once, and can talk again later
	if h.dead or h.hp < _hp or _danger() or fig_of(talk.who) == null:
		return _stop()
	_k = move_toward(_k, 1.0, dt * (0.8 if SliceViews.calm else 1.6))
	if SliceViews.calm and _k < 1.0 and (at_line > 0 or _k < 0.2 and _swing > 60.0): # the next one speaks before the picture has come, or it would swing far: a cut to his face, as between any two lines
		_k = 1.0
	_line_t += dt
	var to := (fig_of(talk.who).position - h.position) * Vector3(1, 0, 1)
	if _mark != Vector3.INF:
		var left := (_mark - h.position) * Vector3(1, 0, 1)
		if left.length() > 0.05 and _line_t < 2.5:
			h.mover.place(h.position.move_toward(_mark, dt * 1.9))
			h.position = h.mover.pos
			h.play_clip("Walk", 0.2, -1.0 if left.dot(to) < 0.0 else 1.0) # a step back is a step back
		else:
			_mark = Vector3.INF
			h.play_clip("Idle", 0.25)
	for a: SliceActor in lv.allies.bodies(): # his friends leave the two of them room
		for p: Vector3 in [h.position, fig_of(talk.who).position]:
			var off := (a.position - p) * Vector3(1, 0, 1)
			if off.length() < 1.8 and off.length() > 0.01:
				a.nudge(off.normalized() * minf(dt * 1.6, 1.8 - off.length()))
	h.turn_towards((fig_of(_partner()).position - h.position) * Vector3(1, 0, 1), dt, 7.0)
	for who in _cast:
		var f := fig_of(who) as SliceVanara
		if f and not f.leaping() and not _sits(who):
			var back: Vector3 = (_heeds(who).position - f.position) * Vector3(1, 0, 1)
			var by := wrapf(atan2(back.x, back.z) - f.rotation.y, -PI, PI)
			f.rotation.y += signf(by) * minf(absf(by), minf(absf(by) * 4.5, 2.8) * dt) # a body has weight
			f.eyes.pace = 4.2
			_feet(f.skel, true)
	_feet(h.skel, _mark == Vector3.INF)
	if at_line < 0: # nobody speaks before both of them stand well
		_aim()
		if _mark == Vector3.INF:
			_next()
		return
	if _pick < 0 and _line_t < String(talk.lines[at_line][1]).length() * 0.045: # a long line takes more than one
		var f := fig_of(talk.lines[at_line][0]) as SliceVanara
		if f and f.manner != "" and f.action == "" and not _sits(talk.lines[at_line][0]):
			_gesture(f, talk.lines[at_line][1])
	if _hero_eyes:
		var who: String = talk.lines[at_line][0] if _pick < 0 else String(lv.hero.me.who)
		var other := fig_of(who if who != lv.hero.me.who else _partner())
		_hero_eyes.at = _head(other if other else h)
	_aim()
	if _pick >= 0:
		var opts: Array = talk.lines[at_line][1]
		var y := Input.get_axis("s_up", "s_down")
		if absf(y) > 0.5 and not _moved:
			_pick = posmod(_pick + (1 if y > 0.0 else -1), opts.size())
			box.choose(opts.map(func(o): return o[0]), _pick, lv.hero.me.name)
			lv.audio.play("click", -16.0)
		_moved = absf(y) > 0.5
		if _line_t > 0.25 and (Input.is_action_just_pressed("s_interact") or Input.is_action_just_pressed("s_jump") or Input.is_action_just_pressed("ui_accept")):
			var o: Array = opts[_pick]
			chose = o[0]
			talk = talk.duplicate(true)
			var more: Array = [[lv.hero.me.who, o[0]]]
			for k in range(1, o.size(), 2):
				more.append([o[k], o[k + 1]])
			talk.lines = talk.lines.slice(0, at_line) + more + talk.lines.slice(at_line + 1)
			at_line -= 1
			_next()
		return
	if _line_t > 0.18:
		for a in ["s_interact", "s_jump", "s_attack", "ui_accept"]:
			if Input.is_action_just_pressed(a):
				if box.writing():
					box.write_all()
				else:
					lv.audio.play("click", -14.0)
					_next()
				return


func _input(ev: InputEvent) -> void:
	if not talk.is_empty() and SliceKeys.hit(ev, "s_pause") and not get_tree().paused:
		get_viewport().set_input_as_handled()
		_finish()


# ------------------------------------------------------------------ the camera of a talk
## Where his eyes are: read from his bones, for some sit and some are giants.
func _head(n: Node3D) -> Vector3:
	if n == lv.hero:
		return n.global_position + Vector3(0, 1.72, 0)
	var sk: Skeleton3D = n.skel if n is SliceActor else null
	var i := sk.find_bone("DEF-head") if sk else -1
	if i < 0:
		return n.global_position + Vector3(0, 1.44 * n.scale.y, 0)
	var top := (sk.global_transform * sk.get_bone_global_rest(i)).origin
	var now := (sk.global_transform * sk.get_bone_global_pose(i)).origin
	# he nods and breathes: the picture must not nod with him
	var y := now.y if absf(now.y - top.y) > 0.25 * n.scale.y else top.y
	return Vector3(n.global_position.x, y + 0.09 * n.scale.y, n.global_position.z)


## Over the listener's shoulder at the one who speaks.
func _shot(speaker: Node3D, listener: Node3D, side: float) -> Array:
	var a := _head(speaker)
	var b := _head(listener)
	var way := (a - b) * Vector3(1, 0, 1)
	way = way.normalized() if way.length() > 0.1 else Vector3.BACK
	var right := way.cross(Vector3.UP)
	var near := maxf(0.0, 2.6 - Vector2(a.x - b.x, a.z - b.z).length()) # chest to chest: more from the side
	# someone as tall as a tree wants room: far enough to see his face and shoulders
	var big := 1.0
	if speaker is SliceVanara: # his height, and room for a king's ten crowns
		big = maxf(speaker.scale.y, speaker.scale.y * speaker.model.scale.y * float(SliceVanara.LOOKS[speaker.look].get("room", 1.0)))
	if listener is SliceVanara and (_seated(listener) or SliceVanara.LOOKS[listener.look].get("heads", false)): # from beside the king, looking down
		var gap := Vector2(a.x - b.x, a.z - b.z).length()
		var eye := a - way * clampf(gap - 1.0, 2.6, 5.0) + right * side * 1.1
		if gap < 3.8: # face to face with him: from the side, or the king's back fills the picture
			eye = a - way * 1.8 + right * side * 2.2
			eye.y = a.y + 0.3
			return [eye, a + Vector3(0, -0.22, 0) - way * 0.1]
		eye.y = lerpf(a.y, b.y, 0.6)
		return [eye, a + Vector3(0, -0.3, 0) + right * side * 0.1]
	if Vector2(a.x - b.x, a.z - b.z).length() > 6.0 and not _seated(speaker): # he speaks from far off: go to him
		var close := a - way * 3.3 * maxf(1.0, big) + right * side * 1.1
		close.y = maxf(a.y + 0.08, lv.height_at(close.x, close.z) + 0.8)
		return [close, a + Vector3(0, -0.27 * maxf(1.0, big * 0.8), 0)]
	if speaker is SliceVanara and SliceVanara.LOOKS[speaker.look].has("bird") or a.y < b.y - 0.4: # he lies low or is a bird on the ground: past the listener's side, or a back fills the picture
		var low := a - way * 3.4 + right * side * 2.7
		low.y = maxf(a.y + 0.35, lv.height_at(low.x, low.z) + 0.7)
		return [low, a + Vector3(0, -0.3, 0)]
	var back := 1.05 if big < 1.3 else maxf(1.05, 3.3 * big - Vector2(a.x - b.x, a.z - b.z).length())
	var from := b - way * back + right * side * (0.95 + near * 0.75) + Vector3(0, 0.12, 0)
	from.y = maxf(from.y, lv.height_at(from.x, from.z) + 0.8)
	if _seated(speaker): # the one before the throne looks up
		from = a - way * 6.2 + right * side * 1.5
		from.y = a.y - 0.85
		return [from, a + Vector3(0, -0.5, 0) + right * side * 0.12]
	return [from, a + Vector3(0, -0.27 * (1.0 if big < 1.3 else 0.6 * big), 0) + right * side * 0.12]


func _seated(n: Node3D) -> bool:
	for who in _cast:
		if _cast[who].get("fig") == n:
			return _sits(who)
	return false


func _clear_side() -> float:
	var best := 1.0
	var least := INF
	for side in [1.0, -1.0]:
		var cost := 0.0
		for pair in [[fig_of(talk.who), lv.hero], [lv.hero, fig_of(talk.who)]]:
			var s := _shot(pair[0], pair[1], side)
			for t in [0.0, 0.25, 0.5, 0.75]:
				var p: Vector3 = s[0].lerp(s[1], t)
				if lv.world.in_stone(p):
					cost += 4.0
				for l in lv.world.near_limbs(p):
					if Geometry3D.get_closest_point_to_segment(p, l.a, l.b).distance_to(p) < l.r(0.0) + 0.35:
						cost += 3.0
				if lv.world.cover_at(p.x, p.z):
					cost += 1.0
		if cost < least:
			least = cost
			best = side
	return best


## The one who speaks must fill the picture: when a third one stands nearer in it, the eye
## goes to the other side, or in past him.
func _open_view(who: Node3D, other: Node3D) -> Array:
	var usual := _shot(who, other, _side)
	if _open(usual, who, other):
		return usual
	var a := _head(who)
	var way := (a - _head(other)) * Vector3(1, 0, 1)
	way = way.normalized() if way.length() > 0.1 else Vector3.BACK
	var right := way.cross(Vector3.UP)
	var big := maxf(1.0, who.model.scale.y * who.scale.y) if who is SliceVanara else 1.0
	for turn in [0.0, 1.0, -1.0, 1.7, -1.7]:
		var from := a - way.rotated(Vector3.UP, turn * 0.55) * 2.5 * big + right * _side * 0.35
		from.y = maxf(a.y + 0.05, lv.height_at(from.x, from.z) + 0.8)
		var s := [from, a + Vector3(0, -0.24 * big, 0)]
		if _open(s, who, null) and not lv.world.in_stone(from):
			return s
	return usual


## Is nobody but the listener between the eye and the one who speaks, or beside him and nearer?
func _open(s: Array, who: Node3D, but: Node3D) -> bool:
	var to: Vector3 = (_head(who) - s[0]) * Vector3(1, 0, 1)
	var them: Array = [lv.hero]
	for id in _cast:
		them.append(_cast[id].get("fig"))
	for f in them:
		if not is_instance_valid(f) or f == who or f == but or not f.is_visible_in_tree():
			continue
		var it: Vector3 = (f.global_position - s[0]) * Vector3(1, 0, 1)
		if it.length() < to.length() - 0.35 and (it.length() < 0.5 or it.angle_to(to) < 0.46):
			return false
	return true


func _aim() -> void:
	var who_id := str(talk.lines[maxi(at_line, 0)][0])
	var who := fig_of(who_id)
	if who == null: # somebody in the crowd: the one he speaks to is shown
		who_id = talk.who
		who = fig_of(who_id)
	var other: Node3D = _heeds(who_id) if who != lv.hero else fig_of(_partner())
	if who == null or other == null:
		return
	var s := _open_view(who, other)
	var line: Array = talk.lines[maxi(at_line, 0)]
	if line.size() > 2 and line[2] is String and line[2] == "wide": # the whole hall, from the floor
		var a := lv.hero.position
		var to := (fig_of(talk.who).position - a) * Vector3(1, 0, 1)
		var right := to.normalized().cross(Vector3.UP)
		s = [a - to.normalized() * 5.2 + right * _side * 2.6 + Vector3(0, 0.75, 0), a + to * 0.62 + Vector3(0, 2.0, 0)]
	var push := minf(_line_t * 0.02, 0.16) # drifts in while the words are read
	var from: Vector3 = s[0].lerp(s[1], push)
	_view = Transform3D(Basis(), from).looking_at(s[1])
	if _light == null:
		_light = SliceFaceLight.on(lv, self)
	var size: float = who.skel.global_basis.y.length() if who is SliceActor else 1.0
	_light.shine(_head(who), size, from, get_process_delta_time(), _lit != who)
	_lit = who


var _light: SliceFaceLight ## on the face of whoever speaks
var _lit: Node3D


## Last word on the camera, after the level has placed it.
func lean(cam: Camera3D) -> void:
	if _light:
		_light.visible = _k > 0.05
	if _k <= 0.0:
		_lit = null
		return
	var k := smoothstep(0.0, 1.0, _k)
	_swing = rad_to_deg(cam.global_basis.z.angle_to(_view.basis.z))
	var him := lv.hero.global_position + Vector3.UP
	if not SliceViews.calm:
		cam.global_transform = cam.global_transform.interpolate_with(_view, k)
	else: # round Angada, so that he is in the picture all the way; when he walks off at once it goes along first, and turns back second
		if not talk.is_empty():
			_left = _view.origin - him
		var far := _left.length()
		var talk_ := SliceViews._orbit(Transform3D(_view.basis, him + _left), him + _left - _view.basis.z * far)
		var game := SliceViews._orbit(cam.global_transform, cam.global_position - cam.global_basis.z * cam.global_position.distance_to(him))
		cam.global_transform = SliceViews._stand(SliceViews._between(game, talk_, k))
	cam.fov = lerpf(40.0, 29.0, k)
	if SliceViews.calm and _k < 1.0:
		lv.views._keep(cam, lerpf(SliceViews.KEEP, 1.6, k))
	if k > 0.3: # leaves open round the two of them
		RenderingServer.global_shader_parameter_set("hero_room", 1.9)


# ------------------------------------------------------------------ leaves of lore
## His for good, in every journey.
func earn(id: String, tell := true) -> bool:
	if id in found():
		return false
	found().append(id)
	lv.devotion.deed("lore", id)
	lv.progress.want()
	if tell:
		_news.append(id)
	return true


## A bundle of palm leaves on a flat stone, tied with red cord.
func _lay(l: Dictionary) -> void:
	var n := Node3D.new()
	add_child(n)
	var at := _ground(l.at)
	n.position = at
	n.rotation.y = deg_to_rad(l.yaw)
	var part := func(size: Vector3, pos: Vector3, col: Color, turn := 0.0, rough := 0.85) -> MeshInstance3D:
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = size
		m.mesh = b
		var mat := StandardMaterial3D.new()
		mat.albedo_color = col
		mat.roughness = rough
		m.material_override = mat
		m.position = pos
		m.rotation.y = turn
		n.add_child(m)
		return m
	var stone := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.34
	c.bottom_radius = 0.46
	c.height = 0.7
	c.radial_segments = 9
	stone.mesh = c
	stone.position.y = 0.12
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = lv._tex("mossy_rock/mossy_rock_diff_1k.jpg")
	sm.roughness = 0.95
	stone.material_override = sm
	n.add_child(stone)
	part.call(Vector3(0.62, 0.02, 0.13), Vector3(0, 0.485, 0), Color(0.32, 0.12, 0.05))
	for i in 9:
		part.call(Vector3(0.58 + sin(i * 3.1) * 0.012, 0.008, 0.115), Vector3(sin(i * 2.3) * 0.006, 0.5 + i * 0.0095, cos(i * 1.7) * 0.004), Color(0.86, 0.72, 0.46).darkened(0.12 * (i % 2)), sin(i * 5.0) * 0.02)
	part.call(Vector3(0.62, 0.02, 0.13), Vector3(0, 0.598, 0), Color(0.4, 0.15, 0.06))
	for x in [-0.13, 0.13]:
		part.call(Vector3(0.022, 0.15, 0.142), Vector3(x, 0.54, 0), Color(0.62, 0.05, 0.03))
	part.call(Vector3(0.05, 0.02, 0.05), Vector3(-0.13, 0.618, 0), Color(1.0, 0.55, 0.1), 0.6)
	var glow := OmniLight3D.new()
	glow.light_color = Color(1.0, 0.78, 0.42)
	glow.light_energy = 0.9
	glow.omni_range = 2.2
	glow.position.y = 1.1
	n.add_child(glow)
	n.add_child(_petals())
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.36, 0.36), 0.0, at.y - 0.3, at.y + 0.48)
	_bundles.append({"node": n, "card": l.card, "at": at})


## A few gold motes rising, so that the eye finds it from the trail.
func _petals() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = 7
	p.lifetime = 2.6
	p.preprocess = 2.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.3
	p.position.y = 0.6
	p.direction = Vector3.UP
	p.spread = 20.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 0.2
	p.initial_velocity_max = 0.45
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.0
	var q := QuadMesh.new()
	q.size = Vector2(0.035, 0.035)
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1.0, 0.75, 0.3)
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	q.material = m
	p.mesh = q
	return p
