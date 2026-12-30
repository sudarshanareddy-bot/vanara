class_name SliceBronzeLamp
extends Node3D
## A bronze lamp pillar that only lightning lights: it glows for a while, shows who stands near it, and goes out.
## Used by the lamp on wheels (lamp_cart.gd) and by Vikarala's yard (slice/boss/vikarala.gd).

const SECS := 12.0
const REACH := 8.5 ## so far its light shows somebody who hides in the dark

var lv: SliceLevel
var lit := 0.0 ## seconds it still glows
var fallen := false
var size := 1.0
var box: SliceWorld.Box
var _mat: StandardMaterial3D
var _light: OmniLight3D
var _tip := Vector3.ZERO ## which way it falls
var _fall := 0.0


## solid: it stands on the ground and is a box of its own (on a cart it is not).
func setup(level: SliceLevel, big := 1.0, solid := true) -> void:
	lv = level
	size = big
	_mat = SliceBronze.bronze()
	if solid:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		SliceBronze.block(st, Vector3(0, 0.14, 0), Vector3(0.95, 0.34, 0.95), 0.0, 0.95, 0.08)
		SliceBronze.block(st, Vector3(0, 0.52, 0), Vector3(0.74, 0.08, 0.74), 0.0, 1.05, 0.05)
		_put(st.commit(), SliceBronze.stone(lv))
	var foot := 0.55 if solid else 0.0
	var post := Node3D.new()
	post.name = "Post"
	post.position.y = foot
	add_child(post)
	_put(SliceBronze.turned(SliceBronze.PILLAR), _mat, Vector3.ZERO, post).scale = Vector3.ONE * big
	for i in 3: # arms with small lamps, wider below
		for k in 8:
			var a := TAU * (k + 0.5 * i) / 8.0
			var r: float = [0.62, 0.50, 0.38][i] * big
			var y: float = [1.80, 2.72, 3.50][i] * big
			_put(SliceBronze.turned([[0.0, 0.0], [0.05, 0.0], [0.05, 0.02], [0.11, 0.07], [0.12, 0.11], [0.07, 0.10], [0.0, 0.09]], 8), _mat, Vector3(cos(a) * r, y, sin(a) * r), post).scale = Vector3.ONE * 1.15 * big
			var rod := CylinderMesh.new()
			rod.top_radius = 0.022
			rod.bottom_radius = 0.022
			rod.height = r
			rod.radial_segments = 5
			_put(rod, _mat, Vector3(cos(a) * r * 0.5, y + 0.02, sin(a) * r * 0.5), post).rotation = Vector3(0, -a, PI / 2)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.86, 0.62)
	_light.omni_range = REACH + 5.0
	_light.omni_attenuation = 0.8
	_light.light_energy = 0.0
	_light.shadow_enabled = false
	add_child(_light)
	_light.position.y = foot + 3.4 * big
	if solid:
		box = lv.world.add_box(Vector2(position.x, position.z), Vector2(0.5, 0.5), 0.0, position.y - 0.5, position.y + 4.4)


func _put(mesh: Mesh, material: Material, at := Vector3.ZERO, on: Node3D = null) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = material
	n.position = at
	n.set_meta("dressed", true)
	(on if on else self).add_child(n)
	return n


## Lightning has struck at this spot: does it take it?
func takes(spot: Vector3, near := 2.3) -> bool:
	if fallen or SliceArts._flat_far(spot, global_position) > near:
		return false
	var over: SliceWorld.Box = lv.gifts.roof_over(global_position + Vector3(0, 0.6, 0)) if lv.gifts is SlicePowers else null
	if over != null and over != box:
		return false
	kindle()
	return true


func kindle(secs := SECS) -> void:
	lit = secs
	var top := global_position + Vector3(0, 4.0 * size + 0.5, 0)
	var c := lv.gifts.col("indra")
	SliceGodFx.stroke(lv, global_position + Vector3(0, 0.4, 0), top, 0.24, c, 0.5, 4)
	SliceBits.of(lv).star(top, 2.0, Color(2.6, 2.4, 1.8), 0.2)
	lv.audio.play_at("bell", global_position, 0.0, 0.62)


func shows(p: Vector3) -> bool:
	return lit > 0.0 and not fallen and SliceArts._flat_far(p, global_position) < REACH


## Somebody tears it down. It lies where it fell and is dark for good.
func topple(way: Vector3) -> void:
	if fallen:
		return
	fallen = true
	lit = 0.0
	_tip = Vector3.UP.cross(way * Vector3(1, 0, 1)).normalized()
	if box:
		box.y1 = position.y + 0.6
		lv.world.moved(box)


func tick(dt: float) -> void:
	lit = maxf(0.0, lit - dt)
	var k := clampf(lit / 2.0, 0.0, 1.0)
	if k > 0.0 and k < 1.0: # it flickers before it goes out
		k *= 0.6 + 0.4 * sin(lit * 31.0)
	_light.light_energy = 4.2 * k
	_mat.emission_energy_multiplier = lerpf(0.10, 4.2, k)
	if fallen and _fall < 1.0:
		_fall = minf(1.0, _fall + dt * (0.35 + _fall * 3.4))
		var post := get_node("Post") as Node3D
		post.transform.basis = Basis(_tip, _fall * _fall * deg_to_rad(86.0)) if _tip.length() > 0.1 else post.transform.basis
		if _fall >= 1.0:
			lv.ground_impact(position + Vector3.UP.cross(_tip) * -2.4, 1.0)
			lv.audio.play_at("bell", position, 2.0, 0.4)
