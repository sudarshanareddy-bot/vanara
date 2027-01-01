class_name SliceRoofs
extends SliceExtra
## Roofs of a city that are a way of their own, high above the streets. Whoever falls is back on the last roof.
##   "roofs":   [{"id", "at": [x, z], "half": [x, z], "top": metres, "low": metres where its walls begin (0), "kind": "house" | "ledge" | "dish", "sinks": metres}]
##              ledge: a carved shelf on a wall. dish: a bronze lamp on a pillar; it sinks under his weight and rises when he has gone
##   "zone":    [x0, z0, x1, z1, y]: inside it and lower than y nobody walks; "but": [[x0, z0, x1, z1], ...] is left out; "zone_until": facts that end it
##   "windows": [[x, y, z, toward x, toward z], ...]: archers behind shutters. A shutter creaks, light falls out over
##              the gap before it, then three arrows go straight out, then it closes. Nobody is hit but in that light: the ledges between are safe
##   "guards":  [[kind, x, z], ...] on the roof "guards_top" metres high, there once "guards_when" is true
##   "wakes":   [[facts, [x, z, y]], ...]: where he wakes after a fall; the last whose facts are true
##   "flat":    [[x0, z0, x1, z1], ...]: the ground of the city is level there
##   "ways":    {step: [roof ids]}: for the robot
##   "lights":  [[x, y, z, range], ...]: a few lamps that give light; the small ones on every carved building burn by themselves
##   "peak":    {"at": [x, z], "top": y, "flag": id of an extra "flag"}: the golden top of the palace; he stands on the marked place before it and stamps it off with his foot ("stamps": 3)
const FLOOR := 4.0

var tops := {} ## id -> where he stands on it
var _dishes: Array = []
var _safe := Vector3.INF
var _back := -1.0
var _windows: Array = []
var _arrows: Array = []
var _peak: Node3D
var _fall := -1.0
var broken := false
var held: Array = [] ## boxes that hang from a wall or on a pillar, on purpose (the checks ask)
var _men: Array = []
var _sent := false


func first() -> Dictionary:
	return {"roofs": [], "zone": [], "but": [], "zone_until": [], "windows": [], "ways": {}, "lights": [], "peak": {}, "guards": [], "guards_top": 0.0, "guards_when": [], "wakes": [], "flat": [], "stone": "lanka"}


func shape(w: SliceWorld) -> void:
	for q: Array in d.flat:
		for z in range(maxi(int(q[1]) - 8, w.z0), int(q[3]) + 9):
			for x in range(maxi(int(q[0]) - 8, w.x0), int(q[2]) + 9):
				var i := (z - w.z0) * (w.wide + 1) + x - w.x0
				if x - w.x0 > w.wide or i >= w.heights.size():
					continue
				var out := maxf(maxf(q[0] - x, x - q[2]), maxf(q[1] - z, z - q[3]))
				w.heights[i] *= smoothstep(0.0, 8.0, out)


func keeps_clear(x: float, z: float) -> bool:
	return d.roofs.any(func(r): return absf(x - r.at[0]) < r.get("half", [2, 2])[0] + 1.5 and absf(z - r.at[1]) < r.get("half", [2, 2])[1] + 1.5)


func begin() -> void:
	position = Vector3.ZERO # everything here is measured from the middle of the land
	for r: Dictionary in d.roofs:
		tops[r.get("id", "r%d" % tops.size())] = Vector3(r.at[0], r.top, r.at[1])
		match r.get("kind", "house"):
			"house":
				_house(r)
				for g: Array in r.get("garden", []):
					_garden(r, g)
			"ledge": _ledge(r)
			"dish": _dish(r)
	for q: Array in d.windows:
		_window(q)
	if not d.peak.is_empty():
		_make_peak()
	_lamps()
	if d.wakes.any(func(q): return q[0].is_empty()): # he begins up here too, not in the street below
		again.call_deferred()


