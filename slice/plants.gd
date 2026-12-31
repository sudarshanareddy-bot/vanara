class_name SlicePlants
extends RefCounted
## Plants painted in the level builder ("plants" in a level's file). Each entry is one stroke of the brush,
## {"mix", "wide", "thick" (percent), "seed", "way": [[x, z], ...]}, or the whole land with "all": true. The level keeps
## only the stroke; what grows there is drawn from its own luck, the same each time. A later stroke takes the place of
## an earlier one. Where nothing was painted the jungle grows by itself, as it always did (level.gd, _dress).

## Chances for each square of STEP metres at 100 %. trees: [kind, share, lowest, how much taller, room it wants]
const MIXES := {
	"jungle": {"says": "Deep jungle", "tree": 0.24, "tall": 0.17, "banana": 0.04, "low": 0.5, "flower": 0.08, "rock": 0.02,
		"trees": [["k_banyan", 0.2, 11.0, 4.0, 10.0], ["k_peepal", 0.2, 9.5, 3.0, 8.0], ["k_mango", 0.2, 7.0, 3.0, 6.5], ["island_tree", 0.22, 6.0, 4.0, 4.5], ["k_bamboo", 0.18, 6.5, 3.5, 2.4]]},
	"light": {"says": "Light forest", "tree": 0.055, "tall": 0.015, "banana": 0.0, "low": 0.17, "flower": 0.16, "rock": 0.01,
		"trees": [["k_mango", 0.35, 7.0, 3.0, 7.5], ["island_tree", 0.4, 6.0, 4.0, 6.0], ["k_peepal", 0.25, 9.5, 3.0, 9.0]]},
	"river": {"says": "Riverside", "tree": 0.12, "tall": 0.12, "banana": 0.06, "low": 0.45, "flower": 0.04, "rock": 0.03,
		"trees": [["k_palm", 0.5, 8.0, 4.0, 5.0], ["k_arecanut1", 0.12, 6.0, 3.0, 3.0], ["k_arecanut2", 0.12, 6.0, 3.0, 3.0], ["k_arecanut3", 0.11, 6.0, 3.0, 3.0], ["k_bamboo", 0.15, 6.5, 3.5, 2.4]]},
	"mango": {"says": "Mango grove", "tree": 0.16, "tall": 0.0, "banana": 0.0, "low": 0.07, "flower": 0.16, "rock": 0.0, "trees": [["k_mango", 1.0, 6.5, 3.0, 6.5]]},
	"open": {"says": "Open grass", "tree": 0.0, "tall": 0.0, "banana": 0.0, "low": 0.05, "flower": 0.3, "rock": 0.005, "trees": []},
	"clear": {"says": "No plants"},
}
const STEP := 1.5

var lv: SliceLevel
var strokes: Array
var _of := PackedInt32Array() ## for each square metre: the stroke that lies on top, counted from 1
var _a := Vector2i.ZERO
var _rivers: Array = []
var _w := 0
var _h := 0
var _free: Array[Vector3] = [] ## x, z, how far nothing grows round what was placed


func _init(level: SliceLevel) -> void:
	lv = level
	strokes = lv.plan.d.plants
	if strokes.is_empty():
		return
	var from := lv.plan.middle - lv.plan.half - Vector2(3, 3)
	var size := lv.plan.half * 2.0 + Vector2(6, 6)
	_a = Vector2i(floori(from.x), floori(from.y))
	_w = ceili(size.x) + 1
	_h = ceili(size.y) + 1
	_of.resize(_w * _h)
	for k in strokes.size():
		_lay(k)
	_find_free()
	_rivers = SliceLines.fields(lv.plan.d.lines, ["river"])


