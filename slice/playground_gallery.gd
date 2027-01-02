class_name SlicePlaygroundGallery
extends Node3D
## The gallery of the powers playground: everybody of the game stands here at his true height, with his
## name at his feet, to be looked at. Nobody here fights, and no power touches them. P goes there; O lets
## those near Angada stand, run or strike.

## rows from the front: where the row stands (z), metres between two, and who is in it:
## name of the card, what stands at his feet, right hand, left hand, metres (0: his card says it)
const ROWS := [
	[-47.0, 3.6, [
		["angada", "Angada", "angada_gada"], ["rama", "Rama", "", "bow"], ["lakshmana", "Lakshmana", "", "bow"], ["sita", "Sita"], ["hanuman", "Hanuman", "gada"],
		["sugriva", "Sugriva", "gada"], ["vali", "Vali", "gada"], ["tara", "Tara"], ["jambavan", "Jambavan", "sapling"], ["vibhishana", "Vibhishana", "gada"],
		["indra", "Indra"], ["matali", "Matali"], ["ocean", "Saagara"], ["svayamprabha", "Svayamprabha"], ["rama_king", "King Rama"]]],
	[-41.5, 3.4, [
		["nala", "Nala"], ["nila", "Nila", "khadga"], ["mainda", "Mainda"], ["dvivida", "Dvivida"], ["gandhamadana", "Gandhamadana"], ["sushena", "Sushena"], ["dadhimukha", "Dadhimukha"], ["honey", "Honey keeper"],
		["chapala", "Chapala", "spear"], ["soldier", "Vanara soldier", "gada"], ["scout", "Vanara scout"], ["messenger", "Messenger"], ["elder", "Elder"], ["laghu", "Laghu"], ["hillman1", "Hill vanara 1", "spear"], ["hillman2", "Hill vanara 2"]]],
	[-36.0, 3.4, [
		["worker1", "Worker 1"], ["worker2", "Worker 2"], ["worker3", "Worker 3"], ["pilgrim", "Pilgrim"], ["maid1", "Maid 1"], ["maid2", "Maid 2"], ["mother", "Mother"], ["child", "Child"],
		["bear", "Bear", "sapling"], ["hermit", "Hermit"], ["citizen1", "Citizen 1"], ["citizen2", "Citizen 2"], ["citizen3", "Citizen 3"], ["woman1", "Woman 1"], ["woman2", "Woman 2"], ["woman3", "Woman 3"], ["bharata", "Bharata"], ["child_human", "Child of Ayodhya"]]],
	[-30.0, 4.6, [
		["r_warrior", "Rakshasa warrior", "khadga", "", 1.9], ["r_scout", "Rakshasa scout", "spear", "", 1.72], ["r_archer", "Rakshasa archer", "", "bow", 2.0], ["r_ghoul", "Ghoul", "", "", 1.72], ["r_sorcerer", "Sorcerer", "staff", "", 1.95], ["r_brute", "Brute", "club", "", 2.65],
		["r_general", "Rakshasa general", "gada"], ["r_courtier", "Courtier"], ["trijata", "Trijata"], ["r_mother", "Old mother"], ["r_shuka", "Shuka", "staff", "", 2.3], ["r_indrajit", "Indrajit", "khadga", "bow", 2.5], ["ravana", "Ravana", "khadga"]]],
	[-22.5, 6.2, [
		["r_narantaka", "Narantaka", "spear", "", 3.0], ["r_vajra", "Vajradamshtra", "khadga", "", 3.4], ["r_seizer", "The Seizer", "", "", 3.6], ["r_mahaparshva", "Mahaparshva", "parashu", "", 3.7], ["r_vikata", "Vikata", "parashu", "", 3.7],
		["r_ten", "The Ten-Faced Guard", "khadga", "", 3.8], ["r_guardian", "The Guardian", "khadga", "", 3.9], ["r_vikarala", "Vikarala", "club", "", 4.2], ["r_asura", "The Asura", "club", "", 4.2]]],
	[-13.0, 8.0, [["kumbhakarna", "Kumbhakarna"]]],
]
const ENTRY := [0.0, -52.0, "Everybody of the game. O: they stand, run or strike"]
const DOING := ["They stand", "They run", "They strike"]
const BLOWS := {"angada_gada": "Overhead_Slam", "mace": "Overhead_Slam", "gada": "Overhead_Slam", "club": "Boss_Cleave", "sapling": "Overhead_Slam", "khadga": "Sword_Regular_A", "spear": "Spear_Thrust", "parashu": "Boss_Cleave", "staff": "Spell_Simple_Shoot", "bow": "Bow_Draw"}
const FIGHTERS := ["r_ghoul", "r_seizer", "kumbhakarna"] ## who strikes with bare hands; everyone else without a weapon stands
const NEAR := 15.0 ## metres round Angada in which they move
const SEEN := 62.0 ## and from which the whole gallery is there

var lv: SliceLevel
var doing := 0
var all: Array = [] ## {n, anim, at, blow, does}
var closer := false ## the picture goes close to the one nearest to him, and round that one
var _eye: Camera3D
var _whom := {}
var _round := 0.0
var _t := 0.0


func setup(level: SliceLevel) -> void:
	lv = level
	var began := Time.get_ticks_msec()
	for row in ROWS:
		var many: int = row[2].size()
		for i in many:
			_stand(row[2][i], lv.ground([(i - (many - 1) * 0.5) * float(row[1]), row[0]]))
	print("gallery: %d stand in it, made in %d ms" % [all.size(), Time.get_ticks_msec() - began])
	_look()