## The lamps of the city: a small flame on every parapet, balcony and window sill.
func _lamps() -> void:
	var at: Array[Transform3D] = []
	for p: Array in lv.plan.d.buildings:
		if p[0] in ["town_house", "palace_front"]:
			var more: Dictionary = (p[5] as Dictionary).duplicate() if p.size() > 5 else {}
			var b := Transform3D(Basis(Vector3.UP, p[3]).scaled(Vector3.ONE * float(p[4])), Vector3(p[1], lv.height_at(p[1], p[2]), p[2]))
			var all: Array = SliceOrnate.cut(p[0], more).lamps
			for i in range(0, all.size(), 2):
				at.append(Transform3D(Basis(), b * (all[i] as Vector3)))
	for r: Dictionary in d.roofs:
		if r.get("kind", "house") == "house":
			var n := int((r.half[0] + r.half[1]) / 1.6)
			for i in n:
				for s in [-1.0, 1.0]:
					var k := (i + 0.5) / n * 2.0 - 1.0
					at.append(Transform3D(Basis(), Vector3(r.at[0] + k * r.half[0], r.top + 0.02, r.at[1] + s * (r.half[1] + 0.1))))
					at.append(Transform3D(Basis(), Vector3(r.at[0] + s * (r.half[0] + 0.1), r.top + 0.02, r.at[1] + k * r.half[1])))
	for q in [["flame", 0.05, 0.2, 0.12], ["bowl", 0.1, 0.09, 0.03]]:
		var m := MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		var s := SphereMesh.new()
		s.radius = q[1]
		s.height = q[2]
		s.radial_segments = 6
		s.rings = 3
		m.mesh = s
		m.instance_count = at.size()
		for i in at.size():
			m.set_instance_transform(i, at[i].translated(Vector3(0, q[3], 0)))
		var n := MultiMeshInstance3D.new()
		n.multimesh = m
		n.material_override = SlicePalace._flame() if q[0] == "flame" else SliceArsenal._mat(Color(0.5, 0.24, 0.1), 0.8)
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.set_meta("hangs", true)
		add_child(n)
	var far := MultiMesh.new() # their glow, so that the city shines from afar
	far.transform_format = MultiMesh.TRANSFORM_3D
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 1.3
	far.mesh = quad
	far.instance_count = at.size()
	for i in at.size():
		far.set_instance_transform(i, at[i].translated(Vector3(0, 0.15, 0)))
	var glow := MultiMeshInstance3D.new()
	glow.multimesh = far
	glow.material_override = SliceFx.billboard_mat(SliceFx.halo(), true, Color(1.0, 0.52, 0.18, 0.55))
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glow.set_meta("hangs", true)
	add_child(glow)
	for q: Array in d.lights:
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.62, 0.3)
		l.light_energy = 5.5
		l.omni_range = q[3]
		l.omni_attenuation = 1.1
		l.position = Vector3(q[0], q[1], q[2])
		l.distance_fade_enabled = true
		l.distance_fade_begin = 55.0
		add_child(l)


## Which roof is under this place? "" if none.
func roof_at(p: Vector3) -> String:
	for r: Dictionary in d.roofs:
		var half: Array = r.get("half", [1.5, 1.5])
		if absf(p.x - r.at[0]) < half[0] + 0.3 and absf(p.z - r.at[1]) < half[1] + 0.3 and absf(p.y - r.top) < 0.3 + float(r.get("sinks", 0.0)):
			return r.get("id", "")
	return ""


func robot(w: Object, m: SliceTask) -> bool:
	if not d.ways.has(m.id):
		return false
	await load("res://slice/tests/roofs_robot.gd").new().path(w, self, d.ways[m.id])
	if m.id == "peak":
		for i in 10:
			if broken:
				break
			await w._go(stamp_at(), 0.6)
			w._stop()
			await w._press("s_interact")
			await w.t._frames(70)
		await w.t._frames(120) # the step is over when the peak lies below
	for x in lv.extras:
		if x is SliceAlarmBell and m.id in x.d.get("opens", []):
			return await x.robot(w, m)
	await w.t._frames(10)
	return m.d.type != "scene" and m.d.type != "fight"


func _put(c: SliceCarver, on_: Node3D, what := "") -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh = c.great_mesh()
	m.material_override = SliceOrnate.stone(what if what != "" else d.stone, lv)
	SliceGreat.stand(m, 1.0, 170.0)
	on_.add_child(m)
	return m


