extends SliceExtra
## The field under the last battle (chapter 10, Rama and Ravana) takes part in the fight.
## From the stage `strays` of the boss on, arrows of Ravana that miss Rama's chariot come down here: a ring on the ground, then the blow.
## At the stage `tears` the ground splits for good along `cracks`: each in turn smokes, then fire stands in it.
## Both hurt Angada, and both open the boss who stands in them: who draws him there needs no gift.
## "at": the middle of the fight, "cracks": [[[x, z], [x, z], ...], ...] measured from it, "still": the stage from which on all is quiet.

const WARN := 1.5
const BURNS := 1.7
const HALF := 0.95 ## metres to each side of a crack that the fire takes

var _cracks: Array = [] ## {pts, node, mat, fires, marks, t: -1 rests, hit}
var _torn := false
var _next := 5.0
var _turn := 0
var _stray := 7.0
var _falls: Array = [] ## {at, t, mark}
var _told := {}


func first() -> Dictionary:
	return {"cracks": [], "strays": 1, "tears": 5, "still": 9, "every": 4.6, "arrows": 9.0, "dmg": 13.0}


func begin() -> void:
	global_position = Vector3.ZERO
	for q in d.cracks:
		var pts: Array = q.map(func(p): return Vector2(d.at[0] + p[0], d.at[1] + p[1]))
		var c := {"pts": pts, "t": -1.0, "hit": false, "fires": [], "marks": []}
		var n := MeshInstance3D.new()
		n.mesh = _ribbon(pts)
		n.material_override = _glow()
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.visible = false
		add_child(n)
		c.node = n
		c.mat = n.material_override
		for i in pts.size() - 1:
			var many := maxi(1, int(pts[i].distance_to(pts[i + 1]) / 2.2))
			for k in many:
				var p: Vector2 = pts[i].lerp(pts[i + 1], (k + 0.5) / many)
				var f := SliceFx.fire(1.5, false)
				add_child(f)
				f.global_position = Vector3(p.x, lv.height_at(p.x, p.y), p.y)
				f.visible = false
				c.fires.append(f)
		_cracks.append(c)


