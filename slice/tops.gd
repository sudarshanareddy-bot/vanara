class_name SliceTops
extends RefCounted
## How high things are, so that the sign of an objective floats over the top of
## whatever stands there: over a head (and it goes with him), over a jar, over the
## roof of a gate, over the middle of an open place. Used by hud.gd.

const NEAR := 0.9 ## metres: what stands this close to the place is meant
const OPEN := 2.2 ## over a place where nothing stands

var lv: SliceLevel
var _tall := {} ## a thing's instance id -> how far its top is above its own middle
var _was := {} ## objective -> the last place of its sign, so that it glides


func _init(level: SliceLevel) -> void:
	lv = level


## The point the sign floats over. key: a name for this objective and place.
func over(at: Vector3, key: String, dt: float) -> Vector3:
	var p := Vector3(at.x, top(at), at.z)
	if _was.has(key):
		var w: Vector3 = _was[key]
		if Vector2(w.x - p.x, w.z - p.z).length() < 2.0 and absf(w.y - p.y) < 2.5:
			p.y = lerpf(w.y, p.y, 1.0 - exp(-8.0 * dt)) # a nod of the head must not shake it
	_was[key] = p
	return p


func top(at: Vector3) -> float:
	var best := -INF
	for a: Node3D in _people():
		if _here(a, at):
			best = maxf(best, head(a))
	if best > -INF:
		return best
	for n in _things():
		if _here(n, at):
			best = maxf(best, n.global_position.y + _height(n))
	var ground := lv.height_at(at.x, at.z)
	var roof: float = lv.world.floor_at(Vector3(at.x, ground, at.z), 60.0, false).y
	if roof > ground + 0.4:
		best = maxf(best, roof)
	for m in lv.missions:
		if not m.done and not m.waits():
			best = maxf(best, m.top_of(at))
	return best if best > at.y + 0.1 else maxf(at.y, ground) + OPEN


func _here(n: Node3D, at: Vector3) -> bool:
	return is_instance_valid(n) and n.is_visible_in_tree() and Vector2(n.global_position.x - at.x, n.global_position.z - at.z).length() < NEAR and absf(n.global_position.y - at.y) < 3.0


func _people() -> Array:
	var out: Array = lv.demons.filter(func(d): return is_instance_valid(d) and not d.dead)
	out.append_array(lv.allies.band)
	for c in lv.story._cast.values():
		if is_instance_valid(c.get("fig")):
			out.append(c.fig)
	for m in lv.missions:
		if not m.done:
			out.append_array(m.find_children("*", "SliceActor", true, false))
	return out


func _things() -> Array:
	var out: Array = []
	out.append_array(lv.lamps)
	for t in lv.loose.all:
		if is_instance_valid(t.node):
			out.append(t.node)
	for m in lv.missions:
		if not m.done and not m.waits():
			out.append_array(m.get_children().filter(func(c): return c is Node3D and not c is SliceActor))
	return out


## The crown of someone's head as he stands, sits or lies just now.
func head(a: Node3D) -> float:
	var sk: Skeleton3D = a.skel if a is SliceActor else null
	var i := sk.find_bone("DEF-head") if sk else -1
	if i < 0:
		return a.global_position.y + _height(a)
	var g := sk.global_transform
	var tall := (g.basis * sk.get_bone_global_rest(i).origin).length()
	return (g * sk.get_bone_global_pose(i).origin).y + tall * 0.24


## Measured once from its meshes. Light and fire do not count.
func _height(n: Node3D) -> float:
	var id := n.get_instance_id()
	if not _tall.has(id):
		var y := 0.0
		var to := Transform3D(Basis(), n.global_position).affine_inverse()
		for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false) + ([n] if n is MeshInstance3D else []):
			if m.mesh and m.is_visible_in_tree():
				y = maxf(y, (to * m.global_transform * m.get_aabb()).end.y)
		_tall[id] = y
	return _tall[id]