func _lay(k: int) -> void:
	var s: Dictionary = strokes[k]
	if s.get("all", false):
		_of.fill(k + 1)
		return
	var a := Vector2(INF, INF)
	var b := -a
	for q in s.way:
		a = a.min(Vector2(q[0], q[1]))
		b = b.max(Vector2(q[0], q[1]))
	var wide: float = s.wide
	for j in range(maxi(floori(a.y - wide) - _a.y, 0), mini(ceili(b.y + wide) - _a.y, _h - 1) + 1):
		for i in range(maxi(floori(a.x - wide) - _a.x, 0), mini(ceili(b.x + wide) - _a.x, _w - 1) + 1):
			var edge := SliceRealm.luck(_a.x + i, _a.y + j) * minf(wide * 0.3, 1.5) # no line drawn with a ruler
			if SliceShape.gap(s.way, Vector2(_a.x + i + 0.5, _a.y + j + 0.5)) < wide - edge:
				_of[j * _w + i] = k + 1


## What was painted here: the name of a mix, "" where nothing was.
func mix_at(x: float, z: float) -> String:
	var k := _stroke_at(x, z)
	return "" if k < 0 else strokes[k].mix


func _stroke_at(x: float, z: float) -> int:
	var i := floori(x) - _a.x
	var j := floori(z) - _a.y
	return -1 if _of.is_empty() or i < 0 or j < 0 or i >= _w or j >= _h else _of[j * _w + i] - 1


## Whatever was placed by hand stays free: the start, the steps, people, lamps, stones, traps.
func _find_free() -> void:
	var d := lv.plan.d
	_free.append(Vector3(lv.plan.start.x, lv.plan.start.z, 3.5))
	for q in [["folk", 1.6], ["allies", 1.6], ["lamps", 2.6], ["stones", 2.6], ["traps", 2.5], ["animals", 1.0]]:
		for one in d[q[0]]:
			if one is Dictionary and one.get("at") is Array:
				_free.append(Vector3(one.at[0], one.at[1], q[1]))
	for t in d.traps:
		if t.has("from"): # the way of a rolling log
			var a := Vector2(t.from[0], t.from[1])
			var b := Vector2(t.to[0], t.to[1])
			for i in 9:
				_free.append(Vector3(lerpf(a.x, b.x, i / 8.0), lerpf(a.y, b.y, i / 8.0), 2.0))
	for l in d.loose:
		_free.append(Vector3(l[1], l[2], 1.0))
	for b in d.boulders:
		_free.append(Vector3(b[0], b[1], b[2] + 0.5))
	for h in d.hides:
		_free.append(Vector3(h[0], h[1], h[2] + 0.5))
	for m in lv.missions:
		for name in ["at", "entry", "to"]:
			if m.d.get(name) is Array and m.d[name].size() > 1 and not m.d[name][0] is Array:
				_free.append(Vector3(m.d[name][0], m.d[name][1], 2.5))
		if m.d.get("area") is Array and m.d.area.size() > 2:
			_free.append(Vector3(m.d.area[0], m.d.area[1], m.d.area[2] + 0.5))
	for id in lv.plan.camps:
		for g in lv.plan.camps[id].guards:
			_free.append(Vector3(g.at[0], g.at[1], 1.4))
	if not lv.plan.boss.is_empty():
		_free.append(Vector3(lv.plan.boss_at.x, lv.plan.boss_at.z, lv.plan.ring + 1.0))


func _may_grow(x: float, z: float) -> bool:
	var w := lv.world
	if lv.shape_dist(Vector2(x, z)) < 0.3 or lv.corruption_at(x, z) > 0.45 or w.rim(x, z) > 2.5:
		return false
	if not lv.plan.dry() and w.height(x, z) < SliceWorld.WATER + 0.35 or w.height(x, z) < lv.plan.realm.sand - 0.5 or w.country.wet(x, z) > -1.0 or w.pond_at(x, z) > -0.5:
		return false
	if _rivers.any(func(f): return SliceLines.gap_at(f, Vector2(x, z)) < 0.6):
		return false
	if w.grad(x, z).length() > 0.9 or w.stony_at(x, z) or lv.in_court(x, z) or lv._in_ruin(x, z) or SliceBuildings.crowds(w.feet, x, z, 0.4):
		return false
	for f in _free:
		if absf(f.x - x) < f.z and absf(f.y - z) < f.z and Vector2(f.x - x, f.y - z).length() < f.z:
			return false
	return not lv.missions.any(func(m): return m.keeps_clear(x, z)) and not lv.extras.any(func(q): return q.keeps_clear(x, z)) and not SliceViews.before_stage(lv.plan, x, z) and not SlicePieces.no_trees(lv.plan, x, z)


