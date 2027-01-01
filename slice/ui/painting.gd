class_name SlicePainting
extends SubViewport
## The map as a painting in the manner of the old Indian miniatures: washes of
## green and ochre on paper, an indigo river with white ripples, hills like
## heaps of cushions, every wood drawn tree by tree. It is painted once, when
## the level is made, from the land itself, so it is right for every level,
## and it goes on past the edge of the land, for Kishkindha is no island.
## Up on the painting is up on the screen (SliceChart.turn).

const DOTS := 2048
const AROUND := 110.0 ## metres of country shown past the corners of the land
const STAMPS := ["tree", "mango", "banyan", "palm", "bamboo", "dead", "reeds", "lotus", "boulder", "hill", "mountain", "temple", "city", "hut"]
const LIKE := {"k_mango": "mango", "k_banyan": "banyan", "k_banyan_old": "banyan", "k_peepal": "tree", "island_tree": "tree", "k_palm": "palm",
	"k_arecanut1": "palm", "k_arecanut2": "palm", "k_arecanut3": "palm", "k_bamboo": "bamboo", "jacaranda": "tree"}

const WASH := """
shader_type canvas_item;
uniform sampler2D near : filter_linear, repeat_disable; // height, water, path, burnt
uniform sampler2D far : filter_linear, repeat_disable;
uniform sampler2D noise : repeat_enable, filter_linear_mipmap;
uniform vec4 near_box; uniform vec4 far_box; // corner and size, in metres
uniform vec2 middle; uniform float reach;
vec4 land(vec2 p) {
	vec2 q = (p - near_box.xy) / near_box.zw;
	vec4 b = texture(far, (p - far_box.xy) / far_box.zw);
	vec2 e = min(q, 1.0 - q);
	return mix(b, texture(near, clamp(q, 0.0, 1.0)), smoothstep(0.0, 0.03, min(e.x, e.y)));
}
void fragment() {
	vec2 s = (UV - 0.5) * 2.0 * reach;
	vec2 p = middle + vec2(-s.x - s.y, s.x - s.y) * 0.70710678;
	// no hand draws a perfectly even line
	p += (vec2(texture(noise, p * 0.012).r, texture(noise, p.yx * 0.012 + 0.4).r) - 0.5) * 5.0;
	vec4 a = land(p);
	float n = texture(noise, s * 0.004).r;
	float fine = texture(noise, s * 0.03).r;
	float brush = texture(noise, vec2(s.x * 0.05 + s.y * 0.02, s.y * 0.012)).r;
	vec3 meadow = mix(vec3(0.66, 0.70, 0.40), vec3(0.78, 0.75, 0.47), smoothstep(0.3, 0.7, n));
	meadow = mix(meadow, vec3(0.53, 0.62, 0.36), smoothstep(0.5, 0.7, fine) * 0.35);
	vec3 rock = mix(vec3(0.82, 0.68, 0.58), vec3(0.76, 0.60, 0.58), smoothstep(0.35, 0.65, brush));
	float h = a.r;
	vec2 d = vec2(1.6, 0.0);
	vec2 g = vec2(land(p + d.xy).r - land(p - d.xy).r, land(p + d.yx).r - land(p - d.yx).r) / 3.2;
	float steep = length(g);
	vec3 c = mix(meadow, rock, smoothstep(0.35, 0.8, steep));
	c = mix(c, vec3(0.86, 0.80, 0.55), smoothstep(3.0, 11.0, h) * 0.55);
	// light from the upper left, laid on in strokes
	float lit = dot(g, normalize(vec2(-0.2, -1.0)));
	c *= 1.0 + clamp(lit, -0.6, 0.6) * mix(0.35, 0.6, brush);
	c = min(c, vec3(0.90, 0.80, 0.60));
	// the paths, red earth with an inked edge
	float path = a.b + (fine - 0.5) * 0.25;
	c = mix(c, vec3(0.80, 0.50, 0.32), smoothstep(0.42, 0.56, path));
	c = mix(c, vec3(0.45, 0.24, 0.17), (smoothstep(0.34, 0.44, path) - smoothstep(0.46, 0.58, path)) * 0.55);
	c = mix(c, vec3(0.36, 0.17, 0.15), smoothstep(0.3, 0.9, a.a + (n - 0.5) * 0.5) * 0.62);
	// water: indigo, paler at the bank, ripples in white
	float w = a.g;
	float wet = smoothstep(0.46, 0.52, w);
	float along = texture(noise, p * 0.006).r * 9.0;
	float ripple = smoothstep(0.80, 0.95, sin((w * 34.0) + along)) * smoothstep(0.38, 0.6, texture(noise, vec2(p.y * 0.02, p.x * 0.05)).r);
	vec3 water = mix(vec3(0.42, 0.62, 0.66), vec3(0.13, 0.29, 0.42), smoothstep(0.5, 0.75, w));
	water = mix(water, vec3(0.86, 0.91, 0.87), ripple * 0.75);
	c = mix(c, water, wet);
	c = mix(c, vec3(0.20, 0.13, 0.12), (smoothstep(0.42, 0.46, w) - smoothstep(0.49, 0.53, w)) * 0.85);
	// paper shows through; towards the rim the paint runs out
	float paper = texture(noise, s * 0.09).r;
	c *= mix(0.93, 1.05, paper);
	vec2 o = abs(UV - 0.5) * 2.0;
	float edge = max(o.x, o.y) + (n - 0.5) * 0.14 + (fine - 0.5) * 0.05;
	c = mix(c, vec3(0.90, 0.83, 0.67) * mix(0.95, 1.04, paper), smoothstep(0.86, 0.99, edge) * 0.92);
	COLOR = vec4(c, 1.0);
}
"""

