// What is built, drawn like an ordinary material, but open in a round window where it stands between the camera
// and Angada (veil.gd sets veil_eye and veil_at every frame).
uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D texture_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform float roughness = 1.0;
uniform sampler2D texture_roughness : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 roughness_channel = vec4(1.0, 0.0, 0.0, 0.0);
uniform float metallic = 0.0;
uniform sampler2D texture_metallic : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 metallic_channel = vec4(1.0, 0.0, 0.0, 0.0);
uniform float specular = 0.5;
uniform sampler2D texture_normal : hint_roughness_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float normal_scale = 1.0;
uniform bool has_normal = false;
uniform sampler2D texture_ao : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 ao_channel = vec4(1.0, 0.0, 0.0, 0.0);
uniform float ao_light = 0.0;
uniform bool has_ao = false;
uniform vec3 emission : source_color = vec3(0.0);
uniform sampler2D texture_emission : source_color, hint_default_black, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float emission_energy = 0.0;
uniform vec3 uv1_scale = vec3(1.0);
uniform vec3 uv1_offset = vec3(0.0);
uniform float triplanar = 0.0; // 0: its own UV, 1: in its own space, 2: in the world's
uniform float triplanar_sharp = 1.0;
uniform bool vertex_colour = false;
#include "res://slice/veil_window.gdshaderinc"
varying vec3 tri_pos;
varying vec3 tri_power;

void vertex() {
	UV = UV * uv1_scale.xy + uv1_offset.xy;
	if (triplanar > 0.5) {
		vec3 n = triplanar > 1.5 ? normalize(MODEL_NORMAL_MATRIX * NORMAL) : NORMAL;
		vec3 p = triplanar > 1.5 ? (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz : VERTEX;
		TANGENT = vec3(0.0, 0.0, -1.0) * abs(n.x) + vec3(1.0, 0.0, 0.0) * abs(n.y) + vec3(1.0, 0.0, 0.0) * abs(n.z);
		BINORMAL = vec3(0.0, 1.0, 0.0) * abs(n.x) + vec3(0.0, 0.0, -1.0) * abs(n.y) + vec3(0.0, 1.0, 0.0) * abs(n.z);
		if (triplanar > 1.5) {
			TANGENT = inverse(MODEL_NORMAL_MATRIX) * normalize(TANGENT);
			BINORMAL = inverse(MODEL_NORMAL_MATRIX) * normalize(BINORMAL);
		}
		tri_power = pow(abs(n), vec3(triplanar_sharp));
		tri_power /= dot(tri_power, vec3(1.0));
		tri_pos = p * uv1_scale + uv1_offset;
		tri_pos *= vec3(1.0, -1.0, 1.0);
	}
}

vec4 veil_tex(sampler2D t, vec2 uv) {
	if (triplanar < 0.5) return texture(t, uv);
	vec4 s = vec4(0.0);
	s += texture(t, tri_pos.xy) * tri_power.z;
	s += texture(t, tri_pos.xz) * tri_power.y;
	s += texture(t, tri_pos.zy * vec2(-1.0, 1.0)) * tri_power.x;
	return s;
}

void fragment() {
	if (veil_open((INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz, FRAGCOORD.xy)) discard;
	vec4 c = veil_tex(texture_albedo, UV) * albedo;
	if (vertex_colour) c *= COLOR;
	ALBEDO = c.rgb;
	ROUGHNESS = dot(veil_tex(texture_roughness, UV), roughness_channel) * roughness;
	METALLIC = dot(veil_tex(texture_metallic, UV), metallic_channel) * metallic;
	SPECULAR = specular;
	if (has_normal) {
		NORMAL_MAP = veil_tex(texture_normal, UV).rgb;
		NORMAL_MAP_DEPTH = normal_scale;
	}
	if (has_ao) {
		AO = dot(veil_tex(texture_ao, UV), ao_channel);
		AO_LIGHT_AFFECT = ao_light;
	}
	EMISSION = (emission + veil_tex(texture_emission, UV).rgb) * emission_energy;
}