func _house(r: Dictionary) -> void:
	var hx: float = r.half[0]
	var hz: float = r.half[1]
	var low: float = r.get("low", 0.0)
	var top: float = r.top
	var ground := lv.height_at(r.at[0], r.at[1])
	var c := SliceCarver.new()
	var n := maxi(1, roundi((top - low) / FLOOR))
	var h := (top - low) / n
	if low <= 0.0:
		c.ring(SliceOrnate._foot(1.0, 0.5, 1.0), hx, hz, Vector3(0, ground - 0.1, 0))
	for f in n:
		var y := low + f * h
		for s in 4:
			var l := hx if s % 2 == 0 else hz
			var out := hz if s % 2 == 0 else hx
			SliceOrnateTown._side(c, -PI / 2 * s, Vector3.ZERO, func() -> void:
				SliceOrnate.bays(c, -l, l, y, h - 0.6, -out, f == 0, 1.0)
				if f > 0:
					var m := maxi(1, int(l * 2.0 / 5.0))
					for i in m:
						SliceOrnateFronts._window(c, Vector3((i + 0.5) / m * l * 2.0 - l, y + 0.8, -out), 1.0, 1.5, 1.0))
		c.ring(SliceOrnate._brow(0.6, 0.45, 1.0), hx, hz, Vector3(0, y + h - 0.6, 0))
	c.slab(Vector3(0, top, 0), hx + 0.28, hz + 0.28, true)
	for x in [-1.0, 1.0]: # a small shrine on every corner
		for z in [-1.0, 1.0]:
			if minf(hx, hz) > 4.0:
				SliceOrnate.kuta(c, Vector3(x * (hx - 0.6), top, z * (hz - 0.6)), 1.1, 1.7, 1.0)
				lv.world.add_box(Vector2(r.at[0] + x * (hx - 0.6), r.at[1] + z * (hz - 0.6)), Vector2(0.55, 0.55), 0.0, top - 0.1, top + 1.5)
	_put(c, self).position = Vector3(r.at[0], 0, r.at[1])
	lv.world.add_box(Vector2(r.at[0], r.at[1]), Vector2(hx + 0.25, hz + 0.25), 0.0, minf(low, ground - 1.0) if low <= 0.0 else low, top)


## What stands on a roof: ["inlay", x, z, half x, half z] a red floor, ["pavilion", x, z, wide], ["bed", x, z, half x, half z] flowers,
## ["rail", x, z, long, yaw], ["toys", x, z, yaw] a child's army of clay vanaras before a toy fort. x, z from the roof's middle.
func _garden(r: Dictionary, g: Array) -> void:
	var at := Vector3(r.at[0] + g[1], r.top, r.at[1] + g[2])
	var on_ := Vector2(at.x, at.z)
	var c := SliceCarver.new()
	match g[0]:
		"inlay":
			c.ring([[0.0, 0.0], [0.0, 0.05]], g[3], g[4])
			c.slab(Vector3(0, 0.05, 0), g[3], g[4], true)
			_put(c, self, "red").position = at
			lv.world.add_box(on_, Vector2(g[3], g[4]), 0.0, r.top - 0.2, r.top + 0.05)
		"pavilion":
			var w: float = g[3]
			c.ring([[0.0, 0.0], [0.0, 0.2, "petals"]], w * 0.5 + 0.3, w * 0.5 + 0.3)
			c.slab(Vector3(0, 0.2, 0), w * 0.5 + 0.3, w * 0.5 + 0.3, true)
			SliceOrnateTown.chhatri(c, Vector3(0, 0.2, 0), w, w * 1.5, 1.0)
			_put(c, self).position = at
			lv.world.add_box(on_, Vector2.ONE * (w * 0.5 + 0.3), 0.0, r.top - 0.2, r.top + 0.2)
			for i in 4:
				lv.world.add_box(on_ + Vector2(1 if i % 2 else -1, 1 if i > 1 else -1) * (w * 0.5 - 0.12), Vector2(0.2, 0.2), 0.0, r.top, r.top + w * 0.9)
		"bed":
			c.ring([[0.0, 0.0], [0.0, 0.4, "vine"], [0.06, 0.42], [0.06, 0.5]], g[3], g[4])
			c.slab(Vector3(0, 0.5, 0), g[3] + 0.06, g[4] + 0.06)
			_put(c, self).position = at
			lv.world.add_box(on_, Vector2(g[3] + 0.06, g[4] + 0.06), 0.0, r.top - 0.2, r.top + 0.5)
			var long: float = maxf(g[3], g[4]) * 2.0
			var n := maxi(2, int(long / 0.75))
			for i in n:
				var m := MeshInstance3D.new()
				m.mesh = PolyGreen.bush(i % 5, Color(0.16, 0.33, 0.15), Color(0.86, 0.34, 0.20) if i % 2 else Color(0.95, 0.80, 0.45))
				m.material_override = PolyGreen.wind()
				var k := ((i + 0.5) / n - 0.5) * (long - 0.3)
				var box := m.mesh.get_aabb()
				var size := (minf(g[3], g[4]) * 2.0 + 0.1) / maxf(box.size.x, 0.1)
				m.scale = Vector3.ONE * size
				m.position = at + Vector3(k if g[3] > g[4] else 0.0, 0.46 - box.position.y * size, 0.0 if g[3] > g[4] else k)
				add_child(m)
		"rail":
			SliceOrnateTown.rail(c, {"long": g[3]}, 1.0)
			var m := _put(c, self)
			m.position = at
			m.rotation.y = deg_to_rad(g[4])
			lv.world.add_box(on_, Vector2(g[3] * 0.5, 0.16), deg_to_rad(g[4]), r.top - 0.2, r.top + 0.95)
		"toys":
			var all := Node3D.new()
			add_child(all)
			all.position = at
			all.rotation.y = deg_to_rad(g[3])
			var clay := SliceArsenal._mat(Color(0.62, 0.33, 0.19), 0.9)
			for i in 3: # the fort they storm: two towers and a wall
				c.ring([[0.0, 0.0], [0.0, 0.34 if i else 0.24], [0.03, 0.36 if i else 0.25]], 0.09 if i else 0.4, 0.09 if i else 0.04, Vector3([0.0, -0.42, 0.42][i], 0, 0.75))
				c.slab(Vector3([0.0, -0.42, 0.42][i], 0.36 if i else 0.25, 0.75), 0.06 if i else 0.4, 0.06 if i else 0.04)
			for i in 14:
				var big := 1.5 if i == 0 else 1.0
				var q := Vector3((i % 5 - 2) * 0.24 + (i / 5) * 0.06, 0, 0.35 - (i / 5) * 0.27) if i else Vector3(0.02, 0.25, 0.75)
				_toy(c, q, 0.24 * big)
			var m := MeshInstance3D.new()
			m.mesh = c.mesh()
			m.material_override = clay
			all.add_child(m)


