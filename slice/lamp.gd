class_name SliceLamp
extends Node3D
## A diya on a small stone shrine by the trail. Lit, it heals him, fills his
## salves, saves the journey, and is where he wakes after a fall.

const REACH := 2.3

var lv: SliceLevel
var id := ""
var title := ""
var at := Vector3.ZERO
var lit := false
var great := false ## the big shrine, which the level builds itself
var flame: Node3D


## line: {id, name, at: where it stands, wake: where he wakes, great}. Never
## rename an id: saves use it.
func setup(level: SliceLevel, line: Dictionary) -> void:
	lv = level
	id = line.id
	title = line.name
	name = "Lamp_" + id
	great = line.get("great", false)
	position = lv.ground(line.at)
	at = lv.ground(line.wake)
	if great:
		flame = lv.shrine_flame
	else:
		_build()


func reach(p: Vector3) -> bool:
	return p.distance_to(position) < (4.2 if great else REACH)


## Is there anything for him to do here now? A lamp with nothing to give must
## not take the button from what lies beside it.
func wanted(h: SliceHero) -> bool:
	if not lit:
		return true
	if h.hp >= h.max_hp and h.bhakti >= h.max_bhakti and h.salves >= h.max_salves and lv.checkpoint.is_equal_approx(at):
		return false
	return not _chased(h)


## What he can do here, shown on the screen; and does it.
func offer(h: SliceHero) -> void:
	if not wanted(h):
		return
	lv.tip = "[s_interact]  Rest at the diya" if lit else "[s_interact]  Light the diya"
	if Input.is_action_just_pressed("s_interact") and h.input_enabled:
		if lit:
			rest(h)
		else:
			awaken(h)


func _chased(h: SliceHero) -> bool:
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and not d.unaware() and d.position.distance_to(h.position) < 14.0:
			return true
	return false


## His hands stay in his lap: he sits down before the dark diya, is still, and his devotion lights it (meditation.gd).
## The journey is safe from the first moment; if he cannot sit, or breaks off, it lights at once.
func awaken(h: SliceHero) -> void:
	var calm := lv.devotion.calm
	if calm.why_not(h) != "":
		kindle()
		return
	lv.checkpoint = at
	var to := (position - h.position) * Vector3(1, 0, 1)
	if to.length() > 0.1:
		h.facing = atan2(to.x, to.z)
	calm.sit(h, self)


## Where its flame stands.
func wick() -> Vector3:
	return position + Vector3(0, 0.5 if great else 1.0, 0)


## He lights it, or finds it burning when the journey goes on (quiet).
func kindle(quiet := false) -> void:
	if lit:
		return
	lit = true
	if great:
		var f := SliceFx.fire(0.35)
		var l := f.get_child(f.get_child_count() - 1) as FlickerLight
		if l:
			l.light_color = Color(1.0, 0.72, 0.35)
			l.base_energy = 4.5
			l.omni_range = 12.0
			l.shadow_enabled = true
		flame.add_child(f)
		for cup in flame.get_children(): # and from it the little lamps on the arms
			if cup.name.begins_with("Cup"):
				_small_flame(cup, 0.62)
		lv.shrine_lit = true
	else:
		_small_flame()
	if quiet:
		return
	var h := lv.hero
	SliceFx.burst(lv, position + Vector3(0, 0.5 if great else 1.0, 0), "gold", Vector3.UP, 1.6 if great else 1.0)
	lv.audio.play("ignite", -4.0)
	lv.audio.play("bell", -2.0, 0.0)
	lv.audio.score.om(position)
	SliceGoldenSign.lamp(self)
	h.bhakti = h.max_bhakti if great else minf(h.max_bhakti, h.bhakti + 25.0)
	lv.devotion.deed("lamp", id)
	h.hp = h.max_hp # the first light heals at once; then he sits down before it
	_restore(h)
	lv.hud.toast("%s. You will wake here if you fall" % title)


func rest(h: SliceHero) -> void:
	lv.audio.play("bell", -8.0, 0.0)
	lv.audio.score.om(position)
	_restore(h)


## He sits down before it: health and focus fill as he sits (devotion/meditation.gd),
## the salves at once, and the journey is saved here.
func _restore(h: SliceHero) -> void:
	h.salves = h.max_salves
	lv.checkpoint = at
	var to := (position - h.position) * Vector3(1, 0, 1)
	if lv.devotion.calm.why_not(h) != "":
		h.hp = h.max_hp # he cannot sit just now: nothing is kept from him
		return
	if to.length() > 0.1:
		h.facing = atan2(to.x, to.z)
	lv.devotion.calm.sit(h, self)


const FLAME := """
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
void vertex() { // turns to the camera, but stands upright
	vec3 side = normalize(cross(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[2].xyz));
	vec3 up = normalize(mix(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[1].xyz, 0.5));
	vec3 foot = MODEL_MATRIX[3].xyz;
	float t = TIME + foot.x;
	float lean = (sin(t * 5.1) * 0.5 + sin(t * 8.7) * 0.3) * 0.05 * (1.0 - UV.y);
	float tall = 1.0 + sin(t * 11.0) * 0.06 + sin(t * 6.3) * 0.05;
	vec3 w = foot + side * (VERTEX.x + lean) + up * VERTEX.y * tall;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
}
void fragment() {
	float y = 1.0 - UV.y;
	float x = abs(UV.x - 0.5) * 2.0;
	float wide = 0.62 * pow(sin(3.14159 * pow(clamp(y, 0.0, 1.0), 0.55)), 0.9) * (1.0 - y * 0.35); // a drop
	float a = smoothstep(wide, wide * 0.55, x) * step(0.001, wide);
	float heart = smoothstep(wide * 0.75, 0.0, x) * smoothstep(0.85, 0.1, y);
	ALBEDO = mix(vec3(1.0, 0.24, 0.02), vec3(1.0, 0.78, 0.28), heart) * 1.25;
	ALPHA = a * 0.95;
}
"""


