extends RefCounted
## part=camera level=<id>: the robot plays the level while every move of the picture is written down (when, how long
## since the last one, degrees turned and tilted, how much nearer or farther, how fast), and the rules for a calm camera
## in docs/MAKING-LEVELS.md, "A calm camera", are checked. Scenes are left out: there a cut is the language of film.

const TURN_PEAK := 50.0 ## degrees a second the picture may turn at most while he plays
const TILT_PEAK := 40.0
const REST := 8.0 ## seconds of quiet between two turns of the picture
const A_TURN := 20.0 ## from so many degrees on a move counts as a turn
const TURNS_A_MINUTE := 0.5

var t: Node
var lv: SliceLevel
var rows: Array = [] ## each frame: time, yaw, tilt, size of things on the screen (as a logarithm), area, left out?
var _was := Vector3.INF
var _dark := 0.0 ## seconds the picture is black by now while he plays
var _darkest := 0.0
var _dark_at := ""
var _blacks: Array = [] ## when the picture closed in plain play, where, and why
var _shut := false
var _lost := 0 ## frames of play in which he is outside the picture,
var _lost_at := ""
var _hid := 0 ## and in which stone or a roof stands before him
var _hid_at := ""
var _time := 0.0
var _put := 0.0 ## the robot was set down a moment ago: what the picture does then, no player sees


func run(from: Node, level: SliceLevel) -> void:
	t = from
	lv = level
	lv.get_tree().process_frame.connect(_look)
	await load("res://slice/tests/walk_tests.gd").new().run(t, lv)
	lv.get_tree().process_frame.disconnect(_look)
	_report()


func _look() -> void:
	if not is_instance_valid(lv) or lv.cam == null or not lv.cam.current:
		return
	var dt := 1.0 / 60.0
	_time += dt
	var way := -lv.cam.global_basis.z
	var at := lv.hero.global_position
	_put -= dt
	if lv.in_scene(): # from a scene's last picture to the play is a cut of the film
		_put = 0.05
	if _was != Vector3.INF and _was.distance_to(at) > 1.5:
		_put = 1.5
	var skip: bool = lv.in_scene() or lv.stage != "roam" and lv.stage != "boss" or _put > 0.0 or not lv.story.talk.is_empty() or lv.hud.fade.color.a > 0.3 # a talk is cut like a film; a closed picture shows nothing
	_was = at
	var black: bool = lv.hud.fade.color.a > 0.9 and lv.stage in ["roam", "boss"] and not lv.in_scene()
	if black and not _shut:
		_blacks.append("%.1f s%s%s" % [_time, " after a talk" if lv.story._shut >= 0.0 or lv.story._k > 0.0 else " shot" if lv._shot_way > 0 else " area %d" % lv.views.list.find(lv.views.now), " (the robot was set down)" if _put > 0.0 else ""])
	_shut = black
	_dark = _dark + dt if black and not lv.passage.left else 0.0
	if _dark > _darkest:
		_darkest = _dark
		_dark_at = "%.1f s %.0v" % [_time, at]
	if not skip and lv._shot_k <= 0.0 and lv.story._k < 0.5 and not lv.arena.up():
		var see := lv.cam.global_transform.affine_inverse() * (at + Vector3.UP)
		var tall := -see.z * tan(deg_to_rad(lv.cam.fov) * 0.5)
		if see.z > 0.0 or absf(see.y) > tall or absf(see.x) > tall * 16.0 / 9.0:
			_lost += 1
			if _lost % 30 == 1:
				_lost_at += " %.1f s %.0v," % [_time, at]
		elif not lv.world.sees(at + Vector3.UP, lv.cam.global_position):
			_hid += 1
			if _hid % 30 == 1:
				_hid_at += " %.1f s %.0v," % [_time, at]
	var yaw := atan2(way.x, way.z) if Vector2(way.x, way.z).length() > 0.3 else INF
	var far := maxf(lv.cam.global_position.distance_to(at), 0.5)
	rows.append([_time, yaw, asin(clampf(-way.y, -1.0, 1.0)), -log(far * tan(deg_to_rad(lv.cam.fov) * 0.5)), lv.views.list.find(lv.views.now), skip, _why()])