static var _sheet: Texture2D

var lv: SliceLevel
var middle: Vector2
var reach := 100.0 ## metres from the middle to each side of the picture
var lean := 0.0 ## the picture its trees and hills stand upright in (chart.gd)
var _ink: Control
var _stamps: Array = [] ## [y on the picture, name, at, width in metres, tint]


func paint(level: SliceLevel) -> void:
	lv = level
	size = Vector2i(DOTS, DOTS)
	transparent_bg = false
	disable_3d = true
	render_target_update_mode = SubViewport.UPDATE_ONCE
	middle = lv.plan.middle + Vector2(34, 34) # a little more of what lies ahead than of what lies behind
	reach = (lv.plan.half.x + lv.plan.half.y) * SliceChart.K + AROUND * 0.75
	if _sheet == null:
		_sheet = load("res://slice/assets/ui/map_stamps.png")
	var wash := ColorRect.new()
	wash.size = size
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = WASH
	var w := lv.world
	var out := reach * 1.45
	m.set_shader_parameter("near", _near())
	m.set_shader_parameter("near_box", Vector4(w.x0, w.z0, w.wide, w.deep))
	m.set_shader_parameter("far", _far(out))
	m.set_shader_parameter("far_box", Vector4(middle.x - out, middle.y - out, out * 2.0, out * 2.0))
	m.set_shader_parameter("middle", middle)
	m.set_shader_parameter("reach", reach)
	var nt := NoiseTexture2D.new()
	nt.noise = FastNoiseLite.new()
	nt.noise.frequency = 0.02
	nt.noise.fractal_octaves = 4
	nt.seamless = true
	nt.generate_mipmaps = true
	nt.changed.connect(func(): render_target_update_mode = SubViewport.UPDATE_ONCE) # made in the background
	m.set_shader_parameter("noise", nt)
	wash.material = m
	add_child(wash)
	_gather()
	var draw := Control.new()
	draw.size = size
	draw.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	draw.draw.connect(_draw_stamps.bind(draw))
	add_child(draw)
	_ink = draw


## The camera looks another way for good: trees, hills and temples are drawn anew, upright in that picture.
func stand_up(to: float) -> void:
	lean = to
	var up := Vector2(0, 1).rotated(-lean)
	_stamps.sort_custom(func(a, b): return a[2].dot(up) < b[2].dot(up))
	_ink.queue_redraw()
	render_target_update_mode = SubViewport.UPDATE_ONCE


## Where a spot of the land lies on the picture, 0 to 1 both ways.
func spot(x: float, z: float) -> Vector2:
	return SliceChart.turn(x - middle.x, z - middle.y) / (reach * 2.0) + Vector2(0.5, 0.5)


## Height, water, path and scorched ground, a dot for every metre and a half.
func _near() -> ImageTexture:
	const D := 1.5
	var w := lv.world
	var nx := int(w.wide / D)
	var nz := int(w.deep / D)
	var data := PackedFloat32Array()
	data.resize(nx * nz * 4)
	var k := 0
	for j in nz:
		for i in nx:
			var x := w.x0 + (i + 0.5) * D
			var z := w.z0 + (j + 0.5) * D
			var y := w.heights[int(z - w.z0) * (w.wide + 1) + int(x - w.x0)]
			var pond := w.pond_at(x, z) if not lv.plan.ponds.is_empty() else -9.0
			data[k] = maxf(y, SliceWorld.WATER)
			data[k + 1] = clampf((pond if pond > -3.0 else (SliceWorld.WATER - y) * 4.0) * 0.09 + 0.5, 0.0, 1.0)
			if y < SliceWorld.WATER:
				data[k + 1] = clampf(0.5 + maxf(w.country.wet(x, z) * 0.018, minf((SliceWorld.WATER - y) * 0.36, 0.08)), 0.5, 1.0) # a flat beach is no ink: only its edge is
			else:
				data[k + 2] = clampf(0.5 - lv.shape_dist(Vector2(x, z)) * 0.4, 0.0, 1.0)
				data[k + 3] = lv.corruption_at(x, z)
			k += 4
	return ImageTexture.create_from_image(Image.create_from_data(nx, nz, false, Image.FORMAT_RGBAF, data.to_byte_array()))


