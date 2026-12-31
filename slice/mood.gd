class_name SliceMood
extends Node3D
## The jungle is calm and bright, and sickens where rakshasas are: leaves and
## grass turn ashen, mist creeps in, birds and animals leave. When a camp is
## beaten, life runs back over it from the middle outwards: green grass and
## flowers rise from the burnt ground, the fires die, and animals come home.
## The land itself is painted by the shaders (mood.gdshaderinc); here is where
## the shadow lies, and the light and the air round Angada.
## Figures, danger marks and the signs of the guards are never drained.

const REACH := 1.45 ## how far past the burnt ground a camp's shadow lies
const HEAL_SPEED := 4.2 ## metres a second the green runs
const HUNT_REACH := 11.0 ## the shadow that goes with rakshasas on the hunt

## What dread does to the light, whatever the hour and the weather (SliceWeather
## says what those are): colours and "power" and "sky" are multiplied, the rest is
## added. It turns the land pale, never dark.
const DREAD := {
	"sun": Color(0.90, 0.978, 1.216), "power": 0.69, "sky": 1.056, "fog": Color(0.968, 0.811, 0.767), "fog_thick": 0.0055,
	"mist": 0.006, "mist_col": Color(0.871, 0.822, 0.842), "colour": -0.10, "contrast": 0.06,
}

var lv: SliceLevel
var air := 0.0 ## 0 calm, 1 dread, where Angada stands
var joy := 0.0 ## just after a camp is beaten
var sites: Array[Dictionary] = [] ## {id, at, reach, front, beaten}
var hunt := Vector4(0, 0, 0, -9.0)
var petals: GPUParticles3D
var motes: GPUParticles3D
var mist: GPUParticles3D
var _mist_mat: StandardMaterial3D
var _fires: Array[Node3D] = []
var _smoke: Array = [] ## [FogMaterial, site]
var _sun: DirectionalLight3D
var _hunt_far := 0.0
static var _known := false


## Before anything that is drawn with the mood shaders is built.
static func declare() -> void:
	if _known:
		return
	_known = true
	SliceLife.declare()
	for i in 5:
		RenderingServer.global_shader_parameter_add("blight_%d" % i, RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(0, 0, 0, -9))
	RenderingServer.global_shader_parameter_add("fight_ring", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(0, 0, 0, 0)) # middle and radius of a boss's ground
	RenderingServer.global_shader_parameter_add("weather", RenderingServer.GLOBAL_VAR_TYPE_VEC4, Vector4(0, 0, 1, 0)) # weather/weather.gd


var _much := 1.0 ## this level's own wish (its "sky", "own", "dread"): how far the shadow of rakshasas lies, 1 = as everywhere


func setup(level: SliceLevel) -> void:
	lv = level
	_sun = lv.get_node("Sun")
	_much = float(lv.plan.d.sky.get("own", {}).get("dread", 1.0))
	if SliceOutlaws.here(lv): # men bring no blight; what lies pale here is trampled and smoked
		_much *= 0.55
	for g in lv.plan.camps:
		var c: Dictionary = lv.plan.camps[g]
		if c.burnt > 0:
			sites.append({"id": g, "at": Vector2(c.at[0], c.at[1]), "reach": c.burnt * REACH * _much, "front": -9.0, "beaten": false})
	for m in lv.missions:
		if not m.d.guards.is_empty():
			sites.append({"id": m.id, "at": Vector2(m.d.area[0], m.d.area[1]), "reach": (m.d.area[2] + 5.0) * _much, "front": -9.0, "beaten": false})
	if not lv.plan.boss.is_empty() and lv.plan.boss.burnt > 0:
		sites.append({"id": "boss", "at": Vector2(lv.plan.boss_at.x, lv.plan.boss_at.z), "reach": lv.plan.boss.burnt * REACH, "front": -9.0, "beaten": false})
	for f in get_tree().get_nodes_in_group("camp_fire"):
		_fires.append(f)
	for v in get_tree().get_nodes_in_group("camp_smoke"):
		_smoke.append([v.material, _site_at(v.position), v.material.density])
	_make_air()
	_send()


func _site_at(p: Vector3) -> Dictionary:
	for s in sites:
		if s.at.distance_to(Vector2(p.x, p.z)) < s.reach * 0.7:
			return s
	return {}


# ------------------------------------------------------------------ questions
## The same sum as blight() in the shaders, without the uneven edge.
func sick_at(p: Vector3) -> float:
	var at := Vector2(p.x, p.z)
	var s := _one(at, Vector2(hunt.x, hunt.y), hunt.z, hunt.w)
	for q in sites:
		s = maxf(s, _one(at, q.at, q.reach, q.front))
	return s