## One vanara of baked clay, h tall: feet, belly, head, two arms up and a tail.
func _toy(c: SliceCarver, foot: Vector3, h: float) -> void:
	c.turned([[h * 0.20, 0.0], [h * 0.17, h * 0.08], [h * 0.12, h * 0.22], [h * 0.19, h * 0.40], [h * 0.15, h * 0.58], [h * 0.07, h * 0.64], [h * 0.14, h * 0.74], [h * 0.14, h * 0.86], [h * 0.02, h]], 8, foot)
	c.turned([[h * 0.035, h * 0.02], [h * 0.05, h * 0.40], [h * 0.05, h * 0.62], [h * 0.01, h * 0.70]], 6, foot + Vector3(0, 0, -h * 0.24))
	for s in [-1.0, 1.0]:
		c.turned([[h * 0.05, h * 0.42], [h * 0.05, h * 0.84], [h * 0.01, h * 0.90]], 6, foot + Vector3(s * h * 0.23, 0, h * 0.03))


func _ledge(r: Dictionary) -> void:
	var b := SliceCarver.new()
	var hx: float = r.half[0]
	var hz: float = r.half[1]
	b.ring([[-0.5, -0.95], [-0.42, -0.7, "petals", 1.0], [-0.12, -0.5], [-0.12, -0.42, "beads", 1.0], [0.0, -0.36], [0.0, -0.06, "vine"], [-0.04, 0.0]], hx, hz)
	b.slab(Vector3.ZERO, hx - 0.04, hz - 0.04, true)
	b.slab(Vector3(0, -0.95, 0), hx - 0.5, hz - 0.5, false, true)
	_put(b, self).position = Vector3(r.at[0], r.top, r.at[1])
	held.append(lv.world.add_box(Vector2(r.at[0], r.at[1]), Vector2(hx, hz), 0.0, r.top - 0.6, r.top))


## A lamp as high as a house, as they stand before the temples: its bronze dish slides on the pillar.
func _dish(r: Dictionary) -> void:
	var top: float = r.top
	var sinks: float = r.get("sinks", 0.0)
	var ground := lv.height_at(r.at[0], r.at[1])
	var at := Vector2(r.at[0], r.at[1])
	var c := SliceCarver.new()
	SliceOrnate.pillar(c, Vector3(0, ground, 0), top - sinks - 0.7 - ground, 0.6, 1.0)
	_put(c, self).position = Vector3(at.x, 0, at.y)
	var n := Node3D.new()
	add_child(n)
	n.position = Vector3(at.x, top, at.y)
	n.set_meta("hangs", true)
	var p := SliceCarver.new()
	p.turned([[0.18, -0.7 - sinks], [0.18, -0.62], [0.5, -0.52, "petals", 1.0], [1.2, -0.22, "petals", 1.0], [1.45, -0.05, "beads", 1.0], [1.45, 0.0], [0.0, 0.0]], 20)
	_put(p, n, "bronze")
	for i in 8:
		var f := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.055
		s.height = 0.22
		s.radial_segments = 6
		s.rings = 3
		f.mesh = s
		f.material_override = SlicePalace._flame()
		f.position = Vector3(sin(TAU * i / 8), 0.0, cos(TAU * i / 8)) * 1.36 + Vector3(0, 0.1, 0)
		n.add_child(f)
	var box := lv.world.add_box(at, Vector2(1.1, 1.1), 0.0, top - 0.5, top)
	lv.world.add_box(at, Vector2(0.55, 0.55), 0.0, ground - 0.5, top - sinks - 0.75)
	held.append(box)
	_dishes.append({"node": n, "box": box, "top": top, "sinks": sinks, "y": top, "at": at})


