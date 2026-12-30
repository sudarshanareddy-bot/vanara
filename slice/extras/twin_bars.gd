extends SliceExtra
## Bronze bars that stand round a court of the Ashvins until its turn comes, then sink into the ground for good.
##   {"do": "twin_bars", "id", "at": [x, z] the gate, where the way comes in, "runs": [[x0, z0, x1, z1], ...] where the
##    bars stand, "when": facts that open them, "why": what the screen says when he comes near while they are shut,
##    "tall": metres over the gate's ground}
## Nobody climbs them, nobody jumps over (solid far higher than they look), and the twin is not sent through them
## (powers.gd asks `parts()`). `on` is true once they are open.

const SINK := 2.8 ## seconds
const WAIT := 3.6 ## the great door shows its bar first (twin_works.gd show_bar)

var _move: Node3D
var _boxes: Array = []
var _lines: Array = [] ## [Vector2, Vector2]
var _deep := 0.0 ## how far everything must sink to be gone
var _k := 0.0 ## 0 shut, 1 gone
var _wait := -1.0
var _told := false
var _shown := false
var _was := Vector3.INF
var _gate_dir := Vector2.RIGHT
var _light: OmniLight3D


func first() -> Dictionary:
	return {"runs": [], "when": [], "why": "", "tall": 7.0}


func keeps_clear(x: float, z: float) -> bool:
	return _far(Vector2(x, z)) < 2.6


func _far(p: Vector2) -> float:
	var best := INF
	for r in d.runs:
		var a := Vector2(r[0], r[1])
		var b := Vector2(r[2], r[3])
		best = minf(best, p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)))
	return best


## Where the bars stand while they are shut: for the power that would send somebody through them.
func parts() -> Array:
	return [] if on else _lines


func crossed(a: Vector3, b: Vector3) -> bool:
	for l in parts():
		if Geometry2D.segment_intersects_segment(Vector2(a.x, a.z), Vector2(b.x, b.z), l[0], l[1]) != null:
			return true
	return false


func rock_holds(p: Vector3) -> int:
	return -1 if not on and _far(Vector2(p.x, p.z)) < 1.6 else 0


func stands_open() -> void:
	_open_now()


func begin() -> void:
	var tall := float(d.tall)
	var m := SliceMason.new()
	_move = Node3D.new()
	add_child(_move)
	var gate := Vector2(d.at[0], d.at[1])
	var sills := SliceMason.new()
	for r in d.runs:
		var a := Vector2(r[0], r[1])
		var b := Vector2(r[2], r[3])
		_lines.append([a, b])
		var long := a.distance_to(b)
		var dir := (b - a) / long
		if gate.distance_to(Geometry2D.get_closest_point_to_segment(gate, a, b)) < 0.6:
			_gate_dir = dir
		var n := maxi(2, int(long / 0.55))
		for i in n + 1:
			var q := a.lerp(b, float(i) / n)
			var gy := lv.world.height(q.x, q.y) - position.y
			var top := maxf(tall, gy + 3.2)
			var near := absf((q - gate).dot(dir)) < 2.0 and absf((q - gate).dot(dir.orthogonal())) < 0.6 # the leaves of the gate are taller and gilded
			var at_ := Vector3(q.x - position.x, 0, q.y - position.z)
			_deep = maxf(_deep, top + (0.9 if near else 0.0) - gy)
			m.bar("bronze", at_ + Vector3(0, gy - 0.7, 0), at_ + Vector3(0, top + (0.5 if near else 0.0), 0), 0.07 if near else 0.055)
			m.turned("gold", at_ + Vector3(0, top + (0.5 if near else 0.0), 0), [[0.05, 0], [0.13, 0.1], [0.0, 0.45]], 6)
			if i % 3 == 0 and i < n: # a sill of stone that stays, following the ground
				var q2 := a.lerp(b, minf(float(i + 3) / n, 1.0))
				var gy2 := lv.world.height(q2.x, q2.y) - position.y
				var mid := (q + q2) * 0.5
				sills.box("stone", Vector3(mid.x - position.x, minf(gy, gy2) - 0.5, mid.y - position.z), Vector3(q.distance_to(q2) + 0.1, maxf(gy, gy2) - minf(gy, gy2) + 0.62, 0.5), 0.0, -dir.angle())
		for y in [tall - 0.5, tall - 2.4, tall - 4.3]:
			m.bar("bronze", Vector3(a.x - position.x, y, a.y - position.z), Vector3(b.x - position.x, y, b.y - position.z), 0.05)
		_boxes.append(lv.world.add_box((a + b) * 0.5, Vector2(long * 0.5 + 0.3, 0.4), -dir.angle(), position.y - 30.0, position.y + tall + 30.0))
	# the gate: a great lotus on its leaves, two posts that stay
	var side := Vector3(_gate_dir.x, 0, _gate_dir.y)
	m.at = Transform3D(Basis(side, side.cross(Vector3.UP), Vector3.UP), Vector3(0, 2.3, 0))
	m.lotus("gold", Vector3(0, 0.09, 0), 0.75, 12, "bronze")
	m.lotus("gold", Vector3(0, -0.09, 0), 0.75, 12, "bronze")
	m.at = Transform3D()
	m.put(_move, 220.0)
	for s in [-1.0, 1.0]:
		var foot: Vector3 = side * float(s) * 2.45
		var gy := lv.world.height(position.x + foot.x, position.z + foot.z) - position.y
		sills.box("deep", foot + Vector3(0, gy - 0.8, 0), Vector3(1.5, 1.2, 1.5))
		sills.pillar(foot + Vector3(0, gy + 0.4, 0), 4.2, 0.3)
		sills.tower(foot + Vector3(0, gy + 4.6, 0), 1.5, 1.5, 2)
	sills.put(self, 220.0)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.74, 0.36)
	_light.light_energy = 1.6
	_light.omni_range = 7.0
	_light.position = Vector3(0, 3.0, 0)
	add_child(_light)
	if lv.story.holds(d.when):
		_open_now()


