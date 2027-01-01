class_name SliceArts
extends SliceLord
## What a lord can do besides lord.gd: the moves that ask a question no other boss asks.
## Numbers in tools/levels/bosses.py ("script": "arts"). Kinds of move:
##   uproot  he goes to a tree that stands, tears it out and throws it; the pit stays.
##           Rain makes the pit mud, and he who walks over it sinks in (plan "grove": how many trees)
##   hurl with "leaves": "pool"  what he throws bursts and leaves water; lightning finds him while he stands in it
##   seize   he reaches for Angada's shadow. A lit fire turns it: away from him, and he
##           grasps light (plan "fires": how many stand round, "lit": how many burn at first)
##   ride    on a chariot round the ring, arrows, now and then straight across. Arrows
##           sent back, blows as he passes, or stone in his way break it ("wheel")
##   gallop  a horseman's charge, "passes" times running. Stone in his way: he falls ("falls" times)
##   stance  he stands like a mirror: whoever strikes him is struck. Wait, and he is open
##   spikes  crystals burst out of the ground in a row; the last stay and can be climbed
##   unseen  only the line of his shot shows where he stands
##   hew     his axe cracks the ground; the second time in the same place it swallows him
##   copies with "burst": radius  a false one that is struck flies apart and hurts
## A stage with "yields": seconds. He gives up once Angada has not struck for so long.

var _spots: Array = [] ## {kind: pit, pool, plate; at, r, node, wet}
var _trees: Array = [] ## {at, node, box}
var _fires: Array = [] ## {at, node, flame, left}
var _hole := 0.0 ## how deep he stands in the ground
var _in_hole := false
var _deep := 0.27 ## as a share of his height
var _sank_at := -99.0
var _owed := 0.0 ## open for so long once the new stage has begun
var chariot: SliceChariot
var _wheel := 0.0
var _across := 0.0
var _volley := 0
var _shot_in := 0.0
var _passes := 0
var _shied := 0
var _spike: Array = [] ## where they will come up
var _standing: Array = [] ## {node, box, t}
var _strip: SliceShadowHand ## Angada's shadow while she reaches for it
var _light := 0.0
var _shots := 0
var _calm := 0.0
var _said := 0
var hidden := false ## unseen, but there


func prepare(p: Dictionary, a: SliceArena, from_stage := 0) -> void:
	super(p, a, from_stage)
	level.gifts.used.connect(_gift_at)
	for i in int(p.get("grove", 0)):
		_plant(_place_round(i, int(p.grove), 0.72, 0.35))
	for i in int(p.get("fires", 0)):
		_set_fire_bowl(_place_round(i, int(p.fires), 0.6, 0.0), i < int(p.get("lit", 0)))


func _place_round(i: int, n: int, far: float, off: float) -> Vector3:
	var a := TAU * (i + off) / n
	var q: Vector3 = level.world.collide(arena.centre + Vector3(sin(a), 0, cos(a)) * arena.ring_r * far, 1.2).p
	q.y = level.height_at(q.x, q.z)
	return q


func _exit_tree() -> void:
	_clean()


## Nothing of the fight stays when he is gone or it begins anew.
func _clean() -> void:
	for q in _trees + _standing:
		level.world.boxes.erase(q.box)
	for q in _spots + _trees + _fires + _standing:
		if is_instance_valid(q.node):
			q.node.queue_free()
	for q in [_strip, chariot]:
		if is_instance_valid(q):
			q.queue_free()
	_spots.clear()
	_trees.clear()
	_fires.clear()
	_standing.clear()
	_strip = null
	chariot = null


func die(push: Vector3, how := "") -> void:
	hidden = false
	_clean()
	super(push, how)


# ------------------------------------------------------------------ every frame
func _every_frame(dt: float) -> void:
	super(dt)
	_tick_spots(dt)
	for f in _fires:
		if f.left > 0.0:
			f.left -= dt
			if f.left <= 0.0:
				_douse(f)
	for q in _standing.duplicate():
		q.t -= dt
		if q.t <= 0.0:
			_shatter(q)
	if _strip and state != "seize":
		_strip.queue_free()
		_strip = null
	if hidden and state != "unseen":
		_show_himself()
	if plan.stages[stage].has("yields") and not state in ["turn", "stunned", "held", "emerge"]:
		_waits(dt)


func _finish(dt: float, before: Vector3) -> void:
	super(dt, before)
	if not state in ["exposed", "rest"]:
		_in_hole = false
	_hole = move_toward(_hole, _deep * tall() if _in_hole else 0.0, dt * 6.0)
	model.position.y -= _hole
	if hidden:
		_only_shadow(move.get("shadow", false))
		model.visible = move.get("shadow", false)
	if chariot:
		model.position.y = lift + 1.0
		chariot.position = Vector3(position.x, level.height_at(position.x, position.z), position.z)
		chariot.rotation.y = facing


func _carry(dt: float, before: Vector3) -> void:
	super(dt, before)
	if plant and (_hole > 0.05 or chariot):
		plant.stands = false


func unseen() -> bool:
	return hidden or super()


# ---- what a level may call, when its own rain, roots or light have caught him
## The ground gives way under him, here and now.
func give_way(secs := 0.0, words := "The ground gives way under him! Strike!") -> void:
	if not state in ["exposed", "turn", "stunned", "held", "emerge", "dead"]:
		_sinks_in(_open_ground("pit", position, 1.9), words, "mud")
		opened = secs if secs > 0.0 else opened


