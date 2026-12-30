class_name SliceGatekeepers
extends SliceExtra
## An envoy goes up a street between the king's guards. At each gate a captain provokes him, and he has to find the
## answer that needs nobody to lose. A wrong word costs time and patience: the captain sends him back a few steps and
## the gate stays shut; he may ask again at once. The way is never lost.
##   "gates": [{"id": of an extra "flag" that opens the gate, "talk": id of a talk in the story, "who": of the cast, "right": the words that open it,
##              "at": [x, z] of the captain, "aside": [x, z] where he steps, "after": facts, "scolds": words of his after a wrong answer}]
##   "escort": how many guards walk with him, "from", "until": facts between which they do

var _guards: Array[SliceVanara] = []
var _was: Array[Vector3] = []
var _asked := {}
var _shoved := 0.0
var _to := Vector3.ZERO
var _busy := ""


func first() -> Dictionary:
	return {"gates": [], "escort": 6, "from": [], "until": []}


func begin() -> void:
	for q: Dictionary in d.gates:
		q.done = _flag(q.id).on if _flag(q.id) else false


func _flag(name_: String) -> SliceExtra:
	for x in lv.extras:
		if x.id == name_:
			return x
	return null


func _heard(talk: String) -> bool:
	return talk in lv.story.said


func tick(dt: float) -> void:
	_walk(dt)
	if _shoved > 0.0:
		_shoved -= dt
		var h := lv.hero
		h.position = lv.world.collide(h.position.lerp(_to, clampf(dt * 5.0, 0, 1)), 0.5).p
		h.mover.place(h.position)
		if _shoved <= 0.0:
			h.input_enabled = true
	for q: Dictionary in d.gates:
		if q.done or not lv.story.talk.is_empty() or not _heard(q.talk):
			continue
		if lv.story.chose == q.right:
			_open(q)
		else: # he may think of a better word
			lv.story.said.erase(q.talk)
			_send_back(q)


func _send_back(q: Dictionary) -> void:
	var h := lv.hero
	h.input_enabled = false
	_shoved = 0.9
	_to = h.position + Vector3(0, 0, -5.0)
	h.play_action("Hit_Knockback", 1.0, 0.05)
	lv.audio.play_at("slam", h.position, -4.0, 1.3)
	lv.kick(0.3)
	var f := lv.story.fig_of(q.who)
	if f is SliceVanara:
		(f as SliceVanara).play_action("Melee_Hook", 1.0, 0.05)
	lv.hud.say(SliceStory.read("people")[q.who].name, q.scolds, 4.0)


func _open(q: Dictionary) -> void:
	q.done = true
	_flag(q.id).finish()
	lv.audio.tone("bell", -10.0, 0.7)
	var f := lv.story.fig_of(q.who)
	if f is SliceVanara:
		var to := Vector3(q.aside[0], 0, q.aside[1])
		to.y = lv.height_at(to.x, to.z)
		var v := f as SliceVanara
		v.rotation.y = atan2(to.x - v.position.x, to.z - v.position.z)
		v.play_clip("Walk_Formal", 0.2)
		var tw := v.create_tween()
		tw.tween_property(v, "position", to, v.position.distance_to(to) / 1.4)
		tw.tween_callback(func() -> void:
			v.play_clip("Idle", 0.3)
			v.rotation.y = atan2(q.at[0] - to.x, q.at[1] - to.z))


## Three on each side of him. They keep pace, they do not touch him, and they stop when he stops.
func _walk(dt: float) -> void:
	var on_now: bool = lv.story.holds(d.from) and not lv.story.holds(d.until)
	if on_now: # an envoy comes with empty hands
		lv.hero._hands_free(true)
	if on_now != not _guards.is_empty():
		if on_now:
			for i in int(d.escort):
				var v := SliceVanara.new()
				add_child(v)
				v.set_meta("who", "")
				v.setup("rakshasa")
				v.position = _place(i)
				_guards.append(v)
				_was.append(v.position)
		else:
			lv.hero._hands_free(false)
			for v in _guards:
				v.queue_free()
			_guards.clear()
			_was.clear()
	for i in _guards.size():
		var v := _guards[i]
		var to := _place(i)
		var gap := (to - v.position) * Vector3(1, 0, 1)
		var pace := clampf(gap.length() * 1.6, 0.0, 6.0) if gap.length() > 0.35 or v._clip != "Idle" and gap.length() > 0.08 else 0.0
		if pace > 0.15:
			v.position += gap.normalized() * minf(pace * dt, gap.length())
			v.rotation.y = lerp_angle(v.rotation.y, atan2(gap.x, gap.z), clampf(dt * 7.0, 0, 1))
			if pace > 2.4:
				v.play_clip("Jog_Fwd", 0.25, pace / 3.6)
			else:
				v.play_clip("Walk_Formal", 0.25, maxf(0.5, pace / 1.4))
		else:
			v.play_clip("Idle", 0.3)
			v.rotation.y = lerp_angle(v.rotation.y, 0.0, clampf(dt * 3.0, 0, 1))
		v.position.y = lv.height_at(v.position.x, v.position.z)


func _place(i: int) -> Vector3:
	var h := lv.hero.position
	var side := -1.0 if i % 2 == 0 else 1.0
	var p := Vector3(clampf(h.x, -1.6, 1.6) + side * 2.7, 0, h.z + 2.2 - 2.2 * (i / 2))
	p.y = lv.height_at(p.x, p.z)
	return p


func again() -> void:
	_shoved = 0.0


func robot(w: Object, m: SliceTask) -> bool:
	for q: Dictionary in d.gates:
		if m.d.type == "solve" and m.id in _flag(q.id).d.get("opens", []):
			var tried := false
			for i in 400:
				if q.done:
					break
				if lv.story.talk.is_empty():
					await w._go(Vector3(q.at[0], 0, q.at[1] - 1.9), 0.7)
					await w._press("s_interact")
				else:
					var line: Array = lv.story.talk.lines[maxi(lv.story.at_line, 0)]
					if line[0] == "?": # first a wrong word, then the right one
						var want := func(o: Array) -> bool: return (o[0] == q.right) == tried
						for k in 6:
							if want.call(line[1][lv.story._pick]):
								break
							await w._press("s_down")
							await w.t._frames(4)
						if not tried:
							w.t._check(not _flag(q.id).on, "the gate is shut before " + q.id)
						tried = true
					await w._press("s_interact")
				await w.t._frames(8)
			w.t._check(q.done, "the right word opens " + q.id)
			return true
	return false
