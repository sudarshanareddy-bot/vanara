extends SliceExtra
## The Palace of Maya: people of stone who stand asleep in niches cut into the rock. Where Surya's light falls on one, it
## lifts its head, turns to gold and does the one thing it was carved for: it raises its flag, and its stone lotuses
## open across a shaft. When the light leaves, it sleeps again and the lotuses close, unless "stays" is true.
##   carvings: {"id", "at": [x, z], "yaw": where it looks (0 is +z, 90 is +x), "size": [wide, high], "who": a name in people.json,
##              "by": "ray" (the long ray must end on it) or "sun" (the small sun near it is enough), "stays": awake for good,
##              "opens": a flag (extras/flag.gd) that is up while it is awake, "sleeps": clip, "wakes": clip,
##              "rows": [{"from": [x, z], "to": [x, z], "high", "deep", "gap"}]}

const Flag := preload("res://slice/extras/flag.gd")
const NEAR := 6.5 ## so close the small sun must hang for "by": "sun"

var all: Array = [] ## {d, id, node, at (on the floor before it), body, stone, back, lamp, lotuses, awake, k}


func first() -> Dictionary:
	return {"carvings": [], "gold": 0.45, "tint": [0.60, 0.52, 0.42]}


func begin() -> void:
	for q: Dictionary in d.carvings:
		_niche(q)


func _stone(kind: String, gold := -1.0) -> ShaderMaterial:
	return Carved.stone(float(d.gold) if gold < 0.0 else gold, kind, SliceRealm.col(d.tint))


func _niche(q: Dictionary) -> void:
	var w: float = q.get("size", [2.6, 4.2])[0]
	var h: float = q.get("size", [2.6, 4.2])[1]
	var n := Node3D.new()
	add_child(n)
	n.global_position = lv.ground(q.at)
	n.rotation.y = deg_to_rad(float(q.yaw))
	var out := Vector3(sin(n.rotation.y), 0, cos(n.rotation.y))
	Carved.panel(n, Vector3(w + 2.0, h + 2.6, 0.7), Vector3(0, (h + 2.6) * 0.5 - 0.3, -0.55), _stone("courses", 0.0))
	var back_m: ShaderMaterial = _stone("lotus", 0.7).duplicate()
	Carved.panel(n, Vector3(w, h, 0.2), Vector3(0, h * 0.5 + 0.55, -0.22), back_m)
	for s in [-1.0, 1.0]:
		Carved.panel(n, Vector3(0.55, h + 0.3, 0.75), Vector3(s * (w * 0.5 + 0.3), h * 0.5 + 0.55, 0.0), _stone("vine"))
	Carved.panel(n, Vector3(w + 1.9, 0.55, 1.1), Vector3(0, 0.27, 0.08), _stone("frieze"))
	Carved.panel(n, Vector3(w + 1.9, 0.6, 0.95), Vector3(0, h + 1.0, 0.05), _stone("frieze"))
	Carved.arch(n, Vector3(0, h + 1.3, 0.0), w * 0.42, 0.3, _stone("sun", 0.8))
	var f := SliceVanara.new()
	var man: Dictionary = SliceStory.read("people").get(q.get("who", "hermit"), {})
	f.set_meta("who", q.get("who", "hermit"))
	n.add_child(f)
	f.setup(man.get("look", "prince"), Color(man.get("tint", "ffffff")))
	f.scale = Vector3.ONE * h * 0.86 / 1.8
	f.position = Vector3(0, 0.55, 0.12)
	f.play_clip(q.get("sleeps", "Bow_Head_Stay"), 0.0)
	f.set_meta("hangs", true) # its floor is the sill
	var b := StandardMaterial3D.new()
	b.albedo_color = Color(0.47, 0.42, 0.36)
	b.roughness = 0.9
	b.emission_enabled = true
	b.emission = Color(1.0, 0.66, 0.24)
	b.emission_energy_multiplier = 0.0
	for x in SliceActor._all(f, "MeshInstance3D"):
		x.material_override = b
	var lamp := OmniLight3D.new()
	n.add_child(lamp)
	lamp.position = Vector3(0, h * 0.62, 1.3)
	lamp.light_color = Color(1.0, 0.74, 0.40)
	lamp.omni_range = 9.0
	lamp.light_energy = 0.0
	lamp.visible = false
	var g := n.global_position
	lv.world.add_box(Vector2(g.x, g.z), Vector2(w * 0.5 + 1.0, 0.62), n.rotation.y, g.y - 1.0, g.y + h + 2.4)
	var lot: Array = []
	for r: Dictionary in q.get("rows", []):
		var a := Vector2(r.from[0], r.from[1])
		var e := Vector2(r.to[0], r.to[1])
		var many := maxi(roundi(a.distance_to(e) / float(r.get("gap", 2.5))), 1)
		for i in many + 1:
			var p := a.lerp(e, float(i) / many)
			var l := StoneLotus.new()
			add_child(l)
			l.top_level = true
			l.setup(lv, Vector3(p.x, r.high, p.y), float(r.get("deep", 12.0)) + 1.0, i * 0.5)
			lot.append(l)
	all.append({"d": q, "id": q.id, "node": n, "at": g + out * 0.75, "body": f, "stone": b, "back": back_m, "lamp": lamp, "lotuses": lot, "awake": false, "k": 0.0})