## Something holds him: he stands open, but on his feet.
func caught(secs: float, words: String) -> void:
	if not state in ["exposed", "turn", "stunned", "held", "emerge", "dead"]:
		level.hud.toast(words)
		broken = maxf(broken, secs)
		stop_action()
		open_up(secs, "held")


## Light has fallen on him while he was unseen.
func seen(secs := 3.4) -> void:
	if hidden:
		_show_himself()
		_clear_marks()
		broken = maxf(broken, secs)
		level.hud.toast("The light shows him! Strike!")
		stop_action()
		open_up(secs, "found")


## What he cannot do now is not offered to him.
func _can(m: Dictionary) -> bool:
	return m.kind != "uproot" or not _trees.is_empty()


func _gift_at(what: String, at: Vector3, _dir: Vector3, r: float) -> void:
	if dead:
		return
	match what:
		"vishvakarma": # a stone rises right at his feet
			if "vishvakarma" in guard.get("by", []) and _flat_far(at, position) < r + radius + 2.0:
				break_guard()
		"varuna":
			for q in _spots:
				if q.kind == "pit" and _flat_far(q.at, at) < r + q.r:
					q.wet = 24.0
					q.node.material_override.set_shader_parameter("wet", 1.0)
					_once("pit", "The rain fills the pit he tore open. Lead him into it")
			for f in _fires:
				if f.left > 0.0 and _flat_far(f.at, at) < r:
					_douse(f)
		"agni":
			for f in _fires:
				if _flat_far(f.at, at) < r + 1.2:
					_kindle_bowl(f)
		"surya":
			if hidden and _flat_far(at, position) < r + radius + 0.8:
				seen(move.get("open", 3.4))
		"indra":
			for q in _spots:
				if q.kind == "pool" and _flat_far(q.at, position) < q.r + radius and _flat_far(q.at, at) < r + q.r + 1.5:
					_lightning_through(q)
					return


static func _flat_far(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


# ------------------------------------------------------------------ pits, pools and cracked ground
const PATCH := """shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform sampler2D noise_tex : repeat_enable;
uniform int look = 0; // 0 pit, 1 pool, 2 cracked ground
uniform float wet = 0.0;
uniform float hot = 0.0;
varying vec2 at;
void vertex() { at = UV; }
float cells(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); float a = 8.0; float b = 8.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 g = vec2(float(x), float(y));
		vec2 h = fract(sin(vec2(dot(i + g, vec2(127.1, 311.7)), dot(i + g, vec2(269.5, 183.3)))) * 43758.5);
		float d = length(g + h - f);
		if (d < a) { b = a; a = d; } else if (d < b) { b = d; }
	}
	return b - a;
}
void fragment() {
	float n = texture(noise_tex, at * 0.35 + 0.3).r;
	float d = length(at) + (n - 0.5) * 0.35;
	if (look == 0) {
		vec3 soil = mix(vec3(0.012, 0.009, 0.007), vec3(0.17, 0.11, 0.065) * (0.6 + n * 0.8), smoothstep(0.45, 0.95, d));
		vec3 mud = vec3(0.13, 0.085, 0.05) * (0.7 + 0.6 * n);
		ALBEDO = mix(soil, mud, wet);
		ROUGHNESS = mix(1.0, 0.12, wet);
		SPECULAR = mix(0.1, 0.7, wet);
		ALPHA = 1.0 - smoothstep(0.82, 1.02, d);
	} else if (look == 1) {
		ALBEDO = vec3(0.035, 0.06, 0.07);
		ROUGHNESS = 0.05;
		SPECULAR = 0.9;
		ALPHA = (1.0 - smoothstep(0.78, 0.92, d)) * 0.86;
	} else {
		float c = cells(at * 2.6 + 7.0);
		float line = 1.0 - smoothstep(0.02, 0.10, c);
		ALBEDO = vec3(0.02, 0.015, 0.012);
		EMISSION = vec3(1.0, 0.32, 0.06) * hot * line;
		ALPHA = line * (1.0 - smoothstep(0.7, 1.0, d));
	}
}
"""
static var _patch_shader: Shader


## Something that lies on the ground and follows it.
func _ground_patch(at: Vector3, r: float, look_: int) -> MeshInstance3D:
	if _patch_shader == null:
		_patch_shader = Shader.new()
		_patch_shader.code = PATCH
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const N := 14
	for j in N + 1:
		for i in N + 1:
			var u := Vector2(lerpf(-1, 1, float(i) / N), lerpf(-1, 1, float(j) / N))
			st.set_uv(u)
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(u.x * r, level.height_at(at.x + u.x * r, at.z + u.y * r) - at.y + 0.07, u.y * r))
	for j in N:
		for i in N:
			var k := j * (N + 1) + i
			for v in [k, k + 1, k + N + 1, k + 1, k + N + 2, k + N + 1]:
				st.add_index(v)
	var m := MeshInstance3D.new()
	m.mesh = st.commit()
	var mat := ShaderMaterial.new()
	mat.shader = _patch_shader
	mat.set_shader_parameter("noise_tex", SliceRakshasa.noise())
	mat.set_shader_parameter("look", look_)
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	level.add_child(m)
	m.position = at
	return m


