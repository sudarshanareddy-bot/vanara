class_name SliceNoteEye
extends Node
## The free camera of a note (notes.gd): it starts where the game's own camera stands, flies round while the land stands
## still, finds the spot and the thing under a click, and tells where it is in numbers that the game's camera can copy.

const FAR := 90.0 ## metres it may go from where it began
const PACE := 11.0

var cam: Camera3D
var was: Camera3D ## the game's own
var lv: SliceLevel
var building := false ## from above, in the level builder
var _first := Vector3.ZERO
var _yaw := 0.0
var _pitch := 0.0
var _things: Array = []


func begin(level: SliceLevel, from: Camera3D) -> void:
	lv = level
	was = from
	cam = Camera3D.new()
	for p in ["fov", "near", "far", "cull_mask", "environment", "attributes", "h_offset", "v_offset", "keep_aspect", "projection", "size"]:
		cam.set(p, was.get(p))
	add_child(cam)
	_first = was.global_position
	home()
	cam.make_current()


func home() -> void:
	cam.global_transform = was.global_transform.orthonormalized()
	_yaw = cam.rotation.y
	_pitch = cam.rotation.x


func end() -> void:
	if is_instance_valid(was):
		was.make_current()


## move: right, up, ahead; look: in radians.
func fly(move: Vector3, look: Vector2, dt: float) -> void:
	if look != Vector2.ZERO:
		_yaw = wrapf(_yaw + look.x, -PI, PI)
		_pitch = clampf(_pitch + look.y, -1.5, 1.35)
		cam.rotation = Vector3(_pitch, _yaw, 0)
	if move == Vector3.ZERO:
		return
	var ahead := Vector3(-sin(_yaw), 0, -cos(_yaw))
	var right := Vector3(cos(_yaw), 0, -sin(_yaw))
	_go(cam.global_position + (right * move.x + Vector3.UP * move.y + ahead * move.z) * PACE * dt * (3.0 if building else 1.0))


## The wheel: straight to what is looked at.
func nearer(by: float) -> void:
	_go(cam.global_position - cam.global_basis.z * by)


func _go(to: Vector3) -> void:
	to = _first + (to - _first).limit_length(FAR)
	to.y = maxf(to.y, lv.height_at(to.x, to.z) + 0.6)
	cam.global_position = to


## The camera in plain numbers. "away", "above" and "side" are seen from Angada.
func numbers(c: Camera3D) -> Dictionary:
	var p := c.global_position
	var out := {"at": _round(p), "turned": roundi(rad_to_deg(c.global_rotation.y)), "looks_down": roundi(-rad_to_deg(c.global_rotation.x)), "angle_of_view": snappedf(c.fov, 0.1)}
	if not building:
		var gap := p - lv.hero.global_position
		out.away = snappedf(gap.length(), 0.1)
		out.above = snappedf(gap.y, 0.1)
		out.side = [snappedf(gap.x, 0.1), snappedf(gap.z, 0.1)]
	return out


static func _round(p: Vector3) -> Array:
	return [snappedf(p.x, 0.1), snappedf(p.y, 0.1), snappedf(p.z, 0.1)]


# ------------------------------------------------------------------ what is under the pointer
## {at: Vector3, thing: what it is called, part: its place in the tree of nodes}
func under(p: Vector2) -> Dictionary:
	var from := cam.project_ray_origin(p)
	var dir := cam.project_ray_normal(p)
	var best := _ground(from, dir)
	var node: Node = null
	var ids := RenderingServer.instances_cull_ray(from, from + dir * minf(best, 400.0), cam.get_world_3d().scenario)
	for id in ids:
		var o := instance_from_id(id) as GeometryInstance3D
		if o == null or not o.is_visible_in_tree():
			continue
		var d := INF
		if o is MeshInstance3D and o.mesh:
			d = _body(o, from, dir) if o.skin or not o.skeleton.is_empty() and o.get_node_or_null(o.skeleton) is Skeleton3D else _mesh(o.mesh, o.global_transform, from, dir)
		elif o is MultiMeshInstance3D and o.multimesh and o.multimesh.mesh and o.multimesh.transform_format == MultiMesh.TRANSFORM_3D:
			d = _many(o, from, dir, best)
		if d < best:
			best = d
			node = o
	if best == INF:
		best = 60.0
	var at := from + dir * best
	return {"at": at, "thing": _called(node, at), "part": str(lv.get_path_to(node)).left(160) if node and lv.is_ancestor_of(node) else ""}