func _bronze(c: Color, rough := 0.35) -> StandardMaterial3D:
	return SliceArsenal._mat(c, rough, 0.85)


## A window in a palace wall: two shutters, and somebody behind them.
func _window(q: Array) -> void:
	var n := Node3D.new()
	add_child(n)
	n.position = Vector3(q[0], q[1], q[2])
	var to := Vector3(q[3], 0, q[4])
	n.rotation.y = atan2(to.x, to.z)
	n.set_meta("hangs", true)
	var glow := MeshInstance3D.new()
	var g := QuadMesh.new()
	g.size = Vector2(1.1, 1.5)
	glow.mesh = g
	var gm := StandardMaterial3D.new()
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.albedo_color = Color(1.5, 0.75, 0.28)
	glow.material_override = gm
	glow.position = Vector3(0, 0.75, 0.03)
	n.add_child(glow)
	var leaves: Array = []
	for s in [-1.0, 1.0]:
		var hinge := Node3D.new()
		hinge.position = Vector3(s * 0.56, 0.75, 0.08)
		n.add_child(hinge)
		var m := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.55, 1.5, 0.06)
		m.mesh = b
		m.material_override = SliceArsenal._mat(Color("5a2c18"), 0.6)
		m.position.x = -s * 0.275
		hinge.add_child(m)
		leaves.append([hinge, s])
	var lane := MeshInstance3D.new() # the light that falls out: where the arrows will fly
	var lq := BoxMesh.new()
	lq.size = Vector3(LANE * 2.0, 2.6, 7.0)
	lane.mesh = lq
	var lm := StandardMaterial3D.new()
	lm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	lm.cull_mode = BaseMaterial3D.CULL_DISABLED
	lm.albedo_color = Color(1.0, 0.45, 0.12, 0.0)
	lane.material_override = lm
	lane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lane.position = Vector3(0, -0.3, 3.6)
	n.add_child(lane)
	_windows.append({"node": n, "leaves": leaves, "k": 0.0, "t": 1.3 * _windows.size(), "to": to, "lane": lm, "shot": 0})


const LANE := 1.05 ## metres to each side of a window that its arrows reach
const SHUT := 2.6 ## seconds: closed, the way is free
const WARNS := 1.2 ## opens, light falls out; no arrow yet
const SHOOTS := 1.5 ## three arrows


## Every window goes round by itself, the same way each time: he can watch it, wait on a ledge and leap when it closes.
func _tick_windows(dt: float) -> void:
	var h := lv.hero
	for w: Dictionary in _windows:
		var n: Node3D = w.node
		var gap := h.position - n.global_position
		var near: bool = absf(gap.z) < 13.0 and absf(gap.x) < 9.0 and absf(gap.y) < 9.0
		var was: float = w.t
		w.t = fmod(w.t + dt, SHUT + WARNS + SHOOTS)
		var open: bool = w.t > SHUT
		if near and open and was <= SHUT:
			lv.audio.play_at("click", n.global_position, 3.0, 0.6)
			w.shot = 0
		if near and w.t > SHUT + WARNS + 0.45 * w.shot and w.shot < 3 and open:
			w.shot += 1
			var from := n.global_position + Vector3(0, 0.75, 0) + (w.to as Vector3) * 0.3
			_shoot(from, from + (w.to as Vector3) * 10.0)
		w.k = move_toward(w.k, 1.0 if open else 0.0, dt * 2.6)
		var hot: bool = w.t > SHUT + WARNS
		w.lane.albedo_color.a = (0.30 if hot else 0.10 + 0.06 * sin(w.t * 18.0)) * w.k
		for l in w.leaves:
			l[0].rotation.y = l[1] * w.k * 1.9
		if hot and near and _hurt <= 0.0 and in_lane(w, h.position):
			_hurt = 1.2
			h.take_hit(9.0, n.global_position)
	_hurt -= dt


var _hurt := 0.0


