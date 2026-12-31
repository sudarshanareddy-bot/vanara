extends SliceExtra
## Only shadows tell the truth (The Palace of Maya, Surya's third step). Things of gold that all look alike: a screen
## that shuts a way, a tree. What throws a shadow is there. What throws none was never there: he walks through it, the
## long ray goes through it, and it melts like mist when he or the light touches it.
##   things: {"id", "k": "screen" or "tree", "at": [x, z], "turn", "size": [wide, high, deep] (screen), "big" (tree),
##            "real": true or false, "opens": a flag that goes up when a false one has melted}
##   lamps:  {"at": [x, z], "up": metres, "reach": metres, "bright"}: a low golden light BEHIND the things, so that their
##           shadows fall towards him and he can read them on the floor before him

const Flag := preload("res://slice/extras/flag.gd")
const MELT := 1.4 ## seconds
var things: Array = [] ## {d, node, real, gone (0 to 1), melting, parts}


func first() -> Dictionary:
	return {"things": [], "lamps": [], "gold": 0.9, "tint": [0.74, 0.60, 0.34]}


func begin() -> void:
	_lamps()
	var m := Carved.stone(float(d.gold), "courses", SliceRealm.col(d.tint))
	for q: Dictionary in d.things:
		var n := Node3D.new()
		add_child(n)
		n.top_level = true
		n.global_position = lv.ground(q.at)
		n.rotation.y = deg_to_rad(float(q.get("turn", 0.0)))
		var real: bool = q.get("real", true)
		var half := Vector2(0.4, 0.4)
		var high := 5.0
		if q.get("k", "screen") == "tree":
			var big := float(q.get("big", 1.0))
			Carved._put(n, SliceOrnate.cut("golden_tree", {"high": 5.0 * big, "seed": int(q.get("seed", 2))}).mesh(), SliceOrnate.stone("gold", lv))
			half = Vector2(0.3, 0.3) * big
			high = 3.0 * big
		else:
			var s: Array = q.get("size", [3.0, 4.0, 0.5])
			var w := float(s[0])
			var h := float(s[1])
			var t := float(s[2])
			Carved.panel(n, Vector3(w, 0.4, t + 0.3), Vector3(0, 0.2, 0), Carved.as_(m, "beads"))
			Carved.panel(n, Vector3(w - 0.3, h - 0.9, t), Vector3(0, 0.4 + (h - 0.9) * 0.5, 0), Carved.as_(m, q.get("carve", "sun")))
			Carved.panel(n, Vector3(w + 0.2, 0.5, t + 0.4), Vector3(0, h - 0.25, 0), Carved.as_(m, "frieze"))
			half = Vector2(w * 0.5, t * 0.5 + 0.15)
			high = h
		var parts: Array = n.find_children("*", "GeometryInstance3D", true, false)
		for g: GeometryInstance3D in parts:
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if real else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if real:
			var g := n.global_position
			lv.world.add_box(Vector2(g.x, g.z), half, n.rotation.y, g.y - 1.0, g.y + maxf(high, 7.5))
		things.append({"d": q, "node": n, "real": real, "gone": 0.0, "melting": false, "parts": parts, "half": half})


func _lamps() -> void:
	for q: Dictionary in d.lamps:
		var l := OmniLight3D.new()
		add_child(l)
		l.top_level = true
		l.global_position = lv.ground(q.at) + Vector3(0, float(q.get("up", 1.5)), 0)
		l.omni_range = float(q.get("reach", 20.0))
		l.omni_attenuation = 0.55
		l.light_energy = float(q.get("bright", 5.0))
		l.light_color = Color(1.0, 0.86, 0.58)
		l.shadow_enabled = true
		l.shadow_bias = 0.06
		var ball := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.28
		sm.height = 0.56
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = Color(1.0, 0.9, 0.62)
		sm.material = mat
		ball.mesh = sm
		ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		l.add_child(ball)
		Carved.pillar(self, to_local(lv.ground(q.at)), float(q.get("up", 1.5)) - 0.1, 0.22, Carved.stone(float(d.gold), "courses", SliceRealm.col(d.tint)))


func piece(id_: String) -> Dictionary:
	for t: Dictionary in things:
		if t.d.get("id", "") == id_:
			return t
	return {}


func tick(dt: float) -> void:
	var ray := other("long_ray")
	var hp := lv.hero.position
	for t: Dictionary in things:
		if t.real or t.gone >= 1.0:
			continue
		var n: Node3D = t.node
		if not t.melting:
			var loc := (hp - n.global_position).rotated(Vector3.UP, -n.rotation.y)
			var touched: bool = absf(loc.x) < t.half.x + 0.2 and absf(loc.z) < t.half.y + 0.5 and absf(hp.y - n.global_position.y) < 3.0
			if touched or ray != null and ray.lit(n.global_position + Vector3(0, 1.0, 0)):
				t.melting = true
				lv.audio.play_at("bell", n.global_position, -9.0, 0.7)
		else:
			t.gone = minf(t.gone + dt / MELT, 1.0)
			for g: GeometryInstance3D in t.parts:
				g.transparency = t.gone
			if t.gone >= 1.0:
				n.visible = false
				if t.d.has("opens"):
					Flag.raise(lv, t.d.opens)


func again() -> void:
	pass


func memory() -> Dictionary:
	return {"on": on, "gone": things.map(func(t): return t.gone >= 1.0)}


func recall(m: Dictionary) -> void:
	super.recall(m)
	var g: Array = m.get("gone", [])
	for i in mini(g.size(), things.size()):
		if g[i]:
			things[i].gone = 1.0
			things[i].node.visible = false