func _ground(from: Vector3, dir: Vector3) -> float:
	var t := 0.0
	var step := 0.5
	while t < 500.0:
		var q := from + dir * t
		if q.y < maxf(lv.height_at(q.x, q.z), SliceWorld.WATER):
			if step < 0.02:
				return t
			t -= step
			step *= 0.25
		t += step
	return INF


func _mesh(m: Mesh, tf: Transform3D, from: Vector3, dir: Vector3) -> float:
	if is_zero_approx(tf.basis.determinant()):
		return INF
	var tm := m.generate_triangle_mesh()
	if tm == null:
		return INF
	var inv := tf.affine_inverse()
	var hit := tm.intersect_ray(inv * from, (inv.basis * dir).normalized())
	return INF if hit.is_empty() else from.distance_to(tf * (hit.position as Vector3))


## Someone with limbs: a pillar where he stands is near enough.
func _body(o: MeshInstance3D, from: Vector3, dir: Vector3) -> float:
	var box := o.global_transform * o.get_aabb()
	var sk := o.get_node_or_null(o.skeleton) as Node3D
	var foot := sk.global_position if sk else box.get_center() - Vector3(0, box.size.y * 0.5, 0)
	var tall := clampf(box.size.y, 0.5, 14.0)
	var near := Geometry3D.get_closest_points_between_segments(from, from + dir * 300.0, foot, foot + Vector3(0, tall, 0))
	return from.distance_to(near[0]) if near[0].distance_to(near[1]) < tall * 0.28 else INF


func _many(o: MultiMeshInstance3D, from: Vector3, dir: Vector3, best: float) -> float:
	var mm := o.multimesh
	var n := mm.instance_count if mm.visible_instance_count < 0 else mm.visible_instance_count
	if n > 4000 or mm.mesh.get_aabb().size.length() < 0.25: # grass
		return INF
	var box := mm.mesh.get_aabb()
	var mid := box.get_center()
	var r := box.size.length() * 0.5
	for i in n:
		var tf := o.global_transform * mm.get_instance_transform(i)
		var c := tf * mid
		var along := dir.dot(c - from)
		var big := r * tf.basis.get_scale().abs().x * 1.2
		if along < -big or along - big > best or from.distance_squared_to(c) - along * along > big * big:
			continue
		best = minf(best, _mesh(mm.mesh, tf, from, dir))
	return best


## The level's own word for it: somebody who stands there, or what the level builder calls the nearest thing.
func _called(node: Node, at: Vector3) -> String:
	if at.distance_to(lv.hero.global_position + Vector3(0, 0.9, 0)) < 1.4 and not building:
		return "Angada"
	for d in lv.demons:
		if is_instance_valid(d) and d.visible and at.distance_to(d.global_position + Vector3(0, 0.9, 0)) < 1.8:
			return _own_name(d)
	var n := node
	while n and n != lv:
		if "title" in n and str(n.get("title")) != "" or "kind" in n and n.get("kind") is String and n.get("kind") != "":
			return _own_name(n)
		n = n.get_parent()
	if _things.is_empty():
		_things = SliceThings.things(SliceDesk.full(lv.plan.d))
	var least := 7.0
	var best := ""
	for t: SliceThings.Thing in _things:
		var gap := t.at().distance_to(Vector2(at.x, at.z))
		if gap < least:
			least = gap
			best = t.says
	if best != "":
		return best if least < 2.5 else "near: " + best
	return "Ground" if node == null else ""


static func _own_name(d: Node) -> String:
	var t := str(d.get("title")) if "title" in d else ""
	return t if t != "" else str(d.get("kind")).capitalize() if "kind" in d else ""
