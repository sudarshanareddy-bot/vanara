class_name PolyGame
extends Node
## The whole game in flat planes, for "Vanara Blocky Test" (custom feature "blocky", or  -- --blocky).
## Dresses the level when it stands, then everything that comes into it later: enemies, stones,
## friends, weapons. Real people and vanaras get the bodies made for this look (slice/poly/cast).

static var on := false

## name in a story, or look of a body -> [file in cast/, how tall in metres to the top of the head]
const CAST := {
	"rama": ["rama_empty", 2.05], "lakshmana": ["lakshmana_empty", 1.92], "sita": ["sita", 1.73], "hanuman": ["hanuman", 2.0], "jambavan": ["jambavan", 2.1],
	"sugriva": ["sugriva", 1.95], "vali": ["vali", 2.1], "tara": ["tara", 1.7], "nala": ["nala", 1.84], "nila": ["nila", 1.9],
	"chapala": ["chapala", 1.66], "laghu": ["laghu", 1.62], "healer": ["sushena", 1.72], "dadhimukha": ["dadhimukha", 1.8], "soldier": ["soldier", 1.8],
	"scout": ["scout", 1.72], "messenger": ["messenger", 1.7], "bear": ["bear", 2.0], "vibhishana": ["vibhishana", 1.95], "mother": ["mother", 1.6],
	"child": ["child", 1.12], "pilgrim": ["pilgrim", 1.62], "elder": ["elder", 1.7], "mainda": ["mainda", 1.86], "dvivida": ["dvivida", 1.86],
	"gandhamadana": ["gandhamadana", 1.84], "queen_bees": ["honey", 1.7], "svayamprabha": ["svayamprabha", 1.7], "indra": ["indra", 2.05], "ocean": ["ocean", 2.2],
	"ravana": ["ravana_empty", 2.8], "indrajit": ["r_indrajit", 2.1], "kumbhakarna": ["kumbhakarna_empty", 11.0], "general": ["r_general", 2.3], "rakshasa": ["r_courtier", 2.0],
	"shuka": ["r_shuka", 1.75], "runner": ["messenger", 1.74], "king": ["sugriva", 1.95], "queen": ["tara", 1.7], "prince": ["lakshmana_empty", 1.92],
	"lady": ["sita", 1.73], "rama_king": ["rama_king", 2.05], "matali": ["matali", 1.86], "angada": ["angada_empty", 2.0], "worker2": ["nala", 1.8], "worker4": ["soldier", 1.78],
	"citizen1": ["citizen1", 1.76], "citizen2": ["citizen2", 1.8], "citizen3": ["citizen3", 1.73], "woman1": ["woman1", 1.65], "woman2": ["woman2", 1.68], "woman3": ["woman3", 1.62],
	"maid1": ["maid1", 1.63], "maid2": ["maid2", 1.59], "hillman1": ["hillman1", 1.8], "hillman2": ["hillman2", 1.75],
}
## Who stands in a crowd, one after the other, for the looks the levels know.
const CROWD := {
	"runner": ["hillman1", "scout", "hillman2", "soldier", "messenger", "gandhamadana", "elder"], "chapala": ["maid1", "maid2", "mother"],
	"jambavan": ["bear"], "prince": ["citizen1", "citizen2", "citizen3"], "lady": ["woman1", "woman2", "woman3"],
}
## Some are known only by the colour that the first look of the game gave them.
const TINTED := {"prince": {"7f93a8": "rama", "9db2c8": "rama"}, "king": {"fff0cc": "vali"}}
const CLOTH_NEAR := 11.0 ## closer than this, clothes really hang and swing; farther they follow the bones

var level: SliceLevel
var _new: Array[Node] = []


## The combo: new people in the old land (feature "combo", or -- --blocky old-world).
static func old_land() -> bool:
	return OS.has_feature("combo") or "old-world" in OS.get_cmdline_user_args()


## The first try: one level of its own, land and all. The combo plays the whole journey.
static func trial() -> bool:
	return on and not old_land()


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
	if not is_instance_valid(level): # another level is being opened
		return
	for n in todo:
		if not is_instance_valid(n) or not n.is_inside_tree() or n.has_meta("dressed") or n.name == "PolyBody" or n is PolyCloth:
			continue
		if not level.is_ancestor_of(n):
			continue
		n.set_meta("dressed", true)
		if n.mesh and not (PolySkin.mode == "mixed" and PolySkin._nature(n)):
			PolySkin.dress_one(n)


## One of a crowd: number n of those who stand there. "" if the look is somebody's own.
static func of_crowd(look: String, tint: String, n: int) -> String:
	if not on or not CROWD.has(look) or TINTED.get(look, {}).has(tint):
		return ""
	var them: Array = CROWD[look]
	return them[posmod(n, them.size())]


## Who in the book of people has that name ("Laghu"), "" if nobody has.
static func by_name(called: String) -> String:
	if called == "The little ones":
		return "child"
	for who in SliceStory.read("people"):
		var p: Variant = SliceStory.read("people")[who]
		if called != "" and p is Dictionary and p.name.begins_with(called):
			return who
	return ""


## Called by SliceVanara.setup: true if he has a body of his own here.
static func embody(v: SliceVanara) -> bool:
	var who: String = v.get_meta("who", "")
	if not CAST.has(who):
		who = TINTED.get(v.look, {}).get(v.tint.to_html(false), v.look)
	if not CAST.has(who):
		return false
	var c: Array = CAST[who]
	v.model = (load(AngadaLook.MODEL) as PackedScene).instantiate()
	v.model.scale = Vector3.ONE * float(c[1]) / PolyDemon.MAN
	v.add_child(v.model)
	for m in SliceActor._all(v.model, "MeshInstance3D"):
		m.visible = false
		m.set_meta("dressed", true)
	v.skel = SliceActor._find(v.model, "Skeleton3D")
	v.anim = AnimationPlayer.new()
	v.model.add_child(v.anim)
	v.anim.add_animation_library("", AngadaLook.clips(v.skel))
	var file: String = c[0]
	var body := PolyAngada.body(v.skel, "res://slice/poly/cast/%s.json" % file)
	body.set_meta("dressed", true)
	v.meshes.append(body)
	if not v is SliceAlly: # who only stands and talks has a bearing of his own
		PolyStance.take(v.skel, String(CAST[who][0]).trim_suffix("_empty"), v.anim)
	PolySway.give(v.skel)
	v.eyes = SliceLookMod.new()
	v.skel.add_child(v.eyes)
	v.set_meta("poly", true)
	v.play_clip("Idle")
	return true