func _one(p: Vector2, c: Vector2, reach: float, front: float) -> float:
	if reach <= 0.1:
		return 0.0
	var d := p.distance_to(c)
	return (1.0 - smoothstep(reach * 0.55, reach, d)) * smoothstep(front - 3.0, front, d)


## What an animal feels: rakshasas on the hunt nearby. INF when all is quiet.
func hunters_near(p: Vector3) -> float:
	return INF if hunt.z < 1.0 else maxf(0.0, Vector2(p.x - hunt.x, p.z - hunt.y).length())


func hunt_at() -> Vector3:
	return Vector3(hunt.x, 0, hunt.y)


func _living(id: String) -> bool:
	if lv.mode == "title":
		return true
	if id == "boss":
		return lv.stage != "won"
	return lv._group_left(id) > 0


# ------------------------------------------------------------------ each frame
func tick(dt: float) -> void:
	for s in sites:
		if not (s.alive.call() if s.has("alive") else _living(s.id)): # an extra may hold land sick for a reason of its own
			if not s.beaten and lv.elapsed < 1.0: # beaten in an earlier sitting: long since green
				s.beaten = true
				s.front = s.reach + 4.0
				lv.life_returns(s.id)
			if not s.beaten:
				s.beaten = true
				s.front = -3.0
				joy = 1.0
				_burst(s)
				lv.life_returns(s.id)
			s.front = minf(s.front + dt * HEAL_SPEED, s.reach + 4.0)
		elif s.beaten: # more of them came
			s.beaten = false
			s.front = -9.0
	_tick_hunt(dt)
	_tick_air(dt)
	for f in _fires:
		if f.visible and sick_at(f.position) < 0.3 and not _site_at(f.position).is_empty():
			f.visible = false
	for q in _smoke:
		if not q[1].is_empty():
			q[0].density = q[2] * clampf(1.0 - q[1].front / (q[1].reach * 0.6), 0.0, 1.0)
	_send()


## The land pales round rakshasas on the hunt, and goes with them.
func _tick_hunt(dt: float) -> void:
	var mid := Vector2.ZERO
	var n := 0
	var h := lv.hero.global_position
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and d.visible and not d.unaware() and d.state != "dormant":
			if d.position.distance_to(h) < 26.0:
				mid += Vector2(d.position.x, d.position.z)
				n += 1
	_hunt_far = move_toward(_hunt_far, 1.0 if n > 0 else 0.0, dt * (0.55 if n > 0 else 0.3))
	if n > 0:
		mid /= n
		var now := Vector2(hunt.x, hunt.y)
		now = mid if hunt.z < 0.5 else now.lerp(mid, clampf(dt * 2.5, 0, 1))
		hunt.x = now.x
		hunt.y = now.y
	hunt.z = smoothstep(0.0, 1.0, _hunt_far) * (HUNT_REACH + minf(n, 5) * 0.8) * (1.0 if SliceOutlaws.here(lv) else _much)


func _tick_air(dt: float) -> void:
	var h := lv.hero.global_position
	var want := sick_at(h) * 0.8
	# he feels it before he stands in it
	for s in sites:
		if s.front < 0.0:
			want = maxf(want, 0.8 * (1.0 - smoothstep(s.reach * 0.7, s.reach + 5.0, s.at.distance_to(Vector2(h.x, h.z)))))
	if hunt.z > 1.0 and not SliceOutlaws.here(lv):
		want = maxf(want, 1.0 - smoothstep(9.0, 24.0, hunters_near(h)))
	air = lerpf(air, want, 1.0 - exp(-dt * (0.9 if want > air else 0.6)))
	joy = move_toward(joy, 0.0, dt / 9.0)
	show_air(air, joy)
	round_about(h)


## What floats in the air round this place. The level builder calls it for the middle of its picture.
func round_about(h: Vector3) -> void:
	for p: GPUParticles3D in [petals, motes, mist]:
		p.global_position = Vector3(h.x, h.y, h.z)
	var sky := lv.weather.now
	var well := clampf(1.0 - air * 1.6, 0.0, 1.0)
	petals.amount_ratio = well * sky.petals * (1.0 - float(lv.plan.realm.dry))
	motes.amount_ratio = well * sky.pollen
	mist.amount_ratio = clampf(maxf(air * 1.3 - 0.2, sky.low_mist), 0.0, 1.0) * (0.45 if PolyGame.on else 1.0)
	_mist_mat.albedo_color = Color(0.80, 0.80, 0.86, 0.17).lerp(Color(0.92, 0.94, 0.96, 0.27), sky.low_mist).lerp(Color(0.40, 0.50, 0.74, 0.17), sky.night)
	petals.emitting = petals.amount_ratio > 0.03
	motes.emitting = motes.amount_ratio > 0.03
	mist.emitting = mist.amount_ratio > 0.03
	for e: GPUParticles3D in lv.get_node("Embers").get_children():
		e.amount_ratio = clampf(air * 1.2 - 0.1, 0.0, 1.0)
		e.emitting = e.amount_ratio > 0.03


