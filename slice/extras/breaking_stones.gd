extends SliceExtra
## Stones in the surf, one behind the other out to sea. Each cracks and sinks as he leaves it, or when he waits on it too
## long. Whoever falls is washed back to the shore, and the stones rise again. On the last one there is no way back: done.
## The last one stays where it is: the scene that follows is played on it.
##   stones: [[x, z, radius, metres above the water], ...]   back: [x, z] on the shore   "when": facts before they stand there

const WAITS := 5.0 ## seconds a stone bears him
const DEEP := 7.0

var stones: Array = []
var _shown := false
var _wet := 0.0
var _stay := 0.0
var _out := false ## he has set foot on one


func first() -> Dictionary:
	return {"stones": [], "back": [0, 0], "when": []}


func begin() -> void:
	top_level = true
	global_position = Vector3.ZERO
	for i in d.stones.size():
		var q: Array = d.stones[i]
		var hold := Node3D.new()
		add_child(hold)
		var m := SliceRockwork.put(hold, SliceRockwork.stack(q[2], DEEP + q[3], 60 + i), SliceRockwork.stuff(Color(0.5, 0.47, 0.43), 0.45))
		m.rotation.y = i * 1.3
		var weed := SliceRockwork.put(hold, SliceRockwork.stack(float(q[2]) * 1.03, 0.55, 80 + i), SliceRockwork.stuff(Color(0.2, 0.3, 0.14), 0.7)) # what the tide has left on it
		weed.rotation.y = i * 1.3
		weed.position.y = -float(q[3]) + 0.35
		var b := lv.world.add_box(Vector2(q[0], q[1]), Vector2.ONE * float(q[2]) * 0.8, 0.4 * i, -20.0, -19.0)
		stones.append({"n": hold, "at": Vector3(q[0], SliceCountry.WATER + float(q[3]), q[1]), "r": float(q[2]), "box": b, "down": 0.0, "stood": 0.0, "trod": false, "gone": false})
		_lay(stones[-1])


func _lay(s: Dictionary) -> void:
	var sunk: float = s.down * s.down * DEEP
	var shiver: float = sin(lv.elapsed * 47.0) * 0.03 * clampf(s.stood - 1.5, 0.0, 1.0) if s.down <= 0.0 else sin(lv.elapsed * 31.0) * 0.06 * (1.0 - s.down)
	s.n.position = s.at - Vector3(0, sunk if _shown else 40.0, 0) + Vector3(shiver, 0, shiver * 0.6)
	s.n.rotation = Vector3(0.16, 0, 0.11) * s.down
	s.n.visible = _shown
	var top: float = s.n.position.y if _shown and s.down < 0.35 else -19.0
	if s.box.y1 != top:
		s.box.y1 = top
		s.box.y0 = top - 5.0
		lv.world.moved(s.box)


func _on(s: Dictionary) -> bool:
	var h := lv.hero
	return h.mover.grounded() and absf(h.position.y - s.at.y) < 0.8 and Vector2(h.position.x - s.at.x, h.position.z - s.at.z).length() < s.r + 0.2


func tick(dt: float) -> void:
	if on or d.has("opens") and lv.story.holds(["done:" + String(d.opens[0])]): # only the last rock is left in the sea
		if not _shown:
			_shown = true
		for s in stones:
			if s == stones[-1]:
				_lay(s)
			else:
				s.n.visible = false
				if s.box.y1 != -19.0:
					s.box.y1 = -19.0
					s.box.y0 = -24.0
					lv.world.moved(s.box)
		return
	var now: bool = lv.story.holds(d.when)
	if now != _shown:
		_shown = now
		_rise()
	if not _shown:
		return
	var h := lv.hero
	for i in stones.size():
		var s: Dictionary = stones[i]
		var last := i == stones.size() - 1
		if _on(s):
			s.trod = true
			_out = true
			s.stood += dt
			if last:
				if s.stood > 1.6 and not on:
					finish()
				continue
			if s.stood > WAITS:
				_breaks(s)
		elif s.trod and not last:
			_breaks(s)
		if s.gone:
			s.down = minf(1.0, s.down + dt / 1.7)
		_lay(s)
	var falls := _out and h.position.y < SliceCountry.WATER - 0.2 and not h.mover.grounded() or _out and h.mover.state == "swim"
	_wet = _wet + dt if falls else 0.0
	if _wet > 0.4:
		_wet = 0.0
		SliceFx.splash(lv, Vector3(h.position.x, SliceCountry.WATER, h.position.z), 2.4)
		_rise()
		lv.stand_at(lv.ground(d.back))
	elif _out and h.mover.grounded() and h.position.distance_to(lv.ground(d.back)) < 5.0:
		_rise()


func _breaks(s: Dictionary) -> void:
	if s.gone:
		return
	s.gone = true
	lv.kick(0.25)
	lv.audio.play_at("slam", s.at, -1.0, 0.7)
	SliceFx.burst(lv, s.at, "dust", Vector3.UP, 1.0)
	SliceFx.splash(lv, Vector3(s.at.x, SliceCountry.WATER, s.at.z), 3.0)


func _rise() -> void:
	_out = false
	for s in stones:
		s.merge({"down": 0.0, "stood": 0.0, "trod": false, "gone": false}, true)
		_lay(s)


func again() -> void:
	_rise()


## Where one can stand: for the search robot (y, x, z as in gate_tower.gd).
func steps() -> Array:
	return stones.map(func(s): return s.at)


func sign_at() -> Vector3:
	return stones[-1].at + Vector3(0, 1.5, 0)