func _open_ground(kind_: String, at: Vector3, r: float) -> Dictionary:
	at.y = level.height_at(at.x, at.z)
	var n := _ground_patch(at, r, ["pit", "pool", "plate"].find(kind_))
	if kind_ == "pit": # the earth he threw up lies round it
		for i in 9:
			var a := TAU * (i + randf() * 0.6) / 9.0
			var s := SliceProps.make("stone")
			s.scale = Vector3.ONE * randf_range(0.22, 0.42)
			n.add_child(s)
			var p := at + Vector3(cos(a), 0, sin(a)) * r * randf_range(0.92, 1.1)
			s.position = Vector3(p.x - at.x, level.height_at(p.x, p.z) - at.y, p.z - at.z)
	var q := {"kind": kind_, "at": at, "r": r, "node": n, "wet": 0.0}
	_spots.append(q)
	var same := _spots.filter(func(x): return x.kind == kind_)
	if same.size() > 6:
		_close_ground(same[0])
	return q


func _close_ground(q: Dictionary) -> void:
	_spots.erase(q)
	if is_instance_valid(q.node):
		q.node.queue_free()


func _tick_spots(dt: float) -> void:
	for q in _spots:
		if q.kind != "pit" or q.wet <= 0.0:
			continue
		q.wet -= dt
		if q.wet <= 0.0:
			q.node.material_override.set_shader_parameter("wet", 0.0)
		elif _flat_far(q.at, position) < q.r * 0.8 + radius * 0.35 and _on_foot():
			_sinks_in(q, "He sinks into the mud! Strike!", "mud")
			return


func _on_foot() -> bool:
	return lift <= 0.05 and not chariot and not hidden and _clock_t - _sank_at > 6.0 \
		and state in ["chase", "windup", "strike", "recover", "paw", "rush", "fetch", "hurl", "shove", "quake"]


## The ground has him: he stands in it to the thigh and can be struck.
func _sinks_in(q: Dictionary, words: String, why: String) -> void:
	_sank_at = _clock_t
	position = Vector3(q.at.x, position.y, q.at.z)
	q.wet = 0.0
	stop_action()
	if _load:
		_put_down()
	SliceBits.of(level).throw("puff", 40, position + Vector3(0, 0.2, 0), {"spread": 75.0, "speed": [1.5, 5.0], "out": [1.0, 3.0], "round": q.r * 0.6, "fall": 6.0, "drag": 1.0, "life": [0.6, 1.2], "size": [0.25, 0.6], "colours": [Color(0.16, 0.1, 0.06), Color(0.24, 0.16, 0.1)]})
	level.ground_impact(position, 1.6)
	level.slow_motion(0.35, 0.4)
	level.hud.toast(words)
	var secs: float = plan.get("mire", 4.5)
	if not guard.is_empty():
		broken = maxf(broken, secs + 2.0)
		_vain = 0
	open_up(secs, why)
	_in_hole = true
	if q.kind == "pit":
		q.node.material_override.set_shader_parameter("wet", 0.0)


func _lightning_through(q: Dictionary) -> void:
	if state in ["exposed", "turn", "stunned", "held", "emerge"]:
		return
	SliceWonder.crackle(level, q.at + Vector3(0, 0.15, 0), q.r * 1.2, 9)
	level.hud.toast("The water carries the lightning into him! Strike!")
	if not guard.is_empty():
		broken = maxf(broken, 6.0)
	stop_action()
	open_up(plan.get("mire", 4.5), "lightning")


# ------------------------------------------------------------------ uproot: the forest is his weapon
func _plant(at: Vector3) -> void:
	var n: Node3D = level.young_palm(5.2, true)
	level.add_child(n)
	n.position = at
	n.rotation.y = randf() * TAU
	_trees.append({"at": at, "node": n, "box": level.world.add_box(Vector2(at.x, at.z), Vector2.ONE * 0.16, 0.0, at.y - 0.5, at.y + 3.4)})


var _tree := {}

func _go_uproot() -> void:
	_tree = _trees[0]
	for q in _trees:
		if _flat_far(q.at, position) < _flat_far(_tree.at, position):
			_tree = q
	_set_state("fetch")


func _on_fetch(dt: float, _to: Vector3, _dist: float) -> void:
	var way: Vector3 = (_tree.at - position) * Vector3(1, 0, 1)
	turn_towards(way, dt, 8.0)
	if way.length() > 1.9 and st_t < 3.5:
		position += _towards(_tree.at) * speed * 1.9 * quick * dt
		play_clip("walk", 0.15, 1.9)
		return
	if way.length() > 3.2: # something kept him from it
		return _over(0.2)
	_go_hurl()


func _take_up(what: String) -> void:
	super(what)
	if move.kind != "uproot" or blow_i > 0 or _tree.is_empty():
		return
	_trees.erase(_tree)
	level.world.boxes.erase(_tree.box)
	_tree.node.queue_free()
	_open_ground("pit", _tree.at, 1.9)
	level.kick(0.3)
	level.ground_impact(_tree.at, 1.2)
	_tree = {}


func _drop(at: Vector3, what: String, r: float, much: float, secs: float, from: Vector3) -> void:
	super(at, what, r, much, secs, from)
	if move.get("leaves", "") != "":
		_things[-1].leaves = move.leaves


func _fly_things(dt: float) -> void:
	var landing := _things.filter(func(q): return q.has("leaves") and q.t + dt >= q.secs)
	super(dt)
	for q in landing:
		_open_ground(q.leaves, q.to, q.r * 1.05)
		_once("pool", "Water stands where it burst. Lead him in, and call the lightning")


## A big one's stamp leaves a print as deep as a pit (plan "prints").
func _ring_out() -> void:
	super()
	if blow_i == 1 and plan.get("prints", false):
		_open_ground("pit", position + forward() * 1.6, 1.5)


