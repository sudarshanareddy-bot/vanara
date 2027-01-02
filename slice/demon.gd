class_name SliceDemon
extends SliceActor
## Rakshasas of the slice: "grunt" (warrior with a khadga), "scout" (darts in
## with a spear), "bruiser" (pot-bellied, club and ground slam), "archer",
## "spy" (Shuka's sorcerers: blink away, throw violet bolts) and "brute"
## (Vikata, the Smoke Captain: cleave, telegraphed ground slam, summons,
## enraged second phase). Bodies, weapons and numbers: slice/rakshasa.gd.

var owed := 0.0 ## time he has rested, far away and out of sight (level.gd _wakes)
var kind := "grunt"
var does := "" ## what he is busy with on guard (a clip), "does" in the level's file
var _work_t := 0.0
var state := "dormant" ## dormant, emerge, guard, suspect (goes to look), search (has lost him), return,
## to_drum, drumming, leap, chase, windup, strike, recover, exposed,
## launched (in the air), down, rising, pinned (by a spear), stunned (ready to be finished), dead
var st_t := 0.0
var speed := 4.0
var dmg := 9.0
var reach := 1.8
var cd := 0.0
var move_name := "claw"
var target_pos := Vector3.ZERO
var telegraph: SliceMark ## where his ground slam will land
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
var _dropped: Array[SliceLetGo] = [] ## what his hands have let go
var _falls: SliceFall ## his body, once it only has its weight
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
static var doubles := 0.3 ## how often a dangerous warrior strikes twice in a row
var _again := false ## another blow of his is still to come
var _more := 0 ## and how many after it
var shield_left := 0 ## what the special kinds need: ranks.gd
var pouncing := false
var lookout := false ## he watches the treetops: treewatch.gd
var may_look := true
var strolls := true ## he may go off alone for a moment
var stroll := {}
var ward_cd := 1.5
var ward_on: SliceDemon ## the one this sorcerer protects
var warded_by: SliceDemon
var ward_line: MeshInstance3D
var ward_veil: MeshInstance3D
var at_mercy := false ## a clean parry: he may be finished at once
var _glinted := false ## his weapon has flashed before this blow
var tired := false ## his club is stuck: a longer moment to hit him
var poise := 0.0 ## Vikata's balance: heavy blows wear it down
var fly := Vector3.ZERO ## speed while a blow carries him through the air
var spin_hit := 0.0
var spear: Node3D ## stuck in him
var chased := false ## he has seen Angada in this hunt
var _way := PackedVector3Array()
var _way_to := Vector3.INF
var _way_t := 0.0
var _slide := Vector3.ZERO ## pushed back by a blow, over a few frames
var mercy := 0.0 ## a moment without a second launch
var _beat_i := 0
var _was_stunned := false
const LEASH := 34.0

# ---- traps and thrown things (slice/traps, slice/loose)
var lies := 0.0 ## seconds a silently slain one lies before he burns away
var carried := false ## Angada has him over his head
var slowed := 0.0 ## seconds his feet are hurt
var lured: Node3D ## something else he takes for Angada: the Ashvins' twin (gifts/powers.gd)
var _daze_for := 0.0
var _found_body := false ## he looks for whoever did it
var _eats := 0.0

# ---- what he knows (the numbers are in senses.gd)
var aware := 0.0 ## 0 has noticed nothing, 1 has recognised Angada
var senses := {} ## his own, when the level gives him sharper or duller ones than his kind has
var known := Vector3.ZERO ## where he last saw or heard something
var lost := 0.0 ## seconds since he last saw Angada, once he hunts him
var wary := 0.0 ## seconds he stays watchful after a search
var noticing := false ## Angada is in his sight this very moment
var looks: Array = [] ## ways (yaw) a guard without a beat looks, one after the other
var called := false ## he comes because he heard a bird call
var _quiet_t := 0.0
var _tour: Array = [] ## places still to be searched
var _look_t := 0.0
var _look_i := 0
var _been_at := Vector3.INF ## where he stood a while ago, to see that he is stuck
var _been_t := 0.0


var grave := true ## dangerous: he announces his blows, and they hurt. The others: ranks.gd, MANY
var own_look := {} ## what differs from KINDS: a boss, or somebody who only looks like him
var look := {} ## his line in SliceRakshasa.KINDS
var outlaw := false ## a man, no rakshasa (outlaws.gd)
var gear: Array[ShaderMaterial] = [] ## what he wears and holds: his eyes glow through it
var arrow: MeshInstance3D ## on the string while he draws
var lift := 0.0 ## metres he is off the ground in a leap (bosses)
var arms := {} ## side -> the weapon in that hand
var _streak: SliceStreak ## what it leaves in the air: a dull red, never to be taken for Angada's gold
var prey: SliceWard ## what he has come to break; Angada only when he stands in the way
var flee_to := Vector3.ZERO ## where he runs to in the state "flee" (tasks/chase.gd)
var aloft := 0.0 ## metres above the ground he flies (a bird: tasks/chase.gd)
var flee_straight := false ## along a roof: no way round is sought
var looks_back := false ## he stops in his flight and looks round for Angada
var quarry := false ## he is being hunted down: Angada's alone, his friends leave him to him
var _hate_t := 0.0 ## seconds he still goes for the companion who struck him (allies/)
var _vexed := 0.0 ## seconds he minds Angada more than his prey
var _claw_t := -1.0 ## a blow at the prey is on its way


func setup(lv: Node3D, k: String) -> void:
	level = lv
	kind = k
	if not SliceRakshasa.old:
		_new_look()
		return
	kind = SliceRakshasa.BEFORE.get(k, k)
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


func _new_look() -> void:
	outlaw = own_look.get("man", false) or own_look.is_empty() and SliceOutlaws.here(level) and SliceOutlaws.LOOKS.has(kind)
	look = (SliceOutlaws.look(level, kind) if outlaw and own_look.is_empty() else SliceRakshasa.KINDS[kind]).merged(own_look, true)
	var flat := PolyGame.on and PolyDemon.can(look)
	if flat:
		PolyDemon.build(self, look)
	else:
		load_model(SliceRakshasa.dir_of(look.body) + look.body + ".glb", 1.0)
		anim.remove_animation_library("")
		anim.add_animation_library("", SliceRakshasa.clips(skel, look.body))
		SliceRakshasa.dress(meshes, look.body, look.tints[randi() % look.tints.size()])
	anim_names = {"idle": look.idle, "walk": look.get("walk", "Walk"), "run": look.run}
	if flat and manner == "" and look.idle == "Idle" and look.get("poly", "") != "kumbhakarna_empty": # (he is climbed: his every pose is measured)
		# the plain "Idle" puts a hand on the hip: no rakshasa waits for a fight like that
		PolyStance.take(skel, "brute" if look.right == "club" or look.body == "brute" and look.right != "parashu" else "lord", anim)
	for side in [["R", look.right], ["L", look.left]]:
		if side[1] != "":
			var w := PolyDemon.give(skel, side[1], side[0]) if flat else SliceRakshasa.give(skel, side[1], side[0], SliceRakshasa.grip(look))
			w.material_overlay = flash_mat
			arms[side[0]] = w
			meshes.append(w)
	for m in meshes:
		for s in m.mesh.get_surface_count():
			var mat := m.get_surface_override_material(s) as ShaderMaterial
			if mat and (flat or mat.shader.resource_path.ends_with("gear.gdshader")):
				gear.append(mat)
	shield_left = SliceRanks.SHIELD_HOLDS if look.has("shields") else 0
	max_hp = look.hp * SliceMoves.strength(kind, "health")
	speed = look.speed + (randf() * 0.4 if melee() else 0.0)
	dmg = look.dmg * SliceMoves.strength(kind, "damage")
	reach = look.reach
	radius = look.radius
	match kind:
		"spy":
			move_name = "cast"
			aura = _smoke_aura(Color(0.25, 0.08, 0.35, 0.6), 0.6)
		"archer":
			skel.set_meta("player", anim)
			if PolyArcher.of(skel): # he lays it on the string himself
				arrow = PolyArcher.of(skel).arrow
			else:
				arrow = SliceRakshasa.weapon("arrow")
				arrow.top_level = true
				arrow.visible = false
				add_child(arrow)
		"brute":
			move_name = "sweep_r"
			title = "VIKATA, THE SMOKE CAPTAIN"
			aura = _smoke_aura(Color(0.04, 0.035, 0.03, 0.7), 1.6)
			eye_light = OmniLight3D.new()
			eye_light.light_color = SliceFx.EMBER
			eye_light.light_energy = 2.0
			eye_light.omni_range = 7.0
			eye_light.position = Vector3(0, 3.2, 1.2)
			add_child(eye_light)
	hp = max_hp
	cd = randf_range(0.3, 1.0)


