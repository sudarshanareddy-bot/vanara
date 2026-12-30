class_name SliceDrawn
extends Node
## What is really drawn under somebody's feet. The solid shapes everybody walks
## on are simpler than the pictures: a hut's roof is one box, a boulder is land
## raised by the metre. So a man could hang a hand's breadth over a step or
## stand ankle deep in a rock. Nobody's place changes here; SliceSoles only sets
## the soles down on what this finds.

const CELL := 4.0
const UP := 0.35 ## soles are set right within these metres above and below the solid floor
const DOWN := 1.1
const FAR := 34.0 ## metres from the camera beyond which nobody sees it

var lv: SliceLevel
var _cells := {} ## square -> Array of {n, mesh, inv, box, up: rock bulges further than steps do}
var _tm := {} ## mesh id -> TriangleMesh, made when somebody first comes near
var _made := -1 ## the frame in which one was made: one a frame, so that nothing stutters
var _t := 0.0


static func of(level: SliceLevel) -> SliceDrawn:
	var d := level.get_node_or_null("Drawn") as SliceDrawn
	if d == null:
		d = SliceDrawn.new()
		d.name = "Drawn"
		d.lv = level
		level.add_child(d)
		d.gather()
	return d


func gather() -> void:
	_cells.clear()
	_walk(lv)


func _walk(n: Node) -> void:
	if n is SliceActor or n is Skeleton3D or n is SliceFar or n is SliceWildlife or n is CanvasLayer or n is GPUParticles3D or n is SliceMeadow or n is SliceSea or n is SliceSurf:
		return
	if n is MeshInstance3D and n.mesh:
		if n.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			_add(n, n.mesh, n.global_transform)
	elif n is MultiMeshInstance3D and n.multimesh and n.multimesh.mesh and n.get_parent() is SliceBoulders:
		for i in n.multimesh.instance_count:
			_add(n, n.multimesh.mesh, n.global_transform * n.multimesh.get_instance_transform(i))
	for c in n.get_children():
		_walk(c)


func _add(n: Node3D, mesh: Mesh, xf: Transform3D) -> void:
	var box := xf * mesh.get_aabb()
	var wide := maxf(box.size.x, box.size.z)
	if wide < 0.7 or wide > 60.0 or absf(xf.basis.determinant()) < 1e-7: # a pebble, or the land itself
		return
	var rock: Array = lv.tiles.values()
	var d := {"n": n, "mesh": mesh, "inv": xf.affine_inverse(), "xf": xf, "box": box, "up": 0.45 if n in rock or n.get_parent() is SliceBoulders else 0.0}
	for i in range(floori(box.position.x / CELL), floori(box.end.x / CELL) + 1):
		for j in range(floori(box.position.z / CELL), floori(box.end.z / CELL) + 1):
			_cells.get_or_add(Vector2i(i, j), []).append(d)


## Every shape that somebody may stand on, made while the level loads. In play each cost a
## picture up to 60 ms, and as many waits for the graphics card as there are shapes (300).
func prepare() -> void:
	for c in _cells.values():
		for d: Dictionary in c:
			var id: int = d.mesh.get_instance_id()
			if not _tm.has(id):
				_tm[id] = d.mesh.generate_triangle_mesh()


## The height drawn at x, z between y + up and y - down; INF if nothing is.
func top(x: float, z: float, y: float, up := UP, down := DOWN) -> float:
	var w := lv.world
	var best := w.height(x, z)
	if w.stony_at(x, z):
		best = _bare(x, z)
	if best > y + up or best < y - down or w.steep_square(floori(x) - w.x0, floori(z) - w.z0): # split granite is drawn by itself
		best = -INF
	for d: Dictionary in _cells.get(Vector2i(floori(x / CELL), floori(z / CELL)), []):
		var b: AABB = d.box
		if x < b.position.x or x > b.end.x or z < b.position.z or z > b.end.z or y - down > b.end.y or y + up + d.up < b.position.y:
			continue
		if not is_instance_valid(d.n) or not (d.n as Node3D).is_visible_in_tree():
			continue
		var id: int = d.mesh.get_instance_id()
		if not _tm.has(id):
			if _made == Engine.get_process_frames():
				continue
			_made = Engine.get_process_frames()
			_tm[id] = d.mesh.generate_triangle_mesh()
		if _tm[id] == null:
			continue
		var hit: Dictionary = (_tm[id] as TriangleMesh).intersect_segment(d.inv * Vector3(x, y + up + d.up, z), d.inv * Vector3(x, y - down, z))
		if hit:
			best = maxf(best, (d.xf * (hit.position as Vector3)).y)
	return INF if best == -INF else best


## The earth under the boulders.
func _bare(x: float, z: float) -> float:
	var w := lv.world
	var gx := clampf(x - w.x0, 0.0, w.wide - 0.001)
	var gz := clampf(z - w.z0, 0.0, w.deep - 0.001)
	var k := int(gz) * (w.wide + 1) + int(gx)
	return lerpf(lerpf(w.land[k], w.land[k + 1], gx - int(gx)), lerpf(w.land[k + w.wide + 1], w.land[k + w.wide + 2], gx - int(gx)), gz - int(gz))


## Whoever comes near gets soles.
func _process(dt: float) -> void:
	_t -= dt
	if _t > 0.0 or lv.cam == null:
		return
	_t = 0.4
	for a: SliceActor in get_tree().get_nodes_in_group("bodies"):
		if is_instance_valid(a.skel) and not a.skel.has_node("Soles") and a.is_inside_tree() and a.global_position.distance_to(lv.hero.global_position) < FAR:
			SliceSoles.give(a, self)
