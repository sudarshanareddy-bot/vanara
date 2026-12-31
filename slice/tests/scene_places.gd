class_name SliceScenePlaces
extends RefCounted
## Looks at a scene in its real level (part=scene ... places, headless; tools/stage/places.sh for all of them) and names what
## spoils a picture: a movement that is not baked for that person, the camera inside a body, a wall or leaves, a speaker who
## is hidden or not in the picture, somebody on a roof, in a trunk or in the crown of a tree, or under the ground.

const LOOKS_EVERY := 3 ## frames; at --fixed-fps 8 that is about three times a second
const SHARE := 0.35 ## of the looks at one picture: less than that passes by

var s: SliceScene
var name_ := ""
var _n := 0
var _i := -1
var _looks := {} ## picture -> how often it was looked at
var _found := {} ## [picture, what is wrong] -> [how often, how much]
var _up := {} ## who has been put somewhere above the ground on purpose
var _others: Array = [] ## people of the level who are no part of the scene


func _init(scene: SliceScene, called: String) -> void:
	s = scene
	name_ = called


func _note(what: String, much := 0.0, always := false) -> void:
	var key := "%02d|%s" % [_i, what]
	var f: Array = _found.get(key, [0, much, false])
	_found[key] = [f[0] + 1, maxf(f[1], much), always]


static func _part(p: Vector3, a: Vector3, b: Vector3) -> float: # from p to the line a-b
	return p.distance_to(Geometry3D.get_closest_point_to_segment(p, a, b))


func _body(f: SliceActor) -> Array: # hips, head, his size
	var sk := f.skel
	var hips := sk.find_bone("DEF-hips")
	var head := sk.find_bone("DEF-head")
	if head < 0:
		return []
	var top := sk.global_transform * sk.get_bone_global_pose(head).origin
	var low := sk.global_transform * sk.get_bone_global_pose(hips).origin if hips >= 0 else f.global_position
	return [low, top + (top - low).normalized() * 0.08, sk.global_basis.y.length()]


## The tree in whose leaves this point is, or null: leaves grow round the ends of its branches.
func _leaves(p: Vector3) -> SliceWorld.Perch:
	for c: SliceWorld.Perch in s.lv.world.near_perches(p, 16.0):
		if c.wide < 0.7 or c.closed:
			continue
		for l in c.limbs:
			if l.nexts.is_empty() and l.b.y - c.foot.y > 1.2 and _part(p, l.at(l.length * 0.4), l.b) < clampf(c.wide * 0.24, 0.5, 1.1):
				return c
	return null


