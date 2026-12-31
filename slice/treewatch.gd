class_name SliceTreeWatch
extends RefCounted
## A camp and somebody in the trees above it: who looks up, what they hear, who strolls off alone.
## - A guard on his round does not look up. Sitting still among the leaves nobody sees Angada.
## - The lookout does: he carries a torch, and a pale beam shows which treetops he is watching.
##   Moving through his beam is noticed soon, sitting still in it slowly.
## - Landing in a tree rustles. Twice close to the same guard, and he comes to look, and then he looks up.
## - Now and then one strolls off alone and stands under a tree.
## - Hunting, they look up; archers shoot him off his perch, the others throw stones (demon.gd, "throw").
## In a level file: a guard may have "lookout": true or false, "strolls": false. Without a word, a camp
## of four or more has one lookout from the second chapter on, unless the level says "mix": false.

const FAR := 16.0 ## how far a lookout sees into the trees
const ARC := 34.0 ## how wide his beam is
const RUSTLE := [11.0, 0.42]
const STILL := 1.0 ## seconds without moving
const AWAY := 9.0 ## how long one who strolled off stays there

var lv: SliceLevel
var _t := 0.0
var _sat := false ## he was in a tree a moment ago
var _was := Vector3.ZERO
var _hush := 0.0
var _known := {} ## group -> seconds until somebody strolls off
var beams := {} ## lookout -> his beam


func setup(level: SliceLevel) -> void:
	lv = level


func tick(dt: float) -> void:
	var h := lv.hero
	var up: bool = h.in_crown() and not h.dead
	h.still_t = h.still_t + dt if up and h.position.distance_to(_was) < 0.6 * dt and not h.attacking() else 0.0
	_hush = 2.0 if not h.takedown.is_empty() else _hush - dt
	if _hush > 0.0:
		pass # he carries one up there without a sound
	elif up and not _sat or up and h.position.distance_to(_was) > 2.0:
		lv.rustle(h.position + Vector3(0, 0.4, 0), 0.6)
		lv.noise(h.position, RUSTLE)
	_sat = up
	_was = h.position
	for d in beams.keys():
		if not is_instance_valid(d) or d.dead:
			beams[d].queue_free()
			beams.erase(d)
		else:
			_sweep(d, dt)
	_t -= dt
	if _t <= 0.0:
		_t = 0.5
		_camps()


func _camps() -> void:
	var camps := {}
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and d.visible and d.group != "boss" and not d.look.has("friend") and d.state in ["guard", "return"]:
			camps.get_or_add(d.group, []).append(d)
	for g in camps:
		var men: Array = camps[g]
		if not _known.has(g):
			_known[g] = randf_range(8.0, 16.0)
			if men.size() >= 4 and SliceRanks.tier(lv) >= 0.1 and lv.plan.d.get("mix", true) and not lv.playground and not men.any(func(d): return d.lookout):
				for d in men:
					if d.kind in ["grunt", "scout"] and d.beat.is_empty() and d.may_look:
						lookout(d)
						break
		_known[g] -= 0.5
		if _known[g] <= 0.0:
			_known[g] = randf_range(16.0, 28.0)
			if men.size() >= 3 and not lv.playground and men[0].position.distance_to(lv.hero.position) < 45.0:
				_stroll(men)


# ------------------------------------------------------------------ the lookout
func lookout(d: SliceDemon) -> void:
	d.lookout = true
	if d.skel == null or d.arms.has("torch"):
		return
	var o := torch()
	SliceRakshasa.hold(d.skel, o, "L", 1.0, false)
	d.arms["torch"] = o


## The torch in his hand, burning. Also made once behind the loading page (warm.gd): made for the
## first time in play it held the picture up for more than two seconds.
static func torch() -> MeshInstance3D:
	var o := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.045
	c.bottom_radius = 0.025
	c.height = 0.75
	c.radial_segments = 6
	o.mesh = c
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.2, 0.12, 0.07)
	m.roughness = 0.95
	o.material_override = m
	var f := SliceFx.fire(0.3, false)
	f.position.y = 0.42
	o.add_child(f)
	return o


## His beam: made when Angada first comes near, seen only while he is calm.
func _sweep(d: SliceDemon, dt: float) -> void:
	var beam: MeshInstance3D = beams[d]
	var on: bool = d.unaware() and d.state != "search" and d.visible and d.position.distance_to(lv.hero.position) < 38.0
	var mat: ShaderMaterial = beam.material_override
	var k := move_toward(float(mat.get_shader_parameter("show")), 1.0 if on else 0.0, dt * 2.0)
	mat.set_shader_parameter("show", k)
	mat.set_shader_parameter("tint", Color(1.0, 0.86, 0.55).lerp(Color(1.0, 0.25, 0.08), smoothstep(0.1, 0.8, d.aware)))
	beam.visible = k > 0.01
	beam.global_transform = Transform3D(Basis(Vector3.UP, d.facing) * Basis(Vector3.RIGHT, -deg_to_rad(28.0)), d.eye())
	var cam := lv.get_viewport().get_camera_3d()
	if cam: # with the eye in the beam it would lie over the whole picture
		var c: Vector3 = beam.global_transform.affine_inverse() * cam.global_position
		var wide := maxf(c.z, 0.0) * tan(deg_to_rad(ARC * 0.5)) + 0.12
		mat.set_shader_parameter("clear", smoothstep(1.2, 2.4, Vector2(c.x, c.y / 0.75).length() / wide))