func _far(out: float) -> ImageTexture:
	const N := 110
	var c := lv.world.country
	var data := PackedFloat32Array()
	data.resize(N * N * 4)
	var k := 0
	for j in N:
		for i in N:
			var x := middle.x + ((i + 0.5) / N * 2.0 - 1.0) * out
			var z := middle.y + ((j + 0.5) / N * 2.0 - 1.0) * out
			data[k] = maxf(c.lie(x, z), SliceWorld.WATER) * 0.6
			data[k + 1] = clampf(0.5 + (c.wet(x, z) - 2.0) * 0.018, 0.0, 1.0)
			k += 4
	return ImageTexture.create_from_image(Image.create_from_data(N, N, false, Image.FORMAT_RGBAF, data.to_byte_array()))


# ------------------------------------------------------------------ what stands on it
func _stamp(what: String, x: float, z: float, wide: float, tint := Color.WHITE) -> void:
	var p := spot(x, z)
	if minf(p.x, p.y) > 0.015 and maxf(p.x, p.y) < 0.985:
		_stamps.append([p.y, STAMPS.find(what), p * DOTS, wide / (reach * 2.0) * DOTS, tint])


func _gather() -> void:
	var w := lv.world
	var c := w.country
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for q in lv.tree_kinds:
		if lv.corruption_at(q[1], q[2]) < 0.4:
			_stamp(LIKE.get(q[0], "tree"), q[1], q[2], 8.5 if q[0] in ["k_banyan", "k_banyan_old", "k_peepal"] else 7.0)
	for q in lv.plan.d.burning:
		_stamp("dead", q[0], q[1], 8.0)
	for s in w.stones:
		if s.r > 1.9:
			_stamp("boulder", s.xf.origin.x, s.xf.origin.z, s.r * 3.4)
	for b in lv.plan.d.buildings:
		match b[0]:
			"hut": _stamp("hut", b[1], b[2], 9.0)
			"gopuram", "gopuram_old", "hall", "mandapa", "mandapa_ruin", "shrine_carved", "royal_platform", "temple_red", "round_ruin", "tower_a",\
			"tower_b", "tower_c", "stone_temple", "lanka_tower", "lanka_hall", "lanka_temple": _stamp("temple", b[1], b[2], 17.0)
	for p in lv.plan.ponds:
		_stamp("lotus", p.x, p.y, 7.0)
	# the country round it: hills where it is high, woods where it is low
	for p in c.places:
		var kind: String = {"hill": "mountain", "city": "city", "hermitage": "hut", "lake": "lotus"}.get(p.kind, "hill")
		var at := on_map(p)
		_stamp(kind, at.x, at.y, {"mountain": 60.0, "city": 60.0, "hut": 15.0, "lotus": 15.0}.get(kind, 30.0))
	var full: Array = c.places.map(func(p): return on_map(p))
	var step := 8.0
	var n := int(reach * 1.45 / step)
	for j in range(-n, n + 1):
		for i in range(-n, n + 1):
			var x := middle.x + (i + rng.randf_range(-0.35, 0.35)) * step
			var z := middle.y + (j + rng.randf_range(-0.35, 0.35)) * step
			var luck := rng.randf()
			var e := c.rim(x, z)
			if e < 6.0 or c.wet(x, z) > -5.0:
				continue
			if full.any(func(q): return SliceChart.turn(q.x - x, q.y - z).length() < 31.0):
				continue
			var y := c.lie(x, z)
			if e < SliceCountry.HILLS:
				if y > 9.0 and luck < 0.34:
					_stamp("hill", x, z, 15.0 + luck * 20.0)
			elif y > 13.0 and luck < 0.5:
				_stamp("hill" if luck < 0.4 else "mountain", x, z, 20.0 + luck * 22.0)
			elif luck < 0.86:
				_stamp(["banyan", "tree", "tree", "mango", "bamboo", "palm"][int(luck * 97.0) % 6], x, z, 8.0 + luck * 2.0, Color(0.95, 0.98, 0.96))
	_stamps.sort_custom(func(a, b): return a[0] < b[0])


## A place too far for the picture stands at its rim, on the way to it.
func on_map(p: Dictionary) -> Vector2:
	if p.has("map"): # where the painter has room for it: right and down from the middle, 1 at the rim
		var q := Vector2(p.map[0], p.map[1]) * reach
		return middle + Vector2(-q.x - q.y, q.x - q.y) * SliceChart.K
	var v := Vector2(p.at[0], p.at[1]) - middle
	var s := SliceChart.turn(v.x, v.y)
	var most := reach * 0.74
	var k := maxf(absf(s.x), absf(s.y))
	return middle + v * (minf(1.0, most / k) if k > 0.0 else 1.0)


func _draw_stamps(ci: Control) -> void:
	const S := 192.0
	for q in _stamps:
		var w: float = q[3]
		ci.draw_set_transform(q[2], -lean)
		ci.draw_circle(Vector2(w * 0.1, -w * 0.02), w * 0.28, Color(0.25, 0.22, 0.15, 0.16)) # its shadow
		ci.draw_texture_rect_region(_sheet, Rect2(-Vector2(w * 0.5, w * 0.9), Vector2(w, w)), Rect2(Vector2(q[1] % 8, q[1] / 8) * S, Vector2(S, S)), q[4])