## Fights hand to hand, taking turns with the others.
## Where the one stands whom he means to strike.
func whom() -> Vector3:
	return lured.global_position if is_instance_valid(lured) else level.hero.global_position


func melee() -> bool:
	return look.get("melee", false) if not look.is_empty() else kind == "grunt"


## Too heavy to be stopped by a light blow or carried off.
func heavy() -> bool:
	return look.get("heavy", false) if not look.is_empty() else kind == "brute"


## His eyes flare up while he winds up a blow: 0 to 1.
func _flare(k: float) -> void:
	if eyes_mat:
		eyes_mat.emission_energy_multiplier = 4.0 + 10.0 * k
	for m in gear:
		m.set_shader_parameter("glow_power", 4.0 + 12.0 * k)


func _orig_tex() -> Texture2D:
	for m in meshes:
		var mat := m.get_active_material(0)
		if mat is BaseMaterial3D and mat.albedo_texture:
			return mat.albedo_texture
	return null


static var _flesh: Shader

static func _flesh_mat(base: Color, glow: Color, energy: float, metal := 0.1, tex: Texture2D = null) -> ShaderMaterial:
	if _flesh == null: # one for all of them, prepared once
		_flesh = Shader.new()
		_flesh.code = """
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
	m.shader = _flesh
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
	var p := smoke_ring(col, size)
	add_child(p)
	return p


static func smoke_ring(col: Color, size: float) -> GPUParticles3D:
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
	return p


## His voice: a rakshasa growls and roars, a man only groans and shouts.
func _voice(what: String, at: Vector3, loud := 0.0, high := 1.0) -> void:
	if outlaw:
		loud -= 3.0
		high = clampf(high, 0.8, 1.25) * (0.62 if heavy() else 0.74)
		what = "hurt"
	level.audio.play_at(what, at, loud, high)


const FALL := 6.0 ## metres he drops when he cannot come on foot


func wake() -> void:
	if state != "dormant":
		return
	state = "emerge"
	st_t = 0.0
	visible = true
	if group == "boss" and level.arena and level.arena.entrance: # he has an entrance of his own
		return
	if group != "boss":
		if SliceArrive.send(self): # on foot, from out of the picture
			known = level.hero.position
			aware = 1.0
			chased = true
			_set_state("chase")
		else:
			model.position.y = FALL # no way on foot from out of sight: he jumps down from above
	if kind == "spy":
		SliceDread.veil(level, global_position, 1.8, SliceDread.HEX, 0.9)
	_voice("roar" if kind == "brute" else ("growl%d" % (randi() % 2)), global_position, 0.0 if kind == "brute" else -4.0, 1.0 if kind != "spy" else 1.5)


## Waits in camp until it sees, hears or feels him.
func stand_guard() -> void:
	state = "guard"
	visible = true
	facing = looks[0] if not looks.is_empty() else randf() * TAU
	_goal_yaw = facing
	aware = 0.0
	st_t = randf() * 3.0
	play_clip("idle", 0.0)
	anim.advance(randf() * 2.0)


func rouse(call_others := true) -> void:
	if not state in ["guard", "return", "suspect", "search"] or _shut_out():
		return
	var hunting := state == "search"
	aware = 1.0
	lost = 0.0
	if call_others:
		known = level.hero.position
	_set_state("chase")
	cd = randf_range(0.5, 1.2)
	_startle = 0.0 if hunting else _start_up()
	chased = true
	level.on_roused(self, hunting)
	_voice("growl%d" % (randi() % 2), global_position, -2.0, 1.0 if kind != "spy" else 1.5)
	if call_others:
		for d in level.demons:
			if is_instance_valid(d) and d != self and d.group == group and not d.dead and d.position.distance_to(position) < level.shout_of(group):
				var life: int = level.falls
				get_tree().create_timer(randf_range(0.25, 0.8)).timeout.connect(func():
					if is_instance_valid(d) and not d.dead and level.falls == life:
						d.known = known
						d.rouse(false))


## The blow has been seen; from here on he falls by his own weight (fall.gd).
func _give_way() -> void:
	if _falls or quiet or carried or lies > 0.0 or skel == null or self is SliceBoss:
		return
	if st_t < (0.06 if fly.length() > 5.0 else 0.2) or st_t > 0.6 or level.hero.position.distance_to(position) > 30.0:
		return
	var push := fly if fly != Vector3.ZERO else forward() * -1.6
	_falls = SliceFall.begin(skel, level.world, push, tall())
	_falls.hit_ground = func(at: Vector3, hard: float) -> void:
		SliceFx.burst(level, at + Vector3(0, 0.1, 0), "dust", Vector3.UP, clampf(hard * 0.13, 0.3, 1.1))
		level.audio.play_at("slam", at, clampf(-16.0 + hard, -14.0, -5.0), 1.5)
	fly = Vector3.ZERO
	anim.speed_scale = 0.0
	for side in arms: # and his hands open
		var m := arms[side] as MeshInstance3D
		if is_instance_valid(m) and m.is_visible_in_tree() and m.mesh:
			_dropped.append(SliceLetGo.begin(m, level.world, push, self))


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
	var arc := 1.4 + absf(to.y - position.y) * 0.35
	for i in range(1, 10): # high enough to clear the steps and roofs on the way
		var k := i / 10.0
		var on := position.lerp(to, k)
		var over: float = level.world.floor_at(Vector3(on.x, maxf(position.y, to.y), on.z), 4.0, false).y
		arc = maxf(arc, minf((over + 0.25 - on.y) / sin(k * PI), 6.0))
	_leap = [position, to, 0.55 + position.distance_to(to) * 0.035 + (arc - 1.4) * 0.05, arc]
	leap_cd = randf_range(3.0, 4.5)
	stuck_t = 0.0
	_set_state("leap")
	play_action("Leap_Up", 1.4, 0.08)
	SliceFx.burst(level, position + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.7)


func tick(dt: float) -> void:
	st_t += dt
	cd -= dt
	mercy -= dt
	leap_cd -= dt
	if state == "dormant":
		return
	if state == "dead":
		if lies > 0.0 and not carried:
			lies -= dt
		if lies > 0.0:
			_dissolve = minf(_dissolve, 0.8 - dt)
		if _dissolve < 0.9 and _dissolve + dt >= 0.9:
			level.turn_to_ash(self)
		_dissolve += dt
		sink = maxf(0.0, _dissolve - 1.7) if not outlaw else 0.0
		if carried:
			fly = Vector3.ZERO
		_give_way()
		if _falls:
			if not _falls.asleep and st_t < 2.6:
				_dissolve = minf(_dissolve, 0.8 - dt)
			var mid := _falls.middle()
			if mid != Vector3.INF:
				position = Vector3(mid.x, level.world.floor_at(mid, 0.2, false).y, mid.z)
		elif fly != Vector3.ZERO:
			_fly(dt)
		for m in meshes:
			if not is_instance_valid(m): # a body part freed while he dissolves (seen in The Drowned Fort)
				continue
			for s in m.mesh.get_surface_count():
				var mat := m.get_surface_override_material(s)
				if mat is ShaderMaterial:
					mat.set_shader_parameter("fades" if outlaw else "burn", clampf((_dissolve - 0.9) * 1.1, 0, 1))
		if _dissolve > 2.9:
			queue_free()
		tick_common(dt)
		if _falls:
			_falls.lower = sink * sink * 2.0
			for l in _dropped:
				l.lower = _falls.lower
		else:
			model.position.y = -sink * sink * 2.0
		return
	refresh_space()
	if seized:
		tick_common(dt)
		return
	if position.y < SliceWorld.WATER - 1.2 and group != "boss":
		return _drown()
	var hero: SliceHero = level.hero
	var to_hero := whom() - global_position
	var above := to_hero.y
	to_hero.y = 0
	var dist := to_hero.length()
	var before := position
	wary = maxf(0.0, wary - dt)
	_vexed -= dt
	if _hate_t > 0.0:
		_hate_t -= dt
		if _hate_t <= 0.0 or not is_instance_valid(prey) or prey.down:
			_forgive()
	elif prey and state in ["guard", "return", "search", "suspect"]:
		_set_state("chase") # he has not come to stand about
	if state in ["chase", "windup", "strike", "recover", "leap", "to_drum", "drumming"]:
		_track(dt, dist, above)
	elif state in ["guard", "return", "suspect", "search", "eat"]:
		_watch(dt, dist, above)
	else:
		noticing = false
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
		"dazed":
			play_clip("Dizzy", 0.2, 1.3)
			if stars:
				stars.rotation.y += dt * 5.0
			if st_t > _daze_for:
				_set_state("chase")
		"eat":
			if action == "" and st_t < _eats - 1.0:
				play_action("Consume", 0.9, 0.25)
			facing = lerp_angle(facing, _goal_yaw, clampf(dt * 5.0, 0, 1))
			if st_t > _eats:
				stop_action()
				aware = 0.0
				called = false
				_set_state("return")
		"held":
			play_clip("Dizzy", 0.2)
			if st_t > 3.5:
				_set_state("chase")
		"guard":
			if not stroll.is_empty():
				SliceTreeWatch.strolling(self, dt)
			elif lookout and beat.is_empty():
				level.treewatch.watch_trees(self, dt)
			elif not beat.is_empty():
				_walk_beat(dt)
			elif does != "" and anim.has_animation(does): # he is at something: a fire, a tree, his blade
				play_clip(does, 0.35)
				if not looks.is_empty():
					facing = lerp_angle(facing, looks[0], clampf(dt * 4.0, 0, 1))
				_work_t -= dt
				if _work_t <= 0.0 and does == "TreeChopping":
					_work_t = 1.25
					level.audio.play_at("hit0", position, -12.0, 0.7)
			else:
				play_clip("idle")
				_pass_the_time(dt)
				if st_t > (3.6 if not looks.is_empty() else 5.0):
					st_t = 0.0 if not looks.is_empty() else randf() * 2.0
					_look_i += 1
					_goal_yaw = looks[_look_i % looks.size()] if not looks.is_empty() else facing + randf_range(-1.4, 1.4)
				facing = lerp_angle(facing, _goal_yaw, clampf(dt * 2.0, 0, 1))
		"suspect":
			_go_and_look(dt)
		"search":
			_search(dt)
		"to_drum":
			_run_to_drum(dt)
		"drumming":
			turn_towards(level.drum_of(group) - position, dt, 8.0)
			if action == "":
				play_action("Sword_Attack", 1.6, 0.1)
				level.beat_drum(group)
			if st_t > 1.9:
				stop_action()
				level.ring_alarm(group)
				_set_state("chase")
		"return":
			var back := home - position
			back.y = 0
			var by := _towards(home)
			turn_towards(by, dt, 6.0)
			position += by * minf(back.length(), 1.0) * 1.7 * dt
			play_clip("walk", 0.2, 1.2)
			hp = minf(max_hp, hp + max_hp * 0.2 * dt)
			if back.length() < 0.6 or st_t > 5.0 and _stuck(dt) or st_t > 40.0:
				_goal_yaw = looks[0] if not looks.is_empty() else facing
				_set_state("guard")
		"leap":
			var k := clampf(st_t / _leap[2], 0, 1)
			var a: Vector3 = _leap[0]
			var b: Vector3 = _leap[1]
			position = a.lerp(b, k)
			position.y += sin(k * PI) * float(_leap[3])
			position.y = maxf(position.y, level.height_at(position.x, position.z) + 0.35 * sin(k * PI)) # over the brow of a hill, not through it
			turn_towards(b - a, dt, 12.0)
			play_clip("Leap_Fly")
			if k >= 1.0:
				position = b
				fall = 0.0
				stop_action()
				if pouncing:
					SliceRanks.lands(self)
				else:
					SliceFx.burst(level, position + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.8)
					_set_state("chase")
		"emerge":
			var k := clampf(st_t / 0.7, 0, 1)
			model.position.y = FALL * (1.0 - k * k) # he comes down to them from a roof, a tree, a rock: never up out of the ground
			play_clip("Leap_Fly" if k < 1.0 and group != "boss" else "idle", 0.1)
			if k >= 1.0 and st_t - dt < 0.7:
				SliceFx.burst(level, position + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.8)
			turn_towards(to_hero, dt, 6.0)
			if st_t > 0.8:
				_set_state("chase")
		"flee":
			var by := ((flee_to - position) * Vector3(1, 0, 1)).normalized() if flee_straight else _towards(flee_to)
			if looks_back:
				turn_towards(to_hero, dt, 7.0)
				play_clip("idle", 0.2)
			else:
				turn_towards(by, dt, 9.0)
				position += by * speed * dt
				play_clip("run", 0.2, speed / 4.0)
		"chase":
			if _startle > 0.0: # he has only just seen him
				_startle -= dt
				turn_towards(to_hero, dt, 9.0)
				if _startle <= 0.0 and action == "Notice":
					stop_action()
				return _finish(dt, before)
			if _harries(dt, dist, absf(above)):
				return _finish(dt, before)
			if hero.dead:
				play_clip("idle")
				return _finish(dt, before)
			if _shut_out() or group != "boss" and (hero.position - home).length() > LEASH and dist > 14.0:
				aware = 0.0
				wary = SliceSenses.WARY
				_set_state("return")
				return _finish(dt, before)
			if lost > SliceSenses.LOST:
				# out of sight: he runs to where he last saw him, and looks there
				var to_last := known - position
				to_last.y = 0
				var by := _towards(known)
				turn_towards(by, dt, 8.0)
				if to_last.length() < 1.4 or lost > 7.0 or lost > 2.5 and _stuck(dt):
					_begin_search()
				else:
					position += by * speed * dt
					play_clip("run", 0.2, 0.9 * speed / 4.0)
				return _finish(dt, before)
			var m: SliceMover = hero.mover
			var level_with := absf(above) < 1.7
			if not level_with and m.state != "air" and kind != "brute":
				stuck_t += dt
			var stands: bool = m.state == "ground" and m.floor_kind in ["land", "box"]
			if kind != "brute" and leap_cd <= 0.0 and stands and stuck_t > 0.7 and dist < 13.0 and absf(above) < 11.0 and level.world.grad(position.x, position.z).length() < 1.0:
				var land: Vector3 = level.world.collide(hero.position - to_hero.normalized() * 1.3, radius).p # never into a wall
				land.y = level.world.floor_at(land + Vector3(0, 0.6, 0), 0.0, false).y
				if absf(land.y - hero.position.y) < 0.8:
					_start_leap(land)
					return _finish(dt, before)
			if melee() and not level_with and dist < 12.0:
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
			elif kind in ["spy", "archer"]:
				_spy_move(to_hero, dist, dt)
			else:
				turn_towards(to_hero, dt, 8.0)
				# grunts who must wait their turn prowl round him, spread out
				var waits: bool = melee() and (cd > 0.35 or not SliceRanks.turn(self) or _in_vain(hero))
				var want := 3.1 if waits else reach * 0.85
				var by := _towards(hero.position) if dist > 2.5 else to_hero.normalized()
				if by.dot(to_hero.normalized()) < 0.9:
					turn_towards(by, dt, 16.0)
				var side := _elbow_room(dist) if melee() and dist < 7.0 else 0.0
				if dist > want:
					var sp := speed * (1.25 if enraged else 1.0)
					if waits and dist < 5.0:
						sp *= 0.5
					position += (by + by.cross(Vector3.UP) * side).limit_length(1.0) * sp * dt
					play_clip("run", 0.2, 0.9 * sp / 4.0)
				elif absf(side) > 0.25:
					position += to_hero.normalized().cross(Vector3.UP) * side * speed * 0.55 * dt
					play_clip("walk", 0.2, 1.4)
				elif waits and dist < 2.3:
					position -= to_hero.normalized() * speed * 0.35 * dt
					play_clip("walk", 0.2, -1.0)
				else:
					play_clip("idle", 0.2)
				if SliceRanks.may_pounce(self, dist):
					SliceRanks.crouch(self)
				elif cd <= 0.0 and dist < reach + 0.2:
					# never more than two (three where the alarm is up), so that a crowd can be read
					if melee() and (not SliceRanks.turn(self) or level.just_began(self)):
						cd = randf_range(0.2, 0.5) * SliceDifficulty.KINDS[SliceDifficulty.level].rest
					elif melee() and _in_vain(hero):
						pass # the moment Angada is done, he strikes
					else:
						_choose_attack(dist)
				elif kind == "brute" and cd <= 0.0 and dist < 9.0 and randf() < dt * 0.9:
					_start_slam()
		"windup":
			if kind == "spy" and move_name == "cast" and fmod(st_t, 0.05) < dt:
				SliceDread.gathers(level, position + forward() * 0.55 + Vector3(0, 1.35, 0), clampf(st_t / _windup(), 0.0, 1.0))
			if kind != "archer" or st_t < _windup() - 0.22: # he lets go where he last aimed
				turn_towards(to_hero, dt, 4.0 if heavy() else 9.0)
			play_clip("idle", 0.15)
			if grave:
				_flare(clampf(st_t / _windup(), 0, 1))
			if grave and not _glinted and st_t >= _windup() - SliceParry.lead() and parries():
				_glinted = true
				SliceParry.glint(self)
			if arrow:
				_nock(hero)
			if telegraph:
				var k := clampf(st_t / _windup(), 0, 1)
				telegraph.fill(k)
			if st_t >= _windup():
				_strike(to_hero, dist)
		"strike":
			if _again and st_t > 0.3: # the second one follows at once, with a warning of its own
				_again = _more > 0
				_more -= 1
				_set_state("windup")
				_attack_clip(_another_blow())
			elif st_t > 0.45:
				_set_state("recover")
		"recover":
			_flare(0.0)
			if kind == "scout" and st_t < 0.4 and dist < 4.5:
				# in and out again
				position -= to_hero.normalized() * speed * 1.1 * dt
			if st_t > (1.3 if tired else 0.8 if kind == "brute" else 0.5):
				tired = false
				stop_action()
				_set_state("chase")
		"opened": # his blow was turned aside: he reels, and sinks on one knee
			_flare(0.0)
			if st_t > (2.3 if at_mercy else 1.7):
				at_mercy = false
				stop_action()
				_set_state("chase")
				cd = randf_range(0.5, 1.0)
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


## He goes for what he came to break. False when Angada is the nearer trouble.
func _harries(dt: float, dist: float, above: float) -> bool:
	if not is_instance_valid(prey) or prey.down or not melee():
		return false
	if _vexed > 0.0 or dist < 2.6 and above < 1.7:
		_claw_t = -1.0
		_vexed = maxf(_vexed, 1.5)
		return false
	if prey.tells:
		lost = 0.0
		known = level.hero.position
	var to := (prey.global_position - position) * Vector3(1, 0, 1)
	var near := to.length() - prey.radius
	if _claw_t >= 0.0:
		_claw_t += dt
		turn_towards(to, dt, 9.0)
		if _claw_t >= _windup():
			_claw_t = -1.0
			cd = randf_range(1.3, 2.0)
			if near < reach + 0.4:
				prey.hit(dmg)
	elif near > reach * 0.75:
		var by := _towards(prey.global_position)
		turn_towards(by, dt, 9.0)
		position += by * speed * 0.85 * dt
		play_clip("run", 0.2, 0.8 * speed / 4.0)
	else:
		turn_towards(to, dt, 8.0)
		play_clip("idle", 0.2)
		if cd <= 0.0:
			_claw_t = 0.0
			move_name = "claw"
			_attack_clip(_another_blow() if not look.is_empty() else "Zombie_Scratch")
	return true


## A blow from one of Angada's companions. It hurts, and may turn him on them.
## They leave the last blow to Angada: the first that would kill only dazes.
func ally_hit(by: SliceWard, amount: float, from: Vector3, power := 1.0, effect := "", ends := false) -> void:
	if dead or state in ["dormant", "emerge", "blink"]:
		return
	if amount >= hp and not ends and not _was_stunned and not kind in ["brute", "spy"]:
		amount = maxf(hp - 1.0, 0.0)
	var vexed := _vexed
	take_hit(amount, from, power, effect, 3.0)
	_vexed = vexed # it was not Angada
	if by and randf() < 0.6:
		hate(by, randf_range(4.0, 7.0))


## Goes for one of the companions for a while instead of Angada.
func hate(who: SliceWard, secs: float) -> void:
	if dead or who.spared or not melee() or kind == "brute" or unaware() or prey and _hate_t <= 0.0:
		return
	prey = who
	_hate_t = secs


func _forgive() -> void:
	if _hate_t != 0.0 or prey and not prey.tells:
		prey = null
		_claw_t = -1.0
	_hate_t = 0.0


## Which way to step so that they come at him from all sides: -1 to 1.
func _elbow_room(dist: float) -> float:
	var hero: Vector3 = level.hero.position
	var mine := atan2(position.x - hero.x, position.z - hero.z)
	var push := 0.0
	for d in level.demons:
		if not is_instance_valid(d) or d == self or d.dead or not d.melee() or d.state in ["guard", "return", "suspect", "dormant"]:
			continue
		if Vector2(d.position.x - hero.x, d.position.z - hero.z).length() > 7.0:
			continue
		var off := angle_difference(mine, atan2(d.position.x - hero.x, d.position.z - hero.z))
		if absf(off) < 1.3:
			push += 1.6 * (1.3 - absf(off)) * (-1.0 if off > 0.0 or off == 0.0 and get_index() > d.get_index() else 1.0)
	return clampf(push, -1.0, 1.0)


func _finish(dt: float, before: Vector3) -> void:
	if slowed > 0.0 and state != "leap":
		slowed -= dt
		position = before.lerp(position, 0.4)
	if state != "leap":
		if _slide.length() > 0.2:
			position += _slide * dt
			_slide *= exp(-9.0 * dt)
		_stand_on_world(dt, before)
	_growl_t -= dt
	if _growl_t <= 0.0 and state == "chase":
		_growl_t = randf_range(4.0, 9.0)
		if melee():
			_voice("growl%d" % (randi() % 2), global_position, -10.0, randf_range(0.85, 1.15) * (0.7 if heavy() else 1.25 if kind == "scout" else 1.0))
	tick_common(dt)
	if dt > 0.0:
		_going = _going.lerp((position - _stood_at) * Vector3(1, 0, 1) / dt if _stood_at != Vector3.INF and _stood_at.distance_to(position) < 1.5 else Vector3.ZERO, clampf(dt * 12.0, 0, 1))
		_stood_at = position
	_trace()
	if state != "emerge":
		model.position.y = lift


## A quick blow can be followed by the eye: his weapon draws its way for a moment.
func _trace() -> void:
	if group == "boss" or not melee() or not is_instance_valid(arms.get("R")): # bosses have their own
		return
	var now := move_name != "throw" and (state == "windup" and st_t > _windup() - (0.27 if move_name == "slam" else 0.16) \
		or state in ["strike", "recover"] and st_t < 0.1 and (state == "strike" or tired))
	if _streak == null:
		if not now:
			return
		_streak = SliceStreak.along(arms.R)
		_streak.colour = SliceStreak.DANGER
	_streak.on = now and visible and not dead


func _stand_on_world(dt: float, before: Vector3) -> void:
	var w: SliceWorld = level.world
	w.shy = (calm() or state == "search") and not called
	var step: Dictionary = w.walk(before, position, radius, group == "boss")
	w.shy = false
	if step.blocked:
		stuck_t += dt
	elif absf(level.hero.position.y - before.y) < 1.7:
		stuck_t = maxf(0.0, stuck_t - dt * 2.0)
	var p: Vector3 = step.p
	var y: float = w.floor_at(Vector3(p.x, before.y, p.z), 0.6, false).y
	if aloft > 0.0 and state in ["flee", "guard", "chase"]:
		fall = 0.0
		position = Vector3(p.x, move_toward(before.y, y + aloft, dt * (6.5 if before.y < y + aloft else 5.0)), p.z)
	elif before.y - y > 0.5:
		fall += 30.0 * dt
		y = maxf(y, before.y - fall * dt)
		position = Vector3(p.x, y, p.z)
	else:
		var hard := fall
		fall = 0.0
		position = Vector3(p.x, y, p.z)
		_came_down(hard)


## He has fallen, and the ground takes its share: nothing for a hop, most of him for a cliff.
func _came_down(speed: float) -> void:
	if speed < 11.5 or dead or group == "boss" or heavy():
		return
	level.audio.play_at("slam", position, -4.0, 1.5)
	level._hurt(self, {"dmg": (speed - 8.0) * 14.0, "power": 0.3, "effect": "", "poise": 40.0, "gift": true}, 1.0, position + Vector3(0.1, 0, 0.1), position + Vector3(0, 0.6, 0))


func _spy_move(to_hero: Vector3, dist: float, dt: float) -> void:
	SliceRanks.ward(self, dt)
	turn_towards(to_hero, dt, 8.0)
	var want := 0.0
	var near := 6.0 if kind == "spy" else 7.5
	if dist < near:
		want = -1.0
	elif dist > (10.0 if kind == "spy" else 13.0):
		want = 1.0
	var shown: bool = dist < near or level.in_picture(global_position)
	if not shown: # he comes into the picture before he shoots
		want = 1.0
	var side := to_hero.normalized().cross(Vector3.UP) * sin(level.elapsed / 0.9 + home.x) * 0.6
	position += (to_hero.normalized() * want + side) * speed * 0.7 * dt
	if kind == "archer": # he shuffles to and fro on his own feet; the sorcerer glides
		play_clip("walk", 0.2, -1.0 if want < 0.0 else 1.0)
	else:
		play_clip("walk" if absf(want) > 0 else "idle", 0.2)
	if kind == "spy" and dist < 3.2 and cd < 0.5:
		blink()
	elif kind == "archer" and dist < 2.2 and cd < 0.6:
		# cornered: he kicks
		move_name = "kick"
		_set_state("windup")
		_attack_clip("Kick_Front")
	elif cd <= 0.0 and dist < reach and shown:
		move_name = "cast"
		_set_state("windup")
		_attack_clip("Spell_Simple_Shoot" if kind == "spy" else "Bow_Draw")


func _attack_clip(clip: String) -> void:
	## Plays the clip at the speed that makes its impact land when the windup ends.
	if anim == null or not anim.has_animation(clip):
		return
	var a := anim.get_animation(clip)
	var impact: float = a.get_meta("hit", AnimLib.hit_times.get(clip, a.length * 0.45))
	play_action(clip, clampf(impact / _windup(), 0.35, 2.5), 0.1)


# ------------------------------------------------------------------ his own way of moving (slice/anim/brood.gd)
var manner := "" ## whose movements he has; "": everybody's
const AT_EASE := ["guard", "return", "suspect", "search", "eat", "emerge", "dormant", "flee"]
var _startle := 0.0 ## seconds he still stands and stares
var _going := Vector3.ZERO ## metres a second he goes now, over the ground
var _stood_at := Vector3.INF
var _ease_t := 4.0


## The game asks for everybody's clips. He stands in his own stance when Angada is near, goes round
## him with his eyes on him, and his feet keep pace with the ground.
func play_clip(key: String, blend := 0.2, speed_ := 1.0) -> void:
	if manner == "" or anim == null:
		return super(key, blend, speed_)
	var n := key
	var asks_step := key in ["walk", "run", "Sprint"]
	if key == "idle":
		n = _stands_as()
	elif asks_step:
		n = {"walk": "Walk", "run": "Jog_Fwd"}.get(key, key)
		var fwd := _going.dot(forward())
		var out := _going.dot(Vector3(cos(facing), 0, -sin(facing))) # to his left
		if not state in AT_EASE and _going.length() > 0.25 and _going.length() < 3.4:
			if absf(out) > absf(fwd) * 1.2:
				n = "Side_L" if out > 0.0 else "Side_R"
			elif fwd < -0.1:
				n = "Back_Off"
	if action.begins_with("Idle_"): # he was only passing the time
		if key == "idle" and state == "guard":
			return
		stop_action()
		blend = maxf(blend, 0.22)
	if not anim.has_animation(n):
		return super(key, blend, speed_)
	if asks_step and anim.get_animation(n).has_meta("pace") and _going.length() > 0.2:
		speed_ = clampf(_going.length() / (float(anim.get_animation(n).get_meta("pace")) * tall() / PolyDemon.MAN), 0.45, 1.9)
	super(n, blend, speed_)


func _stands_as() -> String:
	if ward_on and anim.has_animation("Ward_Hold"):
		return "Ward_Hold"
	if state in AT_EASE:
		return "Lookout_Idle" if lookout and anim.has_animation("Lookout_Idle") else "Idle"
	return "Own_Ready"


## A movement made for one moment of one of them, or what the others do there.
func own_or(his: String, common: String) -> String:
	return his if anim and anim.has_animation(his) else common


## Now and then, on guard, he does something of his own.
func _pass_the_time(dt: float) -> void:
	if manner == "" or action != "" or lookout:
		return
	_ease_t -= dt
	if _ease_t <= 0.0:
		_ease_t = randf_range(5.0, 11.0)
		var them := ["Idle_1", "Idle_2", "Idle_3"].filter(func(n): return anim.has_animation(n))
		if not them.is_empty():
			play_action(them.pick_random(), randf_range(0.92, 1.06), 0.3)


## He has seen him: his body says so before his feet do. (Seconds of it; 0 if he has no such movement.)
func _start_up() -> float:
	if manner == "" or not anim.has_animation("Notice"):
		return 0.0
	stop_action()
	play_action("Notice", 1.0, 0.1)
	return anim.get_animation("Notice").get_meta("hit", 0.5)


var slower := 0.0 ## seconds he swings longer, for whoever is learning (ui/parry_lesson.gd); as long as it is not 0, blows neither stop nor fell him


func _windup() -> float:
	if move_name == "kick":
		return 0.45
	if not look.is_empty():
		return 1.15 if move_name == "slam" else look.windup * (SliceRanks.QUICK if melee() and not grave else 1.0) + slower if move_name != "throw" else 0.62
	match kind:
		"brute":
			return 1.15 if move_name == "slam" else 0.7
		"spy":
			return 0.6
	return 0.62 + slower # long enough to see it coming and roll


## A blow begun now would land while nothing can touch Angada: in the middle of a
## finishing move or a takedown. It would pass through him like air, so he waits for it.
func _in_vain(hero: SliceHero) -> bool:
	return not hero.takedown.is_empty() or hero.invuln > _windup()


func _choose_attack(dist: float) -> void:
	if heavy() and randf() < 0.35:
		_start_slam()
		return
	_more = int(look.get("combo", 1)) - 2
	move_name = "sweep_r" if heavy() else "claw"
	_again = kind == "grunt" and grave and not look.is_empty() and randf() < doubles or _more >= 0
	_set_state("windup")
	if not look.is_empty():
		_attack_clip(_another_blow())
	else:
		_attack_clip("Sword_Attack" if kind == "brute" else ("Zombie_Scratch" if randf() < 0.6 else "Punch_Cross"))
	if heavy():
		_voice("growl0", global_position, -2.0, 0.6)


var _last_blow := ""

## One of his blows, never the one he has just struck, if he knows another.
func _another_blow() -> String:
	var known: Array = look.blows.filter(func(b): return b != _last_blow)
	_last_blow = known.pick_random() if not known.is_empty() else look.blows[0]
	return _last_blow


func _start_slam() -> void:
	move_name = "slam"
	target_pos = whom()
	_set_state("windup")
	_attack_clip("Sword_Regular_C" if kind == "brute" else "Overhead_Slam")
	telegraph = SliceMark.new() # the same charcoal and embers as under a boss, as wide as the shock runs
	level.add_child(telegraph)
	telegraph.lay(level, "ring", target_pos, 0.0, {"far": 4.6 if kind == "brute" else 2.8})
	_voice("roar", global_position, -6.0 if kind == "brute" else -10.0, 1.3)


## The arrow lies from his drawing hand to the bow, and its tip glints.
func _nock(hero: SliceHero) -> void:
	if PolyArcher.of(skel):
		if st_t < _windup() - 0.22:
			target_pos = whom() + Vector3(0, 0.95, 0)
		skel.set_meta("aim_at", target_pos)
		return
	arrow.visible = move_name == "cast" and st_t > 0.3 * _windup()
	if not arrow.visible:
		return
	var from := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("DEF-hand.R")).origin
	var to := skel.global_transform * skel.get_bone_global_pose(skel.find_bone("DEF-hand.L")).origin
	arrow.global_transform = Transform3D(Basis(Quaternion(Vector3.UP, (to - from).normalized())), from)
	if st_t < _windup() - 0.22:
		target_pos = whom() + Vector3(0, 0.95, 0)


func _strike(to_hero: Vector3, dist: float) -> void:
	_set_state("strike")
	var might := dmg * SliceRanks.more(self, "many_hurts")
	var above := absf(whom().y - global_position.y)
	if move_name == "throw":
		move_name = "claw"
		cd = randf_range(2.2, 3.6)
		level.throw_stone(global_position + Vector3(0, 1.7, 0) + forward() * 0.4, whom() + Vector3(0, 0.9, 0), might * 0.7)
		level.bolts.back().grave = grave
		level.audio.play_at("swing1", global_position, -6.0, 0.9)
		return
	cd = randf_range(0.9, 1.6) * (0.75 if enraged else 1.0) * SliceRanks.pause(self) / level.fury_of(group)
	if move_name == "pounce":
		_start_leap(target_pos)
		pouncing = true
		return
	if move_name == "kick":
		move_name = "cast"
		cd = randf_range(0.6, 1.0)
		if dist < 2.4 and above < 1.6:
			hero_hit(might * 0.6)
		return
	if kind == "archer":
		arrow.visible = false
		var out := global_position + Vector3(0, 1.45, 0) + forward() * 0.6
		var archer := PolyArcher.of(skel)
		if archer and archer.busy > 0.5: # from the string, along the line he aimed
			out = archer.from + archer.way * 0.3
		level.loose_arrow(out, target_pos, might)
		level.bolts.back().grave = grave
		level.audio.play_at("swing1", global_position, -4.0, 1.7)
		cd = randf_range(1.5, 2.4)
		return
	if kind == "spy":
		level.spawn_bolt(global_position + Vector3(0, 1.4, 0) + forward() * 0.5, whom() + Vector3(0, 1.0, 0), might)
		level.audio.play_at("bolt", global_position, -4.0)
		cd = randf_range(1.8, 2.6)
		return
	if move_name == "slam":
		if telegraph:
			telegraph.fade()
			telegraph = null
		var wide := 1.0 if kind == "brute" else 0.6
		level.ground_impact(target_pos, 2.2 * wide)
		# the shockwave runs along the ground: a jump clears it
		var gap: Vector3 = level.hero.global_position - target_pos
		if Vector2(gap.x, gap.z).length() < 4.6 * wide and gap.y < 0.9:
			level.hero.take_hit(30.0 if kind == "brute" else 20.0, target_pos)
		if kind != "brute":
			# the club is stuck in the ground: the moment to hit him
			tired = true
			cd = 1.8
			_set_state("recover")
			return
		_set_state("exposed")
		level.hud.toast("Vikata is exposed! Strike now")
		cd = 2.5
		return
	level.audio.play_at("swing2" if heavy() else "swing0", global_position, -6.0, 0.7 if heavy() else 1.2)
	var hero: SliceHero = level.hero
	var ang := rad_to_deg(forward().angle_to(to_hero.normalized())) if dist > 0.01 else 0.0
	if dist < reach + 0.4 and ang < 80.0 and above < (3.2 if kind == "brute" else 2.3 if heavy() else 1.8):
		if is_instance_valid(lured):
			level.gifts.lure_hit(might)
			return
		if parries() and hero.parry.meets(self):
			return
		var had := hero.hp
		if hero.take_hit(might * (1.25 if enraged else 1.0) * level.fury_of(group), global_position) and parries():
			hero.parry.struck_by(self, had - hero.hp)


## Can the blow he is drawing back for be parried? A slam, a stone or a spell cannot.
func parries() -> bool:
	return melee() and not move_name in ["slam", "throw", "kick", "pounce"] and group != "boss"


## Angada has turned his blow aside.
func turned_aside(clean: bool, from: Vector3) -> void:
	_leave_ground_marks()
	var off := (global_position - from) * Vector3(1, 0, 1)
	if _again: # only the first of two: he staggers, and comes on
		play_action("Hit_Chest", 1.6, 0.03)
		_set_state("strike")
		_slide = off.normalized() * 3.0
		return
	if kind == "scout": # so light that it throws him on his back
		mercy = 1.0
		_set_state("launched")
		fly = off.normalized() * 4.5 + Vector3.UP * 4.6
		play_action("Hit_Knockback", 1.3, 0.03)
		action_left = 9.0
		return
	if heavy():
		_into_a_neighbour()
	at_mercy = clean and not heavy() and not look.has("friend")
	_set_state("opened")
	cd = 1.0
	var away := (global_position - from) * Vector3(1, 0, 1)
	if away.length() > 0.01:
		facing = atan2(-away.x, -away.z)
		_slide = away.normalized() * (2.0 if heavy() else 8.0)
	play_action("Boss_Reel", 1.3 if at_mercy else 1.7, 0.03)


## A big one's weapon flies wide, into whoever stands beside him.
func _into_a_neighbour() -> void:
	var beside: SliceDemon = null
	for d in level.demons:
		if d != self and is_instance_valid(d) and not d.dead and d.visible and not d.look.has("friend") and not d.state in ["dormant", "emerge", "blink"] and d.group != "boss" \
				and d.position.distance_to(position) < reach + 1.2 and (beside == null or d.position.distance_to(position) < beside.position.distance_to(position)):
			beside = d
	if beside:
		level.spark(beside.global_position + Vector3(0, 1.1, 0), 1.4)
		beside.take_hit(dmg * 1.6, global_position, 2.0, "down")


func hero_hit(amount: float) -> void:
	if is_instance_valid(lured):
		level.gifts.lure_hit(amount)
		return
	level.hero.take_hit(amount, global_position)


func blink() -> void:
	SliceDread.veil(level, global_position, 1.8, SliceDread.HEX, 0.9)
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
	SliceDread.veil(level, global_position, 1.8, SliceDread.HEX, 0.8)


func _set_state(s: String) -> void:
	state = s
	if s != "guard":
		stroll = {}
	_glinted = false
	st_t = 0.0
	_been_at = Vector3.INF
	_been_t = 0.0
	if stars and not s in ["stunned", "held", "dazed"]:
		stars.queue_free()
		stars = null


var _broken := false
var quiet := false ## died without a sound


## Has he gone where no eye can follow him?
func unseen() -> bool:
	return false


## Where a blow from there meets him: the middle of his body, but for a giant whose hand lies on the ground.
func met_at(_from: Vector3) -> Vector3:
	return position


func tall() -> float:
	return look.tall if not look.is_empty() else 3.7 if kind == "brute" else 1.85


# ------------------------------------------------------------------ senses
## Has noticed nothing worth fighting about.
func calm() -> bool:
	return state in ["guard", "return", "suspect", "eat"]


## Can be taken from behind or from the leaves.
func unaware() -> bool:
	return state in ["guard", "return", "suspect", "search", "eat"]


func eye() -> Vector3:
	return position + Vector3(0, SliceSenses.EYE, 0)


## How fast he is recognising Angada at this moment: 0 when he cannot see him.
func _notices(dist: float, above: float, hunting: bool) -> float:
	var h: SliceHero = level.hero
	if h.dead or not h.takedown.is_empty() or absf(above) > 16.0:
		return 0.0
	if not hunting and state != "search" and (level.sheltered() or level.hushed(self)):
		return 0.0 # he has just woken in the light of a lamp, or somebody is still to be heard
	var k: Dictionary = SliceSenses.of(self)
	if h.hidden():
		return 1.6 if absf(above) < 2.0 and dist < (SliceSenses.PROBE if state in ["search", "suspect"] or hunting else 0.8) else 0.0
	var far: float = k.far
	var slow := 1.0
	if h.in_crown():
		# among the leaves of a tree: they seldom look up until they hunt him
		return SliceTreeWatch.notices(self, dist, above, hunting)
	elif above > 2.2:
		far *= 0.55
	if h.crouching:
		far = minf(far, k.low)
		slow = 0.75
	elif level.world.cover_at(h.position.x, h.position.z):
		far *= 0.65 # waist deep in leaves
	if hunting:
		far *= 1.25
	far *= level.weather.seen # rain, mist, darkness
	var feel: float = k.feel * (0.3 if h.crouching else 1.0)
	var near := dist < feel and absf(above) < 2.2
	if not near:
		if dist > far:
			return 0.0
		var to := h.position - position
		var arc: float = 220.0 if hunting else k.arc
		if absf(angle_difference(facing, atan2(to.x, to.z))) > deg_to_rad(arc * 0.5):
			return 0.0
	if not level.world.sees(eye(), h.position + Vector3(0, 0.6 if h.crouching else 1.3, 0)):
		return 0.0
	return k.quick * slow * (1.6 if wary > 0.0 else 1.0) / (0.45 if near else SliceSenses.time_to_know(dist, far))


## On guard or searching: does he see him, and how sure is he?
func _watch(dt: float, dist: float, above: float) -> void:
	var rate := _notices(dist, above, false)
	noticing = rate > 0.0
	if noticing:
		_quiet_t = 0.0
		aware = minf(1.0, aware + rate * dt)
		known = level.hero.position
		called = false
	else:
		_quiet_t += dt
		if _quiet_t > 0.8 and state != "search":
			aware = maxf(0.0 if state != "suspect" else SliceSenses.SUSPECT, aware - 0.22 * dt)
	if aware >= 1.0:
		rouse()
	elif aware >= SliceSenses.SUSPECT and state in ["guard", "return", "eat"]:
		suspect(known)


## Hunting him: keeps in mind where he last was, and tells the others.
func _track(dt: float, dist: float, above: float) -> void:
	var h: SliceHero = level.hero
	if group == "boss" or level.world.ring_r > 0.0:
		noticing = true
		lost = 0.0
		known = h.position
		return
	noticing = _notices(dist, above, true) > 0.0
	if noticing:
		lost = 0.0
		known = h.position
		level.trail[group] = [known, level.elapsed]
		return
	lost += dt
	if lost < 0.5:
		known = h.position # he saw which way he went
	var t: Array = level.trail.get(group, [])
	if not t.is_empty() and level.elapsed - t[1] < lost and position.distance_to(t[0]) < 22.0:
		known = t[0]
		lost = level.elapsed - t[1]


## Something stirred over there.
func suspect(at: Vector3) -> void:
	known = at
	aware = maxf(aware, SliceSenses.SUSPECT + 0.02)
	_quiet_t = 0.0
	if state != "suspect":
		_set_state("suspect")
		level.on_suspects(self)
	elif st_t > 0.9:
		st_t = 0.9 # already on his way: only the place changes
	_look_t = 0.0


func hear(at: Vector3, amount: float) -> void:
	if dead or seized:
		return
	if state == "search":
		if amount > 0.2:
			_tour.push_front(at)
			_look_t = 0.0
		return
	if not calm():
		return
	_quiet_t = 0.0
	# a sound alone never tells him it is Angada
	aware = maxf(aware, minf(aware + amount * (1.4 if wary > 0.0 else 1.0), 0.9))
	if aware >= SliceSenses.SUSPECT:
		suspect(at)


func _go_and_look(dt: float) -> void:
	var to := known - position
	to.y = 0
	if st_t < 0.9:
		play_clip("idle", 0.2)
		turn_towards(to, dt, 5.0)
		return
	if _look_t <= 0.0:
		if to.length() > (1.0 if called else 1.5) and not (st_t > 2.0 and _stuck(dt)) and st_t < 16.0:
			var by := _towards(known)
			turn_towards(by, dt, 6.0)
			position += by * 1.9 * dt
			play_clip("walk", 0.2, 1.3)
			return
		_goal_yaw = facing
	_look_t += dt
	play_clip("idle", 0.25)
	facing = lerp_angle(facing, _goal_yaw + sin(_look_t * 2.0) * 1.1, clampf(dt * 3.5, 0, 1))
	if _look_t > 2.8:
		_look_t = 0.0
		called = false
		if _found_body: # somebody did this, and cannot be far
			_found_body = false
			_begin_search()
			return
		aware = 0.25
		_set_state("return")


## Lost him: looks through the leaves round the place, nearest first.
func _begin_search() -> void:
	_set_state("search")
	aware = 0.6
	_look_t = 0.0
	_tour = level.places_to_search(self, known)
	level.on_search(self)


func _search(dt: float) -> void:
	if st_t > SliceSenses.SEARCH or _tour.is_empty():
		wary = SliceSenses.WARY
		aware = 0.0
		_tour = []
		_set_state("return")
		level.on_gave_up(self)
		return
	var to: Vector3 = _tour[0] - position
	to.y = 0
	if _look_t <= 0.0 and to.length() > 0.9 and not _stuck(dt):
		var by := _towards(_tour[0])
		turn_towards(by, dt, 7.0)
		position += by * 2.7 * dt
		play_clip("walk", 0.2, 1.9)
		return
	if _look_t <= 0.0:
		_goal_yaw = facing
		if level.world.cover_at(position.x, position.z):
			level.rustle(position + Vector3(0, 0.8, 0), 0.5)
	_look_t += dt
	play_clip("idle", 0.2)
	facing = lerp_angle(facing, _goal_yaw + sin(_look_t * 3.0) * 1.2, clampf(dt * 5.0, 0, 1))
	if _look_t > 1.5:
		_look_t = 0.0
		_tour.pop_front()


func _run_to_drum(dt: float) -> void:
	var to: Vector3 = level.drum_of(group) - position
	to.y = 0
	if not level.drum_whole(group) or st_t > 14.0 or st_t > 2.0 and _stuck(dt):
		_set_state("chase")
		return
	var by := _towards(level.drum_of(group))
	turn_towards(by, dt, 9.0)
	if to.length() < 1.5:
		_set_state("drumming")
		return
	position += by * speed * 1.1 * dt
	play_clip("run", 0.2, 1.1 * speed / 4.0)


## Angada fell: back at his post, as if nothing had happened.
func go_home() -> void:
	if state in ["dormant", "emerge"]:
		return
	if _hate_t > 0.0:
		_forgive()
	position = home
	visible = true
	fly = Vector3.ZERO
	_slide = Vector3.ZERO
	_drop_spear()
	_leave_ground_marks()
	stop_action()
	anim.speed_scale = 1.0
	hp = max_hp
	_was_stunned = false
	wary = 0.0
	lost = 0.0
	_tour = []
	_beat_i = 0
	_set_state("guard")
	stand_guard()


## Has he hardly moved for a while, though he wants to?
## Which way to walk to get there: straight, or round what stands between.
func _towards(there: Vector3) -> Vector3:
	var v := (there - position) * Vector3(1, 0, 1)
	var w: SliceWorld = level.world
	w.shy = (calm() or state == "search") and not called
	var open := v.length() < 1.2 or w.open_way(position, there)
	if open:
		w.shy = false
		_way = PackedVector3Array()
		return v.normalized()
	if level.elapsed > _way_t or _way_to.distance_to(there) > 2.0:
		_way = w.way(position, there)
		w.shy = false
		_way_t = level.elapsed + (1.0 if _way.size() > 0 else 2.5) + randf() * 0.3
		_way_to = there
	w.shy = false
	while _way.size() > 0 and Vector2(_way[0].x - position.x, _way[0].z - position.z).length() < 0.5:
		_way.remove_at(0)
	return ((_way[0] - position) * Vector3(1, 0, 1)).normalized() if _way.size() > 0 else v.normalized()


func _stuck(dt: float) -> bool:
	_been_t += dt
	if _been_t < 0.8:
		return false
	var here := position.distance_to(_been_at) < 0.35
	_been_at = position
	_been_t = 0.0
	return here


func _walk_beat(dt: float) -> void:
	if aware > 0.12 and noticing:
		# something caught his eye: he stops and stares
		play_clip("idle", 0.25)
		turn_towards(known - position, dt, 3.0)
		return
	var to: Vector3 = beat[_beat_i] - position
	to.y = 0
	if to.length() < 0.4:
		play_clip("idle", 0.3)
		if st_t > 3.0:
			_beat_i = (_beat_i + 1) % beat.size()
			st_t = 0.0
		return
	st_t = 0.0
	var by := _towards(beat[_beat_i])
	turn_towards(by, dt, 4.0)
	position += by * 1.35 * dt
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
	w.flung = true
	var to: Vector3 = w.walk(position, position + flat, radius, group == "boss").p
	w.flung = false
	if flat.length() > 0.001 and Vector2(to.x - position.x, to.z - position.z).length() < flat.length() * 0.3:
		fly.x *= -0.3
		fly.z *= -0.3
	var y := position.y + fly.y * dt
	var floor_y: float = w.floor_at(Vector3(to.x, position.y, to.z), 0.6, false).y
	if y <= floor_y and fly.y < 0.0:
		y = floor_y
		var hard := -fly.y
		fly = Vector3.ZERO
		SliceFx.burst(level, Vector3(to.x, y + 0.1, to.z), "dust", Vector3.UP, 0.8)
		position = Vector3(to.x, y, to.z)
		_came_down(hard)
		if dead:
			return
	position = Vector3(to.x, y, to.z)
	if state == "launched":
		# turns on his back as he goes up, and stays there
		if anim.current_animation == "Hit_Knockback" and anim.current_animation_position > 0.5 and fly.y > -9.0:
			anim.speed_scale = 0.05
		else:
			anim.speed_scale = 1.0
		action_left = 1.0


## A comrade lies dead here: he goes to look, then searches.
func find_body(p: Vector3) -> void:
	_found_body = true
	called = false
	known = p


## Ripe fruit, and nobody watching. "away": he turns his back to that side.
func eat(_at: Vector3, secs: float, away: Vector3) -> void:
	_set_state("eat")
	_eats = secs
	_goal_yaw = atan2(away.x, away.z)
	aware = 0.0
	stop_action()


## A pot on the head: he sees stars. sure: even somebody big (a blow from right above).
func daze(secs: float, sure := false) -> void:
	if dead or heavy() and not sure or seized or kind == "brute":
		return
	_leave_ground_marks()
	_daze_for = secs
	_set_state("dazed")
	stop_action()
	if stars == null:
		stars = SliceFx.daze(tall())
		add_child(stars)


## The ground gives way under him.
func fall_in(to: Vector3) -> void:
	_leave_ground_marks()
	mercy = 0.0
	_slide = Vector3.ZERO
	_set_state("launched")
	fly = to * 1.5 + Vector3.DOWN * 2.0
	play_action("Hit_Knockback", 1.3, 0.05)
	action_left = 9.0
	_voice("growl1", position, 0.0, 1.3)


## Knocked, thrown or lured into the river: iron and horns do not swim.
func _drown() -> void:
	var top := Vector3(position.x, SliceWorld.WATER, position.z)
	SliceFx.burst(level, top, "water", Vector3.UP, 2.2)
	level.audio.play_at("slam", top, -4.0, 1.3)
	level.noise(top, SliceSenses.SPLASH)
	fly = Vector3.ZERO
	die(Vector3.ZERO)


## Swung up in a net: the net moves him now.
func net_him() -> void:
	_leave_ground_marks()
	if arrow:
		arrow.visible = false
	stop_action()
	anim.speed_scale = 1.0
	fly = Vector3.ZERO
	_slide = Vector3.ZERO
	_set_state("held")
	seized = true
	_voice("growl0", position, 0.0, 1.35)


func out_of_net() -> void:
	seized = false
	aware = 1.0
	known = level.hero.position
	mercy = 0.0
	_set_state("launched")
	fly = Vector3.DOWN
	play_action("Hit_Knockback", 1.3, 0.05)
	action_left = 9.0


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
	if heavy() and effect in ["launch", "down"] and mercy <= 0.0 and state != "stunned" and level.devotion.has("grip") and not look.has("friend"):
		# Vali's grip: seized by the arm, and over his shoulder
		mercy = 4.0
		_leave_ground_marks()
		_set_state("launched")
		fly = away * 5.0 + Vector3.UP * 6.0
		play_action("Hit_Knockback", 1.1, 0.05)
		action_left = 9.0
		_voice("roar", global_position, -8.0, 1.3)
		return
	if heavy() and hp >= max_hp * 0.3 or heavy() and _was_stunned:
		# only what would throw another man makes him stagger
		if (effect != "" or power >= 2.0) and state in ["windup", "chase", "strike"] and mercy <= 0.0:
			mercy = 2.5
			_leave_ground_marks()
			_set_state("recover")
			play_action("Hit_Chest", 1.0, 0.06)
		return
	if state in ["windup", "strike"] and (grave and glanced or effect == "" and power < 1.5 and (grave and level.braced(group) or SliceRanks.steady(self))):
		return # his own blow is on its way, a graze does not stop it
	if grave and mercy > 0.0 and state in ["windup", "strike"] and SliceDifficulty.level > 0 and not look.has("friend"):
		return # thrown a moment ago, he stands firm now: this blow wants a parry or a step aside
	_leave_ground_marks()
	if arrow:
		arrow.visible = false
	facing = atan2(-away.x, -away.z)
	if not grave and effect == "" and power >= 1.8: # the round blow of a combo throws an ordinary one off his feet
		effect = "down"
	if effect in ["launch", "down"] and mercy <= 0.0:
		mercy = SliceRanks.footing(self)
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
	elif hp < max_hp * 0.3 and not _was_stunned and not look.has("friend") and state != "down" and not level.anyone_dazed(self):
		_was_stunned = true
		_set_state("stunned")
		stop_action()
		if stars == null:
			stars = SliceFx.daze(tall())
			add_child(stars)
	elif state in ["windup", "chase", "recover", "leap", "strike", "to_drum", "drumming", "flee"] and power >= 1.0:
		_set_state("recover")
		play_action("Hit_Head" if randf() < 0.5 else "Hit_Chest", 1.5, 0.04)


## Dazed at once, open to a finisher (styles/veera.gd). Never a big one or a friend.
func laid_open() -> void:
	if dead or heavy() or kind == "brute" or look.has("friend"):
		return
	_leave_ground_marks()
	_was_stunned = true
	_set_state("stunned")
	stop_action()
	if stars == null:
		stars = SliceFx.daze(tall())
		add_child(stars)


func _leave_ground_marks() -> void:
	if telegraph and kind != "brute":
		telegraph.queue_free()
		telegraph = null


## effect: "", launch, down, pin. wear: how much it costs Vikata's balance.
func take_hit(amount: float, from: Vector3, power := 1.0, effect := "", wear := 5.0) -> void:
	if get_meta("shade", false): # there is nothing there to strike until light falls on him (extras/shades.gd)
		return
	if dead or state == "dormant" or state == "emerge" or look.has("friend") and level.hushed(self):
		return
	if unaware():
		amount *= 1.5 # caught unawares
		known = from
		rouse()
	if state in ["exposed", "opened"]:
		amount *= 1.7
	elif state in ["pinned", "launched", "down"]:
		amount *= 1.25
	if group != "boss" and SliceRanks.shielded(self, from, power, effect, wear):
		_vexed = 4.0
		return
	amount *= SliceRanks.through(self) / SliceRanks.more(self, "many_endure")
	if ward_on:
		SliceRanks.drop_ward(self)
	if slower > 0.0: # he teaches the parry: he does not fall before he has struck
		amount = clampf(amount, 0.0, maxf(0.0, hp - max_hp * 0.4))
	hp -= amount
	hits_taken += 1
	_vexed = 4.0
	_claw_t = -1.0
	last_hit = Time.get_ticks_msec() / 1000.0
	flash(1.0)
	var push := global_position - from
	push.y = 0
	var kb := 0.68 * power if not heavy() else (0.08 if kind == "brute" else 0.18) * power
	if push.length() > 0.01 and state != "launched" and not (state in ["windup", "strike"] and SliceRanks.steady(self)): # whoever strikes on is not pushed out of reach
		_slide = push.normalized() * minf(kb, 1.6) * 9.0
	if hp > 0.0 and slower <= 0.0:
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
			_voice("roar", global_position, -4.0, 1.2)
			level.hud.toast("Vikata loses his footing! Strike now")
	if hp <= 0.0 and look.has("friend"):
		return _yields()
	if hp <= 0.0 and not level.devotion.begs(self):
		die(push, "hurl" if power >= (1.8 if grave else 1.4) and not heavy() else "")


## A friend in a bout of practice: he drops on one knee, laughs, gets up, and is off into the trees.
func _yields() -> void:
	dead = true
	if telegraph:
		telegraph.queue_free()
	_set_state("dead")
	fly = Vector3.ZERO
	stop_action()
	anim.speed_scale = 1.0
	flash(0.0)
	var to: Vector3 = level.hero.global_position - global_position
	facing = atan2(to.x, to.z)
	rotation.y = facing
	play_clip("Fixing_Kneeling", 0.25, 0.35)
	SliceFx.burst(level, global_position + Vector3(0, 0.3, 0), "dust", Vector3.UP, 0.8)
	var line: String = look.friend[randi() % look.friend.size()]
	if look.has("name"):
		level.hud.say(look.name, line, 3.5)
	else:
		level.hud.toast(line)
	level.audio.play("bell", -8.0)
	level.demons.erase(self)
	died.emit(self)
	var tw := create_tween()
	tw.tween_interval(1.9)
	tw.tween_callback(func(): play_clip("Idle_FoldArms", 0.4))
	tw.tween_interval(1.8)
	tw.tween_callback(func(): play_clip("NinjaJump_Idle", 0.1))
	tw.tween_property(self, "position", position + Vector3(0, 11, 12), 1.0).set_ease(Tween.EASE_IN)
	tw.tween_callback(queue_free)


func _check_phases() -> void:
	var f := hp / max_hp
	if not enraged and f < 0.5:
		enraged = true
		level.hud.toast("Vikata is enraged")
		_voice("roar", global_position, 0.0, 0.85)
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
	pouncing = false
	if ward_on:
		SliceRanks.drop_ward(self)
	if kind == "captain":
		SliceRanks.captain_fell(self)
	if arrow:
		arrow.visible = false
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
	elif how == "back": # let down on his back
		play_action("Death01", 1.4, 0.2)
		anim.seek(0.4, true)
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
		if manner != "" and not self is SliceBoss and level.hero.position.distance_to(position) < 29.0: # his own weight does the rest (_give_way)
			play_action("Own_Fall_%d" % (1 + randi() % 2), 1.0, 0.05)
		else:
			play_action(["Death01", "Death_B", "Death01"][randi() % 3], 1.5, 0.05) # Death_C rolls over with the legs in the air
		fly = away * 3.0 + Vector3.UP * 2.0 if grave else away * 5.0 + Vector3.UP * 3.0
	action_left = 9.0
	quiet = how in ["limp", "back"]
	if eye_light:
		eye_light.queue_free()
		eye_light = null
	level.on_demon_died(self, push)
	died.emit(self)