func _stand(q: Array, at: Vector3) -> void:
	var who: String = q[0]
	var c := SliceCharacters.card(who)
	var right: String = q[2] if q.size() > 2 else ""
	var left: String = q[3] if q.size() > 3 else ""
	var tall: float = q[4] if q.size() > 4 else float(c.tall)
	var n := PolyAngada.figure(c.body, "Idle", ["grip" if left != "" else "open", "grip" if right != "" else "open"])
	for m in SliceActor._all(n, "MeshInstance3D"):
		m.set_meta("dressed", true)
	add_child(n)
	n.global_position = at
	n.rotation.y = PI # they look to where he comes from
	n.scale = Vector3.ONE * tall / PolyDemon.MAN
	var sk: Skeleton3D = SliceActor._find(n, "Skeleton3D")
	var anim := n.get_meta("anim") as AnimationPlayer
	anim.remove_animation_library("")
	anim.add_animation_library("", PolyDemon.clips(sk))
	sk.set_meta("player", anim)
	if who.begins_with("r_") or who in ["ravana", "kumbhakarna"]: # the skin they have in a fight
		var body: MeshInstance3D = sk.get_node("PolyBody")
		PolyDemon.paint(body)
		for s in body.mesh.get_surface_count():
			body.get_surface_override_material(s).set_shader_parameter("dull", 1.0 if tall < 2.8 else 0.0)
	if right != "":
		SliceRakshasa.give(sk, right, "R")
	if left != "":
		SliceRakshasa.give(sk, left, "L")
	PolySway.give(sk).clear = float(c.get("cloth_clear", 0.0))
	if c.has("bearing"):
		PolyStance.take(sk, who, anim)
	anim.play("Idle")
	anim.seek(fposmod(all.size() * 0.37, 1.5), true)
	var k := tall / PolyDemon.MAN
	lv.world.add_box(Vector2(at.x, at.z), Vector2(0.30, 0.26) * k, 0.0, at.y - 0.3, at.y + tall)
	var l := Label3D.new()
	l.text = q[1]
	l.font = load("res://slice/assets/fonts/Eczar.ttf")
	l.font_size = 56
	l.outline_size = 16
	l.pixel_size = 0.0044
	l.modulate = Color(1.0, 0.90, 0.66)
	l.outline_modulate = Color(0.08, 0.04, 0.02, 0.9)
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.visibility_range_end = 34.0
	add_child(l)
	l.global_position = at + Vector3(0, 0.16, -0.62 * k - 0.35)
	var d := {"n": n, "anim": anim, "at": at, "does": 0, "blow": BLOWS.get(right if right != "" else left, "Melee_Hook" if who in FIGHTERS else "")}
	anim.animation_finished.connect(func(_c: String) -> void: _begin(d))
	all.append(d)


func next() -> void:
	doing = (doing + 1) % DOING.size()
	lv.hud.toast(DOING[doing])
	_look()


func _begin(d: Dictionary) -> void:
	var anim: AnimationPlayer = d.anim
	d.does = doing
	var clip := "Idle"
	if doing == 1:
		clip = "Jog_Fwd"
	elif doing == 2 and d.blow != "":
		clip = d.blow
	anim.stop(true)
	anim.play(clip, 0.2)


## I: from close by. He can go on walking: the picture follows to whoever is nearest to him.
func look_closer(on: bool) -> void:
	if on == closer:
		return
	closer = on
	lv.hud.visible = not on
	if on:
		if _eye == null:
			_eye = Camera3D.new()
			_eye.fov = 40.0
			_eye.attributes = lv.cam.attributes
			add_child(_eye)
		_whom = {}
		_eye.make_current()
		lv.hero.visible = false # he would stand in the picture
	else:
		lv.cam.make_current()
		lv.hero.visible = true


func _nearest() -> Dictionary:
	var best := {}
	var far := INF
	for d in all:
		var q: float = Vector2(lv.hero.position.x - d.at.x, lv.hero.position.z - d.at.z).length() - d.n.scale.x
		if q < far:
			far = q
			best = d
	return best


func _circle(dt: float) -> void:
	if not visible or lv.mode != "play" or lv.hero.dead:
		return look_closer(false)
	var d := _nearest()
	var fresh := _whom.is_empty()
	if fresh or d.n != _whom.n:
		_whom = d
		_round = 0.35
	_round += dt * 0.45
	var tall: float = d.n.scale.x * PolyDemon.MAN
	var mid: Vector3 = d.at + Vector3(0, tall * 0.55, 0)
	var to := mid + Vector3(sin(_round), 0.18, -cos(_round)) * (tall * 1.9 + 0.6)
	_eye.global_position = to if fresh else _eye.global_position.lerp(to, 1.0 - exp(-5.0 * dt))
	_eye.look_at(mid)


func _process(dt: float) -> void:
	if closer:
		_circle(dt)
	_t -= dt
	if _t <= 0.0:
		_t = 0.2
		_look()


## Only those near him move: a crowd that stands costs little, a crowd that moves costs a great deal.
func _look() -> void:
	var p := lv.hero.position
	visible = p.z < ROWS[-1][0] + SEEN and Vector2(p.x, p.z + 32.0).length() < SEEN
	for d in all:
		var near: bool = visible and Vector2(p.x - d.at.x, p.z - d.at.z).length() < NEAR + d.n.scale.x * 2.0
		d.n.process_mode = Node.PROCESS_MODE_INHERIT if near else Node.PROCESS_MODE_DISABLED
		if near and d.does != doing:
			_begin(d)