## Does he stand in the light of this window?
func in_lane(w: Dictionary, p: Vector3) -> bool:
	var off: Vector3 = p + Vector3(0, 0.9, 0) - w.node.global_position
	var out: float = off.dot(w.to)
	return out > -0.5 and out < 7.0 and absf(off.dot((w.to as Vector3).cross(Vector3.UP))) < LANE and off.y > -1.6 and off.y < 2.4


## The burning arrow from a window; one is shown while the level loads (warm.gd).
func _arrow() -> Node3D:
	var n := Node3D.new()
	SliceTask._rod(Vector3(0, 0, -0.5), Vector3(0, 0, 0.4), 0.018, SliceArsenal._mat(Color(0.35, 0.2, 0.1), 0.8), n)
	var tip := SliceArsenal._lathe(n, [[0.0, 0.0], [0.05, 0.02], [0.0, 0.2]], SlicePalace._flame(), 6)
	tip.rotation.x = PI / 2
	tip.position.z = 0.4
	return n


func show_early(on: Node3D) -> void:
	on.add_child(_arrow())


func _shoot(from: Vector3, to: Vector3) -> void:
	var n := _arrow()
	add_child(n)
	n.look_at_from_position(from, from - (to - from), Vector3.UP)
	_arrows.append({"node": n, "way": (to - from).normalized(), "t": 0.0})
	lv.audio.play_at("swing2", from, -2.0, 1.6)


func _tick_arrows(dt: float) -> void: # only to be seen: whom they hit is decided by the light he stands in
	for a in _arrows.duplicate():
		a.t += dt
		a.node.position += a.way * 17.0 * dt
		if a.t > 1.4:
			a.node.queue_free()
			_arrows.erase(a)


func _in(q: Array, p: Vector3) -> bool:
	return p.x > q[0] and p.x < q[2] and p.z > q[1] and p.z < q[3]


## Is he on the way over the roofs?
func aloft(p_: Variant) -> bool:
	var p: Vector3 = p_ if p_ is Vector3 else Vector3(p_[0], 0, p_[1]) # the checks ask with a place of the plan
	return not d.zone.is_empty() and not (lv.story != null and not d.zone_until.is_empty() and lv.story.holds(d.zone_until)) and _in(d.zone, p) and not d.but.any(func(q): return _in(q, p))


func tick(dt: float) -> void:
	var h := lv.hero
	var up := aloft(h.position)
	for q: Dictionary in _dishes:
		var on_it: bool = h.mover.grounded() and Vector2(h.position.x, h.position.z).distance_to(q.at) < 1.6 and absf(h.position.y - q.y) < 0.4
		var y: float = move_toward(q.y, q.top - q.sinks if on_it else q.top, dt * (0.9 if on_it else 1.4))
		if y != q.y:
			if on_it:
				h.position.y += y - q.y
			q.y = y
			q.box.y1 = y
			q.box.y0 = y - 0.5
			q.node.position.y = y
	if up and h.mover.grounded() and h.position.y > float(d.zone[4]) + 0.5 and tops.values().any(func(t): return absf(h.position.y - t.y) < 0.1 and Vector2(h.position.x - t.x, h.position.z - t.z).length() < 16.0):
		if not _dishes.any(func(q): return q.at.distance_to(Vector2(h.position.x, h.position.z)) < 2.0):
			if [Vector3(0.9, 0, 0), Vector3(-0.9, 0, 0), Vector3(0, 0, 0.9), Vector3(0, 0, -0.9)].all(func(o): return absf(lv.world.floor_at(h.position + o + Vector3(0, 0.3, 0), 0.0, false).y - h.position.y) < 0.2): # not at the very edge: he would run over it again at once
				_safe = h.position
	if _back >= 0.0:
		_back += dt
		if _back > 0.4:
			_back = -1.0
			h.position = _safe
			h.mover.place(_safe)
			h.vel = Vector3.ZERO
			lv.snap_camera()
			lv.hud.fade_to(0.0, 0.4)
	elif up and _safe != Vector3.INF and h.position.y < d.zone[4]:
		_back = 0.0
		lv.hud.fade_to(1.0, 0.3)
	if not _windows.is_empty():
		_tick_windows(dt)
		_tick_arrows(dt)
	if _fall >= 0.0:
		_tick_peak(dt)
	_tick_stamp(dt)
	_teach_windows()
	if not _sent and not d.guards.is_empty() and lv.story.holds(d.guards_when):
		_sent = true
		for q: Array in d.guards:
			var m: SliceDemon = lv._spawn(SlicePlan.rakshasa(q[0]), Vector3(q[1], 0, q[2]), "roof", false)
			m.position = Vector3(q[1], d.guards_top, q[2])
			m.home = m.position
			m.stand_guard()
			_men.append(m)