const BEAM := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
uniform vec4 tint : source_color = vec4(1.0);
uniform float show = 0.0;
uniform float clear = 1.0;
varying float along;
void vertex() { along = UV.y; }
void fragment() {
	float side = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), 3.5);
	ALBEDO = tint.rgb * side * pow(1.0 - along, 1.8) * smoothstep(0.0, 0.08, along) * smoothstep(5.0, 13.0, -VERTEX.z) * 0.2 * show * clear;
}
"""
static var _shader: Shader


static func beam() -> MeshInstance3D:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = BEAM
	var o := MeshInstance3D.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var wide := tan(deg_to_rad(ARC * 0.5)) * FAR
	for i in 28:
		for q in [[i, 0.0], [i, 1.0], [i + 1, 1.0], [i, 0.0], [i + 1, 1.0], [i + 1, 0.0]]:
			var a: float = q[0] * TAU / 28.0
			var r: float = lerpf(0.12, wide, q[1])
			st.set_uv(Vector2(0.0, q[1]))
			st.set_normal(Vector3(cos(a), sin(a), -0.4).normalized())
			st.add_vertex(Vector3(cos(a) * r, sin(a) * r * 0.75, q[1] * FAR))
	o.mesh = st.commit()
	var mat := ShaderMaterial.new()
	mat.shader = _shader
	mat.set_shader_parameter("show", 0.0)
	o.material_override = mat
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return o


## Every frame of a lookout on guard: he turns slowly from one treetop to the next.
func watch_trees(d: SliceDemon, dt: float) -> void:
	if not beams.has(d):
		beams[d] = beam()
		lv.add_child(beams[d])
	d.play_clip("idle", 0.3)
	if d.aware > 0.1 and d.noticing:
		d.turn_towards(d.known - d.position, dt, 2.5)
		return
	if d.st_t > 4.5:
		d.st_t = 0.0
		var near := lv.world.near_perches(d.position, FAR * 0.9)
		var to := Vector3.ZERO
		if not near.is_empty() and randf() < 0.8:
			to = (near.pick_random() as SliceWorld.Perch).top - d.position
		d._goal_yaw = atan2(to.x, to.z) if to.length() > 1.0 else d.facing + randf_range(1.0, 2.4)
	d.facing = lerp_angle(d.facing, d._goal_yaw, clampf(dt * 1.1, 0.0, 1.0))


# ------------------------------------------------------------------ who sees him up there
## How fast this one recognises somebody in a tree: 0 when he does not see him.
static func notices(d: SliceDemon, dist: float, above: float, hunting: bool) -> float:
	if above < 1.0:
		return 0.0
	var h: SliceHero = d.level.hero
	var still := h.still_t > STILL
	var far := 0.0
	var arc := 220.0
	var slow := 1.0
	if hunting: # who still has his eye on him does not lose him because he stops
		far = 11.0 if not still or d.lost < 0.6 else 4.0
	elif d.state == "search":
		far = 7.0 if not still else 3.0
	elif d.lookout:
		far = FAR
		arc = ARC if d.state == "guard" else 120.0
		slow = 0.28 if still else 0.9
	elif d.state == "suspect" and d.known.y - d.position.y > 2.0: # it came from above
		far = 8.0 if not still else 0.0
		slow = 0.8
	far *= d.level.weather.seen * (1.25 if hunting else 1.0)
	if dist > far:
		return 0.0
	var to := h.position - d.position
	if dist > 1.2 and absf(angle_difference(d.facing, atan2(to.x, to.z))) > deg_to_rad(arc * 0.5):
		return 0.0
	if not d.level.world.sees(d.eye(), h.position + Vector3(0, 1.0, 0)):
		return 0.0
	return slow * (1.6 if d.wary > 0.0 else 1.0) / SliceSenses.time_to_know(dist, maxf(far, 3.0))


# ------------------------------------------------------------------ one goes off alone
func _stroll(men: Array) -> void:
	if men.any(func(d): return not d.stroll.is_empty()):
		return
	var who: SliceDemon = null
	var to := Vector3.ZERO
	var best := 0.0
	for d: SliceDemon in men:
		if d.state != "guard" or not d.beat.is_empty() or d.lookout or not d.strolls or d.aware > 0.05:
			continue
		for p: SliceWorld.Perch in lv.world.near_perches(d.home, 13.0):
			var high := p.top.y - p.foot.y
			if not p.gives() or high < 2.5 or high > 11.0:
				continue
			var at := p.foot + (d.home - p.foot).normalized() * 1.3
			var far := at.distance_to(d.home)
			if far < 4.5 or far > 13.0 or absf(at.y - d.home.y) > 1.5:
				continue
			var alone := 99.0
			for o: SliceDemon in men:
				if o != d:
					alone = minf(alone, o.home.distance_to(at))
			var worth := minf(alone, 10.0) - far * 0.2 + randf() * 2.0
			if alone > 5.0 and worth > best:
				best = worth
				who = d
				to = at
	if who:
		who.stroll = {"at": to, "t": 0.0, "there": false}


## He walks there, stands with his back to the others, and goes home.
static func strolling(d: SliceDemon, dt: float) -> void:
	var s: Dictionary = d.stroll
	s.t += dt
	var to: Vector3 = (s.at - d.position) * Vector3(1, 0, 1)
	if not s.there:
		if to.length() < 0.6 or s.t > 16.0 or s.t > 2.0 and d._stuck(dt):
			s.there = true
			s.t = 0.0
			d._goal_yaw = atan2(s.at.x - d.home.x, s.at.z - d.home.z)
			return
		var by := d._towards(s.at)
		d.turn_towards(by, dt, 4.0)
		d.position += by * 1.35 * dt
		d.play_clip("walk", 0.3, 0.95)
		return
	d.play_clip("idle", 0.3)
	d.facing = lerp_angle(d.facing, d._goal_yaw + sin(s.t * 0.7) * 0.5, clampf(dt * 2.0, 0.0, 1.0))
	if s.t > AWAY:
		d.stroll = {}
		d._set_state("return")
