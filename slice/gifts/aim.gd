class_name SliceAim
extends Node3D
## What he sees while he aims a god's power: the ground it will cover, everyone
## it will touch, how far he may reach, and a mouse pointer of its own. Gold (the
## god's own colour) is what will happen; grey means: not there.
## It only shows. What a power does, and to whom, stands in powers.gd.

const GROUND := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D noise_tex : repeat_enable;
uniform vec4 col : source_color = vec4(1.0, 0.75, 0.3, 1.0);
uniform int shape = 0;      // 0 ring, 1 fan, 2 lane
uniform float far = 4.0;
uniform float half_arc = 1.5;
uniform float wide = 2.0;
uniform float turn = 0.0;
uniform float bad = 0.0;    // 1: it cannot be done here
uniform float shown = 1.0;
void fragment() {
	float c = cos(turn);
	float s = sin(turn);
	vec2 p = vec2(UV.x * c - UV.y * s, UV.x * s + UV.y * c); // y runs ahead
	float r = length(p);
	float in_by;
	float along;
	float round_ = atan(p.x, p.y);
	if (shape == 2) {
		in_by = min(wide * 0.5 - abs(p.x), min(p.y, far - p.y));
		along = p.y;
	} else {
		in_by = far - r;
		along = r;
		if (shape == 1) in_by = min(in_by, (half_arc - abs(round_)) * r);
	}
	float inside = smoothstep(0.0, 0.04, in_by);
	float rim = inside * (1.0 - smoothstep(0.07, 0.13, in_by));
	float inner = smoothstep(0.24, 0.27, in_by) * (1.0 - smoothstep(0.29, 0.33, in_by));
	// a wreath of petals inside the rim, turning slowly; along a lane they run ahead
	float beat = shape == 2 ? fract((p.y - TIME * 2.4) / 1.4) : fract(round_ / 6.28318 * floor(far * 5.0) + TIME * 0.12);
	float petal = shape == 0 ? smoothstep(0.62, 0.40, abs(beat - 0.5) * 2.0 + smoothstep(0.33, 0.75, in_by)) * smoothstep(0.30, 0.36, in_by) : 0.0;
	// waves of light run the way the power will go
	float go = fract(along / 2.6 - TIME * 0.9);
	float wave = smoothstep(0.55, 1.0, go) * inside;
	float arrow = 0.0;
	if (shape == 2) {
		float tip = fract((p.y + abs(p.x) * 0.9 - TIME * 2.6) / 1.9);
		arrow = smoothstep(0.78, 0.86, tip) * (1.0 - smoothstep(0.93, 1.0, tip)) * inside * smoothstep(wide * 0.5, wide * 0.3, abs(p.x));
	}
	float grain = texture(noise_tex, UV * 0.31 + vec2(TIME * 0.02)).r;
	float lit = clamp(rim + inner * 0.7 + petal * 0.55 + arrow * 0.6, 0.0, 1.0);
	float soft = inside * (0.16 + 0.10 * grain + 0.18 * wave);
	vec3 tone = mix(col.rgb, vec3(0.42, 0.42, 0.44), bad);
	ALBEDO = mix(tone * 0.75, tone * 1.25 + vec3(0.12), lit);
	ALPHA = clamp(lit * 0.95 + soft, 0.0, 1.0) * shown * mix(1.0, 0.7, bad);
}
"""

const LINE := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform vec4 col : source_color = vec4(1.0, 0.75, 0.3, 1.0);
uniform float dash = 0.0; // metres of one dash; 0: a whole line
uniform float strong = 1.0;
void fragment() {
	float side = 1.0 - abs(UV.y * 2.0 - 1.0);
	float on = dash > 0.0 ? smoothstep(0.42, 0.5, fract(UV.x / dash - TIME * 1.6)) : 1.0;
	ALBEDO = mix(col.rgb, vec3(1.0), 0.2 * side) * 1.25;
	ALPHA = smoothstep(0.0, 0.5, side) * on * strong * col.a;
}
"""

static var _shaders := {}
static var _cursors := {}