func again() -> void:
	_drop_stamp()
	_back = -1.0
	_safe = Vector3.INF
	_sent = lv.extras.any(func(x): return x is SliceAlarmBell and x.on)
	for m in _men:
		if is_instance_valid(m):
			m.queue_free()
			lv.demons.erase(m)
	_men.clear()
	for q: Array in d.wakes:
		if lv.story.holds(q[0]) and not lv.story.holds(["done:garden"]):
			_safe = Vector3(q[1][0], q[1][2], q[1][1])
	if _safe != Vector3.INF:
		_back = 0.35 # put there in the next moment
	for a in _arrows:
		a.node.queue_free()
	_arrows.clear()


# ------------------------------------------------------------------ the peak of the palace
func _make_peak() -> void:
	var at := Vector3(d.peak.at[0], d.peak.top, d.peak.at[1])
	var c := SliceCarver.new()
	c.ring(SliceOrnate._foot(0.7, 0.3, 1.0), 2.0, 2.0)
	c.slab(Vector3(0, 0.7, 0), 2.1, 2.1, true)
	_put(c, self).position = at
	lv.world.add_box(Vector2(at.x, at.z), Vector2(2.1, 2.1), 0.0, at.y - 0.2, at.y + 0.7)
	_peak = Node3D.new()
	add_child(_peak)
	_peak.position = at + Vector3(0, 0.7, 0)
	var k := SliceCarver.new()
	SliceOrnate.kuta(k, Vector3.ZERO, 3.2, 5.2, 1.0)
	_put(k, _peak, "peak_gold")
	_peak.set_meta("box", lv.world.add_box(Vector2(at.x, at.z), Vector2(1.6, 1.6), 0.0, at.y + 0.6, at.y + 5.2))


func _tick_peak(dt: float) -> void:
	_fall += dt
	_peak.rotation.x = minf(2.4, 0.14 + 1.1 * _fall * _fall)
	_peak.position.y -= 6.0 * _fall * dt
	_peak.position.z += 3.4 * _fall * dt
	if _fall > 1.6: # only now is the step over: its scene would stop the fall in the air
		_peak.visible = false
		_fall = -1.0
		_peak_done()


func _peak_done() -> void:
	for x in lv.extras:
		if x.id == d.peak.get("flag", "") and not x.on:
			x.finish()


## The place where he stands to stamp: before the peak, on the side of the camera.
func stamp_at() -> Vector3:
	return Vector3(d.peak.at[0], d.peak.top, d.peak.at[1] - 3.1)


## The next ledge, bowl or roof on the way of this step, seen from where he stands; INF: he is there.
func next_on(step: String) -> Vector3:
	var ids: Array = d.ways.get(step, [])
	if ids.is_empty() or not aloft(lv.hero.position):
		return Vector3.INF
	var at := roof_at(lv.hero.position)
	if at != "" and lv.hero.mover.grounded():
		_stands = at
	var i := ids.find(_stands)
	return Vector3.INF if i == ids.size() - 1 else tops[ids[i + 1]] + Vector3(0, 0.2, 0)


var _stands := ""


func leads(flag_: String) -> Vector3:
	if flag_ == "on_tower":
		return next_on("tower")
	return stamp_at() + Vector3(0, 0.2, 0) if flag_ == d.peak.get("flag", "-") and not broken else Vector3.INF


var _stamp := -1.0 ## seconds since he lifted his foot
var _stamps := 0
const LIFTS := 0.45
const STAMP_ENDS := 0.95


