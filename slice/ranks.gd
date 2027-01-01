class_name SliceRanks
extends RefCounted
## Ordinary enemies: how strong they are in which chapter, how many strike at once, who comes
## with whom, and what the special ones do (shield bearer, captain, stalker, sorcerer's ward).
## Each kind wants another answer:
##   warrior  parry, sometimes twice        scout    parry throws him on his back
##   shield   parry, two heavy blows, or strike him from behind
##   captain  three blows running; while he lives more strike at once, and faster. He falls: they falter
##   stalker  leaps at a mark on the ground: step aside, then strike him while he is stuck
##   archer   strike the arrow back         sorcerer his ward protects one of them: strike him first
##   brute    his slam cannot be parried, his swing hits his neighbour
## A level may set "tier" (0 first chapter, 1 last) and "mix": false (exactly the kinds it names).

const SHIELD_HOLDS := 2 ## heavy blows
const WARD := 0.25 ## what gets through a sorcerer's ward


## 0 at the beginning of the game, 1 in the last battle.
static func tier(lv: SliceLevel) -> float:
	if lv.has_meta("tier"):
		return lv.get_meta("tier")
	var t := 0.3 # a level of one's own
	if lv.playground:
		t = 0.0
	elif lv.plan.id in ["prologue", "mango_groves"]: # the old first levels: in no chapter now, the checks still stand on them as chapter one
		t = 0.0
	elif lv.plan.d.has("tier"):
		t = clampf(float(lv.plan.d.tier), 0.0, 1.0)
	else:
		for l in SliceCampaign.all():
			if l.id == lv.plan.root():
				t = clampf((l.chapter - 1) / 9.0, 0.0, 1.0)
	lv.set_meta("tier", t)
	return t


## How many may strike at Angada at the same time.
static func at_once(lv: SliceLevel, g: String) -> int:
	var n := 2 + int(tier(lv) >= 0.2) + int(tier(lv) >= 0.75)
	if led(lv, g):
		n += 1
	return clampi(n + [-1, 0, 1][SliceDifficulty.level], 2, 5)


## Two blows never begin in the same moment: each can be read, and parried, for itself.
static func apart() -> float:
	return [0.6, 0.34, 0.2][SliceDifficulty.level]


static func led(lv: SliceLevel, g: String) -> bool:
	return lv.demons.any(func(d): return is_instance_valid(d) and d.kind == "captain" and d.group == g and not d.dead and d.visible and not d.unaware())


## Who really comes when a level only says "warrior" or "scout".
static func mixed(lv: SliceLevel, kind: String, p: Vector3, g: String) -> String:
	if g == "boss" or lv.playground or not lv.plan.d.get("mix", true) or not kind in ["grunt", "scout"] or SliceRakshasa.old:
		return kind
	var t := tier(lv)
	var dice := absf(fmod(sin(p.x * 12.9898 + p.z * 78.233) * 43758.5453, 1.0)) # the same one again after a fall
	if kind == "grunt":
		if t >= 0.3 and dice < 0.08 + 0.05 * t and not led(lv, g):
			return "captain"
		if t >= 0.1 and dice > 0.8 - 0.12 * t:
			return "shield"
	elif t >= 0.2 and dice < 0.2 + 0.25 * t:
		return "stalker"
	return kind


static func strengthen(d: SliceDemon) -> void:
	if d.look.has("friend"):
		return
	var t := tier(d.level)
	d.max_hp *= lerpf(1.6, 2.0, t)
	d.hp = d.max_hp
	d.dmg *= lerpf(1.1, 1.45, t)


## How fast he is ready again.
static func pause(d: SliceDemon) -> float:
	return lerpf(0.7, 0.6, tier(d.level)) * (0.75 if led(d.level, d.group) and d.kind != "captain" else 1.0)


## Once his weapon is on its way a light blow does not stop him: that wants a parry, a step
## aside or a heavy blow. On Easy it does.
static func steady(d: SliceDemon) -> bool:
	return SliceDifficulty.level > 0 and d.kind != "ghoul" and (d.state == "strike" or d.st_t > d._windup() * 0.4)


