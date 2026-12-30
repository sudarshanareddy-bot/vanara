class_name PolyGame
extends Node
## The whole game in flat planes, for "Vanara Blocky Test" (custom feature "blocky", or  -- --blocky).
## Dresses the level when it stands, then everything that comes into it later: enemies, stones,
## friends, weapons. Real people and vanaras get the bodies made for this look (slice/poly/cast).

static var on := false

## Who is who, how tall and in whose body: slice/characters (book.gd, docs/CHARACTERS.md).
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
	if not on or not SliceCharacters.roles().crowds.has(look) or SliceCharacters.roles().by_colour.get(look, {}).has(tint):
		return ""
	var them: Array = SliceCharacters.roles().crowds[look]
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
	var c := SliceCharacters.of(who)
	if c.is_empty():
		who = SliceCharacters.roles().by_colour.get(v.look, {}).get(v.tint.to_html(false), v.look)
		c = SliceCharacters.of(who)
	if c.is_empty():
		return false
	v.model = (load(AngadaLook.MODEL) as PackedScene).instantiate()
	v.model.scale = Vector3.ONE * float(c.tall) / PolyDemon.MAN
	v.add_child(v.model)
	for m in SliceActor._all(v.model, "MeshInstance3D"):
		m.visible = false
		m.set_meta("dressed", true)
	v.skel = SliceActor._find(v.model, "Skeleton3D")
	v.anim = AnimationPlayer.new()
	v.model.add_child(v.anim)
	var own := SliceManners.library(String(c["is"]), AngadaLook.clips(v.skel))
	v.anim.add_animation_library("", own if own else AngadaLook.clips(v.skel))
	v.manner = String(c["is"]) if own else ""
	var file: String = c.body
	var body := PolyAngada.body(v.skel, "res://slice/poly/cast/%s.json" % file)
	body.set_meta("dressed", true)
	v.meshes.append(body)
	if not v is SliceAlly and not own: # who only stands and talks has a bearing of his own
		PolyStance.take(v.skel, String(c["is"]), v.anim)
	if own and not v is SliceAlly and SliceManners.HOLDS.has(c["is"]):
		SliceRakshasa.hold(v.skel, PolyArms.make(SliceManners.HOLDS[c["is"]]), "R", 1.0)
	PolySway.give(v.skel)
	v.eyes = SliceLookMod.new()
	v.skel.add_child(v.eyes)
	v.set_meta("poly", true)
	v.play_clip("Idle")
	return true
