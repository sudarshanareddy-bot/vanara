class_name SliceFinds
extends RefCounted
## What Angada has found of a land. The map tells only what he knows: ground he
## has walked near or seen from a lookout, and the things that lie on it. What
## the story asks of him next is always known. Kept for good, level by level,
## in the save (the level's record: "map" and "found").

const GRID := 56 ## squares of the map along one side
const EYES := 24.0 ## metres he sees round him
const HILL := 62.0 ## and round a lookout he has stood on

var lv: SliceLevel
var seen := PackedByteArray() ## one byte for each square: has he seen it?
var found := {} ## id -> true
var veil: ImageTexture ## white where he has been, black where not
var news := "" ## id of the last thing found
var _t := 0.0
var _dirty := true


func setup(level: SliceLevel) -> void:
	lv = level
	seen.resize(GRID * GRID)
	seen.fill(0)
	found.clear()
	var rec: Dictionary = lv.progress.level_record()
	var bits := Marshalls.base64_to_raw(rec.map) if rec.map != "" else PackedByteArray()
	if bits.size() * 8 >= seen.size():
		for i in seen.size():
			seen[i] = (bits[i >> 3] >> (i & 7)) & 1
	for id in rec.found:
		found[id] = true
	_dirty = true


## Everything that can stand on the map: {id, kind, at, name, tells, done}.
func things() -> Array:
	var out := []
	for l in lv.lamps:
		out.append({"id": "lamp:" + l.id, "kind": "lamp", "at": l.at, "name": l.title, "done": l.lit,
			"tells": "The lamp of this shrine burns. If Angada falls, he wakes here." if l.lit else "A shrine whose lamp is still dark. Light it: then he wakes here after a fall."})
	for g in lv.plan.camps:
		var c: Dictionary = lv.plan.camps[g]
		var broken: bool = g in lv.camps_broken
		var left := lv.demons.filter(func(d): return is_instance_valid(d) and not d.dead and d.group == g).size()
		out.append({"id": "camp:" + g, "kind": "camp", "at": lv.ground(c.at), "name": "Broken camp" if broken else "Hunters' camp" if SliceOutlaws.here(lv) else "Rakshasa camp", "done": broken,
			"tells": ("The hunters are gone and the animals come back." if SliceOutlaws.here(lv) else "The rakshasas are gone and the land is healing.") if broken else ("%d men hold this place." if SliceOutlaws.here(lv) else "%d rakshasas hold this place.") % left})
	for m in lv.missions:
		out.append({"id": "done:" + m.id, "kind": lv.objectives.kind_of(m), "at": m._at(m.d.entry), "name": m.d.title if m.d.title != "" else m.d.goal, "done": m.done,
			"tells": str(m.d.done.get("lore", "Done.")) if m.done else m.d.intro if m.d.intro != "" else m.d.goal, "main": m.d.main})
	if not lv.plan.boss.is_empty():
		var b: Dictionary = lv.plan.boss_book()
		out.append({"id": "stage:won", "kind": "boss", "at": lv.ground([lv.plan.boss_at.x, lv.plan.boss_at.z]), "name": b.name, "tells": b.intro, "done": lv.stage == "won"})
	for l in lv.lookouts.list:
		out.append({"id": "look:" + l.id, "kind": "look", "at": l.pos, "name": l.name if l.seen else "A lookout", "tells": l.says if l.seen else "A high place with a flag on it. Climb up and look.", "done": l.seen})
	for s in lv.plan.d.stones:
		out.append({"id": "stone:" + s.id, "kind": "stone", "at": lv.ground(s.at), "name": SliceDevotion.plain("Name stone"), "tells": SliceDevotion.plain("Rama's name is cut into it. Chant it here, and Bhakti grows."), "done": false})
	for b in lv.plan.d.buildings:
		if b[0] in ["gopuram", "gopuram_old", "hall"]:
			out.append({"id": "place:%d,%d" % [int(b[1]), int(b[2])], "kind": "place", "at": lv.ground([b[1], b[2]]), "done": false,
				"name": {"gopuram": "Gate tower", "gopuram_old": "Old gate tower", "hall": "Pillared hall"}[b[0]], "tells": "It can be climbed, and there is a wide view from the top."})
	return out


func knows(o: Dictionary) -> bool:
	return found.has(o.id) or lv.objectives.list.any(func(q): return q.id == o.id)


func _cell(p: Vector3) -> Vector2:
	return lv.hud_map().spot(p.x, p.z) * GRID


func _look(at: Vector3, far: float) -> void:
	var c := _cell(at)
	var r: float = far / (lv.hud_map().reach * 2.0) * GRID
	for j in range(maxi(0, int(c.y - r)), mini(GRID, int(c.y + r) + 2)):
		for i in range(maxi(0, int(c.x - r)), mini(GRID, int(c.x + r) + 2)):
			if seen[j * GRID + i] == 0 and Vector2(i + 0.5, j + 0.5).distance_to(c) < r:
				seen[j * GRID + i] = 1
				_dirty = true


func tick(dt: float) -> void:
	_t -= dt
	if _t > 0.0 or lv.mode != "play" or lv.hud_map() == null:
		return
	_t = 0.4
	var hp := lv.hero.position
	_look(hp, EYES)
	for l in lv.lookouts.list:
		if l.seen and not found.has("look:" + l.id):
			_look(l.pos, HILL)
	for o in things():
		if found.has(o.id):
			continue
		var near := Vector2(o.at.x - hp.x, o.at.z - hp.z).length()
		if near < {"camp": 30.0, "place": 26.0, "look": 30.0, "boss": 24.0}.get(o.kind, 16.0) or o.done or not o.get("main", false) and _shown(o.at):
			found[o.id] = true
			news = o.id
			_dirty = true
	if _dirty:
		_dirty = false
		_keep()
		_weave()


## Seen from a lookout.
func _shown(at: Vector3) -> bool:
	return lv.lookouts.list.any(func(l): return l.seen and Vector2(l.pos.x - at.x, l.pos.z - at.z).length() < HILL)


func _keep() -> void:
	if not lv.progress.going:
		return
	var bits := PackedByteArray()
	bits.resize(ceili(seen.size() / 8.0))
	for i in seen.size():
		if seen[i]:
			bits[i >> 3] |= 1 << (i & 7)
	var rec: Dictionary = lv.progress.level_record()
	rec.map = Marshalls.raw_to_base64(bits)
	rec.found = found.keys()


func _weave() -> void:
	var im := Image.create_empty(GRID, GRID, false, Image.FORMAT_L8)
	for j in GRID:
		for i in GRID:
			if seen[j * GRID + i]:
				im.set_pixel(i, j, Color.WHITE)
	if veil == null:
		veil = ImageTexture.create_from_image(im)
	else:
		veil.update(im)


## How much of this land he has found, 0 to 1: things, not ground.
func share() -> float:
	var all := things()
	return 1.0 if all.is_empty() else float(all.filter(knows).size()) / all.size()