# ------------------------------------------------------------------ shield
## True: the shield took it.
static func shielded(d: SliceDemon, from: Vector3, power: float, effect: String, wear: float) -> bool:
	if not d.look.has("shields") or d.shield_left <= 0 or d.unaware() or d.state in ["opened", "stunned", "pinned", "launched", "down", "exposed", "dazed", "held", "emerge"]:
		return false
	var to := (from - d.global_position) * Vector3(1, 0, 1)
	if to.length() > 0.1 and rad_to_deg(d.forward().angle_to(to)) > 78.0:
		return false
	var lv: SliceLevel = d.level
	var at := d.global_position + d.forward() * 0.6 + Vector3(0, 1.2, 0)
	lv.spark(at, 1.0)
	lv.audio.play_at("hit0", at, 0.0, 1.5)
	if wear >= 14.0 or power >= 1.8 or effect in ["launch", "down"]:
		d.shield_left -= 1
	d._slide = -to.normalized() * (3.0 if d.shield_left > 0 else 6.0)
	if d.shield_left > 0:
		if d.anim.has_animation("Shield_Jolt") and not d.state in ["windup", "strike"]:
			d.play_action("Shield_Jolt", 1.0, 0.03)
		_say(lv, "shield", "His shield takes it. Parry him, get behind him, or strike hard")
		return true
	var w: Node3D = d.arms.get("L")
	if is_instance_valid(w):
		w.visible = false
	SliceBits.of(lv).throw("shard", 26, at, {"spread": 90.0, "speed": [2.0, 6.0], "fall": 14.0, "life": [0.6, 1.2], "size": [0.08, 0.26], "spin": 3.0, "colours": [Color(0.25, 0.16, 0.1), Color(0.5, 0.36, 0.2)]})
	d._leave_ground_marks()
	d._set_state("opened")
	d.play_action("Boss_Reel", 1.5, 0.03)
	return true


static func _say(lv: SliceLevel, what: String, words: String) -> void:
	if not lv.has_meta("said_" + what):
		lv.set_meta("said_" + what, true)
		lv.hud.toast(words)


# ------------------------------------------------------------------ captain
static func captain_fell(d: SliceDemon) -> void:
	var shaken := 0
	for o in d.level.demons:
		if is_instance_valid(o) and o != d and not o.dead and o.group == d.group and o.kind != "captain" and not o.unaware() and o.state in ["chase", "recover", "windup"] and o.position.distance_to(d.position) < 16.0:
			o.daze(1.7)
			o.cd = 1.2
			shaken += 1
	if shaken > 0:
		_say(d.level, "captain", "Their captain has fallen, and they falter. Strike!")


# ------------------------------------------------------------------ stalker
## He crouches, a mark lies where he will come down, and he leaps.
static func may_pounce(d: SliceDemon, dist: float) -> bool:
	return d.look.has("leaps") and d.cd <= 0.0 and dist > 3.0 and dist < 9.0 and d.leap_cd <= 0.0 and d.level.attackers() < d.level.at_once(d.group)


static func crouch(d: SliceDemon) -> void:
	d.move_name = "pounce"
	var h: SliceHero = d.level.hero
	d.target_pos = d.level.world.collide(h.position + h.vel * Vector3(1, 0, 1) * 0.35, 0.5).p
	d.target_pos.y = d.level.world.floor_at(d.target_pos + Vector3(0, 0.6, 0), 0.0, false).y
	d._set_state("windup")
	d._attack_clip("NinjaJump_Start" if d.anim.has_animation("NinjaJump_Start") else "Leap_Up")
	d.telegraph = SliceMark.new()
	d.level.add_child(d.telegraph)
	d.telegraph.lay(d.level, "ring", d.target_pos, 0.0, {"far": 1.7})


static func lands(d: SliceDemon) -> void:
	if not d.pouncing:
		return
	d.pouncing = false
	d._leave_ground_marks()
	var lv: SliceLevel = d.level
	lv.audio.play_at("swing0", d.position, -2.0, 0.9)
	SliceFx.burst(lv, d.position + Vector3(0, 0.1, 0), "dust", Vector3.UP, 0.9)
	if lv.hero.position.distance_to(d.position) < 1.9:
		lv.hero.take_hit(d.dmg * 1.5, d.position)
	d.tired = true
	d.cd = 1.6
	d._set_state("recover")
	d.play_action("Boss_Stuck" if d.anim.has_animation("Boss_Stuck") else "Hit_Chest", 1.4, 0.06)


