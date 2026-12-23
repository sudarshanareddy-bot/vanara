class_name SliceDemon
extends SliceActor
## Rakshasas of the slice: "grunt" (claws), "spy" (Shuka's hooded casters,
## blink away, throw violet bolts) and "brute" (Vikata, the Smoke Captain:
## cleave, telegraphed ground slam, summons, enraged second phase).

var kind := "grunt"
var state := "dormant" ## dormant, emerge, guard, return, leap, chase, windup, strike, recover, exposed,
## launched (in the air), down, rising, pinned (by a spear), stunned (ready to be finished), dead
var st_t := 0.0
var speed := 4.0
var dmg := 9.0
var reach := 1.8
var cd := 0.0
var move_name := "claw"
var target_pos := Vector3.ZERO
var telegraph: MeshInstance3D
var eyes_mat: StandardMaterial3D
var eye_light: OmniLight3D
var enraged := false
var summons_done := 0
var title := ""
var hits_taken := 0
var group := ""
var _growl_t := 0.0
var _goal_yaw := 0.0
var _dissolve := 0.0
var aura: Node3D
var sink := 0.0
var home := Vector3.ZERO
var fall := 0.0 ## falling speed after a step off a ledge
var stuck_t := 0.0 ## how long rock or trees have kept him from the hero
var leap_cd := 0.0
var _leap: Array = []
var beat: Array = [] ## two places a guard walks between
var stars: Node3D ## round his head while he is dazed
var glanced := false ## the last blow only caught him on its way to another
var seized := false ## held by Angada: he moves the body now
var poise := 0.0 ## Vikata's balance: heavy blows wear it down
var fly := Vector3.ZERO ## speed while a blow carries him through the air
var spin_hit := 0.0
var spear: Node3D ## stuck in him
var _slide := Vector3.ZERO ## pushed back by a blow, over a few frames
var mercy := 0.0 ## a moment without a second launch
var _beat_i := 0
var _was_stunned := false
const SEE := 9.5 ## how near a guard lets the hero come
const SEE_ABOVE := 4.0 ## they seldom look up
const LEASH := 34.0


func setup(lv: Node3D, k: String) -> void:
	level = lv
	kind = k
	match kind:
		"grunt":
			load_model("res://slice/assets/chars/night_demon.glb", 1.08)
			anim_names = {"idle": "Zombie_Idle", "walk": "Walk", "run": "Jog_Fwd"}
			set_skin(_flesh_mat(Color(0.55, 0.42, 0.38), SliceFx.EMBER, 3.0, 0.1, _orig_tex()))
			max_hp = 58.0
			speed = 4.1 + randf() * 0.5
			dmg = 9.0
			reach = 1.8
			radius = 0.5
			_horns(0.9)
			_eyes(SliceFx.EMBER)
			if mod:
				mod.hunch = 0.42
				mod.left_arm = randf() < 0.5
		"spy":
			load_model(AnimLib.BASE, 0.95)
			anim_names = {"idle": "Spell_Simple_Idle", "walk": "Walk", "run": "Jog_Fwd"}
			set_skin(_flesh_mat(Color(0.05, 0.03, 0.06), Color(0.55, 0.2, 0.85), 1.6))
			max_hp = 30.0
			speed = 4.6
			dmg = 8.0
			reach = 11.0
			radius = 0.45
			move_name = "cast"
			_eyes(Color(0.75, 0.35, 1.0))
			_hood()
			aura = _smoke_aura(Color(0.25, 0.08, 0.35, 0.6), 0.6)
			if mod:
				mod.hunch = 0.2
		"brute":
			load_model(AnimLib.BASE, 2.1)
			anim_names = {"idle": "Idle", "walk": "Walk", "run": "Walk"}
			var iron := _flesh_mat(Color(0.12, 0.1, 0.09), SliceFx.EMBER, 3.5, 0.6)
			set_skin(iron)
			_eyes(SliceFx.EMBER)
			max_hp = 700.0
			speed = 3.2
			dmg = 22.0
			reach = 3.5
			radius = 1.1
			move_name = "sweep_r"
			title = "VIKATA, THE SMOKE CAPTAIN"
			_horns(1.6)
			aura = _smoke_aura(Color(0.04, 0.035, 0.03, 0.7), 1.6)
			if eye_light:
				eye_light.queue_free()
			eye_light = OmniLight3D.new()
			eye_light.light_color = SliceFx.EMBER
			eye_light.light_energy = 3.0
			eye_light.omni_range = 8.0
			eye_light.position = Vector3(0, 3.6, 0.6)
			add_child(eye_light)
			if mod:
				mod.hunch = 0.15
	hp = max_hp
	cd = randf_range(0.3, 1.0)


