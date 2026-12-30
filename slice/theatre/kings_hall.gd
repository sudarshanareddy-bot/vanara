class_name SliceKingsHall
extends SlicePalace
## The hall of the kings of Kishkindha, a closed room for a scene of slice/theatre/scene.gd ("set": "kings_hall"):
## the throne at +z, the great doors at -z, and the evening sun coming in through them. It stands
## high above the land, where nobody sees it from outside, and brings its own light and air.
##   doors: 0 shut .. 1 wide open (they move there by themselves, `slow` seconds for the whole way)

const DOOR := -12.0
const BACK := 13.0
const WIDE := 7.0
const TOP := 8.4
const GAP := Vector2(5.2, 6.4) ## the doorway

var night := false ## before build(): the moon in the doorway, the bowls of fire are all the light
var env: Environment
var doors := 1.0
var slow := 4.0
var _open := 1.0
var _leaves: Array[Node3D] = []
var _sun: SpotLight3D
var _glow: OmniLight3D


## A floor without a land under it.
class Bare extends Node3D:
	var world: Object = self
	func height_at(_x: float, _z: float) -> float:
		return 0.0
	func add_box(_a = null, _b = null, _c = null, _d = null, _e = null) -> void:
		pass


func build() -> void:
	var bare := Bare.new()
	add_child(bare)
	level = bare
	_face = false
	_gold = SliceArsenal._mat(Color(0.86, 0.56, 0.18), 0.36, 0.85)
	_stone = SliceArsenal._mat(Color("73604f"), 0.8)
	_cloth = ShaderMaterial.new()
	_cloth.shader = load("res://slice/palace_cloth.gdshader")
	_cloth.set_shader_parameter("dye", Color("0f4a4c"))
	var wall := _painted()
	var dark := SliceArsenal._mat(Color("2e241f"), 0.85)
	_floor()
	# walls, roof and beams
	var long := BACK - DOOR
	var mid := (BACK + DOOR) * 0.5
	for s in [-1.0, 1.0]:
		_box(Vector3(0.8, TOP, long), Vector3(s * (WIDE + 0.4), TOP * 0.5, mid), wall)
		_box(Vector3(0.95, 1.0, long), Vector3(s * (WIDE + 0.36), 0.5, mid), _stone)
		_box(Vector3(1.0, 0.09, long), Vector3(s * (WIDE + 0.36), 1.04, mid), _gold)
		_box(Vector3(1.0, 0.5, long), Vector3(s * (WIDE + 0.3), TOP - 0.9, mid), _stone)
		_box(Vector3(1.06, 0.08, long), Vector3(s * (WIDE + 0.3), TOP - 1.2, mid), _gold)
	_box(Vector3(WIDE * 2 + 1.6, TOP, 0.8), Vector3(0, TOP * 0.5, BACK + 0.4), wall)
	_box(Vector3(WIDE * 2 + 1.6, 0.5, long + 1.6), Vector3(0, TOP + 0.25, mid), dark)
	for i in 6:
		_box(Vector3(WIDE * 2, 0.55, 0.6), Vector3(0, TOP - 0.25, DOOR + 2.1 + i * 4.2), dark)
	# columns, cloth between them and the wall, lamps
	for i in 5:
		var z := DOOR + 2.1 + i * 4.2
		for s in [-1.0, 1.0]:
			_column(Vector2(s * 4.6, z), 7.2)
			_box(Vector3(2.8, 0.5, 0.7), Vector3(s * 5.8, 7.15, z), _stone)
			if i < 4:
				_box(Vector3(0.7, 0.5, 4.2), Vector3(s * 4.6, 7.15, z + 2.1), _stone)
				_box(Vector3(0.8, 0.08, 4.2), Vector3(s * 4.6, 6.88, z + 2.1), _gold)
				_hang(Vector3(s * (WIDE - 0.12), 4.2, z + 2.1), 2.4, 4.6)
				if i % 2 == 0:
					_brazier(Vector2(s * 5.7, z + 2.1), true)
	_throne(Vector2(0, 10.6))
	_brazier(Vector2(-4.7, 10.9), true)
	_brazier(Vector2(4.7, 10.9), false)
	_carpet(Vector2(0, DOOR + 0.6), Vector2(0, 8.2), 1.5)
	_gate(wall)
	_outside()
	_air()


func _floor() -> void:
	var m := MeshInstance3D.new()
	var p := PlaneMesh.new()
	p.size = Vector2(WIDE * 2 + 1, BACK - DOOR + 1)
	m.mesh = p
	m.position.z = (BACK + DOOR) * 0.5
	var s := ShaderMaterial.new()
	s.shader = Shader.new()
	s.shader.code = "shader_type spatial;
varying vec3 w;
float h(vec2 p){return fract(sin(dot(p,vec2(41.3,289.1)))*43758.5);}
void vertex(){w=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;}
void fragment(){vec2 q=w.xz/1.4;vec2 c=floor(q);vec2 f=abs(fract(q)-0.5);
float j=smoothstep(0.488,0.496,max(f.x,f.y));float n=h(c);
vec3 a=mix(vec3(0.23,0.15,0.105),vec3(0.30,0.205,0.145),n);
ALBEDO=mix(a,vec3(0.09,0.055,0.04),j);ROUGHNESS=mix(0.34+0.2*n,0.9,j);SPECULAR=0.5;}"
	m.material_override = s
	m.set_meta("dressed", true)
	add_child(m)


