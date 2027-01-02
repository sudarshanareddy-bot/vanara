class_name SliceVeil
extends Node
## The sea that stands as a wall opens in a round window over him, so that he is seen on its bed. What is built stays
## solid (Reddy, 1 January: nothing disappears when he is under or behind it): his golden outline shows through it, and
## the red one of a foe who hunts him (angada_outline, prey_outline, canopy.gd). SliceVeil.walls = true brings back the window in walls.
## It is done where things are drawn: veil_window.gdshaderinc, used by temple.gdshader (buildings.gd), ornate.gdshader
## (ornate.gd) and veil.gdshader, which `through()` gives to carved stone (mason.gd) in place of an ordinary material.
## When it really hides him (_behind), the window grows until the wall is only a low stump round him.
## A new shader for something built: include veil_window.gdshaderinc and call veil_open(). Off: SliceVeil.wide = 0.

const WIDE := 1.9 ## metres round the line from the camera to his chest that open
const HIDDEN := 5.5 ## the same while something built really stands before him: then the wall falls to a low stump all round, and he sees who and what is near
const CHANNELS := [Vector4(1, 0, 0, 0), Vector4(0, 1, 0, 0), Vector4(0, 0, 1, 0), Vector4(0, 0, 0, 1), Vector4(0.333, 0.333, 0.333, 0)]

static var wide := WIDE
static var walls := false
static var _made := {}

var lv: SliceLevel
var _open := 0.0
var _more := 0.0 ## 0..1: how far the window has grown because he is hidden
var _hidden := 0.0 ## seconds for which it still counts as hidden, so that it does not flicker along a row of pillars


## The same material, with the window. Glass, leaves on cards and whatever uses more than an ordinary material offers
## here (veil.gdshaderinc) stay as they are.
static func through(m: Material) -> Material:
	if not m is StandardMaterial3D:
		return m
	if _made.has(m):
		return _made[m]
	var out: Material = m
	var b := m as StandardMaterial3D
	var plain: bool = b.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED and not b.no_depth_test and b.shading_mode == BaseMaterial3D.SHADING_MODE_PER_PIXEL \
		and b.texture_filter in [BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC] \
		and not (b.detail_enabled or b.heightmap_enabled or b.rim_enabled or b.clearcoat_enabled or b.anisotropy_enabled or b.subsurf_scatter_enabled or b.backlight_enabled or b.refraction_enabled) \
		and b.billboard_mode == BaseMaterial3D.BILLBOARD_DISABLED and b.grow == false and not b.emission_on_uv2 and not b.ao_on_uv2 and b.emission_operator == BaseMaterial3D.EMISSION_OP_ADD \
		and b.distance_fade_mode == BaseMaterial3D.DISTANCE_FADE_DISABLED and not b.proximity_fade_enabled and not b.vertex_color_is_srgb and not b.albedo_texture_msdf \
		and b.diffuse_mode == BaseMaterial3D.DIFFUSE_BURLEY and b.specular_mode == BaseMaterial3D.SPECULAR_SCHLICK_GGX and b.cull_mode != BaseMaterial3D.CULL_FRONT and not b.texture_repeat == false \
		and b.blend_mode == BaseMaterial3D.BLEND_MODE_MIX and b.depth_draw_mode == BaseMaterial3D.DEPTH_DRAW_OPAQUE_ONLY
	if plain and DisplayServer.get_name() != "headless":
		var sm := ShaderMaterial.new()
		sm.shader = load("res://slice/veil_both.gdshader" if b.cull_mode == BaseMaterial3D.CULL_DISABLED else "res://slice/veil.gdshader")
		var put := {"albedo": b.albedo_color, "texture_albedo": b.albedo_texture, "roughness": b.roughness, "texture_roughness": b.roughness_texture, "roughness_channel": CHANNELS[b.roughness_texture_channel],
			"metallic": b.metallic, "texture_metallic": b.metallic_texture, "metallic_channel": CHANNELS[b.metallic_texture_channel], "specular": b.metallic_specular,
			"has_normal": b.normal_enabled and b.normal_texture != null, "texture_normal": b.normal_texture if b.normal_enabled else null, "normal_scale": b.normal_scale,
			"has_ao": b.ao_enabled and b.ao_texture != null, "texture_ao": b.ao_texture if b.ao_enabled else null, "ao_channel": CHANNELS[b.ao_texture_channel], "ao_light": b.ao_light_affect,
			"emission": b.emission if b.emission_enabled else Color.BLACK, "texture_emission": b.emission_texture if b.emission_enabled else null, "emission_energy": b.emission_energy_multiplier if b.emission_enabled else 0.0,
			"uv1_scale": b.uv1_scale, "uv1_offset": b.uv1_offset, "triplanar": (2.0 if b.uv1_world_triplanar else 1.0) if b.uv1_triplanar else 0.0, "triplanar_sharp": b.uv1_triplanar_sharpness, "vertex_colour": b.vertex_color_use_as_albedo}
		for k in put:
			sm.set_shader_parameter(k, put[k])
		sm.render_priority = b.render_priority
		sm.resource_name = b.resource_name
		out = sm
	_made[m] = out
	return out


func setup(level: SliceLevel) -> void:
	lv = level
	process_priority = 1000 # after the camera has been placed


func _process(dt: float) -> void:
	var cam := get_viewport().get_camera_3d()
	if cam == null or lv.hero == null:
		return
	var play: bool = cam == lv.cam and not lv.in_scene()
	_open = move_toward(_open, 1.0 if play else 0.0, dt * 2.5)
	var chest: Vector3 = lv.hero.global_position + Vector3(0, 1.1, 0)
	var deep: bool = lv.sea != null and chest.y < SliceCountry.WATER - 0.9 and lv.sea.dry(chest.x, chest.z) # on the bed where the sea has parted: its bank hides him
	if not walls and not deep:
		play = false
	var blocked := play and (deep or _behind(chest + Vector3.UP * 0.3, cam.global_position))
	_hidden = 0.6 if blocked else maxf(0.0, _hidden - dt)
	_more = move_toward(_more, 1.0 if _hidden > 0.0 else 0.0, dt * 2.5)
	RenderingServer.global_shader_parameter_set("veil_eye", cam.global_position)
	RenderingServer.global_shader_parameter_set("veil_at", Vector4(chest.x, chest.y, chest.z, (0.0 if wide <= 0.0 else lerpf(wide, maxf(wide, HIDDEN), smoothstep(0.0, 1.0, _more))) * smoothstep(0.0, 1.0, _open)))


## Does a wall, a roof or a lintel stand between him and the camera?
func _behind(a: Vector3, eye: Vector3) -> bool:
	if not lv.world.sees(a, eye):
		return true
	var n := int(a.distance_to(eye) / 0.6)
	for i in range(2, n): # the first metre is himself and what he leans on
		if lv.world.in_stone(a.lerp(eye, float(i) / n)):
			return true
	return false