# ------------------------------------------------------------------ seize: whose light, whose shadow
func _set_fire_bowl(at: Vector3, burns: bool) -> void:
	var n := SliceProps.make("brazier")
	level.add_child(n)
	n.position = at
	n.scale = Vector3.ONE * 1.3
	var f := {"at": at, "node": n, "flame": null, "left": 0.0}
	_fires.append(f)
	for m in n.find_children("*", "GPUParticles3D", true, false) + n.find_children("*", "OmniLight3D", true, false):
		m.visible = false
	if burns:
		_kindle_bowl(f)


func _kindle_bowl(f: Dictionary) -> void:
	if f.left <= 0.0:
		f.flame = SliceFx.fire(1.0, true)
		f.node.add_child(f.flame)
		f.flame.position.y = 0.75
		SliceBits.of(level).throw("glow", 24, f.at + Vector3(0, 1.0, 0), {"spread": 60.0, "speed": [1.0, 4.0], "fall": -1.0, "life": [0.4, 0.9], "size": [0.05, 0.1], "colours": [Color(3.0, 1.6, 0.4)]})
	f.left = 45.0


func _douse(f: Dictionary) -> void:
	f.left = 0.0
	if is_instance_valid(f.flame):
		f.flame.queue_free()
	f.flame = null
	SliceFx.burst(level, f.at + Vector3(0, 1.0, 0), "smoke", Vector3.UP, 0.8)


## The nearest burning bowl to a place, or {}.
func _fire_by(p: Vector3, far := 11.0) -> Dictionary:
	var best := {}
	for f in _fires:
		if f.left > 0.0 and _flat_far(f.at, p) < far:
			far = _flat_far(f.at, p)
			best = f
	return best


## Where Angada's shadow falls: away from the nearest fire, or else towards her.
func _shadow_way(to: Vector3) -> Vector3:
	if _in_ring(): # light from all sides: no shadow at all
		return to.normalized()
	var f := _fire_by(level.hero.position)
	if f.is_empty():
		return -to.normalized()
	var way: Vector3 = (level.hero.position - f.at) * Vector3(1, 0, 1)
	return way.normalized() if way.length() > 0.2 else to.normalized()


## Does he stand in Agni's ring of light (extras/fires.gd, third step)?
func _in_ring() -> bool:
	var w: Object = level.gifts.ways.get("agni") if level.gifts is SlicePowers else null
	return w != null and not w.ring.is_empty() and _flat_far(w.ring.at, level.hero.position) < 3.8


func _go_seize() -> void:
	wind = move.get("wind", 1.0) / quick
	_glint = true
	_light = 0.0
	_t2 = 0.0
	move_name = "pull"
	_set_state("seize")
	_attack_clip(own_or("Ground_Reach", "Boss_Cast"))
	action_left = 9.0
	_voice("roar", position, -4.0, 0.55)
	level.hud.toast(move.get("says", "She reaches for your shadow! Keep a fire between you and her"))
	_strip = SliceShadowHand.new()
	level.add_child(_strip)


func _on_seize(dt: float, to: Vector3, dist: float) -> void:
	_hold_clip(own_or("Ground_Reach", "Boss_Cast"), 1.3)
	turn_towards(to, dt, 5.0)
	var h: SliceHero = level.hero
	var way := _shadow_way(to) # to runs from her to him, so -to is her side
	var towards := way.angle_to(-to) < deg_to_rad(75.0)
	var long := clampf(st_t / wind, 0.15, 1.0) * (minf(dist, 9.0) if towards else 5.0)
	_strip.reach(level, h.position, way, long, towards, SliceStreak.of_boss(plan))
	if towards and level.gifts.now() == "agni":
		var land: GDScript = load("res://slice/extras/landings.gd")
		level.tip = land.ring_words() + ":  the ring of fire" if level.gifts.grown("agni") >= 3 else land.throw_words() + ":  light a bowl, and stand so that it is between you and her"
	if st_t < wind:
		return
	if st_t > wind + move.get("last", 3.6):
		stop_action()
		anim.speed_scale = 1.0
		return _over(0.6)
	if not towards:
		_light += dt
		if _light > 0.45:
			var f := _fire_by(h.position)
			SliceBits.of(level).throw("glow", 40, position + forward() * 1.4 + Vector3(0, tall() * 0.5, 0), {"spread": 90.0, "speed": [2.0, 7.0], "fall": 4.0, "life": [0.4, 0.9], "size": [0.06, 0.12], "colours": [Color(3.0, 1.5, 0.35), Color(3.0, 2.4, 1.2)]})
			level.hud.toast("The hand closes on the light and burns! Strike!")
			stop_action()
			if not guard.is_empty():
				broken = maxf(broken, 5.0)
			if not f.is_empty(): # it has burnt low: the next time it must be another one
				f.left = minf(f.left, 6.0)
			open_up(move.get("open", 3.2), "light")
		return
	if not _stone_between(h.position) and h.mover.grounded() and h.dodge_t <= 0.0:
		h.mover.shove(-to.normalized() * float(move.get("force", 4.2)) * dt)
	if dist < 2.6 and _t2 <= 0.0:
		_t2 = 1.0
		_hit_hero(move.dmg, position)
		h.mover.shove(to.normalized() * 2.5)
	_t2 -= dt


