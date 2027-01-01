class_name SliceFar
extends Node3D
## The country beyond the land he can walk: hills, forest, the river's far
## reaches and the places the old story names. It is seen from the lookouts and
## boughs, never from the ordinary camera, and then costs little: a coarse
## ground, trees that are pictures turned to the camera, and great boulders.

const STEP := 12.0
const TILE := 20 ## squares along one side of a piece
const ATLAS := "res://slice/assets/env/far/trees.png"
const TREES := ["k_banyan", "k_banyan_old", "k_peepal", "k_mango", "island_tree", "k_palm", "k_bamboo", "k_arecanut1", "k_arecanut2", "k_arecanut3"]
## How wide each picture is for a tree one metre tall (tools/bake_far_trees.gd prints it).
const WIDE := {"k_banyan": 1.136, "k_banyan_old": 1.02, "k_peepal": 1.396, "k_mango": 1.02, "island_tree": 1.264, "k_palm": 1.022, "k_bamboo": 1.02, "k_arecanut1": 1.02, "k_arecanut2": 1.02, "k_arecanut3": 1.02}
const NEAR := 66.0 ## metres at which a tree of the land becomes its picture

const GROUND := """
shader_type spatial;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/granite.gdshaderinc"
uniform sampler2D mask : repeat_enable, filter_linear_mipmap;
uniform vec3 land = vec3(1.0); // the colour of this land and its season
uniform vec3 soil : source_color = vec3(0.2);
uniform float soil_much = 0.0;
varying vec3 wp;
varying vec3 wn;
void vertex() { wp = VERTEX; wn = NORMAL; }
void fragment() {
	vec3 n = normalize(wn);
	float m = texture(mask, wp.xz * 0.011).r;
	float k = texture(mask, wp.xz * 0.05).r;
	vec3 wood = mix(vec3(0.030, 0.062, 0.016), vec3(0.075, 0.118, 0.028), smoothstep(0.35, 0.65, k));
	vec3 lea = mix(vec3(0.085, 0.13, 0.03), vec3(0.17, 0.18, 0.055), k);
	vec3 c = mix(wood, lea, smoothstep(0.52, 0.66, m)) * land;
	c = mix(c, soil, soil_much * 0.75 * smoothstep(0.38, 0.6, texture(mask, wp.xz * 0.023 + 0.3).r));
	float moss;
	float bare = smoothstep(0.16, 0.34, 1.0 - n.y + (k - 0.5) * 0.22);
	c = mix(c, granite(wp * 0.35, n, mask, moss), bare);
	ALBEDO = soaked(c, weather.y * 0.7);
	ROUGHNESS = 0.95;
	SPECULAR = 0.2;
}
"""

const PICTURE := """
shader_type spatial;
render_mode cull_disabled, specular_disabled, skip_vertex_transform;
#include "res://slice/mood.gdshaderinc"
#include "res://slice/wind.gdshaderinc"
uniform vec3 land = vec3(1.0); // the leaves of this season
uniform sampler2D trees : source_color, filter_linear_mipmap, repeat_disable;
varying float shade;
varying float round_;
varying float sick;
void vertex() {
	vec3 at = MODEL_MATRIX[3].xyz;
	float size = length(MODEL_MATRIX[0].xyz);
	vec3 way = INV_VIEW_MATRIX[3].xyz - at;
	way.y = 0.0;
	way = normalize(way + vec3(0.0001));
	vec3 side = vec3(way.z, 0.0, -way.x);
	vec3 w = at + (side * VERTEX.x * (INSTANCE_CUSTOM.z > 0.5 ? 1.0 : -1.0) + vec3(0.0, VERTEX.y, 0.0)) * size;
	w += crown_sway(w, gust_at(at.xz)) * wind_force() * VERTEX.y * 1.4; // the same wind as in foliage.gdshader
	VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz;
	// a crown is round: it takes the light like a ball, not like a board
	vec3 n = normalize(way * 0.7 + side * (UV.x - 0.5) * 1.8 + vec3(0.0, 1.3 - UV.y * 1.1, 0.0));
	NORMAL = (VIEW_MATRIX * vec4(n, 0.0)).xyz;
	shade = INSTANCE_CUSTOM.w;
	round_ = UV.y;
	sick = blight(at.xz);
	UV = (UV + INSTANCE_CUSTOM.xy) / vec2(5.0, 2.0);
}
void fragment() {
	vec4 t = texture(trees, UV);
	if (t.a < 0.42) discard;
	vec3 c = t.rgb / max(t.a, 0.3);
	float l = dot(c, vec3(0.3, 0.59, 0.11));
	c = mix(vec3(l), c, 0.85) * 0.72 / (0.55 + l * 2.2); // no crown much brighter than the next
	c *= mix(vec3(0.75, 0.85, 0.75), vec3(1.2, 1.12, 0.85), shade) * mix(1.1, 0.5, smoothstep(0.35, 1.0, round_)) * land;
	ALBEDO = soaked(drained(c, sick * 0.62, vec3(1.0, 0.88, 0.62)), weather.y * 0.45);
	NORMAL = normalize(NORMAL);
	BACKLIGHT = c * 0.3;
	ROUGHNESS = 0.9;
}
"""