func _orig_tex() -> Texture2D:
	for m in meshes:
		var mat := m.get_active_material(0)
		if mat is BaseMaterial3D and mat.albedo_texture:
			return mat.albedo_texture
	return null


static func _flesh_mat(base: Color, glow: Color, energy: float, metal := 0.1, tex: Texture2D = null) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
uniform vec4 base : source_color;
uniform vec4 glow : source_color;
uniform float energy = 2.0;
uniform float metal = 0.1;
uniform float burn = 0.0;
uniform sampler2D cracks : repeat_enable;
uniform sampler2D skin : source_color, filter_linear_mipmap;
uniform float use_skin = 0.0;
varying vec3 lp;
void vertex() { lp = VERTEX; }
void fragment() {
	vec3 p = lp * 3.0;
	float n = texture(cracks, p.xy * 0.9 + p.z * 0.4).r * 0.6 + texture(cracks, p.zy * 0.7 + 0.3).r * 0.4;
	float c = smoothstep(0.47, 0.5, n) * smoothstep(0.53, 0.5, n);
	float pulse = 0.75 + 0.25 * sin(TIME * 2.3 + lp.y * 30.0);
	vec3 sk = mix(vec3(1.0), texture(skin, UV).rgb, use_skin);
	ALBEDO = base.rgb * sk * (0.7 + 0.6 * n);
	ROUGHNESS = 0.55 - metal * 0.25;
	METALLIC = metal;
	EMISSION = glow.rgb * c * energy * pulse;
	if (burn > 0.0) { // he chars and is eaten away, with a thin glowing edge
		float left = n - mix(0.22, 0.78, burn);
		if (left < 0.0) discard;
		ALBEDO *= mix(1.0, 0.12, smoothstep(0.0, 0.25, burn));
		EMISSION = EMISSION * (1.0 - burn) + vec3(1.0, 0.3, 0.05) * smoothstep(0.035, 0.0, left) * 5.0;
	}
	RIM = 0.3;
	RIM_TINT = 0.2;
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	m.set_shader_parameter("base", base)
	m.set_shader_parameter("glow", glow)
	m.set_shader_parameter("energy", energy)
	m.set_shader_parameter("metal", metal)
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_CELLULAR
	n.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	n.frequency = 0.03
	var t := NoiseTexture2D.new()
	t.noise = n
	t.seamless = true
	t.width = 256
	t.height = 256
	m.set_shader_parameter("cracks", t)
	if tex:
		m.set_shader_parameter("skin", tex)
		m.set_shader_parameter("use_skin", 1.0)
	return m


func _head_holder() -> Node3D:
	if skel == null:
		return null
	var att := BoneAttachment3D.new()
	att.bone_name = "DEF-head"
	skel.add_child(att)
	var h := Node3D.new()
	var s := 1.0 / maxf(skel.global_transform.basis.get_scale().x, 0.0001) if skel.is_inside_tree() else 100.0
	h.scale = Vector3.ONE * s
	att.add_child(h)
	return h


func _horns(size: float) -> void:
	var h := _head_holder()
	if h == null:
		return
	var bone := StandardMaterial3D.new()
	bone.albedo_color = Color(0.22, 0.18, 0.13)
	bone.roughness = 0.6
	for side in [-1.0, 1.0]:
		var root := Node3D.new()
		root.position = Vector3(0.07 * side, 0.13, 0.02)
		h.add_child(root)
		var prev := root
		for i in 4:
			var seg := MeshInstance3D.new()
			var c := CylinderMesh.new()
			c.bottom_radius = (0.035 - i * 0.008) * size
			c.top_radius = (0.027 - i * 0.008) * size if i < 3 else 0.0
			c.height = 0.07 * size
			seg.mesh = c
			seg.material_override = bone
			seg.position = Vector3(0, 0.06 * size, 0) if i > 0 else Vector3.ZERO
			seg.rotation = Vector3(-0.35, 0, -0.45 * side)
			prev.add_child(seg)
			prev = seg


func _eyes(col: Color) -> void:
	var h := _head_holder()
	if h == null:
		return
	eyes_mat = StandardMaterial3D.new()
	eyes_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	eyes_mat.albedo_color = col * 3.0
	eyes_mat.emission_enabled = true
	eyes_mat.emission = col
	eyes_mat.emission_energy_multiplier = 4.0
	for side in [-1.0, 1.0]:
		var e := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.014
		s.height = 0.022
		e.mesh = s
		e.material_override = eyes_mat
		e.position = Vector3(0.032 * side, 0.075, 0.09)
		h.add_child(e)
	eye_light = OmniLight3D.new()
	eye_light.light_color = col
	eye_light.light_energy = 1.0
	eye_light.omni_range = 3.0
	eye_light.position = Vector3(0, 0.08, 0.25)
	h.add_child(eye_light)


func _hood() -> void:
	var h := _head_holder()
	if h == null:
		return
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.05, 0.02, 0.07)
	cloth.roughness = 1.0
	var hood := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = 0.02
	c.bottom_radius = 0.16
	c.height = 0.36
	hood.mesh = c
	hood.material_override = cloth
	hood.position = Vector3(0, 0.12, -0.03)
	hood.rotation.x = -0.25
	h.add_child(hood)