static func _glow() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform float hot = 0.25;
uniform float shown = 1.0;
void fragment() {
	float in_by = 1.0 - abs(UV.x * 2.0 - 1.0);
	float core = smoothstep(0.35, 0.95, in_by);
	float beat = 0.8 + 0.2 * sin(TIME * 2.3 + UV.y * 1.7);
	ALBEDO = mix(vec3(0.02, 0.014, 0.012), vec3(2.2, 0.55, 0.08) * (0.35 + hot) * beat, core);
	ALPHA = smoothstep(0.0, 0.22, in_by) * shown;
}"""
	return m


## A jagged strip that lies on the land, hills and all, narrow at both ends.
func _ribbon(pts: Array) -> ArrayMesh:
	var dice := RandomNumberGenerator.new()
	dice.seed = 11 + int(pts[0].x * 7.0)
	var line: Array[Vector2] = []
	for i in pts.size() - 1:
		var n := maxi(2, int(pts[i].distance_to(pts[i + 1]) / 0.8))
		for k in n:
			line.append(pts[i].lerp(pts[i + 1], float(k) / n) + Vector2(dice.randf_range(-0.22, 0.22), dice.randf_range(-0.22, 0.22)))
	line.append(pts[-1])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in line.size():
		var way := (line[mini(i + 1, line.size() - 1)] - line[maxi(i - 1, 0)]).normalized()
		var side := Vector2(-way.y, way.x) * 0.55 * clampf(minf(i, line.size() - 1 - i) / 3.0, 0.05, 1.0) * dice.randf_range(0.7, 1.25)
		for s in 2:
			var p := line[i] + side * (1.0 if s == 0 else -1.0)
			st.set_uv(Vector2(s, i * 0.8))
			st.add_vertex(Vector3(p.x, lv.height_at(p.x, p.y) + 0.05, p.y))
	return st.commit()


func _boss() -> SliceTen:
	return lv.boss as SliceTen if is_instance_valid(lv.boss) and not lv.boss.dead and lv.stage == "boss" else null


func tick(dt: float) -> void:
	var b := _boss()
	var h := lv.hero
	var fights := b != null and not h.dead and not lv.in_scene() and lv.arena.intro_t < 0.0 and b.stage < int(d.still)
	if not fights:
		_quiet(b != null and b.stage >= int(d.still) or "boss" in lv.camps_broken)
		return
	if b.stage < int(d.tears) and _torn:
		_mend()
	if b.stage >= int(d.tears) and not _torn:
		_tear()
	if b.state == "turn":
		return
	if b.stage >= int(d.strays):
		_arrows(dt, b)
	if _torn:
		_fires(dt, b)


func _say(what: String, words: String) -> void:
	if not _told.has(what):
		_told[what] = true
		lv.hud.toast(words, true)


func _tear() -> void:
	_torn = true
	_next = 4.0
	for c in _cracks:
		c.node.visible = true
		c.t = -1.0
		create_tween().tween_method(func(v): c.mat.set_shader_parameter("shown", v), 0.0, 1.0, 0.9)
		for f in c.fires:
			SliceFx.burst(lv, f.global_position + Vector3(0, 0.3, 0), "dust", Vector3.UP, 1.6)
	lv.kick(1.0)
	lv.audio.play_at("slam", lv.ground(d.at), 3.0, 0.55)
	_say("tears", "The earth splits under the two kings! Draw the guard on to a crack before the fire comes")


func _mend() -> void:
	_torn = false
	for c in _cracks:
		c.node.visible = false
		_rest(c)


func _quiet(for_good: bool) -> void:
	for q in _falls:
		q.mark.fade()
	_falls.clear()
	_stray = maxf(_stray, 5.0)
	_next = maxf(_next, 3.0)
	for c in _cracks:
		if c.t >= 0.0:
			_rest(c)
		if for_good:
			c.mat.set_shader_parameter("hot", 0.0)


func _rest(c: Dictionary) -> void:
	c.t = -1.0
	c.mat.set_shader_parameter("hot", 0.25)
	for f in c.fires:
		f.visible = false
	for m in c.marks:
		m.fade()
	c.marks.clear()


func _off(c: Dictionary, p: Vector3) -> float:
	var at := Vector2(p.x, p.z)
	var best := 99.0
	for i in c.pts.size() - 1:
		best = minf(best, at.distance_to(Geometry2D.get_closest_point_to_segment(at, c.pts[i], c.pts[i + 1])))
	return best


# ------------------------------------------------------------------ fire out of the ground
func _fires(dt: float, b: SliceTen) -> void:
	_next -= dt
	if _next <= 0.0 and not _cracks.is_empty():
		_next = float(d.every)
		var c: Dictionary = _cracks[_turn % _cracks.size()]
		_turn += 1
		if c.t < 0.0:
			c.t = 0.0
			c.hit = false
			for i in c.pts.size() - 1:
				var way: Vector2 = c.pts[i + 1] - c.pts[i]
				var m := SliceMark.new()
				lv.add_child(m)
				m.lay(lv, "lane", Vector3(c.pts[i].x, 0, c.pts[i].y), atan2(way.x, way.y), {"far": way.length(), "wide": HALF * 2.0})
				c.marks.append(m)
			lv.audio.play_at("ignite", lv.ground([c.pts[1].x, c.pts[1].y]), -8.0, 0.6)
	for c in _cracks:
		if c.t < 0.0:
			continue
		var was: float = c.t
		c.t += dt
		if c.t < WARN:
			c.mat.set_shader_parameter("hot", 0.25 + 1.2 * c.t / WARN)
			for m in c.marks:
				m.fill(c.t / WARN)
			continue
		if was < WARN:
			for m in c.marks:
				m.fade()
			c.marks.clear()
			for f in c.fires:
				f.visible = true
			lv.kick(0.25)
			lv.audio.play_at("ignite", lv.ground([c.pts[1].x, c.pts[1].y]), 1.0, 0.8)
		if not c.hit and _off(c, lv.hero.position) < HALF and lv.hero.position.y - lv.height_at(lv.hero.position.x, lv.hero.position.z) < 1.6:
			c.hit = true
			lv.hero.take_hit(float(d.dmg), lv.hero.position + Vector3(0.1, 0, 0.1))
		if _off(c, b.position) < HALF + 0.9:
			b.caught_by("The ground burns under him! Strike!")
		if c.t > WARN + BURNS:
			_rest(c)


# ------------------------------------------------------------------ arrows that miss the chariot of the gods
func _arrows(dt: float, b: SliceTen) -> void:
	_stray -= dt
	if _stray <= 0.0:
		_stray = float(d.arrows) * randf_range(0.85, 1.2)
		var at := lv.hero.position + Vector3(randf_range(-0.8, 0.8), 0, randf_range(-0.8, 0.8))
		var m := SliceMark.new()
		lv.add_child(m)
		m.lay(lv, "ring", at, 0.0, {"far": 2.3})
		_falls.append({"at": lv.ground([at.x, at.z]), "t": 0.0, "mark": m})
		_say("strays", "Ravana's arrows miss the golden chariot and come down here. Let one find the guard")
	for q in _falls.duplicate():
		q.t += dt
		q.mark.fill(q.t / WARN)
		if q.t < WARN:
			continue
		_falls.erase(q)
		q.mark.fade()
		var from: Vector3 = lv.duel.middle() + Vector3(0, 9, 0) if lv.duel else q.at + Vector3(12, 14, 12)
		SliceGifts.streak(lv, from, q.at, 0.16, Color(1.0, 0.25, 0.1, 0.9), 0.4)
		SliceFx.burst(lv, q.at + Vector3(0, 0.4, 0), "sparks", Vector3.UP, 2.4)
		SliceFx.burst(lv, q.at + Vector3(0, 0.2, 0), "dust", Vector3.UP, 1.6)
		lv.audio.play_at("bolt", q.at, 0.0, 0.7)
		lv.kick(0.25)
		if lv.hero.position.distance_to(q.at) < 2.3:
			lv.hero.take_hit(float(d.dmg), q.at)
		if (b.position - q.at).slide(Vector3.UP).length() < 2.3 + 0.8:
			b.caught_by("His own king's arrow has struck him! Strike!")


func _exit_tree() -> void:
	for q in _falls:
		if is_instance_valid(q.mark):
			q.mark.queue_free()
