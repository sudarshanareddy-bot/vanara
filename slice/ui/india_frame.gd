class_name SliceIndiaFrame
extends Control
## The carved stone frame round the chapter map (india.gd), like the walls of Hampi. Gold
## fills its lines, clockwise from the top, as the lands are freed. Made by tools/india_map/frame.py.

const GOLD := """
shader_type canvas_item;
uniform float share = 0.0;
uniform float clock = 0.0;
void fragment() {
	vec2 d = UV * 2.0 - 1.0;
	float a = fract(atan(d.x, -d.y) / TAU + 1.0);
	vec4 c = texture(TEXTURE, UV);
	float light = dot(c.rgb, vec3(0.3, 0.6, 0.1));
	vec3 gold = mix(vec3(0.42, 0.20, 0.03), vec3(1.0, 0.72, 0.24), smoothstep(0.15, 0.95, light));
	gold += vec3(0.5, 0.36, 0.12) * pow(max(0.0, 1.0 - abs(fract(a - clock * 0.05) - 0.5) * 18.0), 2.0) * light; // a gleam runs round
	COLOR = vec4(gold, c.a * smoothstep(share + 0.006, share - 0.006, a) * step(0.001, share));
}
"""

var share := 0.0 ## how much of the way is behind him, 0 to 1
var _now := 0.0
var _gold := TextureRect.new()


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	for t: TextureRect in [TextureRect.new(), _gold]:
		t.texture = load("res://slice/assets/ui/maps/%s.png" % ("frame_gold" if t == _gold else "frame"))
		t.set_anchors_preset(Control.PRESET_FULL_RECT)
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		add_child(t)
	var m := ShaderMaterial.new()
	m.shader = Shader.new()
	m.shader.code = GOLD
	_gold.material = m


func _process(dt: float) -> void:
	_now = move_toward(_now, share, dt * 0.25)
	_gold.material.set_shader_parameter("share", _now)
	_gold.material.set_shader_parameter("clock", Time.get_ticks_msec() * 0.001)