# ------------------------------------------------------------------ ride: the archer on his chariot
func _go_ride() -> void:
	move_name = "ride"
	if chariot == null:
		chariot = SliceChariot.new(move.get("team", "ravana"))
		level.add_child(chariot)
		_wheel = float(move.get("wheel", 5))
		position = level.world.in_ring(arena.centre + (position - arena.centre).normalized() * arena.ring_r * 0.8 if position.distance_to(arena.centre) > 1.0 else arena.centre + Vector3(0, 0, arena.ring_r * 0.8), 1.0)
		_puff(1.4)
	_across = move.get("every_across", 7.0) / quick
	_shot_in = 1.2
	_volley = 0
	_set_state("ride")


func _on_ride(dt: float, _to: Vector3, _dist: float) -> void:
	if action == "":
		play_clip("idle", 0.2)
	var off := (position - arena.centre) * Vector3(1, 0, 1)
	var a := atan2(off.x, off.z) + 0.42
	var aim: Vector3 = arena.centre + Vector3(sin(a), 0, cos(a)) * arena.ring_r * 0.84 - position
	turn_towards(aim * Vector3(1, 0, 1), dt, 5.0)
	position += forward() * float(move.get("pace", 8.5)) * quick * dt
	var c: Dictionary = level.world.collide(position, 0.9)
	position = Vector3(c.p.x, position.y, c.p.z)
	_shot_in -= dt
	if _shot_in <= 0.0:
		var three := _volley % 3 == 2
		_looses(1.0)
		if three:
			for q in [-0.16, 0.16]:
				_looses(1.0, q)
		_volley += 1
		_shot_in = move.get("each", 1.7) / quick * (1.35 if three else 1.0)
	_across -= dt
	if _across <= 0.0:
		_glint = false
		wind = move.get("wind", 1.15) / quick
		_struck = false
		_set_state("aims")
		_mark("lane", position, facing, {"far": 27.0, "wide": 2.8})
		_voice("roar", position, -4.0, 0.9)


## On the chariot he is an archer: the sword is away.
func _stands_as() -> String:
	if chariot and anim.has_animation("Bow_Ride"):
		if arms.has("R"):
			arms.R.visible = false
		return "Bow_Ride"
	return super()


## One arrow, at where he will be; it can be struck back.
func _looses(much: float, turn := 0.0) -> void:
	var from := position + Vector3(0, 1.0 + tall() * 0.72 if chariot else tall() * 0.72, 0)
	var h: SliceHero = level.hero
	var at: Vector3 = h.position + Vector3(0, 0.95, 0) + h.vel * Vector3(1, 0, 1) * 0.3
	at = from + (at - from).rotated(Vector3.UP, turn)
	if anim.has_animation("Bow_Loose"):
		play_action("Bow_Loose", 1.0, 0.03)
	else:
		play_action("Boss_Throw", 1.8, 0.08)
	level.loose_arrow(from + (at - from).normalized() * 0.9, at, float(move.dmg) * much)
	level.audio.play_at("swing1", position, -2.0, 1.5)


func _on_aims(dt: float, to: Vector3, _dist: float) -> void:
	var due := _warn(dt, to, 6.0)
	marks[0].turn(position, facing)
	if due:
		_dir = forward()
		_clear_marks()
		_set_state("across")
		level.audio.play_at("swing2", position, 0.0, 0.5)


func _on_across(dt: float, _to: Vector3, _dist: float) -> void:
	var left := dt
	while left > 0.0 and state == "across":
		var step_ := minf(left, 1.0 / 60.0)
		left -= step_
		var next: Vector3 = position + _dir * float(move.get("pace", 8.5)) * 1.9 * step_
		var h: SliceHero = level.hero
		var gap: Vector3 = (h.position - position) * Vector3(1, 0, 1)
		if not _struck and gap.length() < 2.0 and absf(h.position.y - position.y) < 1.8:
			_struck = true
			var side := _dir.cross(Vector3.UP)
			_hit_hero(float(move.dmg) * 1.6, position, 15.0, _dir * 0.4 + side * (1.0 if gap.dot(side) >= 0.0 else -1.0))
		var c: Dictionary = level.world.collide(Vector3(next.x, position.y, next.z), 0.9)
		if c.n != Vector3.ZERO and _dir.dot(c.n) < -0.35:
			level.ground_impact(position + _dir * 2.0, 2.0)
			arena.struck(c.box)
			_breaks_box(c.box)
			_thrown_down()
			return
		if (next - arena.centre).length() > arena.ring_r * 0.86 and st_t > 0.5 or st_t > 2.5:
			facing = atan2(_dir.x, _dir.z)
			_across = move.get("every_across", 7.0) / quick
			_shot_in = 1.0
			_set_state("ride")
			return
		position = next


## The chariot is matchwood, or the horse is down: he stands on his own feet, stunned.
func _thrown_down() -> void:
	_owed = maxf(_owed, move.get("open", 3.4))
	hp = max_hp * plan.stages[stage + 1].from
	_clear_marks()
	_turn_stage()


func _turn_stage() -> void:
	if arms.has("R"):
		arms.R.visible = true
	if chariot:
		var at := chariot.global_position
		chariot.queue_free()
		chariot = null
		_owed = maxf(_owed, 3.0)
		var w := SliceProps.make("chariot")
		level.add_child(w)
		w.global_position = Vector3(at.x, level.height_at(at.x, at.z), at.z)
		w.rotation.y = facing
		get_tree().create_timer(14.0, false).timeout.connect(w.queue_free)
		SliceBits.of(level).throw("shard", 70, at + Vector3(0, 1.0, 0), {"spread": 90.0, "speed": [3.0, 9.0], "round": 1.2, "fall": 14.0, "drag": 0.3, "life": [0.9, 1.7], "size": [0.1, 0.4], "spin": 3.0, "floor": at.y + 0.04, "colours": [Color(0.2, 0.11, 0.06), Color(0.14, 0.1, 0.1), Color(0.62, 0.32, 0.12)]})
		level.ground_impact(at, 2.0)
		level.kick(0.7)
		position = level.world.collide(position - forward() * 2.2, radius).p
	_calm = 0.0
	_said = 0
	super()