func see() -> void:
	_n += 1
	if _n == 1 and "trees" in OS.get_cmdline_user_args(): # what grows near it, in the scene's own directions
		for c: SliceWorld.Perch in s.lv.world.near_perches(s._mid, 24.0):
			var v := s._turn.inverse() * (c.top - s._mid)
			var w_ := s._turn.inverse() * (c.foot - s._mid)
			print("  TREE %s, foot [%.1f, %.1f], top [%.1f, %.1f] %.1f high, wide %.1f; in the level at %s" % [c.kind, w_.x, w_.z, v.x, v.z, c.top.y - s._mid.y, c.wide, c.foot])
	if s._i != _i:
		_i = s._i
		for id: String in s.d.cast:
			var at: Array = s.d.cast[id].get("at", [0, 0])
			if _i == 0 and at.size() == 3 and at[1] != 0:
				_up[id] = true
			for k in ["from", "go"]:
				var to: Variant = s.d.shots[_i].get("do", {}).get(id, {}).get(k)
				if to is Array:
					_up[id] = to[0] is String or to[1] != 0
		_others = s.lv.find_children("*", "Node3D", true, false).filter(func(n: Node) -> bool: return n is SliceActor and not n in s.figs.values() and n.skel != null)
		_clips()
		return
	if _n % LOOKS_EVERY or s._t < 0.4:
		return
	_clips()
	_looks[_i] = _looks.get(_i, 0) + 1
	var cam := s.lv.get_viewport().get_camera_3d()
	var eye := cam.global_position
	var shot: Dictionary = s.d.shots[_i]
	var w := s.lv.world
	var bodies := {}
	for id: String in s.figs:
		var f: Node = s.figs[id]
		if f is SliceActor and f.is_visible_in_tree() and f.skel:
			var b := _body(f)
			if not b.is_empty():
				bodies[id] = b
	for f in _others:
		if is_instance_valid(f) and f.is_visible_in_tree():
			var b := _body(f)
			if not b.is_empty() and b[1].distance_to(eye) < 40.0:
				bodies["(%s, not of the scene)" % f.name] = b
	for id: String in bodies:
		if _part(eye, bodies[id][0], bodies[id][1]) < 0.33 * bodies[id][2]:
			_note("the camera is inside " + id)
	if not s.room:
		if w.in_stone(eye):
			_note("the camera is inside a wall")
		if _leaves(eye):
			_note("the camera is in the leaves of " + _leaves(eye).kind)
	# whom the picture is about
	var seen: Array = shot.get("heads", []).duplicate()
	if shot.get("speaker", "") != "" and not shot.speaker in seen:
		seen.append(shot.speaker)
	if shot.at[0] is String and not shot.at[0] in seen:
		seen.append(shot.at[0])
	for c in shot.get("cues", []): # who has begun to speak by now
		if c[1] is String and c[1] == "says" and s._t > float(c[0]) and String(c[2]).to_lower() in bodies and not String(c[2]).to_lower() in seen:
			seen.append(String(c[2]).to_lower())
	var size := cam.get_viewport().get_visible_rect().size
	for id in seen:
		if not id in bodies:
			continue
		var head: Vector3 = bodies[id][1]
		if cam.is_position_behind(head):
			_note(id + " is behind the camera")
			continue
		var at := cam.unproject_position(head) / size
		if at.x < 0.02 or at.x > 0.98 or at.y < 0.05 or at.y > 0.92:
			_note(id + "'s head is out of the picture")
			continue
		var far := eye.distance_to(head)
		for o: String in bodies:
			if o == id:
				continue
			var chest: Vector3 = bodies[o][0].lerp(bodies[o][1], 0.75)
			var line := Geometry3D.get_closest_points_between_segments(eye, eye.lerp(head, 0.97), chest, bodies[o][1])
			if line[0].distance_to(line[1]) < 0.13 * bodies[o][2] and eye.distance_to(line[0]) < far - 0.25:
				_note("%s is hidden behind %s" % [id, o])
		if s.room:
			continue
		for k in range(1, 12):
			var c := _leaves(eye.lerp(head, k / 12.0))
			if c:
				_note("%s is hidden by the leaves of %s" % [id, c.kind])
				break
		for b: SliceWorld.Box in w.near_boxes(eye.lerp(head, 0.5)) + w.near_boxes(head):
			if not b.clear and b.crosses(eye, eye.lerp(head, 0.95)):
				_note(id + " is hidden by something that is built")
				break
	# where they stand
	if s.room:
		return
	for id: String in s.figs:
		var f: Node3D = s.figs[id]
		if not (f is SliceActor or f is SliceChariot) or not f.is_visible_in_tree():
			continue
		var n: Dictionary = s._now.get(id, {})
		var c: Dictionary = s.d.cast[id]
		var p := f.global_position
		var clip := String(n.get("clip", ""))
		if c.has("rides") or n.get("in_arms") != null or n.get("worn") != null or ["Leap", "Soar", "Mountain", "Fly", "Fall", "Swim", "Climb", "Carried"].any(func(q): return clip.contains(q)):
			continue
		var free: bool = n.has("go") and (n.go[0] is String or n.go[1] != 0) or n.get("from") is Array and (n.from[0] is String or n.from[1] != 0)
		var land := w.height(p.x, p.z)
		if not free and not _up.get(id, false):
			if s.figs.values().any(func(q): return q is SliceChariot and q.global_position.distance_to(p) < 3.0): # up on its floor
				pass
			elif p.y - s._mid.y > 1.7:
				_note(id + " stands high over the others, on a roof? m", p.y - s._mid.y)
			elif p.y - land > 0.5 and not s.d.get("floor", false) and s.d.get("even") == null and not w.in_stone(p + Vector3.DOWN * 0.3):
				_note(id + " stands over the ground, m", p.y - land)
			if land - p.y > 0.3:
				_note(id + " stands in the ground, m", land - p.y)
		if w.in_stone(p + Vector3.UP * 0.9):
			_note(id + " stands inside something that is built")
		for l: SliceWorld.Limb in w.near_limbs(p + Vector3.UP):
			if l.ra >= 0.09 and _part(p + Vector3.UP, l.a, l.b) < l.ra + 0.1:
				_note(id + " stands in a trunk")
				break
		var tall := 3.0 if f is SliceChariot else 1.7
		var c_ := _leaves(p + Vector3.UP * tall)
		if c_:
			_note("%s stands in the leaves of %s" % [id, c_.kind])


## Is every movement that is asked for baked for the one who shall make it?
func _clips() -> void:
	for id: String in s.figs:
		var f: Node = s.figs[id]
		if not f is SliceActor or f.anim == null:
			continue
		var clip := String(s._now.get(id, {}).get("clip", "Idle"))
		var own: String = f.anim_names.get(clip, clip)
		if not f.anim.has_animation(own) and not f.anim.has_animation("Arms_" + clip):
			_note("%s has no movement %s" % [id, clip], 0.0, true)


func tell() -> void:
	var out := []
	for k: String in _found:
		var i := int(k.get_slice("|", 0))
		var f: Array = _found[k]
		if f[2] or f[0] >= maxf(1.0, SHARE * _looks.get(i, 1)):
			out.append("  picture %s: %s%s" % [k.get_slice("|", 0), k.get_slice("|", 1), " %.1f" % f[1] if f[1] > 0.0 else ""])
	out.sort()
	print("PLACES ", name_, ": ", "nothing wrong" if out.is_empty() else "")
	for l in out:
		print(l)