func _smoke_aura(col: Color, size: float) -> Node3D:
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	pm.emission_ring_axis = Vector3.UP
	pm.emission_ring_radius = 0.5 * size
	pm.emission_ring_inner_radius = 0.1
	pm.emission_ring_height = 0.1
	pm.direction = Vector3.UP
	pm.spread = 30
	pm.initial_velocity_min = 0.2
	pm.initial_velocity_max = 0.8
	pm.gravity = Vector3(0, 0.4, 0)
	pm.angle_min = -180
	pm.angle_max = 180
	pm.scale_curve = SliceFx.curve_tex([Vector2(0, 0.5), Vector2(1, 1.2)])
	pm.color_ramp = SliceFx.ramp([Color(col, 0), col, Color(col, 0)], [0, 0.3, 1])
	var p := SliceFx.particles(int(18 * size), 2.0, 1.0 * size, SliceFx.billboard_mat(SliceFx.smoke_tex(), false), pm)
	add_child(p)
	return p


func wake() -> void:
	if state != "dormant":
		return
	state = "emerge"
	st_t = 0.0
	visible = true
	SliceFx.burst(level, global_position + Vector3(0, 0.3, 0), "ash", Vector3.UP, 1.0 if kind != "brute" else 2.2)
	if kind == "spy":
		SliceFx.burst(level, global_position + Vector3(0, 1, 0), "violet", Vector3.UP, 1.0)
	level.audio.play_at("roar" if kind == "brute" else ("growl%d" % (randi() % 2)), global_position, 0.0 if kind == "brute" else -4.0, 1.0 if kind != "spy" else 1.5)


## Waits in camp until it sees, hears or feels him.
func stand_guard() -> void:
	state = "guard"
	visible = true
	facing = randf() * TAU
	st_t = randf() * 5.0
	play_clip("idle", 0.0)
	anim.advance(randf() * 2.0)


func rouse(call_others := true) -> void:
	if not state in ["guard", "return"] or _shut_out():
		return
	_set_state("chase")
	cd = randf_range(0.5, 1.2)
	level.audio.play_at("growl%d" % (randi() % 2), global_position, -2.0, 1.0 if kind != "spy" else 1.5)
	if call_others:
		for d in level.demons:
			if is_instance_valid(d) and d != self and d.group == group and not d.dead and d.position.distance_to(position) < 16.0:
				get_tree().create_timer(randf_range(0.15, 0.6)).timeout.connect(func():
					if is_instance_valid(d):
						d.rouse(false))


## The smoke ring is Vikata's own fight. The camps keep out of it.
func _shut_out() -> bool:
	return group != "boss" and level.world.ring_r > 0.0


## Pushed by a blow or by the crowd, but never through rock or off a cliff.
func nudge(v: Vector3) -> void:
	if state == "leap":
		return
	var to: Vector3 = level.world.walk(position, position + v, radius, group == "boss").p
	position = Vector3(to.x, position.y, to.z)


## Rakshasas spring up and down cliffs after him.
func _start_leap(to: Vector3) -> void:
	_leap = [position, to, 0.55 + position.distance_to(to) * 0.035]
	leap_cd = randf_range(3.0, 4.5)
	stuck_t = 0.0
	_set_state("leap")
	play_action("NinjaJump_Start", 1.4, 0.08)
	SliceFx.burst(level, position + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.7)