## Plastered stone with a painted band and a row of carved lotus squares under the roof.
func _painted() -> ShaderMaterial:
	var s := ShaderMaterial.new()
	s.shader = Shader.new()
	s.shader.code = "shader_type spatial;
varying vec3 w;varying vec3 n;
float h(vec2 p){return fract(sin(dot(p,vec2(41.3,289.1)))*43758.5);}
void vertex(){w=VERTEX+vec3(NODE_POSITION_WORLD-vec3(0.0));n=NORMAL;w.y=VERTEX.y+4.2;}
void fragment(){float u=abs(n.x)>0.5?w.z:w.x;vec2 p=vec2(u,w.y);
vec2 b=vec2(p.x/1.6+0.5*mod(floor(p.y/0.7),2.0),p.y/0.7);
vec2 f=abs(fract(b)-0.5);float j=max(smoothstep(0.485,0.496,f.x),smoothstep(0.465,0.49,f.y));
vec3 a=mix(vec3(0.27,0.215,0.18),vec3(0.33,0.265,0.215),h(floor(b)));
a=mix(a,a*0.55,j);
if(p.y>5.6&&p.y<6.9){vec2 q=vec2(fract(p.x/1.3)-0.5,(p.y-6.25)/1.3);float r=length(q);float t=atan(q.y,q.x);
float petal=0.30+0.10*abs(cos(t*4.0));
a=mix(vec3(0.05,0.13,0.15),vec3(0.55,0.33,0.12),smoothstep(petal+0.01,petal-0.01,r)-smoothstep(petal-0.05,petal-0.07,r)+smoothstep(0.13,0.11,r));
if(abs(q.y)>0.44)a=vec3(0.45,0.26,0.10);}
ALBEDO=a;ROUGHNESS=0.88;}"
	return s


## A cloth on the wall.
func _hang(at: Vector3, wide: float, tall: float) -> void:
	var sheet := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(wide, tall)
	q.subdivide_width = 16
	q.subdivide_depth = 10
	q.orientation = PlaneMesh.FACE_X
	sheet.mesh = q
	sheet.material_override = _cloth
	sheet.position = at
	add_child(sheet)
	_box(Vector3(0.14, 0.14, wide + 0.4), at + Vector3(0, tall * 0.5, 0), _gold)


func _gate(wall: Material) -> void:
	var half := GAP.x * 0.5
	var rest := WIDE + 0.8 - half
	for s in [-1.0, 1.0]:
		_box(Vector3(rest, TOP, 0.8), Vector3(s * (half + rest * 0.5), TOP * 0.5, DOOR - 0.4), wall)
		_box(Vector3(0.6, GAP.y, 1.1), Vector3(s * (half + 0.28), GAP.y * 0.5, DOOR - 0.35), _stone)
		_box(Vector3(0.12, GAP.y, 1.16), Vector3(s * (half + 0.02), GAP.y * 0.5, DOOR - 0.35), _gold)
	_box(Vector3(GAP.x, TOP - GAP.y, 0.8), Vector3(0, (TOP + GAP.y) * 0.5, DOOR - 0.4), wall)
	_box(Vector3(GAP.x + 1.4, 0.6, 1.2), Vector3(0, GAP.y + 0.28, DOOR - 0.35), _stone)
	_box(Vector3(GAP.x + 1.5, 0.1, 1.26), Vector3(0, GAP.y + 0.02, DOOR - 0.35), _gold)
	var wood := SliceArsenal._mat(Color("3a2114"), 0.75)
	for s in [-1.0, 1.0]:
		var leaf := Node3D.new()
		leaf.position = Vector3(s * half, 0, DOOR - 0.75)
		leaf.set_meta("side", s)
		add_child(leaf)
		_leaves.append(leaf)
		_box(Vector3(half, GAP.y - 0.02, 0.18), Vector3(-s * half * 0.5, GAP.y * 0.5, 0), wood).reparent(leaf, false)
		for y in [0.5, 2.3, 4.1, 5.9]:
			_box(Vector3(half - 0.1, 0.22, 0.26), Vector3(-s * half * 0.5, y, 0), _gold).reparent(leaf, false)
		for y in [1.4, 3.2, 5.0]:
			for x in 3:
				_box(Vector3(0.2, 0.2, 0.3), Vector3(-s * (0.45 + x * 0.85), y, 0), _gold, 0.0).reparent(leaf, false)


## What one sees through the doors: a terrace, the roofs of the city, the hills and the low sun.
func _outside() -> void:
	_box(Vector3(26, 0.3, 14), Vector3(0, -0.17, DOOR - 7.6), _stone)
	for i in 9: # the wall at its edge, open where the steps go down
		if absf(i - 4.0) > 0.9:
			_box(Vector3(2.2, 1.0, 0.5), Vector3((i - 4.0) * 2.9, 0.5, DOOR - 14.2), _stone)
	var sky := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = Vector2(260, 120)
	sky.mesh = q
	sky.position = Vector3(0, 30, DOOR - 110)
	var s := ShaderMaterial.new()
	s.shader = Shader.new()
	s.shader.code = "shader_type spatial;
