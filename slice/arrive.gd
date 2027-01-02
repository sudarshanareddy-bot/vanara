class_name SliceArrive
## How enemies come into a fight (Reddy, 2 January: nobody rises out of the ground or pops up in view). Whoever is called
## begins on foot at a place Angada cannot see, with an open way to where he is wanted, and runs in from there.

const FAR := [13.0, 17.0, 22.0, 28.0, 35.0] ## metres from where he is wanted
const NEAR := 9.0 ## never so near to Angada, not even behind his back


## Can any of him be seen there?
static func seen(lv: SliceLevel, p: Vector3) -> bool:
	if lv.cam == null or not lv.cam.is_inside_tree():
		return false
	var side := lv.cam.global_basis.x * 1.0
	for q: Vector3 in [Vector3(0, 0.1, 0), Vector3(0, 2.4, 0), side + Vector3(0, 1.0, 0), -side + Vector3(0, 1.0, 0)]:
		if lv.cam.is_position_in_frustum(p + q):
			return true
	return false


## A place out of the picture from which he can walk to `to`. Vector3.INF when there is none.
static func place(lv: SliceLevel, to: Vector3, radius := 0.5) -> Vector3:
	var w := lv.world
	var h := lv.hero.global_position
	var out := (to - h) * Vector3(1, 0, 1)
	var first := atan2(out.x, out.z) # from beyond, rather than from behind Angada's back
	var tries := 0 # looking for a way round costs time
	for r: float in FAR:
		for i in 16:
			var a := first + PI / 8.0 * (i + 1) / 2 * (1.0 if i % 2 else -1.0)
			var p := to + Vector3(sin(a), 0, cos(a)) * r
			p.y = lv.height_at(p.x, p.z)
			if absf(p.y - to.y) > 4.0 or p.y < SliceWorld.WATER + 0.3 or Vector2(p.x - h.x, p.z - h.z).length() < NEAR or seen(lv, p):
				continue
			if w.grad(p.x, p.z).length() > 0.9 or w.collide(p, radius).n != Vector3.ZERO or w.floor_at(p + Vector3(0, 0.6, 0), 0.0, false).y > p.y + 0.3:
				continue
			if lv.demons.any(func(d): return is_instance_valid(d) and not d.dead and Vector2(d.position.x - p.x, d.position.z - p.z).length() < d.radius + radius + 0.5):
				continue
			if w.open_way(p, to):
				return p
			tries += 1
			if tries <= 24:
				var way := w.way(p, to)
				if not way.is_empty() and _long(p, way, to) < r * 1.8:
					return p
	return Vector3.INF


static func _long(p: Vector3, way: PackedVector3Array, to: Vector3) -> float:
	var all := 0.0
	for q in way:
		all += Vector2(q.x - p.x, q.z - p.z).length()
		p = q
	return all + Vector2(to.x - p.x, to.z - p.z).length()


## He begins out of sight; his post stays where the level wants him. False: nobody can come on foot from out of the picture.
static func send(d: SliceDemon) -> bool:
	var lv: SliceLevel = d.level
	if d.position.y > lv.height_at(d.position.x, d.position.z) + 1.0: # on a roof or a bridge
		return false
	if not seen(lv, d.position) and d.position.distance_to(lv.hero.global_position) > NEAR:
		return true # he stands out of the picture already
	var p := place(lv, d.position, d.radius)
	if p == Vector3.INF:
		return false
	d.position = p
	return true