func tick(dt: float) -> void:
	st_t += dt
	cd -= dt
	mercy -= dt
	leap_cd -= dt
	if state == "dormant":
		return
	if state == "dead":
		if _dissolve < 0.9 and _dissolve + dt >= 0.9:
			level.turn_to_ash(self)
		_dissolve += dt
		sink = maxf(0.0, _dissolve - 1.7)
		if fly != Vector3.ZERO:
			_fly(dt)
		for m in meshes:
			var mat := m.get_surface_override_material(0)
			if mat is ShaderMaterial:
				mat.set_shader_parameter("burn", clampf((_dissolve - 0.9) * 1.1, 0, 1))
		if _dissolve > 2.9:
			queue_free()
		tick_common(dt)
		model.position.y = -sink * sink * 2.0
		return
	refresh_space()
	if seized:
		tick_common(dt)
		return
	var hero: SliceHero = level.hero
	var to_hero := hero.global_position - global_position
	var above := to_hero.y
	to_hero.y = 0
	var dist := to_hero.length()
	var before := position
	match state:
		"launched":
			_fly(dt)
			if fly == Vector3.ZERO:
				_set_state("down")
				level.ground_impact(position, 0.6)
				hp -= 5.0
				if hp <= 0.0:
					die(Vector3.UP)
					return
			tick_common(dt)
			return
		"down":
			if action != "Hit_Knockback" and st_t < 0.1:
				play_action("Hit_Knockback", 1.0, 0.05)
			# flat on his back
			_hold_clip("Hit_Knockback", 1.05)
			if st_t > 1.1:
				_set_state("rising")
				play_action("Get_Up", 1.35, 0.15)
		"rising":
			if action == "":
				_set_state("chase")
				cd = randf_range(0.3, 0.8)
		"pinned":
			play_clip("Dizzy", 0.2, 1.4)
			if st_t > 2.4:
				_drop_spear()
				_set_state("chase")
		"stunned":
			play_clip("Dizzy", 0.2)
			if stars:
				stars.rotation.y += dt * 5.0
			if st_t > 4.5:
				_set_state("chase")
				hp = maxf(hp, max_hp * 0.3)
		"held":
			play_clip("Dizzy", 0.2)
			if st_t > 3.5:
				_set_state("chase")
		"guard":
			if not beat.is_empty():
				_walk_beat(dt)
			else:
				play_clip("idle")
			if st_t > 5.0 and beat.is_empty():
				st_t = randf() * 2.0
				_goal_yaw = facing + randf_range(-1.4, 1.4)
			if beat.is_empty():
				facing = lerp_angle(facing, _goal_yaw, clampf(dt * 2.0, 0, 1))
			if not hero.dead and hero.takedown.is_empty() and dist < _sees(above) and absf(above) < 14.0:
				rouse()
		"return":
			var back := home - position
			back.y = 0
			turn_towards(back, dt, 6.0)
			position += back.limit_length(1.0) * speed * 0.6 * dt
			play_clip("walk", 0.2, 1.3)
			hp = minf(max_hp, hp + max_hp * 0.2 * dt)
			if not hero.dead and dist < SEE:
				rouse()
			elif back.length() < 0.6 or st_t > 25.0:
				_goal_yaw = facing
				_set_state("guard")
		"leap":
			var k := clampf(st_t / _leap[2], 0, 1)
			var a: Vector3 = _leap[0]
			var b: Vector3 = _leap[1]
			position = a.lerp(b, k)
			position.y += sin(k * PI) * (1.4 + absf(b.y - a.y) * 0.35)
			turn_towards(b - a, dt, 12.0)
			play_clip("NinjaJump_Idle")
			if k >= 1.0:
				position = b
				fall = 0.0
				stop_action()
				SliceFx.burst(level, position + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.8)
				_set_state("chase")
		"emerge":
			model.position.y = lerpf(-2.0, 0.0, clampf(st_t / 0.8, 0, 1))
			play_clip("idle")
			turn_towards(to_hero, dt, 6.0)
			if st_t > 0.8:
				_set_state("chase")
		"chase":
			if hero.dead:
				play_clip("idle")
				return _finish(dt, before)
			if _shut_out() or group != "boss" and (hero.position - home).length() > LEASH and dist > 14.0:
				_set_state("return")
				return _finish(dt, before)
			var m: SliceMover = hero.mover
			var level_with := absf(above) < 1.7
			if not level_with and m.state != "air" and kind != "brute":
				stuck_t += dt
			var stands: bool = m.state == "ground" and m.floor_kind in ["land", "box"]
			if kind != "brute" and leap_cd <= 0.0 and stands and stuck_t > 0.7 and dist < 13.0 and absf(above) < 11.0 and level.world.grad(position.x, position.z).length() < 1.0:
				var land := hero.position - to_hero.normalized() * 1.3
				land.y = level.world.floor_at(land + Vector3(0, 0.6, 0), 0.0, false).y
				if absf(land.y - hero.position.y) < 0.8:
					_start_leap(land)
					return _finish(dt, before)
			if kind == "grunt" and not level_with and dist < 12.0:
				# out of reach up a tree or a wall: prowl below and hurl rocks
				turn_towards(to_hero, dt, 8.0)
				if dist > 5.0:
					position += to_hero.normalized() * speed * 0.7 * dt
					play_clip("run", 0.2, 0.7)
				else:
					play_clip("idle", 0.2)
				if cd <= 0.0 and above > 0.0 and m.state != "swim":
					move_name = "throw"
					_set_state("windup")
					_attack_clip("OverhandThrow")
			elif kind == "spy":
				_spy_move(to_hero, dist, dt)
			else:
				turn_towards(to_hero, dt, 8.0)
				# grunts who must wait their turn prowl round him, spread out
				var waits: bool = kind == "grunt" and (cd > 0.35 or level.attackers() >= 2)
				var want := 3.1 if waits else reach * 0.85
				var side := _elbow_room(dist) if kind == "grunt" and dist < 7.0 else 0.0
				if dist > want:
					var sp := speed * (1.25 if enraged else 1.0)
					if waits and dist < 5.0:
						sp *= 0.5
					position += (to_hero.normalized() + to_hero.normalized().cross(Vector3.UP) * side).limit_length(1.0) * sp * dt
					play_clip("run", 0.2, 0.9 * sp / 4.0)
				elif absf(side) > 0.25:
					position += to_hero.normalized().cross(Vector3.UP) * side * speed * 0.55 * dt
					play_clip("walk", 0.2, 1.4)
				elif waits and dist < 2.3:
					position -= to_hero.normalized() * speed * 0.35 * dt
					play_clip("walk", 0.2, -1.0)
				else:
					play_clip("idle", 0.2)
				if cd <= 0.0 and dist < reach + 0.2:
					# never more than two at once, so that a crowd can be read
					if kind == "grunt" and level.attackers() >= 2:
						cd = randf_range(0.2, 0.5)
					else:
						_choose_attack(dist)
				elif kind == "brute" and cd <= 0.0 and dist < 9.0 and randf() < dt * 0.9:
					_start_slam()
		"windup":
			turn_towards(to_hero, dt, 4.0 if kind == "brute" else 9.0)
			play_clip("idle", 0.15)
			if eyes_mat:
				eyes_mat.emission_energy_multiplier = 4.0 + 10.0 * clampf(st_t / _windup(), 0, 1)
			if telegraph:
				var k := clampf(st_t / _windup(), 0, 1)
				telegraph.material_override.set_shader_parameter("fill", k)
			if st_t >= _windup():
				_strike(to_hero, dist)
		"strike":
			if st_t > 0.45:
				_set_state("recover")
		"recover":
			if eyes_mat:
				eyes_mat.emission_energy_multiplier = 4.0
			if st_t > (0.5 if kind != "brute" else 0.8):
				stop_action()
				_set_state("chase")
		"exposed":
			play_clip("Dizzy", 0.15)
			if st_t > (2.6 if _broken else 1.8):
				_broken = false
				stop_action()
				_set_state("chase")
		"blink":
			if st_t > 0.35:
				visible = true
				_set_state("chase")
	_finish(dt, before)


