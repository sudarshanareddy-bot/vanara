class_name SliceStealthView
extends Node3D
## Shows what the rakshasas can see and hear, drawn on the ground:
## the edge of what the guard sees who matters most just now (within the inner line
## he sees even a crouching man), filling from him outward as he notices, the ring of a noise he made, and a faint
## footprint of light where they last saw him.

const RAYS := 26
const NEAR := 24.0 ## how far from Angada the fans are drawn
const CALM := Color(1.0, 0.86, 0.5)
const DOUBT := Color(1.0, 0.55, 0.08)
const HUNT := Color(1.0, 0.12, 0.05)

var lv: SliceLevel
var _fans := {} ## demon -> {node, mat, t, show}
var _ghost: MeshInstance3D
var _ghost_mat: ShaderMaterial
var _turn := 0
var everybody := false ## the level builder: the sight of every guard, all the time

const FAN := """
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, blend_mix;
uniform vec4 tint : source_color;
uniform float show = 0.0;
uniform float aware = 0.0; // 0 suspects nothing, 1 sees him
varying float low;
varying float reach;
varying float wide;
void vertex() { low = COLOR.r; reach = UV2.x; wide = UV2.y; }
void fragment() {
	// UV.x: 0 at his feet, 1 where his sight ends. UV.y: 0..1 across the fan.
	// reach: metres he sees along this ray. wide: metres across the fan here.
	float m = UV.x * reach;
	float in_ = min(min(UV.y, 1.0 - UV.y) * wide, reach - m); // metres from the edge
	float edge = exp(-max(in_ - 0.03, 0.0) * 5.0) * 0.5 * smoothstep(0.0, 0.05, in_); // a breath of light along it, soft inward
	float ring = exp(-abs(UV.x - low) * reach * 7.0) * 0.22 * step(low, 0.97); // beyond it he misses a man who crouches
	float fills = smoothstep(0.35, -0.35, m - aware * reach) * smoothstep(0.02, 0.12, aware); // what he has made out so far, from him outward
	float front = exp(-abs(m - aware * reach) * 4.0) * smoothstep(0.02, 0.12, aware);
	float a = max(edge, ring) * (0.55 + 0.45 * aware) + 0.015 + fills * 0.05 + front * 0.14;
	ALBEDO = tint.rgb;
	ALPHA = a * show * smoothstep(0.35, 0.9, m);
}
"""


func setup(level: SliceLevel) -> void:
	lv = level
	_ghost = MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(2.4, 2.4)
	_ghost.mesh = q
	_ghost_mat = SliceFx.ring_mat(HUNT)
	_ghost.material_override = _ghost_mat
	_ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ghost.visible = false
	add_child(_ghost)


func tick(dt: float) -> void:
	var h := lv.hero
	_turn += 1
	for d in _fans.keys():
		if not is_instance_valid(d) or d.dead:
			_fans[d].node.queue_free()
			_fans.erase(d)
	var last := Vector3.INF
	var first := _who_matters()
	for one in lv.demons:
		if not is_instance_valid(one):
			continue
		var d: SliceDemon = one
		if d.dead or d.group == "boss" or not d.visible:
			continue
		var far := d.position.distance_to(h.position)
		var on: bool = d.unaware() and far < NEAR and (h.crouching or h.mover.state == "hang" or h.mover.floor_kind in ["limb", "perch"] and h.mover.grounded() or d.aware > 0.05 or d.state == "search") and h.takedown.is_empty() and not d.seized
		on = on or everybody and d.unaware() and far < NEAR * 2.0
		if d.state in ["chase", "search"] and d.lost > 0.6 and far < 30.0:
			last = d.known
		if not on and not _fans.has(d):
			continue
		if not _fans.has(d):
			_fans[d] = _new_fan()
		var f: Dictionary = _fans[d]
		f.show = move_toward(f.show, 1.0 if on else 0.0, dt * 4.0)
		f.t -= dt
		f.node.visible = f.show > 0.01
		if f.show <= 0.0:
			continue
		var tint := CALM.lerp(DOUBT, smoothstep(0.1, 0.45, d.aware)).lerp(HUNT, smoothstep(0.6, 1.0, d.aware))
		if d.state == "search":
			tint = DOUBT
		f.mat.set_shader_parameter("tint", tint)
		f.weight = move_toward(f.weight, 1.0 if d == first or everybody else 0.0, dt * 2.5)
		f.mat.set_shader_parameter("aware", 0.6 if d.state == "search" else clampf(d.aware, 0.0, 1.0))
		f.mat.set_shader_parameter("show", f.show * f.weight * (1.0 if everybody else 1.0 - 0.65 * smoothstep(11.0, 20.0, far) * (1.0 - d.aware)))
		f.node.visible = f.show * f.weight > 0.01
		if f.t <= 0.0 and f.node.visible: # only what can be seen is measured out
			var new: bool = (f.node.mesh as ArrayMesh).get_surface_count() == 0
			if _draw_fan(d, f, RAYS / 2 if new else maxi(RAYS / 7, 1)):
				f.t = 0.03 + 0.004 * far
	_ghost.visible = last != Vector3.INF and not h.dead
	if _ghost.visible:
		_ghost.position = Vector3(last.x, lv.world.floor_at(last + Vector3(0, 0.5, 0), 0.5, false).y + 0.12, last.z)
		_ghost_mat.set_shader_parameter("alpha", 0.65 + 0.25 * sin(lv.elapsed * 6.0))