## Light and haze between calm (0) and dread (1); `glad` lifts it for a while.
func show_air(k: float, glad := 0.0) -> void:
	light(lv.env, _sun, lv.weather.now, k * float(lv.plan.realm.dread), glad)
	if lv.views: # a camera area far away from him looks through less of it
		lv.env.fog_density *= lv.views.air
		lv.env.volumetric_fog_density *= lv.views.air
	lv.env.fog_density /= maxf(SliceLevel.own_dist, 1.0) # and so does a player who likes to stand far back
	lv.env.volumetric_fog_density /= maxf(SliceLevel.own_dist, 1.0)


## The light of this sky, under this much dread.
static func light(e: Environment, sun: DirectionalLight3D, s: Dictionary, k: float, glad: float) -> void:
	var lift := glad * glad * (1.0 - k)
	if PolyGame.on: # dread is told by ash, embers and cold light; the haze must not swallow plain colours, or a boss
		k *= 0.42
	sun.light_color = s.sun * Color.WHITE.lerp(DREAD.sun, k)
	sun.light_energy = s.power * lerpf(1.0, DREAD.power, k) * (1.0 + lift * 0.28)
	e.ambient_light_energy = s.sky * lerpf(1.0, DREAD.sky, k)
	e.ambient_light_color = s.shade
	e.ambient_light_sky_contribution = 1.0 - s.own
	e.background_energy_multiplier = s.back
	e.fog_light_color = s.fog * Color.WHITE.lerp(DREAD.fog, k)
	e.fog_density = s.fog_thick + DREAD.fog_thick * k
	e.volumetric_fog_density = s.mist + DREAD.mist * k
	e.volumetric_fog_albedo = s.mist_col * Color.WHITE.lerp(DREAD.mist_col, k)
	e.adjustment_saturation = s.colour + DREAD.colour * k + lift * 0.1
	e.adjustment_contrast = s.contrast + DREAD.contrast * k


func _send() -> void:
	if sites.size() > 4: # the shaders know four: those nearest to him
		var h := lv.hero.global_position if lv.hero else lv.plan.start
		var p := Vector2(h.x, h.z)
		sites.sort_custom(func(a, b): return a.at.distance_to(p) - a.reach < b.at.distance_to(p) - b.reach)
	for i in 4:
		var v := Vector4(0, 0, 0, -9)
		if i < sites.size():
			var s := sites[i]
			v = Vector4(s.at.x, s.at.y, s.reach, s.front)
		RenderingServer.global_shader_parameter_set("blight_%d" % i, v)
	RenderingServer.global_shader_parameter_set("blight_4", hunt if not SliceOutlaws.here(lv) else Vector4(0, 0, 0, -9.0))