## Which way to step so that they come at him from all sides: -1 to 1.
func _elbow_room(dist: float) -> float:
	var hero: Vector3 = level.hero.position
	var mine := atan2(position.x - hero.x, position.z - hero.z)
	var push := 0.0
	for d in level.demons:
		if not is_instance_valid(d) or d == self or d.dead or d.kind != "grunt" or d.state in ["guard", "return", "dormant"]:
			continue
		if Vector2(d.position.x - hero.x, d.position.z - hero.z).length() > 7.0:
			continue
		var off := angle_difference(mine, atan2(d.position.x - hero.x, d.position.z - hero.z))
		if absf(off) < 1.3:
			push += 1.6 * (1.3 - absf(off)) * (-1.0 if off > 0.0 or off == 0.0 and get_index() > d.get_index() else 1.0)
	return clampf(push, -1.0, 1.0)


func _finish(dt: float, before: Vector3) -> void:
	if state != "leap":
		if _slide.length() > 0.2:
			position += _slide * dt
			_slide *= exp(-9.0 * dt)
		_stand_on_world(dt, before)
	_growl_t -= dt
	if _growl_t <= 0.0 and state == "chase":
		_growl_t = randf_range(4.0, 9.0)
		if kind == "grunt":
			level.audio.play_at("growl%d" % (randi() % 2), global_position, -10.0, randf_range(0.85, 1.15))
	tick_common(dt)
	if state != "emerge":
		model.position.y = 0.0