func _why() -> String:
	var w := ""
	if lv._shot_k > 0.0:
		w += " shot"
	if lv._duck > 0.0:
		w += " drop"
	if lv.lookouts.wide > 0.0:
		w += " lookout"
	if lv.arena.up():
		w += " boss"
	if lv._clock < lv._close_until:
		w += " close-up"
	if is_instance_valid(lv.last_blow):
		w += " last-blow"
	if lv.in_scene():
		w += " scene"
	if lv.canopy.up():
		w += " trees"
	if not lv.story.talk.is_empty():
		w += " talk"
	return w


func _still(a: Array, b: Array) -> bool:
	return a[1] == INF or b[1] == INF or maxf(absf(angle_difference(a[1], b[1])), absf(a[2] - b[2])) * 60.0 < deg_to_rad(100.0)


func _report() -> void:
	var moves: Array = [] # each: start, end, yaw, tilt, zoom, peak turn, peak tilt, peak zoom, area before, area after
	var open := []
	var quiet := 0.0
	var snaps := 0
	var cuts := 0
	var great := 0
	var whirls := 0
	var last_cut := -INF
	var all_three := 0
	var played := 0.0
	for i in range(1, rows.size()):
		var a: Array = rows[i - 1]
		var b: Array = rows[i]
		if a[5] or b[5]:
			if not open.is_empty():
				moves.append(open)
				open = []
			continue
		played += 1.0 / 60.0
		var turn := rad_to_deg(angle_difference(a[1], b[1])) if a[1] != INF and b[1] != INF else 0.0
		var tilt := rad_to_deg(b[2] - a[2])
		var zoom: float = b[3] - a[3]
		if maxf(absf(turn), absf(tilt)) * 60.0 > 100.0 and i > 1 and i + 1 < rows.size() and _still(rows[i - 2], a) and _still(b, rows[i + 1]): # one step between two resting frames is a small cut
			turn = 0.0 if absf(turn) <= 9.0 else turn
			tilt = 0.0 if absf(tilt) <= 9.0 else tilt
		var moment: bool = " shot" in b[6] or " boss" in b[6] # a great moment has a camera of its own: listed, not judged
		if absf(turn) > 9.0 or absf(tilt) > 9.0: # a cut: nothing moves in it, so it harms nobody, but in plain play it has no business
			if moment:
				cuts += 1
				if a[0] - last_cut < 0.5:
					whirls += 1
					if whirls % 20 == 1:
						print("    whirl at %.1f s: turn %.0f tilt %.0f %s" % [a[0], turn, tilt, b[6]])
				last_cut = a[0]
			else:
				snaps += 1
				print("    jump at %.1f s: turn %.0f tilt %.0f (from yaw %.2f tilt %.2f), area %d -> %d%s" % [a[0], turn, tilt, a[1], a[2], a[4], b[4], b[6]])
			if not open.is_empty():
				moves.append(open)
				open = []
			continue
		if not moment and absf(turn) * 60.0 > 30.0 and absf(tilt) * 60.0 > 20.0 and absf(zoom) * 60.0 > 0.3:
			all_three += 1
		if moment and maxf(absf(turn), absf(tilt)) * 60.0 > 100.0:
			print("    fast at %.2f s: turn %.0f tilt %.0f%s" % [a[0], turn * 60.0, tilt * 60.0, b[6]])
		var busy := Vector2(turn, tilt).length() * 60.0 > 3.0 or absf(zoom) * 60.0 > 0.06
		if busy:
			if open.is_empty():
				open = [a[0], b[0], 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, a[4], b[4], b[6]]
			open[1] = b[0]
			open[2] += turn
			open[3] += tilt
			open[4] += zoom
			open[5] = maxf(open[5], absf(turn) * 60.0)
			open[6] = maxf(open[6], absf(tilt) * 60.0)
			open[7] = maxf(open[7], absf(zoom) * 60.0)
			open[9] = b[4]
			quiet = 0.0
		elif not open.is_empty():
			quiet += 1.0 / 60.0
			if quiet > 0.5:
				moves.append(open)
				open = []
	if not open.is_empty():
		moves.append(open)
	var big := moves.filter(func(m): return absf(m[2]) > 5.0 or absf(m[3]) > 8.0 or absf(m[4]) > 0.22)
	var turns := big.filter(func(m): return absf(m[2]) >= A_TURN)
	print("  THE PICTURE in %s: %.1f minutes played; it moved %d times, %d of them plainly (%d turns of %d degrees or more, %.0f degrees turned in all)" % [lv.plan.id, played / 60.0, moves.size(), big.size(), turns.size(), A_TURN, turns.reduce(func(s, m): return s + absf(m[2]), 0.0)])
	print("    at    after  lasts  turned  tilted  nearer  fastest turn/tilt  area")
	var last := -INF
	var soon := 0
	var back := 0
	var fast := 0
	var last_turn: Array = []
	for m: Array in big:
		print("  %6.1f %6s %5.1fs %+6.0f° %+6.0f° %+5.0f%% %6.0f°/s %4.0f°/s  %d -> %d%s" % [m[0], "-" if last == -INF else "%.1fs" % (m[0] - last), m[1] - m[0], m[2], m[3], (exp(m[4]) - 1.0) * 100.0, m[5], m[6], m[8], m[9], m[10]])
		last = m[1]
		var moment: bool = " shot" in m[10] or " boss" in m[10]
		if (m[5] > TURN_PEAK or m[6] > TILT_PEAK) and moment:
			great += 1
		elif m[5] > TURN_PEAK or m[6] > TILT_PEAK:
			fast += 1
		if absf(m[2]) >= A_TURN and not moment:
			if not last_turn.is_empty() and m[0] - last_turn[1] < REST:
				soon += 1
				if signf(m[2]) != signf(last_turn[2]):
					back += 1
			last_turn = m
	print("  great moments (a boss, a shot of its own): %d cuts, %d fast moves" % [cuts, great])
	t._check(whirls == 0, "the picture never swings round or jumps twice within half a second, not even in a fight (%d frames)" % whirls)
	t._check(moves.filter(func(m): return m[5] > 100.0 or m[6] > 100.0).is_empty(), "nor does it turn or tilt faster than 100 degrees a second in one")
	print("  the picture closed to black %d times: %s" % [_blacks.size(), ", ".join(_blacks)])
	t._check(_darkest < 2.5, "the picture never stays black while he plays (%.1f s, until %s)" % [_darkest, _dark_at])
	print("  stone or a roof stood before him for %.1f s:%s" % [_hid / 60.0, _hid_at])
	t._check(_lost < 15, "he never leaves the picture (%.1f s:%s)" % [_lost / 60.0, _lost_at])
	t._check(snaps == 0, "the picture never jumps while he plays (%d jumps)" % snaps)
	t._check(fast == 0, "it never turns faster than %d or tilts faster than %d degrees a second (%d moves do)" % [TURN_PEAK, TILT_PEAK, fast])
	t._check(all_three == 0, "it never turns, tilts and comes nearer all at once at speed (%d frames)" % all_three)
	t._check(soon == 0, "%d s of rest lie between two turns (%d come sooner, %d of those straight back)" % [REST, soon, back])
	var plain := turns.filter(func(m): return not (" shot" in m[10] or " boss" in m[10])).size()
	t._check(plain <= maxf(3.0, played / 60.0 * TURNS_A_MINUTE), "few turns in plain play: %d in %.1f minutes" % [plain, played / 60.0])