# ------------------------------------------------------------------ the air
func _make_air() -> void:
	# petals and small leaves on the wind
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(15, 2.5, 15)
	pm.emission_shape_offset = Vector3(-3, 5.5, -2)
	pm.direction = Vector3(0.8, -0.5, 0.6)
	pm.spread = 25.0
	pm.initial_velocity_min = 0.5
	pm.initial_velocity_max = 1.1
	pm.gravity = Vector3(0.12, -0.22, 0.09)
	pm.angle_min = -180.0
	pm.angle_max = 180.0
	pm.angular_velocity_min = -140.0
	pm.angular_velocity_max = 140.0
	pm.scale_min = 0.6
	pm.scale_max = 1.25
	pm.turbulence_enabled = true
	pm.turbulence_noise_strength = 1.2
	pm.turbulence_noise_scale = 3.5
	pm.turbulence_influence_min = 0.03
	pm.turbulence_influence_max = 0.09
	pm.color_ramp = SliceFx.ramp([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)], [0.0, 0.08, 0.85, 1.0])
	var kinds := GradientTexture1D.new()
	kinds.gradient = Gradient.new()
	kinds.gradient.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	kinds.gradient.offsets = PackedFloat32Array([0.0, 0.34, 0.6, 0.8])
	kinds.gradient.colors = PackedColorArray([Color(0.86, 0.30, 0.42), Color(0.84, 0.70, 0.46), Color(0.90, 0.50, 0.06), Color(0.32, 0.48, 0.10)])
	pm.color_initial_ramp = kinds
	petals = SliceFx.particles(110, 9.0, 0.13, _flutter_mat(), pm)
	petals.visibility_aabb = AABB(Vector3(-22, -8, -22), Vector3(44, 20, 44))
	petals.preprocess = 6.0
	add_child(petals)
	# pollen, only bright where the sun would catch it
	var dm := ParticleProcessMaterial.new()
	dm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	dm.emission_box_extents = Vector3(12, 2.5, 12)
	dm.emission_shape_offset = Vector3(0, 2.0, 0)
	dm.gravity = Vector3(0.02, 0.01, 0.02)
	dm.initial_velocity_max = 0.15
	dm.turbulence_enabled = true
	dm.turbulence_noise_strength = 0.6
	dm.scale_min = 0.5
	dm.scale_max = 1.2
	dm.color_ramp = SliceFx.ramp([Color(1, 0.95, 0.7, 0), Color(1, 0.95, 0.7, 0.8), Color(1, 0.95, 0.7, 0)], [0.0, 0.5, 1.0])
	motes = SliceFx.particles(60, 7.0, 0.045, SliceFx.billboard_mat(SliceFx.soft_dot("s", 0.3), true, Color(1.5, 1.4, 0.9)), dm)
	motes.visibility_aabb = AABB(Vector3(-16, -3, -16), Vector3(32, 12, 32))
	motes.preprocess = 5.0
	add_child(motes)
	# low mist, thin enough to see every foot in it
	var mm := ParticleProcessMaterial.new()
	mm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	mm.emission_box_extents = Vector3(15, 0.15, 15)
	mm.emission_shape_offset = Vector3(-2, 0.35, -1)
	mm.direction = Vector3(0.8, 0, 0.6)
	mm.spread = 20.0
	mm.flatness = 1.0
	mm.initial_velocity_min = 0.35
	mm.initial_velocity_max = 0.8
	mm.gravity = Vector3.ZERO
	mm.angle_min = -180.0
	mm.angle_max = 180.0
	mm.angular_velocity_min = -4.0
	mm.angular_velocity_max = 4.0
	mm.scale_min = 0.8
	mm.scale_max = 1.5
	mm.color_ramp = SliceFx.ramp([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)], [0.0, 0.3, 0.65, 1.0])
	var mat := SliceFx.billboard_mat(SliceFx.smoke_tex(), false, Color(0.80, 0.80, 0.86, 0.17))
	mat.proximity_fade_enabled = true
	mat.proximity_fade_distance = 0.9
	_mist_mat = mat
	mist = SliceFx.particles([10, 18, 26][SliceLevel.quality], 11.0, 7.5, mat, mm)
	mist.visibility_aabb = AABB(Vector3(-25, -4, -25), Vector3(50, 10, 50))
	add_child(mist)


func _flutter_mat() -> Material:
	var m := SliceFx.billboard_mat(SliceFx.leaf_tex(), false)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.4
	return m


## A breath of petals thrown up where the last of them fell.
func _burst(s: Dictionary) -> void:
	var p := breath()
	add_child(p)
	p.global_position = Vector3(s.at.x, lv.height_at(s.at.x, s.at.y), s.at.y)
	p.emitting = true
	get_tree().create_timer(12.0).timeout.connect(p.queue_free)


func breath() -> GPUParticles3D:
	var pm: ParticleProcessMaterial = petals.process_material.duplicate()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	pm.emission_ring_axis = Vector3.UP
	pm.emission_ring_radius = 9.0
	pm.emission_ring_inner_radius = 1.0
	pm.emission_ring_height = 0.6
	pm.emission_shape_offset = Vector3(0, 0.4, 0)
	pm.direction = Vector3.UP
	pm.spread = 35.0
	pm.initial_velocity_min = 2.5
	pm.initial_velocity_max = 6.0
	pm.gravity = Vector3(0.3, -1.1, 0.2)
	pm.damping_min = 0.8
	pm.damping_max = 1.4
	var p := SliceFx.particles(170, 6.5, 0.15, petals.draw_pass_1.material, pm)
	p.one_shot = true
	p.explosiveness = 0.55
	p.visibility_aabb = AABB(Vector3(-20, -3, -20), Vector3(40, 16, 40))
	return p