var lv: SliceLevel
var on := false
var id := ""
var spot := Vector3.ZERO ## where it will happen
var dir := Vector3.FORWARD ## from him to there
var ok := true ## can it be done here?
var prey: Array = [] ## whom it will touch
var fixed := Vector3.INF ## a check may point for him
var _area: MeshInstance3D
var _area_at := Vector3.INF
var _area_far := 0.0
var _reach: MeshInstance3D
var _reach_at := Vector3.INF
var _reach_r := 0.0
var _line: MeshInstance3D
var _rings: Array[MeshInstance3D] = []
var _shown_as := ""


func setup(level: SliceLevel) -> void:
	lv = level
	top_level = true
	_area = _node(_paint(GROUND))
	_area.material_override.set_shader_parameter("noise_tex", SliceRakshasa.noise())
	_reach = _node(_paint(LINE))
	_reach.material_override.set_shader_parameter("strong", 0.55)
	_line = _node(_paint(LINE))
	_line.material_override.set_shader_parameter("dash", 0.9)
	hide_all()


static func _paint(code: String) -> ShaderMaterial:
	if not _shaders.has(code):
		var s := Shader.new()
		s.code = code
		_shaders[code] = s
	var m := ShaderMaterial.new()
	m.shader = _shaders[code]
	return m