func _on_turn(dt: float, to: Vector3, dist: float) -> void:
	super(dt, to, dist)
	if state == "chase" and _owed > 0.0:
		var secs := _owed
		_owed = 0.0
		open_up(secs, "fall")


# ------------------------------------------------------------------ gallop: the fastest horse
func _go_gallop() -> void:
	_passes = int(move.get("passes", 3)) - 1
	_go_rush()


func _over(rest := 0.45) -> void:
	if move.get("kind", "") == "gallop" and _passes > 0 and state == "rush":
		_passes -= 1
		_go_rush()
		return
	super(rest)


func _crash(c: Dictionary) -> void:
	_breaks_box(c.box)
	if move.get("kind", "") == "gallop" and has_node("Horse"):
		_shied += 1
		if _shied >= int(move.get("falls", 2)):
			level.ground_impact(position + _dir * 1.2, 1.8)
			arena.struck(c.box)
			_thrown_down()
			return
		_once("gallop", "His horse shies at the stone! Strike now, and make it fall the next time")
	super(c)


## Stone that Angada raised, or a crystal, breaks under him.
func _breaks_box(box) -> void:
	for q in _standing.duplicate():
		if q.box == box:
			_shatter(q)


# ------------------------------------------------------------------ stance: strike the mirror and be struck
func _go_stance() -> void:
	move_name = "stance"
	_glint = true
	wind = float(move.get("last", 2.4))
	_set_state("stance")
	_attack_clip(own_or("Mirror_Still", "Boss_Call"))
	action_left = 9.0
	level.audio.play_at("bell", position, 0.0, 0.8)
	_once("stance", "He stands like a mirror. Do not strike him now")


func _on_stance(dt: float, to: Vector3, _dist: float) -> void:
	_hold_clip(own_or("Mirror_Still", "Boss_Call"), 0.9)
	turn_towards(to, dt, 3.0)
	_flare(0.6 + 0.4 * sin(st_t * 9.0))
	if fmod(st_t, 0.12) < dt:
		SliceBits.of(level).throw("glow", 3, position + Vector3(0, tall() * 0.5, 0), {"spread": 180.0, "speed": [0.3, 1.0], "round": 0.9, "high": tall() * 0.4, "fall": -0.6, "life": [0.4, 0.8], "size": [0.05, 0.1], "colours": [Color(2.6, 1.9, 0.6)]})
	if st_t > wind:
		stop_action()
		_flare(0.0)
		level.hud.toast("The mirror goes dull. Strike now!")
		open_up(move.get("open", 2.6), "spent")


# ------------------------------------------------------------------ spikes: steps out of his own flesh
func _go_spikes() -> void:
	wind = move.wind / quick
	_glint = false
	move_name = "spikes"
	blow_i = 0
	_set_state("spikes")
	_attack_clip("Boss_Stamp")
	_spike.clear()
	var to: Vector3 = (level.hero.position - position) * Vector3(1, 0, 1)
	var way := to.normalized() if to.length() > 0.1 else forward()
	for i in int(move.get("count", 6)):
		var p := position + way * (2.4 + i * 1.7) + way.cross(Vector3.UP) * randf_range(-0.35, 0.35)
		if level.world.in_ring(p, 1.0).distance_to(p) > 0.05:
			break
		p.y = level.height_at(p.x, p.z)
		_spike.append(p)
		_mark("ring", p, 0.0, {"far": 1.25})


func _on_spikes(_dt: float, _to: Vector3, _dist: float) -> void:
	for i in marks.size():
		if is_instance_valid(marks[i]):
			marks[i].fill(clampf(st_t / (wind + i * 0.13), 0, 1))
	if blow_i < _spike.size() and st_t > wind + blow_i * 0.13:
		var p: Vector3 = _spike[blow_i]
		if blow_i < marks.size() and is_instance_valid(marks[blow_i]):
			marks[blow_i].fade()
		_crystal_up(p, blow_i >= _spike.size() - 2)
		var h: SliceHero = level.hero
		if _flat_far(h.position, p) < 1.35 and h.position.y - p.y < 1.2:
			_hit_hero(move.dmg, p, 9.0)
		blow_i += 1
	if blow_i >= _spike.size() and st_t > wind + _spike.size() * 0.13 + 0.5:
		_done_far()