static var _leaf: ShaderMaterial
static var _card: ArrayMesh

var lv: SliceLevel
var c: SliceCountry
var _near: Rect2 ## the land that is drawn finely


func build(level: SliceLevel) -> void:
	lv = level
	c = lv.world.country
	leaf().set_shader_parameter("land", SliceRealm.vec(lv.plan.realm.far_col))
	_near = Rect2(lv.world.x0, lv.world.z0, lv.world.wide, lv.world.deep)
	_ground()
	_plant()
	_raise_places()


# ------------------------------------------------------------------ the ground
func _ground() -> void:
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = GROUND
	SliceBoulders.dress(mat)
	mat.set_shader_parameter("mask", lv.ground_mask)
	mat.set_shader_parameter("land", SliceRealm.vec(lv.plan.realm.far_col))
	mat.set_shader_parameter("soil", SliceRealm.col(lv.plan.realm.soil))
	mat.set_shader_parameter("soil_much", float(lv.plan.realm.soil_much))
	var n := ceili(SliceCountry.REACH * 2.0 / STEP)
	var from := lv.plan.middle - Vector2.ONE * SliceCountry.REACH
	var inner := _near.grow(-STEP * 0.5)
	var h := PackedFloat32Array()
	h.resize((n + 1) * (n + 1))
	for j in n + 1:
		for i in n + 1:
			var p := from + Vector2(i, j) * STEP
			h[j * (n + 1) + i] = -20.0 if inner.has_point(p) else c.lie(p.x, p.y)
	_h = h
	_n = n
	_from = from
	for tj in range(0, n, TILE):
		for ti in range(0, n, TILE):
			var st_v := PackedVector3Array()
			var st_n := PackedVector3Array()
			var idx := PackedInt32Array()
			var w := mini(TILE, n - ti)
			var d := mini(TILE, n - tj)
			for j in range(tj, tj + d + 1):
				for i in range(ti, ti + w + 1):
					var p := from + Vector2(i, j) * STEP
					st_v.append(Vector3(p.x, h[j * (n + 1) + i], p.y))
					var dx := h[j * (n + 1) + mini(i + 1, n)] - h[j * (n + 1) + maxi(i - 1, 0)]
					var dz := h[mini(j + 1, n) * (n + 1) + i] - h[maxi(j - 1, 0) * (n + 1) + i]
					st_n.append(Vector3(-dx, STEP * 2.0, -dz).normalized())
			for j in d:
				for i in w:
					var a := j * (w + 1) + i
					if inner.encloses(Rect2(from + Vector2(ti + i, tj + j) * STEP, Vector2.ONE * STEP)):
						continue
					idx.append_array([a, a + 1, a + w + 2, a, a + w + 2, a + w + 1])
			if idx.is_empty():
				continue
			var arr := []
			arr.resize(Mesh.ARRAY_MAX)
			arr[Mesh.ARRAY_VERTEX] = st_v
			arr[Mesh.ARRAY_NORMAL] = st_n
			arr[Mesh.ARRAY_INDEX] = idx
			var m := ArrayMesh.new()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			_show(m, mat)


var _h := PackedFloat32Array()
var _n := 0
var _from := Vector2.ZERO


func _show(m: Mesh, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


## The coarse ground as it is drawn, and how steep it is: [y, rise per metre].
func _at(x: float, z: float) -> Array:
	var g := (Vector2(x, z) - _from) / STEP
	var i := clampi(int(g.x), 0, _n - 1)
	var j := clampi(int(g.y), 0, _n - 1)
	var f := g - Vector2(i, j)
	var k := j * (_n + 1) + i
	var a := _h[k]
	var b := _h[k + 1]
	var d := _h[k + _n + 1]
	var e := _h[k + _n + 2]
	return [lerpf(lerpf(a, b, f.x), lerpf(d, e, f.x), f.y), Vector2(b - a, d - a).length() / STEP]


# ------------------------------------------------------------------ the forest
static func leaf() -> ShaderMaterial:
	if _leaf == null:
		_leaf = ShaderMaterial.new()
		_leaf.shader = Shader.new()
		_leaf.shader.code = PICTURE
		_leaf.set_shader_parameter("trees", load(ATLAS))
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for q in [Vector2(0, 1), Vector2(0, 0), Vector2(1, 0), Vector2(0, 1), Vector2(1, 0), Vector2(1, 1)]:
			st.set_uv(q)
			st.add_vertex(Vector3(q.x - 0.5, 1.0 - q.y, 0))
		_card = st.commit()
	return _leaf


## Trees as pictures: each {kind, at, tall}. From `begin` metres on.
static func pictures(list: Array, begin := 0.0) -> MultiMeshInstance3D:
	leaf()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = _card
	mm.instance_count = list.size()
	var box := AABB(list[0].at, Vector3.ZERO)
	for i in list.size():
		var t: Dictionary = list[i]
		var n := TREES.find(t.kind)
		var s: float = t.tall * WIDE[t.kind]
		var luck := fposmod(sin(t.at.x * 12.9 + t.at.z * 78.2) * 43758.5, 1.0)
		mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * s), t.at))
		mm.set_instance_custom_data(i, Color(n % 5, n / 5, fposmod(luck * 7.0, 1.0), luck))
		box = box.expand(t.at - Vector3(s, 0, s)).expand(t.at + Vector3(s, s, s))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.material_override = _leaf
	mi.custom_aabb = box
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if begin > 0.0:
		mi.visibility_range_begin = begin
		mi.visibility_range_begin_margin = 4.0
	return mi