func _stand_on_world(dt: float, before: Vector3) -> void:
	var w: SliceWorld = level.world
	var step: Dictionary = w.walk(before, position, radius, group == "boss")
	if step.blocked:
		stuck_t += dt
	elif absf(level.hero.position.y - before.y) < 1.7:
		stuck_t = maxf(0.0, stuck_t - dt * 2.0)
	var p: Vector3 = step.p
	var y: float = w.floor_at(Vector3(p.x, before.y, p.z), 0.6, false).y
	if before.y - y > 0.5:
		fall += 30.0 * dt
		y = maxf(y, before.y - fall * dt)
	else:
		fall = 0.0
	position = Vector3(p.x, y, p.z)


func _spy_move(to_hero: Vector3, dist: float, dt: float) -> void:
	turn_towards(to_hero, dt, 8.0)
	var want := 0.0
	if dist < 6.0:
		want = -1.0
	elif dist > 10.0:
		want = 1.0
	var side := to_hero.normalized().cross(Vector3.UP) * sin(Time.get_ticks_msec() / 900.0 + position.x) * 0.6
	position += (to_hero.normalized() * want + side) * speed * 0.7 * dt
	play_clip("walk" if absf(want) > 0 else "idle", 0.2)
	if dist < 3.2 and cd < 0.5:
		blink()
	elif cd <= 0.0 and dist < reach:
		_set_state("windup")
		_attack_clip("Spell_Simple_Shoot")


func _attack_clip(clip: String) -> void:
	## Plays the clip at the speed that makes its impact land when the windup ends.
	if anim == null or not anim.has_animation(clip):
		return
	var impact: float = AnimLib.hit_times.get(clip, anim.get_animation(clip).length * 0.45)
	play_action(clip, clampf(impact / _windup(), 0.35, 2.5), 0.1)


func _windup() -> float:
	match kind:
		"brute":
			return 1.15 if move_name == "slam" else 0.7
		"spy":
			return 0.6
	return 0.62 # long enough to see it coming and roll


func _choose_attack(dist: float) -> void:
	if kind == "brute" and randf() < 0.35:
		_start_slam()
		return
	move_name = "sweep_r" if kind == "brute" else "claw"
	_set_state("windup")
	_attack_clip("Sword_Attack" if kind == "brute" else ("Zombie_Scratch" if randf() < 0.6 else "Punch_Cross"))
	if kind == "brute":
		level.audio.play_at("growl0", global_position, -2.0, 0.6)


func _start_slam() -> void:
	move_name = "slam"
	target_pos = level.hero.global_position
	_set_state("windup")
	_attack_clip("Sword_Regular_C")
	telegraph = MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(9.0, 9.0)
	telegraph.mesh = q
	telegraph.material_override = SliceFx.ring_mat(Color(1.0, 0.12, 0.04), 0.1)
	telegraph.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	level.add_child(telegraph)
	telegraph.global_position = target_pos + Vector3(0, 0.08, 0)
	level.audio.play_at("roar", global_position, -6.0, 1.3)


func _strike(to_hero: Vector3, dist: float) -> void:
	_set_state("strike")
	var above := absf(level.hero.global_position.y - global_position.y)
	if move_name == "throw":
		move_name = "claw"
		cd = randf_range(2.2, 3.6)
		level.throw_stone(global_position + Vector3(0, 1.7, 0) + forward() * 0.4, level.hero.global_position + Vector3(0, 0.9, 0), dmg * 0.7)
		level.audio.play_at("swing1", global_position, -6.0, 0.9)
		return
	cd = randf_range(0.9, 1.6) * (0.75 if enraged else 1.0)
	if kind == "spy":
		level.spawn_bolt(global_position + Vector3(0, 1.4, 0) + forward() * 0.5, level.hero.global_position + Vector3(0, 1.0, 0), dmg)
		level.audio.play_at("bolt", global_position, -4.0)
		cd = randf_range(1.8, 2.6)
		return
	if move_name == "slam":
		if telegraph:
			telegraph.queue_free()
			telegraph = null
		level.ground_impact(target_pos, 2.2)
		# the shockwave runs along the ground: a jump clears it
		var gap: Vector3 = level.hero.global_position - target_pos
		if Vector2(gap.x, gap.z).length() < 4.6 and gap.y < 0.9:
			level.hero.take_hit(30.0, target_pos)
		_set_state("exposed")
		level.hud.toast("Vikata is exposed! Strike now")
		cd = 2.5
		return
	level.audio.play_at("swing2" if kind == "brute" else "swing0", global_position, -6.0, 0.7 if kind == "brute" else 1.2)
	var hero: SliceHero = level.hero
	var ang := rad_to_deg(forward().angle_to(to_hero.normalized())) if dist > 0.01 else 0.0
	if dist < reach + 0.4 and ang < 80.0 and above < (3.2 if kind == "brute" else 1.8):
		hero.take_hit(dmg * (1.25 if enraged else 1.0), global_position)


