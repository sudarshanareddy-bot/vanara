extends SliceExtra
## Small lines on the way: somebody says something when Angada comes by, or when he has not got on for a while.
## says: [{"when": [facts], "at": [x, z] or [], "r": metres, "stuck": seconds he must have stood about here (0: at once),
##   "lines": [[who, words, seconds], ...]}]

const ONE := {"when": [], "at": [], "r": 8.0, "stuck": 0.0, "lines": []}
var _all: Array = []
var _been: Array = []
var _heard := {}
var _queue: Array = []
var _t := 0.0


func first() -> Dictionary:
	return {"says": []}


func begin() -> void:
	for s in d.says:
		_all.append(SlicePlan.filled(s, ONE))
		_been.append(0.0)


func tick(dt: float) -> void:
	_t -= dt
	var h := lv.hero
	var fight: bool = lv.demons.any(func(e): return is_instance_valid(e) and not e.dead and not e.unaware() and e.state != "dormant" and e.position.distance_to(h.position) < 16.0)
	if fight:
		return
	if _t <= 0.0 and not _queue.is_empty():
		var l: Array = _queue.pop_front()
		_t = float(l[2]) + 0.4
		var fig: Node3D = h if l[0] == "angada" else lv.story.fig_of(l[0])
		lv.hud.say(SliceStory.read("people").get(l[0], {"name": l[0].capitalize()}).name, l[1], l[2], fig if is_instance_valid(fig) else null)
	for i in _all.size():
		var s: Dictionary = _all[i]
		if _heard.has(i) or not lv.story.holds(s.when):
			continue
		if not s.at.is_empty() and Vector2(h.position.x - s.at[0], h.position.z - s.at[1]).length() > s.r:
			continue
		_been[i] += dt
		if _been[i] >= s.stuck:
			_heard[i] = true
			_queue.append_array(s.lines)


func memory() -> Dictionary:
	return {"heard": _heard.keys()}


func recall(m: Dictionary) -> void:
	for i in m.get("heard", []):
		_heard[int(i)] = true