## Lets it all grow. Each square has a luck of its own, so that painting in one place changes nothing in another.
func grow() -> void:
	if strokes.is_empty():
		return
	var rng := RandomNumberGenerator.new()
	for tree_first in [true, false]: # the undergrowth finds its place round the trunks
		for j in range(floori(_a.y / STEP), ceili((_a.y + _h) / STEP) + 1):
			for i in range(floori(_a.x / STEP), ceili((_a.x + _w) / STEP) + 1):
				var k := _stroke_at(i * STEP, j * STEP)
				if k < 0 or strokes[k].mix == "clear" or not MIXES.has(strokes[k].mix):
					continue
				var s: Dictionary = strokes[k]
				rng.seed = hash([i, j, int(s.get("seed", 1)), tree_first])
				var x := i * STEP + rng.randf_range(-0.7, 0.7)
				var z := j * STEP + rng.randf_range(-0.7, 0.7)
				var luck := rng.randf() / maxf(float(s.get("thick", 100.0)) / 100.0, 0.01)
				var m: Dictionary = MIXES[s.mix]
				if luck > (m.tree if tree_first else m.tall + m.banana + m.low + m.flower + m.rock) or not _may_grow(x, z):
					continue
				if (tree_first or luck < m.tall + m.banana) and lv.extras.any(func(q): return q.sees_over(x, z)):
					continue
				seed(rng.randi()) # the level draws the shape of each plant from the common luck
				if tree_first:
					_tree(m, x, z, rng)
				else:
					_plant(m, luck, x, z, rng)
	seed(int(lv.plan.d.seed))


func _tree(m: Dictionary, x: float, z: float, rng: RandomNumberGenerator) -> void:
	for go in 3: # where a great tree finds no room a smaller one may
		var k := rng.randf()
		for t: Array in m.trees:
			k -= t[1]
			if k > 0.0:
				continue
			if lv.shape_dist(Vector2(x, z)) > t[4] * 0.45 and lv._room_for_tree(x, z, t[4]):
				lv._grow(t[0], Vector3(x, lv.height_at(x, z) - 0.05, z), t[2] + rng.randf() * t[3], rng.randf() * TAU, t[4])
				return
			break


func _plant(m: Dictionary, luck: float, x: float, z: float, rng: RandomNumberGenerator) -> void:
	var pos := Vector3(x, lv.height_at(x, z) - 0.05, z)
	var yaw := rng.randf() * TAU
	var size := rng.randf()
	var by_path := lv.shape_dist(Vector2(x, z)) < 2.0 # there it stays low
	if luck < m.tall:
		if by_path or lv._hides_somebody(x, z, 0.3):
			lv._mm_add(lv._low_plant(0.5, rng), pos, 0.5 + size * 0.4, yaw)
		else:
			lv._mm_add(lv._tall_plant(rng.randf_range(-0.6, 0.6), rng), pos, 1.2 + size * 1.0, yaw)
	elif luck < m.tall + m.banana:
		if not by_path and not lv._hides_somebody(x, z, 0.5):
			lv._mm_add(["k_banana", "k_banana2"][rng.randi() % 2], pos, 2.4 + size * 1.3, yaw)
	elif luck < m.tall + m.banana + m.low:
		lv._mm_add(lv._low_plant(rng.randf_range(-0.5, 0.8), rng), pos, 0.45 + size * 0.6, yaw)
	elif luck < m.tall + m.banana + m.low + m.flower:
		lv._mm_add(["flower_gazania", "shrub_sorrel_01"][rng.randi() % 2], pos, 0.25 + size * 0.2, yaw)
	else:
		lv._mm_add("rock_moss_set_01", pos - Vector3(0, 0.1, 0), 0.3 + size * 0.5, yaw, true)