func _crystal_up(p: Vector3, stays: bool) -> void:
	var high := 2.3 if stays else 1.5
	var wood: bool = move.get("of", "") == "wood" # stakes and roots, not crystal
	var n := Node3D.new()
	level.add_child(n)
	n.position = p - Vector3(0, high, 0)
	for i in 5:
		var m := MeshInstance3D.new()
		m.mesh = _crystal(high * (1.0 if i == 0 else randf_range(0.45, 0.8)) * (1.12 if stays else 1.0))
		m.material_override = _wood() if wood else _glass()
		m.scale = Vector3(0.7, 1.1, 0.7) if wood else Vector3(2.1, 1.0, 2.1) if stays and i == 0 else Vector3.ONE * 1.2
		n.add_child(m)
		if i > 0:
			m.position = Vector3(cos(TAU * i / 4.0), 0, sin(TAU * i / 4.0)) * 0.42
			m.rotation = Vector3(sin(TAU * i / 4.0) * 0.4, randf() * TAU, -cos(TAU * i / 4.0) * 0.4)
	create_tween().tween_property(n, "position:y", p.y, 0.14).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	SliceBits.of(level).throw("shard", 14, p + Vector3(0, 0.3, 0), {"spread": 50.0, "speed": [2.0, 6.0], "fall": 14.0, "life": [0.5, 1.0], "size": [0.06, 0.18], "spin": 2.0, "colours": WOOD if wood else [Color(0.7, 0.85, 1.1), Color(0.35, 0.3, 0.26)]})
	level.audio.play_at("swing0", p, 0.0, 1.7)
	if not stays:
		var tw := n.create_tween()
		tw.tween_interval(1.0)
		tw.tween_property(n, "position:y", p.y - high - 0.2, 0.5)
		tw.tween_callback(n.queue_free)
		return
	_standing.append({"node": n, "wood": wood, "box": level.world.add_box(Vector2(p.x, p.z), Vector2.ONE * 0.62, 0.0, p.y - 0.5, p.y + 2.1), "t": 26.0})
	if _standing.size() > 4:
		_shatter(_standing[0])
	_once("spikes", "Climb the wood and dive on him from above" if wood else "Climb the crystal and dive on him from above")


const WOOD := [Color(0.30, 0.20, 0.12), Color(0.42, 0.30, 0.19)]
static var _crystal_mat: StandardMaterial3D
static var _wood_mat: StandardMaterial3D

static func _wood() -> StandardMaterial3D:
	if _wood_mat == null:
		_wood_mat = StandardMaterial3D.new()
		_wood_mat.albedo_color = Color(0.30, 0.20, 0.13)
		_wood_mat.roughness = 0.95
	return _wood_mat


static func _glass() -> StandardMaterial3D:
	if _crystal_mat == null:
		_crystal_mat = StandardMaterial3D.new()
		_crystal_mat.albedo_color = Color(0.55, 0.72, 0.9)
		_crystal_mat.metallic = 0.25
		_crystal_mat.roughness = 0.08
		_crystal_mat.emission_enabled = true
		_crystal_mat.emission = Color(0.25, 0.45, 0.7)
		_crystal_mat.emission_energy_multiplier = 0.35
	return _crystal_mat


func _shatter(q: Dictionary) -> void:
	_standing.erase(q)
	level.world.boxes.erase(q.box)
	if is_instance_valid(q.node):
		SliceBits.of(level).throw("shard", 40, q.node.position + Vector3(0, 1.0, 0), {"spread": 90.0, "speed": [1.5, 5.0], "round": 0.6, "high": 1.6, "fall": 14.0, "life": [0.6, 1.2], "size": [0.08, 0.26], "spin": 2.0, "colours": WOOD if q.wood else [Color(0.7, 0.85, 1.1), Color(0.4, 0.55, 0.8)]})
		q.node.queue_free()


# ------------------------------------------------------------------ unseen: the arrow's line gives him away
func _go_unseen() -> void:
	move_name = "unseen"
	_shots = int(move.get("shots", 4))
	_puff(1.8)
	level.audio.play_at("ward", position, -4.0, 0.55)
	hidden = true
	level.hud.toast(move.get("says", "He is unseen. The line of his arrow shows where he stands"))
	_set_state("unseen")
	_somewhere()


func _somewhere() -> void:
	var h: SliceHero = level.hero
	var best := position
	for i in 12:
		var a := randf() * TAU
		var p: Vector3 = level.world.collide(arena.centre + Vector3(sin(a), 0, cos(a)) * arena.ring_r * randf_range(0.55, 0.85), radius).p
		if _flat_far(p, h.position) > 6.5 and _flat_far(p, position) > 5.0:
			best = p
			break
	position = Vector3(best.x, level.world.height(best.x, best.z), best.z)
	st_t = 0.0
	wind = move.wind / quick
	_glint = false
	_clear_marks()


func _on_unseen(_dt: float, to: Vector3, _dist: float) -> void:
	if st_t < 0.7: # a breath in which nothing shows
		facing = atan2(to.x, to.z)
		return
	if marks.is_empty():
		_mark("lane", position, facing, {"far": 26.0, "wide": 1.3})
		_voice("growl%d" % (randi() % 2), position, 2.0, 1.2)
		var h: SliceHero = level.hero # who knows him points: a line of light from Angada's feet
		for i in 9:
			SliceBits.of(level).throw("glow", 3, h.position - to.normalized() * (0.8 + i * 0.4) + Vector3(0, 0.25, 0), {"spread": 20.0, "speed": [0.1, 0.4], "fall": -0.4, "delay": i * 0.04, "life": [0.7, 1.0], "size": [0.05, 0.09], "colours": [Color(2.6, 2.1, 1.0)]})
	var k := clampf((st_t - 0.7) / wind, 0, 1)
	if k < 0.8:
		facing = lerp_angle(facing, atan2(to.x, to.z), 0.12)
		marks[0].turn(position, facing)
	marks[0].fill(k)
	if k < 1.0:
		return
	_clear_marks()
	var from := position + Vector3(0, tall() * 0.6, 0) + forward() * 0.8
	level.loose_arrow(from, Vector3(from.x, level.hero.position.y + 0.95, from.z) + forward() * maxf(to.length(), 4.0), move.dmg)
	level.audio.play_at("swing1", position, 2.0, 1.2)
	_shots -= 1
	if _shots <= 0:
		_show_himself()
		_over(0.8)
	else:
		_somewhere()


