extends SliceExtra
## The first beach of Lanka (The Far Shore): sea floor, a firm bed under the finished bridge, the beach, the cliff with three ways up,
## the high ground behind it. All heights are metres above the still water. The cliff's own rock breaks off in his hand; only the crack holds.
##   "bridge" [from z, to z, half wide, metres up]; "line" [[z, metres], ...] the ground from the sea to the high ground, without the cliff;
##   "cliff" [z of its foot, z of its edge, metres at the top]; "stairs" {"x", "half", "from" z, "to" z}; "sand" the same, soft at its sides;
##   "crack" {"x", "half", "ledge" metres}; "heads" [x left, x right]: rock closes the beach beyond them.


func first() -> Dictionary:
	return {"bridge": [], "line": [], "cliff": [158, 162, 15.0], "stairs": {}, "sand": {}, "crack": {}, "heads": [-52, 52], "reach": 107.0}


func _line(z: float) -> float:
	var l: Array = d.line
	for i in range(1, l.size()):
		if z <= l[i][0]:
			return lerpf(l[i - 1][1], l[i][1], smoothstep(l[i - 1][0], l[i][0], z))
	return l[-1][1]


## How high this place lies over the still water.
func high(x: float, z: float) -> float:
	var y := _line(z)
	var c: Array = d.cliff
	var bent: float = 1.4 * sin(x * 0.21) + 0.8 * sin(x * 0.53 + 1.0) # the edge is no ruler
	var k: Dictionary = d.crack
	if absf(x - k.x) < k.half + 6.0:
		bent *= smoothstep(k.half, k.half + 6.0, absf(x - k.x))
	var rock := smoothstep(c[0] + bent, c[1] + bent, z)
	if rock > 0.0:
		y = lerpf(y, c[2], rock)
	if absf(x - k.x) < k.half and z < c[1] + 7.0: # two steps, each to be climbed
		var low := _line(c[0])
		y = minf(y, low if z < c[1] + 0.5 else k.ledge)
	var s: Dictionary = d.stairs
	var up := clampf((z - s.from) / (s.to - s.from), 0.0, 1.0)
	if z > s.from - 1.0 and z < s.to + 1.0:
		var road := lerpf(_line(s.from), c[2], up)
		y = lerpf(road, y, smoothstep(s.half, s.half + 1.2, absf(x - s.x)))
	var a: Dictionary = d.sand
	if z > a.from - 2.0 and z < a.to + 2.0:
		var slope := lerpf(_line(a.from), c[2], smoothstep(0.0, 1.0, clampf((z - a.from) / (a.to - a.from), 0.0, 1.0)))
		y = lerpf(slope, y, smoothstep(a.half, a.half + 7.0, absf(x - a.x)))
	if z > 100.0: # the headlands
		var out := maxf(d.heads[0] - x, x - d.heads[1])
		y = maxf(y, lerpf(y, 17.0 + 2.0 * sin(z * 0.3), smoothstep(-1.0, 6.0, out))) if out > -1.0 else y
	return y


func shape(w: SliceWorld) -> void:
	var n := FastNoiseLite.new()
	n.seed = 61
	n.frequency = 0.05
	for j in w.deep + 1:
		var z := float(w.z0 + j)
		for i in w.wide + 1:
			var x := float(w.x0 + i)
			var y := high(x, z)
			if absf(x - d.stairs.x) > d.stairs.half + 1.5:
				y += 0.22 * n.get_noise_2d(x * 2.0, z * 2.0) * smoothstep(100.0, 112.0, z)
			var b: Array = d.bridge
			if z >= b[0] and z <= b[1] and absf(x) <= b[2]:
				y = b[3]
			w.heights[j * (w.wide + 1) + i] = SliceCountry.WATER + y


func begin() -> void:
	global_transform = Transform3D.IDENTITY


var _wet := 0.0

## Beside the bridge the sea is too deep to stand in: who falls off it is soon back on the stones, and has lost a moment, no more.
func tick(dt: float) -> void:
	var h := lv.hero
	var p := h.position
	var end: float = d.reach
	for x in lv.extras:
		if x.has_method("_front") and not x.on: # as far as it is built
			end = x._front()
	var deep: bool = not h.dead and p.z < d.reach + 1.0 and p.y < SliceCountry.WATER - 0.35 and lv.height_at(p.x, p.z) < SliceCountry.WATER - 1.2
	_wet = _wet + dt if deep else 0.0
	if _wet < 1.1:
		return
	_wet = 0.0
	var at := Vector3(clampf(p.x, -3.0, 3.0), SliceCountry.WATER + float(d.bridge[3]) + 0.1, clampf(p.z, float(d.bridge[0]) + 4.0, end - 2.4))
	SliceFx.splash(lv, Vector3(at.x, SliceCountry.WATER, at.z), 2.4)
	h.position = at
	h.mover.pos = at
	h.vel = Vector3.ZERO
	lv.hud.toast("You pull yourself up on the stones")


func in_crack(p: Vector3) -> bool:
	return absf(p.x - d.crack.x) < d.crack.half + 1.6 and p.z > d.cliff[0] - 3.0 and p.z < d.cliff[1] + 10.0


func rock_holds(p: Vector3) -> int:
	if in_crack(p):
		return 1
	var y := p.y - SliceCountry.WATER
	return -1 if p.z > d.cliff[0] - 4.0 and p.z < d.cliff[1] + 4.0 and y > 4.2 and y < d.cliff[2] - 0.6 else 0


func no_trees(x: float, z: float) -> bool:
	return z < 118.0 or z > d.cliff[0] - 14.0 and z < d.cliff[1] + 6.0 or absf(x - d.stairs.x) < 7.0


func no_grass(_x: float, z: float) -> bool:
	return z < 134.0


## No bushes where the Warden is fought: they would hide what his feet and the marks on the sand tell.
func keeps_clear(x: float, z: float) -> bool:
	return Vector2(x, z - 125.0).length() < 18.0