func blink() -> void:
	SliceFx.burst(level, global_position + Vector3(0, 1, 0), "violet", Vector3.UP, 1.0)
	level.audio.play_at("ward", global_position, -10.0, 1.6)
	var hero_p: Vector3 = level.hero.global_position
	for i in 8:
		var a := randf() * TAU
		var p := hero_p + Vector3(cos(a), 0, sin(a)) * randf_range(7.0, 10.0)
		var w: SliceWorld = level.world
		p.y = w.height(p.x, p.z)
		if w.grad(p.x, p.z).length() < 0.8 and p.y > SliceWorld.WATER + 2.0 and w.collide(p, radius).n == Vector3.ZERO and (group != "boss" or w.in_ring(p, radius).distance_to(p) < 0.01):
			position = p
			break
	_set_state("blink")
	visible = false
	cd = 1.2
	SliceFx.burst(level, global_position + Vector3(0, 1, 0), "violet", Vector3.UP, 0.8)


func _set_state(s: String) -> void:
	state = s
	st_t = 0.0
	if stars and s != "stunned" and s != "held":
		stars.queue_free()
		stars = null


var _broken := false
var quiet := false ## died without a sound


func tall() -> float:
	return 3.7 if kind == "brute" else 1.85


## How near he must come to be noticed. They seldom look up, and hardly ever
## see someone who hangs still in the leaves.
func _sees(above: float) -> float:
	if above <= 2.2:
		return SEE
	return 0.0 if level.hero.mover.state in ["hang", "hoist"] or level.hero.mover.floor_kind in ["limb", "perch"] and level.hero.mover.grounded() else SEE_ABOVE


func _walk_beat(dt: float) -> void:
	var to: Vector3 = beat[_beat_i] - position
	to.y = 0
	if to.length() < 0.4:
		play_clip("idle", 0.3)
		if st_t > 3.0:
			_beat_i = 1 - _beat_i
			st_t = 0.0
		return
	st_t = 0.0
	turn_towards(to, dt, 4.0)
	position += to.normalized() * 1.35 * dt
	play_clip("walk", 0.3, 0.95)


## Keeps a falling clip at the moment where he lies on the ground.
func _hold_clip(clip: String, at: float) -> void:
	if action == clip and anim.current_animation_position >= at:
		anim.speed_scale = 0.001
		action_left = 1.0


## Carried through the air by a blow, stopped by rock and trunks.
func _fly(dt: float) -> void:
	fly.y -= 24.0 * dt
	var w: SliceWorld = level.world
	var flat := Vector3(fly.x, 0, fly.z) * dt
	var to: Vector3 = w.walk(position, position + flat, radius, group == "boss").p
	if flat.length() > 0.001 and Vector2(to.x - position.x, to.z - position.z).length() < flat.length() * 0.3:
		fly.x *= -0.3
		fly.z *= -0.3
	var y := position.y + fly.y * dt
	var floor_y: float = w.floor_at(Vector3(to.x, position.y, to.z), 0.6, false).y
	if y <= floor_y and fly.y < 0.0:
		y = floor_y
		fly = Vector3.ZERO
		SliceFx.burst(level, Vector3(to.x, y + 0.1, to.z), "dust", Vector3.UP, 0.8)
	position = Vector3(to.x, y, to.z)
	if state == "launched":
		# turns on his back as he goes up, and stays there
		if anim.current_animation == "Hit_Knockback" and anim.current_animation_position > 0.5 and fly.y > -9.0:
			anim.speed_scale = 0.05
		else:
			anim.speed_scale = 1.0
		action_left = 1.0


func held_still() -> void:
	_drop_spear()
	_set_state("held")
	stop_action()


func _drop_spear() -> void:
	if is_instance_valid(spear):
		spear.queue_free()
		level.lay_spear(position)
	spear = null