## Of a statue of gold the light keeps the shadow, even when the eye loses it.
func _only_shadow(on: bool) -> void:
	for m in meshes:
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if on else GeometryInstance3D.SHADOW_CASTING_SETTING_ON


func _show_himself() -> void:
	hidden = false
	_only_shadow(false)
	_puff(1.6)


# ------------------------------------------------------------------ hew: his own axe opens the ground
func _go_hew() -> void:
	_go_slam()


func _slam_lands() -> void:
	if move.get("kind", "") != "hew":
		super()
		return
	for q in _spots:
		if q.kind == "plate" and _flat_far(q.at, target_pos) < q.r + 0.9:
			_spots.erase(q)
			q.node.queue_free()
			var hole := _open_ground("pit", q.at, q.r * 0.95)
			SliceBits.of(level).throw("shard", 50, q.at + Vector3(0, 0.2, 0), {"spread": 60.0, "speed": [3.0, 9.0], "round": q.r, "fall": 15.0, "life": [0.7, 1.4], "size": [0.12, 0.45], "spin": 2.0, "colours": [Color(0.4, 0.34, 0.28), Color(0.24, 0.2, 0.17)]})
			level.kick(0.8)
			_sinks_in(hole, "The ground breaks under his own axe! Strike!", "ground")
			return
	var p := _open_ground("plate", target_pos, float(move.radius) * 0.62)
	p.node.material_override.set_shader_parameter("hot", 2.5)
	var mat: ShaderMaterial = p.node.material_override
	create_tween().tween_method(func(v: float) -> void: mat.set_shader_parameter("hot", v), 2.5, 0.25, 2.0)
	_once("hew", "His axe has cracked the ground. Make him strike the same place again")
	_over(0.7)


# ------------------------------------------------------------------ copies that fly apart
func _go_copies() -> void:
	super()
	if not move.has("burst"):
		return
	for c: SliceDemon in _copies:
		c.died.connect(func(_x) -> void:
			if state == "among":
				_bang(c.position))


func _bang(at: Vector3) -> void:
	var r: float = move.burst
	var much: float = move.get("dmg", 12.0)
	var m := SliceMark.new()
	level.add_child(m)
	m.lay(level, "ring", at, 0.0, {"far": r})
	var tw := m.create_tween()
	tw.tween_method(m.fill, 0.0, 1.0, 0.75)
	tw.tween_callback(func() -> void:
		m.fade()
		SliceDread.false_one(level, at, r, SliceStreak.of_boss(plan).lerp(Color(1.5, 1.05, 0.35), 0.6))
		level.audio.play_at("bell", at, 2.0, 1.6)
		if not dead and _flat_far(level.hero.position, at) < r and level.hero.position.y - at.y < 1.5 and level.hero.take_hit(much, at) and tally.has("copies"):
			tally.copies[1] += 1)
	_once("burst", "A false one! It flies apart. Look for the one with a shadow")


# ------------------------------------------------------------------ he can be won without a blow
func _waits(dt: float) -> void:
	var need: float = plan.stages[stage].yields
	if level.hero.attacking():
		_calm = maxf(0.0, _calm - dt * 3.0)
		return
	_calm += dt
	var words := ["He waits for your blow. Do not give it to him", "His hands begin to shake", "He cannot hold this shape much longer"]
	if _said < words.size() and _calm > need * [0.12, 0.45, 0.75][_said]:
		level.hud.toast(words[_said])
		_said += 1
	if _calm >= need:
		_clear_marks()
		_to_his_knees()


func turned_aside(clean: bool, from: Vector3) -> void:
	super(clean, from)
	_calm += 2.0


func take_hit(amount: float, from: Vector3, power := 1.0, effect := "", wear := 5.0) -> void:
	if dead:
		return
	if state == "stance" and st_t > 0.25:
		stop_action()
		_flare(0.0)
		level.audio.play_at("bell", position, 3.0, 1.4)
		SliceBits.of(level).star(position + forward() * 1.0 + Vector3(0, tall() * 0.5, 0), 1.2, Color(2.8, 2.0, 0.7), 0.16)
		_hit_hero(move.dmg, position, 12.0)
		_over(0.5)
		return
	if hidden: # found him
		_show_himself()
		_clear_marks()
		if not guard.is_empty():
			broken = maxf(broken, 5.0)
		super(amount, from, power, effect, wear)
		if state == "unseen":
			level.hud.toast("You have found him! Strike!")
			open_up(move.get("open", 3.2), "found")
		return
	if chariot:
		_wheel -= 2.0 if wear >= 14.0 or effect == "down" else 1.0
		SliceBits.of(level).throw("shard", 14, position + Vector3(0, 0.9, 0), {"spread": 80.0, "speed": [2.0, 6.0], "fall": 14.0, "life": [0.6, 1.0], "size": [0.08, 0.24], "spin": 3.0, "colours": [Color(0.2, 0.11, 0.06), Color(0.62, 0.32, 0.12)]})
		level.audio.play_at("hit0", position, 0.0, 0.6)
		flash(0.6)
		if _wheel <= 0.0:
			_thrown_down()
		elif _wheel <= 2.0:
			_once("wheel", "The wheel is breaking!")
		return
	if plan.stages[stage].has("yields") and state != "stunned": # no blow ends this
		amount = minf(amount * 0.2, hp - 2.0)
		_once("yields", "Your blows only feed his rage. Lower your weapon")
	super(amount, from, power, effect, wear)