static var _burns: Shader

## What a wick's flame is painted with: one for all of them, so that it is prepared only once.
static func burning() -> ShaderMaterial:
	if _burns == null:
		_burns = Shader.new()
		_burns.code = FLAME
	var mat := ShaderMaterial.new()
	mat.shader = _burns
	return mat


## A wick's flame: a drop of orange with a yellow heart, that leans and trembles.
func _small_flame(on := flame, size := 1.0) -> void:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(0.3, 0.48) * size
	q.center_offset = Vector3(0, 0.2 * size, 0)
	m.mesh = q
	m.material_override = burning()
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	m.extra_cull_margin = 1.0
	on.add_child(m)
	if on != flame: # one of many: the great flame gives the light
		return
	var l := FlickerLight.new()
	l.light_color = Color(1.0, 0.62, 0.28)
	l.base_energy = 1.5
	l.omni_range = 6.0
	l.position.y = 0.7
	flame.add_child(l)


## In the light of a lamp that burns no guard notices him, so that he never
## wakes in front of drawn swords. It ends when he strikes or walks on.
func shelters(h: SliceHero) -> bool:
	return lit and h.position.distance_to(at) < 2.6 and not h.attacking()


# ------------------------------------------------------------------ the small shrine
func _build() -> void:
	var stone := StandardMaterial3D.new()
	stone.albedo_texture = lv._tex("rocky_trail/rocky_trail_diff_1k.jpg")
	stone.albedo_color = Color(0.74, 0.65, 0.53)
	stone.uv1_triplanar = true
	stone.uv1_scale = Vector3(0.7, 0.7, 0.7)
	stone.roughness = 0.92
	var y := -0.25
	for s in [[1.7, 0.45], [1.25, 0.2], [0.5, 0.62], [0.8, 0.13]]: # two steps, a post, the slab the lamp stands on
		var m := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(s[0], s[1], s[0])
		m.mesh = box
		m.material_override = stone
		m.position.y = y + s[1] * 0.5
		add_child(m)
		y += s[1]
	var face := atan2(at.x - position.x, at.z - position.z)
	rotation.y = face
	lv.world.add_box(Vector2(position.x, position.z), Vector2(0.85, 0.85), face, position.y - 0.3, position.y + 0.2)
	lv.world.add_box(Vector2(position.x, position.z), Vector2(0.4, 0.4), face, position.y, position.y + y)
	var brass := StandardMaterial3D.new()
	brass.albedo_color = Color(0.95, 0.66, 0.25)
	brass.metallic = 0.7
	brass.roughness = 0.35
	for c in [[0.13, 0.17, 0.05, 0.025], [0.27, 0.12, 0.11, 0.105]]: # a broad open bowl on a foot
		var b := MeshInstance3D.new()
		var cy := CylinderMesh.new()
		cy.top_radius = c[0]
		cy.bottom_radius = c[1]
		cy.height = c[2]
		b.mesh = cy
		b.material_override = brass
		b.position.y = y + c[3]
		add_child(b)
	flame = Node3D.new()
	flame.position.y = y + 0.17
	add_child(flame)
	_garland(Vector3(0, y - 0.05, 0), 0.43, 14, 0.07)
	# marigolds laid on the step
	for i in 7:
		var a := -0.9 + i * 0.3
		_bloom(Vector3(sin(a) * 0.5, 0.44, cos(a) * 0.5), 0.06, i)


func _garland(c: Vector3, half: float, n: int, dip: float) -> void:
	for i in n * 4:
		var k := float(i) / n
		var side := int(k)
		var u := k - side
		var p := Vector2(lerpf(-half, half, u), half).rotated(-PI * 0.5 * side)
		_bloom(c + Vector3(p.x, -sin(u * PI) * dip * 2.4, p.y), 0.05, i)


static var _petal: SphereMesh
static var _gold: Array = []


func _bloom(p: Vector3, r: float, i: int) -> void:
	bloom(self, p, r, i)


## A marigold, orange or yellow.
static func bloom(to: Node3D, p: Vector3, r: float, i: int) -> void:
	if _petal == null:
		_petal = SphereMesh.new()
		_petal.radius = 1.0
		_petal.height = 1.5
		_petal.radial_segments = 8
		_petal.rings = 4
		for c in [Color(0.95, 0.42, 0.03), Color(0.98, 0.66, 0.06)]:
			var m := StandardMaterial3D.new()
			m.albedo_color = c
			m.roughness = 0.85
			_gold.append(m)
	var b := MeshInstance3D.new()
	b.mesh = _petal
	b.material_override = _gold[i % 2]
	b.scale = Vector3.ONE * r
	b.position = p
	b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	to.add_child(b)
