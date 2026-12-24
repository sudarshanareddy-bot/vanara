class_name PolyGame
extends Node
## The whole game in flat planes, for "Vanara Blocky Test" (custom feature "blocky", or  -- --blocky).
## Dresses the level when it stands, then everything that comes into it later: enemies, stones,
## friends, weapons. Real people and vanaras get the bodies made for this look (slice/poly/cast).

static var on := false

## name in a story, or look of a body -> [file in cast/, size]
const CAST := {"rama": ["rama", 1.06], "lakshmana": ["lakshmana", 1.03], "sita": ["sita", 0.93], "sugriva": ["sugriva", 1.03], "hanuman": ["hanuman", 1.12], "jambavan": ["jambavan", 1.12],
	"vibhishana": ["vibhishana", 1.10], "indrajit": ["r_indrajit", 1.10], "general": ["r_general", 1.25], "rakshasa": ["r_courtier", 1.08],
	"nila": ["worker2", 0.97], "nala": ["worker3", 0.97], "chapala": ["chapala", 0.90], "laghu": ["worker1", 0.88], "worker2": ["worker2", 0.94], "worker4": ["worker3", 0.92], "ravana": ["ravana_empty", 1.5], "kumbhakarna": ["kumbhakarna_empty", 2.6],
	"runner": ["worker2", 0.94], "king": ["sugriva", 1.05], "prince": ["lakshmana", 1.03], "lady": ["sita", 0.93]}
const CLOTH_NEAR := 11.0 ## closer than this, clothes really hang and swing; farther they follow the bones

var level: SliceLevel
var _new: Array[Node] = []


## The combo: new people in the old land (feature "combo", or -- --blocky old-world).
static func old_land() -> bool:
	return OS.has_feature("combo") or "old-world" in OS.get_cmdline_user_args()


static func wanted() -> bool:
	return OS.has_feature("blocky") or OS.has_feature("combo") or "--blocky" in OS.get_cmdline_user_args()


## `all`: the land too; otherwise only people and rakshasas.
func setup(l: SliceLevel, all := true) -> void:
	level = l
	PolySkin.mode = "full" if all else "mixed"
	if level.plan.d.realm == "bridge" and all: # a place made for this look
		var isle := PolyIsle.new()
		level.add_child(isle)
		isle.build(level)
	else: # softer light: gold and skin keep their colour in the sun
		level.env.tonemap_mode = Environment.TONE_MAPPER_AGX
		level.env.tonemap_exposure = 1.4
		var w := level.weather
		for t in w.book.times.values():
			if not t.has("crisp"):
				t.merge({"crisp": true, "colour": float(t.colour) * 1.16, "contrast": float(t.contrast) * 1.1}, true)
		w.show_now(w.time, w.weather)
	PolySkin.dress(level)
	PolyAngada.wear(level.hero)
	get_tree().node_added.connect(_came)


func _came(n: Node) -> void:
	if n is MeshInstance3D and not n.has_meta("dressed"):
		_new.append(n)


func _process(_dt: float) -> void:
	var todo := _new
	_new = []
	for n in todo:
		if not is_instance_valid(n) or not n.is_inside_tree() or n.has_meta("dressed") or n.name == "PolyBody" or n is PolyCloth:
			continue
		if not level.is_ancestor_of(n):
			continue
		n.set_meta("dressed", true)
		if n.mesh and not (PolySkin.mode == "mixed" and PolySkin._nature(n)):
			PolySkin.dress_one(n)


## Called by SliceVanara.setup: true if he has a body of his own here.
static func embody(v: SliceVanara) -> bool:
	var who: String = v.get_meta("who", v.look)
	if not CAST.has(who):
		who = v.look
	if not CAST.has(who):
		return false
	var c: Array = CAST[who]
	v.model = (load(AngadaLook.MODEL) as PackedScene).instantiate()
	v.model.scale = Vector3.ONE * float(c[1])
	v.add_child(v.model)
	for m in SliceActor._all(v.model, "MeshInstance3D"):
		m.visible = false
		m.set_meta("dressed", true)
	v.skel = SliceActor._find(v.model, "Skeleton3D")
	v.anim = AnimationPlayer.new()
	v.model.add_child(v.anim)
	v.anim.add_animation_library("", AngadaLook.clips(v.skel))
	var file: String = c[0]
	if v is SliceAlly: # he carries his own weapon
		var bare := file + ("_empty" if file in ["hanuman", "rama", "ravana", "kumbhakarna"] else "_bare")
		if FileAccess.file_exists("res://slice/poly/cast/%s.json" % bare):
			file = bare
	var body := PolyAngada.body(v.skel, "res://slice/poly/cast/%s.json" % file)
	body.set_meta("dressed", true)
	v.meshes.append(body)
	v.eyes = SliceLookMod.new()
	v.skel.add_child(v.eyes)
	v.set_meta("poly", true)
	v.play_clip("Idle")
	return true