func _open_now() -> void:
	on = true
	_k = 1.0
	_wait = -1.0
	_place()


func _place() -> void:
	_move.position.y = -(_deep + 0.6) * smoothstep(0.0, 1.0, _k)
	_move.visible = _k < 1.0
	_light.visible = _k < 1.0
	for b in _boxes:
		b.y1 = position.y + (float(d.tall) + 30.0 if _k < 0.75 else -30.0)


func tick(dt: float) -> void:
	if on and _k >= 1.0:
		return
	var h := lv.hero
	if not on:
		if lv.story.holds(d.when):
			on = true
			_wait = WAIT
			lv.progress.want()
		else:
			# whatever throws him at them (a fall from the ridge, a slide): nobody comes through
			if _was != Vector3.INF and _was.distance_to(h.position) < 3.0 and crossed(_was, h.position): # not when he wakes at a lamp
				h.position = lv.world.collide(_was, 0.5).p
				h.mover.place(h.position)
			_was = h.position
			var far := Vector2(h.position.x - position.x, h.position.z - position.z).length()
			if far < 6.5 and not _told and d.why != "":
				_told = true
				lv.hud.toast(d.why, true)
				lv.audio.play_at("click", position, -4.0, 0.6)
			elif far > 14.0:
				_told = false
		return
	# its turn has come: the picture goes to the gate, and the bars sink
	if _wait > 0.0:
		_wait -= dt
		if _wait <= 0.0:
			lv.audio.play_at("slam", position, 0.0, 0.6)
			lv.hud.toast("The bars sink: the way is open", true)
		return
	_k = minf(_k + dt / SINK, 1.0)
	_place()
	var out := Vector3(-_gate_dir.y, 0, _gate_dir.x) # the side he comes from is the one he stands nearer to
	if out.dot(h.position - position) < 0.0:
		out = -out
	if not SliceViews.calm and (_shown or h.position.distance_to(position) > 14.0): # who stands before it sees it anyway; a calm camera stays with him, the words and the sound say it
		_shown = true
		lv.frame_shot(position + out * 15.0 + Vector3(0, 8.0, 0), position + Vector3(0, 2.2, 0), 42.0, 1.0, 1.4)


func memory() -> Dictionary:
	return {"on": on}


func recall(m: Dictionary) -> void:
	super(m)
	if on:
		_open_now()
