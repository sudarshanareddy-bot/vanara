extends SceneTree
## Fits the tops of the solid blocks of every building (slice/assets/build/*.blocks.json)
## to what its model really shows, so that nobody stands in the air over a roof
## or up to the knees in a step. Safe to run again: what fits stays as it is.
##   godot --headless -s tools/fit_blocks.gd [-- only=gate_tower] [try]      ("try" writes nothing)

const DIR := "res://slice/assets/build/"
const NEAR := 0.15
var _tm: Array = []


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var only := ""
	for a in args:
		if a.begins_with("only="):
			only = a.substr(5)
	for f in DirAccess.get_files_at(DIR):
		if f.ends_with(".blocks.json") and (only == "" or f == only + ".blocks.json"):
			_fit(f.trim_suffix(".blocks.json"), "try" in args)
	quit()


func _fit(kind: String, trying: bool) -> void:
	if not ResourceLoader.exists(DIR + kind + ".glb"):
		return
	var n := (load(DIR + kind + ".glb") as PackedScene).instantiate() as Node3D
	_tm.clear()
	_gather(n, Transform3D())
	var path := DIR + kind + ".blocks.json"
	var bs: Array = JSON.parse_string(FileAccess.get_file_as_string(path))
	var raised := 0
	var trimmed := 0
	var lost := 0
	for b: Array in bs:
		var nx := clampi(ceili(b[2] * 2.0 / 0.3), 3, 14)
		var nz := clampi(ceili(b[3] * 2.0 / 0.3), 3, 14)
		var hits: Array[Vector3] = []
		var asked := 0
		for i in nx:
			for j in nz:
				var x: float = b[0] + ((i + 0.5) / nx * 2.0 - 1.0) * b[2]
				var z: float = b[1] + ((j + 0.5) / nz * 2.0 - 1.0) * b[3]
				if _covered(bs, b, x, z): # another block stands on it here
					continue
				asked += 1
				var y := _top(x, b[5] + 1.3, z, 3.2)
				if y > -INF:
					hits.append(Vector3(x, y, z))
		if asked < 3:
			continue
		var y1: float = b[5]
		var best := _count(hits, y1)
		if best < asked * 0.4: # the height most of it has
			for h in hits:
				var c := _count(hits, h.y)
				if c > best and c >= asked * 0.3:
					best = c
					y1 = h.y
		if y1 != b[5]:
			var sum := 0.0
			var m := 0
			for h in hits:
				if absf(h.y - y1) <= NEAR:
					sum += h.y
					m += 1
			var old: float = b[5]
			b[5] = snappedf(maxf(sum / m, b[4] + 0.05), 0.01)
			for o: Array in bs: # what stood on it still does, without a gap between
				if o != b and o[4] > b[5] - 0.05 and o[4] <= old + 0.1 and o[5] > old and absf(o[0] - b[0]) < o[2] + b[2] and absf(o[1] - b[1]) < o[3] + b[3]:
					o[4] = snappedf(b[5] - 0.1, 0.01)
			raised += 1
		# nothing under a side of it: it ends where the model ends
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		var good := 0
		for h in hits:
			if h.y > b[5] - 0.5:
				good += 1
				lo = lo.min(Vector2(h.x, h.z))
				hi = hi.max(Vector2(h.x, h.z))
		if good < 2:
			lost += 1
			continue
		if good < asked * 0.8:
			var pad := Vector2(b[2] / nx, b[3] / nz)
			var a := (lo - pad).max(Vector2(b[0] - b[2], b[1] - b[3]))
			var e := (hi + pad).min(Vector2(b[0] + b[2], b[1] + b[3]))
			if (e - a).x * (e - a).y < 4.0 * b[2] * b[3] * 0.85:
				b[0] = snappedf((a.x + e.x) * 0.5, 0.01)
				b[1] = snappedf((a.y + e.y) * 0.5, 0.01)
				b[2] = snappedf((e.x - a.x) * 0.5, 0.01)
				b[3] = snappedf((e.y - a.y) * 0.5, 0.01)
				trimmed += 1
	n.free()
	if raised + trimmed + lost > 0:
		print("%s: %d blocks, %d new tops, %d trimmed, %d with nothing drawn on them" % [kind, bs.size(), raised, trimmed, lost])
	if not trying and raised + trimmed > 0:
		FileAccess.open(path, FileAccess.WRITE).store_string(JSON.stringify(bs))


func _count(hits: Array[Vector3], y: float) -> int:
	var c := 0
	for h in hits:
		if absf(h.y - y) <= NEAR:
			c += 1
	return c


func _covered(bs: Array, but: Array, x: float, z: float) -> bool:
	for b: Array in bs:
		if b != but and b[5] > but[5] + 0.05 and absf(x - b[0]) < b[2] + 0.1 and absf(z - b[1]) < b[3] + 0.1:
			return true
	return false


func _top(x: float, y: float, z: float, down: float) -> float:
	var best := -INF
	for t: Array in _tm:
		var hit: Dictionary = (t[0] as TriangleMesh).intersect_segment(t[1] * Vector3(x, y, z), t[1] * Vector3(x, y - down, z))
		if hit:
			best = maxf(best, (t[2] * (hit.position as Vector3)).y)
	return best


func _gather(n: Node, xf: Transform3D) -> void:
	if n is Node3D:
		xf = xf * n.transform
	if n is MeshInstance3D and n.mesh:
		_tm.append([n.mesh.generate_triangle_mesh(), xf.affine_inverse(), xf])
	for c in n.get_children():
		_gather(c, xf)