## He goes to the ring, lifts his foot, and stamps on the foot of the golden peak: it leans, cracks, and falls at the third.
func _tick_stamp(dt: float) -> void:
	if d.peak.is_empty() or broken or not aloft(lv.hero.position) and _stamp < 0.0:
		return
	var h := lv.hero
	var foot := Vector3(d.peak.at[0], d.peak.top + 0.75, d.peak.at[1] - 1.75) # the edge of its plinth
	if _stamp < 0.0:
		if lv.in_scene() or _back >= 0.0 or h.position.distance_to(stamp_at()) > 40.0 or not lv.missions.any(func(m): return m.id == "peak" and not m.done and not m.waits()):
			return
		if not lv.guide.spot(stamp_at(), 1.3, "Stand here"):
			return
		if not h.mover.grounded():
			return
		lv.guide.press("s_interact", "Stamp on the golden peak" if _stamps == 0 else "Again! It is cracking")
		if Input.is_action_just_pressed("s_interact") and h.input_enabled:
			_stamp = 0.0
			h.mounted = true
			h.crouching = false
			h._end_attack()
			h.stop_action()
		return
	_stamp += dt
	h.facing = lerp_angle(h.facing, 0.0, clampf(dt * 14.0, 0, 1))
	h.position = h.position.lerp(Vector3(foot.x, d.peak.top, foot.z - 0.62), clampf(dt * 9.0, 0, 1))
	h.play_clip("Idle", 0.15)
	var l := SliceLimbs.on(h.skel)
	var up := smoothstep(0.0, LIFTS, _stamp)
	var down := smoothstep(LIFTS, LIFTS + 0.09, _stamp)
	var back := smoothstep(0.72, STAMP_ENDS, _stamp)
	var rest := h.position + Vector3(-0.1, 0.09, 0)
	var high := Vector3(foot.x - 0.08, h.position.y + 1.25, foot.z - 0.25)
	var on_it := Vector3(foot.x - 0.08, foot.y + 0.09, foot.z + 0.05)
	var at := rest.lerp(high, up).lerp(on_it, down).lerp(rest, back)
	l.aim("foot.R", at, 1.0, Vector3.BACK)
	l.bend = -0.12 * up * (1.0 - down) + 0.22 * down * (1.0 - back)
	l.sink = 0.05 * up + 0.08 * down * (1.0 - back)
	if _stamp >= LIFTS + 0.07 and _stamp - dt < LIFTS + 0.07:
		_stamps += 1
		lv.ground_impact(on_it, 1.5)
		lv.kick(0.7)
		lv.audio.play_at("bell", _peak.global_position, 2.0, 0.6)
		SliceFx.burst(lv, _peak.global_position + Vector3(0, 0.6, -1.5), "sparks", Vector3.UP, 1.4)
		if _stamps >= int(d.peak.get("stamps", 3)):
			_break()
		else:
			_peak.create_tween().tween_property(_peak, "rotation:x", 0.07 * _stamps, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	if _stamp >= STAMP_ENDS:
		_drop_stamp()


func _drop_stamp() -> void:
	if _stamp >= 0.0:
		_stamp = -1.0
		lv.hero.mounted = false
		lv.hero.mover.place(lv.hero.position)
		SliceLimbs.on(lv.hero.skel).rest()


## The first window he comes to: what it does and when to leap, until he is past the second.
func _teach_windows() -> void:
	if _windows.size() < 2 or not aloft(lv.hero.position):
		return
	var h := lv.hero
	var first_: Vector3 = _windows[0].node.global_position
	var last_: Vector3 = _windows[1].node.global_position
	if h.position.z < first_.z - 7.0 or h.position.z > last_.z + 1.0 or absf(h.position.x - first_.x) > 6.0:
		return
	var w: Dictionary = _windows[0] if h.position.z < first_.z else _windows[1]
	var open: bool = w.t > SHUT
	lv.guide.steps(["Stand on a ledge: the arrows do not reach it", "Wait until the window closes", "Leap past it"], 2 if not open else 1)
	if not open and w.t < SHUT - 0.9 and h.mover.grounded():
		lv.guide.press("s_jump", "Now! The window is closed")


func _break(quiet := false) -> void:
	if broken or _peak == null:
		return
	_peak.rotation.x = 0.0 if quiet else _peak.rotation.x
	broken = true
	var b: SliceWorld.Box = _peak.get_meta("box")
	b.y0 = -60.0
	b.y1 = -59.0
	if quiet:
		_peak.visible = false
	else:
		_fall = 0.0
		lv.audio.play_at("slam", _peak.global_position, 5.0, 0.5)
		lv.kick(1.0)
		lv.slow_motion(0.4, 0.5)
		for i in 5:
			SliceFx.burst(lv, _peak.global_position + Vector3(randf_range(-1.5, 1.5), 1.0 + i, randf_range(-1.5, 1.5)), "stones", Vector3.UP, 1.8)
	if quiet:
		_peak_done()


func struck(h: SliceHero, _c: Dictionary) -> void:
	if not d.peak.is_empty() and not broken and h.position.distance_to(Vector3(d.peak.at[0], d.peak.top, d.peak.at[1])) < 5.2:
		lv.hud.toast("The gold only rings. Stand in the ring of light and use your foot", true)


func memory() -> Dictionary:
	return {"on": on, "broken": broken}


func recall(m: Dictionary) -> void:
	super(m)
	if m.get("broken", false):
		_break(true)


## For the search robot: where one can stand.
func steps() -> Array:
	return tops.values()


func climbs() -> bool:
	return false