## What a blow does besides hurting: throws, fells, pins or stuns him.
func _react(effect: String, push: Vector3, power: float) -> void:
	var away := push.normalized() if push.length() > 0.01 else -forward()
	if kind == "brute":
		return
	if glanced and state in ["windup", "strike"]:
		return # his own blow is on its way, a graze does not stop it
	_leave_ground_marks()
	facing = atan2(-away.x, -away.z)
	if effect in ["launch", "down"] and mercy <= 0.0:
		mercy = 1.0
		_set_state("launched")
		fly = away * (1.2 if effect == "launch" else 2.6 + power * 1.3) + Vector3.UP * (9.5 if effect == "launch" else 4.2)
		play_action("Hit_Knockback", 1.3, 0.05)
		action_left = 9.0
	elif state == "launched":
		# struck again in the air: up he goes once more
		fly = away * 1.0 + Vector3.UP * 5.5
	elif effect == "pin":
		_set_state("pinned")
		stop_action()
	elif hp < max_hp * 0.3 and not _was_stunned and state != "down" and not level.anyone_dazed(self):
		_was_stunned = true
		_set_state("stunned")
		stop_action()
		if stars == null:
			stars = SliceFx.daze(tall())
			add_child(stars)
	elif state in ["windup", "chase", "recover", "leap", "strike"] and power >= 1.0:
		_set_state("recover")
		play_action("Hit_Head" if randf() < 0.5 else "Hit_Chest", 1.5, 0.04)


func _leave_ground_marks() -> void:
	if telegraph and kind != "brute":
		telegraph.queue_free()
		telegraph = null


## effect: "", launch, down, pin. wear: how much it costs Vikata's balance.
func take_hit(amount: float, from: Vector3, power := 1.0, effect := "", wear := 5.0) -> void:
	if dead or state == "dormant" or state == "emerge":
		return
	if state in ["guard", "return"]:
		amount *= 1.5 # caught unawares
		rouse()
	if state == "exposed":
		amount *= 1.7
	elif state in ["pinned", "launched", "down"]:
		amount *= 1.25
	hp -= amount
	hits_taken += 1
	last_hit = Time.get_ticks_msec() / 1000.0
	flash(1.0)
	var push := global_position - from
	push.y = 0
	var kb := 0.55 * power if kind != "brute" else 0.08 * power
	if push.length() > 0.01 and state != "launched":
		_slide = push.normalized() * minf(kb, 1.6) * 9.0
	if hp > 0.0:
		_react(effect, push, power)
	if kind == "spy" and hits_taken % 3 == 0 and hp > 0.0 and state in ["chase", "recover", "windup"]:
		blink()
	if kind == "brute":
		_check_phases()
		poise += wear
		if poise >= 100.0 and state != "exposed" and hp > 0.0:
			poise = 0.0
			_broken = true
			if telegraph:
				telegraph.queue_free()
				telegraph = null
			stop_action()
			_set_state("exposed")
			cd = 1.5
			level.audio.play_at("roar", global_position, -4.0, 1.2)
			level.hud.toast("Vikata loses his footing! Strike now")
	if hp <= 0.0:
		die(push)


func _check_phases() -> void:
	var f := hp / max_hp
	if not enraged and f < 0.5:
		enraged = true
		level.hud.toast("Vikata is enraged")
		level.audio.play_at("roar", global_position, 0.0, 0.85)
		if aura:
			aura.amount = 60
		if eye_light:
			eye_light.light_energy = 3.5
	if summons_done == 0 and f < 0.7 or summons_done == 1 and f < 0.35:
		summons_done += 1
		level.boss_summon(self)


func die(push: Vector3, how := "") -> void:
	var was_up := state == "launched" or state == "down"
	dead = true
	seized = false
	_drop_spear()
	_set_state("dead")
	if telegraph:
		telegraph.queue_free()
	var away := push.normalized() if push.length() > 0.01 else Vector3.ZERO
	anim.speed_scale = 1.0
	if kind == "brute":
		play_action("Death_A", 1.5, 0.1)
		anim.seek(1.6, true)
	elif how == "limp":
		play_action("Death_A", 2.6, 0.1)
		anim.seek(1.7, true)
		fly = Vector3(0, -0.5, 0)
	elif was_up:
		if action != "Hit_Knockback":
			play_action("Hit_Knockback", 1.2, 0.05)
		if fly == Vector3.ZERO and position.y > level.world.floor_at(position, 0.3, false).y + 0.2:
			fly = Vector3.DOWN
	elif how == "hurl":
		facing = atan2(-away.x, -away.z)
		play_action("Hit_Knockback", 1.1, 0.04)
		fly = away * 9.0 + Vector3.UP * 6.0
	else:
		if away != Vector3.ZERO:
			facing = atan2(-away.x, -away.z)
		play_action(["Death01", "Death_B", "Death_C"][randi() % 3], 1.5, 0.05)
		fly = away * 3.0 + Vector3.UP * 2.0
	action_left = 9.0
	quiet = how == "limp"
	if eye_light:
		eye_light.queue_free()
		eye_light = null
	level.on_demon_died(self, push)
	died.emit(self)