## One fan is enough to read: of the guard who has noticed most, else the nearest.
func _who_matters() -> SliceDemon:
	var best: SliceDemon = null
	var most := -INF
	for d in lv.demons:
		if is_instance_valid(d) and not d.dead and d.visible and d.group != "boss" and d.unaware():
			var w: float = d.aware * 30.0 - d.position.distance_to(lv.hero.position) + (2.0 if _fans.has(d) and _fans[d].weight > 0.5 else 0.0)
			if w > most:
				most = w
				best = d
	return best


static var _fan: Shader

## Made once for the whole game, not for every guard.
static func fan_mat() -> ShaderMaterial:
	if _fan == null:
		_fan = Shader.new()
		_fan.code = FAN
	var mat := ShaderMaterial.new()
	mat.shader = _fan
	return mat


## One triangle put together like a fan: the card prepares a look for each way of putting together (warm.gd).
static func shape() -> ArrayMesh:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP])
	arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN])
	arr[Mesh.ARRAY_TEX_UV2] = arr[Mesh.ARRAY_TEX_UV]
	arr[Mesh.ARRAY_COLOR] = PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE])
	arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2])
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


func _new_fan() -> Dictionary:
	var m := MeshInstance3D.new()
	var mat := fan_mat()
	m.mesh = ArrayMesh.new()
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return {"node": m, "mat": mat, "t": 0.0, "show": 0.0, "weight": 0.0}


## The fan is measured out a few rays at a time, so that no single picture has to wait
## for the whole of it; when the last ray is there, it is laid down in one piece.
## Returns true when that has happened.
func _draw_fan(d: SliceDemon, f: Dictionary, rays: int) -> bool:
	var k: Dictionary = SliceSenses.of(d)
	var clear := lv.weather.seen # as far as he would see Angada where Angada is now
	var w := lv.world
	if not f.has("work") or f.work.is_empty():
		f.work = {"i": 0, "from": d.position, "eye": d.eye(), "facing": d.facing, "pos": PackedVector3Array(), "uv": PackedVector2Array(), "uv2": PackedVector2Array(), "col": PackedColorArray()}
	var q_: Dictionary = f.work
	var from: Vector3 = q_.from
	var arc := deg_to_rad(k.arc)
	const RINGS := 7
	var pos := PackedVector3Array()
	var uv := PackedVector2Array()
	var uv2 := PackedVector2Array()
	var col := PackedColorArray()
	var last := mini(q_.i + rays, RAYS)
	for i: int in range(q_.i, last):
		var a: float = q_.facing + arc * (float(i) / (RAYS - 1) - 0.5)
		var dir := Vector3(sin(a), 0, cos(a))
		var far := w.sight_along(q_.eye, dir, k.far * clear, 1.2)
		for r in RINGS:
			var q := float(r) / (RINGS - 1)
			var p := from + dir * far * q
			# up a cliff it runs on inside the rock, out of sight
			p.y = minf(w.floor_at(Vector3(p.x, from.y + 1.2, p.z), 0.6, false).y, from.y + 1.5) + 0.1
			pos.append(p)
			uv.append(Vector2(q, float(i) / (RAYS - 1)))
			uv2.append(Vector2(far, arc * far * q))
			col.append(Color(minf(k.low * clear / maxf(far, 0.1), 1.0), 0, 0))
	q_.i = last
	q_.pos.append_array(pos)
	q_.uv.append_array(uv)
	q_.uv2.append_array(uv2)
	q_.col.append_array(col)
	if last < RAYS:
		return false
	if _weave.is_empty():
		for i in range(1, RAYS):
			for r in range(1, RINGS):
				var b := i * RINGS + r
				_weave.append_array([b, b - 1, b - RINGS, b - 1, b - RINGS - 1, b - RINGS])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = q_.pos
	arr[Mesh.ARRAY_TEX_UV] = q_.uv
	arr[Mesh.ARRAY_TEX_UV2] = q_.uv2
	arr[Mesh.ARRAY_COLOR] = q_.col
	arr[Mesh.ARRAY_INDEX] = _weave
	var mesh := (f.node as MeshInstance3D).mesh as ArrayMesh
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	f.work = {}
	return true


static var _weave := PackedInt32Array()


## A ring that runs out as far as the sound carries.
func noise_ring(at: Vector3, far: float, strong: float) -> void:
	var ring := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(2, 2)
	ring.mesh = q
	var mat := SliceFx.ring_mat(Color(0.75, 0.9, 1.0), 0.05)
	ring.material_override = mat
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ring)
	ring.global_position = at + Vector3(0, 0.25, 0)
	var tw := create_tween()
	tw.tween_property(ring, "scale", Vector3(far, 1, far), 0.5).from(Vector3(0.4, 1, 0.4)).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_method(func(v): mat.set_shader_parameter("alpha", v), clampf(strong, 0.12, 0.6), 0.0, 0.6)
	tw.tween_callback(ring.queue_free)