func _plant() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	var trees := {}
	var rocks := {}
	var heaps := FastNoiseLite.new()
	heaps.seed = 88
	heaps.frequency = 0.02
	for ring in [[250.0, 7.5], [430.0, 13.0], [SliceCountry.REACH - 30.0, 22.0]]:
		var r: float = ring[0]
		var step: float = ring[1]
		var inside: float = 0.0 if r < 300.0 else (250.0 if r < 500.0 else 430.0)
		var n := ceili(r * 2.0 / step)
		for j in n:
			for i in n:
				var p := lv.plan.middle + Vector2(i * step - r, j * step - r) + Vector2(rng.randf(), rng.randf()) * step
				var luck := rng.randf()
				var size := rng.randf()
				var off := (p - lv.plan.middle).abs()
				if maxf(off.x, off.y) < inside or _near.grow(-3.0).has_point(p):
					continue
				var g := _at(p.x, p.y)
				var y: float = g[0]
				if y < SliceCountry.WATER + 2.5:
					continue
				if lv.extras.any(func(x_): return x_ is SliceHost and x_.on_plain(p.x, p.y)): # a field of battle
					continue
				if luck > 0.16 and c.open_at(p.x, p.y) > 0.3:
					continue
				if c.places.any(func(q): return q.kind == "lake" and p.distance_to(Vector2(q.at[0], q.at[1])) < q.r * 1.5 and (p - Vector2(q.at[0], q.at[1])).dot(Vector2(1, 1)) < 0.0 and luck > 0.15):
					continue # open shores, so that the water can be seen
				var heap := heaps.get_noise_2d(p.x, p.y)
				var cell := Vector2i((p / 90.0).floor())
				if luck < 0.05 + maxf(heap, 0.0) * 0.5 + smoothstep(0.5, 1.1, g[1]) * 0.35:
					# boulders in heaps, larger the farther away they must be seen
					var s := (1.6 + size * size * 4.5) * (1.0 + step * 0.09)
					var kind := int(luck * 997.0) % SliceBoulders.KINDS
					rocks.get_or_add(Vector3i(cell.x, cell.y, kind), []).append(Transform3D(Basis(Vector3.UP, size * 40.0).scaled(Vector3.ONE * s), Vector3(p.x, y + s * 0.1, p.y)))
				elif g[1] < 0.95 and luck > 0.12 + smoothstep(0.35, 0.95, g[1]) * 0.5:
					var wet := c.wet(p.x, p.y)
					var kind: String = TREES[5 + int(size * 4.99)] if wet > -16.0 else TREES[[0, 1, 2, 3, 3, 4, 4, 6][int(luck * 991.0) % 8]]
					if SliceRealm.luck(p.y, p.x) > lv.plan.realm.far_much:
						continue
					if not lv.plan.realm.far_trees.is_empty():
						kind = lv.plan.realm.far_trees[int(luck * 991.0) % lv.plan.realm.far_trees.size()]
					var tall := (8.0 + size * 6.0) * (1.0 + step * 0.02)
					trees.get_or_add(cell, []).append({"kind": kind, "at": Vector3(p.x, y - 0.6, p.y), "tall": tall})
	for k in trees:
		add_child(pictures(trees[k]))
	var mat := SliceBoulders.material(lv.ground_mask)
	for k: Vector3i in rocks:
		var mi := SliceBoulders.many(SliceBoulders.models()[k.z], rocks[k], mat)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.lod_bias = 0.35
		add_child(mi)


# ------------------------------------------------------------------ what men and vanaras built there
func _raise_places() -> void:
	for p in c.places:
		for b in p.get("builds", []): # [model, x and z from its middle, turn, size]
			var x: float = p.at[0] + b[1]
			var z: float = p.at[1] + b[2]
			var inst := (load("res://slice/assets/build/%s.glb" % SliceBuildings._model(b[0])) as PackedScene).instantiate() as Node3D
			inst.position = Vector3(x, _at(x, z)[0] - 1.0, z)
			inst.rotation.y = b[3]
			inst.scale = Vector3.ONE * b[4]
			add_child(inst)
			lv.buildings._dress(lv, inst, b[0])
			for m in SliceActor._all(inst, "MeshInstance3D", []):
				m.visibility_range_end = 0.0
				m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
