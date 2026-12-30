class_name SliceSceneWatch
extends RefCounted
## Watches a scene of the story while it plays (part=scene ... watch, headless) and says what a still cannot show:
## feet in the ground, in the air or sliding, somebody who sinks and gets up again, a jerk of a hand or
## a head, two people inside each other. One line for each picture and person that has something.

const NAMES := {"sinks": "sinks and gets up again, m", "in_ground": "a foot in the ground, m", "in_air": "both feet in the air, m",
	"slides": "a standing foot slides, m", "hand": "a hand jerks, m in one picture", "head": "the head jerks, degrees in one picture", "inside": "two people closer than, m"}

var s: SliceScene
var name_ := ""
var _i := -1
var _old := {}
var _found := {} ## picture and person -> {what: [how much, when]}


func _init(scene: SliceScene, called: String) -> void:
	s = scene
	name_ = called


func _note(id: String, what: String, much: float) -> void:
	var key := "%02d %s" % [_i, id]
	if not _found.has(key):
		_found[key] = {}
	if not _found[key].has(what) or (much < _found[key][what][0] if what == "inside" else much > _found[key][what][0]):
		_found[key][what] = [much, s._t]


func see() -> void:
	if _i < 0 and "heads" in OS.get_cmdline_user_args():
		heads()
	if s._i != _i:
		_i = s._i
		_old.clear()
	if s._t < 0.15: # the cut itself
		return
	var here := {}
	for id: String in s.figs:
		var f: Node = s.figs[id]
		if not f is SliceActor or not f.visible or f.skel == null or f.skel.find_bone("DEF-foot.L") < 0:
			continue
		var n: Dictionary = s._now.get(id, {})
		var up: float = f.global_basis.y.length()
		var b := {}
		for j in ["DEF-foot.L", "DEF-foot.R", "DEF-toe.L", "DEF-toe.R", "DEF-hand.L", "DEF-hand.R", "DEF-spine.003", "DEF-hips", "DEF-head"]:
			var at: int = f.skel.find_bone(j)
			if at >= 0:
				s._bone(id, j) # what is drawn, after hands and feet have been put in their places
				b[j] = (f.skel.get_node("At_" + String(j).validate_node_name()) as Node3D).global_transform
		here[id] = b
		var clip := String(f._clip).trim_prefix("Arms_")
		var hips: Vector3 = b.get("DEF-hips", b["DEF-spine.003"]).origin
		var o: Dictionary = _old.get(id, {})
		if o.is_empty():
			o = {"top": hips.y, "low": hips.y, "b": b, "gone": 0.0, "clip": clip}
			_old[id] = o
			continue
		if o.clip != clip:
			o.clip = clip
			if not clip in ["Idle", "Knees_Down", "Kneel_Down", "Sit_Down", "Bench_Down", "Feet_Down"]:
				o.top = hips.y
				o.low = hips.y
		o.low = minf(o.low, hips.y)
		if o.top - o.low > 0.25 * up and hips.y - o.low > 0.2 * up:
			_note(id, "sinks", hips.y - o.low)
		var still := true
		for w in ["Leap", "Carried", "Climb", "Fall", "Swim", "Fly", "Lying", "Dead"]:
			if clip.contains(w):
				still = false
		if n.get("fallen", 0) or n.has("in_arms") or f.global_position.y - s.lv.ground([f.global_position.x, f.global_position.z]).y > 0.25:
			still = false
		if still:
			var least: float = 99.0
			var glide: float = 99.0
			for side in ["L", "R"]:
				var toe: Vector3 = b["DEF-toe." + side].origin
				var h_: float = toe.y - f.global_position.y
				least = minf(least, minf(h_, b["DEF-foot." + side].origin.y - f.global_position.y - 0.05))
				if h_ < -0.05:
					_note(id, "in_ground", -h_)
				var moved: Vector3 = toe - (o.b["DEF-toe." + side] as Transform3D).origin
				glide = minf(glide, Vector2(moved.x, moved.z).length())
			if glide > 0.006 and not clip.contains("Jog") and not clip.contains("Charge") and not clip.contains("Run"): # one of the two must always stand
				o.gone += glide
				if o.gone > 0.12:
					_note(id, "slides", o.gone)
			else:
				o.gone = maxf(0.0, o.gone - 0.01)
			if least > 0.09 and not clip.begins_with("Jog"):
				_note(id, "in_air", least)
		for side in ["L", "R"]:
			var chest: Transform3D = b["DEF-spine.003"]
			var before: Transform3D = o.b["DEF-spine.003"]
			var far: float = (chest.affine_inverse() * b["DEF-hand." + side].origin).distance_to(before.affine_inverse() * o.b["DEF-hand." + side].origin) * up
			if far > 0.22:
				_note(id, "hand", far)
		var turned: float = rad_to_deg((b["DEF-head"].basis.orthonormalized() as Basis).get_rotation_quaternion().angle_to((o.b["DEF-head"].basis.orthonormalized() as Basis).get_rotation_quaternion()))
		if turned > 16.0:
			_note(id, "head", turned)
		o.b = b
	var ids := here.keys()
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			var a: Vector3 = here[ids[i]]["DEF-spine.003"].origin
			var c: Vector3 = here[ids[j]]["DEF-spine.003"].origin
			if a.distance_to(c) < 0.42:
				_note("%s and %s" % [ids[i], ids[j]], "inside", a.distance_to(c))


## How high everybody's eyes are when he stands, for tools/stage/stage.py ("heads" on the command line).
func heads() -> void:
	var l := []
	for id: String in s.figs:
		var f: Node = s.figs[id]
		if f is SliceActor and f.skel and f.skel.find_bone("DEF-head") >= 0:
			l.append('"%s": %.2f' % [id, (f.skel.get_bone_global_rest(f.skel.find_bone("DEF-head")).origin.y + 0.10) * f.skel.global_basis.y.length()])
	print("HEADS ", ", ".join(l))


func tell() -> void:
	print("WATCH ", name_, ": ", "nothing wrong" if _found.is_empty() else "")
	var keys := _found.keys()
	keys.sort()
	for k in keys:
		var l := []
		for w in _found[k]:
			l.append("%s %.2f at %.1f s" % [NAMES[w], _found[k][w][0], _found[k][w][1]])
		print("  picture ", k, ": ", "; ".join(l))