# ------------------------------------------------------------------ sorcerer
## Every frame of a sorcerer who has seen Angada.
static func ward(d: SliceDemon, dt: float) -> void:
	if tier(d.level) < 0.3 or not d.look.has("wards"):
		return
	d.ward_cd = maxf(0.0, d.ward_cd - dt)
	var one := d.ward_on
	if one != null and (not is_instance_valid(one) or one.dead or one.position.distance_to(d.position) > 15.0 or not d.visible):
		drop_ward(d)
		one = null
	if one == null:
		if d.ward_cd > 0.0:
			return
		var far := 13.0
		for o in d.level.demons:
			if is_instance_valid(o) and o != d and not o.dead and o.visible and o.melee() and o.group == d.group and o.warded_by == null and not o.unaware() and not o.state in ["dormant", "emerge"] and o.position.distance_to(d.position) < far:
				far = o.position.distance_to(d.position)
				one = o
		if one == null:
			d.ward_cd = 0.6
			return
		d.ward_on = one
		one.warded_by = d
		SliceBits.of(d.level).wave(one.position + Vector3(0, 0.15, 0), 1.6, Color(1.6, 0.5, 2.6), 0.5, true, 0.9)
		d.level.audio.play_at("ward", one.position, -6.0, 1.3)
	# a thread of light runs from his staff to the one he holds, and a veil lies round that one
	var from := d.position + d.forward() * 0.5 + Vector3(0, 2.0, 0)
	var to := one.position + Vector3(0, one.tall() * 0.6, 0)
	if not is_instance_valid(d.ward_line):
		d.ward_line = _line(false)
		d.add_child(d.ward_line)
		d.ward_veil = _line(true)
		d.add_child(d.ward_veil)
	var way := to - from
	var side := way.cross(Vector3.UP).normalized()
	d.ward_line.global_transform = Transform3D(Basis(side, way, side.cross(way).normalized()), (from + to) * 0.5)
	d.ward_veil.global_transform = Transform3D(Basis.IDENTITY.scaled(Vector3(one.radius * 1.9, one.tall() * 0.56, one.radius * 1.9)), one.position + Vector3(0, one.tall() * 0.5, 0))
	if fmod(d.level.elapsed, 0.2) < dt:
		SliceBits.of(d.level).throw("glow", 4, one.position + Vector3(0, 0.2, 0), {"spread": 20.0, "speed": [0.8, 1.6], "round": 0.6, "fall": -0.6, "life": [0.5, 0.9], "size": [0.05, 0.09], "colours": [Color(1.9, 0.6, 2.8)]})


const LIGHT := """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled;
uniform bool veil = false;
void fragment() {
	float edge = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float runs = 0.55 + 0.45 * sin(UV.y * 26.0 + TIME * 14.0);
	vec3 c = vec3(0.62, 0.2, 1.0);
	ALBEDO = veil ? c * pow(1.0 - edge, 2.2) * (0.75 + 0.25 * runs) * 1.5 : mix(c, vec3(1.0, 0.8, 1.0), edge * edge) * edge * (0.6 + runs * 0.9);
}
"""
static var _light: Shader


static func _line(veil: bool) -> MeshInstance3D:
	if _light == null:
		_light = Shader.new()
		_light.code = LIGHT
	var o := MeshInstance3D.new()
	if veil:
		var s := SphereMesh.new()
		s.radius = 1.0
		s.height = 2.0
		s.radial_segments = 20
		s.rings = 10
		o.mesh = s
	else:
		var c := CylinderMesh.new()
		c.top_radius = 0.055
		c.bottom_radius = 0.055
		c.height = 1.0
		c.radial_segments = 8
		c.cap_top = false
		c.cap_bottom = false
		o.mesh = c
	var m := ShaderMaterial.new()
	m.shader = _light
	m.set_shader_parameter("veil", veil)
	o.material_override = m
	o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return o


static func drop_ward(d: SliceDemon) -> void:
	if is_instance_valid(d.ward_on):
		d.ward_on.warded_by = null
	d.ward_on = null
	for o in [d.ward_line, d.ward_veil]:
		if is_instance_valid(o):
			o.queue_free()
	d.ward_line = null
	d.ward_veil = null
	d.ward_cd = 5.0


## What gets through to him.
static func through(d: SliceDemon) -> float:
	if d.warded_by == null:
		return 1.0
	if not is_instance_valid(d.warded_by) or d.warded_by.dead:
		d.warded_by = null
		return 1.0
	_say(d.level, "ward", "A sorcerer holds a ward over him. Strike the sorcerer first")
	return WARD