func piece(id_: String) -> Dictionary:
	for c: Dictionary in all:
		if c.id == id_:
			return c
	return {}


func _lit(c: Dictionary) -> bool:
	if c.d.has("when") and not lv.story.holds(c.d.when): # a fight that strays towards them does not solve them
		return false
	if c.d.get("by", "ray") == "sun":
		var sun := other("small_sun")
		return sun != null and sun.shines() and sun.at.distance_to(c.at + Vector3(0, 1.9, 0)) < NEAR
	var ray := other("long_ray")
	return ray != null and ray.path.size() > 1 and _ends_here(ray.path[-1], c)


## The light must end on the carving itself; a ray that only passes by leaves it asleep.
func _ends_here(p: Vector3, c: Dictionary) -> bool:
	return Vector2(p.x - c.at.x, p.z - c.at.z).length() < float(c.d.get("size", [2.6, 4.2])[0]) * 0.5 + 0.9 and absf(p.y - c.at.y - 1.85) < 2.5


func tick(dt: float) -> void:
	var every := not all.is_empty()
	for c: Dictionary in all:
		var now: bool = _lit(c) or (c.awake and c.d.get("stays", false))
		if now != c.awake:
			_turn(c, now)
		every = every and c.awake
		c.k = move_toward(c.k, 1.0 if c.awake else 0.0, dt * 0.9)
		c.stone.emission_energy_multiplier = 0.22 * c.k
		c.stone.albedo_color = Color(0.47, 0.42, 0.36).lerp(Color(0.78, 0.55, 0.22), c.k)
		c.stone.metallic = 0.85 * c.k
		c.stone.roughness = lerpf(0.9, 0.32, c.k)
		c.back.set_shader_parameter("glow", 0.9 * c.k)
		c.lamp.visible = c.k > 0.01
		c.lamp.light_energy = 3.0 * c.k
		for l: StoneLotus in c.lotuses:
			l.tick(dt, c.awake, false)
	if every:
		on = true


func _turn(c: Dictionary, now: bool) -> void:
	c.awake = now
	c.body.play_clip(c.d.get("wakes", "Idle") if now else c.d.get("sleeps", "Bow_Head_Stay"), 0.9)
	lv.audio.play_at("bell" if now else "ward", c.at, -4.0 if now else -14.0, 0.8)
	if c.d.has("opens"):
		Flag.raise(lv, c.d.opens, now)


func memory() -> Dictionary:
	return {"on": on, "awake": all.filter(func(c): return c.awake and c.d.get("stays", false)).map(func(c): return c.id)}


func recall(m: Dictionary) -> void:
	super.recall(m)
	for i in m.get("awake", []):
		var c := piece(i)
		if not c.is_empty() and not c.awake:
			_turn(c, true)
			c.k = 1.0


func stands_open() -> void:
	for c: Dictionary in all:
		for l: StoneLotus in c.lotuses:
			l.box.y1 = l._top + 0.04
			l.box.y0 = -100.0