render_mode unshaded,fog_disabled,cull_disabled,shadows_disabled;
float h(float p){return fract(sin(p*91.7)*4758.5);}
float ridge(float x,float a,float b){return b+a*(sin(x*0.11)+0.6*sin(x*0.23+1.7)+0.3*sin(x*0.61+0.4));}
void fragment(){vec2 p=(UV-0.5)*vec2(260.0,-120.0)+vec2(0.0,30.0);
float d=length(p-vec2(3.0,15.0));
vec3 c=mix(vec3(1.25,0.55,0.20),vec3(0.42,0.27,0.40),smoothstep(0.0,75.0,p.y));
c+=vec3(1.2,0.62,0.22)*exp(-d*0.09)+vec3(6.0,4.0,2.0)*smoothstep(3.6,3.2,d);
float r=ridge(p.x,3.0,7.0);c=mix(c,vec3(0.55,0.27,0.19),smoothstep(r+0.3,r,p.y));
r=ridge(p.x*1.7+40.0,2.0,3.0);c=mix(c,vec3(0.34,0.17,0.14),smoothstep(r+0.3,r,p.y));
float i=floor(p.x/5.0);float f=(fract(p.x/5.0)-0.5)*5.0;float t=-1.0+5.0*h(i);
float dome=t+(h(i+7.0)>0.45?2.6*sqrt(max(0.0,1.0-f*f/5.0)):0.0)+(abs(f)<0.16?1.5:0.0);
c=mix(c,vec3(0.15,0.075,0.07),step(p.y,dome));
ALBEDO=c;}"
	if night:
		s.shader.code = s.shader.code.replace("vec3(1.25,0.55,0.20)", "vec3(0.045,0.07,0.13)").replace("vec3(0.42,0.27,0.40)", "vec3(0.010,0.018,0.045)").replace("vec3(1.2,0.62,0.22)", "vec3(0.10,0.13,0.20)") \
			.replace("vec3(6.0,4.0,2.0)*smoothstep(3.6,3.2,d)", "vec3(1.5,1.7,1.9)*smoothstep(2.0,1.8,d)").replace("vec3(0.55,0.27,0.19)", "vec3(0.030,0.045,0.080)").replace("vec3(0.34,0.17,0.14)", "vec3(0.018,0.026,0.050)").replace("vec3(0.15,0.075,0.07)", "vec3(0.008,0.010,0.020)")
	sky.material_override = s
	sky.set_meta("dressed", true)
	add_child(sky)


func _air() -> void:
	_sun = SpotLight3D.new()
	_sun.position = Vector3(3.5, 9.4, DOOR - 46.0)
	_sun.light_color = Color(1.0, 0.64, 0.36)
	_sun.light_energy = 4.2
	_sun.spot_range = 90.0
	_sun.spot_attenuation = 0.0
	_sun.spot_angle = 11.0
	_sun.spot_angle_attenuation = 0.05
	_sun.shadow_enabled = true
	_sun.shadow_blur = 0.6
	_sun.shadow_bias = 0.04
	_sun.light_volumetric_fog_energy = 2.0
	add_child(_sun)
	_sun.look_at_from_position(_sun.position, Vector3(-0.4, 1.2, DOOR + 6.0))
	_glow = OmniLight3D.new() # what the doorway itself gives off
	_glow.position = Vector3(0, 3.4, DOOR + 1.2)
	_glow.light_color = Color(1.0, 0.62, 0.36)
	_glow.omni_range = 15.0
	_glow.light_energy = 0.7
	add_child(_glow)
	env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.25, 0.13, 0.10)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.50, 0.58, 0.82)
	env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.2
	env.glow_enabled = true
	env.glow_intensity = 0.3
	env.glow_bloom = 0.03
	env.ssao_enabled = true
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.12
	env.adjustment_contrast = 1.06
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.0022
	env.volumetric_fog_albedo = Color(1.0, 0.85, 0.7)
	env.volumetric_fog_ambient_inject = 0.0
	if night:
		_sun.light_color = Color(0.45, 0.58, 1.0)
		_sun.light_energy = 0.55
		_glow.light_color = Color(0.40, 0.52, 0.95)
		_glow.light_energy = 0.25
		env.background_color = Color(0.02, 0.03, 0.06)
		env.ambient_light_color = Color(0.34, 0.40, 0.72)
		env.ambient_light_energy = 0.30
	env.volumetric_fog_length = 40.0


func _process(dt: float) -> void:
	_open = move_toward(_open, doors, dt / slow)
	var k := smoothstep(0.0, 1.0, _open)
	for l in _leaves:
		l.rotation.y = -float(l.get_meta("side")) * k * 1.75
	_glow.light_energy = 0.7 * k


## At once, for a cut.
func set_doors(k: float) -> void:
	doors = k
	_open = k