func _node(m: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.material_override = m
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.set_meta("dressed", true)
	n.extra_cull_margin = 40.0
	add_child(n)
	return n


func hide_all() -> void:
	_area.visible = false
	_reach.visible = false
	_line.visible = false
	for r in _rings:
		r.visible = false


func start(what: String) -> void:
	on = true
	id = what
	_area_at = Vector3.INF
	_reach_at = Vector3.INF


func stop() -> void:
	on = false
	prey = []
	hide_all()
	_pointer(false)


# ------------------------------------------------------------------ where he points
## The place on the ground (or on a block, or on the water) under the mouse.
func ground_point() -> Vector3:
	if fixed != Vector3.INF:
		return fixed
	var h := lv.hero
	if lv.gifts.pad.pointing():
		return lv.gifts.pad.ground(on_top)
	if lv.using_pad or lv.cam == null:
		var a := lv.aim_point() - h.position
		a.y = 0.0
		return on_top(h.position + (a.normalized() if a.length() > 0.1 else h.forward()) * 7.0)
	var mp := lv.get_viewport().get_mouse_position()
	var o := lv.cam.project_ray_origin(mp)
	var d := lv.cam.project_ray_normal(mp)
	var on_wall := lv.views.pointed(o, d)
	if on_wall != Vector3.INF: # seen from the side: the ground under the pointer
		return Vector3(on_wall.x, maxf(lv.world.floor_at(on_wall + Vector3(0, 0.5, 0), 0.5, false).y, maxf(SliceCountry.WATER, gap(on_wall))), on_wall.z)
	if lv.views.now.get("look", "") == "wall": # on ledges one above the other: what lies under the pointer, and a bowl nearly under it
		return _on_a_wall(o, d, mp)
	if d.y > -0.05:
		return on_top(h.position + h.forward() * 7.0)
	var y := h.position.y
	var p := h.position
	for i in 5: # down to the height of what lies there, a little nearer each time
		p = o + d * ((y - o.y) / d.y)
		y = on_top(p).y
	return Vector3(p.x, y, p.z)


const NEAR := 46.0 ## pixels at 1080 lines

func _on_a_wall(o: Vector3, d: Vector3, mp: Vector2) -> Vector3:
	var least := NEAR * lv.get_viewport().get_visible_rect().size.y / 1080.0
	var best := Vector3.INF
	for x in lv.extras:
		for q: Vector3 in x.gift_spots(id):
			var off := lv.cam.unproject_position(q).distance_to(mp)
			if off < least and not lv.cam.is_position_behind(q):
				least = off
				best = q
	if best != Vector3.INF:
		return best
	var k := 2.0
	while k < 90.0:
		var p := o + d * k
		if p.y <= lv.height_at(p.x, p.z):
			return Vector3(p.x, lv.height_at(p.x, p.z), p.z)
		k += 0.25
	return on_top(lv.hero.position + lv.hero.forward() * 7.0)


## The top of whatever is there: land, stone or water.
func on_top(p: Vector3) -> Vector3:
	var y: float = lv.world.floor_at(Vector3(p.x, lv.hero.position.y + 1.0, p.z), 4.0, false).y
	return Vector3(p.x, maxf(maxf(y, SliceCountry.WATER), gap(p)), p.z)


## Over a gap of a broken road a stone is meant to stand level with the road (extra.gd stone_level).
func gap(p: Vector3) -> float:
	var y := -INF
	if id == "vishvakarma":
		for x in lv.extras:
			y = maxf(y, x.stone_level(p))
	return y


## Points anew: never farther than `far`, never nearer than `near`.
func point(far: float, near := 0.0) -> void:
	var h := lv.hero
	var p := ground_point()
	var to := (p - h.position) * Vector3(1, 0, 1)
	dir = to.normalized() if to.length() > 0.2 else h.forward()
	if to.length() > far or to.length() < near:
		p = on_top(h.position + dir * clampf(to.length(), near, far))
	spot = p


# ------------------------------------------------------------------ what is drawn
func colour(c: Color) -> void:
	for n in [_area, _reach, _line]:
		n.material_override.set_shader_parameter("col", c)


func area(shape: String, at: Vector3, size: Dictionary, way := Vector3.BACK) -> void:
	var m: ShaderMaterial = _area.material_override
	_area.visible = true
	m.set_shader_parameter("shape", ["ring", "fan", "lane"].find(shape))
	m.set_shader_parameter("far", size.far)
	m.set_shader_parameter("half_arc", deg_to_rad(size.get("arc", 360.0)) * 0.5)
	m.set_shader_parameter("wide", size.get("wide", 1.0))
	m.set_shader_parameter("turn", atan2(way.x, way.z))
	m.set_shader_parameter("bad", 0.0 if ok else 1.0)
	if at.distance_to(_area_at) > 0.1 or absf(size.far - _area_far) > 0.05:
		_area_at = at
		_area_far = size.far
		_area.global_position = Vector3(at.x, 0, at.z)
		_area.mesh = _drape(at, size.far + 0.2)


## Laid over the land and over the water.
func _drape(at: Vector3, r: float) -> ArrayMesh:
	var n := clampi(int(r * 5.0), 14, 40)
	var st := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	for j in n + 1:
		for i in n + 1:
			var x := lerpf(-r, r, float(i) / n)
			var z := lerpf(-r, r, float(j) / n)
			st.append(Vector3(x, maxf(lv.height_at(at.x + x, at.z + z), SliceCountry.WATER + 0.12) + 0.09, z))
			uv.append(Vector2(x, z))
			if i < n and j < n:
				var k := j * (n + 1) + i
				ix.append_array([k, k + 1, k + n + 1, k + 1, k + n + 2, k + n + 1])
	return _mesh(st, uv, ix)


static func _mesh(st: PackedVector3Array, uv: PackedVector2Array, ix: PackedInt32Array) -> ArrayMesh:
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = st
	a[Mesh.ARRAY_TEX_UV] = uv
	a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m


## How far he can reach at all: a thin circle round him.
func reach(r: float) -> void:
	_reach.visible = true
	var at := lv.hero.position
	if at.distance_to(_reach_at) < 0.12 and is_equal_approx(r, _reach_r):
		return
	_reach_at = at
	_reach_r = r
	var pts := []
	for i in 73:
		var a := TAU * i / 72.0
		pts.append(Vector3(at.x + sin(a) * r, 0, at.z + cos(a) * r))
	_reach.global_position = Vector3.ZERO
	_reach.mesh = ribbon(pts, 0.10, true)


## Lines from place to place: whom the lightning leaps to, which way the light goes.
func lines(paths: Array, wide := 0.16) -> void:
	_line.visible = not paths.is_empty()
	if paths.is_empty():
		return
	_line.global_position = Vector3.ZERO
	var st := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	for p in paths:
		_strip(p, wide, st, uv, ix)
	_line.mesh = _mesh(st, uv, ix)


func ribbon(pts: Array, wide: float, on_ground := false) -> ArrayMesh:
	var st := PackedVector3Array()
	var uv := PackedVector2Array()
	var ix := PackedInt32Array()
	if on_ground:
		pts = pts.map(func(p): return Vector3(p.x, maxf(lv.height_at(p.x, p.z), SliceCountry.WATER + 0.12) + 0.09, p.z))
	_strip(pts, wide, st, uv, ix)
	return _mesh(st, uv, ix)


func _strip(pts: Array, wide: float, st: PackedVector3Array, uv: PackedVector2Array, ix: PackedInt32Array) -> void:
	var along := 0.0
	for i in pts.size():
		var way: Vector3 = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var side := way.cross(Vector3.UP)
		side = side.normalized() * wide * 0.5 if side.length() > 0.01 else Vector3.RIGHT * wide * 0.5
		if i > 0:
			along += pts[i].distance_to(pts[i - 1])
			var k := st.size()
			ix.append_array([k - 2, k - 1, k, k - 1, k + 1, k])
		st.append(pts[i] + side)
		st.append(pts[i] - side)
		uv.append(Vector2(along, 0))
		uv.append(Vector2(along, 1))


## A wreath at the feet of everyone it will touch.
func touch(who: Array, c: Color) -> void:
	prey = who
	for i in maxi(who.size(), _rings.size()):
		if i >= _rings.size():
			if i >= 40:
				break
			var n := _node(_paint(GROUND))
			var q := PlaneMesh.new()
			q.size = Vector2(2, 2)
			n.mesh = q
			n.material_override = _foot()
			_rings.append(n)
		var r := _rings[i]
		r.visible = i < who.size() and is_instance_valid(who[i])
		if r.visible:
			var d: SliceDemon = who[i]
			r.material_override.set_shader_parameter("col", c)
			r.global_position = Vector3(d.position.x, maxf(d.position.y, SliceCountry.WATER + 0.1) + 0.14, d.position.z)
			r.scale = Vector3.ONE * (d.radius + 0.55)


const FOOT := """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled;
uniform vec4 col : source_color = vec4(1.0);
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = atan(p.x, p.y) + TIME * 0.8;
	float ring = smoothstep(0.045, 0.015, abs(r - 0.88)) * 0.9;
	float claw = smoothstep(0.16, 0.08, abs(fract(a / 1.5708) - 0.5)) * smoothstep(0.60, 0.68, r) * smoothstep(0.86, 0.80, r); // four marks that close round him
	ALBEDO = col.rgb * 1.35;
	ALPHA = clamp(ring + claw * 0.9 + smoothstep(0.2, 0.9, r) * smoothstep(0.95, 0.88, r) * 0.22, 0.0, 1.0);
}
"""


func _foot() -> ShaderMaterial:
	return _paint(FOOT)


# ------------------------------------------------------------------ the pointer
## The mouse shows whose power he holds: the god's sign in a ring of his colour.
func _pointer(aims: bool) -> void:
	var how := "" if not aims else id + ("" if ok else "-")
	if how == _shown_as:
		return
	_shown_as = how
	if DisplayServer.get_name() == "headless":
		return
	if how == "":
		var main := lv.get_parent()
		if main and main.has_method("_pointer"):
			main._pointer()
		return
	Input.set_custom_mouse_cursor(cursor(id, ok), Input.CURSOR_ARROW, Vector2(32, 32))


func show_pointer() -> void:
	_pointer(true)


static func cursor(what: String, good: bool) -> ImageTexture:
	var key := what + str(good)
	if _cursors.has(key):
		return _cursors[key]
	var c := SliceRealm.col(SliceGifts.book()[what].col) if good else Color(0.55, 0.55, 0.57)
	var pic: Image = (load("res://slice/ui/icons/gods/%s.svg" % what) as Texture2D).get_image()
	if pic.is_compressed():
		pic.decompress()
	pic.convert(Image.FORMAT_RGBA8)
	pic.resize(30, 30, Image.INTERPOLATE_LANCZOS)
	var out := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var p := Vector2(x - 31.5, y - 31.5)
			var r := p.length()
			var px := Color(0.07, 0.05, 0.04, 0.72 * smoothstep(21.5, 20.0, r))
			var ring := smoothstep(2.1, 1.0, absf(r - 21.0))
			var tick := smoothstep(1.9, 0.9, minf(absf(p.x), absf(p.y))) * smoothstep(20.0, 22.0, r) * smoothstep(31.0, 29.5, r)
			var edge := smoothstep(4.0, 2.2, absf(r - 21.0)) * 0.7
			px = px.blend(Color(0.07, 0.05, 0.04, edge))
			px = px.blend(Color(c.lightened(0.15), maxf(ring, tick)))
			if x >= 17 and x < 47 and y >= 17 and y < 47:
				px = px.blend(Color(c.lightened(0.55), pic.get_pixel(x - 17, y - 17).a))
			out.set_pixel(x, y, px)
	_cursors[key] = ImageTexture.create_from_image(out)
	return _cursors[key]
